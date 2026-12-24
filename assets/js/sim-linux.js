/* Linux essentials for the simulator (LFCS-style labs): find, ln -s, tar (a virtual archive), and file arguments for cut, head and tail.
   A teaching model: no real filesystem, no timestamps, no permissions on archives. Sizes and ages are not simulated. */
(function (root) {
  'use strict';
  var Sim = root.KL && root.KL.Sim || require('./sim.js'), P = Sim.prototype;
  function out(s, c) { return { stdout: s, stderr: '', code: c || 0 }; } function err(s, c) { return { stdout: '', stderr: s, code: c || 1 }; }
  function F(s) { return s.flags || (s.flags = {}); }
  function glob(p) { return new RegExp('^' + p.replace(/[.+^${}()|[\]\\]/g, '\\$&').replace(/\*/g, '.*').replace(/\?/g, '.') + '$'); }
  function allUnder(s, base) { // files and directories below base (including base)
    var seen = {}, pre = base === '/' ? '/' : base + '/'; seen[base] = 'd';
    Object.keys(s.fs).forEach(function (k) {
      if (k === base) { seen[k] = 'f'; return; }
      if (k.indexOf(pre) !== 0) return; var parts = k.slice(pre.length).split('/'), cur = base;
      parts.forEach(function (x, i) { cur = (cur === '/' ? '' : cur) + '/' + x; if (i < parts.length - 1) seen[cur] = 'd'; else if (x !== '.keep') seen[cur] = 'f'; });
    });
    return seen;
  }
  var prev = P.runCmd;
  P.runCmd = function (w, stdin) {
    var c = w && w[0], a = w ? w.slice(1) : [], self = this, f = F(this);
    if (c === 'find') {
      var base = '.', i = 0; if (a.length && a[0][0] !== '-') { base = a[0]; i = 1; }
      var nm = null, ty = null, ex = null;
      for (; i < a.length; i++) { if (a[i] === '-name') nm = a[++i]; else if (a[i] === '-iname') nm = '(?i)' + a[++i]; else if (a[i] === '-type') ty = a[++i]; else if (a[i] === '-maxdepth' || a[i] === '-mindepth') i++; else if (a[i] === '-print') continue; else return err('find: simulator supports -name, -iname and -type only\n'); }
      var ab = this.abs(base); if (!(ab in this.fs) && !this.isDir(ab)) return err("find: '" + base + "': No such file or directory\n", 1);
      var seen = allUnder(this, ab), re = nm ? new RegExp(nm.indexOf('(?i)') === 0 ? glob(nm.slice(4)).source : glob(nm).source, nm.indexOf('(?i)') === 0 ? 'i' : '') : null, lines = [];
      Object.keys(seen).sort().forEach(function (p) { var t = seen[p]; if (ty && ty !== t) return; if (re && !re.test(p.split('/').pop())) return; lines.push(base === '.' || base[0] !== '/' ? '.' + (p === ab ? '' : p.slice(ab.length)) : p); });
      return out(lines.length ? lines.join('\n') + '\n' : '');
    }
    if (c === 'ln') {
      var sym = a.indexOf('-s') >= 0 || a.indexOf('-sf') >= 0, args = a.filter(function (x) { return x[0] !== '-'; });
      if (args.length < 2) return err("ln: missing file operand\n"); var tgt = args[0], lnk = this.abs(args[1]);
      if (!sym) { var body = this.readFile(tgt); if (body === null) return err("ln: failed to access '" + tgt + "': No such file or directory\n"); this.fs[lnk] = body; this.changed(); return out(''); }
      f.links = f.links || {}; f.links[lnk] = this.abs(tgt); this.fs[lnk] = this.readFile(tgt) === null ? '' : this.readFile(tgt); this.changed(); return out('');
    }
    if (c === 'readlink') { var q = a.filter(function (x) { return x[0] !== '-'; })[0], L = f.links && f.links[this.abs(q || '')]; return L ? out(L + '\n') : err('', 1); }
    if (c === 'tar') {
      var fl = a[0] || '', fi = a.indexOf('-f') >= 0 ? a.indexOf('-f') + 1 : -1, rest;
      var mk = /^-?[a-z]*c/.test(fl) && !/^-?[a-z]*[xt]/.test(fl), ls = /^-?[a-z]*t/.test(fl), xt = /^-?[a-z]*x/.test(fl);
      var archive = fi >= 0 ? a[fi] : a[1], srcs = a.filter(function (x, ix) { return ix > 0 && x[0] !== '-' && x !== archive && !(fi >= 0 && ix === fi); });
      var cIdx = a.indexOf('-C'), dest = cIdx >= 0 ? a[cIdx + 1] : null; if (dest) srcs = srcs.filter(function (x) { return x !== dest; });
      if (/f/.test(fl) && fi < 0) { archive = a[1]; srcs = a.slice(2).filter(function (x) { return x[0] !== '-' && x !== dest; }); }
      if (!archive) return err('tar: Refusing to read archive contents from terminal (missing -f option)\n', 2);
      f.tar = f.tar || {};
      if (mk) {
        if (!srcs.length) return err('tar: Cowardly refusing to create an empty archive\n', 2);
        var items = {}, msgs = ''; srcs.forEach(function (sx) { var s0 = self.abs(sx); if (!(s0 in self.fs) && !self.isDir(s0)) { msgs += "tar: " + sx + ': Cannot stat: No such file or directory\n'; return; } var u = allUnder(self, s0); Object.keys(u).forEach(function (p) { items[p] = u[p] === 'f' ? self.fs[p] : null; }); });
        f.tar[this.abs(archive)] = items; this.fs[this.abs(archive)] = '[tar archive: ' + Object.keys(items).length + ' entries]'; this.changed();
        return { stdout: /v/.test(fl) ? Object.keys(items).map(function (p) { return p.replace(/^\//, ''); }).join('\n') + '\n' : '', stderr: msgs ? msgs + 'tar: Exiting with failure status due to previous errors\n' : '', code: msgs ? 2 : 0 };
      }
      var A = f.tar[this.abs(archive)]; if (!A) return err('tar: ' + archive + ': Cannot open: No such file or directory\n', 2);
      if (ls) return out(Object.keys(A).sort().map(function (p) { return p.replace(/^\//, '') + (A[p] === null ? '/' : ''); }).join('\n') + '\n');
      if (xt) { var base2 = dest ? this.abs(dest) : this.abs('.'); Object.keys(A).forEach(function (p) { var np = (base2 === '/' ? '' : base2) + p; if (A[p] === null) self.fs[np + '/.keep'] = ''; else self.fs[np] = A[p]; }); this.changed(); return out(''); }
    }
    if ((c === 'cut' || c === 'head' || c === 'tail') && (stdin === undefined || stdin === null || stdin === '')) {
      var fargs = a.filter(function (x, ix) { return x[0] !== '-' && !(a[ix - 1] === '-n' || a[ix - 1] === '-d' || a[ix - 1] === '-f') && !/^\d+$/.test(x); });
      if (fargs.length) { var txt = this.readFile(fargs[fargs.length - 1]); if (txt === null) return err(c + ': ' + fargs[fargs.length - 1] + ': No such file or directory\n'); return prev.call(this, [c].concat(a.filter(function (x) { return x !== fargs[fargs.length - 1]; })), txt); }
    }
    if ((c === 'head' || c === 'tail') && a.some(function (x) { return /^-n\d+$/.test(x); })) return prev.call(this, [c].concat(a.map(function (x) { var m = /^-n(\d+)$/.exec(x); return m ? '-' + m[1] : x; })), stdin);
    return prev.call(this, w, stdin);
  };
})(typeof window !== 'undefined' ? window : globalThis);
