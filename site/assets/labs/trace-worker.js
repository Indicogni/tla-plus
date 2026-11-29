// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Trace Theater's parsing worker (AUTHORING.md §9.4). The page posts either
// { file } (a File the learner picked or dropped) or { text } (pasted text);
// the worker reads at most 5 MB, parses it with trace-parse.js and posts back
// the plain-data trace model. Nothing leaves the browser: no fetch, no upload.

import { parseTrace, MAX_BYTES } from './trace-parse.js';

self.onmessage = async (e) => {
  const msg = e.data || {};
  let out;
  try {
    let text;
    if (msg.file && typeof msg.file.size === 'number') {
      if (msg.file.size > MAX_BYTES) out = { ok: false, error: `The file is larger than ${MAX_BYTES / 1024 / 1024} MB. Save only the part of TLC's output that holds the trace.` };
      else text = await msg.file.slice(0, MAX_BYTES).text();
    } else if (typeof msg.text === 'string') text = msg.text;
    else out = { ok: false, error: 'Nothing to read.' };
    if (!out) out = parseTrace(text);
  } catch (err) {
    out = { ok: false, error: `The file could not be read (${String(err && err.message ? err.message : err).slice(0, 160)}).` };
  }
  self.postMessage(out);
};
