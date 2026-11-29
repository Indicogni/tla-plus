// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Interleaving Explorer (AUTHORING.md §9.3, §9.4). TLC's state graph, unfolded
// lazily into a tree of runs from the initial state: every path is one
// interleaving, every leaf is where a run ends. At most 64 leaves are unfolded
// at a time, with "show more". A leaf is marked bad only when TLC itself
// evaluated the mark (a lab_bad_<Name> ALIAS field, see site/lib/labgen.mjs);
// the browser never evaluates a property.
//
// Keyboard (tree pattern): Up/Down move, Right opens or goes to the first
// child, Left closes or goes to the parent, Enter or Space toggles, Home/End
// jump, "/" focuses Find.

const LEAF_BUDGET = 64;

export function mount(fig, data, api) {
  const { h, announce, fmt } = api;
  const byId = new Map(data.states.map((s) => [s.id, s]));
  const succ = new Map();
  for (const e of data.edges) {
    if (e.from === e.to) continue; // a self-loop changes nothing: not a step of a run
    if (!succ.has(e.from)) succ.set(e.from, []);
    const list = succ.get(e.from);
    if (!list.some((x) => x.to === e.to && x.action === e.action)) list.push({ to: e.to, action: e.action });
  }
  const kidsOf = (id) => succ.get(id) || [];
  const bad = data.bad && typeof data.bad === 'object' ? data.bad : null;
  const badNames = (id) => (bad ? Object.keys(bad).filter((n) => Array.isArray(bad[n]) && bad[n].includes(id)) : []);

  /* ---------- graph arithmetic (counts of TLC's own graph, not verdicts) ---------- */
  const order = topo();
  const acyclic = order !== null;
  const leafMemo = new Map();
  function leaves(id) {
    if (!acyclic) return null;
    if (leafMemo.has(id)) return leafMemo.get(id);
    const k = kidsOf(id);
    const n = k.length ? k.reduce((a, c) => a + leaves(c.to), 0) : 1;
    leafMemo.set(id, n);
    return n;
  }
  const pathsTo = new Map();
  if (acyclic) {
    for (const id of data.init) pathsTo.set(id, 1);
    for (const id of order) for (const c of kidsOf(id)) pathsTo.set(c.to, (pathsTo.get(c.to) || 0) + (pathsTo.get(id) || 0));
  }
  function topo() {
    const indeg = new Map(data.states.map((s) => [s.id, 0]));
    for (const [, ks] of succ) for (const c of ks) indeg.set(c.to, (indeg.get(c.to) || 0) + 1);
    const q = data.states.filter((s) => !indeg.get(s.id)).map((s) => s.id);
    const out = [];
    while (q.length) { const id = q.shift(); out.push(id); for (const c of kidsOf(id)) { indeg.set(c.to, indeg.get(c.to) - 1); if (!indeg.get(c.to)) q.push(c.to); } }
    return out.length === data.states.length ? out : null;
  }

  /* ---------- value diffs, one level deep ---------- */
  function diff(a, b) {
    const out = [];
    for (const v of data.vars) {
      const x = a.v[v], y = b.v[v];
      if (fmt(x) === fmt(y)) continue;
      if (x && y && x.seq && y.seq && x.seq.length === y.seq.length) {
        x.seq.forEach((xi, i) => { if (fmt(xi) !== fmt(y.seq[i])) out.push([`${v}[${i + 1}]`, fmt(xi), fmt(y.seq[i])]); });
      } else if (x && y && x.fn && y.fn && x.fn.length === y.fn.length && x.fn.every(([k], i) => fmt(k) === fmt(y.fn[i][0]))) {
        x.fn.forEach(([k, xi], i) => { if (fmt(xi) !== fmt(y.fn[i][1])) out.push([`${v}[${fmt(k)}]`, fmt(xi), fmt(y.fn[i][1])]); });
      } else if (x && y && x.rec && y.rec) {
        for (const f of Object.keys(y.rec)) if (fmt(x.rec[f] ?? null) !== fmt(y.rec[f])) out.push([`${v}.${f}`, x.rec[f] === undefined ? '(none)' : fmt(x.rec[f]), fmt(y.rec[f])]);
      } else out.push([v, fmt(x), fmt(y)]);
    }
    return out;
  }

  /* ---------- tree ---------- */
  const tree = h('ul', { class: 'iv-tree', role: 'tree', 'aria-label': 'Every interleaving, as a tree of runs from the initial state' });
  const nodes = []; // every rendered node, in creation order
  let focused = null;
  let budget = LEAF_BUDGET;

  function makeNode(id, action, parent) {
    const ancestors = new Set();
    for (let p = parent; p; p = p.parent) ancestors.add(p.id);
    const loop = ancestors.has(id);
    const n = { id, action, parent, depth: parent ? parent.depth + 1 : 1, kids: null, open: false, loop, leaf: loop || !kidsOf(id).length };
    const st = byId.get(id);
    const marks = badNames(id);
    const row = h('div', { class: 'iv-row' });
    const glyph = n.loop ? '↩' : n.leaf ? (marks.length ? '✗' : '◆') : '▸';
    row.append(h('span', { class: `iv-g${n.leaf && marks.length ? ' bad' : ''}`, 'aria-hidden': 'true', text: glyph }));
    row.append(h('span', { class: 'iv-act', text: parent ? action : 'Start' }));
    if (parent) {
      const d = diff(byId.get(parent.id), st);
      row.append(h('span', { class: 'iv-diff' }, d.length ? d.map(([k, x, y], i) => [i ? ', ' : '', h('span', { class: 'tt-name', text: k }), ` ${x} `, h('span', { 'aria-hidden': 'true', text: '→' }), h('span', { class: 'vh', text: 'becomes' }), ` ${y}`]).flat() : 'no change'));
    } else {
      row.append(h('span', { class: 'iv-diff', text: data.vars.map((v) => `${v} = ${fmt(st.v[v])}`).join(', ') }));
    }
    row.append(h('span', { class: 'iv-id', title: `TLC's state ${id}` }, h('span', { 'aria-hidden': 'true', text: `s${id}` }), h('span', { class: 'vh', text: `state ${id}` })));
    const li = h('li', { role: 'treeitem', 'aria-level': String(n.depth), tabindex: '-1', class: n.leaf ? 'iv-leaf' : 'iv-node', 'data-id': String(id) }, row);
    if (n.loop) {
      li.append(h('p', { class: 'iv-end', text: `Back to state ${id}, which this run already passed through. The run can go round again.` }));
    } else if (n.leaf) {
      const end = h('p', { class: 'iv-end' }, h('span', { class: 'lbl', text: 'Run ends ' }), data.vars.map((v) => `${v} = ${fmt(st.v[v])}`).join(' · '));
      if (marks.length) end.append(' ', h('span', { class: 'iv-bad' }, h('span', { 'aria-hidden': 'true', text: '✗ ' }), `bad: ${marks.join(', ')} holds here (evaluated by TLC)`));
      li.append(end);
    } else li.setAttribute('aria-expanded', 'false');
    row.addEventListener('click', () => { setFocus(n); if (!n.leaf) toggle(n); });
    n.li = li;
    n.row = row;
    nodes.push(n);
    return n;
  }

  function expand(n) {
    if (n.leaf || n.open) return;
    if (!n.kids) {
      n.kids = kidsOf(n.id).map((c) => makeNode(c.to, c.action, n));
      n.group = h('ul', { role: 'group' }, n.kids.map((k) => k.li));
      n.li.append(n.group);
    }
    n.group.hidden = false;
    n.open = true;
    n.li.setAttribute('aria-expanded', 'true');
    n.row.firstChild.textContent = '▾';
  }
  function collapse(n) {
    if (n.leaf || !n.open) return;
    n.group.hidden = true;
    n.open = false;
    n.li.setAttribute('aria-expanded', 'false');
    n.row.firstChild.textContent = '▸';
  }
  function toggle(n) {
    if (n.open) { collapse(n); announce(fig, `Closed. ${say(n)}`); } else { expand(n); announce(fig, `${n.kids.length} ${n.kids.length === 1 ? 'branch' : 'branches'}: ${n.kids.map((k) => k.action).join(', ')}.`); }
  }

  const visible = () => {
    const out = [];
    const walk = (n) => { out.push(n); if (n.open) n.kids.forEach(walk); };
    roots.forEach(walk);
    return out;
  };
  const shownLeaves = () => visible().filter((n) => n.leaf).length;

  /** Unfold in tree order until `budget` leaves are showing. Returns leaves left folded. */
  function expandAll() {
    let shown = shownLeaves();
    const visit = (n) => {
      if (n.leaf) return;
      if (!n.open) {
        const leafKids = kidsOf(n.id).filter((c) => !kidsOf(c.to).length).length;
        if (shown + leafKids > budget) return; // leave it folded: it would pass the budget
        expand(n);
        shown += n.kids.filter((k) => k.leaf).length;
      }
      n.kids.forEach(visit);
    };
    roots.forEach(visit);
    return acyclic ? totalLeaves - shownLeaves() : null;
  }

  function say(n) {
    const p = [];
    for (let x = n; x && x.parent; x = x.parent) p.unshift(x.action);
    const many = acyclic && (pathsTo.get(n.id) || 0) > 1 ? ` TLC's state ${n.id} is reached by ${pathsTo.get(n.id)} different paths; the others show it too.` : '';
    const st = byId.get(n.id);
    const what = n.leaf && !n.loop ? ` Run ends with ${data.vars.map((v) => `${v} = ${fmt(st.v[v])}`).join(', ')}.${badNames(n.id).length ? ` Marked bad by TLC: ${badNames(n.id).join(', ')}.` : ''}` : '';
    return `${p.length ? `After ${p.join(', ')}.` : 'The initial state.'}${what}${many}`;
  }

  function setFocus(n, move = true) {
    if (focused) focused.li.tabIndex = -1;
    focused = n;
    n.li.tabIndex = 0;
    if (move) n.li.focus();
    nodes.forEach((x) => x.row.classList.toggle('same', x !== n && x.id === n.id));
    announce(fig, say(n));
  }

  // Keep the roving tabindex in step with focus that arrives by mouse or script.
  tree.addEventListener('focusin', (e) => {
    const n = nodes.find((x) => x.li === e.target);
    if (n && n !== focused) setFocus(n, false);
  });
  tree.addEventListener('keydown', (e) => {
    if (!focused || e.altKey || e.ctrlKey || e.metaKey) return;
    const vis = visible();
    const i = vis.indexOf(focused);
    let next = null;
    switch (e.key) {
      case 'ArrowDown': next = vis[i + 1]; break;
      case 'ArrowUp': next = vis[i - 1]; break;
      case 'Home': next = vis[0]; break;
      case 'End': next = vis[vis.length - 1]; break;
      case 'ArrowRight': if (!focused.leaf && !focused.open) { expand(focused); announce(fig, `Opened: ${focused.kids.length} branches.`); } else if (focused.open) next = focused.kids[0]; break;
      case 'ArrowLeft': if (focused.open) { collapse(focused); announce(fig, 'Closed.'); } else next = focused.parent; break;
      case 'Enter': case ' ': if (!focused.leaf) toggle(focused); break;
      case '/': find.focus(); break;
      default: return;
    }
    e.preventDefault();
    if (next) setFocus(next);
  });

  /* ---------- toolbar ---------- */
  const expandB = h('button', { type: 'button', class: 'btn', text: 'Expand all' });
  const collapseB = h('button', { type: 'button', class: 'btn', text: 'Collapse all' });
  const countB = h('button', { type: 'button', class: 'btn', text: 'Check my count' });
  const moreB = h('button', { type: 'button', class: 'btn', hidden: true });
  const find = h('input', { type: 'search', class: 'num-in iv-find', id: `${fig.id}-find`, placeholder: 'balance = 70', autocomplete: 'off' });
  const findL = h('label', { class: 'lbl', for: find.id, text: 'Find' });
  const count = h('p', { class: 'iv-count', hidden: true });
  const legend = h('p', { class: 'iv-legend' },
    h('span', {}, h('span', { class: 'iv-g', 'aria-hidden': 'true', text: '▸' }), ' a state with more steps after it'),
    h('span', {}, h('span', { class: 'iv-g', 'aria-hidden': 'true', text: '◆' }), ' a leaf: the run ends'),
    bad ? h('span', {}, h('span', { class: 'iv-g bad', 'aria-hidden': 'true', text: '✗' }), ` a leaf TLC marked bad (${Object.keys(bad).join(', ')})`) : null,
    h('span', {}, h('span', { class: 'iv-id', 'aria-hidden': 'true', text: 's7' }), ' TLC’s number for the state'));
  const noMarks = bad ? null : h('p', { class: 'iv-note muted small', text: 'No leaf is marked good or bad: judge each run’s end by its values.' });

  const roots = data.init.map((id) => makeNode(id, '', null));
  tree.append(...roots.map((r) => r.li));
  const totalLeaves = acyclic ? data.init.reduce((a, id) => a + leaves(id), 0) : null;

  function updateMore(left) {
    moreB.hidden = !left;
    if (left) moreB.textContent = `Show ${Math.min(LEAF_BUDGET, left)} more leaves (${left} still folded)`;
  }
  expandB.addEventListener('click', () => {
    budget = Math.max(budget, LEAF_BUDGET);
    const left = expandAll();
    updateMore(left);
    announce(fig, left ? `Showing ${shownLeaves()} leaves. ${left} more are folded; use Show more.` : `Everything is unfolded: ${shownLeaves()} leaves showing.`);
  });
  moreB.addEventListener('click', () => { budget += LEAF_BUDGET; const left = expandAll(); updateMore(left); announce(fig, `Showing ${shownLeaves()} leaves.`); });
  collapseB.addEventListener('click', () => { nodes.forEach(collapse); budget = LEAF_BUDGET; updateMore(0); setFocus(roots[0], false); announce(fig, 'Everything is folded back to the initial state.'); });
  countB.addEventListener('click', () => {
    count.hidden = false;
    if (!acyclic) { count.textContent = 'This graph has cycles, so its runs never end and cannot be counted as leaves.'; return; }
    const ends = new Set(data.states.filter((s) => !kidsOf(s.id).length).map((s) => s.id));
    let txt = `TLC’s graph unfolds into ${totalLeaves} leaves: ${totalLeaves} complete runs. They end in ${ends.size} distinct ${ends.size === 1 ? 'state' : 'states'}.`;
    if (bad) {
      for (const name of Object.keys(bad)) {
        const n = [...ends].filter((id) => bad[name].includes(id)).reduce((a, id) => a + (pathsTo.get(id) || 0), 0);
        txt += ` ${n} of the runs end in a state where TLC found ${name} true.`;
      }
    }
    count.textContent = txt;
    announce(fig, txt);
  });
  find.addEventListener('input', () => {
    const q = find.value.trim().toLowerCase();
    let n = 0;
    for (const x of nodes) {
      const hit = !!q && x.li.isConnected && !x.li.closest('[hidden]') && (x.row.textContent + ' ' + (x.li.querySelector(':scope > .iv-end')?.textContent || '')).toLowerCase().includes(q);
      x.row.classList.toggle('hit', hit);
      if (hit) n++;
    }
    announce(fig, q ? `${n} of the rows showing match “${find.value.trim()}”.` : 'Find cleared.');
  });
  find.addEventListener('keydown', (e) => { if (e.key === 'Escape') { find.value = ''; find.dispatchEvent(new Event('input')); if (focused) focused.li.focus(); } });

  const live = h('div', { class: 'lab-live iv' },
    h('div', { class: 'lab-ctl' }, expandB, collapseB, countB, h('span', { class: 'iv-f' }, findL, find)),
    legend, noMarks, tree, h('p', { class: 'tt-row' }, moreB), count);
  fig.querySelector('.lab-static').replaceWith(live);
  setFocus(roots[0], false);
  expand(roots[0]);
  announce(fig, `The tree starts at the initial state with ${roots[0].kids.length} branches. Arrow keys move; Right opens a branch.`);
}
