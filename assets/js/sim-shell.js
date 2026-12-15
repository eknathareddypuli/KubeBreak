/* KubeDrill simulator — tiny bash-like shell: pipes, redirects, heredocs, $VARS, $(...), && || ;
   plus a few coreutils. kubectl itself lives in sim-kubectl*.js */
(function (root) {
  'use strict';
  var Sim = root.KL ? root.KL.Sim : require('./sim.js');
  var P = Sim.prototype, KErr = Sim.KErr;

  // Does this text have an unterminated heredoc? (UI uses it to keep collecting lines)
  P.needsMore = function (text) {
    var lines = text.split('\n'), pending = null;
    for (var i = 0; i < lines.length; i++) {
      if (pending) { if (lines[i].trim() === pending) pending = null; continue; }
      var m = lines[i].match(/<<-?\s*['"]?([A-Za-z_][A-Za-z0-9_]*)['"]?/);
      if (m) pending = m[1];
    }
    return !!pending;
  };

  P.tokenize = function (line, depth) {
    var self = this, toks = [], cur = '', has = false, i = 0, q = null;
    function push() { if (has) toks.push({ w: cur }); cur = ''; has = false; }
    function expandVar(s, j) { // s[j] === '$'
      var m;
      if (s[j + 1] === '(') {
        var d = 1, k = j + 2; while (k < s.length && d) { if (s[k] === '(') d++; else if (s[k] === ')') d--; k++; }
        var inner = s.slice(j + 2, k - 1), r = self.exec(inner, (depth || 0) + 1);
        return [(r.stdout || '').replace(/\n+$/, ''), k];
      }
      if ((m = s.slice(j + 1).match(/^\{?([A-Za-z_][A-Za-z0-9_]*)\}?/))) return [self.env[m[1]] || '', j + 1 + m[0].length];
      return ['$', j + 1];
    }
    while (i < line.length) {
      var ch = line[i];
      if (q === "'") { if (ch === "'") q = null; else cur += ch; i++; continue; }
      if (q === '"') {
        if (ch === '"') { q = null; i++; continue; }
        if (ch === '\\' && /["\\$`]/.test(line[i + 1] || '')) { cur += line[i + 1]; i += 2; continue; }
        if (ch === '$') { var r = expandVar(line, i); cur += r[0]; i = r[1]; continue; }
        cur += ch; i++; continue;
      }
      if (ch === "'" || ch === '"') { q = ch; has = true; i++; continue; }
      if (ch === '\\') { if (line[i + 1] === '\n') { i += 2; continue; } cur += line[i + 1] || ''; has = true; i += 2; continue; }
      if (ch === '#' && !has) break;
      if (ch === '$') { // unquoted expansion undergoes word splitting, like bash ($do, $(kubectl get ... -o name))
        var r2 = expandVar(line, i), val = r2[0]; i = r2[1];
        if (/\s/.test(val)) val.split(/(\s+)/).forEach(function (part) { if (/^\s+$/.test(part)) push(); else if (part) { cur += part; has = true; } });
        else if (val !== '') { cur += val; has = true; }
        else if (r2[0] === '' && line[i - 1] !== '$') { /* empty expansion vanishes */ }
        continue;
      }
      if (ch === '~' && !has && (line[i + 1] === '/' || line[i + 1] === undefined || line[i + 1] === ' ')) { cur += '/home/student'; has = true; i++; continue; }
      if (/\s/.test(ch)) { push(); i++; continue; }
      if (line.substr(i, 3) === '<<<') { push(); toks.push({ op: '<<<' }); i += 3; continue; }
      var two = line.substr(i, 2);
      if (two === '&&' || two === '||' || two === '>>' || two === '<<' || two === '2>') {
        if (two === '2>' && line[i + 2] === '&') { push(); toks.push({ op: '2>&1' }); i += 4; continue; }
        push(); if (two === '<<' && line[i + 2] === '-') { toks.push({ op: '<<' }); i += 3; } else { toks.push({ op: two }); i += 2; } continue;
      }
      if (ch === '|' || ch === ';' || ch === '>' || ch === '<') { push(); toks.push({ op: ch }); i++; continue; }
      cur += ch; has = true; i++;
    }
    push(); return toks;
  };

  // unquoted heredoc delimiter: $(...), $VAR and ${VAR} expand, \$ stays literal (bash semantics)
  P.expandHeredoc = function (t, depth) {
    var self = this;
    return t.replace(/\\\$/g, '\u0000').replace(/\$\(([^()]*)\)/g, function (_, c) { return self.exec(c, (depth || 0) + 1).stdout.replace(/\n+$/, ''); }).replace(/\$\{?([A-Za-z_][A-Za-z0-9_]*)\}?/g, function (_, n) { return self.env[n] !== undefined ? self.env[n] : ''; }).replace(/\u0000/g, '$');
  };

  // run a whole script (may contain heredocs and several lines)
  P.exec = function (script, depth) {
    depth = depth || 0; if (depth > 5) return { stdout: '', stderr: 'shell: too deep', code: 1 };
    var lines = String(script).split('\n'), out = '', err = '', code = 0, i = 0, edit, applyOnSave;
    while (i < lines.length) {
      var line = lines[i++], hd = null, m = line.match(/<<-?\s*['"]?([A-Za-z_][A-Za-z0-9_]*)['"]?/);
      if (m) { var body = []; while (i < lines.length && lines[i].trim() !== m[1]) body.push(lines[i++]); i++; hd = body.join('\n') + '\n'; if (!/<<-?\s*['"]/.test(line)) hd = this.expandHeredoc(hd, depth); }
      if (!line.trim() || line.trim()[0] === '#') continue;
      var fm = line.match(/^\s*for\s+([A-Za-z_]\w*)\s+in\s+(.*?)\s*;?\s*do\b\s*(.*)$/);
      if (fm && !hd) { // for VAR in LIST; do BODY; done (one line, or the body on the following lines)
        var text = fm[3]; while (!/(^|[;\s])done\s*$/.test(text) && i < lines.length) text += '\n' + lines[i++];
        var fbody = text.replace(/[;\s]*done\s*$/, ''), items = [], toks0 = this.tokenize(fm[2].replace(/;\s*$/, ''), depth);
        toks0.forEach(function (t) { if (t.w === undefined) return; var bm = t.w.match(/^\{(-?\d+)\.\.(-?\d+)\}$/), bl = t.w.match(/^\{([^{}]*,[^{}]*)\}$/); if (bm) { var x0 = +bm[1], x1 = +bm[2], st = x0 <= x1 ? 1 : -1; for (var q = x0; st > 0 ? q <= x1 : q >= x1; q += st) items.push(String(q)); } else if (bl) bl[1].split(',').forEach(function (z) { items.push(z); }); else items.push(t.w); });
        for (var fi = 0; fi < items.length; fi++) { this.env[fm[1]] = items[fi]; var fr = this.exec(fbody, depth + 1); out += fr.stdout; err += fr.stderr; code = fr.code; }
        continue;
      }
      var r = this.runLine(line, hd, depth);
      out += r.stdout; err += r.stderr; code = r.code; if (r.edit) { edit = r.edit; applyOnSave = r.applyOnSave; }
    }
    return { stdout: out, stderr: err, code: code, edit: edit, applyOnSave: applyOnSave };
  };

  P.runLine = function (line, heredoc, depth) {
    var toks = this.tokenize(line, depth), seqs = [], cur = [], i;
    for (i = 0; i < toks.length; i++) { var t = toks[i]; if (t.op === '&&' || t.op === '||' || t.op === ';') { seqs.push({ toks: cur, sep: t.op }); cur = []; } else cur.push(t); }
    seqs.push({ toks: cur, sep: null });
    var out = '', err = '', code = 0, prevSep = ';', edit, applyOnSave;
    for (i = 0; i < seqs.length; i++) {
      var run = prevSep === ';' || (prevSep === '&&' && code === 0) || (prevSep === '||' && code !== 0);
      if (run && seqs[i].toks.length) { var r = this.runPipeline(seqs[i].toks, heredoc); out += r.stdout; err += r.stderr; code = r.code; if (r.edit) { edit = r.edit; applyOnSave = r.applyOnSave; } }
      prevSep = seqs[i].sep;
    }
    return { stdout: out, stderr: err, code: code, edit: edit, applyOnSave: applyOnSave };
  };

  P.runPipeline = function (toks, heredoc) {
    var segs = [[]], i; toks.forEach(function (t) { if (t.op === '|') segs.push([]); else segs[segs.length - 1].push(t); });
    var stdin = null, err = '', last = { stdout: '', code: 0 };
    for (i = 0; i < segs.length; i++) {
      var words = [], redirOut = null, append = false, inFile = null, merge = false, hdUse = null, s = segs[i];
      for (var j = 0; j < s.length; j++) {
        var t = s[j];
        if (t.op === '>' || t.op === '>>') { redirOut = s[++j] && s[j].w; append = t.op === '>>'; }
        else if (t.op === '<') inFile = s[++j] && s[j].w;
        else if (t.op === '<<<') { hdUse = (s[++j] && s[j].w !== undefined ? s[j].w : '') + '\n'; }
        else if (t.op === '<<') { j++; hdUse = heredoc; }
        else if (t.op === '2>') { j++; }
        else if (t.op === '2>&1') merge = true;
        else if (t.w !== undefined) words.push(t.w);
      }
      var inp = stdin; if (hdUse !== null) inp = hdUse; if (inFile) { var c = this.readFile(inFile); inp = c === null ? '' : c; }
      var r = this.runCmd(words, inp);
      err += r.stderr || '';
      if (merge) { r.stdout = (r.stdout || '') + (r.stderr || ''); err = err.replace(r.stderr || '', ''); }
      if (redirOut) { if (redirOut !== '/dev/null') this.writeFile(redirOut, r.stdout || '', append); stdin = ''; last = { stdout: '', code: r.code }; }
      else { stdin = r.stdout || ''; last = r; }
    }
    return { stdout: last.stdout || '', stderr: err, code: last.code || 0, edit: last.edit, applyOnSave: last.applyOnSave };
  };

  var NOFILE = function (c, f) { return c + ': ' + f + ': No such file or directory\n'; };

  P.runCmd = function (w, stdin) {
    if (!w.length) return { stdout: '', stderr: '', code: 0 };
    var self = this, c = w[0], a = w.slice(1), ok = function (s) { return { stdout: s === undefined ? '' : s, stderr: '', code: 0 }; }, bad = function (s, code) { return { stdout: '', stderr: s, code: code || 1 }; };
    var m;
    if ((m = c.match(/^([A-Za-z_][A-Za-z0-9_]*)=(.*)$/)) && !a.length) { this.env[m[1]] = m[2]; return ok(); }
    if (c === 'k') c = 'kubectl';
    switch (c) {
      case 'kubectl': this.t += 0; var kr = this.kubectl(a, stdin); this.settle(1); return kr;
      case 'echo': { var nn = a[0] === '-n', e = a[0] === '-e'; if (nn || e) a = a.slice(1); var txt = a.join(' '); if (e) txt = txt.replace(/\\n/g, '\n').replace(/\\t/g, '\t'); return ok(txt + (nn ? '' : '\n')); }
      case 'printf': return ok((a[0] || '').replace(/\\n/g, '\n').replace(/\\t/g, '\t'));
      case 'true': return ok(); case 'false': return { stdout: '', stderr: '', code: 1 };
      case 'pwd': return ok(this.cwd + '\n');
      case 'whoami': return ok('student\n'); case 'hostname': return ok('kubedrill-workstation\n'); case 'date': return ok(new Date().toUTCString().replace('GMT', 'UTC') + '\n');
      case 'clear': return { stdout: '', stderr: '', code: 0, clear: true };
      case 'exit': case 'logout': return ok();
      case 'export': a.forEach(function (x) { var mm = x.match(/^([^=]+)=(.*)$/); if (mm) self.env[mm[1]] = mm[2]; }); return ok();
      case 'alias': case 'source': case 'complete': case 'set': case 'unset': case 'history': return ok();
      case 'env': case 'printenv': return ok(Object.keys(this.env).map(function (k) { return k + '=' + self.env[k]; }).join('\n') + '\n');
      case 'sleep': { var n = parseFloat(a[0]) || 0; this.settle(Math.min(60, Math.ceil(n))); return ok(); }
      case 'cd': { var d = this.abs(a[0] || '~'); if (!this.isDir(d)) return bad('bash: cd: ' + (a[0] || '') + ': No such file or directory\n'); this.cwd = d; return ok(); }
      case 'mkdir': a.filter(function (x) { return x[0] !== '-'; }).forEach(function (x) { self.fs[self.abs(x) + '/.keep'] = ''; }); this.changed(); return ok();
      case 'touch': a.forEach(function (x) { var ab = self.abs(x); if (!(ab in self.fs)) self.fs[ab] = ''; }); this.changed(); return ok();
      case 'ls': {
        var paths = a.filter(function (x) { return x[0] !== '-'; }), p0 = paths[0] || '.', ab = this.abs(p0), names = {};
        if (ab in this.fs) return ok(p0 + '\n');
        if (!this.isDir(ab)) return bad("ls: cannot access '" + p0 + "': No such file or directory\n", 2);
        var pre = ab === '/' ? '/' : ab + '/'; Object.keys(this.fs).forEach(function (k) { if (k.indexOf(pre) === 0) { var rest = k.slice(pre.length).split('/')[0]; if (rest !== '.keep') names[rest] = 1; } });
        return ok(Object.keys(names).sort().join('\n') + (Object.keys(names).length ? '\n' : ''));
      }
      case 'cat': {
        if (!a.length) return ok(stdin || ''); var o = '';
        for (var i = 0; i < a.length; i++) { var f = this.readFile(a[i]); if (f === null) return bad(NOFILE('cat', a[i]).replace(/\n$/, '') + '\n'); o += f; }
        return ok(o);
      }
      case 'rm': a.filter(function (x) { return x[0] !== '-'; }).forEach(function (x) { var ab = self.abs(x); Object.keys(self.fs).forEach(function (k) { if (k === ab || k.indexOf(ab + '/') === 0) delete self.fs[k]; }); }); this.changed(); return ok();
      case 'cp': case 'mv': { var f2 = a.filter(function (x) { return x[0] !== '-'; }); var src = this.readFile(f2[0]); if (src === null) return bad(c + ": cannot stat '" + f2[0] + "': No such file or directory\n"); this.writeFile(f2[1], src); if (c === 'mv') delete this.fs[this.abs(f2[0])]; return ok(); }
      case 'vi': case 'vim': case 'nano': { var ap = this.abs(a[0] || 'file'); if (!(ap in this.fs)) this.fs[ap] = ''; return { stdout: '', stderr: '', code: 0, edit: ap }; }
      case 'grep': return this.grep(a, stdin);
      case 'wc': { var t = stdin || ''; var lines = t ? t.replace(/\n$/, '').split('\n').length : 0; if (a.indexOf('-l') >= 0) return ok(lines + '\n'); if (a.indexOf('-c') >= 0) return ok(t.length + '\n'); if (a.indexOf('-w') >= 0) return ok(t.split(/\s+/).filter(Boolean).length + '\n'); return ok(lines + ' ' + t.split(/\s+/).filter(Boolean).length + ' ' + t.length + '\n'); }
      case 'head': case 'tail': {
        var nIdx = a.indexOf('-n'), cnt = 10, files = []; a.forEach(function (x, ix) { if (/^-\d+$/.test(x)) cnt = -parseInt(x, 10); else if (ix === nIdx + 1 && nIdx >= 0) cnt = parseInt(x, 10); else if (x[0] !== '-') files.push(x); });
        var body = files.length ? this.readFile(files[0]) : stdin; if (body === null) return bad(NOFILE(c, files[0]));
        var ls = body.replace(/\n$/, '').split('\n'); return ok((c === 'head' ? ls.slice(0, cnt) : ls.slice(-cnt)).join('\n') + '\n');
      }
      case 'sort': { var ls2 = (stdin || '').replace(/\n$/, '').split('\n'); ls2.sort(); if (a.indexOf('-r') >= 0) ls2.reverse(); return ok(ls2.join('\n') + '\n'); }
      case 'uniq': { var ls3 = (stdin || '').replace(/\n$/, '').split('\n').filter(function (x, ix, ar) { return ix === 0 || ar[ix - 1] !== x; }); return ok(ls3.join('\n') + '\n'); }
      case 'tr': { var trExp = function (x) { x = String(x || '').replace(/\[:upper:\]/g, 'A-Z').replace(/\[:lower:\]/g, 'a-z').replace(/\[:digit:\]/g, '0-9').replace(/\[:space:\]/g, ' \\t\\n\\r').replace(/\\n/g, '\n').replace(/\\t/g, '\t').replace(/\\r/g, '\r'); var o2 = '', k; for (k = 0; k < x.length; k++) { if (x[k + 1] === '-' && k + 2 < x.length) { for (var c2 = x.charCodeAt(k); c2 <= x.charCodeAt(k + 2); c2++) o2 += String.fromCharCode(c2); k += 2; } else o2 += x[k]; } return o2; }, flags = a.filter(function (x) { return /^-[a-z]+$/.test(x); }), sets = a.filter(function (x) { return !/^-[a-z]+$/.test(x); }), inp = stdin || '';
        if (flags.some(function (x) { return x.indexOf('d') >= 0; })) { var del = trExp(sets[0]); return ok(inp.split('').filter(function (ch) { return del.indexOf(ch) < 0; }).join('')); }
        var f1 = trExp(sets[0]), t1 = trExp(sets[1]); if (!t1) return ok(inp); var sq = flags.some(function (x) { return x.indexOf('s') >= 0; }); var r1 = inp.split('').map(function (ch) { var ix = f1.indexOf(ch); return ix < 0 ? ch : (t1[Math.min(ix, t1.length - 1)]); }).join(''); return ok(r1); }
      case 'cut': { // -d DELIM and -f LIST (N, N,M, N-M, N-), written attached (-d. -f1) or separate (-d . -f 1)
        var dl = '\t', fl = null, k, cm;
        for (k = 0; k < a.length; k++) { if ((cm = a[k].match(/^-d(.*)$/))) { dl = cm[1] !== '' ? cm[1] : (a[++k] || '\t'); } else if ((cm = a[k].match(/^-f(.*)$/))) { fl = cm[1] !== '' ? cm[1] : (a[++k] || '1'); } }
        if (fl === null) return { stdout: '', stderr: 'cut: you must specify a list of bytes, characters, or fields\n', code: 1 };
        var want = function (n) { return fl.split(',').some(function (r) { var m = r.match(/^(\d*)-(\d*)$/); if (m) return n >= (m[1] ? +m[1] : 1) && (m[2] === '' || n <= +m[2]); return +r === n; }); };
        return ok((stdin || '').replace(/\n$/, '').split('\n').map(function (l) { return l.indexOf(dl) < 0 ? l : l.split(dl).filter(function (x, n) { return want(n + 1); }).join(dl); }).join('\n') + '\n'); }
      case 'awk': { var mm2 = (a[0] || '').match(/\{print \$(\d+)\}/); if (!mm2) return bad('awk: only {print $N} is supported in the simulator\n'); var nth = parseInt(mm2[1], 10); return ok((stdin || '').replace(/\n$/, '').split('\n').map(function (l) { return nth === 0 ? l : (l.trim().split(/\s+/)[nth - 1] || ''); }).join('\n') + '\n'); }
      case 'base64': { var dec = a.indexOf('-d') >= 0 || a.indexOf('--decode') >= 0 || a.indexOf('-D') >= 0, raw = stdin !== undefined && stdin !== null && stdin !== '' ? stdin : a.filter(function (x) { return x[0] !== '-'; }).join(' '), wi = a.indexOf('-w'), wrap = wi >= 0 ? parseInt(a[wi + 1], 10) : (a.filter(function (x) { return /^--wrap(=|$)/.test(x); })[0] ? parseInt(String(a.filter(function (x) { return /^--wrap/.test(x); })[0]).split('=')[1], 10) : 76); try { if (dec) { var inp = raw.replace(/\s+/g, ''); return ok(typeof Buffer !== 'undefined' ? Buffer.from(inp, 'base64').toString() : decodeURIComponent(escape(atob(inp)))); } var enc = typeof Buffer !== 'undefined' ? Buffer.from(raw).toString('base64') : btoa(unescape(encodeURIComponent(raw))); return ok((wrap > 0 ? (enc.match(new RegExp('.{1,' + wrap + '}', 'g')) || ['']).join('\n') : enc) + '\n'); } catch (e) { return bad('base64: invalid input\n'); } }
      case 'sed': return this.sed(a, stdin);
      case 'curl': case 'wget': return this.hostNet(c, a);
      case 'trivy': return this.trivy(a);
      case 'etcdctl': return this.etcdctl(a);
      case 'help': return ok(this.helpText());
      case 'which': return ok('/usr/local/bin/' + (a[0] || '') + '\n');
      case 'kubeadm': return this.kubeadm(a);
      case 'ssh': return this.ssh(a);
      case 'sudo': return this.runCmd(a, stdin);
      case 'jq': return bad('jq: not installed in the simulator — use -o jsonpath or grep.\n');
      case 'yq': return bad('yq: not installed in the simulator.\n');
    }
    return bad('bash: ' + c + ': command not found\n', 127);
  };

  P.grep = function (a, stdin) {
    var flags = { i: 0, v: 0, c: 0, n: 0, E: 0, A: 0, B: 0, o: 0, w: 0, q: 0 }, args = [], i;
    for (i = 0; i < a.length; i++) {
      var x = a[i];
      if (/^-[A-Za-z]+$/.test(x)) { for (var k = 1; k < x.length; k++) { if (x[k] === 'A' || x[k] === 'B') { flags[x[k]] = parseInt(a[++i], 10); } else flags[x[k]] = 1; } }
      else if (/^-[AB]\d+$/.test(x)) flags[x[1]] = parseInt(x.slice(2), 10);
      else args.push(x);
    }
    var pat = args[0], files = args.slice(1), text = files.length ? this.readFile(files[0]) : stdin;
    if (text === null) return { stdout: '', stderr: 'grep: ' + files[0] + ': No such file or directory\n', code: 2 };
    var re; try { re = new RegExp(flags.w ? '\\b' + pat + '\\b' : pat, flags.i ? 'i' : ''); } catch (e) { re = new RegExp(pat.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), flags.i ? 'i' : ''); }
    var ls = (text || '').replace(/\n$/, '').split('\n'), out = [], hit = {}, cnt = 0;
    ls.forEach(function (l, ix) { var h = re.test(l); if (flags.v) h = !h; if (h) { cnt++; for (var d = -flags.B; d <= flags.A; d++) if (ix + d >= 0 && ix + d < ls.length) hit[ix + d] = 1; } });
    if (flags.c) return { stdout: cnt + '\n', stderr: '', code: cnt ? 0 : 1 };
    Object.keys(hit).map(Number).sort(function (p, q) { return p - q; }).forEach(function (ix) { out.push((flags.n ? (ix + 1) + ':' : '') + (flags.o ? ((ls[ix].match(re) || [''])[0]) : ls[ix])); });
    return { stdout: out.length ? out.join('\n') + '\n' : '', stderr: '', code: cnt ? 0 : 1 };
  };
  P.sed = function (a, stdin) {
    var inplace = a.indexOf('-i') >= 0, rest = a.filter(function (x) { return x !== '-i' && x !== '-e'; }), expr = rest[0], file = rest[1], m = (expr || '').match(/^s(.)(.*?)\1(.*?)\1([gi]*)$/);
    if (!m) return { stdout: '', stderr: 'sed: simulator supports only s/old/new/[g] and -i\n', code: 1 };
    var text = file ? this.readFile(file) : stdin; if (text === null) return { stdout: '', stderr: 'sed: can\'t read ' + file + ': No such file or directory\n', code: 2 };
    var rep = m[3].replace(/\$/g, '$$$$').replace(/\\n/g, '\n').replace(/\\([1-9])/g, '$$$1').replace(/(^|[^\\])&/g, '$1$$&'), re = new RegExp(m[2], m[4]), out = text.split('\n').map(function (l) { return l.replace(re, rep); }).join('\n');
    if (inplace && file) { this.writeFile(file, out); return { stdout: '', stderr: '', code: 0 }; }
    return { stdout: out, stderr: '', code: 0 };
  };
  P.hostNet = function (c, a) { // curl/wget from the student's workstation
    var url = a.filter(function (x) { return x[0] !== '-'; }).pop() || '', m = url.match(/^(?:https?:\/\/)?([^:\/]+)(?::(\d+))?/);
    if (!m) return { stdout: '', stderr: c + ': no URL\n', code: 1 };
    var host = m[1], port = parseInt(m[2] || '80', 10), self = this;
    var np = this.list('Service').filter(function (s) { return (s.spec.ports || []).some(function (p) { return p.nodePort === port; }); })[0];
    if (np && (host === 'localhost' || /^192\.168\.49\./.test(host) || host === '127.0.0.1')) {
      var eps = this.endpointsFor(np); if (!eps.length) return { stdout: '', stderr: 'curl: (7) Failed to connect to ' + host + ' port ' + port + ': Connection refused\n', code: 7 };
      var repo = eps[0].spec.containers[0].image; return { stdout: /nginx/.test(repo) ? '<!DOCTYPE html>\n<html>\n<head>\n<title>Welcome to nginx!</title>\n' : 'OK\n', stderr: '', code: 0 };
    }
    void self; return { stdout: '', stderr: 'curl: (7) Failed to connect to ' + host + ' port ' + port + ': Connection refused\n', code: 7 };
  };
  P.trivy = function (a) {
    var img = a.filter(function (x) { return x[0] !== '-' && x !== 'image'; })[0]; if (!img) return { stdout: '', stderr: 'trivy: image name required\n', code: 1 };
    var key = img.replace(/^docker\.io\/(library\/)?/, ''), v = Sim.util.VULNS[key];
    if (!v) { var prob = Sim.util.imageProblem(img); if (prob) return { stdout: '', stderr: 'FATAL\tunable to find the specified image "' + img + '"\n', code: 1 }; v = { crit: 3, high: 12, med: 30 }; }
    return { stdout: img + ' (debian 12)\n===================\nTotal: ' + (v.crit + v.high + v.med) + ' (MEDIUM: ' + v.med + ', HIGH: ' + v.high + ', CRITICAL: ' + v.crit + ')\n(simulated scan results — illustrative only)\n', stderr: '', code: 0 };
  };
  P.etcdctl = function (a) {
    if (a[0] === 'snapshot' && a[1] === 'save' && a[2]) { this.writeFile(a[2], JSON.stringify({ etcd: 'snapshot', rev: this.t, objs: Object.keys(this.objs).length })); return { stdout: 'Snapshot saved at ' + a[2] + '\n', stderr: '', code: 0 }; }
    if (a[0] === 'snapshot' && a[1] === 'status') { var f = this.readFile(a[2] || ''); if (f === null) return { stdout: '', stderr: 'Error: open ' + a[2] + ': no such file or directory\n', code: 1 }; return { stdout: 'abcd1234, ' + this.t + ', ' + Object.keys(this.objs).length + ', 4.1 MB\n', stderr: '', code: 0 }; }
    return { stdout: 'The simulator supports: etcdctl snapshot save <file> | snapshot status <file>.\nRestore is a node-level operation — use the kind lab pack for the full restore workflow.\n', stderr: '', code: 0 };
  };
  P.kubeadm = function (a) {
    if (a[0] === 'version') return { stdout: 'kubeadm version: &version.Info{Major:"1", Minor:"34", GitVersion:"' + Sim.VERSION + '"}\n', stderr: '', code: 0 };
    if (a[0] === 'upgrade' && a[1] === 'plan') return { stdout: '[upgrade] Fetching available versions to upgrade to\nComponents that must be upgraded manually after you have upgraded the control plane with \'kubeadm upgrade apply\':\nCOMPONENT   NODE      CURRENT   TARGET\nkubelet     worker1   ' + Sim.VERSION + '   (next minor)\n(simulated output — node upgrades are covered in the Cluster Lifecycle module)\n', stderr: '', code: 0 };
    return { stdout: 'kubeadm is simulated read-only here (version, upgrade plan).\n', stderr: '', code: 0 };
  };
  P.helpText = function () {
    return 'KubeDrill simulator shell — a small bash + kubectl that runs entirely in your browser.\n\n' +
      '  kubectl (alias k)   get describe create apply delete run expose scale set rollout logs exec label annotate taint cordon drain top auth can-i patch edit wait explain api-resources ...\n' +
      '  shell               echo cat ls cd mkdir rm cp mv touch grep sed(s///) head tail wc sort uniq cut awk(print $N) base64 tr\n' +
      '  editing             vi/nano <file> opens the editor; or: cat > f.yaml <<EOF ... EOF\n' +
      '  security/ops        trivy image <img> · etcdctl snapshot save|status · kubeadm version|upgrade plan\n' +
      '  tips                pipes, > >> redirects, $(...) and $VARS work. Tab completes kubectl verbs. Up/Down = history.\n' +
      '                      kubectl apply -f - <<EOF  ...  EOF  also works.\n';
  };

  if (typeof module !== 'undefined' && module.exports) module.exports = Sim;
})(typeof window !== 'undefined' ? window : globalThis);

/* Text utilities for the simulator shell: sort (-r -n -u -k -t), uniq (-c -d -u), awk (a small but real subset), sed address commands (-n, p, d, ranges),
   xargs, tee, seq, column -t and wc/head/tail on files. These are common in CKA/CKAD one-liners such as
   `kubectl get pods -o name | awk -F/ '{print $2}' | sort | uniq -c`. Anything outside the subset says so instead of printing nothing. */
(function (root) {
  'use strict';
  var Sim = root.KL && root.KL.Sim || require('./sim.js'), P = Sim.prototype, run0 = P.runCmd;
  function ok(s) { return { stdout: s === undefined ? '' : s, stderr: '', code: 0 }; }
  function bad(s, c) { return { stdout: '', stderr: s, code: c || 1 }; }
  function lines(t) { t = t || ''; return t === '' ? [] : t.replace(/\n$/, '').split('\n'); }
  function out(ls) { return ls.length ? ls.join('\n') + '\n' : ''; }
  function input(self, name, files, stdin) { // text from the file arguments, or stdin when none; null + message on a missing file
    if (!files.length) return { text: stdin || '' };
    var all = '', k; for (k = 0; k < files.length; k++) { var c = files[k] === '-' ? (stdin || '') : self.readFile(files[k]); if (c === null) return { err: name + ': ' + files[k] + ': No such file or directory\n' }; all += c.replace(/\n?$/, '\n'); }
    return { text: all };
  }
  function fmtNum(n) { if (typeof n !== 'number') return String(n); if (Number.isInteger(n)) return String(n); var s = String(+n.toPrecision(6)); return s; }

  // ── sort ──
  function sortCmd(self, a, stdin) {
    var rev = false, num = false, uniq = false, sep = null, keys = [], files = [], k, m;
    for (k = 0; k < a.length; k++) {
      var x = a[k];
      if ((m = x.match(/^-k(.*)$/))) { keys.push(m[1] !== '' ? m[1] : a[++k]); continue; }
      if ((m = x.match(/^-t(.*)$/))) { sep = m[1] !== '' ? m[1] : a[++k]; continue; }
      if (/^-[rnuhVfbs]+$/.test(x)) { if (x.indexOf('r') >= 0) rev = true; if (x.indexOf('n') >= 0 || x.indexOf('h') >= 0) num = true; if (x.indexOf('u') >= 0) uniq = true; continue; }
      if (x[0] === '-' && x.length > 1) return bad('sort: option not supported by the simulator: ' + x + '\n');
      files.push(x);
    }
    var inp = input(self, 'sort', files, stdin); if (inp.err) return bad(inp.err, 2);
    var ls = lines(inp.text), spec = keys.map(function (kk) { var mm = String(kk).match(/^(\d+)(?:,(\d+))?([nrh]*)$/); return mm ? { from: +mm[1], to: mm[2] ? +mm[2] : +mm[1], n: mm[3].indexOf('n') >= 0 || mm[3].indexOf('h') >= 0, r: mm[3].indexOf('r') >= 0 } : null; });
    if (spec.some(function (z) { return !z; })) return bad('sort: this -k form is not supported by the simulator (use -k N[,M][n][r])\n');
    function keyOf(line, sp) { var parts = sep !== null ? line.split(sep) : line.trim().split(/\s+/); return parts.slice(sp.from - 1, sp.to).join(sep !== null ? sep : ' '); }
    function cmp(x, y, n) { if (n) { var a1 = parseFloat(x), b1 = parseFloat(y); a1 = isNaN(a1) ? 0 : a1; b1 = isNaN(b1) ? 0 : b1; return a1 - b1; } return x < y ? -1 : x > y ? 1 : 0; }
    var dec = ls.map(function (l, i) { return { l: l, i: i }; });
    dec.sort(function (p, q) {
      var r = 0, z;
      for (z = 0; z < spec.length && !r; z++) { r = cmp(keyOf(p.l, spec[z]), keyOf(q.l, spec[z]), spec[z].n || num); if (spec[z].r) r = -r; }
      if (!r && !spec.length) r = cmp(p.l, q.l, num);
      if (!r && spec.length) r = cmp(p.l, q.l, false); // last-resort whole-line comparison, like GNU sort
      if (r && rev) r = -r; return r || p.i - q.i;
    });
    var res = dec.map(function (d) { return d.l; });
    if (uniq) res = res.filter(function (l, i, ar) { return i === 0 || (spec.length ? keyOf(ar[i - 1], spec[0]) !== keyOf(l, spec[0]) : ar[i - 1] !== l); });
    return ok(out(res));
  }
  // ── uniq ──
  function uniqCmd(self, a, stdin) {
    var c = false, d = false, u = false, ic = false, files = [];
    a.forEach(function (x) { if (/^-[cduiD]+$/.test(x)) { c = c || x.indexOf('c') >= 0; d = d || x.indexOf('d') >= 0; u = u || x.indexOf('u') >= 0; ic = ic || x.indexOf('i') >= 0; } else if (x[0] !== '-') files.push(x); });
    var inp = input(self, 'uniq', files.slice(0, 1), stdin); if (inp.err) return bad(inp.err);
    var groups = []; lines(inp.text).forEach(function (l) { var g = groups[groups.length - 1], same = g && (ic ? g.l.toLowerCase() === l.toLowerCase() : g.l === l); if (same) g.n++; else groups.push({ l: l, n: 1 }); });
    if (d) groups = groups.filter(function (g) { return g.n > 1; }); if (u) groups = groups.filter(function (g) { return g.n === 1; });
    return ok(out(groups.map(function (g) { return c ? ('      ' + g.n).slice(-7) + ' ' + g.l : g.l; })));
  }
  // ── awk: [BEGIN{..}] [pattern]{..} [END{..}] with print/printf, assignments, arrays, for (k in a), NR NF $N $NF, substr length toupper tolower int ──
  function awkCmd(self, a, stdin) {
    var FS = null, prog = null, files = [], k, m;
    for (k = 0; k < a.length; k++) { if ((m = a[k].match(/^-F(.*)$/))) FS = m[1] !== '' ? m[1] : a[++k]; else if (a[k] === '-v') { k++; } else if (prog === null) prog = a[k]; else files.push(a[k]); }
    if (prog === null) return bad('usage: awk [-F fs] \'program\' [file ...]\n');
    var inp = input(self, 'awk', files, stdin); if (inp.err) return bad(inp.err);
    var rules = [], pos = 0, src = prog;
    function ws() { while (pos < src.length && /[\s;]/.test(src[pos])) pos++; }
    function block() { var d = 0, st = pos; if (src[pos] !== '{') return null; for (; pos < src.length; pos++) { if (src[pos] === '"') { pos++; while (pos < src.length && src[pos] !== '"') { if (src[pos] === '\\') pos++; pos++; } } else if (src[pos] === '{') d++; else if (src[pos] === '}') { d--; if (!d) { pos++; return src.slice(st + 1, pos - 1); } } } throw new Error('unbalanced braces'); }
    try {
      for (ws(); pos < src.length; ws()) {
        var rest = src.slice(pos), r;
        if ((r = rest.match(/^(BEGIN|END)\s*/))) { pos += r[0].length; rules.push({ kind: r[1], body: block() }); continue; }
        var st0 = pos, d2 = 0, inRe = false, inStr = false; while (pos < src.length && !(src[pos] === '{' && !inRe && !inStr)) { if (src[pos] === '"' && !inRe) inStr = !inStr; else if (src[pos] === '/' && !inStr && (pos === st0 || /[\s(!&|~=]/.test(src[pos - 1]))) inRe = !inRe; else if (src[pos] === '/' && inRe) inRe = false; pos++; } void d2;
        var pat = src.slice(st0, pos).trim(), body = src[pos] === '{' ? block() : 'print';
        rules.push({ kind: 'MAIN', pat: pat, body: body });
      }
    } catch (e) { return bad('awk: could not parse the program: ' + e.message + '\n'); }
    var V = { NR: 0, NF: 0 }, ARR = {}, F = [], outp = '', exitNow = false;
    function toVal(s) { return typeof s === 'string' && /^\s*[-+]?(\d+\.?\d*|\.\d+)([eE][-+]?\d+)?\s*$/.test(s) ? parseFloat(s) : s; }
    function fld(n) { n = Math.floor(+n); return n === 0 ? F[0] : toVal(F[n] === undefined ? '' : F[n]); }
    function setRec(line) { F = [line]; var parts = FS === null ? line.trim().split(/\s+/).filter(function (x) { return x !== ''; }) : (FS.length === 1 && FS !== ' ' ? line.split(FS) : (FS === ' ' ? line.trim().split(/\s+/) : line.split(new RegExp(FS)))); parts.forEach(function (x) { F.push(x); }); V.NF = F.length - 1; }
    // expression → JavaScript
    function compile(expr) {
      var toks = [], i = 0, e = expr, mm;
      while (i < e.length) {
        var ch = e[i];
        if (/\s/.test(ch)) { i++; continue; }
        if (ch === '"') { var j = i + 1, sv = ''; while (j < e.length && e[j] !== '"') { if (e[j] === '\\') { j++; sv += ({ n: '\n', t: '\t' }[e[j]] || e[j]); } else sv += e[j]; j++; } toks.push({ t: 'v', s: JSON.stringify(sv) }); i = j + 1; continue; }
        if ((mm = e.slice(i).match(/^\$NF\b/))) { toks.push({ t: 'v', s: 'fld(V.NF)' }); i += mm[0].length; continue; }
        if ((mm = e.slice(i).match(/^\$(\d+)/))) { toks.push({ t: 'v', s: 'fld(' + mm[1] + ')' }); i += mm[0].length; continue; }
        if (e.slice(i, i + 2) === '$(') { var d = 1, j2 = i + 2; while (j2 < e.length && d) { if (e[j2] === '(') d++; else if (e[j2] === ')') d--; j2++; } toks.push({ t: 'v', s: 'fld(' + compile(e.slice(i + 2, j2 - 1)) + ')' }); i = j2; continue; }
        if ((mm = e.slice(i).match(/^\/((?:[^\/\\]|\\.)*)\//)) && (!toks.length || toks[toks.length - 1].t === 'o')) { toks.push({ t: 'v', s: '(new RegExp(' + JSON.stringify(mm[1]) + ').test(F[0]))' }); i += mm[0].length; continue; }
        if ((mm = e.slice(i).match(/^(\d+\.?\d*|\.\d+)/))) { toks.push({ t: 'v', s: mm[1] }); i += mm[0].length; continue; }
        if ((mm = e.slice(i).match(/^([A-Za-z_]\w*)\s*\(/)) && /^(substr|length|toupper|tolower|int|sprintf)$/.test(mm[1])) { toks.push({ t: 'f', s: 'fn_' + mm[1] }); i += mm[1].length; continue; }
        if ((mm = e.slice(i).match(/^([A-Za-z_]\w*)\s*\(/)) && !/^(substr|length|toupper|tolower|int|sprintf)$/.test(mm[1])) throw new Error('function ' + mm[1] + '() is not supported');
        if ((mm = e.slice(i).match(/^length\b/))) { toks.push({ t: 'v', s: 'fn_length(F[0])' }); i += 6; continue; }
        if ((mm = e.slice(i).match(/^([A-Za-z_]\w*)\[/))) { toks.push({ t: 'v', s: 'arr(' + JSON.stringify(mm[1]) + ')[' }); i += mm[0].length; toks.push({ t: 'ab' }); continue; }
        if ((mm = e.slice(i).match(/^[A-Za-z_]\w*/))) { toks.push({ t: 'v', s: /^(NR|NF)$/.test(mm[0]) ? 'V.' + mm[0] : 'vr(' + JSON.stringify(mm[0]) + ')' }); i += mm[0].length; continue; }
        var op3 = e.slice(i, i + 2);
        if (/^(==|!=|<=|>=|&&|\|\||!~)$/.test(op3)) { toks.push({ t: 'o', s: op3 === '!~' ? '!~' : op3 }); i += 2; continue; }
        if ('+-*/%<>()!~?:,]'.indexOf(ch) >= 0) { toks.push({ t: ch === ')' || ch === ']' ? 'c' : 'o', s: ch }); i++; continue; }
        throw new Error('unsupported syntax near "' + e.slice(i, i + 8) + '"');
      }
      var js = '', prevVal = false;
      toks.forEach(function (t) {
        if (t.t === 'ab') { prevVal = false; return; }
        var isVal = t.t === 'v' || t.t === 'f' || (t.t === 'o' && t.s === '(');
        if (isVal && prevVal && !(t.t === 'o' && t.s === '(' && false)) js += '+""+';
        if (t.t === 'o' && t.s === '~') js += ' ~ '; else js += t.s;
        prevVal = t.t === 'v' || t.t === 'c';
        if (t.t === 'v' && /\[$/.test(t.s)) prevVal = false;
      });
      js = js.replace(/([^\s~!]+?) ~ ([^\s&|]+)/g, 'new RegExp($2).test($1)').replace(/([^\s~]+?) !~ ([^\s&|]+)/g, '!new RegExp($2).test($1)');
      return js;
    }
    var scope = { V: V, fld: fld, F: null, arr: function (n) { return ARR[n] = ARR[n] || {}; }, vr: function (n) { return V[n] === undefined ? '' : V[n]; },
      fn_substr: function (s, st, ln) { s = String(s); st = Math.max(1, Math.floor(st)); return ln === undefined ? s.slice(st - 1) : s.substr(st - 1, Math.floor(ln)); }, fn_length: function (s) { return String(s === undefined ? F[0] : s).length; },
      fn_toupper: function (s) { return String(s).toUpperCase(); }, fn_tolower: function (s) { return String(s).toLowerCase(); }, fn_int: function (n) { return Math.trunc(parseFloat(n) || 0); } };
    function evalJs(js) { var names = Object.keys(scope); var fnc = new Function(names.join(','), 'F', 'return (' + js + ');'); return fnc.apply(null, names.map(function (n) { return n === 'F' ? F : scope[n]; }).concat([F])); }
    function splitTop(s, sepCh) { var parts = [], d = 0, q = false, cur = ''; for (var i = 0; i < s.length; i++) { var c = s[i]; if (c === '"') q = !q; if (!q) { if ('([{'.indexOf(c) >= 0) d++; else if (')]}'.indexOf(c) >= 0) d--; if (c === sepCh && !d) { parts.push(cur); cur = ''; continue; } } cur += c; } parts.push(cur); return parts; }
    function exec(stmts) {
      splitTop(stmts, ';').forEach(function (raw) {
        var st = raw.trim(), mm; if (!st || exitNow) return;
        if (/^\n/.test(raw)) { /* newline-separated statements */ }
        if (st.indexOf('\n') >= 0) { st.split('\n').forEach(function (z) { exec(z); }); return; }
        if ((mm = st.match(/^for\s*\(\s*(\w+)\s+in\s+(\w+)\s*\)\s*([\s\S]*)$/))) { var bodyS = mm[3].trim().replace(/^\{([\s\S]*)\}$/, '$1'); Object.keys(ARR[mm[2]] || {}).forEach(function (key) { V[mm[1]] = key; exec(bodyS); }); return; }
        if ((mm = st.match(/^print(?:f)?\b\s*([\s\S]*)$/)) && !/^(printf)/.test(st)) { var args = mm[1].trim() === '' ? ['$0'] : splitTop(mm[1], ','); outp += args.map(function (z) { z = z.trim(); return z === '$0' ? F[0] : fmtNum(evalJs(compile(z))); }).join(' ') + '\n'; return; }
        if ((mm = st.match(/^printf\s*([\s\S]*)$/))) { var pa = splitTop(mm[1], ','), fmt = String(evalJs(compile(pa[0].trim()))), vals = pa.slice(1).map(function (z) { return evalJs(compile(z.trim())); }), vi = 0; outp += fmt.replace(/%(-?)(\d*)(?:\.(\d+))?([sdif%])/g, function (_, left, w, pr, cv) { if (cv === '%') return '%'; var v = vals[vi++], t2 = cv === 's' ? String(v) : cv === 'f' ? (+v).toFixed(pr === undefined ? 6 : +pr) : String(Math.trunc(+v)); while (w && t2.length < +w) t2 = left ? t2 + ' ' : ' ' + t2; return t2; }); return; }
        if ((mm = st.match(/^([A-Za-z_]\w*)(\[[^\]]*\])?\s*(\+\+|--)$/))) { var tgt0 = mm[2] ? ARR[mm[1]] = ARR[mm[1]] || {} : V, key0 = mm[2] ? String(evalJs(compile(mm[2].slice(1, -1)))) : mm[1]; tgt0[key0] = (+tgt0[key0] || 0) + (mm[3] === '++' ? 1 : -1); return; }
        if ((mm = st.match(/^([A-Za-z_]\w*)(\[([^\]]*)\])?\s*([-+*\/%]?=)\s*([\s\S]+)$/))) { var tgt = mm[2] ? ARR[mm[1]] = ARR[mm[1]] || {} : V, key = mm[2] ? String(evalJs(compile(mm[3]))) : mm[1], val = evalJs(compile(mm[5])), opx = mm[4]; if (opx !== '=') { var cur = +tgt[key] || 0; val = opx === '+=' ? cur + (+val) : opx === '-=' ? cur - val : opx === '*=' ? cur * val : opx === '/=' ? cur / val : cur % val; } tgt[key] = val; return; }
        if (/^next$/.test(st)) { throw { next: true }; } if (/^exit/.test(st)) { exitNow = true; return; }
        evalJs(compile(st));
      });
    }
    try {
      rules.filter(function (r) { return r.kind === 'BEGIN'; }).forEach(function (r) { exec(r.body); });
      var main = rules.filter(function (r) { return r.kind === 'MAIN'; });
      if (main.length) lines(inp.text).forEach(function (line) {
        if (exitNow) return; V.NR++; setRec(line);
        main.forEach(function (r) { try { if (!r.pat || evalJs(compile(r.pat))) exec(r.body); } catch (e) { if (!(e && e.next)) throw e; } });
      }); else if (rules.some(function (r) { return r.kind === 'END'; })) lines(inp.text).forEach(function (line) { V.NR++; setRec(line); });
      rules.filter(function (r) { return r.kind === 'END'; }).forEach(function (r) { exec(r.body); });
    } catch (e) { return bad('awk: ' + (e.message || 'could not run this program') + ' (the simulator supports a subset of awk)\n'); }
    return ok(outp);
  }
  // ── sed address commands: -n, p, d, N, N,M, /re/, $ ; anything else goes to the original sed ──
  function sedCmd(self, a, stdin, orig) {
    var quiet = false, scripts = [], files = [], inplace = false, k;
    for (k = 0; k < a.length; k++) { var x = a[k]; if (x === '-n') quiet = true; else if (x === '-e') scripts.push(a[++k]); else if (/^-i/.test(x)) inplace = true; else if (x === '-E' || x === '-r') { /* ignored */ } else if (x[0] === '-' && x.length > 1) return orig(); else if (!scripts.length) scripts.push(x); else files.push(x); }
    var cmds = scripts.join('\n').split(/\n|;(?=\s*(?:\d|\/|\$))/), addrRe = /^\s*(\$|\d+|\/(?:[^\/\\]|\\.)*\/)?(?:\s*,\s*(\$|\d+|\/(?:[^\/\\]|\\.)*\/))?\s*([pd=])\s*$/;
    if (inplace || !cmds.every(function (c) { return addrRe.test(c); })) return orig();
    var inp = input(self, 'sed', files, stdin); if (inp.err) return bad(inp.err);
    var ls = lines(inp.text), res = [], parsed = cmds.map(function (c) { var m = c.match(addrRe); return { a: m[1], b: m[2], c: m[3], on: false }; });
    function hit(ad, n, line) { if (ad === '$') return n === ls.length; if (/^\d+$/.test(ad)) return n === +ad; return new RegExp(ad.slice(1, -1)).test(line); }
    ls.forEach(function (line, i) {
      var n = i + 1, del = false, pr = 0;
      parsed.forEach(function (p) {
        var sel; if (!p.a) sel = true; else if (!p.b) sel = hit(p.a, n, line); else { if (p.on) { sel = true; if (hit(p.b, n, line) || (/^\d+$/.test(p.b) && n >= +p.b)) p.on = false; } else if (hit(p.a, n, line)) { sel = true; p.on = !(hit(p.b, n, line) && /^\d+$/.test(p.b) === false ? false : (/^\d+$/.test(p.b) && n >= +p.b)); } else sel = false; }
        if (!sel) return; if (p.c === 'd') del = true; else if (p.c === 'p') pr++; else if (p.c === '=') res.push(String(n));
      });
      if (!quiet && !del) res.push(line); for (var z = 0; z < pr; z++) res.push(line);
    });
    return ok(out(res));
  }
  P.runCmd = function (w, stdin) {
    var c = w && w[0], a = w ? w.slice(1) : [], self = this, files;
    switch (c) {
      case 'sort': return sortCmd(this, a, stdin);
      case 'uniq': return uniqCmd(this, a, stdin);
      case 'awk': case 'gawk': return awkCmd(this, a, stdin);
      case 'sed': return sedCmd(this, a, stdin, function () { return run0.call(self, w, stdin); });
      case 'seq': { var nums = a.filter(function (x) { return /^-?\d+$/.test(x); }).map(Number); if (!nums.length) return bad('seq: missing operand\n'); var from = nums.length > 1 ? nums[0] : 1, step = nums.length === 3 ? nums[1] : 1, to = nums[nums.length - 1], r = []; if (!step) return bad('seq: invalid zero increment\n'); for (var q = from; step > 0 ? q <= to : q >= to; q += step) r.push(q); return ok(out(r.map(String))); }
      case 'tee': { files = a.filter(function (x) { return x[0] !== '-'; }); var app = a.indexOf('-a') >= 0; files.forEach(function (f) { self.writeFile(f, stdin || '', app); }); return ok(stdin || ''); }
      case 'xargs': {
        var n = 0, I = null, pre = [], k = 0, noRun = false; while (k < a.length && a[k][0] === '-') { if (a[k] === '-n') n = parseInt(a[++k], 10); else if (/^-n\d+$/.test(a[k])) n = parseInt(a[k].slice(2), 10); else if (a[k] === '-I') I = a[++k]; else if (/^-I.+/.test(a[k])) I = a[k].slice(2); else if (a[k] === '-r' || a[k] === '--no-run-if-empty') noRun = true; k++; }
        pre = a.slice(k); if (!pre.length) pre = ['echo']; var items = I ? lines(stdin) : String(stdin || '').split(/\s+/).filter(Boolean); if (!items.length && noRun) return ok('');
        var outS = '', errS = '', code = 0, batches = [];
        if (I) items.forEach(function (it) { batches.push(pre.map(function (t) { return t.split(I).join(it); })); }); else if (n) { for (var b = 0; b < items.length; b += n) batches.push(pre.concat(items.slice(b, b + n))); } else batches.push(pre.concat(items));
        batches.forEach(function (cmd) { var r = self.runCmd(cmd, ''); outS += r.stdout || ''; errS += r.stderr || ''; code = r.code || code; });
        return { stdout: outS, stderr: errS, code: code };
      }
      case 'column': { if (a.indexOf('-t') < 0) return bad('column: the simulator supports only column -t\n'); var rows = lines(stdin).map(function (l) { return l.trim().split(/\s+/); }), wd = []; rows.forEach(function (r) { r.forEach(function (cell, i) { wd[i] = Math.max(wd[i] || 0, cell.length); }); }); return ok(out(rows.map(function (r) { return r.map(function (cell, i) { return i === r.length - 1 ? cell : (cell + new Array(wd[i] + 3).join(' ')).slice(0, wd[i] + 2); }).join(''); }))); }
      case 'wc': { files = a.filter(function (x) { return x[0] !== '-'; }); if (!files.length) return run0.call(this, w, stdin); var fl = a.filter(function (x) { return x[0] === '-'; }).join(''), res = [], tot = [0, 0, 0]; for (var f = 0; f < files.length; f++) { var t = this.readFile(files[f]); if (t === null) return bad('wc: ' + files[f] + ': No such file or directory\n'); var cnt = [lines(t).length, t.split(/\s+/).filter(Boolean).length, t.length]; tot = tot.map(function (v, i) { return v + cnt[i]; }); var cols = /l/.test(fl) || /w/.test(fl) || /c/.test(fl) ? [/l/.test(fl) ? cnt[0] : null, /w/.test(fl) ? cnt[1] : null, /c/.test(fl) ? cnt[2] : null].filter(function (v) { return v !== null; }) : cnt; res.push(cols.join(' ') + ' ' + files[f]); } return ok(out(res)); }
      case 'watch': return bad('watch: not available in the simulator. Use `kubectl get <resource> -w`, or run the command again.\n', 127);
    }
    return run0.apply(this, arguments);
  };
})(typeof window !== 'undefined' ? window : globalThis);
