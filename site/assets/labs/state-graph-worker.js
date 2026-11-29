// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The state-graph builder's breadth-first search, off the page's thread
// (AUTHORING.md §7.11: "a hand-written parser feeds a BFS in a Web Worker,
// capped at 50,000 states"). It receives a state-graph-model/1 table and posts
// back Tier A shaped data. No eval: state-graph-core.js interprets a closed grammar.

import { run, STATE_CAP } from './state-graph-core.js';

self.onmessage = (e) => {
  const { seq, model } = e.data || {};
  try {
    const { compiled, data } = run(model, { cap: STATE_CAP });
    self.postMessage({ seq, ok: compiled.ok, errors: compiled.errors, blanks: compiled.blanks, data });
  } catch (err) {
    self.postMessage({ seq, ok: false, errors: [{ path: 'model', msg: String(err && err.message || err) }], blanks: [], data: null });
  }
};
