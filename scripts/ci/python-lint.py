#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# Python lint for course implementations (AUTHORING §7.12). Standard library only; Python 3.10+.
#
#   python3 -I scripts/ci/python-lint.py
#
# Every tracked .py file outside scripts/ci/ is parsed with the Python 3.10 grammar and checked:
#   - imports only from the standard library or from a module next to the file;
#   - no import of socket, subprocess, urllib, http, ftplib, ssl, ctypes, multiprocessing
#     (nor asyncio, importlib, or the network/process helpers they wrap);
#   - no os.system, os.exec*, os.spawn*, os.popen, os.fork*; no eval, exec, compile, __import__;
#   - no open() unless its first argument is a string literal under .tla-out/;
#   - no threads (threading, _thread, concurrent) in chapter 14 or in the capstones' impl/.
# scripts/selftest/scratch/validate-lint/ holds code the engine's own lint must refuse; this lint
# must refuse it too, so a clean result there is reported as an error.
# Uses the AST rather than regular expressions, so it complements the engine's line lint.

import ast
import os
import subprocess  # noqa: the lint itself runs git; the rules apply to course code, not to this file
import sys

ROOT = os.environ.get("CI_LINT_ROOT") or os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
BANNED_MODULES = {"socket", "subprocess", "urllib", "http", "ftplib", "ssl", "ctypes", "multiprocessing",
                  "asyncio", "importlib", "smtplib", "telnetlib", "poplib", "imaplib", "xmlrpc", "webbrowser",
                  "socketserver", "pty", "signal"}
THREAD_MODULES = {"threading", "_thread", "concurrent"}
BANNED_OS = ("system", "popen", "exec", "spawn", "fork", "kill", "startfile")
BANNED_CALLS = {"eval", "exec", "compile", "__import__"}
MUST_FAIL = "scripts/selftest/scratch/validate-lint/"


def tracked_py():
    out = subprocess.run(["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", "*.py"],
                         cwd=ROOT, capture_output=True, check=True).stdout.decode()
    return sorted(p for p in out.split("\0") if p and not p.startswith("scripts/ci/") and os.path.isfile(os.path.join(ROOT, p)))


def lint(path):
    problems = []
    full = os.path.join(ROOT, path)
    with open(full, encoding="utf-8") as fh:  # the lint reads course files; course code may not
        src = fh.read()
    try:
        tree = ast.parse(src, filename=path, feature_version=(3, 10))
    except SyntaxError as e:
        return [(e.lineno or 1, f"does not parse as Python 3.10: {e.msg}")]
    # Local modules: .py files and packages next to the file or one folder down (an implementation
    # may put a module the learner opts into, such as agent-handoff/, on sys.path).
    base = os.path.dirname(full)
    here = set()
    for d in [base] + [os.path.join(base, n) for n in os.listdir(base) if os.path.isdir(os.path.join(base, n))]:
        for n in os.listdir(d):
            if n.endswith(".py"):
                here.add(os.path.splitext(n)[0])
            elif os.path.isdir(os.path.join(d, n)):
                here.add(n)
    stdlib = set(getattr(sys, "stdlib_module_names", ()))
    no_threads = path.startswith("chapters/14-") or (path.startswith("capstones/") and "/impl/" in path)

    # Imports inside `try: ... except ImportError:` are optional (a learner copies the module in).
    optional = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Try) and any(
                isinstance(h.type, ast.Name) and h.type.id in ("ImportError", "ModuleNotFoundError") for h in node.handlers):
            for sub in node.body:
                for n in ast.walk(sub):
                    if isinstance(n, (ast.Import, ast.ImportFrom)):
                        optional.add(id(n))

    def check_module(name, line, node=None):
        top = name.split(".")[0]
        if top in BANNED_MODULES:
            problems.append((line, f"imports {name}: network, process or dynamic-import access is not allowed"))
        elif top in THREAD_MODULES and no_threads:
            problems.append((line, f"imports {name}: threads are not allowed here (the scheduler is single-threaded)"))
        elif stdlib and top not in stdlib and top not in here and id(node) not in optional:
            problems.append((line, f"imports {name}: not in the standard library and not a module next to this file"))

    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for a in node.names:
                check_module(a.name, node.lineno, node)
        elif isinstance(node, ast.ImportFrom):
            if node.level == 0 and node.module:
                check_module(node.module, node.lineno, node)
            if node.module == "os":
                for a in node.names:
                    if a.name.startswith(BANNED_OS):
                        problems.append((node.lineno, f"imports os.{a.name}: starts or signals processes"))
        elif isinstance(node, ast.Call):
            fn = node.func
            if isinstance(fn, ast.Name) and fn.id in BANNED_CALLS:
                problems.append((node.lineno, f"calls {fn.id}(): runs code built at run time"))
            if isinstance(fn, ast.Name) and fn.id == "open":
                arg = node.args[0] if node.args else None
                literal = isinstance(arg, ast.Constant) and isinstance(arg.value, str)
                if not (literal and arg.value.replace("\\", "/").lstrip("./").startswith("tla-out/")):
                    problems.append((node.lineno, "calls open(): files may be opened only under .tla-out/ (AUTHORING §7.12)"))
            if isinstance(fn, ast.Attribute) and isinstance(fn.value, ast.Name) and fn.value.id == "os" and fn.attr.startswith(BANNED_OS):
                problems.append((node.lineno, f"calls os.{fn.attr}(): starts or signals processes"))
            if isinstance(fn, ast.Attribute) and fn.attr in ("open", "write_text", "write_bytes", "read_text", "read_bytes") \
                    and isinstance(fn.value, ast.Call) and getattr(fn.value.func, "id", "") == "Path":
                problems.append((node.lineno, f"calls Path(...).{fn.attr}(): file access outside the allowed folder"))
    return sorted(set(problems))


def main():
    errors = 0
    files = tracked_py()
    must_fail_seen = must_fail_flagged = 0
    gha = bool(os.environ.get("GITHUB_ACTIONS"))
    for p in files:
        probs = lint(p)
        if p.startswith(MUST_FAIL):
            must_fail_seen += 1
            must_fail_flagged += bool(probs)
            continue
        for line, msg in probs:
            errors += 1
            print(f"error    {p}:{line}  {msg}")
            if gha:
                print(f"::error file={p},line={line},title=python-lint::{msg}")
    if must_fail_seen and not must_fail_flagged:
        errors += 1
        print(f"error    {MUST_FAIL}  the deliberately bad fixtures passed the lint; the lint is broken")
    print(f"python-lint: {len(files)} files ({must_fail_flagged} of {must_fail_seen} must-fail fixtures refused), {errors} errors")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
