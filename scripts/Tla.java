// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The ./tla engine for "Every Possible Future: Hands-On Mastery of TLA+".
//
// One file, Java 21, nothing but the JDK. It runs SANY, the PlusCal translator
// and TLC from the pinned tla2tools.jar as separate processes, reads TLC's
// "-tool" message stream, and turns it into verdicts a learner can act on.
//
// Reading guide (the sections appear in this order):
//
//   1. Entry point and command dispatch
//   2. The repository: roots, the pinned jar, IDs and fact keys
//   3. .cfg files: the @expect header and the TLC directives
//   4. GAP regions and the solution overlay rule
//   5. Running SANY, pcal.trans and TLC; reading "-tool" messages
//   6. Checking one cfg: outcome, witnesses, coverage, output
//   7. Commands: check, trace, mutate, gate grading, ai-check
//   8. Commands: facts, gen, notes, labs, progress, next, doctor, ...
//   9. Small parts: module text, mutants, TLA+ values, JSON, front matter
//  10. selftest: the engine checking itself against scripts/selftest/
//
// The engine writes only under .tla-out/ and .tools/, plus the generated
// files that `gen` and `facts` own. It never writes into chapter folders,
// except to refresh a PlusCal translation of the file being checked and
// `./tla notes`.

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.charset.StandardCharsets;
import java.nio.file.DirectoryStream;
import java.nio.file.FileVisitResult;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.SimpleFileVisitor;
import java.nio.file.StandardCopyOption;
import java.nio.file.attribute.BasicFileAttributes;
import java.security.MessageDigest;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.function.Function;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.Stream;

public final class Tla {

    // =====================================================================
    // 1. Entry point and command dispatch
    // =====================================================================

    static final String SITE = "https://indicogni.com/learn/tla-plus/";
    static final String SITE_PATH = "/learn/tla-plus/";
    static final int DEFAULT_TIMEOUT = 60;
    static final int MAX_TIMEOUT = 120;
    static final int MAX_MUTANTS = 12;
    static final int MAX_MUTANT_CANDIDATES = 40;
    static final int LAB_STATE_BUDGET = 2000;
    /** Top-level folders of the course that hold checkable cfgs (solutions/ is handled apart). */
    static final List<String> CONTENT_DIRS = List.of("chapters", "checkpoints", "capstones", "drills");

    /** A problem with the setup or with course authoring, not with the learner's spec. Exit code 2. */
    static final class Setup extends RuntimeException {
        Setup(String message) { super(message); }
    }

    public static void main(String[] argv) {
        int code;
        try {
            code = new Tla(argv).dispatch();
        } catch (Setup e) {
            System.out.flush();
            System.err.println("setup problem: " + e.getMessage());
            code = 2;
        }
        System.out.flush();
        System.exit(code);
    }

    final Path toolRoot;          // where tools.lock, .tools/ and generated/tlc-codes.json live
    final Path courseRoot;        // where chapters/, solutions/, generated/facts.json and .tla-out/ live
    final Path outDir;            // <courseRoot>/.tla-out
    final Out out;
    final List<String> args;
    private Lock lock;            // tools.lock, loaded lazily
    private Codes codes;          // TLC message codes, loaded lazily
    private boolean jarVerified;

    Tla(String[] argv) {
        List<String> rest = new ArrayList<>();
        String root = null;
        boolean noColor = false;
        for (int i = 0; i < argv.length; i++) {
            if (argv[i].equals("--root") && i + 1 < argv.length) root = argv[++i];
            else if (argv[i].equals("--no-color")) noColor = true;
            else rest.add(argv[i]);
        }
        this.args = rest;
        this.toolRoot = findToolRoot();
        this.courseRoot = root == null ? toolRoot : cwd().resolve(root).toAbsolutePath().normalize();
        this.outDir = courseRoot.resolve(".tla-out");
        this.out = new Out(noColor);
    }

    int dispatch() {
        if (args.isEmpty()) return help();
        String cmd = args.get(0);
        List<String> a = args.subList(1, args.size());
        return switch (cmd) {
            case "doctor" -> doctor();
            case "check" -> check(a);
            case "trace" -> trace(a);
            case "mutate" -> mutateCommand(a);
            case "ai-check" -> aiCheck(a);
            case "validate" -> validate(a);
            case "notes" -> notes(a);
            case "gen" -> withLock(() -> gen(a.contains("--check")));
            case "facts" -> withLock(() -> facts(a.contains("--check"), onlyPrefixes(a)));
            case "labs" -> labs(a.contains("--check"));
            case "progress" -> progress();
            case "my-system" -> mySystem(a);
            case "next" -> next();
            case "url" -> url(a);
            case "selftest" -> selftest();
            case "help", "-h", "--help" -> help();
            default -> {
                out.err("unknown command: " + cmd);
                help();
                yield 2;
            }
        };
    }

    int help() {
        out.println("""
            ./tla: the course engine (TLC, SANY and PlusCal from the pinned jar)

              ./tla doctor                          check Java, the jar checksum and telemetry; ends "Ready."
              ./tla check 03-02                     every exercise of lesson 03-02 (and the specs it uses)
              ./tla check 03-02-ex1                 one exercise: starter state or goal
              ./tla check <file.cfg|file.tla|dir>   any cfg, or every cfg in a folder
              ./tla check --gate 06 [--twin]        grade a chapter gate
              ./tla check --checkpoint 2 [--start] [--twin]
              ./tla check --drill 1 [--twin]        grade a mastery drill
              ./tla check --capstone <name>         grade a capstone's spec/ (job-queue-with-leases, sharded-kv, agent-orchestrator)
              ./tla check --all                     everything CI checks
              ./tla trace [--json] [--full]         the last counterexample
              ./tla mutate <file.tla> [--props M] [--cfg f]
              ./tla ai-check <file.tla> [--cfg f]   SANY, TLC, witnesses, coverage and mutants; no network
              ./tla validate <impl> [--seed k]      trace validation: run impl/sim.py, check its log (chapter 14)
              ./tla validate --log <f.ndjson> [--spec <trace.cfg>] [--emit]
              ./tla notes NN                        write a missing NOTES.md for chapter NN
              ./tla gen [--check]                   PREDICT.md, answers, CARDS.md, short URLs, tlc-codes.json
              ./tla facts [--check] [--only P,...]  generated/facts.json, out/, traces/ (--only: rerun keys with prefix P, merge)
              ./tla labs [--check]                  Tier A lab data through site/lib/labgen.mjs
              ./tla progress                        one JSON line for the progress page
              ./tla my-system init                  copy my-system-template/ to my-system/
              ./tla next                            the next lesson's path and short URL
              ./tla url <ID|path> [--open]          the short URL for an ID or file
              ./tla selftest                        run every command against scripts/selftest/

            Global options: --root <dir> (another course root, e.g. scripts/selftest), --no-color.
            Exit codes: 0 passed or expected outcome met, 1 spec failure, 2 setup problem.""");
        return 0;
    }

    // =====================================================================
    // 2. The repository: roots, the pinned jar, IDs and fact keys
    // =====================================================================

    static Path cwd() { return Paths.get("").toAbsolutePath().normalize(); }

    /** The shims pass -Dtla.root; otherwise walk up from the working directory to tools.lock. */
    static Path findToolRoot() {
        String prop = System.getProperty("tla.root");
        if (prop != null && !prop.isBlank()) return Paths.get(prop).toAbsolutePath().normalize();
        for (Path p = cwd(); p != null; p = p.getParent())
            if (Files.isRegularFile(p.resolve("tools.lock"))) return p;
        throw new Setup("cannot find tools.lock; run ./tla from inside the course repository");
    }

    /** tools.lock: `key = value` lines; '#' starts a comment line. */
    static final class Lock {
        final Map<String, String> values = new LinkedHashMap<>();
        Lock(Path file) {
            if (!Files.isRegularFile(file)) throw new Setup("missing " + file.getFileName());
            for (String line : readLines(file)) {
                String t = line.strip();
                if (t.isEmpty() || t.startsWith("#")) continue;
                int eq = t.indexOf('=');
                if (eq < 0) throw new Setup("tools.lock: cannot read line: " + t);
                values.put(t.substring(0, eq).strip(), t.substring(eq + 1).strip());
            }
        }
        String get(String key) {
            String v = values.get(key);
            if (v == null) throw new Setup("tools.lock has no " + key);
            return v;
        }
    }

    Lock lock() {
        if (lock == null) lock = new Lock(toolRoot.resolve("tools.lock"));
        return lock;
    }

    Path jarPath() {
        String env = System.getenv("TLA_JAR");
        return env != null && !env.isBlank() ? Paths.get(env).toAbsolutePath() : toolRoot.resolve(".tools/tla2tools.jar");
    }

    String jarShort() { return lock().get("tla2tools.sha256").substring(0, 8); }

    /** Every command that runs TLC calls this first. There is deliberately no way to skip it. */
    Path jar() {
        Path jar = jarPath();
        if (!jarVerified) {
            if (!Files.isRegularFile(jar))
                throw new Setup("no jar at " + rel(jar) + ". Run scripts/get-tools.sh (or scripts/get-tools.ps1 on Windows), then ./tla doctor.");
            String want = lock().get("tla2tools.sha256");
            String got = sha256(jar);
            if (!want.equalsIgnoreCase(got))
                throw new Setup("tla2tools.jar SHA-256 is " + got + " but tools.lock pins " + want
                        + ". Delete the jar and run scripts/get-tools.sh again.");
            jarVerified = true;
        }
        return jar;
    }

    String javaBin() {
        String env = System.getenv("TLA_JAVA");
        if (env != null && !env.isBlank()) return env;
        return ProcessHandle.current().info().command().orElse("java");
    }

    String rel(Path p) {
        Path abs = p.toAbsolutePath().normalize();
        for (Path base : List.of(courseRoot, toolRoot))
            if (abs.startsWith(base)) return slash(base.relativize(abs).toString());
        return slash(abs.toString());
    }

    static String slash(String s) { return s.replace('\\', '/'); }

    /** Fact key: the cfg path without "chapters/" and without ".cfg" (AUTHORING §7.1). */
    String factKey(Path cfg) {
        String r = rel(cfg);
        if (r.endsWith(".cfg")) r = r.substring(0, r.length() - 4);
        if (r.startsWith("chapters/")) r = r.substring("chapters/".length());
        else if (r.startsWith("solutions/chapters/")) r = "solutions/" + r.substring("solutions/chapters/".length());
        return r;
    }

    /** A chapter folder, chapters/NN-slug/. */
    record Chapter(String nn, String slug, Path dir) {
        String dirName() { return dir.getFileName().toString(); }
    }

    List<Chapter> chapters() {
        Path dir = courseRoot.resolve("chapters");
        List<Chapter> list = new ArrayList<>();
        for (Path p : listDir(dir)) {
            Matcher m = Pattern.compile("^(\\d\\d)-([a-z0-9-]+)$").matcher(p.getFileName().toString());
            if (Files.isDirectory(p) && m.matches()) list.add(new Chapter(m.group(1), m.group(2), p));
        }
        return list;
    }

    Chapter chapter(String nn) {
        for (Chapter c : chapters()) if (c.nn.equals(nn)) return c;
        throw new Setup("no chapter " + nn + " under " + rel(courseRoot.resolve("chapters")));
    }

    /** A lesson file, chapters/NN-slug/lessons/LL-slug.md, with its front matter. */
    record Lesson(String id, String title, Chapter chapter, Path file, Map<String, Object> fm, String body) {
        String ll() { return id.substring(3); }
        String slug() { return file.getFileName().toString().replaceFirst("\\.md$", ""); }
    }

    List<Lesson> lessons(Chapter c) {
        List<Lesson> list = new ArrayList<>();
        for (Path p : listDir(c.dir.resolve("lessons"))) {
            if (!p.toString().endsWith(".md")) continue;
            String name = p.getFileName().toString();
            if (!name.matches("\\d\\d-[a-z0-9-]+\\.md")) continue;
            FrontMatter fm = FrontMatter.read(p, rel(p));
            String id = c.nn + "-" + name.substring(0, 2);
            Object fid = fm.values.get("id");
            if (fid != null && !fid.toString().equals(id))
                throw new Setup(rel(p) + ": front matter id " + fid + " does not match the file name (" + id + ")");
            list.add(new Lesson(id, String.valueOf(fm.values.getOrDefault("title", id)), c, p, fm.values, fm.body));
        }
        return list;
    }

    List<Lesson> allLessons() {
        List<Lesson> all = new ArrayList<>();
        for (Chapter c : chapters()) all.addAll(lessons(c));
        return all;
    }

    /** Short URLs: lessons at /NN-LL, everything else at /x/<ID> (AUTHORING §9.1). */
    static String shortUrl(String id) {
        if (id == null) return null;
        if (id.matches("\\d\\d-\\d\\d")) return SITE + id;
        return SITE + "x/" + id;
    }

    // ----- ID resolution: what does `./tla check <arg>` mean? -----

    /** One cfg to check, and the folders that are layered (later wins) to build its working copy. */
    static final class Target {
        final String id;          // course ID, or null for a plain path
        final Path cfg;           // the cfg in its home folder
        final List<Path> layers;  // folders copied into the working directory, in order
        final boolean solution;   // a solution laid over its starter
        Target(String id, Path cfg, List<Path> layers, boolean solution) {
            this.id = id; this.cfg = cfg; this.layers = layers; this.solution = solution;
        }
    }

    /** cfgs in a folder that carry an @expect header, sorted. */
    List<Path> cfgsIn(Path dir) {
        List<Path> list = new ArrayList<>();
        for (Path p : listDir(dir)) if (p.toString().endsWith(".cfg") && Files.isRegularFile(p)) list.add(p);
        return list;
    }

    /** Build the target for a cfg path, laying solutions over their starters. */
    Target targetFor(Path cfg, String id) {
        Path folder = cfg.toAbsolutePath().normalize().getParent();
        String r = rel(folder);
        if (r.startsWith("solutions/")) {
            // Solutions are labelled by their fact key, never by the exercise ID: running a
            // solution is not the learner meeting the goal.
            Path starter = courseRoot.resolve(r.substring("solutions/".length()));
            if (Files.isDirectory(starter)) return new Target(null, cfg, List.of(starter, folder), true);
            return new Target(null, cfg, List.of(folder), true);
        }
        return new Target(id, cfg, List.of(folder), false);
    }

    /** Resolve a lesson, exercise, review, AI item, path, or file inside an exercise. */
    List<Target> resolve(String arg) {
        Path asPath = cwd().resolve(arg).normalize();
        if (Files.exists(asPath)) return resolvePath(asPath);
        Matcher m;
        if ((m = Pattern.compile("^(\\d\\d)-(\\d\\d)$").matcher(arg)).matches()) return resolveLesson(arg);
        if ((m = Pattern.compile("^(\\d\\d)-(\\d\\d)-ex(\\d+)$").matcher(arg)).matches()) {
            Chapter c = chapter(m.group(1));
            Path ex = findChild(c.dir.resolve("exercises"), m.group(2) + "-ex" + m.group(3) + "-");
            if (ex == null) throw new Setup("no exercise " + arg + " in " + rel(c.dir.resolve("exercises")));
            return targetsIn(ex, arg);
        }
        if ((m = Pattern.compile("^(\\d\\d)-mx$").matcher(arg)).matches()) {
            Chapter c = chapter(m.group(1));
            Path ex = findChild(c.dir.resolve("exercises"), "mx-");
            if (ex == null) throw new Setup("chapter " + m.group(1) + " has no mixed item");
            return targetsIn(ex, arg);
        }
        if ((m = Pattern.compile("^(\\d\\d)-review$").matcher(arg)).matches()) {
            Path rv = chapter(m.group(1)).dir.resolve("review");
            if (!Files.isDirectory(rv)) throw new Setup("chapter " + m.group(1) + " has no review/");
            return targetsIn(rv, arg);
        }
        if ((m = Pattern.compile("^(\\d\\d)-ai(\\d+)$").matcher(arg)).matches()) {
            Path ai = findChild(chapter(m.group(1)).dir.resolve("ai"), m.group(2) + "-");
            if (ai == null) throw new Setup("no AI item " + arg);
            Path outp = ai.resolve("output");
            // An item whose canned output is code, not TLA+ (chapters 00 and 14), keeps the
            // course's model of that code next to README.md instead of under output/.
            boolean outHasCfg = Files.isDirectory(outp) && !cfgsIn(outp).isEmpty();
            return targetsIn(outHasCfg ? outp : ai, arg);
        }
        throw new Setup("not an ID or an existing path: " + arg
                + " (IDs look like 03-02, 03-02-ex1, 03-review, 03-ai1, 03-mx)");
    }

    List<Target> targetsIn(Path dir, String id) {
        List<Target> list = new ArrayList<>();
        for (Path cfg : cfgsIn(dir)) list.add(targetFor(cfg, id));
        if (list.isEmpty()) throw new Setup("no .cfg in " + rel(dir));
        return list;
    }

    List<Target> resolvePath(Path p) {
        String r = rel(p);
        if (Files.isDirectory(p)) {
            String id = idForFolder(p);
            List<Target> list = new ArrayList<>();
            // A folder means its course cfgs, as check --all reads them: a gate's Hidden.cfg and
            // hand mutants are grader input, run only through --gate (and --checkpoint, --drill, --capstone).
            for (Path cfg : cfgsIn(p)) if (!graderOnly(cfg)) list.add(targetFor(cfg, id));
            if (list.isEmpty()) {
                // A chapter's lessons/ or a lesson-like folder: fall back to everything below.
                try (Stream<Path> s = Files.walk(p)) {
                    for (Path cfg : s.filter(x -> x.toString().endsWith(".cfg")).sorted().toList())
                        if (!rel(cfg).contains("/.tla-out/") && !graderOnly(cfg)) list.add(targetFor(cfg, idForFolder(cfg.getParent())));
                } catch (IOException e) { throw new UncheckedIOException(e); }
            }
            if (list.isEmpty()) throw new Setup("no .cfg files under " + r);
            return list;
        }
        String name = p.getFileName().toString();
        if (name.endsWith(".cfg")) return List.of(targetFor(p, idForFolder(p.getParent())));
        if (name.endsWith(".md") && r.matches("chapters/\\d\\d-[^/]+/lessons/\\d\\d-[^/]+\\.md")) {
            String nn = r.substring(9, 11), ll = name.substring(0, 2);
            return resolveLesson(nn + "-" + ll);
        }
        if (name.endsWith(".tla")) {
            String module = name.substring(0, name.length() - 4);
            Path folder = p.getParent();
            List<Target> list = new ArrayList<>();
            for (Path cfg : cfgsIn(folder)) if (moduleOfCfg(cfg).equals(module)) list.add(targetFor(cfg, idForFolder(folder)));
            if (list.isEmpty()) {
                // A Props module or an MC wrapper: check the folder.
                return resolvePath(folder);
            }
            return list;
        }
        return resolvePath(p.getParent());
    }

    /** A gate's Hidden.cfg, or a cfg inside a hand mutant: never a course cfg of its own. */
    boolean graderOnly(Path cfg) {
        return cfg.getFileName().toString().equals("Hidden.cfg") || ("/" + rel(cfg)).contains("/mutants/");
    }

    /** The course ID a folder belongs to, if any. */
    String idForFolder(Path folder) {
        String r = rel(folder);
        if (r.startsWith("solutions/")) r = r.substring("solutions/".length());
        Matcher m = Pattern.compile("^chapters/(\\d\\d)-[^/]+/(.*)$").matcher(r);
        if (!m.matches()) return null;
        String nn = m.group(1), rest = m.group(2);
        Matcher e = Pattern.compile("^exercises/(\\d\\d)-ex(\\d+)-[^/]+(/.*)?$").matcher(rest);
        if (e.matches()) return nn + "-" + e.group(1) + "-ex" + e.group(2);
        if (rest.matches("^exercises/mx-[^/]+(/.*)?$")) return nn + "-mx";
        if (rest.equals("review") || rest.startsWith("review/")) return nn + "-review";
        Matcher a = Pattern.compile("^ai/(\\d+)-[^/]+(/.*)?$").matcher(rest);
        if (a.matches()) return nn + "-ai" + a.group(1);
        if (rest.equals("gate/twin") || rest.startsWith("gate/twin/")) return nn + "-gate-twin";
        if (rest.equals("gate") || rest.startsWith("gate/")) return nn + "-gate";
        return null;
    }

    /** A lesson: its exercises plus every spec its text points at through fact keys. */
    List<Target> resolveLesson(String id) {
        Chapter c = chapter(id.substring(0, 2));
        Lesson lesson = null;
        for (Lesson l : lessons(c)) if (l.id.equals(id)) lesson = l;
        List<Target> list = new ArrayList<>();
        Set<Path> seen = new HashSet<>();
        String ll = id.substring(3);
        for (Path ex : listDir(c.dir.resolve("exercises"))) {
            if (!Files.isDirectory(ex) || !ex.getFileName().toString().startsWith(ll + "-ex")) continue;
            for (Path cfg : cfgsIn(ex)) if (seen.add(cfg)) list.add(targetFor(cfg, idForFolder(ex)));
        }
        if (lesson != null) {
            Matcher m = Pattern.compile("(?:\\{\\{(?:fact|output|trace)\\s+|:::expected\\s+|lab_model:\\s*|model=)([A-Za-z0-9_./-]+)").matcher(
                    readString(lesson.file));
            while (m.find()) {
                Path cfg = cfgForKey(m.group(1));
                if (cfg != null && seen.add(cfg)) list.add(targetFor(cfg, null));
            }
        }
        if (list.isEmpty()) throw new Setup("nothing to check for lesson " + id + " (no exercises, no specs referenced)");
        return list;
    }

    /** The cfg for a fact key, or null. */
    Path cfgForKey(String key) {
        List<String> candidates = new ArrayList<>();
        if (key.startsWith("solutions/")) {
            String rest = key.substring("solutions/".length());
            candidates.add("solutions/chapters/" + rest + ".cfg");
            candidates.add("solutions/" + rest + ".cfg");
        } else {
            candidates.add("chapters/" + key + ".cfg");
            candidates.add(key + ".cfg");
        }
        for (String c : candidates) {
            Path p = courseRoot.resolve(c);
            if (Files.isRegularFile(p)) return p;
        }
        return null;
    }

    static Path findChild(Path dir, String prefix) {
        for (Path p : listDir(dir)) if (Files.isDirectory(p) && p.getFileName().toString().startsWith(prefix)) return p;
        return null;
    }

    static String moduleOfCfg(Path cfg) {
        String n = cfg.getFileName().toString();
        int dot = n.indexOf('.');
        return dot < 0 ? n : n.substring(0, dot);
    }

    // =====================================================================
    // 3. .cfg files: the @expect header and the TLC directives
    // =====================================================================

    /** One outcome from the §7.7 grammar. */
    record Outcome(String kind, String arg) {
        static final Set<String> KINDS = Set.of("pass", "violation", "property", "deadlock", "error", "parse-error",
                "parse-ok", "coverage-gap", "trace-accepted", "trace-rejected");

        static Outcome parse(String text, String where) {
            String t = text.strip();
            int sp = t.indexOf(' ');
            String kind = sp < 0 ? t : t.substring(0, sp);
            String arg = sp < 0 ? null : t.substring(sp + 1).strip();
            if (!KINDS.contains(kind)) throw new Setup(where + ": unknown outcome '" + t + "'");
            boolean needsArg = Set.of("violation", "property", "error", "coverage-gap", "trace-rejected").contains(kind);
            boolean allowsArg = needsArg || kind.equals("parse-error");
            if (needsArg && (arg == null || arg.isEmpty())) throw new Setup(where + ": '" + kind + "' needs an argument");
            if (!allowsArg && arg != null) throw new Setup(where + ": '" + kind + "' takes no argument");
            if (Set.of("violation", "property", "coverage-gap").contains(kind) && !arg.matches("[A-Za-z_][A-Za-z0-9_!]*"))
                throw new Setup(where + ": '" + arg + "' is not an operator name");
            if (kind.equals("trace-rejected") && !arg.matches("at=\\d+"))
                throw new Setup(where + ": trace-rejected needs at=<k>");
            if (arg != null && (kind.equals("error") || kind.equals("parse-error"))) {
                try { Pattern.compile(arg); } catch (Exception e) { throw new Setup(where + ": bad regex: " + arg); }
            }
            return new Outcome(kind, arg);
        }

        @Override public String toString() { return arg == null ? kind : kind + " " + arg; }
    }

    /** A .cfg: its header block (the `\* @key: value` lines) and its TLC sections. */
    static final class Cfg {
        static final Pattern HEADER = Pattern.compile("^\\\\\\*\\s*@([a-z-]+):\\s*(.*?)\\s*$");
        static final List<String> KEYWORDS = List.of("SPECIFICATION", "INIT", "NEXT", "CONSTANTS", "CONSTANT",
                "INVARIANTS", "INVARIANT", "PROPERTIES", "PROPERTY", "SYMMETRY", "CONSTRAINTS", "CONSTRAINT",
                "ACTION_CONSTRAINTS", "ACTION_CONSTRAINT", "VIEW", "CHECK_DEADLOCK", "POSTCONDITION", "ALIAS");
        static final Pattern KEYWORD = Pattern.compile("(?<![A-Za-z0-9_])(" + String.join("|", KEYWORDS) + ")(?![A-Za-z0-9_])");

        final Path path;
        final String where;
        final Map<String, List<String>> header = new LinkedHashMap<>();
        final List<String[]> sections = new ArrayList<>();   // {KEYWORD, body}
        boolean expectOnLineOne;

        Cfg(Path path, String where) {
            this.path = path;
            this.where = where;
            List<String> lines = readLines(path);
            for (int i = 0; i < lines.size(); i++) {
                Matcher m = HEADER.matcher(lines.get(i));
                if (!m.matches()) break;
                if (i == 0 && m.group(1).equals("expect")) expectOnLineOne = true;
                header.computeIfAbsent(m.group(1), k -> new ArrayList<>()).add(m.group(2));
            }
            String body = stripComments(String.join("\n", lines));
            Matcher k = KEYWORD.matcher(body);
            List<int[]> marks = new ArrayList<>();
            while (k.find()) marks.add(new int[] {k.start(), k.end()});
            for (int i = 0; i < marks.size(); i++) {
                String kw = body.substring(marks.get(i)[0], marks.get(i)[1]);
                int end = i + 1 < marks.size() ? marks.get(i + 1)[0] : body.length();
                sections.add(new String[] {kw, body.substring(marks.get(i)[1], end).strip()});
            }
        }

        static String stripComments(String s) {
            StringBuilder b = new StringBuilder();
            int i = 0, depth = 0;
            boolean inString = false;
            while (i < s.length()) {
                char c = s.charAt(i);
                if (depth == 0 && inString) {
                    b.append(c);
                    if (c == '\\' && i + 1 < s.length()) { b.append(s.charAt(i + 1)); i += 2; continue; }
                    if (c == '"') inString = false;
                    i++;
                } else if (s.startsWith("(*", i)) { depth++; i += 2; }
                else if (depth > 0 && s.startsWith("*)", i)) { depth--; i += 2; }
                else if (depth > 0) { if (c == '\n') b.append('\n'); i++; }
                else if (s.startsWith("\\*", i)) { while (i < s.length() && s.charAt(i) != '\n') i++; }
                else { if (c == '"') inString = true; b.append(c); i++; }
            }
            return b.toString();
        }

        String one(String key) {
            List<String> v = header.get(key);
            if (v == null) return null;
            if (v.size() > 1) throw new Setup(where + ": @" + key + " appears more than once");
            return v.get(0);
        }

        Outcome expect() {
            String e = one("expect");
            if (e == null || !expectOnLineOne) throw new Setup(where + ": line 1 must be `\\* @expect: <outcome>`");
            return Outcome.parse(e, where + " @expect");
        }

        Outcome goal() {
            String g = one("goal");
            return g == null ? null : Outcome.parse(g, where + " @goal");
        }

        /** Witness operator names; empty with a reason means "none"; null means the header is absent. */
        List<String> witnesses() {
            List<String> v = header.get("witness");
            if (v == null) return null;
            List<String> names = new ArrayList<>();
            for (String s : v) {
                if (s.startsWith("none")) {
                    if (!s.matches("none\\s+reason=.+")) throw new Setup(where + ": write `@witness: none reason=...`");
                    return List.of();
                }
                for (String n : s.split("[,\\s]+")) if (!n.isBlank()) names.add(n);
            }
            return names;
        }

        /** "all", a list of action names, "off", or null when absent. */
        List<String> coverage() {
            String c = one("coverage");
            if (c == null) return null;
            if (c.startsWith("off")) {
                if (!c.matches("off\\s+reason=.+")) throw new Setup(where + ": write `@coverage: off reason=...`");
                return List.of("off");
            }
            if (c.equals("all")) return List.of("all");
            return Arrays.stream(c.split("[,\\s]+")).filter(x -> !x.isBlank()).toList();
        }

        int timeout() {
            String t = one("timeout");
            if (t == null) return DEFAULT_TIMEOUT;
            if (!t.matches("\\d+")) throw new Setup(where + ": @timeout must be a number of seconds");
            int v = Integer.parseInt(t);
            if (v < 1 || v > MAX_TIMEOUT) throw new Setup(where + ": @timeout must be between 1 and " + MAX_TIMEOUT);
            return v;
        }

        /**
         * `@subscript: all`: the box of the behavior spec must have every variable in its
         * subscript. A run in which TLC reports a variable missing from it does not meet the outcome.
         */
        boolean subscriptAll() {
            String s = one("subscript");
            if (s == null) return false;
            if (!s.equals("all")) throw new Setup(where + ": write `@subscript: all`");
            return true;
        }

        /** {depth, num} for @simulate, or null. */
        int[] simulate() {
            String s = one("simulate");
            if (s == null) return null;
            Matcher m = Pattern.compile("depth=(\\d+)\\s+num=(\\d+)").matcher(s);
            if (!m.matches()) throw new Setup(where + ": write `@simulate: depth=<n> num=<n>`");
            return new int[] {Integer.parseInt(m.group(1)), Integer.parseInt(m.group(2))};
        }

        /** Operator names listed under these keywords (e.g. INVARIANT and INVARIANTS). */
        List<String> names(String... keywords) {
            Set<String> kws = Set.of(keywords);
            List<String> names = new ArrayList<>();
            for (String[] s : sections)
                if (kws.contains(s[0])) for (String n : s[1].split("[\\s,]+")) if (!n.isBlank()) names.add(n);
            return names;
        }

        List<String> invariants() { return names("INVARIANT", "INVARIANTS"); }
        List<String> properties() { return names("PROPERTY", "PROPERTIES"); }

        /** "Small=3, Big=7" for the output header. */
        String constantsSummary() {
            List<String> parts = new ArrayList<>();
            for (String[] s : sections) {
                if (!s[0].startsWith("CONSTANT")) continue;
                Matcher m = Pattern.compile("([A-Za-z_][A-Za-z0-9_]*)\\s*(=|<-)\\s*(\\{[^}]*\\}|<<[^>]*>>|\"[^\"]*\"|\\[[^\\]]*\\]|\\S+)").matcher(s[1]);
                while (m.find()) parts.add(m.group(1) + (m.group(2).equals("=") ? "=" : "<-") + m.group(3).replaceAll("\\s+", " "));
            }
            return String.join(", ", parts);
        }

        /** Re-render the directives, dropping some keywords and appending lines. Comments are gone. */
        String render(Set<String> drop, List<String> extra) {
            StringBuilder b = new StringBuilder("\\* Generated by ./tla from ").append(path.getFileName()).append('\n');
            for (String[] s : sections) {
                if (drop.contains(s[0])) continue;
                b.append(s[0]).append(s[1].isEmpty() ? "" : "\n    " + s[1].replace("\n", "\n    ")).append('\n');
            }
            for (String e : extra) b.append(e).append('\n');
            return b.toString();
        }
    }

    static final Set<String> PROPERTY_KEYWORDS = Set.of("INVARIANT", "INVARIANTS", "PROPERTY", "PROPERTIES", "CHECK_DEADLOCK");

    // =====================================================================
    // 4. GAP regions and the solution overlay rule (AUTHORING §7.5)
    // =====================================================================

    static final Pattern GAP_OPEN = Pattern.compile("^\\s*\\\\\\*\\s*>>>\\s*GAP\\s+(g\\d+)\\s*\\(([a-z-]+)\\):\\s*(.+)$");
    static final Pattern GAP_CLOSE = Pattern.compile("^\\s*\\\\\\*\\s*<<<\\s*GAP\\s+(g\\d+)\\s*$");
    static final Pattern GAP_MARKER = Pattern.compile("\\\\\\*\\s*GAP\\s*$");

    /** A GAP region. Lines are 0-based indexes of the open and close marker lines. */
    record Region(String file, String id, String tier, String text, int open, int close, boolean unfinished) {}

    /** Find GAP regions; malformed markers are authoring errors. */
    static List<Region> scanGaps(String fileName, List<String> lines) {
        List<Region> regions = new ArrayList<>();
        Set<String> ids = new HashSet<>();
        int openLine = -1;
        String id = null, tier = null, text = null;
        boolean marker = false;
        for (int i = 0; i < lines.size(); i++) {
            String line = lines.get(i);
            Matcher o = GAP_OPEN.matcher(line), c = GAP_CLOSE.matcher(line);
            if (o.matches()) {
                if (openLine >= 0) throw new Setup(fileName + ":" + (i + 1) + ": GAP " + o.group(1) + " opens inside GAP " + id + " (regions never nest)");
                id = o.group(1); tier = o.group(2); text = o.group(3).strip();
                if (!ids.add(id)) throw new Setup(fileName + ":" + (i + 1) + ": GAP id " + id + " is used twice");
                openLine = i; marker = false;
            } else if (c.matches()) {
                if (openLine < 0) throw new Setup(fileName + ":" + (i + 1) + ": GAP " + c.group(1) + " closes but was never opened");
                if (!c.group(1).equals(id)) throw new Setup(fileName + ":" + (i + 1) + ": closes GAP " + c.group(1) + " but GAP " + id + " is open");
                regions.add(new Region(fileName, id, tier, text, openLine, i, marker));
                openLine = -1;
            } else if (GAP_MARKER.matcher(line).find()) {
                if (openLine < 0) throw new Setup(fileName + ":" + (i + 1) + ": a `\\* GAP` placeholder outside any GAP region");
                marker = true;
            }
        }
        if (openLine >= 0) throw new Setup(fileName + ":" + (openLine + 1) + ": GAP " + id + " is never closed");
        return regions;
    }

    /** Drop the PlusCal translation block; it is excluded from starter/solution comparison. */
    static List<String> withoutTranslation(List<String> lines) {
        List<String> outl = new ArrayList<>();
        boolean in = false;
        for (String l : lines) {
            if (l.strip().startsWith("\\* BEGIN TRANSLATION")) { in = true; continue; }
            if (l.strip().startsWith("\\* END TRANSLATION")) { in = false; continue; }
            if (!in) outl.add(l);
        }
        return outl;
    }

    /**
     * The overlay rule: outside its GAP regions a solution is byte-identical to its starter
     * (after normalising line endings), keeps the region marker lines, and has no `\* GAP` placeholder.
     * Returns problems, empty when the rule holds.
     */
    static List<String> overlayProblems(String name, String starterText, String solutionText) {
        List<String> problems = new ArrayList<>();
        List<String> st = withoutTranslation(splitLines(starterText));
        List<String> so = withoutTranslation(splitLines(solutionText));
        // A cfg's leading `\* @key: value` header is not fixed text: the starter carries @expect
        // (starter outcome) and @goal, the solution carries @expect equal to that @goal (AUTHORING
        // §7.7). Compare only what follows the header. See DECISIONS.md, chapter 03 builder item 1.
        int soOffset = 0;
        if (name.endsWith(".cfg")) {
            int hs = 0, ho = 0;
            while (hs < st.size() && Cfg.HEADER.matcher(st.get(hs)).matches()) hs++;
            while (ho < so.size() && Cfg.HEADER.matcher(so.get(ho)).matches()) ho++;
            st = st.subList(hs, st.size());
            so = so.subList(ho, so.size());
            soOffset = ho;
        }
        List<Region> regions = scanGaps(name + " (starter)", st);
        for (int i = 0; i < so.size(); i++)
            if (GAP_MARKER.matcher(so.get(i)).find())
                problems.add(name + ":" + (i + 1 + soOffset) + ": the solution still has a `\\* GAP` placeholder");
        if (regions.isEmpty()) return problems;
        // Fixed segments: [0..open1], [close1..open2], ..., [closeN..end], marker lines included.
        List<List<String>> segments = new ArrayList<>();
        int from = 0;
        for (Region r : regions) { segments.add(st.subList(from, r.open + 1)); from = r.close; }
        segments.add(st.subList(from, st.size()));
        int pos = 0;
        for (int s = 0; s < segments.size(); s++) {
            List<String> seg = segments.get(s);
            if (s > 0) {
                int found = -1;
                for (int j = pos; j < so.size(); j++) if (so.get(j).equals(seg.get(0))) { found = j; break; }
                if (found < 0) { problems.add(name + ": the solution lost the line `" + seg.get(0).strip() + "`"); return problems; }
                pos = found;
            }
            for (int j = 0; j < seg.size(); j++) {
                if (pos + j >= so.size() || !so.get(pos + j).equals(seg.get(j))) {
                    problems.add(name + ":" + (pos + j + 1 + soOffset) + ": differs from the starter outside a GAP region (starter has `"
                            + seg.get(j).strip() + "`)");
                    return problems;
                }
            }
            pos += seg.size();
        }
        if (pos != so.size()) problems.add(name + ": the solution has extra lines after the starter's last line");
        return problems;
    }

    // =====================================================================
    // 5. Running SANY, pcal.trans and TLC; reading "-tool" messages
    // =====================================================================

    record ProcResult(int exit, String output, boolean timedOut, double seconds) {}

    /** True when cmd starts a JVM (java or java.exe), whose temporary files exec() confines and removes. */
    static boolean isJava(List<String> cmd) {
        String c = cmd.get(0);
        return c.substring(Math.max(c.lastIndexOf('/'), c.lastIndexOf('\\')) + 1).matches("(?i)java(\\.exe)?");
    }

    static ProcResult exec(List<String> cmd, Path dir, int timeoutSeconds) {
        long t0 = System.nanoTime();
        Path jvmTmp = null;
        try {
            if (isJava(cmd)) {
                // TLC and SANY unpack the standard modules into java.io.tmpdir/tlc-<n> and never delete it.
                // Give each child JVM a private folder and remove it afterwards, so runs do not fill /tmp.
                jvmTmp = Files.createTempDirectory("tla-");
                cmd = new ArrayList<>(cmd);
                cmd.add(1, "-Djava.io.tmpdir=" + jvmTmp);
            }
            ProcessBuilder pb = new ProcessBuilder(cmd).directory(dir.toFile()).redirectErrorStream(true);
            Process p = pb.start();
            p.getOutputStream().close();
            ByteArrayOutputStream buf = new ByteArrayOutputStream();
            Thread reader = new Thread(() -> {
                try (InputStream in = p.getInputStream()) { in.transferTo(buf); } catch (IOException ignored) { }
            });
            reader.start();
            boolean done = p.waitFor(timeoutSeconds, TimeUnit.SECONDS);
            if (!done) { p.descendants().forEach(ProcessHandle::destroyForcibly); p.destroyForcibly(); p.waitFor(5, TimeUnit.SECONDS); }
            reader.join(5000);
            double secs = (System.nanoTime() - t0) / 1e9;
            return new ProcResult(done ? p.exitValue() : -1, buf.toString(StandardCharsets.UTF_8), !done, secs);
        } catch (IOException e) {
            throw new Setup("cannot run " + cmd.get(0) + ": " + e.getMessage());
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new Setup("interrupted");
        } finally {
            if (jvmTmp != null) { try { deleteTree(jvmTmp); } catch (Setup ignored) { } }
        }
    }

    /** TLC message codes, read from generated/tlc-codes.json (written by `./tla gen` from the pinned jar). */
    static final class Codes {
        static final List<String> EC_NAMES = List.of("TLC_VERSION", "TLC_SUCCESS", "TLC_INVARIANT_VIOLATED_BEHAVIOR",
                "TLC_INVARIANT_VIOLATED_INITIAL", "TLC_ACTION_PROPERTY_VIOLATED_BEHAVIOR", "TLC_TEMPORAL_PROPERTY_VIOLATED",
                "TLC_PROPERTY_VIOLATED_INITIAL", "TLC_DEADLOCK_REACHED", "TLC_PARSING_FAILED", "TLC_ASSUMPTION_FALSE",
                "TLC_STATE_NOT_COMPLETELY_SPECIFIED_NEXT", "TLC_NESTED_EXPRESSION", "TLC_BEHAVIOR_UP_TO_THIS_POINT",
                "TLC_COUNTER_EXAMPLE", "TLC_INITIAL_STATE", "TLC_STATE_PRINT1", "TLC_STATE_PRINT2", "TLC_STATE_PRINT3",
                "TLC_BACK_TO_STATE", "TLC_STATS", "TLC_STATS_SIMU", "TLC_SEARCH_DEPTH", "TLC_COVERAGE_START",
                "TLC_COVERAGE_END", "TLC_COVERAGE_NEXT", "TLC_COVERAGE_INIT", "TLC_CONFIG_SPECIFIED_NOT_DEFINED",
                "TLC_FEATURE_UNSUPPORTED_LIVENESS_SYMMETRY", "TLC_MODULE_DIVISION_BY_ZERO", "TLC_SUBSCRIPT_CONTAIN_NO_STATE_VAR");
        static final List<String> MP_NAMES = List.of("NONE", "ERROR", "TLCBUG", "WARNING", "STATE");
        final Map<String, Integer> ec = new LinkedHashMap<>();
        final Map<String, Integer> mp = new LinkedHashMap<>();
        int c(String name) {
            Integer v = ec.get(name);
            if (v == null) throw new Setup("generated/tlc-codes.json has no " + name + "; run ./tla gen");
            return v;
        }
        int cls(String name) { return mp.get(name); }
    }

    Codes codes() {
        if (codes != null) return codes;
        Codes c = new Codes();
        Path file = toolRoot.resolve("generated/tlc-codes.json");
        if (Files.isRegularFile(file)) {
            Map<?, ?> j = (Map<?, ?>) Json.parse(readString(file));
            ((Map<?, ?>) j.get("codes")).forEach((k, v) -> c.ec.put((String) k, ((Number) v).intValue()));
            ((Map<?, ?>) j.get("classes")).forEach((k, v) -> c.mp.put((String) k, ((Number) v).intValue()));
        } else {
            out.warn("generated/tlc-codes.json is missing; reading codes from the jar. Run ./tla gen to write it.");
            Map<String, Object> j = codesFromJar();
            ((Map<?, ?>) j.get("codes")).forEach((k, v) -> c.ec.put((String) k, ((Number) v).intValue()));
            ((Map<?, ?>) j.get("classes")).forEach((k, v) -> c.mp.put((String) k, ((Number) v).intValue()));
        }
        codes = c;
        return c;
    }

    /** Read the codes the engine uses from tlc2.output.EC and tlc2.output.MP in the pinned jar. */
    Map<String, Object> codesFromJar() {
        try (URLClassLoader cl = new URLClassLoader(new URL[] {jar().toUri().toURL()}, null)) {
            Class<?> ec = Class.forName("tlc2.output.EC", false, cl);
            Class<?> mp = Class.forName("tlc2.output.MP", false, cl);
            Map<String, Object> codesMap = new TreeMap<>();
            for (String n : Codes.EC_NAMES) codesMap.put(n, (long) staticInt(ec, n));
            Map<String, Object> classes = new LinkedHashMap<>();
            for (String n : Codes.MP_NAMES) classes.put(n, (long) staticInt(mp, n));
            Map<String, Object> j = new LinkedHashMap<>();
            j.put("_comment", "Generated by ./tla gen from tlc2.output.EC and tlc2.output.MP in the pinned jar. Do not edit.");
            j.put("jar_sha256", lock().get("tla2tools.sha256"));
            j.put("codes", codesMap);
            j.put("classes", classes);
            return j;
        } catch (ReflectiveOperationException | IOException e) {
            throw new Setup("cannot read TLC message codes from the jar: " + e);
        }
    }

    static int staticInt(Class<?> c, String name) throws ReflectiveOperationException {
        Field f = c.getField(name);
        if (!Modifier.isStatic(f.getModifiers())) throw new NoSuchFieldException(name);
        return f.getInt(null);
    }

    record Msg(int code, int cls, String text) {}

    static final Pattern MSG = Pattern.compile("@!@!@STARTMSG (\\d+):(\\d+) @!@!@\\R(.*?)@!@!@ENDMSG \\1 @!@!@", Pattern.DOTALL);

    static List<Msg> messages(String log) {
        List<Msg> list = new ArrayList<>();
        Matcher m = MSG.matcher(log);
        while (m.find()) list.add(new Msg(Integer.parseInt(m.group(1)), Integer.parseInt(m.group(2)), m.group(3).strip()));
        return list;
    }

    /** A source location for the editor's problem matcher. */
    record Loc(String module, int line, int col, String message) {}

    /** One state of a trace, with values as TLC printed them. */
    static final class TState {
        int n;
        String action;
        final LinkedHashMap<String, String> vars = new LinkedHashMap<>();
    }

    static final class Trace {
        final List<TState> states = new ArrayList<>();
        Integer loopTo;            // lasso: index of the state the last step goes back to
        String loopAction;
        boolean stutter;           // lasso: stutters forever after the last state
        List<String> varOrder = new ArrayList<>();
        int stepCount() { return states.isEmpty() ? 0 : states.size() - 1 + (loopTo != null || stutter ? 1 : 0); }
    }

    /** What one SANY or TLC run produced. */
    static final class Run {
        String kind = "error";      // pass | violation | property | deadlock | error | parse-error | parse-ok | timeout
        String name;                // the violated invariant or property
        String propertyKind;        // invariant | action property | temporal property
        String message = "";        // error text
        long distinct = -1, generated = -1;
        int depth = -1;
        Trace trace;
        final LinkedHashMap<String, long[]> coverage = new LinkedHashMap<>(); // action -> {distinct, generated}
        boolean coverageRan;
        final List<String> warnings = new ArrayList<>();
        /** Variables TLC says the behavior spec's [Next]_v leaves out of v (message 2140). */
        final List<String> subscriptGaps = new ArrayList<>();
        final List<Loc> locs = new ArrayList<>();
        String log = "";
        double seconds;
        Path rawTraceJson;

        String describe() {
            return switch (kind) {
                case "violation" -> "violation " + name;
                case "property" -> "property " + name;
                case "error" -> "error: " + firstLine(message);
                case "parse-error" -> "parse-error: " + firstLine(message);
                case "timeout" -> "timeout";
                default -> kind;
            };
        }
    }

    // ----- SANY -----

    static final Pattern SANY_LOC = Pattern.compile("line (\\d+), col(?:umn)? (\\d+)(?: to line \\d+, col(?:umn)? \\d+)? of module (\\w+)");
    static final Pattern SANY_PARSE_LOC = Pattern.compile("at line (\\d+), column (\\d+)");

    Run sany(Path work, String module) {
        ProcResult r = exec(List.of(javaBin(), "-cp", jar().toString(), "tla2sany.SANY", module + ".tla"), work, 120);
        Run run = new Run();
        run.log = r.output;
        run.seconds = r.seconds;
        String o = r.output;
        boolean failed = o.contains("***Parse Error***") || o.contains("*** Errors:") || o.contains("Fatal errors")
                || o.contains("Could not parse") || o.contains("Cannot find source file") || r.timedOut;
        if (!failed) { run.kind = "parse-ok"; return run; }
        run.kind = "parse-error";
        run.locs.addAll(sanyLocs(o, module));
        run.message = run.locs.isEmpty() ? sanyGist(o) : run.locs.get(0).message;
        return run;
    }

    /** Pair SANY locations with the message lines that follow them. */
    static List<Loc> sanyLocs(String o, String defaultModule) {
        List<Loc> locs = new ArrayList<>();
        List<String> lines = splitLines(o);
        if (o.contains("***Parse Error***")) {
            String mod = defaultModule;
            Matcher mm = Pattern.compile("(?:In module|Could not parse module) (\\w+)").matcher(o);
            if (mm.find()) mod = mm.group(1);
            for (int i = 0; i < lines.size(); i++) {
                if (!lines.get(i).contains("***Parse Error***")) continue;
                for (int j = i + 1; j < lines.size(); j++) {
                    String l = lines.get(j).strip();
                    if (l.isEmpty()) continue;
                    Matcher m = SANY_PARSE_LOC.matcher(l);
                    if (m.find()) locs.add(new Loc(mod, Integer.parseInt(m.group(1)), Integer.parseInt(m.group(2)), l));
                    else locs.add(new Loc(mod, 0, 0, l));
                    break;
                }
            }
            return locs;
        }
        for (int i = 0; i < lines.size(); i++) {
            Matcher m = SANY_LOC.matcher(lines.get(i));
            if (!m.find() || !lines.get(i).strip().startsWith("line ")) continue;
            StringBuilder msg = new StringBuilder();
            int j = i + 1;
            while (j < lines.size() && lines.get(j).isBlank()) j++;
            while (j < lines.size() && !lines.get(j).isBlank()) { msg.append(msg.length() > 0 ? " " : "").append(lines.get(j).strip()); j++; }
            locs.add(new Loc(m.group(3), Integer.parseInt(m.group(1)), Integer.parseInt(m.group(2)), msg.toString()));
        }
        if (locs.isEmpty()) {
            Matcher m = Pattern.compile("Cannot find source file for module (\\w+)").matcher(o);
            if (m.find()) locs.add(new Loc(defaultModule, 0, 0, "cannot find module " + m.group(1)
                    + " (only this folder and the standard modules are searched)"));
        }
        return locs;
    }

    static String sanyGist(String o) {
        for (String l : splitLines(o)) {
            String t = l.strip();
            if (t.isEmpty() || t.startsWith("****** SANY") || t.startsWith("Parsing file") || t.startsWith("Semantic processing")
                    || t.startsWith("Linting")) continue;
            return t;
        }
        return "SANY rejected the module";
    }

    // ----- PlusCal -----

    static boolean isPlusCal(String text) {
        return Pattern.compile("--(fair\\s+)?algorithm\\b").matcher(text).find();
    }

    /** Translate a PlusCal module in a scratch copy. Returns the new text, or throws a Run with the error. */
    String translate(Path file, String slug, List<String> problems) {
        Path dir = outDir.resolve("pcal").resolve(slug);
        recreateDir(dir);
        Path copy = dir.resolve(file.getFileName());
        copyFile(file, copy);
        ProcResult r = exec(List.of(javaBin(), "-cp", jar().toString(), "pcal.trans", "-nocfg", copy.getFileName().toString()), dir, 120);
        if (r.exit != 0 || !r.output.contains("Translation completed")) {
            String msg = r.output.lines().map(String::strip)
                    .filter(l -> !l.isEmpty() && !l.startsWith("pcal.trans Version") && !l.startsWith("Unrecoverable error"))
                    .collect(Collectors.joining(" "));
            problems.add(msg.isEmpty() ? "pcal.trans failed" : msg);
            return null;
        }
        return readString(copy);
    }

    // ----- TLC -----

    /** Options for one TLC run beyond the fixed invocation of AUTHORING §8.3. */
    static final class TlcOpts {
        boolean coverage;
        int[] simulate;
        Path dumpDot;
        String postCondition;     // `./tla validate` only (AUTHORING §7.12): Module!Op in a separate module
        int timeout = DEFAULT_TIMEOUT;
    }

    /** JVM resource caps for TLC child processes (not TLC options; AUTHORING 8.3 is unchanged). */
    static String envOr(String k, String d) { String v = System.getenv(k); return v == null || v.isBlank() ? d : v.strip(); }

    /** Parallel TLC runs per engine call: TLA_JOBS, else min(cap, cpus/4, 2) so parallel builders cannot exhaust memory. */
    static int jobsLimit(int cap) {
        String v = System.getenv("TLA_JOBS");
        if (v != null && v.matches("\\d+")) return Math.max(1, Math.min(cap, Integer.parseInt(v)));
        return Math.max(1, Math.min(Math.min(cap, 2), Runtime.getRuntime().availableProcessors() / 4));
    }

    Run tlc(Path work, String module, String cfgName, String slug, TlcOpts o) {
        Path states = outDir.resolve("states").resolve(slug);
        Path traceJson = outDir.resolve(slug + ".trace.json");
        deleteTree(states);
        try { Files.deleteIfExists(traceJson); } catch (IOException ignored) { }
        List<String> cmd = new ArrayList<>(List.of(javaBin(), "-XX:+UseParallelGC", "-XX:ParallelGCThreads=1", "-Xmx" + envOr("TLA_TLC_HEAP", "1g"), "-cp", jar().toString(), "tlc2.TLC",
                "-tool", "-workers", "1", "-fp", "7", "-seed", "1", "-noGenerateSpecTE", "-lncheck", "final",
                "-metadir", states.toString(), "-dumpTrace", "json", traceJson.toString()));
        if (o.coverage) cmd.addAll(List.of("-coverage", "1"));
        if (o.simulate != null) cmd.addAll(List.of("-simulate", "num=" + o.simulate[1], "-depth", String.valueOf(o.simulate[0])));
        if (o.dumpDot != null) cmd.addAll(List.of("-dump", "dot,actionlabels", o.dumpDot.toString()));
        if (o.postCondition != null) cmd.addAll(List.of("-postCondition", o.postCondition));
        cmd.addAll(List.of("-config", cfgName, module));
        mkdirs(outDir);
        ProcResult r = exec(cmd, work, o.timeout);
        deleteTree(states);
        Run run = classify(r, o);
        run.coverageRan = o.coverage;
        if (Files.isRegularFile(traceJson)) run.rawTraceJson = traceJson;
        if (run.trace != null && run.rawTraceJson != null) {
            try {
                Object j = Json.parse(readString(traceJson));
                if (j instanceof Map<?, ?> m && m.get("vars") instanceof List<?> vs)
                    run.trace.varOrder = vs.stream().map(String::valueOf).toList();
            } catch (RuntimeException ignored) { }
        }
        if (run.trace != null && run.trace.varOrder.isEmpty() && !run.trace.states.isEmpty())
            run.trace.varOrder = new ArrayList<>(run.trace.states.get(0).vars.keySet());
        return run;
    }

    /** Map TLC's "-tool" message stream to an outcome, counts, a trace and coverage. */
    Run classify(ProcResult r, TlcOpts o) {
        Codes c = codes();
        Run run = new Run();
        run.log = r.output;
        run.seconds = r.seconds;
        if (r.timedOut) { run.kind = "timeout"; run.message = "TLC did not finish within " + o.timeout + " s"; return run; }
        String decided = null;
        Trace trace = null;
        for (Msg m : messages(r.output)) {
            int code = m.code;
            if (code == c.c("TLC_INVARIANT_VIOLATED_BEHAVIOR") || code == c.c("TLC_INVARIANT_VIOLATED_INITIAL")) {
                if (decided == null) { decided = "violation"; run.propertyKind = "invariant"; run.name = group(m.text, "[Ii]nvariant (\\S+) is violated"); }
                if (code == c.c("TLC_INVARIANT_VIOLATED_INITIAL")) trace = initialStateTrace(m.text);
            } else if (code == c.c("TLC_ACTION_PROPERTY_VIOLATED_BEHAVIOR")) {
                if (decided == null) { decided = "property"; run.propertyKind = "action property"; run.name = group(m.text, "property (\\S+) is violated"); }
            } else if (code == c.c("TLC_TEMPORAL_PROPERTY_VIOLATED")) {
                if (decided == null) { decided = "property"; run.propertyKind = "temporal property"; run.name = group(m.text, "property (\\S+) was violated"); }
            } else if (code == c.c("TLC_PROPERTY_VIOLATED_INITIAL")) {
                // Observed text: "Property P is violated by the initial state:" followed by the state.
                if (decided == null) { decided = "property"; run.propertyKind = "property"; run.name = group(m.text, "[Pp]roperty (\\S+) is violated"); }
                trace = initialStateTrace(m.text);
            } else if (code == c.c("TLC_DEADLOCK_REACHED")) {
                if (decided == null) decided = "deadlock";
            } else if (code == c.c("TLC_PARSING_FAILED")) {
                if (decided == null) { decided = "parse-error"; run.message = looseText(r.output); run.locs.addAll(sanyLocs(r.output, "?")); }
            } else if (code == c.c("TLC_SUCCESS")) {
                if (decided == null) decided = "pass";
            } else if (code == c.c("TLC_STATS")) {
                Matcher s = Pattern.compile("([\\d,]+) states generated, ([\\d,]+) distinct states found").matcher(m.text);
                if (s.find()) { run.generated = num(s.group(1)); run.distinct = num(s.group(2)); }
            } else if (code == c.c("TLC_STATS_SIMU")) {
                Matcher s = Pattern.compile("states generated: ([\\d,]+)").matcher(m.text);
                if (s.find()) run.generated = num(s.group(1));
            } else if (code == c.c("TLC_SEARCH_DEPTH")) {
                Matcher s = Pattern.compile("search is (\\d+)").matcher(m.text);
                if (s.find()) run.depth = Integer.parseInt(s.group(1));
            } else if (code == c.c("TLC_STATE_PRINT2") || code == c.c("TLC_STATE_PRINT1")) {
                if (trace == null) trace = new Trace();
                trace.states.add(parseState(m.text));
            } else if (code == c.c("TLC_STATE_PRINT3")) {
                if (trace == null) trace = new Trace();
                trace.stutter = true;
            } else if (code == c.c("TLC_BACK_TO_STATE")) {
                if (trace == null) trace = new Trace();
                Matcher b = Pattern.compile("^(\\d+): Back to state(?::\\s*<(\\S+))?").matcher(m.text);
                if (b.find()) { trace.loopTo = Integer.parseInt(b.group(1)); trace.loopAction = b.group(2); }
            } else if (code == c.c("TLC_COVERAGE_NEXT")) {
                Matcher v = Pattern.compile("^<(\\S+) line (\\d+)[^>]*>: (\\d+):(\\d+)").matcher(m.text);
                if (v.find()) {
                    String name = v.group(1).equals("Next") ? "Next (unnamed disjunct, line " + v.group(2) + ")" : v.group(1);
                    long[] prev = run.coverage.get(name);
                    long d = Long.parseLong(v.group(3)), g = Long.parseLong(v.group(4));
                    run.coverage.put(name, prev == null ? new long[] {d, g} : new long[] {prev[0] + d, prev[1] + g});
                }
            } else if (code == c.c("TLC_SUBSCRIPT_CONTAIN_NO_STATE_VAR")) {
                // "The subscript of the next-state relation specified by the specification does not
                // seem to contain the state variable lap". TLC sends it when, with every definition
                // expanded, the variable is not a component of the subscript tuple (nested tuples
                // count; `elapsed + lap` or `IF lap > 9 THEN 1 ELSE 0` do not).
                run.warnings.add(m.text);
                Matcher v = Pattern.compile("state variable (\\w+)").matcher(m.text);
                if (v.find() && !run.subscriptGaps.contains(v.group(1))) run.subscriptGaps.add(v.group(1));
            } else if (m.cls == c.cls("WARNING")) {
                run.warnings.add(m.text);
            } else if (m.cls == c.cls("ERROR") || m.cls == c.cls("TLCBUG")) {
                if (code == c.c("TLC_NESTED_EXPRESSION")) {
                    Matcher l = Pattern.compile("Line (\\d+), column (\\d+) to line \\d+, column \\d+ in (\\w+)").matcher(m.text);
                    if (l.find()) run.locs.add(new Loc(l.group(3), Integer.parseInt(l.group(1)), Integer.parseInt(l.group(2)), firstLine(run.message)));
                    continue;
                }
                if (code == c.c("TLC_BEHAVIOR_UP_TO_THIS_POINT") || code == c.c("TLC_COUNTER_EXAMPLE")) continue;
                if (decided == null) {
                    decided = "error";
                    run.message = m.text;
                    Matcher l = SANY_LOC.matcher(m.text);
                    if (l.find()) run.locs.add(new Loc(l.group(3), Integer.parseInt(l.group(1)), Integer.parseInt(l.group(2)), firstLine(m.text)));
                }
            }
        }
        if (decided == null) {
            if (r.exit == 0) decided = "pass";
            else { decided = "error"; run.message = "TLC stopped with exit code " + r.exit + ": " + firstLine(looseText(r.output)); }
        }
        run.kind = decided;
        run.trace = trace;
        if (run.name == null && (decided.equals("violation") || decided.equals("property"))) run.name = "?";
        // A simulation that stops early reports a "states generated" count that differs from run to
        // run, even with -workers 1 -seed 1; its verdict and trace do not. Leave the count unknown so
        // that facts stay reproducible (DECISIONS: chapter 12 builder, open question 4).
        if (o.simulate != null && !decided.equals("pass")) run.generated = -1;
        return run;
    }

    /** An initial-state violation prints the state inside the message itself, after its first line. */
    static Trace initialStateTrace(String text) {
        int nl = text.indexOf('\n');
        Trace t = new Trace();
        if (nl > 0) t.states.add(parseState("1: <Initial predicate>\n" + text.substring(nl + 1)));
        return t;
    }

    static TState parseState(String text) {
        TState s = new TState();
        List<String> lines = splitLines(text);
        Matcher h = Pattern.compile("^(\\d+): (.*)$").matcher(lines.isEmpty() ? "" : lines.get(0));
        if (h.matches()) {
            s.n = Integer.parseInt(h.group(1));
            String head = h.group(2).strip();
            if (head.startsWith("<Initial predicate>")) s.action = "Init";
            else if (head.startsWith("<")) {
                String a = head.substring(1).split("[\\s>]", 2)[0];
                int paren = a.indexOf('(');
                s.action = paren > 0 ? a.substring(0, paren) : a;
            } else s.action = head;
        }
        String current = null;
        StringBuilder value = new StringBuilder();
        for (int i = 1; i < lines.size(); i++) {
            String l = lines.get(i);
            Matcher v = Pattern.compile("^(?:/\\\\ )?([A-Za-z_][A-Za-z0-9_]*) = (.*)$").matcher(l);
            boolean starts = l.startsWith("/\\ ") || (current == null && v.matches());
            if (starts && v.matches()) {
                if (current != null) s.vars.put(current, value.toString().strip());
                current = v.group(1);
                value = new StringBuilder(v.group(2));
            } else if (current != null) {
                value.append('\n').append(l);
            }
        }
        if (current != null) s.vars.put(current, value.toString().strip());
        return s;
    }

    /** Text outside the -tool message envelopes (SANY prints parse errors there). */
    static String looseText(String log) {
        String s = MSG.matcher(log).replaceAll("");
        return s.lines().filter(l -> !l.startsWith("Parsing file") && !l.startsWith("Semantic processing")
                && !l.startsWith("Linting") && !l.isBlank()).collect(Collectors.joining("\n"));
    }

    // ----- Normalisation (AUTHORING §8.5b) -----

    String normalise(String s) {
        String r = s;
        for (Path base : List.of(outDir, courseRoot, toolRoot)) {
            String abs = base.toAbsolutePath().toString();
            r = r.replace(abs + "/", "").replace(abs + "\\", "").replace(abs, ".");
        }
        r = r.replaceAll("/tmp/(?:tla-\\d+/)?tlc-\\d+/", "<tmp>/");
        r = r.replaceAll("\\[pid: \\d+\\]", "[pid]");
        r = r.replaceAll("on \\d+ cores with \\d+MB heap and \\d+MB offheap memory", "on <cores> cores with <heap> heap and <offheap> offheap memory");
        r = r.replaceAll("\\((Linux|Mac OS X|Windows)[^)]*\\)", "(<os, jdk>)");
        r = r.replaceAll("with fp \\d+ and seed -?\\d+", "with fp <fp> and seed <seed>");
        r = r.replaceAll("\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}:\\d{2}", "<time>");
        r = r.replaceAll("Finished in \\S+ at", "Finished in <duration> at");
        r = r.replaceAll(" \\([\\d,]+ d?s/min\\)", "");
        r = r.replaceAll("/home/[^/\\s]+/", "~/").replaceAll("/Users/[^/\\s]+/", "~/").replaceAll("C:\\\\Users\\\\[^\\\\\\s]+\\\\", "~\\\\");
        String host = hostName();
        if (host != null && host.length() > 2) r = r.replace(host, "<host>");
        return r;
    }

    static String hostName() {
        try { return java.net.InetAddress.getLocalHost().getHostName(); } catch (Exception e) { return null; }
    }

    // =====================================================================
    // 6. Checking one cfg: outcome, witnesses, coverage, output
    // =====================================================================

    enum Style { PLAIN, OK, BAD, WARN, DIM, HEAD }

    record Line(Style style, String text) {}

    /** The result of checking one target. `lines` is the learner-facing report. */
    static final class CheckResult {
        final Target target;
        final List<Line> lines = new ArrayList<>();
        int exit;
        Run run;
        Outcome compared;
        boolean starter;
        List<String> openGaps = List.of();   // "File.tla g1" for every unfinished region
        // For grading a run of several cfgs of one item together (gradeAgainstGoals):
        Outcome goal;             // the cfg's @goal, or null
        int filledGaps;           // GAP regions in this working copy with no `\* GAP` placeholder left
        boolean distinctGoalMet;  // met a @goal that differs from the starter's @expect
        boolean subscriptFailed;  // `@subscript: all` and TLC reported a variable missing from the box
        int starterAt = -1;       // index in `lines` of a "starter state" verdict, or -1
        int nextAt = -1;          // index of the "next: fill ..." line after it, or -1
        String key;
        String summary;           // one line for --all
        CheckResult(Target t) { this.target = t; }
        void add(Style s, String text) { lines.add(new Line(s, text)); }
        String plain(boolean abridged) {
            StringBuilder b = new StringBuilder();
            for (Line l : lines) {
                if (abridged && (l.text.startsWith("hints: ") || l.text.startsWith("raw log: "))) continue;
                b.append(l.text).append('\n');
            }
            return b.toString();
        }
    }

    /** Is this path course content, where authoring rules are enforced (not a learner's scratch file)? */
    boolean isCourseContent(Path p) {
        String r = rel(p);
        for (String d : CONTENT_DIRS) if (r.startsWith(d + "/")) return true;
        return r.startsWith("solutions/");
    }

    static String slug(String s) { return s.replaceAll("[^A-Za-z0-9._-]+", "__"); }

    /** Copy the layers into a fresh working directory. Only regular files at the top level are copied. */
    Path stage(String slugName, List<Path> layers) {
        Path work = outDir.resolve("work").resolve(slugName);
        recreateDir(work);
        for (Path layer : layers)
            for (Path f : listDir(layer))
                if (Files.isRegularFile(f) && !f.getFileName().toString().endsWith(".md")) copyFile(f, work.resolve(f.getFileName()));
        return work;
    }

    /** Which original file supplied this module in the layered working copy (for editor locations). */
    String originOf(Target t, String module) {
        for (int i = t.layers.size() - 1; i >= 0; i--) {
            Path p = t.layers.get(i).resolve(module + ".tla");
            if (Files.isRegularFile(p)) return rel(p);
        }
        return module + ".tla";
    }

    /**
     * Check one cfg. In committed mode (CI, facts) the run is compared with @expect, as the file is
     * committed. In learner mode the GAP state decides between @expect and @goal (AUTHORING §7.8).
     */
    CheckResult checkTarget(Target t, boolean committed) {
        CheckResult res = new CheckResult(t);
        res.key = factKey(t.cfg);
        String where = rel(t.cfg);
        Cfg cfg = new Cfg(t.cfg, where);
        Outcome expect = cfg.expect();
        Outcome goal = cfg.goal();
        cfg.subscriptAll();   // a malformed @subscript header is a setup problem in every mode
        String module = moduleOfCfg(t.cfg);
        String runSlug = slug(t.id != null ? t.id + "__" + t.cfg.getFileName() : res.key);
        Path work = stage(runSlug, t.layers);
        if (!Files.isRegularFile(work.resolve(module + ".tla")))
            throw new Setup(where + " checks module " + module + " but there is no " + module + ".tla next to it");
        int logEntries = stageTraceLog(cfg, t.layers, work);   // -1 unless the cfg names a log (`@log:`)

        // GAP state across every .tla and the cfg in the working copy.
        List<Region> regions = new ArrayList<>();
        for (Path f : listDir(work)) {
            String n = f.getFileName().toString();
            if (n.endsWith(".tla") || n.equals(t.cfg.getFileName().toString()))
                regions.addAll(scanGaps(n, withoutTranslation(readLines(f))));
        }
        List<Region> open = regions.stream().filter(Region::unfinished).toList();
        res.filledGaps = regions.size() - open.size();
        res.goal = goal;
        boolean reviewLike = regions.isEmpty() && goal != null;
        Outcome target;
        if (committed || goal == null) target = expect;
        else if (!open.isEmpty()) target = expect;
        else target = goal;
        res.starter = !committed && !open.isEmpty();
        res.openGaps = open.stream().map(r -> r.file() + " " + r.id()).toList();
        res.compared = target;

        String consts = cfg.constantsSummary();
        String label = t.id != null ? t.id : res.key;
        res.add(Style.HEAD, label + "  " + t.cfg.getFileName() + (consts.isEmpty() ? "" : "  (" + consts + ")"));

        // PlusCal: regenerate the translation of the file being checked.
        Path moduleFile = work.resolve(module + ".tla");
        if (isPlusCal(readString(moduleFile))) {
            List<String> problems = new ArrayList<>();
            String translated = translate(moduleFile, runSlug, problems);
            if (translated == null) {
                Run pr = new Run();
                pr.kind = "parse-error";
                pr.message = "PlusCal: " + problems.get(0);
                return finishParse(res, t, pr, target, expect, goal, reviewLike, open, committed);
            }
            String before = readString(moduleFile);
            if (!translated.equals(before)) {
                if (committed) {
                    res.add(Style.BAD, "PlusCal translation is out of date in " + originOf(t, module) + "; run ./tla check on it to refresh");
                    res.exit = 1;
                    res.summary = "stale PlusCal translation";
                    return res;
                }
                writeString(moduleFile, translated);
                Path origin = courseRoot.resolve(originOf(t, module));
                if (Files.isRegularFile(origin)) writeString(origin, translated);
                res.add(Style.PLAIN, "PlusCal translated (translation updated in " + originOf(t, module) + ")");
            } else res.add(Style.PLAIN, "PlusCal translated (translation up to date)");
        }

        Run sany = sany(work, module);
        if (!sany.kind.equals("parse-ok") || target.kind.equals("parse-ok") || target.kind.equals("parse-error"))
            return finishParse(res, t, sany, target, expect, goal, reviewLike, open, committed);
        res.add(Style.PLAIN, "parse ok");

        TlcOpts opts = new TlcOpts();
        opts.timeout = cfg.timeout();
        opts.simulate = cfg.simulate();
        List<String> cov = cfg.coverage();
        opts.coverage = (cov != null && !cov.contains("off")) || target.kind.equals("coverage-gap");
        Run run = tlc(work, module, t.cfg.getFileName().toString(), runSlug, opts);
        res.run = run;
        saveLog(runSlug, run.log);
        res.add(Style.PLAIN, "model check: " + summarise(run));
        if (logEntries >= 0) res.add(Style.PLAIN, "trace validation: " + traceVerdict(run, logEntries));
        for (String w : run.warnings) res.add(Style.WARN, "TLC warning: " + firstLine(w));
        for (Loc l : run.locs) res.add(Style.BAD, "  " + originOf(t, l.module) + ":" + l.line + ":" + l.col + ": " + l.message);

        boolean met = matches(target, run);
        // `@subscript: all`: what is wrong with the box, or null. TLC analyses the subscript only
        // when it reads the box from a SPECIFICATION; with INIT and NEXT it never sees one, so a
        // cfg without SPECIFICATION cannot meet this header.
        List<String> specNames = cfg.names("SPECIFICATION");
        String specName = specNames.isEmpty() ? null : specNames.get(0);
        String subProblem = !cfg.subscriptAll() ? null
                : specName == null ? "@subscript: all checks the box of a SPECIFICATION, and this cfg uses INIT and NEXT"
                : !run.subscriptGaps.isEmpty() ? "the subscript of " + specName + " leaves out " + String.join(", ", run.subscriptGaps) : null;
        boolean authoringStrict = committed || isCourseContent(t.cfg);
        boolean ai = isAiItem(t);
        if (res.starter) {
            if (met) {
                res.starterAt = res.lines.size();
                // An AI item's starter line names neither the outcome nor the goal: the learner
                // judges the canned output from the model-check line before being told anything.
                res.add(Style.OK, ai ? AI_STARTER : "starter state: expected outcome met (" + target + ")");
                String ids = open.stream().map(Region::id).distinct().collect(Collectors.joining(", "));
                res.nextAt = res.lines.size();
                res.add(Style.PLAIN, "next: fill " + ids + (goal != null && !ai ? "; the goal is: " + goal : ""));
                res.exit = 0;
            } else if (goal != null && matches(goal, run)) {
                Region r0 = open.get(0);
                res.add(Style.WARN, r0.id + " still has its GAP marker; delete it when you've written your answer.");
                res.exit = 1;
            } else {
                res.add(Style.BAD, "starter state: expected " + target + ", got " + describeAgainst(target, run));
                res.exit = 1;
            }
        } else if (reviewLike && !committed && !met && matches(expect, run)) {
            res.starterAt = res.lines.size();
            res.add(Style.OK, ai ? AI_STARTER : "starter state: the flaw is still there (" + expect + "); the goal is: " + goal);
            res.starter = true;
            res.exit = 0;
        } else if (met) {
            boolean isGoal = goal != null && target == goal;
            int verdictAt = res.lines.size();
            res.add(Style.OK, (isGoal ? "goal met: " : "expected outcome met: ") + target);
            res.exit = 0;
            if (target.kind.equals("pass")) {
                int extra = witnessesAndCoverage(res, t, cfg, work, module, run, runSlug, authoringStrict);
                res.exit = Math.max(res.exit, extra);
                // TLC found no violation, but a coverage or witness check failed: a pass that
                // may be vacuous is not a met outcome, so the verdict line must not say "met".
                if (extra != 0)
                    res.lines.set(verdictAt, new Line(Style.BAD, (isGoal ? "goal not met: " : "expected outcome not met: ")
                            + "no violation found, but the coverage or witness check below failed"));
            }
            // `@subscript: all`: TLC explores only Next steps and complete stuttering steps, so no
            // property can see a box whose subscript leaves a variable out; TLC's own analysis can.
            if (subProblem != null)
                res.lines.set(verdictAt, new Line(Style.BAD, (isGoal ? "goal not met: " : "expected outcome not met: ")
                        + "TLC got " + target + ", but " + subProblem));
            res.distinctGoalMet = isGoal && res.exit == 0 && !goal.equals(expect) && subProblem == null;
        } else {
            res.add(Style.BAD, (goal != null && target == goal ? "goal not met: expected " : "expected outcome not met: expected ")
                    + target + ", got " + describeAgainst(target, run));
            res.exit = 1;
        }

        if (!res.starter && subProblem != null) {
            res.add(Style.BAD, specName == null ? SUBSCRIPT_NO_SPEC_TEXT : subscriptGapText(run.subscriptGaps));
            res.add(Style.PLAIN, "revisit " + SUBSCRIPT_LESSON + ": " + shortUrl(SUBSCRIPT_LESSON));
            res.exit = 1;
            res.subscriptFailed = true;
        }
        if (run.trace != null) {
            writeLastTrace(res, run);
            res.add(Style.PLAIN, "trace (changed variables only; ./tla trace --full shows all):");
            for (String l : prettyTrace(run.trace, false)) res.add(Style.DIM, l);
        }
        res.summary = (res.starter ? "starter: " : "") + (met && res.subscriptFailed ? subProblem
                : met ? target.toString() : run.describe());
        footer(res, runSlug);
        return res;
    }

    /**
     * The starter line of an AI item (chapters/NN-.../ai/). It names neither the starter outcome
     * nor the goal, so that it gives away neither the verdict nor the kind of flaw before the
     * learner has judged the canned output (DECISIONS, chapter 15 integrity round, open question 1a).
     */
    static final String AI_STARTER = "starter state: the AI item as shipped; judge it from the lines above before you change anything";

    static boolean isAiItem(Target t) { return t.id != null && t.id.matches("\\d\\d-ai\\d+"); }

    /**
     * Grade the cfgs of one item together. Once any of them has left its starter state (a GAP
     * region filled, or a goal met that differs from the starter's @expect), a cfg that still
     * reports "starter state" is graded against its @goal and counts as not met: otherwise a
     * partial fix prints "N of N checks met their expected outcome" and exits 0 (DECISIONS,
     * chapter 09 integrity round, open question 1a).
     */
    void gradeAgainstGoals(List<CheckResult> group) {
        CheckResult moved = null;
        for (CheckResult r : group) if (r.filledGaps > 0 || r.distinctGoalMet) { moved = r; break; }
        if (moved == null) return;
        String why = moved.filledGaps > 0 ? "a GAP region of this item is filled"
                : moved.target.cfg.getFileName() + " already meets its goal";
        for (CheckResult r : group) {
            if (!r.starter || r.exit != 0 || r.goal == null || r.starterAt < 0 || r.run == null) continue;
            String open = r.openGaps.stream().map(x -> x.substring(x.lastIndexOf(' ') + 1)).distinct().collect(Collectors.joining(", "));
            Line verdict;
            if (!open.isEmpty() && matches(r.goal, r.run))
                verdict = new Line(Style.WARN, open + (open.contains(",") ? " still have their" : " still has its")
                        + " GAP marker; delete it when you've written your answer.");
            else verdict = new Line(Style.BAD, "goal not met: expected " + r.goal + ", got " + describeAgainst(r.goal, r.run));
            Line note = new Line(Style.PLAIN, "graded against its goal, because " + why
                    + (open.isEmpty() ? "" : " (still open here: " + open + ")"));
            r.lines.set(r.starterAt, verdict);
            if (r.nextAt >= 0) r.lines.set(r.nextAt, note);
            else r.lines.add(r.starterAt + 1, note);
            r.starter = false;
            r.exit = 1;
            r.summary = verdict.text;
        }
    }

    CheckResult finishParse(CheckResult res, Target t, Run sany, Outcome target, Outcome expect, Outcome goal,
                            boolean reviewLike, List<Region> open, boolean committed) {
        res.run = sany;
        String runSlug = slug(t.id != null ? t.id + "__" + t.cfg.getFileName() : res.key);
        saveLog(runSlug, sany.log);
        if (sany.kind.equals("parse-ok")) res.add(Style.PLAIN, "parse ok");
        else {
            res.add(Style.PLAIN, "parse error: " + firstLine(sany.message));
            for (Loc l : sany.locs) res.add(Style.BAD, "  " + originOf(t, l.module) + ":" + l.line + ":" + l.col + ": " + l.message);
        }
        boolean met = matches(target, sany);
        boolean ai = isAiItem(t);
        String what = res.starter ? "starter state: expected outcome met (" : (goal != null && target == goal ? "goal met: " : "expected outcome met: ");
        if (met) {
            if (res.starter) res.starterAt = res.lines.size();
            res.add(Style.OK, res.starter ? (ai ? AI_STARTER : what + target + ")") : what + target);
            res.distinctGoalMet = !res.starter && goal != null && target == goal && !goal.equals(expect);
            res.exit = 0;
        } else if (reviewLike && !committed && matches(expect, sany)) {
            res.starterAt = res.lines.size();
            res.add(Style.OK, ai ? AI_STARTER : "starter state: the flaw is still there (" + expect + "); the goal is: " + goal);
            res.starter = true;
            res.exit = 0;
        } else {
            res.add(Style.BAD, (res.starter ? "starter state: expected " : "expected outcome not met: expected ") + target + ", got " + sany.describe());
            res.exit = 1;
        }
        res.summary = (res.starter ? "starter: " : "") + (met ? target.toString() : sany.describe());
        footer(res, runSlug);
        return res;
    }

    void footer(CheckResult res, String runSlug) {
        if (res.target.id != null && res.exit != 0 || res.target.id != null && res.starter)
            res.add(Style.DIM, "hints: " + shortUrl(res.target.id));
        res.add(Style.DIM, "raw log: " + rel(outDir.resolve(runSlug + ".log")));
    }

    void saveLog(String runSlug, String log) {
        mkdirs(outDir);
        writeString(outDir.resolve(runSlug + ".log"), log);
    }

    static boolean matches(Outcome o, Run run) {
        return switch (o.kind()) {
            case "pass" -> run.kind.equals("pass");
            case "violation" -> run.kind.equals("violation") && o.arg().equals(run.name);
            case "property" -> run.kind.equals("property") && o.arg().equals(run.name);
            case "deadlock" -> run.kind.equals("deadlock");
            case "error" -> run.kind.equals("error") && Pattern.compile(o.arg()).matcher(run.message).find();
            case "parse-error" -> run.kind.equals("parse-error") && (o.arg() == null || Pattern.compile(o.arg()).matcher(run.message).find());
            case "parse-ok" -> run.kind.equals("parse-ok");
            case "coverage-gap" -> run.kind.equals("pass") && run.coverageRan && neverFired(run, o.arg());
            // Trace validation (AUTHORING §7.12). The whole log was matched exactly when the
            // acceptance invariant TraceUnfinished (l < Len(Trace)) is violated; any other
            // violation is a different outcome. With the course's TraceSpec shape (Init sets
            // l = 0, every step matches Trace[l + 1] and sets l' = l + 1), the state at BFS
            // level j has matched j - 1 entries, so when no violation is found TLC's depth
            // (the deepest level, equal to TLCGet("stats").diameter, both observed on the
            // pinned jar) is the 1-based index of the first entry no behavior can match.
            case "trace-accepted" -> run.kind.equals("violation") && TRACE_DONE.equals(run.name);
            case "trace-rejected" -> run.kind.equals("pass") && ("at=" + run.depth).equals(o.arg());
            default -> false;
        };
    }

    /** A run, described in the terms of the expected outcome: a TraceSpec run reads as trace-accepted or trace-rejected at=k (AUTHORING §7.12). */
    static String describeAgainst(Outcome target, Run run) {
        if (target.kind().startsWith("trace-")) {
            if (run.kind.equals("pass") && run.distinct == 0) return "pass with no initial state (Init allows none)";
            if (run.kind.equals("pass") && run.depth >= 0) return "trace-rejected at=" + run.depth;
            if (run.kind.equals("violation") && TRACE_DONE.equals(run.name)) return "trace-accepted";
        }
        return run.describe();
    }

    /**
     * Did `act` take a step? TLC's coverage names the actions it reached at the leaves of Next's
     * disjunction, so an action that is itself a disjunction of actions (a PlusCal process, of its
     * labels) has no entry of its own: it fired when one of the actions it is built from fired.
     */
    static boolean fired(Run run, String act, ModuleText m) {
        long[] c = run.coverage.get(act);
        if (c != null) return c[1] > 0;
        for (String s : m.subActions(act)) {
            long[] k = run.coverage.get(s);
            if (k != null && k[1] > 0) return true;
        }
        return false;
    }

    static boolean neverFired(Run run, String action) {
        long[] c = run.coverage.get(action);
        return c != null && c[1] == 0;
    }

    static String summarise(Run run) {
        String counts = run.distinct >= 0 ? run.distinct + " distinct states" : run.generated >= 0 ? run.generated + " states generated" : "";
        String tr = "";
        if (run.trace != null && !run.trace.states.isEmpty()) {
            int k = run.trace.states.size();
            if (k == 1 && run.trace.loopTo == null && !run.trace.stutter) tr = "an initial state violates it";
            else if (run.trace.loopTo != null) tr = "lasso of " + k + " states, looping back to state " + run.trace.loopTo;
            else if (run.trace.stutter) tr = "trace of " + k + " states, then stuttering forever";
            else tr = "trace has " + k + " states (" + (k - 1) + " steps)";
        }
        return switch (run.kind) {
            case "pass" -> run.distinct >= 0
                    ? "no violation found in " + run.distinct + " distinct states (" + run.generated + " generated, depth " + run.depth + ")"
                    : "simulation found no violation (" + run.generated + " states generated)";
            case "violation" -> "invariant " + run.name + " violated" + suffix(join(tr, counts));
            case "property" -> run.propertyKind + " " + run.name + " violated" + suffix(join(tr, counts));
            case "deadlock" -> "deadlock reached" + suffix(join(tr, counts));
            case "timeout" -> run.message;
            case "parse-error" -> "TLC could not parse the spec: " + firstLine(run.message);
            default -> "TLC error: " + firstLine(run.message).replaceAll("\\s+", " ");
        };
    }

    static String suffix(String s) { return s.isEmpty() ? "" : "; " + s; }

    static String join(String a, String b) { return a.isEmpty() ? b : b.isEmpty() ? a : a + "; " + b; }

    /** @witness and @coverage for a pass outcome. Returns an exit code contribution. */
    int witnessesAndCoverage(CheckResult res, Target t, Cfg cfg, Path work, String module, Run run, String runSlug, boolean strict) {
        int exit = 0;
        List<String> cov = cfg.coverage();
        List<String> wit = cfg.witnesses();
        if (cov == null) {
            res.add(strict ? Style.BAD : Style.WARN, (strict ? "authoring: " : "note: ") + "a pass outcome needs `\\* @coverage: all` (or a list, or off reason=...)");
            if (strict) exit = 1;
        } else if (!cov.contains("off")) {
            exit = Math.max(exit, reportCoverage(res, run, cov));
        }
        if (wit == null) {
            res.add(strict ? Style.BAD : Style.WARN, (strict ? "authoring: " : "note: ")
                    + "a pass outcome needs `\\* @witness: <predicate>`; a check you have never seen fail tells you nothing");
            if (strict) exit = 1;
        } else {
            for (String w : wit) exit = Math.max(exit, checkWitness(res, cfg, work, module, w, runSlug));
        }
        return exit;
    }

    int reportCoverage(CheckResult res, Run run, List<String> cov) {
        if (run.coverage.isEmpty()) {
            res.add(Style.WARN, "coverage: TLC reported no action coverage (simulation mode or no Next)");
            return 0;
        }
        List<String> wanted = cov.contains("all") ? new ArrayList<>(run.coverage.keySet()) : cov;
        List<String> missing = new ArrayList<>(), never = new ArrayList<>();
        for (String a : wanted) {
            long[] c = run.coverage.get(a);
            if (c == null) missing.add(a);
            else if (c[1] == 0) never.add(a);
        }
        if (!missing.isEmpty()) res.add(Style.BAD, "coverage: not actions of Next: " + String.join(", ", missing));
        if (!never.isEmpty()) res.add(Style.BAD, "coverage gap: " + String.join(", ", never) + " never fired");
        if (missing.isEmpty() && never.isEmpty())
            res.add(Style.OK, "coverage: " + (cov.contains("all") ? "all " + wanted.size() + " actions fired" : String.join(", ", wanted) + " fired"));
        return missing.isEmpty() && never.isEmpty() ? 0 : 1;
    }

    /** A witness W is reached when TLC finds a state violating ~W, checked through a wrapper module. */
    int checkWitness(CheckResult res, Cfg cfg, Path work, String module, String w, String runSlug) {
        WitnessResult wr = runWitness(cfg, work, module, w, runSlug);
        res.add(wr.ok ? Style.OK : Style.BAD, wr.line);
        return wr.ok ? 0 : 1;
    }

    record WitnessResult(boolean ok, String line, Run run) {}

    WitnessResult runWitness(Cfg cfg, Path work, String module, String w, String runSlug) {
        String wrapper = "MCWitness_" + w;
        List<String> extends_ = new ArrayList<>(List.of(module));
        String base = module.startsWith("MC") && Files.isRegularFile(work.resolve(module.substring(2) + ".tla")) ? module.substring(2) : module;
        Path props = work.resolve(base + "Props.tla");
        if (Files.isRegularFile(props) && !module.equals(base + "Props") && definesOp(readString(props), w)
                && !extendsModule(readString(work.resolve(module + ".tla")), base + "Props"))
            extends_.add(base + "Props");
        writeString(work.resolve(wrapper + ".tla"), "---- MODULE " + wrapper + " ----\n"
                + "\\* Generated by ./tla: TLC reports a violation of NotW exactly when a state satisfying " + w + " is reachable.\n"
                + "EXTENDS " + String.join(", ", extends_) + "\n"
                + "NotW == ~(" + w + ")\n"
                + "====\n");
        writeString(work.resolve(wrapper + ".cfg"), cfg.render(PROPERTY_KEYWORDS, List.of("INVARIANT NotW", "CHECK_DEADLOCK FALSE")));
        TlcOpts o = new TlcOpts();
        o.timeout = cfg.timeout();
        Run run = tlc(work, wrapper, wrapper + ".cfg", runSlug + "__witness_" + w, o);
        saveLog(runSlug + "__witness_" + w, run.log);
        if (run.kind.equals("violation") && "NotW".equals(run.name)) {
            int k = run.trace == null ? 0 : run.trace.states.size();
            return new WitnessResult(true, "witness " + w + " reached (trace of " + k + " states)", run);
        }
        if (run.kind.equals("pass"))
            return new WitnessResult(false, "witness " + w + " NOT reached: no reachable state satisfies " + w + "; the check may be vacuous", run);
        return new WitnessResult(false, "witness " + w + ": " + run.describe(), run);
    }

    static boolean definesOp(String text, String name) {
        return Pattern.compile("(?m)^" + Pattern.quote(name) + "\\s*(\\(.*\\))?\\s*==").matcher(text).find();
    }

    static boolean extendsModule(String text, String name) {
        Matcher m = Pattern.compile("(?m)^EXTENDS\\s+([^\\n]*)").matcher(Cfg.stripComments(text));
        while (m.find()) for (String n : m.group(1).split("[,\\s]+")) if (n.equals(name)) return true;
        return false;
    }

    // ----- Trace printing and the normalised trace JSON -----

    static List<String> prettyTrace(Trace tr, boolean full) {
        List<String> lines = new ArrayList<>();
        int w = 4;
        for (TState s : tr.states) w = Math.max(w, Math.min(18, s.action == null ? 0 : s.action.length()));
        int nw = String.valueOf(tr.states.size() + 1).length();
        Map<String, String> prev = null;
        List<String> order = tr.varOrder.isEmpty() && !tr.states.isEmpty() ? new ArrayList<>(tr.states.get(0).vars.keySet()) : tr.varOrder;
        for (TState s : tr.states) {
            List<String> parts = new ArrayList<>();
            for (String v : order) {
                String now = compact(s.vars.getOrDefault(v, "?"));
                if (prev == null || full) parts.add(v + " = " + now);
                else {
                    String before = compact(prev.getOrDefault(v, "?"));
                    if (!before.equals(now)) parts.add(v + ": " + before + " -> " + now);
                }
            }
            String body = parts.isEmpty() ? "(no variable changes)" : String.join(", ", parts);
            lines.add(String.format("  %" + nw + "d  %-" + w + "s  %s", s.n, s.action == null ? "?" : s.action, body));
            prev = s.vars;
        }
        if (tr.loopTo != null) lines.add(String.format("  %" + nw + "s  %-" + w + "s  back to state %d", "", tr.loopAction == null ? "" : tr.loopAction, tr.loopTo));
        if (tr.stutter) lines.add(String.format("  %" + nw + "s  %-" + w + "s  nothing changes from here on, forever", "", "(stutter)"));
        return lines;
    }

    /** Collapse whitespace outside strings, so multi-line TLC values fit on one line. */
    static String compact(String v) {
        StringBuilder b = new StringBuilder();
        boolean inStr = false, space = false;
        for (int i = 0; i < v.length(); i++) {
            char c = v.charAt(i);
            if (inStr) {
                b.append(c);
                if (c == '\\' && i + 1 < v.length()) b.append(v.charAt(++i));
                else if (c == '"') inStr = false;
            } else if (Character.isWhitespace(c)) space = true;
            else {
                if (space && b.length() > 0) b.append(' ');
                space = false;
                if (c == '"') inStr = true;
                b.append(c);
            }
        }
        return b.toString();
    }

    /** The trace schema shared by generated/traces/, `./tla trace --json` and Trace Theater. */
    Map<String, Object> traceJson(String key, String id, Run run) {
        Map<String, Object> j = new LinkedHashMap<>();
        j.put("v", 1L);
        j.put("key", key);
        j.put("id", id);
        j.put("jar", jarShort());
        Map<String, Object> verdict = new LinkedHashMap<>();
        verdict.put("kind", run.kind);
        verdict.put("name", run.name);
        j.put("verdict", verdict);
        Trace tr = run.trace;
        j.put("vars", new ArrayList<Object>(tr.varOrder));
        List<Object> states = new ArrayList<>();
        for (TState s : tr.states) {
            Map<String, Object> st = new LinkedHashMap<>();
            st.put("n", (long) s.n);
            st.put("action", s.action);
            Map<String, Object> v = new LinkedHashMap<>(), text = new LinkedHashMap<>();
            for (String var : tr.varOrder.isEmpty() ? s.vars.keySet() : tr.varOrder) {
                String raw = s.vars.get(var);
                if (raw == null) continue;
                v.put(var, TlaValue.encode(raw));
                text.put(var, compact(raw));
            }
            st.put("v", v);
            st.put("text", text);
            states.add(st);
        }
        j.put("states", states);
        j.put("loopTo", tr.loopTo == null ? null : (Object) (long) tr.loopTo);
        j.put("loopAction", tr.loopAction);
        j.put("stutter", tr.stutter);
        return j;
    }

    void writeLastTrace(CheckResult res, Run run) {
        mkdirs(outDir);
        writeString(outDir.resolve("last-trace.json"), Json.write(traceJson(res.key, res.target.id, run), true) + "\n");
    }

    void print(CheckResult r) {
        for (Line l : r.lines) out.println(out.style(l.style, l.text));
    }

    // =====================================================================
    // 7. Commands: check, trace, mutate, gate grading, ai-check
    // =====================================================================

    int check(List<String> a) {
        if (a.isEmpty()) { out.err("usage: ./tla check <ID|path> | --gate NN [--twin] | --checkpoint N [--start] | --drill N [--twin] | --capstone <name> | --all"); return 2; }
        boolean twin = a.contains("--twin");
        int gi = a.indexOf("--gate");
        if (gi >= 0) {
            if (gi + 1 >= a.size()) throw new Setup("usage: ./tla check --gate NN [--twin]");
            return gateCommand(a.get(gi + 1), twin, "gate");
        }
        int di = a.indexOf("--drill");
        if (di >= 0) {
            if (di + 1 >= a.size()) throw new Setup("usage: ./tla check --drill N [--twin]");
            return gateCommand(a.get(di + 1), twin, "drill");
        }
        int ki = a.indexOf("--capstone");
        if (ki >= 0) {
            if (ki + 1 >= a.size()) throw new Setup("usage: ./tla check --capstone <name>  (" + String.join(", ", gradedCapstones()) + ")");
            return gateCommand(a.get(ki + 1), twin, "capstone");
        }
        int ci = a.indexOf("--checkpoint");
        if (ci >= 0) {
            if (ci + 1 >= a.size()) throw new Setup("usage: ./tla check --checkpoint N [--start]");
            String n = a.get(ci + 1);
            if (a.contains("--start")) return checkpointStart(n);
            return gateCommand(n, twin, "checkpoint");
        }
        if (a.contains("--all")) return checkAll();
        String arg = a.get(0);
        Matcher g = Pattern.compile("^(\\d\\d)-gate(-twin)?$").matcher(arg);
        if (g.matches()) return gateCommand(g.group(1), g.group(2) != null, "gate");
        List<Target> targets = resolve(arg);
        jar();
        int exit = 0, met = 0, printed = 0;
        // The cfgs of one item (consecutive targets with the same ID) are graded together and
        // printed once the item is done, because a later cfg can decide how an earlier one counts.
        for (int i = 0; i < targets.size(); ) {
            String id = targets.get(i).id;
            List<CheckResult> group = new ArrayList<>();
            do group.add(checkTarget(targets.get(i++), false));
            while (id != null && i < targets.size() && id.equals(targets.get(i).id));
            gradeAgainstGoals(group);
            for (CheckResult r : group) {
                if (printed++ > 0) out.println("");
                print(r);
                exit = Math.max(exit, r.exit);
                if (r.exit == 0) met++;
            }
            recordProgress(group);
        }
        if (targets.size() > 1) {
            out.println("");
            out.println(out.style(exit == 0 ? Style.OK : Style.BAD, met + " of " + targets.size() + " checks met their expected outcome"));
        }
        return exit;
    }

    int trace(List<String> a) {
        Path last = outDir.resolve("last-trace.json");
        if (!Files.isRegularFile(last)) { out.err("no counterexample yet: run ./tla check on something that fails"); return 2; }
        Map<?, ?> j = (Map<?, ?>) Json.parse(readString(last));
        if (a.contains("--json")) {
            Path dest = outDir.resolve("trace-theater.json");
            writeString(dest, Json.write(j, true) + "\n");
            out.println("wrote " + rel(dest) + ": open it in Trace Theater (drag and drop, or the file picker)");
            return 0;
        }
        Trace tr = new Trace();
        for (Object v : (List<?>) j.get("vars")) tr.varOrder.add((String) v);
        for (Object o : (List<?>) j.get("states")) {
            Map<?, ?> s = (Map<?, ?>) o;
            TState st = new TState();
            st.n = ((Number) s.get("n")).intValue();
            st.action = (String) s.get("action");
            ((Map<?, ?>) s.get("text")).forEach((k, v) -> st.vars.put((String) k, (String) v));
            tr.states.add(st);
        }
        tr.loopTo = j.get("loopTo") == null ? null : ((Number) j.get("loopTo")).intValue();
        tr.loopAction = (String) j.get("loopAction");
        tr.stutter = Boolean.TRUE.equals(j.get("stutter"));
        Map<?, ?> verdict = (Map<?, ?>) j.get("verdict");
        String who = j.get("id") != null ? (String) j.get("id") : (String) j.get("key");
        out.println(out.style(Style.HEAD, who + "  " + verdict.get("kind") + (verdict.get("name") != null ? " " + verdict.get("name") : "")));
        boolean full = a.contains("--full");
        out.println(full ? "trace (all variables):" : "trace (changed variables only; --full shows all):");
        for (String l : prettyTrace(tr, full)) out.println(l);
        return 0;
    }

    // ----- mutate -----

    /** The property set a mutant is judged by: invariants and properties checked on `module`. */
    record PropSet(String module, List<String> invariants, List<String> properties, Cfg base, int timeout) {
        PropSet(String module, List<String> invariants, List<String> properties, Cfg base) {
            this(module, invariants, properties, base, base.timeout());
        }
        /** Mutants that blow up the state space are cut off early: ten times the reference, at least 10 s. */
        PropSet forMutants(Run reference) {
            int t = (int) Math.min(base.timeout(), Math.max(10, Math.ceil(reference.seconds * 10)));
            return new PropSet(module, invariants, properties, base, t);
        }
        String cfgText() {
            List<String> extra = new ArrayList<>();
            for (String i : invariants) extra.add("INVARIANT " + i);
            for (String p : properties) extra.add("PROPERTY " + p);
            extra.add("CHECK_DEADLOCK FALSE");
            return base.render(PROPERTY_KEYWORDS, extra);
        }
        String describe() {
            List<String> all = new ArrayList<>(invariants);
            all.addAll(properties);
            return String.join(", ", all);
        }
    }

    /**
     * A gate's property set. `Safety` is checked as an INVARIANT when it is a state predicate and as a
     * PROPERTY when it is a temporal formula, such as gate 04's action property `[][PressLap]_lap`.
     */
    static PropSet gateProps(String module, boolean safetyTemporal, boolean liveness, Cfg base) {
        List<String> prop = new ArrayList<>();
        if (safetyTemporal) prop.add("Safety");
        if (liveness) prop.add("Liveness");
        return new PropSet(module, safetyTemporal ? List.of() : List.of("Safety"), prop, base);
    }

    /** TLC decides a formula's level: it refuses an INVARIANT that is not a state predicate. */
    static boolean notAStatePredicate(Run run, String name) {
        return run != null && run.kind.equals("error") && run.message != null
                && run.message.contains("The invariant " + name + " is not a state predicate");
    }

    record Judged(PropSet props, Run run) {}

    /** runReference with Safety as an INVARIANT, or as a PROPERTY when TLC says it is not a state predicate. */
    Judged runGateReference(String slugName, List<Path> layers, String module, boolean liveness, Cfg base, Map<String, String> replace) {
        PropSet ps = gateProps(module, false, liveness, base);
        Run r = runReference(slugName, layers, ps, replace);
        if (notAStatePredicate(r, "Safety")) {
            ps = gateProps(module, true, liveness, base);
            r = runReference(slugName, layers, ps, replace);
        }
        return new Judged(ps, r);
    }

    record MutantRun(Mutant mutant, String verdict, String killedBy) {}   // verdict: killed | survived | discarded

    /** Run a reference and a list of mutant texts of `moduleFile` against a property set. */
    List<MutantRun> runMutants(String slugBase, List<Path> layers, String moduleFile, List<Mutant> candidates, PropSet props, int max) {
        List<MutantRun> results = new ArrayList<>();
        int valid = 0;
        int threads = jobsLimit(4);
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        try {
            int i = 0;
            while (i < candidates.size() && valid < max) {
                int batchEnd = Math.min(candidates.size(), i + threads);
                List<Future<MutantRun>> fs = new ArrayList<>();
                for (int k = i; k < batchEnd; k++) {
                    Mutant m = candidates.get(k);
                    fs.add(pool.submit(() -> runOneMutant(slugBase, layers, moduleFile, m, props)));
                }
                for (Future<MutantRun> f : fs) {
                    MutantRun mr = get(f);
                    if (!mr.verdict.equals("discarded")) {
                        if (valid >= max) continue;
                        valid++;
                    }
                    results.add(mr);
                }
                i = batchEnd;
            }
        } finally {
            pool.shutdownNow();
        }
        return results;
    }

    MutantRun runOneMutant(String slugBase, List<Path> layers, String moduleFile, Mutant m, PropSet props) {
        String s = slugBase + "__M" + m.index();
        Path work = stage(s, layers);
        writeString(work.resolve(moduleFile), m.text());
        writeString(work.resolve("MutantCheck.cfg"), props.cfgText());
        TlcOpts o = new TlcOpts();
        o.timeout = props.timeout();
        Run run = tlc(work, props.module, "MutantCheck.cfg", s, o);
        return switch (run.kind) {
            case "violation", "property" -> new MutantRun(m, "killed", run.name);
            case "pass" -> new MutantRun(m, "survived", null);
            default -> new MutantRun(m, "discarded", run.describe());
        };
    }

    /** Run the property set on the unmutated layers; it must pass. */
    Run runReference(String slugName, List<Path> layers, PropSet props, Map<String, String> replace) {
        Path work = stage(slugName, layers);
        replace.forEach((f, text) -> writeString(work.resolve(f), text));
        writeString(work.resolve("MutantCheck.cfg"), props.cfgText());
        TlcOpts o = new TlcOpts();
        o.timeout = props.timeout();
        Run run = tlc(work, props.module, "MutantCheck.cfg", slugName, o);
        saveLog(slugName, run.log);
        return run;
    }

    int mutateCommand(List<String> a) {
        if (a.isEmpty() || !a.get(0).endsWith(".tla")) { out.err("usage: ./tla mutate <file.tla> [--props <Module>Props] [--cfg <file.cfg>]"); return 2; }
        Path file = cwd().resolve(a.get(0)).normalize();
        if (!Files.isRegularFile(file)) throw new Setup("no such file: " + a.get(0));
        String propsModule = option(a, "--props");
        Path cfgPath = option(a, "--cfg") != null ? cwd().resolve(option(a, "--cfg")).normalize() : null;
        jar();
        return mutateReport(file, cfgPath, propsModule, "mutate");
    }

    int mutateReport(Path file, Path cfgPath, String propsModule, String slugPrefix) {
        String module = file.getFileName().toString().replaceFirst("\\.tla$", "");
        Path folder = file.getParent();
        if (cfgPath == null) cfgPath = folder.resolve(module + ".cfg");
        if (!Files.isRegularFile(cfgPath)) throw new Setup("no cfg for " + module + "; pass --cfg <file.cfg>");
        Cfg cfg = new Cfg(cfgPath, rel(cfgPath));
        PropSet props;
        if (propsModule != null) {
            Path pf = folder.resolve(propsModule + ".tla");
            if (!Files.isRegularFile(pf)) throw new Setup("no " + propsModule + ".tla next to " + file.getFileName());
            String pt = readString(pf);
            List<String> inv = definesOp(pt, "Safety") ? List.of("Safety") : List.of();
            List<String> prop = definesOp(pt, "Liveness") ? List.of("Liveness") : List.of();
            if (inv.isEmpty() && prop.isEmpty()) throw new Setup(propsModule + " defines neither Safety nor Liveness");
            props = new PropSet(propsModule, inv, prop, cfg);
        } else {
            props = new PropSet(moduleOfCfg(cfgPath), cfg.invariants(), cfg.properties(), cfg);
            if (props.invariants.isEmpty() && props.properties.isEmpty())
                throw new Setup(cfgPath.getFileName() + " checks no INVARIANT or PROPERTY, so no mutant can be killed");
        }
        String slugBase = slugPrefix + "__" + slug(module);
        List<Path> layers = List.of(folder);
        Run ref = runReference(slugBase + "__ref", layers, props, Map.of());
        if (propsModule != null && notAStatePredicate(ref, "Safety")) {
            props = gateProps(propsModule, true, props.properties().contains("Liveness"), cfg);
            ref = runReference(slugBase + "__ref", layers, props, Map.of());
        }
        out.println(out.style(Style.HEAD, "mutate  " + file.getFileName() + "  judged by " + props.describe() + "  (" + cfgPath.getFileName() + ")"));
        if (!ref.kind.equals("pass")) {
            out.println(out.style(Style.BAD, "the unmutated spec does not pass these properties: " + ref.describe()));
            out.println("fix that first: a mutant can only be judged against a passing reference");
            return 1;
        }
        out.println("reference: no violation found in " + ref.distinct + " distinct states");
        ModuleText mt = new ModuleText(module, readLines(file));
        List<Mutant> candidates = Mutants.candidates(mt);
        if (candidates.isEmpty()) { out.println("no mutation points found (are actions bulleted /\\ lists, and Next a \\/ list?)"); return 0; }
        List<MutantRun> runs = runMutants(slugBase, layers, file.getFileName().toString(), candidates.subList(0, Math.min(candidates.size(), MAX_MUTANT_CANDIDATES)), props.forMutants(ref), MAX_MUTANTS);
        int killed = 0, survived = 0, discarded = 0, n = 0;
        Set<String> survivorActions = new LinkedHashSet<>();
        for (MutantRun r : runs) {
            if (r.verdict.equals("discarded")) {
                discarded++;
                out.println(out.style(Style.DIM, String.format("  --   %-14s %-46s discarded: %s", r.mutant.action(), r.mutant.description(), clip(firstLine(r.killedBy), 70))));
                continue;
            }
            n++;
            String tag = r.verdict.equals("killed") ? out.style(Style.OK, "killed by " + r.killedBy) : out.style(Style.BAD, "survived");
            out.println(String.format("  M%-3d %-14s %-46s %s", n, r.mutant.action(), r.mutant.description(), tag));
            if (r.verdict.equals("killed")) killed++; else { survived++; survivorActions.add(r.mutant.action()); }
        }
        out.println(String.format("killed %d of %d mutants (%d candidates discarded: they did not parse, TLC reported an error, or they ran too long)", killed, n, discarded));
        if (!survivorActions.isEmpty())
            out.println("survivors touch: " + String.join(", ", survivorActions)
                    + ". A survivor is either a real gap in your properties or a change that does not matter; decide which.");
        return 0;
    }

    // ----- gate grading (AUTHORING §7.8) -----

    record GateDirs(String id, Path learner, Path solution, String iface) {
        boolean capstone() { return id.startsWith("capstone-"); }
    }

    /** The capstones graded like a gate: those whose spec/ has a reference with a Hidden.tla. */
    List<String> gradedCapstones() {
        List<String> names = new ArrayList<>();
        for (Path c : listDir(courseRoot.resolve("capstones"))) {
            String n = c.getFileName().toString();
            if (Files.isDirectory(c.resolve("spec"))
                    && Files.isRegularFile(courseRoot.resolve("solutions/capstones").resolve(n).resolve("spec/Hidden.tla"))) names.add(n);
        }
        return names;
    }

    /**
     * kind is "gate" (chapter NN), "checkpoint" (CPn), "drill" (mastery drill Dn) or "capstone"
     * (capstones/<n>/spec/, graded like a gate plus every cfg with a goal and the trace replays).
     */
    GateDirs gateDirs(String n, boolean twin, String kind) {
        Path dir;
        String id;
        if (kind.equals("capstone")) {
            List<String> graded = gradedCapstones();
            if (!n.matches("[a-z0-9-]+") || !graded.contains(n))
                throw new Setup("no graded capstone '" + n + "'; graded capstones: " + (graded.isEmpty() ? "none" : String.join(", ", graded))
                        + " (essentials and your-system are marked against their RUBRIC.md, by you)");
            if (twin) throw new Setup("capstone " + n + " has no twin");
            dir = courseRoot.resolve("capstones").resolve(n).resolve("spec");
            id = "capstone-" + n;
        } else if (kind.equals("drill")) {
            if (!n.matches("\\d+")) throw new Setup("usage: ./tla check --drill N [--twin]");
            dir = courseRoot.resolve("drills").resolve("mastery").resolve("D" + n);
            if (!Files.isDirectory(dir)) throw new Setup("no mastery drill D" + n + " under drills/mastery/");
            id = "D" + n + (twin ? "-twin" : "");
        } else if (kind.equals("checkpoint")) {
            Path cps = courseRoot.resolve("checkpoints");
            Path cp = findChild(cps, "CP" + n + "-after-");
            if (cp == null) throw new Setup("no checkpoint CP" + n + " under checkpoints/");
            dir = cp.resolve("spec");
            id = "CP" + n + (twin ? "-twin" : "");
        } else {
            dir = chapter(n).dir.resolve("gate");
            id = n + "-gate" + (twin ? "-twin" : "");
        }
        if (twin) dir = dir.resolve("twin");
        if (!Files.isDirectory(dir)) throw new Setup("no gate folder " + rel(dir));
        Path sol = courseRoot.resolve("solutions").resolve(rel(dir));
        if (!Files.isDirectory(sol)) throw new Setup("no reference solution at " + rel(sol));
        String iface = null;
        for (Path p : listDir(dir)) {
            String nm = p.getFileName().toString();
            if (nm.endsWith(".tla") && !nm.endsWith("Props.tla") && !nm.equals("GateRef.tla") && !nm.startsWith("MC")) {
                if (iface != null) throw new Setup(rel(dir) + " has two candidate interface modules: " + iface + " and " + nm);
                iface = nm.replaceFirst("\\.tla$", "");
            }
        }
        if (iface == null) throw new Setup(rel(dir) + " has no interface module");
        return new GateDirs(id, dir, sol, iface);
    }

    int gateCommand(String n, boolean twin, String kind) {
        jar();
        GateDirs g = gateDirs(n, twin, kind);
        GateReport rep = gradeGate(g, List.of(g.learner), false);
        for (Line l : rep.lines) out.println(out.style(l.style, l.text));
        CheckResult pr = new CheckResult(new Target(g.id, g.learner.resolve(g.iface + ".cfg"), List.of(), false));
        pr.exit = rep.passed ? 0 : 1;
        recordProgress(pr);
        return rep.passed ? 0 : 1;
    }

    int checkpointStart(String n) {
        mkdirs(outDir);
        Path f = outDir.resolve("checkpoint-" + n + ".start");
        String now = Instant.now().truncatedTo(ChronoUnit.SECONDS).toString();
        writeString(f, now + "\n");
        out.println("CP" + n + " started at " + now + " (recorded locally in " + rel(f) + "; informational only)");
        out.println("grade it with: ./tla check --checkpoint " + n);
        return 0;
    }

    static final class GateReport {
        final List<Line> lines = new ArrayList<>();
        boolean passed = true;
        /** The lowest step number that failed, or 0. */
        int firstFailed = 0;
        final Set<Integer> failedSteps = new TreeSet<>();
        /** Lessons to revisit, by the step whose failure named them. */
        final Map<Integer, Set<String>> lessons = new TreeMap<>();
        void step(int k, String name, boolean ok, String detail) {
            lines.add(new Line(ok ? Style.OK : Style.BAD, String.format("%d %-14s %s %s", k, name, ok ? "ok  " : "FAIL", detail)));
            if (!ok) { passed = false; failedSteps.add(k); if (firstFailed == 0 || k < firstFailed) firstFailed = k; }
        }
        void note(String s) { lines.add(new Line(Style.DIM, "                   " + s)); }
        void lesson(int step, String id) { if (id != null) lessons.computeIfAbsent(step, x -> new LinkedHashSet<>()).add(id); }
        /**
         * The lessons to revisit: those of the first failed step that names any, and no others. A
         * later step often fails because of the earlier failure (a spec that breaks a hidden property
         * may also let a mutant through), so its lessons would send the learner the wrong way first.
         * Steps 2 and 7 usually name none (step 2 only for a subscript failure): a buggy spec often
         * fails the learner's own cfg too, and that must not hide the lesson the next step names.
         */
        Set<String> remediation() {
            for (int k : failedSteps) {
                Set<String> l = lessons.get(k);
                if (l != null && !l.isEmpty()) return l;
            }
            return Set.of();
        }
    }

    /** The lesson that teaches the subscript of a box. */
    static final String SUBSCRIPT_LESSON = "04-03";

    /** Why a cfg with `@subscript: all` must name a SPECIFICATION, for the learner. */
    static final String SUBSCRIPT_NO_SPEC_TEXT = "With INIT and NEXT, TLC builds the steps from Next alone and never reads the box"
            + " in your Spec, so nothing checks its subscript. Name the behavior spec with SPECIFICATION Spec (lesson " + SUBSCRIPT_LESSON + ")";

    /** Why a box whose subscript leaves out `gaps` is wrong, for the learner. */
    static String subscriptGapText(List<String> gaps) {
        boolean one = gaps.size() == 1;
        String and = one ? gaps.get(0) : String.join(", ", gaps.subList(0, gaps.size() - 1)) + " and " + gaps.get(gaps.size() - 1);
        return "TLC says the subscript of your Spec's box does not have " + and + " as " + (one ? "a component" : "components")
                + " of its tuple. [Next]_v allows every step that leaves v unchanged, so your Spec allows a step that changes "
                + and + " while the subscript stays the same: it counts as stuttering, whatever it does to " + (one ? "that variable" : "them")
                + ". Write the subscript as a tuple of every variable, as in [Next]_vars (lesson " + SUBSCRIPT_LESSON + ")."
                + " TLC reads the subscript as written: a variable inside a record, a function or any other expression in it"
                + " is reported too, even where that box would mean the same";
    }

    /** `\* @lesson NN-LL` annotations: the lesson behind each definition in Hidden.tla. */
    static Map<String, String> lessonTags(List<String> lines) {
        Map<String, String> tags = new HashMap<>();
        String pending = null;
        int pendingAt = -10;
        for (int i = 0; i < lines.size(); i++) {
            Matcher t = Pattern.compile("@lesson\\s+(\\d\\d-\\d\\d)").matcher(lines.get(i));
            Matcher d = Pattern.compile("^([A-Za-z_][A-Za-z0-9_]*)\\s*(\\([^)]*\\))?\\s*==").matcher(lines.get(i));
            if (d.find()) {
                if (t.find()) tags.put(d.group(1), t.group(1));
                else if (pending != null && i - pendingAt <= 3) tags.put(d.group(1), pending);
                pending = null;
            } else if (t.find()) { pending = t.group(1); pendingAt = i; }
        }
        return tags;
    }

    /**
     * Grade a gate. `learnerLayers` is the learner's folder; with `reference` true it is the
     * reference solution laid over the gate folder (what --all checks).
     */
    GateReport gradeGate(GateDirs g, List<Path> learnerLayers, boolean reference) {
        GateReport rep = new GateReport();
        String I = g.iface;
        String base = "gate__" + slug(g.id) + (reference ? "__ref" : "");
        rep.lines.add(new Line(Style.HEAD, g.id + "  " + I + (reference ? "  (reference solution)" : g.capstone() ? "  (capstone)" : "  (gate)")));
        Path refModule = g.solution.resolve(I + ".tla");
        Path refProps = g.solution.resolve(I + "Props.tla");
        Path hiddenTla = g.solution.resolve("Hidden.tla");
        Path hiddenCfg = g.solution.resolve("Hidden.cfg");
        for (Path p : List.of(refModule, refProps, hiddenTla, hiddenCfg))
            if (!Files.isRegularFile(p)) throw new Setup("gate reference is missing " + rel(p));
        ModuleText ref = new ModuleText(I, readLines(refModule));
        boolean needsLiveness = definesOp(readString(refProps), "Liveness");
        Map<String, String> hiddenLessons = lessonTags(readLines(hiddenTla));

        // 1. Interface: a generated module that names everything the README promises.
        Path work1 = stage(base + "__interface", learnerLayers);
        boolean hasProps = Files.isRegularFile(work1.resolve(I + "Props.tla"));
        StringBuilder chk = new StringBuilder("---- MODULE GateInterfaceCheck ----\n\\* Generated by ./tla: names every part of the required interface.\n");
        chk.append("EXTENDS ").append(hasProps ? I + "Props" : I).append("\n");
        List<String> names = new ArrayList<>();
        for (String v : ref.variables()) { chk.append("Chk_var_").append(v).append(" == ").append(v).append("\n"); names.add(v); }
        for (String c : ref.constants()) {
            String cn = c.replaceAll("\\(.*", "");
            if (c.contains("(")) continue;
            chk.append("Chk_const_").append(cn).append(" == ").append(cn).append("\n");
            names.add(cn);
        }
        for (String op : List.of("vars", "Init", "Next", "Spec", "TypeOK")) {
            if (ref.def(op) == null) continue;
            chk.append("Chk_").append(op).append(" == ").append(op).append("\n");
            names.add(op);
        }
        for (String act : ref.actionNames()) {
            ModuleText.Def d = ref.def(act);
            String params = d == null || d.params().isEmpty() ? "" : "(" + String.join(", ", d.params()) + ")";
            chk.append("Chk_act_").append(act).append(params).append(" == ").append(act).append(params).append("\n");
            names.add(act + params);
        }
        chk.append("Chk_Safety == Safety\n");
        names.add("Safety");
        if (needsLiveness) { chk.append("Chk_Liveness == Liveness\n"); names.add("Liveness"); }
        chk.append("====\n");
        writeString(work1.resolve("GateInterfaceCheck.tla"), chk.toString());
        if (!hasProps) {
            rep.step(1, "interface", false, "missing " + I + "Props.tla (it defines Safety" + (needsLiveness ? " and Liveness" : "") + ")");
        } else {
            Run s = sany(work1, "GateInterfaceCheck");
            if (s.kind.equals("parse-ok")) rep.step(1, "interface", true, String.join(", ", names));
            else {
                List<String> missing = new ArrayList<>();
                for (Loc l : s.locs) {
                    Matcher u = Pattern.compile("Unknown operator: `([^']+)'").matcher(l.message);
                    missing.add(u.find() ? u.group(1) : l.module + ":" + l.line + ": " + l.message);
                }
                rep.step(1, "interface", false, missing.isEmpty() ? firstLine(s.message) : "missing or wrong: " + String.join(", ", missing));
            }
        }
        if (!rep.passed) return finishGate(rep, g);

        // 2. The learner's own cfg meets @goal: pass, with its witnesses and coverage.
        Path ownCfg = learnerLayers.get(learnerLayers.size() - 1).resolve(I + ".cfg");
        if (!Files.isRegularFile(ownCfg)) ownCfg = g.learner.resolve(I + ".cfg");
        CheckResult own = checkTarget(new Target(g.id, ownCfg, learnerLayers, reference), false);
        boolean ownOk = own.exit == 0 && !own.starter && own.compared != null && own.compared.kind().equals("pass");
        String ownWhy = !own.openGaps.isEmpty() ? "GAP placeholders still open: " + String.join(", ", own.openGaps)
                : own.summary == null ? "see the output of ./tla check on " + rel(ownCfg) : own.summary;
        rep.step(2, "own cfg", ownOk, ownOk ? "goal met: pass" : ownWhy);
        if (!ownOk) for (Line l : own.lines) if (l.style == Style.BAD || l.style == Style.WARN) rep.note(l.text.strip());
        if (own.subscriptFailed) rep.lesson(2, SUBSCRIPT_LESSON);
        // The counterexample of the first failing cfg of step 2, if it has one. Later steps (a
        // capstone's replays in step 8, the refinement check in step 7) write traces too, so this
        // one is written again at the end: `./tla trace` shows the step the report says to start with.
        Map<String, Object> step2Trace = !ownOk && own.run != null && own.run.trace != null ? traceJson(own.key, own.target.id, own.run) : null;
        // 2b. Every wrapper cfg the gate folder ships (MC*.cfg with a @goal, such as a fairness
        // ceiling) must meet its goal on the learner's spec too, so that it is graded, not only run.
        // A capstone's deliverables are every cfg in spec/ (its README's "Done when"), so there
        // every cfg with a @goal is graded: the properties, symmetry, proposals and trace replays.
        if (ownOk) for (Path mc : listDir(g.learner)) {
            String mn = mc.getFileName().toString();
            if (!mn.endsWith(".cfg") || mn.equals(I + ".cfg") || !(g.capstone() || mn.startsWith("MC"))
                    || new Cfg(mc, rel(mc)).goal() == null) continue;
            Path mcCfg = learnerLayers.get(learnerLayers.size() - 1).resolve(mn);
            if (!Files.isRegularFile(mcCfg)) mcCfg = mc;
            CheckResult w = checkTarget(new Target(g.id, mcCfg, learnerLayers, reference), false);
            boolean wOk = w.exit == 0 && !w.starter;
            rep.step(2, "own cfg", wOk, mn + ": " + (wOk ? "goal met" : w.summary == null ? "goal not met" : w.summary));
            if (!wOk) for (Line l : w.lines) if (l.style == Style.BAD || l.style == Style.WARN) rep.note(l.text.strip());
            if (w.subscriptFailed) rep.lesson(2, SUBSCRIPT_LESSON);
            if (!wOk && step2Trace == null && w.run != null && w.run.trace != null) step2Trace = traceJson(w.key, w.target.id, w.run);
        }

        // 3-5. Hidden properties, coverage and witnesses, against the learner's spec.
        Path work3 = stage(base + "__hidden", learnerLayers);
        writeString(work3.resolve("GateHidden.tla"), readString(hiddenTla));
        copyFile(hiddenCfg, work3.resolve("GateHidden.cfg"));
        Cfg hcfg = new Cfg(work3.resolve("GateHidden.cfg"), rel(hiddenCfg));
        TlcOpts o = new TlcOpts();
        o.coverage = true;
        o.timeout = hcfg.timeout();
        Run hidden = tlc(work3, "GateHidden", "GateHidden.cfg", base + "__hidden", o);
        saveLog(base + "__hidden", hidden.log);
        // The hidden cfg checks SPECIFICATION Spec, the learner's own, so TLC's subscript analysis
        // of that run is the grader's check of the box: every variable must be in the subscript.
        // A box that leaves one out allows that variable to change at any time, and no property
        // can see it, because TLC explores only Next steps and complete stuttering steps.
        List<String> gaps = hidden.subscriptGaps;
        if (hidden.kind.equals("pass") && gaps.isEmpty()) rep.step(3, "hidden props", true, "every hidden property holds (" + hidden.distinct + " distinct states)");
        else {
            if (!hidden.kind.equals("pass")) {
                rep.step(3, "hidden props", false, hidden.kind.equals("violation") || hidden.kind.equals("property")
                        ? "hidden property " + hidden.name + " is violated" : hidden.describe());
                if (hidden.name != null && hiddenLessons.containsKey(hidden.name)) rep.lesson(3, hiddenLessons.get(hidden.name));
            }
            if (!gaps.isEmpty()) {
                rep.step(3, "hidden props", false, "subscript of Spec leaves out " + String.join(", ", gaps));
                rep.note(subscriptGapText(gaps));
                rep.lesson(3, SUBSCRIPT_LESSON);
            }
        }
        if (hidden.kind.equals("pass")) {
            List<String> never = new ArrayList<>();
            Path learnerModule = work3.resolve(I + ".tla");
            ModuleText learnerText = Files.isRegularFile(learnerModule) ? new ModuleText(I, readLines(learnerModule)) : ref;
            for (String act : ref.actionNames()) if (!fired(hidden, act, learnerText)) never.add(act);
            rep.step(4, "coverage", never.isEmpty(), never.isEmpty() ? "every interface action fires" : "never fires: " + String.join(", ", never));
            List<String> wits = hcfg.witnesses() == null ? List.of() : hcfg.witnesses();
            List<String> missed = new ArrayList<>();
            for (String w : wits) {
                WitnessResult wr = runWitness(hcfg, work3, "GateHidden", w, base + "__hidden");
                if (!wr.ok) { missed.add(w); if (hiddenLessons.containsKey(w)) rep.lesson(5, hiddenLessons.get(w)); }
            }
            rep.step(5, "witnesses", missed.isEmpty(), missed.isEmpty() ? (wits.isEmpty() ? "none required" : "reached: " + String.join(", ", wits))
                    : "never reached: " + String.join(", ", missed));
        } else {
            rep.step(4, "coverage", false, "skipped: hidden properties must hold first");
            rep.step(5, "witnesses", false, "skipped: hidden properties must hold first");
        }

        // 6. The learner's properties: pass on the reference, kill the hand and systematic mutants.
        Path learnerProps = learnerLayers.get(learnerLayers.size() - 1).resolve(I + "Props.tla");
        if (!Files.isRegularFile(learnerProps)) learnerProps = g.learner.resolve(I + "Props.tla");
        List<Path> refLayers = List.of(g.learner, g.solution);
        Map<String, String> withLearnerProps = Map.of(I + "Props.tla", readString(learnerProps));
        // While the learner's Props file still has an open GAP there is nothing to grade, and
        // listing every surviving hand mutant would hand out the hidden test cases unasked.
        boolean propsGapOpen = own.openGaps.stream().anyMatch(x -> x.startsWith(I + "Props.tla "));
        Judged judged = propsGapOpen ? null : runGateReference(base + "__props_ref", refLayers, I + "Props", needsLiveness, hcfg, withLearnerProps);
        Run onRef = judged == null ? null : judged.run();
        PropSet learnerSet = judged == null ? gateProps(I + "Props", false, needsLiveness, hcfg) : judged.props();
        List<String> details = new ArrayList<>();
        boolean propsOk = !propsGapOpen && onRef.kind.equals("pass");
        if (propsGapOpen) details.add("skipped: write your properties in " + I + "Props.tla first (its GAP is still open)");
        else if (!propsOk) details.add("your properties fail on the reference spec: " + onRef.describe());
        else {
            // Hand mutants.
            List<Path> handDirs = listDir(g.solution.resolve("mutants")).stream().filter(Files::isDirectory)
                    .sorted(byNumber()).toList();
            int handKilled = 0;
            for (Path md : handDirs) {
                Path mf = md.resolve(I + ".tla");
                if (!Files.isRegularFile(mf)) throw new Setup("hand mutant " + rel(md) + " has no " + I + ".tla");
                Map<String, String> repl = new HashMap<>(withLearnerProps);
                repl.put(I + ".tla", readString(mf));
                Run mr = runReference(base + "__hand_" + md.getFileName(), refLayers, learnerSet, repl);
                if (mr.kind.equals("violation") || mr.kind.equals("property")) handKilled++;
                else {
                    propsOk = false;
                    String[] what = readWhat(md.resolve("WHAT.md"));
                    details.add("Mutant " + md.getFileName().toString().replaceFirst("^M", "") + ": " + what[0] + " Your properties didn't notice"
                            + (mr.kind.equals("pass") ? "." : " (" + mr.describe() + ")."));
                    rep.lesson(6, what[1]);
                }
            }
            // Systematic mutants: only the ones the reference properties kill count.
            Killable killable = killableMutants(g, base, refLayers, needsLiveness, hcfg);
            int sysKilled = 0;
            Set<String> survivors = new LinkedHashSet<>();
            for (Mutant m : killable.mutants) {
                Map<String, String> repl = new HashMap<>(withLearnerProps);
                repl.put(I + ".tla", m.text());
                Run mr = runReference(base + "__sys_learner_M" + m.index(), refLayers, learnerSet.forMutants(onRef), repl);
                if (mr.kind.equals("violation") || mr.kind.equals("property")) sysKilled++;
                else survivors.add(m.action());
            }
            if (!survivors.isEmpty()) {
                propsOk = false;
                details.add("a systematic mutant of " + String.join(", ", survivors) + " survived your properties");
            }
            details.add(0, "pass on the reference; kill " + handKilled + "/" + handDirs.size() + " hand mutants and "
                    + sysKilled + "/" + killable.mutants.size() + " killable systematic mutants");
        }
        rep.step(6, "properties", propsOk, details.get(0));
        for (int i = 1; i < details.size(); i++) rep.note(details.get(i));

        // 7. Refinement, when the gate ships GateRef.tla.
        Run refinementTrace = null;
        if (Files.isRegularFile(g.learner.resolve("GateRef.tla"))) {
            Path work7 = stage(base + "__refinement", learnerLayers);
            boolean refLive = definesOp(readString(g.learner.resolve("GateRef.tla")), "Liveness");
            writeString(work7.resolve("GateRefCheck.tla"), "---- MODULE GateRefCheck ----\n\\* Generated by ./tla: checks Ref!Spec on your spec.\n"
                    + "EXTENDS " + I + "Props\nRefSpec == Ref!Spec\n" + (refLive ? "RefLiveness == Ref!Liveness\n" : "") + "====\n");
            List<String> extra = new ArrayList<>(List.of("PROPERTY RefSpec"));
            if (refLive) extra.add("PROPERTY RefLiveness");
            extra.add("CHECK_DEADLOCK FALSE");
            writeString(work7.resolve("GateRefCheck.cfg"), hcfg.render(PROPERTY_KEYWORDS, extra));
            TlcOpts o7 = new TlcOpts();
            o7.timeout = hcfg.timeout();
            Run rr = tlc(work7, "GateRefCheck", "GateRefCheck.cfg", base + "__refinement", o7);
            saveLog(base + "__refinement", rr.log);
            // TLC reports a violated conjunct of a formula inside an INSTANCEd module by its location
            // in GateRef.tla, not by name. GateRefCheck checks two formulas: Ref!Spec, and
            // RefLiveness when GateRef has one, which is a temporal formula with no box and no
            // initial predicate (every GateRef.tla in the course). So a location-only violation of
            // the box (an action property) or of the initial predicate (TLC's "violated by the
            // initial state", kind "property") is always Ref!Spec's.
            boolean located = rr.kind.equals("property") && "?".equals(rr.name);
            boolean refStep = located && "action property".equals(rr.propertyKind);
            boolean refInit = located && "property".equals(rr.propertyKind);
            if (refStep || refInit) rr.name = "RefSpec";
            if (!rr.kind.equals("pass") && rr.trace != null && !rr.trace.states.isEmpty()) refinementTrace = rr;
            // `./tla trace` shows step 2's counterexample when step 2 has one (it comes first).
            String where = refinementTrace == null ? "" : step2Trace == null ? " (./tla trace shows it)" : " (its trace is in the raw log; ./tla trace shows step 2's)";
            rep.step(7, "refinement", rr.kind.equals("pass"), rr.kind.equals("pass") ? "your spec implements Ref!Spec"
                    : refStep ? "a step of your spec is not a step of Ref!Spec" + where
                    : refInit ? "the initial state of your spec is not an initial state of Ref!Spec under your mapping" + where
                    : rr.describe());
            if (!rr.kind.equals("pass")) rep.note("raw log: " + rel(outDir.resolve(base + "__refinement.log")));
        } else rep.lines.add(new Line(Style.DIM, "7 refinement     (not required for this gate)"));

        // 8. Capstones: the TraceSpec replays every committed log of the canned implementations
        // (A, B and the agent's), each with the verdict the reference gives it.
        if (g.capstone()) replayStep(rep, g, learnerLayers, own, base);
        // Written last, so that `./tla trace` shows the counterexample of the first failing step
        // that has one (step 2's own cfg, then step 7's refinement check), not a replay of step 8.
        // The hidden run of step 3 has a trace too, but it would show the hidden properties.
        Map<String, Object> shown = step2Trace != null ? step2Trace
                : refinementTrace != null ? traceJson(base + "__refinement", g.id, refinementTrace) : null;
        if (shown != null) {
            mkdirs(outDir);
            writeString(outDir.resolve("last-trace.json"), Json.write(shown, true) + "\n");
        }
        return finishGate(rep, g);
    }

    /**
     * Step 8 of a capstone: every reference trace cfg with a `@log:` that has no counterpart in
     * the learner's spec/ (those are graded in step 2) is run against the learner's modules and
     * must give the reference's @expect. The learner's verdict is shown on a mismatch; the
     * reference's is not, because finding it is part of the capstone.
     */
    void replayStep(GateReport rep, GateDirs g, List<Path> learnerLayers, CheckResult own, String base) {
        List<Path> cfgs = new ArrayList<>();
        for (Path c : listDir(g.solution)) {
            String n = c.getFileName().toString();
            if (!n.endsWith(".cfg") || n.equals("Hidden.cfg") || Files.isRegularFile(g.learner.resolve(n))) continue;
            if (new Cfg(c, rel(c)).one("log") != null) cfgs.add(c);
        }
        if (cfgs.isEmpty()) { rep.lines.add(new Line(Style.DIM, "8 trace replays  (no further logs for this capstone)")); return; }
        if (!own.openGaps.isEmpty()) {
            rep.step(8, "trace replays", false, "skipped: GAP placeholders still open (step 2 lists them)");
            return;
        }
        List<String> wrong = new ArrayList<>();
        Path replays = outDir.resolve("gate").resolve(slug(g.id)).resolve("replays");
        recreateDir(replays);
        for (Path c : cfgs) {
            String n = c.getFileName().toString();
            Cfg rc = new Cfg(c, rel(c));
            Outcome want = rc.expect();
            String log = rc.one("log");
            Path dir = replays.resolve(n.replaceFirst("\\.cfg$", "")).resolve("spec");
            mkdirs(dir);
            copyFile(c, dir.resolve(n));
            Path src = null;
            for (Path b : List.of(g.solution, g.learner)) {
                Path p = b.resolve(log).normalize();
                if (src == null && Files.isRegularFile(p)) src = p;
            }
            if (src == null) throw new Setup(rel(c) + ": @log names " + log + ", which exists neither in the capstone nor in its solution");
            Path dst = dir.resolve(log).normalize();
            if (!dst.startsWith(replays)) throw new Setup(rel(c) + ": @log " + log + " leaves the capstone");
            mkdirs(dst.getParent());
            copyFile(src, dst);
            List<Path> layers = new ArrayList<>(learnerLayers);
            layers.add(dir);
            CheckResult r = checkTarget(new Target(null, dir.resolve(n), layers, true), true);
            if (r.exit != 0) {
                Path shown = g.learner.resolve(log).normalize();
                wrong.add(rel(Files.isRegularFile(shown) ? shown : src) + ": your TraceSpec gives "
                        + (r.run == null ? (r.summary == null ? "no verdict" : r.summary) : describeAgainst(want, r.run)));
            }
        }
        rep.step(8, "trace replays", wrong.isEmpty(), wrong.isEmpty()
                ? "your TraceSpec gives the reference's verdict on all " + cfgs.size() + " further logs of the implementations"
                : "your TraceSpec and the reference disagree on " + wrong.size() + " of " + cfgs.size() + " logs of the implementations");
        for (String w : wrong) rep.note(w);
        if (!wrong.isEmpty()) rep.lesson(8, "14-02");
    }

    GateReport finishGate(GateReport rep, GateDirs g) {
        String what = g.capstone() ? "capstone" : "gate";
        if (rep.passed) rep.lines.add(new Line(Style.OK, what + " passed"));
        else {
            rep.lines.add(new Line(Style.BAD, what + " not passed"));
            if (rep.failedSteps.size() > 1)
                rep.lines.add(new Line(Style.PLAIN, "start with step " + rep.firstFailed + ": a later failure may only be a consequence of it"));
            for (String l : rep.remediation()) rep.lines.add(new Line(Style.PLAIN, "revisit " + l + ": " + shortUrl(l)));
            if (g.id.matches("\\d\\d-gate.*")) rep.lines.add(new Line(Style.DIM, "hints: " + shortUrl(g.id)));
        }
        return rep;
    }

    static java.util.Comparator<Path> byNumber() {
        return java.util.Comparator.comparingInt(p -> {
            String n = p.getFileName().toString().replaceAll("\\D", "");
            return n.isEmpty() ? 0 : Integer.parseInt(n);
        });
    }

    /** WHAT.md: the teammate's one-line description, and its `lesson:` line. */
    static String[] readWhat(Path f) {
        if (!Files.isRegularFile(f)) return new String[] {"(no WHAT.md)", null};
        String what = null, lesson = null;
        for (String l : readLines(f)) {
            String t = l.strip();
            if (t.isEmpty() || t.startsWith("<!--")) continue;
            Matcher m = Pattern.compile("^lesson:\\s*(\\d\\d-\\d\\d)").matcher(t);
            if (m.find()) lesson = m.group(1);
            else if (what == null) what = t;
        }
        return new String[] {what == null ? "(empty WHAT.md)" : what, lesson};
    }

    record Killable(List<Mutant> mutants) {}

    /** Systematic mutants of the reference that the reference properties kill; cached by content hash. */
    Killable killableMutants(GateDirs g, String base, List<Path> refLayers, boolean needsLiveness, Cfg hcfg) {
        String I = g.iface;
        Path refModule = g.solution.resolve(I + ".tla");
        String hash = sha256Text(readString(refModule) + "\n--\n" + readString(g.solution.resolve(I + "Props.tla")) + "\n--\n"
                + readString(g.solution.resolve("Hidden.cfg")) + "\n--\n" + jarShort());
        Path cache = outDir.resolve("gate").resolve(slug(g.id)).resolve("killable-" + hash.substring(0, 16) + ".json");
        ModuleText mt = new ModuleText(I, readLines(refModule));
        List<Mutant> candidates = Mutants.candidates(mt);
        if (Files.isRegularFile(cache)) {
            Set<Long> idx = new HashSet<>();
            for (Object o : (List<?>) Json.parse(readString(cache))) idx.add(((Number) o).longValue());
            return new Killable(candidates.stream().filter(m -> idx.contains((long) m.index())).toList());
        }
        Judged judged = runGateReference(base + "__sys_ref", refLayers, I + "Props", needsLiveness, hcfg, Map.of());
        PropSet refSet = judged.props();
        Run refRun = judged.run();
        if (!refRun.kind.equals("pass"))
            throw new Setup("the reference properties fail on the reference spec of " + g.id + ": " + refRun.describe());
        List<MutantRun> runs = runMutants(base + "__sys_ref", refLayers, I + ".tla",
                candidates.subList(0, Math.min(candidates.size(), MAX_MUTANT_CANDIDATES)), refSet.forMutants(refRun), MAX_MUTANTS);
        List<Mutant> killable = runs.stream().filter(r -> r.verdict.equals("killed")).map(MutantRun::mutant).toList();
        mkdirs(cache.getParent());
        writeString(cache, Json.write(killable.stream().map(m -> (Object) (long) m.index()).toList(), false));
        return new Killable(killable);
    }

    // ----- ai-check -----

    int aiCheck(List<String> a) {
        if (a.isEmpty() || !a.get(0).endsWith(".tla")) { out.err("usage: ./tla ai-check <file.tla> [--cfg <file.cfg>]"); return 2; }
        Path file = cwd().resolve(a.get(0)).normalize();
        if (!Files.isRegularFile(file)) throw new Setup("no such file: " + a.get(0));
        jar();
        String module = file.getFileName().toString().replaceFirst("\\.tla$", "");
        Path cfgPath = option(a, "--cfg") != null ? cwd().resolve(option(a, "--cfg")).normalize() : file.getParent().resolve(module + ".cfg");
        out.println(out.style(Style.HEAD, "ai-check  " + file.getFileName() + "  (treat everything an assistant wrote as unchecked until this passes)"));
        Path work = stage("ai-check__" + slug(module), List.of(file.getParent()));
        Run s = sany(work, module);
        if (!s.kind.equals("parse-ok")) {
            out.println(out.style(Style.BAD, "SANY: " + firstLine(s.message)));
            for (Loc l : s.locs) out.println("  " + rel(file.getParent().resolve(l.module + ".tla")) + ":" + l.line + ":" + l.col + ": " + l.message);
            out.println("Common causes: an operator that does not exist in TLA+, a module that is not a standard one, a missing EXTENDS.");
            return 1;
        }
        out.println("SANY: parse ok");
        if (!Files.isRegularFile(cfgPath)) {
            out.println(out.style(Style.WARN, "no cfg (" + rel(cfgPath) + "): nothing was model checked. Write one with INVARIANT lines, @witness and @coverage."));
            return 1;
        }
        Cfg cfg = new Cfg(cfgPath, rel(cfgPath));
        if (!cfgPath.getParent().equals(file.getParent())) copyFile(cfgPath, work.resolve(cfgPath.getFileName()));
        TlcOpts o = new TlcOpts();
        o.coverage = true;
        o.timeout = cfg.timeout();
        o.simulate = cfg.simulate();
        Run run = tlc(work, moduleOfCfg(cfgPath), cfgPath.getFileName().toString(), "ai-check__" + slug(module), o);
        saveLog("ai-check__" + slug(module), run.log);
        out.println("TLC: " + summarise(run));
        CheckResult holder = new CheckResult(new Target(null, cfgPath, List.of(file.getParent()), false));
        holder.key = factKey(cfgPath);
        if (run.trace != null) {
            writeLastTrace(holder, run);
            for (String l : prettyTrace(run.trace, false)) out.println(l);
        }
        int exit = run.kind.equals("pass") ? 0 : 1;
        if (cfg.invariants().isEmpty() && cfg.properties().isEmpty())
            out.println(out.style(Style.WARN, "the cfg checks no INVARIANT or PROPERTY: a pass here says only that TLC could enumerate states"));
        else if (cfg.invariants().size() == 1 && cfg.invariants().get(0).equals("TypeOK") && cfg.properties().isEmpty())
            out.println(out.style(Style.WARN, "the only invariant is TypeOK: types say nothing about safety (type-only-invariant)"));
        // Coverage always runs here, whatever the header says.
        List<String> never = new ArrayList<>();
        run.coverage.forEach((k, v) -> { if (v[1] == 0) never.add(k); });
        if (!run.coverage.isEmpty())
            out.println(never.isEmpty() ? out.style(Style.OK, "coverage: all " + run.coverage.size() + " actions fired")
                    : out.style(Style.BAD, "coverage gap: " + String.join(", ", never) + " never fired (a constraint or guard may hide behavior)"));
        if (!never.isEmpty()) exit = 1;
        List<String> wits = cfg.witnesses();
        if (wits == null) out.println(out.style(Style.WARN, "no @witness in the cfg: a pass may be vacuous. Add `\\* @witness: <a state you expect to reach>`."));
        else for (String w : wits) {
            WitnessResult wr = runWitness(cfg, work, moduleOfCfg(cfgPath), w, "ai-check__" + slug(module));
            out.println(out.style(wr.ok ? Style.OK : Style.BAD, wr.line));
            if (!wr.ok) exit = 1;
        }
        if (run.kind.equals("pass") && !(cfg.invariants().isEmpty() && cfg.properties().isEmpty())) {
            out.println("");
            mutateReport(file, cfgPath, null, "ai-check-mutate");
        }
        return exit;
    }

    // ----- validate: trace validation (AUTHORING §7.12) -----
    //
    // A TraceSpec is a module with the spec's variables plus `l`, the number of log entries
    // matched so far. It EXTENDS the generated module TraceLog, whose only definition is
    // `Trace == << [op |-> "put", k |-> "a", v |-> 1], ... >>`, one record per NDJSON line.
    // Init sets l = 0; every step matches Trace[l + 1] and sets l' = l + 1; and it defines
    // TraceUnfinished == l < Len(Trace). TLC then either violates TraceUnfinished (the whole
    // log matched: trace-accepted) or finds no violation, and the deepest level it reached is
    // the first entry no behavior of the spec can match (trace-rejected at=k).
    //
    // A cfg that names a log in its header (`\* @log: ../impl/fixtures/kv-seed3.ndjson`, a
    // path relative to the cfg's folder) gets that TraceLog.tla in its working copy, so
    // `./tla check` and `./tla facts` handle trace cfgs like any other. A cfg that declares
    // `\* @validates: lease_a lease_b` is the trace spec `./tla validate` uses for those
    // implementations.

    /** The acceptance invariant every TraceSpec defines: TraceUnfinished == l < Len(Trace). */
    static final String TRACE_DONE = "TraceUnfinished";
    static final int PYTHON_TIMEOUT = 30;
    static final Set<String> TLA_RESERVED = Set.of("ASSUME", "ASSUMPTION", "AXIOM", "BOOLEAN", "CASE", "CHOOSE", "CONSTANT",
            "CONSTANTS", "DOMAIN", "ELSE", "ENABLED", "EXCEPT", "EXTENDS", "FALSE", "IF", "IN", "INSTANCE", "LAMBDA", "LET",
            "LOCAL", "MODULE", "OTHER", "STRING", "SUBSET", "THEN", "THEOREM", "TRUE", "UNCHANGED", "UNION", "VARIABLE",
            "VARIABLES", "WITH", "SF_", "WF_");
    /**
     * AUTHORING §7.12: what code under impl/ may not do. No network, no processes, no files, no threads.
     * A line lint catches honest mistakes and lazy shortcuts; it is not a sandbox, and determined code
     * can get past it. Code you do not trust needs isolation from the operating system as well.
     */
    static final List<String[]> PY_BANNED = List.of(
            new String[] {"^\\s*(?:import|from)\\s+(?:socket|subprocess|urllib|http|ftplib|ssl|ctypes|multiprocessing|threading|_thread|asyncio|concurrent)\\b",
                    "imports a module that can open connections, start processes or run threads"},
            new String[] {"^\\s*(?:import|from)\\s+(?:pathlib|shutil|tempfile|io|fileinput|glob|sqlite3|shelve|dbm|zipfile|tarfile|gzip|bz2|lzma|mmap|pty|signal)\\b",
                    "imports a module that reads or writes files, or signals processes"},
            new String[] {"^\\s*(?:import|from)\\s+(?:builtins|runpy|code|codeop)\\b", "imports a module that runs or rewires code"},
            new String[] {"\\bos\\.(?:system|exec\\w*|spawn\\w*|posix_spawn\\w*|popen|fork\\w*|kill\\w*)\\b", "starts or signals a process"},
            new String[] {"\\bos\\.(?!path\\b)\\w+", "uses os beyond os.path"},
            new String[] {"^\\s*from\\s+os\\s+import\\b", "imports names from os"},
            new String[] {"(?<![\\w.])(?:eval|exec|compile|__import__)\\s*\\(", "runs code built from a string"},
            new String[] {"(?<![\\w.])(?:getattr|setattr|delattr|globals|locals|vars)\\s*\\(", "looks names up at run time"},
            new String[] {"__(?:builtins|dict|globals|subclasses|code|loader|spec)__", "reaches into the interpreter's internals"},
            new String[] {"(?<!\\w)open\\s*\\(", "opens a file"},
            new String[] {"\\bimportlib\\b", "imports modules by name at run time"});
    static final String TRACE_STATS = """
            ---- MODULE TraceStats ----
            \\* Generated by ./tla validate (AUTHORING §7.12). A postcondition must live in a module
            \\* of its own: one defined in the checked module is a circular dependency for TLC.
            EXTENDS TLC
            Post == PrintT(<<"tla-validate-diameter", TLCGet("stats").diameter>>)
            ====
            """;

    /** Write TraceLog.tla into a working copy when the cfg names a log. Returns the entry count, or -1. */
    int stageTraceLog(Cfg cfg, List<Path> layers, Path work) {
        String log = cfg.one("log");
        if (log == null) return -1;
        Path file = null;
        for (int i = layers.size() - 1; i >= 0 && file == null; i--) {
            Path p = layers.get(i).resolve(log).normalize();
            if (Files.isRegularFile(p)) file = p;
        }
        if (file == null) throw new Setup(cfg.where + ": @log names " + log + ", which does not exist next to the cfg");
        List<Object> entries = readNdjson(file, rel(file));
        writeString(work.resolve("TraceLog.tla"), traceLogModule(entries, rel(file)));
        return entries.size();
    }

    /** One line saying how far the spec followed the log, for `./tla check` on a cfg with @log. */
    static String traceVerdict(Run run, int entries) {
        if (run.kind.equals("violation") && TRACE_DONE.equals(run.name)) return "the spec matched all " + entries + " log entries (trace-accepted)";
        if (run.kind.equals("pass") && run.depth >= 1) {
            int matched = run.depth - 1;
            if (matched >= entries) return "the spec followed all " + entries + " log entries";
            if (matched == 0) return "the spec cannot match entry 1 of " + entries + " (trace-rejected at=1)";
            return "the spec followed entries 1 to " + matched + "; entry " + run.depth + " of " + entries
                    + " is the first it cannot match (trace-rejected at=" + run.depth + ")";
        }
        if ((run.kind.equals("violation") || run.kind.equals("property")) && run.trace != null && !run.trace.states.isEmpty()) {
            int matched = run.trace.states.size() - 1;
            return "after matching " + matched + (matched == 1 ? " entry" : " entries") + " of " + entries + ", the spec reached a state that violates " + run.name;
        }
        if (run.kind.equals("violation") || run.kind.equals("property"))
            return "while following the log, the spec reached a state that violates " + run.name;
        if (run.kind.equals("deadlock") && run.trace != null && !run.trace.states.isEmpty()) {
            int matched = run.trace.states.size() - 1;
            return "the spec stopped after matching " + matched + (matched == 1 ? " entry" : " entries") + " of " + entries
                    + ", and with deadlock checking on, TLC reports that dead end as a deadlock";
        }
        return "no verdict: " + run.describe();
    }

    /** NDJSON: one JSON object per line. Blank lines and comment records ({"#": "..."}) are skipped. */
    static List<Object> readNdjson(Path file, String where) {
        List<Object> entries = new ArrayList<>();
        List<String> lines = readLines(file);
        for (int i = 0; i < lines.size(); i++) {
            String line = lines.get(i).strip();
            if (line.isEmpty()) continue;
            Object o;
            try { o = Json.parse(line); }
            catch (Setup e) { throw new Setup(where + ":" + (i + 1) + ": not a JSON object (" + e.getMessage() + ")"); }
            if (!(o instanceof Map<?, ?> m)) throw new Setup(where + ":" + (i + 1) + ": each line must be one JSON object");
            if (m.containsKey("#")) {
                if (m.size() != 1) throw new Setup(where + ":" + (i + 1) + ": a comment record holds only the key \"#\"");
                continue;
            }
            tlaOfJson(o, where + ":" + (i + 1));   // reject what TLA+ cannot hold, with the line number
            entries.add(o);
        }
        return entries;
    }

    /** The generated module TraceLog: `Trace == << ... >>`, entry k of the log is Trace[k]. */
    static String traceLogModule(List<Object> entries, String source) {
        List<String> values = new ArrayList<>();
        for (int i = 0; i < entries.size(); i++) values.add(tlaOfJson(entries.get(i), source + " entry " + (i + 1)));
        boolean negative = values.stream().anyMatch(v -> v.matches("(?s).*(?<![\\w\"])-\\d.*"));
        StringBuilder b = new StringBuilder();
        b.append("\\* Generated by ./tla from ").append(source).append(". Do not edit: change the log and run again.\n");
        b.append("---------------------------- MODULE TraceLog ----------------------------\n");
        b.append("(* The log as a TLA+ sequence: line k of the log (comments skipped) is Trace[k]. *)\n");
        if (negative) b.append("EXTENDS Integers\n");
        b.append("\n\\* ").append(entries.size()).append(entries.size() == 1 ? " entry\n" : " entries\n");
        if (values.isEmpty()) b.append("Trace == << >>\n");
        else {
            b.append("Trace == <<\n");
            for (int i = 0; i < values.size(); i++) b.append("    ").append(values.get(i)).append(i + 1 < values.size() ? ",\n" : "\n");
            b.append("    >>\n");
        }
        b.append("=============================================================================\n");
        return b.toString();
    }

    /** A JSON value as TLA+: objects become records, arrays sequences. No floats, no nulls. */
    static String tlaOfJson(Object v, String where) {
        if (v instanceof String s) {
            for (char ch : s.toCharArray())
                if (ch < 0x20 || ch == 0x7f) throw new Setup(where + ": a string holds a control character, which a TLA+ string cannot");
            return "\"" + s.replace("\\", "\\\\").replace("\"", "\\\"") + "\"";
        }
        if (v instanceof Boolean bo) return bo ? "TRUE" : "FALSE";
        if (v instanceof Long n) {
            if (n < Integer.MIN_VALUE || n > Integer.MAX_VALUE) throw new Setup(where + ": " + n + " is outside TLC's integers (32-bit)");
            return n.toString();
        }
        if (v instanceof List<?> l) {
            List<String> parts = new ArrayList<>();
            for (Object x : l) parts.add(tlaOfJson(x, where));
            return parts.isEmpty() ? "<< >>" : "<<" + String.join(", ", parts) + ">>";
        }
        if (v instanceof Map<?, ?> m) {
            if (m.isEmpty()) throw new Setup(where + ": an empty object has no TLA+ record");
            List<String> parts = new ArrayList<>();
            for (Map.Entry<?, ?> e : m.entrySet()) {
                String k = String.valueOf(e.getKey());
                if (!k.matches("[A-Za-z_][A-Za-z0-9_]*") || k.matches("_+") || TLA_RESERVED.contains(k))
                    throw new Setup(where + ": field name \"" + k + "\" is not a TLA+ identifier");
                parts.add(k + " |-> " + tlaOfJson(e.getValue(), where));
            }
            return "[" + String.join(", ", parts) + "]";
        }
        if (v == null) throw new Setup(where + ": null has no TLA+ value; leave the field out or log a string");
        throw new Setup(where + ": " + v + " is not an integer; TLC has no fractions");
    }

    /** §7.12 lint over the top-level .py files of an impl/ folder. Empty means clean. */
    List<String> lintPython(Path implDir) {
        List<String> problems = new ArrayList<>();
        for (Path f : listDir(implDir)) {
            if (!f.getFileName().toString().endsWith(".py") || !Files.isRegularFile(f)) continue;
            List<String> lines = readLines(f);
            for (int i = 0; i < lines.size(); i++) {
                String l = lines.get(i);
                if (l.strip().startsWith("#")) continue;
                for (String[] rule : PY_BANNED)
                    if (Pattern.compile(rule[0]).matcher(l).find())
                        problems.add(rel(f) + ":" + (i + 1) + ": " + rule[1] + ": " + l.strip());
            }
        }
        return problems;
    }

    /** python3 (or python) at version 3.10 or newer, or null. */
    String findPython() {
        for (String py : List.of("python3", "python")) {
            try {
                ProcResult r = exec(List.of(py, "--version"), courseRoot, 10);
                Matcher m = Pattern.compile("Python (\\d+)\\.(\\d+)").matcher(r.output);
                if (r.exit == 0 && m.find()) {
                    int major = Integer.parseInt(m.group(1)), minor = Integer.parseInt(m.group(2));
                    if (major > 3 || major == 3 && minor >= 10) return py;
                }
            } catch (Setup ignored) { }
        }
        return null;
    }

    /** An implementation named on the command line: a path to a .py file, or a bare name under some impl/ folder. */
    Path resolveImpl(String arg) {
        Path p = cwd().resolve(arg).normalize();
        if (arg.endsWith(".py") && Files.isRegularFile(p)) return p;
        String name = arg.replaceFirst("\\.py$", "");
        List<Path> found = new ArrayList<>();
        for (String top : List.of("chapters", "capstones"))
            for (Path unit : listDir(courseRoot.resolve(top))) {
                Path f = unit.resolve("impl").resolve(name + ".py");
                if (Files.isRegularFile(f)) found.add(f);
            }
        if (found.isEmpty()) throw new Setup("no implementation " + name + ".py under chapters/*/impl/ or capstones/*/impl/");
        if (found.size() > 1) throw new Setup("more than one " + name + ".py: "
                + found.stream().map(this::rel).collect(Collectors.joining(", ")) + "; give the path");
        return found.get(0);
    }

    /** The trace cfg that declares `@validates: <impl>` in the unit (chapter or capstone) around an impl/ folder. */
    Path findTraceSpec(Path implDir, String implName) {
        if (implDir == null) throw new Setup("the log is not inside an impl/ folder, so ./tla cannot tell which spec it belongs to; pass --spec <trace.cfg>");
        Path unit = implDir.getParent();
        List<Path> found = new ArrayList<>();
        try (Stream<Path> s = Files.walk(unit)) {
            for (Path cfg : s.filter(x -> x.toString().endsWith(".cfg") && Files.isRegularFile(x)).sorted().toList()) {
                String r = rel(cfg);
                if (r.contains("/.tla-out/") || r.contains("/output/") || r.startsWith("solutions/")) continue;
                List<String> v = new Cfg(cfg, r).header.get("validates");
                if (v == null) continue;
                for (String line : v) for (String n : line.split("[,\\s]+")) if (n.equals(implName)) found.add(cfg);
            }
        } catch (IOException e) { throw new UncheckedIOException(e); }
        if (found.isEmpty()) throw new Setup("no trace cfg under " + rel(unit) + " declares `\\* @validates: " + implName + "`; pass --spec <trace.cfg>");
        if (found.size() > 1) throw new Setup("several trace cfgs declare `@validates: " + implName + "`: "
                + found.stream().map(this::rel).collect(Collectors.joining(", ")) + "; pass --spec");
        return found.get(0);
    }

    static Path enclosingImplDir(Path file) {
        for (Path p = file.getParent(); p != null; p = p.getParent())
            if (p.getFileName() != null && p.getFileName().toString().equals("impl")) return p;
        return null;
    }

    /** Run impl/sim.py for one implementation and seed; the log goes to .tla-out/validate/<id>/. */
    Path runSimulation(Path implDir, String implName, int seed, String id, Path vdir) {
        Path sim = implDir.resolve("sim.py");
        Path fixture = implDir.resolve("fixtures").resolve(id + ".ndjson");
        String withoutPython = Files.isRegularFile(fixture) ? "; validate the committed log instead: ./tla validate --log " + rel(fixture) : "";
        if (!Files.isRegularFile(sim)) throw new Setup(rel(implDir) + " has no sim.py to run" + withoutPython);
        List<String> problems = lintPython(implDir);
        if (!problems.isEmpty()) {
            for (String p : problems) out.println(out.style(Style.BAD, "  " + p));
            throw new Setup("refusing to run " + rel(implDir) + ": AUTHORING §7.12 allows the standard library only, "
                    + "with no network, processes, files or threads (" + problems.size() + " problem" + (problems.size() == 1 ? "" : "s") + " above). "
                    + "The lint catches mistakes; it is not a sandbox, so read code you did not write before you run it");
        }
        String py = findPython();
        if (py == null) throw new Setup("no Python 3.10 or newer on PATH" + withoutPython);
        // -B: no __pycache__ in the chapter folder (the engine writes only under .tla-out/, AUTHORING §8.1).
        out.println("run: " + py + " -I -B " + rel(sim) + " --impl " + implName + " --seed " + seed
                + "  (read delegated or AI-written code before you run it; lesson 00-04 says where)");
        List<String> cmd = List.of(py, "-I", "-B", sim.toString(), "--impl", implName, "--seed", String.valueOf(seed));
        String stdout, stderr;
        int exit;
        try {
            Path errFile = vdir.resolve("sim.stderr.txt");
            // The child gets a minimal environment: PATH, a scratch HOME and TMPDIR,
            // and on Windows the variables Python needs to start. No tokens or credentials are passed on.
            ProcessBuilder pb = new ProcessBuilder(cmd).directory(implDir.toFile())
                    .redirectError(ProcessBuilder.Redirect.to(errFile.toFile()));
            Map<String, String> env = pb.environment();
            Map<String, String> keep = new HashMap<>();
            for (String k : List.of("PATH", "SYSTEMROOT", "SystemRoot", "WINDIR", "PATHEXT", "COMSPEC")) {
                String v = System.getenv(k);
                if (v != null) keep.put(k, v);
            }
            Path home = vdir.resolve("home");
            mkdirs(home);
            env.clear();
            env.putAll(keep);
            env.put("HOME", home.toString());
            env.put("TMPDIR", home.toString());
            env.put("TEMP", home.toString());
            env.put("TMP", home.toString());
            Process p = pb.start();
            p.getOutputStream().close();
            ByteArrayOutputStream buf = new ByteArrayOutputStream();
            Thread reader = new Thread(() -> {
                try (InputStream in = p.getInputStream()) { in.transferTo(buf); } catch (IOException ignored) { }
            });
            reader.start();
            if (!p.waitFor(PYTHON_TIMEOUT, TimeUnit.SECONDS)) {
                p.destroyForcibly();
                throw new Setup("sim.py did not finish within " + PYTHON_TIMEOUT + " s");
            }
            reader.join(5000);
            exit = p.exitValue();
            stdout = buf.toString(StandardCharsets.UTF_8);
            stderr = Files.isRegularFile(errFile) ? readString(errFile) : "";
        } catch (IOException e) {
            throw new Setup("cannot run " + py + ": " + e.getMessage());
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new Setup("interrupted");
        }
        if (exit != 0) throw new Setup("sim.py exited with code " + exit + ": " + firstLine(stderr.isBlank() ? stdout : stderr));
        Path log = vdir.resolve(id + ".ndjson");
        writeString(log, stdout);
        return log;
    }

    int validate(List<String> a) {
        String usage = "usage: ./tla validate <impl> [--seed k] [--spec <trace.cfg>]\n"
                + "       ./tla validate --log <file.ndjson> [--spec <trace.cfg>]\n"
                + "       ./tla validate --log <file.ndjson> --emit      (print the TraceLog module only)";
        String logArg = option(a, "--log"), specArg = option(a, "--spec"), seedArg = option(a, "--seed");
        boolean emit = a.contains("--emit");
        String implArg = null;
        for (int i = 0; i < a.size(); i++) {
            String x = a.get(i);
            if (Set.of("--log", "--spec", "--seed").contains(x)) { i++; continue; }
            if (x.equals("--emit")) continue;
            if (x.startsWith("--") || implArg != null) { out.err(usage); return 2; }
            implArg = x;
        }
        if ((logArg == null) == (implArg == null) || (emit && logArg == null) || (seedArg != null && logArg != null)) { out.err(usage); return 2; }

        Path logFile, implDir;
        String implName, id;
        if (logArg != null) {
            logFile = cwd().resolve(logArg).normalize();
            if (!Files.isRegularFile(logFile)) throw new Setup("no such log: " + logArg);
            id = logFile.getFileName().toString().replaceFirst("\\.ndjson$", "");
            implName = id.replaceFirst("-seed\\d+$", "");
            implDir = enclosingImplDir(logFile);
        } else {
            Path py = resolveImpl(implArg);
            implDir = py.getParent();
            implName = py.getFileName().toString().replaceFirst("\\.py$", "");
            if (seedArg != null && !seedArg.matches("\\d{1,9}")) throw new Setup("--seed takes a whole number");
            int seed = seedArg == null ? 1 : Integer.parseInt(seedArg);
            id = implName + "-seed" + seed;
            Path vdir = outDir.resolve("validate").resolve(slug(id));
            recreateDir(vdir);
            logFile = runSimulation(implDir, implName, seed, id, vdir);
        }
        List<Object> entries = readNdjson(logFile, rel(logFile));
        String traceLog = traceLogModule(entries, rel(logFile));
        if (emit) { out.println(traceLog.stripTrailing()); return 0; }

        // An implementation in a subfolder of impl/ (an agent's handoff, say) belongs to the same unit as impl/.
        Path specHome = implDir == null ? null : enclosingImplDir(implDir.resolve("sim.py"));
        if (specHome == null) specHome = implDir;
        Path specCfg = specArg != null ? cwd().resolve(specArg).normalize() : findTraceSpec(specHome, implName);
        if (!Files.isRegularFile(specCfg)) throw new Setup("no such trace cfg: " + specArg);
        jar();
        Cfg cfg = new Cfg(specCfg, rel(specCfg));
        String module = moduleOfCfg(specCfg);
        Path vdir = outDir.resolve("validate").resolve(slug(id));
        mkdirs(vdir);
        writeString(vdir.resolve("TraceLog.tla"), traceLog);
        String runSlug = "validate__" + slug(id);
        Path work = stage(runSlug, targetFor(specCfg, null).layers);
        if (!Files.isRegularFile(work.resolve(module + ".tla"))) throw new Setup(rel(specCfg) + " checks module " + module + ", which is not next to it");
        boolean definesDone = false;
        for (Path f : listDir(work)) if (f.toString().endsWith(".tla") && definesOp(readString(f), TRACE_DONE)) definesDone = true;
        if (!definesDone) throw new Setup(module + " does not define " + TRACE_DONE + " == l < Len(Trace), the acceptance invariant ./tla validate checks");
        writeString(work.resolve("TraceLog.tla"), traceLog);
        writeString(work.resolve("TraceStats.tla"), TRACE_STATS);
        List<String> extra = new ArrayList<>();
        if (!cfg.invariants().contains(TRACE_DONE)) extra.add("INVARIANT " + TRACE_DONE);
        extra.add("CHECK_DEADLOCK FALSE");
        writeString(work.resolve("Validate.cfg"), cfg.render(Set.of("CHECK_DEADLOCK"), extra));

        int n = entries.size();
        out.println(out.style(Style.HEAD, "validate  " + id + "  (" + specCfg.getFileName() + " against " + rel(logFile) + ")"));
        out.println("log: " + n + (n == 1 ? " entry" : " entries") + "; as TLA+ in " + rel(vdir.resolve("TraceLog.tla")));
        Run s = sany(work, module);
        if (!s.kind.equals("parse-ok")) {
            out.println(out.style(Style.BAD, "parse error: " + firstLine(s.message)));
            for (Loc l : s.locs) out.println("  " + l.module + ".tla:" + l.line + ":" + l.col + ": " + l.message);
            saveLog(runSlug, s.log);
            out.println(out.style(Style.DIM, "raw log: " + rel(outDir.resolve(runSlug + ".log"))));
            return 1;
        }
        out.println("parse ok");
        TlcOpts o = new TlcOpts();
        o.timeout = cfg.timeout();
        o.postCondition = "TraceStats!Post";
        Run run = tlc(work, module, "Validate.cfg", runSlug, o);
        saveLog(runSlug, run.log);
        out.println("model check: " + summarise(run));
        for (String w : run.warnings) out.println(out.style(Style.WARN, "TLC warning: " + firstLine(w)));
        int exit;
        if (run.kind.equals("violation") && TRACE_DONE.equals(run.name)) {
            out.println(out.style(Style.OK, "trace accepted: the spec matched all " + n + " entries"));
            out.println("This run conforms to the spec. Runs that did not happen were not checked: try other seeds.");
            if (run.trace != null) {
                CheckResult holder = new CheckResult(new Target(null, specCfg, List.of(specCfg.getParent()), false));
                holder.key = factKey(specCfg);
                writeLastTrace(holder, run);
                out.println("./tla trace prints the replay; ./tla trace --json writes it for the Trace Theater lab.");
            }
            exit = 0;
        } else if (run.kind.equals("pass") && run.distinct == 0) {
            // No initial state: no behavior exists, so this is not a divergence at entry 1.
            out.println(out.style(Style.BAD, "no verdict: " + module + " has no initial state (Init allows none), so no behavior can follow any entry"));
            out.println("  Fix Init first; a rejection means something only once the spec has a behavior to replay.");
            exit = 1;
        } else if (run.kind.equals("pass")) {
            Matcher dm = Pattern.compile("<<\"tla-validate-diameter\", (\\d+)>>").matcher(run.log);
            int k = dm.find() ? Integer.parseInt(dm.group(1)) : run.depth;
            if (k != run.depth) out.println(out.style(Style.WARN, "note: TLCGet(\"stats\").diameter is " + k + " but TLC's depth is " + run.depth));
            if (k - 1 >= n) {
                out.println(out.style(Style.OK, "trace accepted: the spec followed all " + n + " entries"));
                exit = 0;
            } else {
                out.println(out.style(Style.BAD, "trace rejected: first divergence at entry " + k + " of " + n));
                out.println("  entry " + k + ": " + Json.write(entries.get(k - 1), false));
                probeDivergence(cfg, work, module, runSlug, k, specCfg);
                exit = 1;
            }
        } else if (run.kind.equals("violation") || run.kind.equals("property")) {
            out.println(out.style(Style.BAD, "while following the log, the spec reached a state that violates " + run.name));
            if (run.trace != null) {
                CheckResult holder = new CheckResult(new Target(null, specCfg, List.of(specCfg.getParent()), false));
                holder.key = factKey(specCfg);
                writeLastTrace(holder, run);
                for (String l : prettyTrace(run.trace, false)) out.println(out.style(Style.DIM, l));
            }
            exit = 1;
        } else {
            out.println(out.style(Style.BAD, "no verdict: " + run.describe()));
            for (Loc l : run.locs) out.println("  " + l.module + ".tla:" + l.line + ":" + l.col + ": " + l.message);
            exit = 1;
        }
        out.println(out.style(Style.DIM, "raw log: " + rel(outDir.resolve(runSlug + ".log"))));
        return exit;
    }

    /** After a rejection at entry k: show the spec's state after entry k - 1, the last one it could match. */
    void probeDivergence(Cfg cfg, Path work, String module, String runSlug, int k, Path specCfg) {
        writeString(work.resolve("ValidateProbe.tla"), "---- MODULE ValidateProbe ----\n"
                + "\\* Generated by ./tla validate: reaches a state that has matched " + (k - 1) + " entries.\n"
                + "EXTENDS " + module + "\nValidateProbe == l < " + (k - 1) + "\n====\n");
        writeString(work.resolve("ValidateProbe.cfg"), cfg.render(PROPERTY_KEYWORDS, List.of("INVARIANT ValidateProbe", "CHECK_DEADLOCK FALSE")));
        TlcOpts o = new TlcOpts();
        o.timeout = cfg.timeout();
        Run probe = tlc(work, "ValidateProbe", "ValidateProbe.cfg", runSlug + "__probe", o);
        if (!probe.kind.equals("violation") || probe.trace == null || probe.trace.states.isEmpty()) {
            out.println(out.style(Style.DIM, "  (could not reconstruct the state before the divergence: " + probe.describe() + ")"));
            return;
        }
        TState last = probe.trace.states.get(probe.trace.states.size() - 1);
        out.println(k == 1 ? "  no entry matched; the initial state is:"
                : "  the spec followed entries 1 to " + (k - 1) + "; its state after entry " + (k - 1) + ":");
        for (var e : last.vars.entrySet()) out.println("    " + e.getKey() + " = " + compact(e.getValue()));
        CheckResult holder = new CheckResult(new Target(null, specCfg, List.of(specCfg.getParent()), false));
        holder.key = factKey(specCfg);
        writeLastTrace(holder, probe);
        out.println("  ./tla trace prints the path to that state, step by step.");
    }

    // ----- check --all -----

    /** Every cfg under the content folders (not solutions/), sorted. */
    List<Path> contentCfgs(boolean solutions) {
        List<Path> list = new ArrayList<>();
        List<String> roots = solutions ? List.of("solutions") : CONTENT_DIRS;
        for (String d : roots) {
            Path root = courseRoot.resolve(d);
            if (!Files.isDirectory(root)) continue;
            try (Stream<Path> s = Files.walk(root)) {
                s.filter(p -> p.toString().endsWith(".cfg") && Files.isRegularFile(p))
                        .filter(p -> !rel(p).contains("/.tla-out/") && !graderOnly(p))
                        .forEach(list::add);
            } catch (IOException e) { throw new UncheckedIOException(e); }
        }
        list.sort(java.util.Comparator.comparing(this::rel));
        return list;
    }

    List<GateDirs> allGates() {
        List<GateDirs> gates = new ArrayList<>();
        for (Chapter c : chapters()) {
            if (!Files.isDirectory(c.dir.resolve("gate"))) continue;
            gates.add(gateDirs(c.nn, false, "gate"));
            if (Files.isDirectory(c.dir.resolve("gate/twin"))) gates.add(gateDirs(c.nn, true, "gate"));
        }
        for (Path cp : listDir(courseRoot.resolve("checkpoints"))) {
            Matcher m = Pattern.compile("^CP(\\d+)-after-").matcher(cp.getFileName().toString());
            if (!m.find() || !Files.isDirectory(cp.resolve("spec"))) continue;
            gates.add(gateDirs(m.group(1), false, "checkpoint"));
            if (Files.isDirectory(cp.resolve("spec/twin"))) gates.add(gateDirs(m.group(1), true, "checkpoint"));
        }
        for (Path d : listDir(courseRoot.resolve("drills").resolve("mastery"))) {
            Matcher m = Pattern.compile("^D(\\d+)$").matcher(d.getFileName().toString());
            if (!m.find() || !Files.isDirectory(d)) continue;
            gates.add(gateDirs(m.group(1), false, "drill"));
            if (Files.isDirectory(d.resolve("twin"))) gates.add(gateDirs(m.group(1), true, "drill"));
        }
        for (String c : gradedCapstones()) gates.add(gateDirs(c, false, "capstone"));
        return gates;
    }

    <T> List<T> parallel(List<java.util.concurrent.Callable<T>> jobs) {
        int threads = jobsLimit(8);
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        try {
            List<Future<T>> fs = new ArrayList<>();
            for (var j : jobs) fs.add(pool.submit(j));
            List<T> res = new ArrayList<>();
            for (Future<T> f : fs) res.add(get(f));
            return res;
        } finally {
            pool.shutdownNow();
        }
    }

    static <T> T get(Future<T> f) {
        try {
            return f.get();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new Setup("interrupted");
        } catch (java.util.concurrent.ExecutionException e) {
            if (e.getCause() instanceof Setup s) throw s;
            if (e.getCause() instanceof RuntimeException r) throw r;
            throw new RuntimeException(e.getCause());
        }
    }

    int checkAll() {
        jar();
        int failed = 0, total = 0;
        List<Path> committed = contentCfgs(false), solutions = contentCfgs(true);
        out.println(out.style(Style.HEAD, "check --all: " + committed.size() + " committed cfgs, " + solutions.size() + " solution cfgs"));
        List<java.util.concurrent.Callable<CheckResult>> jobs = new ArrayList<>();
        for (Path cfg : committed) jobs.add(() -> safeCheck(targetFor(cfg, idForFolder(cfg.getParent()))));
        for (Path cfg : solutions) jobs.add(() -> safeCheck(targetFor(cfg, null)));
        for (CheckResult r : parallel(jobs)) {
            total++;
            String label = rel(r.target.cfg);
            if (r.exit == 0) out.println(out.style(Style.OK, "ok    ") + label + "  " + (r.summary == null ? "" : r.summary));
            else {
                failed++;
                out.println(out.style(Style.BAD, "FAIL  ") + label);
                for (Line l : r.lines) out.println("        " + l.text);
            }
        }
        // Starter @goal must equal the solution's @expect; the overlay rule must hold.
        for (Path cfg : committed) {
            String r = rel(cfg);
            Path sol = courseRoot.resolve("solutions").resolve(r);
            Cfg starter = new Cfg(cfg, r);
            Outcome goal = starter.goal();
            if (goal == null) continue;
            total++;
            if (!Files.isRegularFile(sol)) {
                failed++;
                out.println(out.style(Style.BAD, "FAIL  ") + r + "  has @goal but no solution at " + rel(sol));
                continue;
            }
            Outcome se = new Cfg(sol, rel(sol)).expect();
            if (!se.equals(goal)) {
                failed++;
                out.println(out.style(Style.BAD, "FAIL  ") + r + "  @goal " + goal + " but the solution expects " + se);
            } else out.println(out.style(Style.OK, "ok    ") + r + "  @goal equals the solution's @expect");
        }
        for (String[] p : overlayPairs()) {
            total++;
            List<String> problems = overlayProblems(p[1], readString(courseRoot.resolve(p[0])), readString(courseRoot.resolve(p[1])));
            if (problems.isEmpty()) out.println(out.style(Style.OK, "ok    ") + p[1] + "  overlay rule holds");
            else { failed++; out.println(out.style(Style.BAD, "FAIL  ") + p[1]); for (String s : problems) out.println("        " + s); }
        }
        for (GateDirs g : allGates()) {
            total++;
            List<Path> layers = List.of(g.learner, g.solution);
            GateReport rep;
            try { rep = gradeGate(g, layers, true); }
            catch (Setup e) { rep = new GateReport(); rep.passed = false; rep.lines.add(new Line(Style.BAD, e.getMessage())); }
            // Hand mutants must parse and run, and the reference properties must kill them (covered by step 6).
            if (rep.passed) out.println(out.style(Style.OK, "ok    ") + g.id + "  reference passes every gate step");
            else { failed++; out.println(out.style(Style.BAD, "FAIL  ") + g.id + " reference"); for (Line l : rep.lines) out.println("        " + l.text); }
        }
        out.println("");
        out.println(out.style(failed == 0 ? Style.OK : Style.BAD, (total - failed) + " of " + total + " checks passed"));
        return failed == 0 ? 0 : 1;
    }

    CheckResult safeCheck(Target t) {
        try {
            return checkTarget(t, true);
        } catch (Setup e) {
            CheckResult r = new CheckResult(t);
            r.exit = 2;
            r.add(Style.BAD, "setup problem: " + e.getMessage());
            r.summary = "setup problem";
            return r;
        }
    }

    /** {starter, solution} relative paths where the starter file has GAP regions. */
    List<String[]> overlayPairs() {
        List<String[]> pairs = new ArrayList<>();
        Path sol = courseRoot.resolve("solutions");
        if (!Files.isDirectory(sol)) return pairs;
        try (Stream<Path> s = Files.walk(sol)) {
            for (Path p : s.filter(Files::isRegularFile).sorted().toList()) {
                String n = p.getFileName().toString();
                if (!n.endsWith(".tla") && !n.endsWith(".cfg")) continue;
                String r = rel(p);
                Path starter = courseRoot.resolve(r.substring("solutions/".length()));
                if (!Files.isRegularFile(starter)) continue;
                if (scanGaps(rel(starter), splitLines(readString(starter))).isEmpty()) continue;
                pairs.add(new String[] {rel(starter), r});
            }
        } catch (IOException e) { throw new UncheckedIOException(e); }
        return pairs;
    }

    // =====================================================================
    // 8. Commands: facts, gen, notes, labs, progress, next, doctor, ...
    // =====================================================================

    /** One fact record: the diffed fields of AUTHORING §8.5b plus advisory seconds. */
    static Map<String, Object> factOf(Run run) {
        Map<String, Object> f = new LinkedHashMap<>();
        f.put("verdict", run.kind);
        f.put("violated", run.name);
        f.put("distinct", run.distinct >= 0 ? (Object) run.distinct : null);
        f.put("generated", run.generated >= 0 ? (Object) run.generated : null);
        f.put("depth", run.depth >= 0 ? (Object) (long) run.depth : null);
        boolean hasTrace = run.trace != null && !run.trace.states.isEmpty();
        f.put("trace_states", hasTrace ? (Object) (long) run.trace.states.size() : null);
        f.put("trace_steps", hasTrace ? (Object) (long) run.trace.stepCount() : null);
        f.put("seconds", Math.round(run.seconds * 10) / 10.0);
        return f;
    }

    static final List<String> DIFFED = List.of("verdict", "violated", "distinct", "generated", "depth", "trace_states", "trace_steps");

    record FactRun(String key, Map<String, Object> fact, String outText, String traceText, String problem) {}

    /** Values of --only (repeatable, comma-separated): fact-key prefixes such as 05 or capstones. Empty means all. */
    static List<String> onlyPrefixes(List<String> a) {
        List<String> r = new ArrayList<>();
        for (int i = 0; i < a.size(); i++)
            if (a.get(i).equals("--only") && i + 1 < a.size())
                for (String x : a.get(++i).split(",")) if (!x.isBlank()) r.add(x.strip());
        return r;
    }

    static boolean keyMatches(String key, List<String> only) {
        if (only.isEmpty()) return true;
        for (String p : only) if (key.startsWith(p) || key.startsWith("solutions/" + p) || key.startsWith("solutions/chapters/" + p)) return true;
        return false;
    }

    /** Serialises writers of generated/ so parallel builders cannot interleave read-modify-write cycles. */
    int withLock(java.util.function.IntSupplier body) {
        Path lockFile = outDir.resolve("generated.lock");
        mkdirs(outDir);
        try (java.nio.channels.FileChannel ch = java.nio.channels.FileChannel.open(lockFile,
                java.nio.file.StandardOpenOption.CREATE, java.nio.file.StandardOpenOption.WRITE);
             java.nio.channels.FileLock l = ch.lock()) {
            return body.getAsInt();
        } catch (IOException e) { throw new UncheckedIOException(e); }
    }

    int facts(boolean checkOnly) { return facts(checkOnly, List.of()); }

    int facts(boolean checkOnly, List<String> only) {
        jar();
        List<Path> cfgs = new ArrayList<>(contentCfgs(false));
        cfgs.addAll(contentCfgs(true));
        if (!only.isEmpty()) cfgs.removeIf(c -> !keyMatches(factKey(c), only));
        out.println(out.style(Style.HEAD, (checkOnly ? "facts --check: " : "facts: ") + cfgs.size() + " cfgs"));
        List<java.util.concurrent.Callable<FactRun>> jobs = new ArrayList<>();
        for (Path cfg : cfgs) jobs.add(() -> factRun(cfg));
        Map<String, FactRun> runs = new TreeMap<>();
        int problems = 0;
        for (FactRun fr : parallel(jobs)) {
            if (fr.problem != null) { problems++; out.println(out.style(Style.BAD, "FAIL  ") + fr.key + ": " + fr.problem); continue; }
            if (runs.containsKey(fr.key)) throw new Setup("two cfgs map to fact key " + fr.key);
            runs.put(fr.key, fr);
        }
        Path gen = courseRoot.resolve("generated");
        Path factsFile = gen.resolve("facts.json");
        Map<String, Object> old = Files.isRegularFile(factsFile) ? castMap(Json.parse(readString(factsFile))) : new TreeMap<>();
        Map<String, Object> oldFacts = old.containsKey("facts") ? castMap(old.get("facts")) : new TreeMap<>();
        Map<String, Object> facts = new TreeMap<>();
        if (!only.isEmpty()) for (var e : oldFacts.entrySet()) if (!keyMatches(e.getKey(), only)) facts.put(e.getKey(), e.getValue());
        int stale = 0;
        for (FactRun fr : runs.values()) {
            Map<String, Object> f = fr.fact;
            Object prevObj = oldFacts.get(fr.key);
            if (prevObj instanceof Map<?, ?> prev && sameDiffed(castMap(prev), f)) f.put("seconds", prev.get("seconds"));
            facts.put(fr.key, f);
            if (checkOnly) {
                List<String> why = new ArrayList<>();
                if (!(prevObj instanceof Map<?, ?> prev2) || !sameDiffed(castMap(prev2), f)) why.add("facts.json");
                Path o = gen.resolve("out").resolve(fr.key + ".txt");
                if (!Files.isRegularFile(o) || !readString(o).equals(fr.outText)) why.add("out/" + fr.key + ".txt");
                Path t = gen.resolve("traces").resolve(fr.key + ".json");
                if (fr.traceText == null ? Files.exists(t) : !Files.isRegularFile(t) || !readString(t).equals(fr.traceText))
                    why.add("traces/" + fr.key + ".json");
                if (!why.isEmpty()) { stale++; out.println(out.style(Style.BAD, "stale ") + fr.key + ": " + String.join(", ", why)); }
            }
        }
        for (String k : oldFacts.keySet())
            if (!facts.containsKey(k) && keyMatches(k, only)) { stale++; if (checkOnly) out.println(out.style(Style.BAD, "stale ") + k + ": no cfg produces this key any more"); }
        if (checkOnly) {
            out.println(stale == 0 && problems == 0 ? out.style(Style.OK, "facts are fresh (" + facts.size() + " keys)")
                    : out.style(Style.BAD, stale + " stale, " + problems + " failed: run ./tla facts and commit generated/"));
            return stale == 0 && problems == 0 ? 0 : 1;
        }
        Map<String, Object> doc = new LinkedHashMap<>();
        doc.put("_comment", "Generated by ./tla facts with the fixed TLC invocation (AUTHORING 8.3). Do not edit. 'seconds' is advisory and never diffed.");
        doc.put("jar", lock().get("tla2tools.sha256"));
        doc.put("facts", facts);
        mkdirs(gen);
        writeString(factsFile, Json.write(doc, true) + "\n");
        if (only.isEmpty()) {
            deleteTree(gen.resolve("out"));
            deleteTree(gen.resolve("traces"));
        } else {
            for (String k : oldFacts.keySet()) if (keyMatches(k, only)) {
                try { Files.deleteIfExists(gen.resolve("out").resolve(k + ".txt")); Files.deleteIfExists(gen.resolve("traces").resolve(k + ".json")); }
                catch (IOException e) { throw new UncheckedIOException(e); }
            }
        }
        for (FactRun fr : runs.values()) {
            Path o = gen.resolve("out").resolve(fr.key + ".txt");
            mkdirs(o.getParent());
            writeString(o, fr.outText);
            if (fr.traceText != null) {
                Path t = gen.resolve("traces").resolve(fr.key + ".json");
                mkdirs(t.getParent());
                writeString(t, fr.traceText);
            }
        }
        out.println(out.style(problems == 0 ? Style.OK : Style.BAD, "wrote " + rel(factsFile) + " (" + facts.size() + " keys), out/ and traces/"
                + (problems == 0 ? "" : "; " + problems + " cfgs failed")));
        return problems == 0 ? 0 : 1;
    }

    static boolean sameDiffed(Map<String, Object> a, Map<String, Object> b) {
        for (String k : DIFFED) if (!Objects.equals(normNum(a.get(k)), normNum(b.get(k)))) return false;
        return true;
    }

    static Object normNum(Object o) { return o instanceof Number n ? (Object) n.longValue() : o; }

    FactRun factRun(Path cfg) {
        String key = factKey(cfg);
        try {
            CheckResult r = checkTarget(targetFor(cfg, idForFolder(cfg.getParent())), true);
            if (r.exit != 0) return new FactRun(key, null, null, null, r.summary == null ? "check failed" : r.summary);
            Run run = r.run;
            String outText = normalise(r.plain(true));
            String traceText = run.trace != null && !run.trace.states.isEmpty()
                    ? normalise(Json.write(traceJson(key, r.target.id, run), true)) + "\n" : null;
            return new FactRun(key, factOf(run), outText, traceText, null);
        } catch (Setup e) {
            return new FactRun(key, null, null, null, e.getMessage());
        }
    }

    // ----- gen -----

    int gen(boolean checkOnly) {
        Map<String, String> files = new TreeMap<>();   // rel path -> content
        files.put("generated/tlc-codes.json@tool", Json.write(codesFromJar(), true) + "\n");
        Map<String, Object> facts = loadFacts();
        StringBuilder cards = new StringBuilder(mdHeader("Every review card in the course, for terminal learners. Rate yourself: got it, partly, missed."));
        cards.append("# Review cards\n\n");
        Map<String, Object> shortMap = new TreeMap<>();
        List<String> notesProblems = new ArrayList<>();
        for (Chapter c : chapters()) {
            List<Lesson> ls = lessons(c);
            String chapterTitle = chapterTitle(c);
            StringBuilder predict = new StringBuilder(mdHeader("Every COMMIT prompt of this chapter, without answers. Commit to an answer and a confidence (60, 75 or 90 %) before you run anything."));
            StringBuilder answers = new StringBuilder(mdHeader("Answers to PREDICT.md. Read one only after you have committed to your own."));
            predict.append("# Predictions: ").append(c.nn).append(" · ").append(chapterTitle).append("\n\n");
            predict.append("Answers: `solutions/chapters/").append(c.dirName()).append("/PREDICT-ANSWERS.md`.\n");
            answers.append("# Prediction answers: ").append(c.nn).append(" · ").append(chapterTitle).append("\n");
            shortMap.put(c.nn, SITE_PATH + c.dirName() + "/");
            for (Lesson l : ls) {
                shortMap.put(l.id, SITE_PATH + c.dirName() + "/" + l.slug() + "/");
                List<Map<String, List<String>>> commits = blocks(l.body, "commit", rel(l.file));
                if (!commits.isEmpty()) {
                    predict.append("\n## ").append(l.id).append(" · ").append(l.title).append("\n");
                    answers.append("\n## ").append(l.id).append(" · ").append(l.title).append("\n");
                }
                for (Map<String, List<String>> b : commits) {
                    String cid = only(b, "id", l);
                    String kind = only(b, "kind", l);
                    String prompt = only(b, "prompt", l);
                    predict.append("\n**").append(l.id).append(" ").append(cid).append(".** ").append(prompt).append("\n\n");
                    answers.append("\n**").append(l.id).append(" ").append(cid).append(".** ").append(prompt).append("\n\n");
                    if (kind.equals("choice")) {
                        Map<String, String> feedback = new LinkedHashMap<>();
                        for (String f : b.getOrDefault("feedback", List.of())) {
                            String[] p = f.split("\\|", 2);
                            feedback.put(p[0].strip(), p.length > 1 ? p[1].strip() : "");
                        }
                        String correct = null;
                        for (String ch : b.getOrDefault("choice", List.of())) {
                            String[] p = ch.split("\\|");
                            if (p.length < 3) throw new Setup(rel(l.file) + ": choice needs `key | text | correct` or `| misc=tag`: " + ch);
                            String k = p[0].strip(), text = p[1].strip(), tag = p[2].strip();
                            predict.append("- ").append(k).append(") ").append(text).append("\n");
                            if (tag.equals("correct")) correct = k;
                            else if (!tag.startsWith("misc=")) throw new Setup(rel(l.file) + ": choice " + k + " must be `correct` or `misc=<tag>`");
                            else if (!feedback.containsKey(k)) throw new Setup(rel(l.file) + ": choice " + k + " of commit " + cid + " has no feedback line");
                            answers.append("- ").append(k).append(") ").append(text).append(tag.equals("correct") ? " **(correct)**" : "").append("\n");
                            if (feedback.containsKey(k)) answers.append("  - ").append(feedback.get(k)).append("\n");
                        }
                        if (correct == null) throw new Setup(rel(l.file) + ": commit " + cid + " has no correct choice");
                    } else if (kind.equals("number")) {
                        String ans = substitute(only(b, "answer", l), facts, rel(l.file));
                        predict.append("Answer with a number.\n");
                        answers.append("Answer: **").append(ans).append("**\n\n");
                        for (String band : b.getOrDefault("band", List.of())) {
                            String[] p = band.split("\\|");
                            if (p.length < 2) throw new Setup(rel(l.file) + ": band needs `name | feedback`: " + band);
                            String name = p[0].strip();
                            if (!name.equals("exact") && (p.length < 3 || !p[2].strip().startsWith("misc=")) && !name.equals("close") && !name.equals("other"))
                                throw new Setup(rel(l.file) + ": band " + name + " of commit " + cid + " needs `| misc=<tag>`");
                            answers.append("- ").append(name).append(": ").append(substitute(p[1].strip(), facts, rel(l.file))).append("\n");
                        }
                    } else throw new Setup(rel(l.file) + ": commit " + cid + " has unknown kind " + kind);
                    predict.append("\nYour answer: ________  Confidence: 60 / 75 / 90 %\n");
                }
                List<Map<String, List<String>>> cs = blocks(l.body, "card", rel(l.file));
                if (!cs.isEmpty()) cards.append("## ").append(l.id).append(" · ").append(l.title).append("\n\n");
                for (Map<String, List<String>> b : cs) {
                    cards.append("**").append(only(b, "id", l)).append("** ").append(only(b, "q", l)).append("\n\n");
                    cards.append("> ").append(only(b, "a", l)).append("\n\n");
                }
            }
            for (Path ex : listDir(c.dir.resolve("exercises"))) {
                String id = idForFolder(ex);
                if (id == null) continue;
                String lessonId = id.matches("\\d\\d-\\d\\d-ex\\d+") ? id.substring(0, 5) : null;
                Path readme = ex.resolve("README.md");
                if (Files.isRegularFile(readme)) {
                    Object fl = FrontMatter.read(readme, rel(readme)).values.get("lesson");
                    if (fl != null) lessonId = fl.toString();
                }
                Lesson owner = null;
                for (Lesson l : ls) if (l.id.equals(lessonId)) owner = l;
                shortMap.put(id, owner != null ? SITE_PATH + c.dirName() + "/" + owner.slug() + "/#" + id : SITE_PATH + c.dirName() + "/#" + id);
            }
            for (String extra : List.of("review", "gate")) if (Files.isDirectory(c.dir.resolve(extra)))
                shortMap.put(c.nn + "-" + extra, SITE_PATH + c.dirName() + "/#" + c.nn + "-" + extra);
            if (Files.isDirectory(c.dir.resolve("gate/twin"))) shortMap.put(c.nn + "-gate-twin", SITE_PATH + c.dirName() + "/#" + c.nn + "-gate-twin");
            for (Path ai : listDir(c.dir.resolve("ai"))) {
                String id = idForFolder(ai);
                if (id != null) shortMap.put(id, SITE_PATH + c.dirName() + "/#" + id);
            }
            files.put(rel(c.dir.resolve("PREDICT.md")), predict.toString());
            files.put("solutions/chapters/" + c.dirName() + "/PREDICT-ANSWERS.md", answers.toString());
            // NOTES.md templates: report missing or stale ones (they are learner-owned once written).
            Path notesFile = c.dir.resolve("NOTES.md");
            String tmpl = notesTemplate(c, ls);
            if (!Files.isRegularFile(notesFile)) notesProblems.add(rel(notesFile) + " is missing (./tla notes " + c.nn + ")");
            else if (!notesHasAnswers(readString(notesFile)) && !readString(notesFile).equals(tmpl))
                notesProblems.add(rel(notesFile) + " is a stale template (./tla notes " + c.nn + ")");
        }
        files.put("drills/CARDS.md", cards.toString());
        Map<String, Object> sm = new LinkedHashMap<>();
        sm.put("_comment", "Generated by ./tla gen. Short IDs to site paths; site/build.mjs turns this into _redirects.");
        sm.put("urls", shortMap);
        files.put("generated/short-urls.json", Json.write(sm, true) + "\n");

        int stale = 0;
        for (var e : files.entrySet()) {
            boolean tool = e.getKey().endsWith("@tool");
            String r = tool ? e.getKey().substring(0, e.getKey().length() - 5) : e.getKey();
            Path p = (tool ? toolRoot : courseRoot).resolve(r);
            boolean same = Files.isRegularFile(p) && readString(p).equals(e.getValue());
            if (checkOnly) {
                if (!same) { stale++; out.println(out.style(Style.BAD, "stale ") + r); }
            } else if (!same) {
                mkdirs(p.getParent());
                writeString(p, e.getValue());
                out.println("wrote " + r);
            }
        }
        for (String n : notesProblems) out.println(out.style(Style.WARN, "notes ") + n);
        if (checkOnly) {
            boolean ok = stale == 0 && notesProblems.isEmpty();
            out.println(ok ? out.style(Style.OK, "generated files are fresh (" + files.size() + " files)")
                    : out.style(Style.BAD, stale + " stale generated files, " + notesProblems.size() + " NOTES problems: run ./tla gen"));
            return ok ? 0 : 1;
        }
        out.println(out.style(Style.OK, "gen: " + files.size() + " files up to date"));
        return 0;
    }

    static String mdHeader(String what) {
        return "<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->\n<!-- GENERATED by ./tla gen. Do not edit. -->\n\n" + what + "\n\n";
    }

    String chapterTitle(Chapter c) {
        Path readme = c.dir.resolve("README.md");
        if (Files.isRegularFile(readme)) {
            Object t = FrontMatter.read(readme, rel(readme)).values.get("title");
            if (t != null) return t.toString();
        }
        return c.slug;
    }

    static String only(Map<String, List<String>> b, String key, Lesson l) {
        List<String> v = b.get(key);
        if (v == null || v.size() != 1) throw new Setup(l.file.getFileName() + " (" + l.id + "): a block needs exactly one `" + key + ":` line");
        return v.get(0);
    }

    /** Fenced data blocks (```commit, ```card) as key -> values. */
    static List<Map<String, List<String>>> blocks(String body, String lang, String where) {
        List<Map<String, List<String>>> list = new ArrayList<>();
        List<String> lines = splitLines(body);
        for (int i = 0; i < lines.size(); i++) {
            if (!lines.get(i).strip().equals("```" + lang)) continue;
            Map<String, List<String>> b = new LinkedHashMap<>();
            int j = i + 1;
            for (; j < lines.size() && !lines.get(j).strip().equals("```"); j++) {
                String l = lines.get(j);
                if (l.isBlank()) continue;
                Matcher m = Pattern.compile("^([a-z]+):\\s?(.*)$").matcher(l);
                if (!m.matches()) throw new Setup(where + ":" + (j + 1) + ": not a `key: value` line in a " + lang + " block");
                // Two or more spaces then `#` start a note, as in the site parser; `x # y` in text survives.
                b.computeIfAbsent(m.group(1), k -> new ArrayList<>()).add(m.group(2).replaceFirst("\\s{2,}#.*$", "").strip());
            }
            if (j >= lines.size()) throw new Setup(where + ":" + (i + 1) + ": unclosed " + lang + " block");
            list.add(b);
            i = j;
        }
        return list;
    }

    Map<String, Object> loadFacts() {
        Path f = courseRoot.resolve("generated/facts.json");
        if (!Files.isRegularFile(f)) return new TreeMap<>();
        Map<String, Object> doc = castMap(Json.parse(readString(f)));
        return doc.containsKey("facts") ? castMap(doc.get("facts")) : new TreeMap<>();
    }

    /** `{{fact <key> <field>}}`; an unknown key or field is an error. */
    static String substitute(String text, Map<String, Object> facts, String where) {
        Matcher m = Pattern.compile("\\{\\{fact\\s+(\\S+)\\s+(\\S+)\\s*\\}\\}").matcher(text);
        StringBuilder b = new StringBuilder();
        while (m.find()) {
            Object f = facts.get(m.group(1));
            if (!(f instanceof Map<?, ?> fm)) throw new Setup(where + ": unknown fact key " + m.group(1) + " (run ./tla facts)");
            if (!DIFFED.contains(m.group(2))) throw new Setup(where + ": unknown fact field " + m.group(2));
            m.appendReplacement(b, Matcher.quoteReplacement(String.valueOf(fm.get(m.group(2)))));
        }
        m.appendTail(b);
        return b.toString();
    }

    // ----- notes -----

    String notesTemplate(Chapter c, List<Lesson> ls) {
        StringBuilder b = new StringBuilder("<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->\n");
        b.append("<!-- Your notes for chapter ").append(c.nn).append(". Written once by ./tla notes ").append(c.nn)
                .append("; from now on this file is yours. Check your answers against HINTS.md (self-graded). -->\n");
        for (Lesson l : ls) {
            b.append("\n## ").append(l.id).append(" · ").append(l.title).append("\n");
            b.append("**What I built, and why it is correct:**\n\n");
            b.append("**Which assumption, if false, breaks it:**\n\n");
            b.append("**What TLC did not check here:**\n\n");
            b.append("**(Optional) A system at my job with the same shape:**\n");
        }
        return b.toString();
    }

    static boolean notesHasAnswers(String text) {
        for (String l : splitLines(text)) {
            String t = l.strip();
            if (t.isEmpty() || t.startsWith("<!--") || t.startsWith("## ") || (t.startsWith("**") && t.endsWith("**"))) continue;
            return true;
        }
        return false;
    }

    int notes(List<String> a) {
        if (a.isEmpty() || !a.get(0).matches("\\d\\d")) { out.err("usage: ./tla notes NN"); return 2; }
        Chapter c = chapter(a.get(0));
        List<Lesson> ls = lessons(c);
        Path f = c.dir.resolve("NOTES.md");
        String tmpl = notesTemplate(c, ls);
        if (Files.isRegularFile(f)) {
            String cur = readString(f);
            if (notesHasAnswers(cur)) {
                out.println(rel(f) + " already has your answers; it was not touched.");
                return 1;
            }
            if (cur.equals(tmpl)) { out.println(rel(f) + " is up to date."); return 0; }
        }
        writeString(f, tmpl);
        out.println("wrote " + rel(f) + " (" + ls.size() + " lessons). It is yours now: write in it as you go.");
        return 0;
    }

    // ----- labs (Tier A, AUTHORING §7.11) -----

    int labs(boolean checkOnly) {
        jar();
        Map<String, Object> variants = new TreeMap<>();
        Path vf = courseRoot.resolve("labs/variants.json");
        if (Files.isRegularFile(vf)) {
            Map<String, Object> doc = castMap(Json.parse(readString(vf)));
            variants = doc.containsKey("variants") ? castMap(doc.get("variants")) : doc;
        }
        List<Path> cfgs = new ArrayList<>();
        for (Path cfg : contentCfgs(false)) if (new Cfg(cfg, rel(cfg)).one("lab") != null) cfgs.add(cfg);
        for (Path cfg : contentCfgs(true)) if (new Cfg(cfg, rel(cfg)).one("lab") != null) cfgs.add(cfg);
        out.println(out.style(Style.HEAD, (checkOnly ? "labs --check: " : "labs: ") + cfgs.size() + " cfgs with @lab"));
        Path labgen = courseRoot.resolve("site/lib/labgen.mjs");
        if (!Files.isRegularFile(labgen)) labgen = toolRoot.resolve("site/lib/labgen.mjs");
        boolean haveLabgen = Files.isRegularFile(labgen);
        if (!haveLabgen) out.println(out.style(Style.WARN, "site/lib/labgen.mjs not found: writing raw dumps only"));
        int problems = 0, stale = 0;
        List<Object> manifest = new ArrayList<>();
        for (Path cfg : cfgs) {
            Cfg c = new Cfg(cfg, rel(cfg));
            String key = factKey(cfg), lab = c.one("lab");
            List<Map<String, Object>> vs = new ArrayList<>();
            Object v = variants.get(key);
            if (v instanceof List<?> l) for (Object o : l) vs.add(castMap(o));
            if (vs.isEmpty()) vs.add(new LinkedHashMap<>(Map.of("id", "base")));
            for (Map<String, Object> variant : vs) {
                String vid = String.valueOf(variant.get("id"));
                Target t = targetFor(cfg, null);
                String s = "labs__" + slug(key) + "__" + slug(vid);
                Path work = stage(s, t.layers);
                stageTraceLog(c, t.layers, work);
                String cfgName = cfg.getFileName().toString();
                if (variant.get("cfg") != null) cfgName = String.valueOf(variant.get("cfg"));
                if (variant.get("constants") != null) {
                    Cfg vc = new Cfg(work.resolve(cfgName), rel(cfg) + " variant " + vid);
                    List<String> extra = new ArrayList<>();
                    StringBuilder cs = new StringBuilder("CONSTANTS");
                    castMap(variant.get("constants")).forEach((k, val) -> cs.append("\n    ").append(k).append(" = ").append(val));
                    extra.add(cs.toString());
                    writeString(work.resolve("LabVariant.cfg"), vc.render(Set.of("CONSTANT", "CONSTANTS"), extra));
                    cfgName = "LabVariant.cfg";
                }
                Path raw = outDir.resolve("labs").resolve(lab).resolve(slug(key)).resolve(vid);
                recreateDir(raw);
                TlcOpts o = new TlcOpts();
                o.dumpDot = raw.resolve("states.dot");
                o.timeout = c.timeout();
                Run run = tlc(work, moduleOfCfg(cfg), cfgName, s, o);
                writeString(raw.resolve("tlc.log"), run.log);
                Path dot = Files.isRegularFile(raw.resolve("states.dot")) ? raw.resolve("states.dot") : raw.resolve("states.dot.dot");
                if (run.rawTraceJson != null) copyFile(run.rawTraceJson, raw.resolve("trace.json"));
                String label = key + " (" + vid + ")";
                if (!Files.isRegularFile(dot)) { problems++; out.println(out.style(Style.BAD, "FAIL  ") + label + ": TLC wrote no dot dump: " + run.describe()); continue; }
                if (run.distinct > LAB_STATE_BUDGET) { problems++; out.println(out.style(Style.BAD, "FAIL  ") + label + ": " + run.distinct + " states is over the lab budget of " + LAB_STATE_BUDGET); continue; }
                String verdict = switch (run.kind) {
                    case "violation" -> "invariant:" + run.name + ":false";
                    case "property" -> "property:" + run.name + ":false";
                    case "deadlock" -> "deadlock::false";
                    case "pass" -> "pass::true";
                    default -> null;
                };
                Map<String, Object> entry = new LinkedHashMap<>();
                entry.put("lab", lab); entry.put("key", key); entry.put("variant", vid); entry.put("jar", jarShort());
                entry.put("dot", rel(dot)); entry.put("trace", run.rawTraceJson == null ? null : rel(raw.resolve("trace.json")));
                entry.put("verdict", verdict); entry.put("distinct", run.distinct);
                manifest.add(entry);
                if (!haveLabgen) { out.println("raw   " + label + " -> " + rel(raw)); continue; }
                String outName = vid.equals("base") ? key + ".json" : key + "." + vid + ".json";
                Path committed = courseRoot.resolve("labs/data").resolve(lab).resolve(outName);
                Path dest = checkOnly ? raw.resolve("lab.json") : committed;
                List<String> cmd = new ArrayList<>(List.of("node", labgen.toString(), "--lab", lab, "--key", key, "--variant", vid,
                        "--jar", jarShort(), "--dot", dot.toString(), "--out", dest.toString()));
                if (run.rawTraceJson != null) cmd.addAll(List.of("--trace", raw.resolve("trace.json").toString()));
                if (verdict != null) cmd.addAll(List.of("--verdict", verdict));
                ProcResult pr = exec(cmd, courseRoot, 120);
                if (pr.exit != 0) { problems++; out.println(out.style(Style.BAD, "FAIL  ") + label + ": " + pr.output.strip()); continue; }
                if (checkOnly) {
                    boolean same = Files.isRegularFile(committed) && readString(committed).equals(readString(dest));
                    if (!same) { stale++; out.println(out.style(Style.BAD, "stale ") + rel(committed)); }
                    else out.println(out.style(Style.OK, "ok    ") + rel(committed));
                } else out.println("wrote " + rel(committed) + "  " + pr.output.strip());
            }
        }
        mkdirs(outDir.resolve("labs"));
        writeString(outDir.resolve("labs/manifest.json"), Json.write(manifest, true) + "\n");
        boolean ok = problems == 0 && stale == 0;
        out.println(ok ? out.style(Style.OK, "labs: " + manifest.size() + " model variants" + (checkOnly ? " fresh" : " done"))
                : out.style(Style.BAD, "labs: " + problems + " failed, " + stale + " stale"));
        return ok ? 0 : 1;
    }

    // ----- progress, next, url, my-system -----

    void recordProgress(CheckResult r) { recordProgress(List.of(r)); }

    /**
     * One progress entry per item, for the cfgs of that item checked together: "not-met" if any
     * cfg failed, else "starter" if any is in its starter state, else "met". (Recording each cfg
     * on its own let the last cfg of a partly fixed item decide the item's verdict.)
     */
    void recordProgress(List<CheckResult> group) {
        if (group.isEmpty() || group.get(0).target.id == null) return;
        String verdict = group.stream().anyMatch(x -> x.exit != 0) ? "not-met"
                : group.stream().anyMatch(x -> x.starter) ? "starter" : "met";
        CheckResult r = group.get(0);
        Path f = outDir.resolve("progress.json");
        List<Object> list = new ArrayList<>();
        if (Files.isRegularFile(f)) {
            try { list.addAll((List<?>) Json.parse(readString(f))); } catch (RuntimeException ignored) { }
        }
        Map<String, Object> e = new LinkedHashMap<>();
        e.put("id", r.target.id);
        e.put("verdict", verdict);
        e.put("at", Instant.now().truncatedTo(ChronoUnit.SECONDS).toString());
        list.add(e);
        mkdirs(outDir);
        writeString(f, Json.write(list, true) + "\n");
    }

    int progress() {
        Path f = outDir.resolve("progress.json");
        Map<String, Map<String, Object>> latest = new TreeMap<>();
        if (Files.isRegularFile(f))
            for (Object o : (List<?>) Json.parse(readString(f))) {
                Map<String, Object> e = castMap(o);
                latest.put(String.valueOf(e.get("id")), e);
            }
        Map<String, Object> doc = new LinkedHashMap<>();
        doc.put("v", 1L);
        doc.put("jar", jarShort());
        doc.put("results", new ArrayList<Object>(latest.values()));
        out.println(Json.write(doc, false));
        return 0;
    }

    int next() {
        List<Lesson> all = allLessons();
        if (all.isEmpty()) { out.println("no lessons found yet under " + rel(courseRoot.resolve("chapters"))); return 0; }
        Path f = outDir.resolve("progress.json");
        int best = -1;
        if (Files.isRegularFile(f)) {
            for (Object o : (List<?>) Json.parse(readString(f))) {
                Map<String, Object> e = castMap(o);
                if (!"met".equals(e.get("verdict"))) continue;
                String id = String.valueOf(e.get("id"));
                if (id.length() < 5) continue;
                String lid = id.substring(0, 5);
                for (int i = 0; i < all.size(); i++) if (all.get(i).id.equals(lid)) best = Math.max(best, i);
            }
        }
        int idx = Math.min(best + 1, all.size() - 1);
        Lesson l = all.get(idx);
        if (best == all.size() - 1) out.println("You have met a goal in the last lesson. Next: a capstone (capstones/).");
        out.println(l.id + " · " + l.title);
        out.println("  " + rel(l.file));
        out.println("  " + shortUrl(l.id));
        return 0;
    }

    int url(List<String> a) {
        if (a.isEmpty()) { out.err("usage: ./tla url <ID|path> [--open]"); return 2; }
        String arg = a.get(0), id = null;
        Path p = cwd().resolve(arg).normalize();
        if (Files.exists(p)) {
            String r = rel(p);
            Matcher m = Pattern.compile("^chapters/(\\d\\d)-[^/]+/lessons/(\\d\\d)-").matcher(r);
            if (m.find()) id = m.group(1) + "-" + m.group(2);
            else id = idForFolder(Files.isDirectory(p) ? p : p.getParent());
            if (id == null) {
                Matcher c = Pattern.compile("^chapters/(\\d\\d)-([^/]+)").matcher(r);
                if (c.find()) { out.println(SITE + c.group(1) + "-" + c.group(2) + "/"); return 0; }
                out.println(SITE);
                return 0;
            }
        } else id = arg;
        String u = shortUrl(id);
        out.println(u);
        if (a.contains("--open")) openBrowser(u);
        return 0;
    }

    static void openBrowser(String u) {
        String os = System.getProperty("os.name").toLowerCase(Locale.ROOT);
        List<String> cmd = os.contains("win") ? List.of("rundll32", "url.dll,FileProtocolHandler", u)
                : os.contains("mac") ? List.of("open", u) : List.of("xdg-open", u);
        try { new ProcessBuilder(cmd).start(); } catch (IOException ignored) { }
    }

    int mySystem(List<String> a) {
        if (a.isEmpty() || !a.get(0).equals("init")) { out.err("usage: ./tla my-system init"); return 2; }
        Path src = courseRoot.resolve("my-system-template"), dst = courseRoot.resolve("my-system");
        if (!Files.isDirectory(src)) throw new Setup("no my-system-template/ folder");
        if (Files.exists(dst)) { out.println("my-system/ already exists; nothing copied."); return 1; }
        copyTree(src, dst);
        out.println("copied my-system-template/ to my-system/ (gitignored).");
        out.println("Keep this work in a PRIVATE repository created with \"Use this template\", never in a public fork.");
        return 0;
    }

    // ----- doctor -----

    int doctor() {
        boolean ready = true;
        Runtime.Version v = Runtime.version();
        String vendor = System.getProperty("java.vendor", "");
        if (v.feature() >= 21) out.println(out.style(Style.OK, "ok   ") + "java " + v + " (" + vendor + ")");
        else { ready = false; out.println(out.style(Style.BAD, "FAIL ") + "java " + v + ": Java 21 or newer is required (scripts/get-tools.sh --jdk fetches a pinned one)"); }
        String want = lock().get("tla2tools.sha256");
        Path jar = jarPath();
        if (!Files.isRegularFile(jar)) {
            ready = false;
            out.println(out.style(Style.BAD, "FAIL ") + "no jar at " + rel(jar) + ": run scripts/get-tools.sh (or scripts/get-tools.ps1)");
        } else {
            String got = sha256(jar);
            if (got.equalsIgnoreCase(want)) out.println(out.style(Style.OK, "ok   ") + "tla2tools.jar SHA-256 " + got.substring(0, 16) + "... matches tools.lock");
            else { ready = false; out.println(out.style(Style.BAD, "FAIL ") + "tla2tools.jar SHA-256 " + got + " does not match tools.lock (" + want + ")"); }
        }
        if (ready) {
            out.println("     pinned build: " + lock().get("tla2tools.version") + " (the SHA-256 is what counts, not this string)");
            // A real run, so "Ready." means TLC works here.
            Path dir = outDir.resolve("doctor");
            recreateDir(dir);
            writeString(dir.resolve("DoctorCheck.tla"), "---- MODULE DoctorCheck ----\nEXTENDS Naturals\nVARIABLE x\nInit == x = 0\n"
                    + "Up == x < 2 /\\ x' = x + 1\nNext == Up\nSpec == Init /\\ [][Next]_x\nSmall == x < 3\n====\n");
            writeString(dir.resolve("DoctorCheck.cfg"), "SPECIFICATION Spec\nINVARIANT Small\nCHECK_DEADLOCK FALSE\n");
            Run run = tlc(dir, "DoctorCheck", "DoctorCheck.cfg", "doctor", new TlcOpts());
            if (run.kind.equals("pass")) out.println(out.style(Style.OK, "ok   ") + "TLC ran a tiny model: no violation found in " + run.distinct + " distinct states");
            else { ready = false; out.println(out.style(Style.BAD, "FAIL ") + "TLC smoke run: " + run.describe() + " (see " + rel(outDir.resolve("doctor.log")) + ")"); saveLog("doctor", run.log); }
        }
        Path esc = Paths.get(System.getProperty("user.home"), ".tlaplus", "esc.txt");
        String escLine = Files.isRegularFile(esc) ? readLines(esc).stream().findFirst().orElse("").strip() : null;
        if ("NO_STATISTICS".equals(escLine)) out.println(out.style(Style.OK, "ok   ") + "telemetry: ~/.tlaplus/esc.txt says NO_STATISTICS (opted out)");
        else {
            out.println(out.style(Style.WARN, "note ") + "telemetry: " + (escLine == null ? "~/.tlaplus/esc.txt is missing" : "~/.tlaplus/esc.txt does not opt out")
                    + ". TLC's statistics collector may then look up an opt-in record on the network.");
            out.println("     To opt out: mkdir -p ~/.tlaplus && echo NO_STATISTICS > ~/.tlaplus/esc.txt   (START.md explains this)");
        }
        boolean javac = Files.isRegularFile(Paths.get(javaBin()).resolveSibling("javac")) || Files.isRegularFile(Paths.get(javaBin()).resolveSibling("javac.exe"));
        out.println(out.style(Style.DIM, "info ") + "javac " + (javac ? "found: the shim caches the compiled engine in .tools/engine/" : "not found: the engine runs from source (slower start)"));
        out.println(out.style(Style.DIM, "info ") + "editor: the official TLA+ extension for VS Code (tlaplus.vscode-ide) gives syntax and navigation; verdicts come from ./tla");
        if (ready) { out.println(out.style(Style.OK, "Ready.")); return 0; }
        out.println(out.style(Style.BAD, "Not ready: fix the FAIL lines above."));
        return 2;
    }

    static String option(List<String> a, String name) {
        int i = a.indexOf(name);
        return i >= 0 && i + 1 < a.size() ? a.get(i + 1) : null;
    }

    // =====================================================================
    // 9. Small parts: module text, mutants, TLA+ values, JSON, front matter
    // =====================================================================

    /** Just enough structure of a TLA+ module: top-level definitions, variables, constants, junction lists. */
    static final class ModuleText {
        record Def(String name, List<String> params, int start, int end) {}   // lines [start, end)
        record Item(int line, int col, int endLine, boolean onDefLine) {}      // a junction list item

        final String name;
        final List<String> lines;
        final List<Def> defs = new ArrayList<>();
        static final Pattern DEF = Pattern.compile("^([A-Za-z_][A-Za-z0-9_]*)\\s*(?:\\(([^)]*)\\))?\\s*==(?!=)");

        ModuleText(String name, List<String> lines) {
            this.name = name;
            this.lines = lines;
            boolean inBlock = false;
            int open = -1;
            String openName = null;
            List<String> openParams = null;
            for (int i = 0; i <= lines.size(); i++) {
                String l = i < lines.size() ? lines.get(i) : "====";
                if (inBlock) { if (l.contains("*)")) inBlock = false; continue; }
                boolean top = !l.isEmpty() && !Character.isWhitespace(l.charAt(0));
                if (!top) continue;
                if (open >= 0) { defs.add(new Def(openName, openParams, open, i)); open = -1; }
                if (l.startsWith("(*") && !l.contains("*)")) { inBlock = true; continue; }
                Matcher m = DEF.matcher(l);
                if (m.find()) {
                    open = i;
                    openName = m.group(1);
                    openParams = m.group(2) == null ? List.of() : Arrays.stream(m.group(2).split(",")).map(String::strip).filter(s -> !s.isEmpty()).toList();
                }
            }
        }

        Def def(String n) {
            for (Def d : defs) if (d.name.equals(n)) return d;
            return null;
        }

        String text(Def d) { return String.join("\n", lines.subList(d.start, d.end)); }

        List<String> declared(String... keywords) {
            List<String> names = new ArrayList<>();
            String body = Cfg.stripComments(String.join("\n", lines));
            List<String> ls = splitLines(body);
            for (int i = 0; i < ls.size(); i++) {
                String l = ls.get(i);
                String kw = null;
                for (String k : keywords) if (l.matches("^" + k + "\\b.*")) kw = k;
                if (kw == null) continue;
                StringBuilder b = new StringBuilder(l.substring(kw.length()));
                int j = i + 1;
                while (j < ls.size() && (ls.get(j).isEmpty() || Character.isWhitespace(ls.get(j).charAt(0)))) b.append(' ').append(ls.get(j++));
                for (String n : b.toString().split(",")) {
                    String t = n.strip();
                    if (!t.isEmpty()) names.add(t.replaceAll("\\s+", ""));
                }
            }
            return names;
        }

        List<String> variables() { return declared("VARIABLES", "VARIABLE"); }
        List<String> constants() { return declared("CONSTANTS", "CONSTANT"); }

        /** Does a definition's body contain a prime or UNCHANGED (is it an action)? */
        boolean isAction(Def d) {
            String t = Cfg.stripComments(text(d));
            int eq = t.indexOf("==");
            String body = eq >= 0 ? t.substring(eq + 2) : t;
            if (body.contains("'") || body.contains("UNCHANGED")) return true;
            Matcher id = Pattern.compile("[A-Za-z_][A-Za-z0-9_]*").matcher(body);
            while (id.find()) {
                Def o = def(id.group());
                if (o != null && o != d && !o.name.equals(d.name) && o.start < d.start && directAction(o)) return true;
            }
            return false;
        }

        /** The actions `name` is built from, transitively: for a PlusCal process, its labels. */
        Set<String> subActions(String name) {
            Set<String> seen = new LinkedHashSet<>();
            java.util.ArrayDeque<Def> todo = new java.util.ArrayDeque<>();
            Def d0 = def(name);
            if (d0 != null) todo.add(d0);
            while (!todo.isEmpty()) {
                Def d = todo.poll();
                String t = Cfg.stripComments(text(d));
                int eq = t.indexOf("==");
                Matcher id = Pattern.compile("[A-Za-z_][A-Za-z0-9_]*").matcher(eq >= 0 ? t.substring(eq + 2) : t);
                while (id.find()) {
                    Def o = def(id.group());
                    if (o != null && !o.name.equals(name) && !o.name.equals("Next") && isAction(o) && seen.add(o.name)) todo.add(o);
                }
            }
            return seen;
        }

        boolean directAction(Def d) {
            String t = Cfg.stripComments(text(d));
            int eq = t.indexOf("==");
            String body = eq >= 0 ? t.substring(eq + 2) : t;
            return body.contains("'") || body.contains("UNCHANGED");
        }

        /** Items of the first junction list (`/\` or `\/`) in a definition. */
        List<Item> items(Def d, String bullet) {
            List<Item> items = new ArrayList<>();
            int listLine = -1, col = -1;
            for (int i = d.start; i < d.end && listLine < 0; i++) {
                String l = lines.get(i);
                int from = 0;
                if (i == d.start) { int eq = l.indexOf("=="); from = eq < 0 ? 0 : eq + 2; }
                int at = indexOutsideStrings(l, bullet, from);
                if (at < 0) continue;
                String code = stripLineComment(l);
                if (at >= code.length()) continue;
                listLine = i;
                col = at;
            }
            if (listLine < 0) return items;
            // A Next written `Next == A` with `\/ B` lines below: the def-line expression is item 1.
            if (bullet.equals("\\/") && listLine > d.start) {
                String l = lines.get(d.start);
                String after = stripLineComment(l.substring(l.indexOf("==") + 2)).strip();
                if (after.matches("[A-Za-z_][A-Za-z0-9_]*(\\(.*\\))?")) items.add(new Item(d.start, l.indexOf("==") + 2, d.start + 1, true));
            }
            int itemStart = listLine;
            for (int i = listLine + 1; i <= d.end; i++) {
                boolean end = i == d.end;
                String l = end ? "" : lines.get(i);
                int first = firstNonSpace(l);
                boolean blank = first < 0 || l.strip().startsWith("\\*");
                if (!end && blank) continue;
                if (!end && first == col && l.startsWith(bullet, first)) {
                    items.add(new Item(itemStart, itemStart == listLine ? col : firstNonSpace(lines.get(itemStart)), i, false));
                    itemStart = i;
                    continue;
                }
                if (end || first <= col) {
                    items.add(new Item(itemStart, itemStart == listLine ? col : firstNonSpace(lines.get(itemStart)), lastContent(itemStart, i), false));
                    break;
                }
            }
            return items;
        }

        int lastContent(int from, int to) {
            int last = from;
            for (int i = from; i < to; i++) if (firstNonSpace(lines.get(i)) >= 0) last = i;
            return last + 1;
        }

        String itemText(Item it) {
            StringBuilder b = new StringBuilder();
            for (int i = it.line; i < it.endLine; i++) {
                String l = lines.get(i);
                b.append(i == it.line ? l.substring(Math.min(l.length(), it.col)) : l).append('\n');
            }
            return b.toString();
        }

        /** Names of the actions that are disjuncts of Next. */
        List<String> actionNames() {
            Def next = def("Next");
            List<String> names = new ArrayList<>();
            if (next == null) return names;
            List<Item> its = items(next, "\\/");
            List<String> texts = new ArrayList<>();
            if (its.isEmpty()) {
                String t = text(next);
                texts.add(t.substring(t.indexOf("==") + 2));
            } else for (Item it : its) texts.add(itemText(it));
            for (String t : texts) {
                Matcher id = Pattern.compile("[A-Za-z_][A-Za-z0-9_]*").matcher(Cfg.stripComments(t));
                while (id.find()) {
                    Def d = def(id.group());
                    if (d != null && !d.name.equals("Next") && isAction(d)) { if (!names.contains(d.name)) names.add(d.name); break; }
                }
            }
            return names;
        }

        static int firstNonSpace(String l) {
            for (int i = 0; i < l.length(); i++) if (!Character.isWhitespace(l.charAt(i))) return i;
            return -1;
        }

        static String stripLineComment(String l) {
            int at = indexOutsideStrings(l, "\\*", 0);
            return at < 0 ? l : l.substring(0, at);
        }

        static int indexOutsideStrings(String l, String needle, int from) {
            boolean in = false;
            for (int i = 0; i < l.length(); i++) {
                char c = l.charAt(i);
                if (in) { if (c == '\\') i++; else if (c == '"') in = false; continue; }
                if (c == '"') { in = true; continue; }
                if (l.startsWith("\\*", i) && !needle.equals("\\*")) return -1;
                if (i >= from && l.startsWith(needle, i)) return i;
            }
            return -1;
        }
    }

    /** A systematic mutant (AUTHORING §8.4). `index` is stable for a given module text. */
    record Mutant(int index, int op, String action, String description, String text) {}

    static final class Mutants {
        /**
         * Candidates in a deterministic order: generated per operator in the fixed order 1..6,
         * then interleaved round-robin across operators so the first twelve are varied.
         */
        static List<Mutant> candidates(ModuleText m) {
            List<List<String[]>> perOp = new ArrayList<>();   // each: {action, description, text}
            for (int i = 0; i < 6; i++) perOp.add(new ArrayList<>());
            List<String> actions = m.actionNames();
            List<ModuleText.Def> targets = new ArrayList<>();
            ModuleText.Def init = m.def("Init");
            if (init != null) targets.add(init);
            for (String a : actions) { ModuleText.Def d = m.def(a); if (d != null) targets.add(d); }
            List<String> vars = m.variables();
            for (ModuleText.Def d : targets) {
                List<ModuleText.Item> conj = m.items(d, "/\\");
                // 1. drop one conjunct (replace it by TRUE); 2. a guard conjunct replaced by TRUE.
                if (conj.size() >= 2) {
                    for (int k = 0; k < conj.size(); k++) {
                        boolean guard = d != init && isGuard(m, m.itemText(conj.get(k)));
                        int op = guard ? 1 : 0;
                        String desc = guard ? "guard " + (k + 1) + " replaced by TRUE" : "conjunct " + (k + 1) + " dropped";
                        perOp.get(op).add(new String[] {d.name(), desc, replaceItem(m, conj.get(k), "TRUE")});
                    }
                }
                // 3. flip < and <=, > and >=.
                for (int i = d.start(); i < d.end(); i++) {
                    String l = m.lines.get(i);
                    for (int[] cmp : comparisons(l)) {
                        String from = l.substring(cmp[0], cmp[1]);
                        String to = switch (from) { case "<" -> "<="; case "<=", "=<", "\\leq" -> "<"; case ">" -> ">="; default -> ">"; };
                        String nl = l.substring(0, cmp[0]) + to + l.substring(cmp[1]);
                        perOp.get(2).add(new String[] {d.name(), "`" + from + "` -> `" + to + "` (line " + (i + 1) + ")", withLine(m, i, nl)});
                    }
                }
                // 5. remove one variable from an UNCHANGED tuple and add x' = x for a different variable.
                for (int i = d.start(); i < d.end(); i++) {
                    String l = m.lines.get(i);
                    Matcher u = Pattern.compile("UNCHANGED\\s*<<([^>]*)>>").matcher(l);
                    while (u.find()) {
                        List<String> tuple = Arrays.stream(u.group(1).split(",")).map(String::strip).filter(s -> !s.isEmpty()).toList();
                        if (!vars.containsAll(tuple)) continue;
                        String other = null;
                        for (String v : vars) if (!tuple.contains(v)) { other = v; break; }
                        if (other == null) continue;
                        for (String drop : tuple) {
                            List<String> rest = new ArrayList<>(tuple);
                            rest.remove(drop);
                            String repl = "UNCHANGED <<" + String.join(", ", rest) + ">> /\\ " + other + "' = " + other;
                            String nl = l.substring(0, u.start()) + repl + l.substring(u.end());
                            perOp.get(4).add(new String[] {d.name(), "frame: " + drop + " left out of UNCHANGED, " + other + "' = " + other + " added", withLine(m, i, nl)});
                        }
                    }
                }
                // 6. an integer literal in Init or in a guard, changed by +1 and -1.
                List<int[]> ranges = new ArrayList<>();
                if (d == init) ranges.add(new int[] {d.start(), d.end()});
                else for (ModuleText.Item it : conj) if (isGuard(m, m.itemText(it))) ranges.add(new int[] {it.line(), it.endLine()});
                for (int[] r : ranges) {
                    for (int i = r[0]; i < r[1]; i++) {
                        String l = m.lines.get(i);
                        String code = ModuleText.stripLineComment(l);
                        Matcher n = Pattern.compile("(?<![A-Za-z0-9_.\"])\\d+(?![A-Za-z0-9_.])").matcher(code);
                        while (n.find()) {
                            if (i == d.start() && n.start() < l.indexOf("==")) continue;
                            long v = Long.parseLong(n.group());
                            for (long nv : new long[] {v + 1, v - 1}) {
                                if (nv < 0) continue;
                                String nl = l.substring(0, n.start()) + nv + l.substring(n.end());
                                perOp.get(5).add(new String[] {d.name(), "literal " + v + " -> " + nv + " (line " + (i + 1) + ")", withLine(m, i, nl)});
                            }
                        }
                    }
                }
            }
            // 4. drop one disjunct of Next (replace it by FALSE).
            ModuleText.Def next = m.def("Next");
            if (next != null) {
                List<ModuleText.Item> dis = m.items(next, "\\/");
                if (dis.size() >= 2) for (int k = 0; k < dis.size(); k++) {
                    String t = m.itemText(dis.get(k));
                    String act = "Next";
                    for (String a : actions) if (Pattern.compile("\\b" + Pattern.quote(a) + "\\b").matcher(t).find()) { act = a; break; }
                    perOp.get(3).add(new String[] {act, "disjunct " + (k + 1) + " of Next dropped", replaceItem(m, dis.get(k), "FALSE")});
                }
            }
            String original = String.join("\n", m.lines);
            List<Mutant> list = new ArrayList<>();
            Set<String> seen = new HashSet<>();
            seen.add(original);
            int max = perOp.stream().mapToInt(List::size).max().orElse(0);
            int idx = 0;
            for (int r = 0; r < max; r++)
                for (int op = 0; op < 6; op++) {
                    if (r >= perOp.get(op).size()) continue;
                    String[] c = perOp.get(op).get(r);
                    if (!seen.add(c[2])) continue;
                    list.add(new Mutant(++idx, op + 1, c[0], c[1], c[2] + "\n"));
                }
            return list;
        }

        static boolean isGuard(ModuleText m, String itemText) {
            String t = Cfg.stripComments(itemText);
            if (t.contains("'") || t.contains("UNCHANGED")) return false;
            Matcher id = Pattern.compile("[A-Za-z_][A-Za-z0-9_]*").matcher(t);
            while (id.find()) {
                ModuleText.Def d = m.def(id.group());
                if (d != null && m.directAction(d)) return false;
            }
            return true;
        }

        static String replaceItem(ModuleText m, ModuleText.Item it, String with) {
            List<String> ls = new ArrayList<>(m.lines);
            String first = ls.get(it.line());
            String head;
            if (it.onDefLine()) head = first.substring(0, it.col()) + " " + with;
            else head = first.substring(0, it.col() + 2) + " " + with;
            ls.set(it.line(), head);
            for (int i = it.endLine() - 1; i > it.line(); i--) ls.remove(i);
            return String.join("\n", ls);
        }

        static String withLine(ModuleText m, int i, String newLine) {
            List<String> ls = new ArrayList<>(m.lines);
            ls.set(i, newLine);
            return String.join("\n", ls);
        }

        /** Positions of <, <=, =<, >, >= (and \leq, \geq) outside strings and comments, skipping <<, >>, <=>, ->, etc. */
        static List<int[]> comparisons(String l) {
            List<int[]> res = new ArrayList<>();
            String code = ModuleText.stripLineComment(l);
            boolean in = false;
            for (int i = 0; i < code.length(); i++) {
                char c = code.charAt(i);
                if (in) { if (c == '\\') i++; else if (c == '"') in = false; continue; }
                if (c == '"') { in = true; continue; }
                if (code.startsWith("\\leq", i) || code.startsWith("\\geq", i)) { res.add(new int[] {i, i + 4}); i += 3; continue; }
                String[] skip = {"<=>", "<<", ">>", "<-", "->", "|->", "=>", "<>", ":>", "[]", "~>", "-+->"};
                boolean skipped = false;
                for (String s : skip) if (code.startsWith(s, i)) { i += s.length() - 1; skipped = true; break; }
                if (skipped) continue;
                if (code.startsWith("<=", i) || code.startsWith("=<", i) || code.startsWith(">=", i)) { res.add(new int[] {i, i + 2}); i++; continue; }
                if (c == '<' || c == '>') res.add(new int[] {i, i + 1});
            }
            return res;
        }
    }

    /** TLC's printed values, encoded as the JSON of AUTHORING §7.11. */
    static final class TlaValue {
        private final String s;
        private int i;
        private TlaValue(String s) { this.s = s; }

        static Object encode(String text) {
            try {
                TlaValue p = new TlaValue(text);
                Object v = p.value();
                p.ws();
                if (p.i != p.s.length()) throw new IllegalArgumentException("trailing text");
                return v;
            } catch (RuntimeException e) {
                Map<String, Object> raw = new LinkedHashMap<>();
                raw.put("raw", compact(text));
                return raw;
            }
        }

        void ws() { while (i < s.length() && Character.isWhitespace(s.charAt(i))) i++; }
        boolean at(String t) { ws(); return s.startsWith(t, i); }
        void eat(String t) { if (!at(t)) throw new IllegalArgumentException("expected " + t + " at " + i); i += t.length(); }

        Object value() {
            ws();
            if (i >= s.length()) throw new IllegalArgumentException("end of value");
            if (at("<<")) {
                eat("<<");
                List<Object> items = list(">>");
                return Map.of("seq", items);
            }
            if (at("{")) {
                eat("{");
                return Map.of("set", list("}"));
            }
            if (at("[")) {
                eat("[");
                Map<String, Object> rec = new LinkedHashMap<>();
                if (at("]")) { eat("]"); return Map.of("rec", rec); }
                while (true) {
                    ws();
                    String f = ident();
                    eat("|->");
                    rec.put(f, value());
                    if (at(",")) { eat(","); continue; }
                    eat("]");
                    return Map.of("rec", rec);
                }
            }
            if (at("(")) {
                eat("(");
                Object first = value();
                if (at(":>")) {
                    List<Object> pairs = new ArrayList<>();
                    eat(":>");
                    pairs.add(List.of(first, value()));
                    while (at("@@")) {
                        eat("@@");
                        Object k = value();
                        eat(":>");
                        pairs.add(List.of(k, value()));
                    }
                    eat(")");
                    return Map.of("fn", pairs);
                }
                eat(")");
                return first;
            }
            char c = s.charAt(i);
            if (c == '"') return string();
            if (Character.isDigit(c) || (c == '-' && i + 1 < s.length() && Character.isDigit(s.charAt(i + 1)))) {
                long a = number();
                if (at("..")) {
                    eat("..");
                    long b = number();
                    if (b - a > 10000) throw new IllegalArgumentException("interval too large");
                    List<Object> items = new ArrayList<>();
                    for (long k = a; k <= b; k++) items.add(k);
                    return Map.of("set", items);
                }
                return a;
            }
            String id = ident();
            if (id.equals("TRUE")) return Boolean.TRUE;
            if (id.equals("FALSE")) return Boolean.FALSE;
            return Map.of("mv", id);
        }

        List<Object> list(String close) {
            List<Object> items = new ArrayList<>();
            if (at(close)) { eat(close); return items; }
            while (true) {
                items.add(value());
                if (at(",")) { eat(","); continue; }
                eat(close);
                return items;
            }
        }

        String ident() {
            ws();
            int st = i;
            while (i < s.length() && (Character.isLetterOrDigit(s.charAt(i)) || s.charAt(i) == '_')) i++;
            if (st == i) throw new IllegalArgumentException("expected a name at " + i);
            return s.substring(st, i);
        }

        long number() {
            ws();
            int st = i;
            if (s.charAt(i) == '-') i++;
            while (i < s.length() && Character.isDigit(s.charAt(i))) i++;
            return Long.parseLong(s.substring(st, i));
        }

        String string() {
            StringBuilder b = new StringBuilder();
            i++;
            while (i < s.length()) {
                char c = s.charAt(i++);
                if (c == '"') return b.toString();
                if (c == '\\' && i < s.length()) {
                    char e = s.charAt(i++);
                    b.append(switch (e) { case 'n' -> '\n'; case 't' -> '\t'; case 'r' -> '\r'; case 'f' -> '\f'; default -> e; });
                } else b.append(c);
            }
            throw new IllegalArgumentException("unterminated string");
        }
    }

    /** A small JSON reader and writer: Map, List, String, Long, Double, Boolean, null. */
    static final class Json {
        private final String s;
        private int i;
        private Json(String s) { this.s = s; }

        static Object parse(String text) {
            Json j = new Json(text);
            Object v = j.value();
            j.ws();
            if (j.i != j.s.length()) throw new Setup("JSON: trailing text at " + j.i);
            return v;
        }

        void ws() { while (i < s.length() && Character.isWhitespace(s.charAt(i))) i++; }

        Object value() {
            ws();
            if (i >= s.length()) throw new Setup("JSON: unexpected end");
            char c = s.charAt(i);
            switch (c) {
                case '{' -> {
                    i++;
                    Map<String, Object> m = new LinkedHashMap<>();
                    ws();
                    if (s.charAt(i) == '}') { i++; return m; }
                    while (true) {
                        ws();
                        String k = str();
                        ws();
                        expect(':');
                        m.put(k, value());
                        ws();
                        if (s.charAt(i) == ',') { i++; continue; }
                        expect('}');
                        return m;
                    }
                }
                case '[' -> {
                    i++;
                    List<Object> l = new ArrayList<>();
                    ws();
                    if (s.charAt(i) == ']') { i++; return l; }
                    while (true) {
                        l.add(value());
                        ws();
                        if (s.charAt(i) == ',') { i++; continue; }
                        expect(']');
                        return l;
                    }
                }
                case '"' -> { return str(); }
                case 't' -> { lit("true"); return Boolean.TRUE; }
                case 'f' -> { lit("false"); return Boolean.FALSE; }
                case 'n' -> { lit("null"); return null; }
                default -> {
                    int st = i;
                    while (i < s.length() && "+-0123456789.eE".indexOf(s.charAt(i)) >= 0) i++;
                    String n = s.substring(st, i);
                    if (n.isEmpty()) throw new Setup("JSON: unexpected '" + c + "' at " + st);
                    if (n.contains(".") || n.contains("e") || n.contains("E")) return Double.parseDouble(n);
                    return Long.parseLong(n);
                }
            }
        }

        void expect(char c) {
            if (i >= s.length() || s.charAt(i) != c) throw new Setup("JSON: expected '" + c + "' at " + i);
            i++;
        }

        void lit(String w) {
            if (!s.startsWith(w, i)) throw new Setup("JSON: expected " + w + " at " + i);
            i += w.length();
        }

        String str() {
            expect('"');
            StringBuilder b = new StringBuilder();
            while (true) {
                char c = s.charAt(i++);
                if (c == '"') return b.toString();
                if (c == '\\') {
                    char e = s.charAt(i++);
                    switch (e) {
                        case 'n' -> b.append('\n');
                        case 't' -> b.append('\t');
                        case 'r' -> b.append('\r');
                        case 'b' -> b.append('\b');
                        case 'f' -> b.append('\f');
                        case 'u' -> { b.append((char) Integer.parseInt(s.substring(i, i + 4), 16)); i += 4; }
                        default -> b.append(e);
                    }
                } else b.append(c);
            }
        }

        static String write(Object o, boolean pretty) {
            StringBuilder b = new StringBuilder();
            write(b, o, pretty, 0);
            return b.toString();
        }

        static void write(StringBuilder b, Object o, boolean pretty, int depth) {
            if (o == null) b.append("null");
            else if (o instanceof String str) quote(b, str);
            else if (o instanceof Boolean || o instanceof Long || o instanceof Integer) b.append(o);
            else if (o instanceof Double d) b.append(d == Math.rint(d) && !Double.isInfinite(d) ? String.format(Locale.ROOT, "%.1f", d) : d.toString());
            else if (o instanceof Map<?, ?> m) {
                if (m.isEmpty()) { b.append("{}"); return; }
                boolean flat = !pretty || (depth > 0 && isFlat(m.values()));
                b.append('{');
                int k = 0;
                for (var e : m.entrySet()) {
                    if (k++ > 0) b.append(flat ? ", " : ",");
                    if (!flat) nl(b, depth + 1);
                    quote(b, String.valueOf(e.getKey()));
                    b.append(": ");
                    write(b, e.getValue(), pretty, depth + 1);
                }
                if (!flat) nl(b, depth);
                b.append('}');
            } else if (o instanceof List<?> l) {
                if (l.isEmpty()) { b.append("[]"); return; }
                boolean flat = !pretty || isFlat(l);
                b.append('[');
                int k = 0;
                for (Object v : l) {
                    if (k++ > 0) b.append(flat ? ", " : ",");
                    if (!flat) nl(b, depth + 1);
                    write(b, v, pretty, depth + 1);
                }
                if (!flat) nl(b, depth);
                b.append(']');
            } else quote(b, o.toString());
        }

        static boolean isFlat(java.util.Collection<?> vs) {
            for (Object v : vs) if (v instanceof Map<?, ?> m && !m.isEmpty() || v instanceof List<?> l && !l.isEmpty()) return false;
            return vs.size() <= 12;
        }

        static void nl(StringBuilder b, int depth) { b.append('\n'); b.append("  ".repeat(depth)); }

        static void quote(StringBuilder b, String s) {
            b.append('"');
            for (char c : s.toCharArray()) {
                switch (c) {
                    case '"' -> b.append("\\\"");
                    case '\\' -> b.append("\\\\");
                    case '\n' -> b.append("\\n");
                    case '\r' -> b.append("\\r");
                    case '\t' -> b.append("\\t");
                    default -> { if (c < 0x20) b.append(String.format("\\u%04x", (int) c)); else b.append(c); }
                }
            }
            b.append('"');
        }
    }

    /** The restricted front matter of AUTHORING §7.3: `key: value`, value a string, an integer or [a, b]. */
    static final class FrontMatter {
        final Map<String, Object> values = new LinkedHashMap<>();
        String body = "";

        static FrontMatter read(Path file, String where) {
            FrontMatter fm = new FrontMatter();
            List<String> lines = readLines(file);
            if (lines.isEmpty() || !lines.get(0).equals("---")) { fm.body = String.join("\n", lines); return fm; }
            int i = 1;
            for (; i < lines.size() && !lines.get(i).equals("---"); i++) {
                String l = lines.get(i);
                if (l.isBlank()) continue;
                Matcher m = Pattern.compile("^([a-z_]+): ?(.*)$").matcher(l);
                if (!m.matches()) throw new Setup(where + ":" + (i + 1) + ": front matter allows only `key: value` lines");
                // A trailing ` # note` is dropped, as the site parser does (DECISIONS.md, site builder item 4).
                String k = m.group(1), v = m.group(2).replaceFirst("\\s+#.*$", "").strip();
                if (fm.values.containsKey(k)) throw new Setup(where + ":" + (i + 1) + ": duplicate key " + k);
                if (v.startsWith("#")) throw new Setup(where + ":" + (i + 1) + ": empty value for " + k);
                if (v.startsWith("&") || v.startsWith("*") || v.startsWith("|") || v.startsWith(">") || v.startsWith("{"))
                    throw new Setup(where + ":" + (i + 1) + ": anchors, blocks and maps are not allowed in front matter");
                if (v.startsWith("[")) {
                    if (!v.endsWith("]")) throw new Setup(where + ":" + (i + 1) + ": a flow list must close on the same line");
                    String inner = v.substring(1, v.length() - 1).strip();
                    List<String> items = inner.isEmpty() ? List.of() : Arrays.stream(inner.split(",")).map(String::strip).toList();
                    for (String it : items) if (it.isEmpty() || it.contains("[") || it.contains("]"))
                        throw new Setup(where + ":" + (i + 1) + ": a flow list holds plain items only");
                    fm.values.put(k, items);
                } else if (v.matches("-?\\d+")) fm.values.put(k, Long.parseLong(v));
                else if (v.isEmpty()) throw new Setup(where + ":" + (i + 1) + ": empty value for " + k);
                else fm.values.put(k, v);
            }
            if (i >= lines.size()) throw new Setup(where + ": front matter is not closed with ---");
            fm.body = String.join("\n", lines.subList(i + 1, lines.size()));
            return fm;
        }
    }

    /** Terminal output. Colour only on a terminal, never with NO_COLOR set. */
    static final class Out {
        final boolean color;
        Out(boolean noColor) {
            color = !noColor && System.getenv("NO_COLOR") == null && System.console() != null && !"dumb".equals(System.getenv("TERM"));
        }
        String style(Style s, String text) {
            if (!color) return text;
            String code = switch (s) { case OK -> "32"; case BAD -> "31"; case WARN -> "33"; case DIM -> "2"; case HEAD -> "1"; default -> null; };
            return code == null ? text : "\u001b[" + code + "m" + text + "\u001b[0m";
        }
        synchronized void println(String s) { System.out.println(s); }
        void warn(String s) { System.err.println("note: " + s); }
        void err(String s) { System.err.println(s); }
    }

    // ----- file helpers -----

    static List<Path> listDir(Path dir) {
        if (!Files.isDirectory(dir)) return List.of();
        List<Path> list = new ArrayList<>();
        try (DirectoryStream<Path> ds = Files.newDirectoryStream(dir)) {
            for (Path p : ds) list.add(p);
        } catch (IOException e) { throw new UncheckedIOException(e); }
        list.sort(java.util.Comparator.comparing(p -> p.getFileName().toString()));
        return list;
    }

    static String readString(Path p) {
        try { return Files.readString(p, StandardCharsets.UTF_8).replace("\r\n", "\n"); }
        catch (IOException e) { throw new Setup("cannot read " + p + ": " + e.getMessage()); }
    }

    static List<String> readLines(Path p) { return splitLines(readString(p)); }

    static List<String> splitLines(String s) {
        List<String> l = new ArrayList<>(Arrays.asList(s.replace("\r\n", "\n").split("\n", -1)));
        if (!l.isEmpty() && l.get(l.size() - 1).isEmpty()) l.remove(l.size() - 1);
        return l;
    }

    static void writeString(Path p, String s) {
        try { Files.writeString(p, s, StandardCharsets.UTF_8); }
        catch (IOException e) { throw new Setup("cannot write " + p + ": " + e.getMessage()); }
    }

    static void copyFile(Path a, Path b) {
        try { Files.copy(a, b, StandardCopyOption.REPLACE_EXISTING); }
        catch (IOException e) { throw new Setup("cannot copy " + a + ": " + e.getMessage()); }
    }

    static void copyTree(Path src, Path dst) {
        try (Stream<Path> s = Files.walk(src)) {
            for (Path p : s.toList()) {
                Path t = dst.resolve(src.relativize(p).toString());
                if (Files.isDirectory(p)) Files.createDirectories(t);
                else Files.copy(p, t, StandardCopyOption.REPLACE_EXISTING);
            }
        } catch (IOException e) { throw new Setup("cannot copy " + src + ": " + e.getMessage()); }
    }

    static void mkdirs(Path p) {
        try { Files.createDirectories(p); } catch (IOException e) { throw new Setup("cannot create " + p + ": " + e.getMessage()); }
    }

    static void deleteTree(Path p) {
        if (!Files.exists(p)) return;
        try {
            Files.walkFileTree(p, new SimpleFileVisitor<>() {
                @Override public FileVisitResult visitFile(Path f, BasicFileAttributes a) throws IOException { Files.delete(f); return FileVisitResult.CONTINUE; }
                @Override public FileVisitResult postVisitDirectory(Path d, IOException e) throws IOException { Files.delete(d); return FileVisitResult.CONTINUE; }
            });
        } catch (IOException e) { throw new Setup("cannot delete " + p + ": " + e.getMessage()); }
    }

    static void recreateDir(Path p) { deleteTree(p); mkdirs(p); }

    static String sha256(Path p) {
        try (InputStream in = Files.newInputStream(p)) {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] buf = new byte[1 << 16];
            int n;
            while ((n = in.read(buf)) > 0) md.update(buf, 0, n);
            return hex(md.digest());
        } catch (Exception e) { throw new Setup("cannot hash " + p + ": " + e.getMessage()); }
    }

    static String sha256Text(String s) {
        try { return hex(MessageDigest.getInstance("SHA-256").digest(s.getBytes(StandardCharsets.UTF_8))); }
        catch (Exception e) { throw new IllegalStateException(e); }
    }

    static String hex(byte[] d) {
        StringBuilder b = new StringBuilder();
        for (byte x : d) b.append(String.format("%02x", x));
        return b.toString();
    }

    static String firstLine(String s) {
        if (s == null) return "";
        for (String l : s.split("\n")) if (!l.isBlank()) return l.strip();
        return "";
    }

    static String clip(String s, int n) { return s.length() <= n ? s : s.substring(0, n - 3) + "..."; }

    static String group(String s, String regex) {
        Matcher m = Pattern.compile(regex).matcher(s);
        return m.find() ? m.group(1) : null;
    }

    static long num(String s) { return Long.parseLong(s.replace(",", "")); }

    @SuppressWarnings("unchecked")
    static Map<String, Object> castMap(Object o) {
        if (!(o instanceof Map<?, ?>)) throw new Setup("expected a JSON object");
        return (Map<String, Object>) o;
    }

    // =====================================================================
    // 10. selftest: the engine checking itself against scripts/selftest/
    // =====================================================================

    /**
     * Runs every command against the fixture course in scripts/selftest/ and asserts the
     * outcomes. CI runs it; builders run it after touching this file.
     */
    int selftest() {
        Path fixture = toolRoot.resolve("scripts/selftest");
        if (!Files.isDirectory(fixture)) throw new Setup("no scripts/selftest/ fixture course");
        List<String> failures = new ArrayList<>();
        int[] count = {0};
        java.util.function.BiConsumer<String, Boolean> expect = (name, ok) -> {
            count[0]++;
            System.out.println((ok ? out.style(Style.OK, "ok   ") : out.style(Style.BAD, "FAIL ")) + name);
            if (!ok) failures.add(name);
        };

        // Pure parts first: values, GAP scanning, the overlay rule, front matter, normalisation.
        expect.accept("value parser: functions, records, sets, sequences, model values",
                Json.write(TlaValue.encode("(p1 :> [a |-> {1, 2}, b |-> <<\"x\", TRUE>>] @@ p2 :> 1..2)"), false).equals(
                        "{\"fn\": [[{\"mv\": \"p1\"}, {\"rec\": {\"a\": {\"set\": [1, 2]}, \"b\": {\"seq\": [\"x\", true]}}}], [{\"mv\": \"p2\"}, {\"set\": [1, 2]}]]}"));
        expect.accept("value parser: falls back to raw text", TlaValue.encode("{x \\in S : x > 1}") instanceof Map<?, ?> m && m.containsKey("raw"));
        List<String> gapLines = List.of("A ==", "\\* >>> GAP g1 (warm-up): say it", "    /\\ TRUE  \\* GAP", "\\* <<< GAP g1");
        expect.accept("GAP scanner: one unfinished region", scanGaps("t", gapLines).size() == 1 && scanGaps("t", gapLines).get(0).unfinished());
        boolean nestedRejected;
        try { scanGaps("t", List.of("\\* >>> GAP g1 (core): a", "\\* >>> GAP g2 (core): b", "\\* <<< GAP g2", "\\* <<< GAP g1")); nestedRejected = false; }
        catch (Setup e) { nestedRejected = true; }
        expect.accept("GAP scanner: rejects nested regions", nestedRejected);
        String st = "x\n\\* >>> GAP g1 (core): c\n  /\\ TRUE \\* GAP\n\\* <<< GAP g1\ny\n";
        expect.accept("overlay rule: a clean solution passes", overlayProblems("s", st, "x\n\\* >>> GAP g1 (core): c\n  /\\ a > 1\n  /\\ b\n\\* <<< GAP g1\ny\n").isEmpty());
        expect.accept("overlay rule: an edit outside the region fails", !overlayProblems("s", st, "x2\n\\* >>> GAP g1 (core): c\n  /\\ a\n\\* <<< GAP g1\ny\n").isEmpty());
        expect.accept("overlay rule: a left-over GAP marker fails", !overlayProblems("s", st, st).isEmpty());
        String cst = "\\* @expect: pass\n\\* @goal: violation X\nSPECIFICATION Spec\n\\* >>> GAP g1 (core): c\n\\* GAP\n\\* <<< GAP g1\n";
        expect.accept("overlay rule: a cfg header may differ", overlayProblems("s.cfg", cst, "\\* @expect: violation X\nSPECIFICATION Spec\n\\* >>> GAP g1 (core): c\nINVARIANT X\n\\* <<< GAP g1\n").isEmpty());
        expect.accept("overlay rule: a cfg body may not differ", !overlayProblems("s.cfg", cst, "\\* @expect: violation X\nINIT Init\n\\* >>> GAP g1 (core): c\nINVARIANT X\n\\* <<< GAP g1\n").isEmpty());
        {
            // A PlusCal process is a disjunction of its labels, and TLC's coverage names the labels.
            ModuleText pc = new ModuleText("P", List.of("---- MODULE P ----", "VARIABLE x", "A == x' = 1", "B == x' = 2",
                    "proc == A \\/ B", "Other == x' = 3", "Next == proc \\/ Other", "===="));
            Run cov = new Run();
            cov.coverage.put("A", new long[] {0, 0});
            cov.coverage.put("B", new long[] {1, 2});
            cov.coverage.put("Other", new long[] {0, 0});
            expect.accept("gate coverage: a process fires when one of its labels fires", fired(cov, "proc", pc));
            expect.accept("gate coverage: an action TLC reports with no step did not fire", !fired(cov, "Other", pc));
            expect.accept("gate coverage: sub-actions of a process", pc.subActions("proc").equals(Set.of("A", "B")));
            Run temporal = new Run();
            temporal.kind = "error";
            temporal.message = "The invariant Safety is not a state predicate (one with no primes or temporal operators).";
            expect.accept("gate Safety: TLC's refusal of a temporal invariant is recognised", notAStatePredicate(temporal, "Safety"));
        }
        expect.accept("normaliser: paths, pids, times", normalise("Parsing file " + courseRoot + "/x/A.tla [pid: 42] at 2026-01-02 03:04:05 /tmp/tlc-123/N.tla")
                .equals("Parsing file x/A.tla [pid] at <time> <tmp>/N.tla"));
        expect.accept("normaliser: a child JVM's private temp folder", normalise("Parsing file /tmp/tla-4711/tlc-123/Naturals.tla")
                .equals("Parsing file <tmp>/Naturals.tla"));
        {
            // AGENTS.md and AUTHORING §12.6 name every kind of untrusted folder the course has.
            String agents = Files.isRegularFile(toolRoot.resolve("AGENTS.md")) ? readString(toolRoot.resolve("AGENTS.md")) : "";
            String authoring = Files.isRegularFile(toolRoot.resolve("AUTHORING.md")) ? readString(toolRoot.resolve("AUTHORING.md")) : "";
            List<String> missing = new ArrayList<>();
            for (String[] k : List.of(new String[] {"chapters", "ai"}, new String[] {"chapters", "review"},
                    new String[] {"checkpoints", "review"}, new String[] {"capstones", "impl"})) {
                boolean exists = listDir(toolRoot.resolve(k[0])).stream().anyMatch(d -> Files.isDirectory(d.resolve(k[1])));
                String glob = k[0] + "/*/" + k[1] + "/";
                if (exists && (!agents.contains("`" + glob + "`") || !authoring.contains("`" + glob + "`"))) missing.add(glob);
            }
            expect.accept("AGENTS.md and AUTHORING §12.6 name every untrusted folder kind" + (missing.isEmpty() ? "" : " (missing: " + String.join(", ", missing) + ")"),
                    missing.isEmpty());
        }
        expect.accept("exec: only a JVM gets a private temp folder", isJava(List.of("/opt/jdk/bin/java", "-version")) && isJava(List.of("C:\\jdk\\bin\\java.exe")) && !isJava(List.of("node", "x.mjs")));
        {
            // The revisit lines of a failed gate come from the first step that failed, not a later one.
            GateReport gr = new GateReport();
            gr.step(2, "own cfg", true, "");
            gr.step(6, "properties", false, "");
            gr.lesson(6, "04-03");
            gr.step(3, "hidden props", false, "");
            gr.lesson(3, "02-03");
            gr.step(8, "trace replays", false, "");
            gr.lesson(8, "14-02");
            expect.accept("gate remediation: only the lessons of the first failing step", gr.firstFailed == 3 && gr.remediation().equals(Set.of("02-03")));
            // A failed step that names no lesson (step 2 on a buggy spec, step 7) does not hide the
            // lessons of the next failed step that names one.
            GateReport quiet = new GateReport();
            quiet.step(2, "own cfg", false, "");
            quiet.step(8, "trace replays", false, "");
            quiet.lesson(8, "14-02");
            expect.accept("gate remediation: a first failing step with no lesson falls through to the next", quiet.firstFailed == 2 && quiet.remediation().equals(Set.of("14-02")));
            GateReport both = new GateReport();
            both.step(2, "own cfg", false, "");
            both.step(3, "hidden props", false, "");
            both.lesson(3, "02-03");
            both.step(6, "properties", false, "");
            both.lesson(6, "04-03");
            expect.accept("gate remediation: steps 2 and 3 fail, step 3's lesson only", both.firstFailed == 2 && both.remediation().equals(Set.of("02-03")));
            GateReport none = new GateReport();
            none.step(2, "own cfg", false, "");
            none.step(7, "refinement", false, "");
            expect.accept("gate remediation: none when no failed step names a lesson", none.remediation().isEmpty());
            expect.accept("subscript text: names the variables and lesson 04-03",
                    subscriptGapText(List.of("elapsed", "lap")).contains("does not have elapsed and lap as components") && subscriptGapText(List.of("lap")).contains("(lesson 04-03)"));
        }

        // Then every command, each in a child engine process. Besides the pristine fixture (F) there
        // are four copies under .tla-out/selftest/: the learner solved everything (S), solved it but
        // left a GAP marker (M), wrote a vacuous Safety for the gate (V), or wrote that vacuous
        // Safety and a gate Spec whose box leaves `passed` out of its subscript (N).
        Path copies = outDir.resolve("selftest");
        recreateDir(copies);
        Map<String, Path> roots = new LinkedHashMap<>();
        roots.put("F", fixture);
        for (String k : List.of("S", "M", "V", "N")) {
            Path c = copies.resolve(k);
            copyTree(fixture, c);
            deleteTree(c.resolve(".tla-out"));
            Path sol = c.resolve("solutions/chapters/90-selftest");
            for (String f : List.of("gate/Turnstile.tla", "gate/TurnstileProps.tla", "gate/Turnstile.cfg"))
                copyFile(sol.resolve(f), c.resolve("chapters/90-selftest").resolve(f));
            Path ex = c.resolve("chapters/90-selftest/exercises/01-ex1-bounded-counter/Counter.tla");
            String solved = readString(sol.resolve("exercises/01-ex1-bounded-counter/Counter.tla"));
            writeString(ex, k.equals("M") ? solved.replace("    /\\ count < Max\n", "    /\\ count < Max  \\* GAP\n") : solved);
            if (k.equals("V") || k.equals("N")) {
                Path props = c.resolve("chapters/90-selftest/gate/TurnstileProps.tla");
                writeString(props, readString(props).replace("Safety == passed <= paid", "Safety == passed <= Limit"));
            }
            if (k.equals("N")) {
                Path spec = c.resolve("chapters/90-selftest/gate/Turnstile.tla");
                String box = "Spec == Init /\\ [][Next]_vars\n", t = readString(spec);
                expect.accept("fixture: the Turnstile reference boxes Next with every variable", t.contains(box));
                writeString(spec, t.replace(box, "Spec == Init /\\ [][Next]_paid\n"));
            }
            roots.put(k, c);
        }
        // Copies of real course items, for the engine behaviour that needs a review, an AI item or
        // a capstone: R0 is chapter 09's review as shipped; R has its lock order fixed and nothing
        // else, plus AI item 03-ai1 as shipped; J is the job-queue capstone as shipped, JS solved,
        // JX solved with the reference expecting another verdict on one agent log, JW solved with
        // a Safety that leaves out the delivery bound, JR solved with a refinement mapping that
        // never counts a run, JI solved with a mapping that counts one run too many from the
        // start (it breaks Ref's Init) and without JobQueueProps.cfg, so that step 2 does not see
        // the mapping and step 7 is the first step with a counterexample. Skipped when the course
        // content is absent.
        Path review09 = toolRoot.resolve("chapters/09-eventually/review"), ai03 = toolRoot.resolve("chapters/03-meet-tlc/ai/1-type-only-safety");
        boolean haveCourse = Files.isDirectory(review09) && Files.isDirectory(ai03);
        if (haveCourse) {
            for (String k : List.of("R0", "R")) {
                Path c = copies.resolve(k);
                copyTree(review09, c.resolve("chapters/09-eventually/review"));
                copyTree(ai03, c.resolve("chapters/03-meet-tlc/ai/1-type-only-safety"));
                roots.put(k, c);
            }
            Path backup = roots.get("R").resolve("chapters/09-eventually/review/Backup.tla");
            String lockOrder = "FirstOf(j) == IF j = \"db\" THEN \"disk\" ELSE \"net\"\nSecondOf(j) == IF j = \"db\" THEN \"net\" ELSE \"disk\"\n";
            String b = readString(backup);
            expect.accept("fixture: chapter 09's review still has the lock order the R copy fixes", b.contains(lockOrder));
            writeString(backup, b.replace(lockOrder, "FirstOf(j) == \"disk\"\nSecondOf(j) == \"net\"\n"));
        } else System.out.println("skip review and AI-item cases (chapters/09-eventually/review or 03-ai1 not in this course)");
        String cap = "job-queue-with-leases";
        boolean haveCapstone = Files.isRegularFile(toolRoot.resolve("solutions/capstones/" + cap + "/spec/Hidden.tla"));
        if (haveCapstone) {
            for (String k : List.of("J", "JS", "JX", "JW", "JR", "JI")) {
                Path c = copies.resolve(k);
                for (String sub : List.of("spec", "impl")) copyTree(toolRoot.resolve("capstones/" + cap + "/" + sub), c.resolve("capstones/" + cap + "/" + sub));
                copyTree(toolRoot.resolve("solutions/capstones/" + cap), c.resolve("solutions/capstones/" + cap));
                if (!k.equals("J")) solveLike(c.resolve("capstones/" + cap + "/spec"), toolRoot.resolve("solutions/capstones/" + cap + "/spec"));
                roots.put(k, c);
            }
            Path agent26 = roots.get("JX").resolve("solutions/capstones/" + cap + "/spec/MCJobQueueTrace.agent26.cfg");
            String a26 = readString(agent26);
            Path props = roots.get("JW").resolve("capstones/" + cap + "/spec/JobQueueProps.tla");
            String pr = readString(props), bound = "        /\\ receives[j] <= MaxReceives\n";
            expect.accept("fixture: the job-queue reference rejects agent seed 26 and its Safety bounds deliveries",
                    a26.contains("@expect: trace-rejected at=6") && pr.contains(bound));
            writeString(agent26, a26.replace("@expect: trace-rejected at=6", "@expect: trace-accepted"));
            writeString(props, pr.replace(bound, ""));
            Path mapping = roots.get("JR").resolve("capstones/" + cap + "/spec/JobQueueProps.tla");
            String mp = readString(mapping), runsMap = "           runs <- runs\n";
            expect.accept("fixture: the job-queue reference maps runs to runs", mp.contains(runsMap));
            writeString(mapping, mp.replace(runsMap, "           runs <- [j \\in Jobs |-> 0]\n"));
            Path mappingInit = roots.get("JI").resolve("capstones/" + cap + "/spec/JobQueueProps.tla");
            writeString(mappingInit, readString(mappingInit).replace(runsMap, "           runs <- [j \\in Jobs |-> runs[j] + 1]\n"));
            Path propsCfg = mappingInit.resolveSibling("JobQueueProps.cfg");
            expect.accept("fixture: the job-queue capstone checks the mapping in JobQueueProps.cfg", Files.isRegularFile(propsCfg));
            deleteTree(propsCfg);
        } else System.out.println("skip capstone cases (no solutions/capstones/" + cap + "/spec/Hidden.tla)");
        // {root, expected exit, text the output must contain (or "!text" it must not contain; or ""), command...}
        List<String[]> runs = new ArrayList<>(List.of(
                new String[] {"F", "0", "Ready.", "doctor"},
                new String[] {"F", "0", "expected outcome met: pass", "check", "chapters/90-selftest/specs/Counter.cfg"},
                new String[] {"F", "0", "expected outcome met: violation NeverMax", "check", "chapters/90-selftest/specs/Counter.broken.cfg"},
                new String[] {"F", "0", "then stuttering forever", "check", "chapters/90-selftest/specs/Counter.live.cfg"},
                new String[] {"F", "0", "PlusCal translated (translation up to date)", "check", "chapters/90-selftest/specs/Tick.cfg"},
                new String[] {"F", "0", "starter state: expected outcome met (violation InBounds)", "check", "90-01-ex1"},
                new String[] {"F", "0", "2 of 2 checks met", "check", "90-01"},
                new String[] {"F", "0", "witness AtMax reached", "check", "solutions/chapters/90-selftest/exercises/01-ex1-bounded-counter/Counter.cfg"},
                new String[] {"F", "1", "expected outcome not met: expected pass, got violation Small", "check", "scratch/Wrong.cfg"},
                new String[] {"F", "0", "Up    x: 2 -> 3", "trace"},
                new String[] {"F", "0", "trace-theater.json", "trace", "--json"},
                new String[] {"F", "0", "killed by InBounds", "mutate", "chapters/90-selftest/specs/Counter.tla"},
                new String[] {"F", "0", "witness AtMax reached", "ai-check", "chapters/90-selftest/specs/Counter.tla"},
                new String[] {"F", "1", "GAP placeholders still open", "check", "--gate", "90"},
                new String[] {"F", "1", "skipped: write your properties in TurnstileProps.tla first", "check", "--gate", "90"},
                new String[] {"F", "1", "gate not passed", "check", "--gate", "90", "--twin"},
                new String[] {"S", "0", "gate passed", "check", "--gate", "90"},
                new String[] {"F", "2", "no mastery drill D1 under drills/mastery/", "check", "--drill", "1"},
                new String[] {"S", "0", "goal met: pass", "check", "90-01-ex1"},
                new String[] {"M", "1", "g1 still has its GAP marker", "check", "90-01-ex1"},
                new String[] {"V", "1", "Mutant 1: Checks passed against Limit", "check", "--gate", "90"},
                // A box that leaves a variable out of its subscript fails step 3 and points at 04-03;
                // step 6 fails too (the vacuous Safety), but its lesson is not the one to start with.
                new String[] {"N", "1", "3 hidden props   FAIL subscript of Spec leaves out passed", "check", "--gate", "90"},
                new String[] {"N", "1", "Mutant 1: Checks passed against Limit", "check", "--gate", "90"},
                new String[] {"N", "1", "start with step 3: a later failure may only be a consequence of it\nrevisit 04-03: ", "check", "--gate", "90"},
                new String[] {"N", "1", "!revisit 90-01", "check", "--gate", "90"},
                // `@subscript: all` on a plain cfg: TLC passes both specs; only the narrow box fails.
                new String[] {"F", "1", "expected outcome not met: TLC got pass, but the subscript of Spec leaves out y", "check", "scratch/Narrow.cfg"},
                new String[] {"F", "0", "expected outcome met: pass", "check", "scratch/Narrow.wide.cfg"},
                // With INIT and NEXT, TLC never reads a box, so `@subscript: all` cannot be met.
                new String[] {"F", "1", "expected outcome not met: TLC got pass, but @subscript: all checks the box of a SPECIFICATION, and this cfg uses INIT and NEXT", "check", "scratch/Narrow.initnext.cfg"},
                new String[] {"F", "0", "20 of 20 checks passed", "check", "--all"},
                // Folder mode skips a gate's Hidden.cfg, as --all does.
                new String[] {"F", "0", "3 of 3 checks met", "check", "solutions/chapters/90-selftest"},
                new String[] {"F", "0", "!Hidden.cfg", "check", "solutions/chapters/90-selftest"},
                new String[] {"F", "0", "facts are fresh", "facts", "--check"},
                new String[] {"F", "0", "generated files are fresh", "gen", "--check"},
                new String[] {"F", "0", "", "notes", "90"},
                new String[] {"S", "0", "90-01 · Counting up", "next"},
                new String[] {"F", "0", "{\"v\": 1", "progress"},
                new String[] {"F", "0", "https://indicogni.com/learn/tla-plus/x/90-01-ex1", "url", "90-01-ex1"},
                new String[] {"F", "0", "fresh", "labs", "--check"},
                new String[] {"S", "0", "copied my-system-template/", "my-system", "init"},
                new String[] {"F", "2", "", "validate"}));
        // Trace validation (AUTHORING §7.12) against scratch/validate/: an accepted log, the
        // depth-to-entry mapping for a rejection in the middle and at entry 1, the TraceLog module,
        // the same verdicts through `check` and @log, and the §7.12 lint refusing a folder.
        if (haveCourse) runs.addAll(List.of(
                new String[] {"R0", "0", "starter state: the flaw is still there (pass); the goal is: deadlock", "check", "09-review"},
                // A partial fix: once one cfg meets a goal that differs from its starter outcome,
                // a cfg still in its starter state is graded against its goal.
                new String[] {"R", "1", "goal not met: expected deadlock, got pass", "check", "09-review"},
                new String[] {"R", "0", "{\"id\": \"09-review\", \"verdict\": \"not-met\"", "progress"},
                // An AI item's starter line names neither the outcome nor the goal.
                new String[] {"R", "0", AI_STARTER, "check", "03-ai1"},
                new String[] {"R", "0", "!the goal is", "check", "03-ai1"}));
        if (haveCapstone) runs.addAll(List.of(
                new String[] {"J", "1", "GAP placeholders still open", "check", "--capstone", cap},
                new String[] {"J", "2", "capstone " + cap + " has no twin", "check", "--capstone", cap, "--twin"},
                new String[] {"J", "2", "no graded capstone 'essentials'", "check", "--capstone", "essentials"},
                new String[] {"JS", "0", "8 trace replays  ok", "check", "--capstone", cap},
                new String[] {"JS", "0", "{\"id\": \"capstone-" + cap + "\", \"verdict\": \"met\"", "progress"},
                new String[] {"JX", "1", "jobqueue_agent-seed26.ndjson: your TraceSpec gives trace-rejected at=6", "check", "--capstone", cap},
                new String[] {"JW", "1", "3 hidden props   FAIL hidden property", "check", "--capstone", cap},
                // A refinement step failure is named. JobQueueProps.cfg (step 2) checks the same
                // mapping and fails first, so `trace` shows step 2's counterexample, as the report says.
                new String[] {"JR", "1", "7 refinement     FAIL a step of your spec is not a step of Ref!Spec (its trace is in the raw log; ./tla trace shows step 2's)", "check", "--capstone", cap},
                new String[] {"JR", "1", "start with step 2: ", "check", "--capstone", cap},
                new String[] {"JR", "0", "!property RefSpec", "trace"},
                // A mapping that breaks Ref's Init is named too (TLC reports it by location, "violated
                // by the initial state"). Step 7 is the first failure with a counterexample, and that
                // is what `trace` shows, although step 8's replays run after it.
                new String[] {"JI", "1", "7 refinement     FAIL the initial state of your spec is not an initial state of Ref!Spec under your mapping (./tla trace shows it)", "check", "--capstone", cap},
                new String[] {"JI", "0", "capstone-" + cap + "  property RefSpec", "trace"}));
        String vlog = "scratch/validate/impl/fixtures/";
        runs.addAll(List.of(
                new String[] {"F", "0", "trace accepted: the spec matched all 3 entries", "validate", "--log", vlog + "tally-seed1.ndjson"},
                new String[] {"F", "1", "trace rejected: first divergence at entry 3 of 4", "validate", "--log", vlog + "broken-seed1.ndjson"},
                new String[] {"F", "1", "the spec followed entries 1 to 2; its state after entry 2:", "validate", "--log", vlog + "broken-seed1.ndjson"},
                new String[] {"F", "1", "trace rejected: first divergence at entry 1 of 1", "validate", "--log", vlog + "first-seed1.ndjson",
                        "--spec", "scratch/validate/TallyTrace.cfg"},
                new String[] {"F", "0", "    [op |-> \"add\", n |-> 4],", "validate", "--log", vlog + "broken-seed1.ndjson", "--emit"},
                new String[] {"F", "0", "expected outcome met: trace-accepted", "check", "scratch/validate/TallyTrace.cfg"},
                new String[] {"F", "0", "expected outcome met: trace-rejected at=3", "check", "scratch/validate/TallyTrace.broken.cfg"},
                new String[] {"F", "0", "expected outcome met: trace-rejected at=1", "check", "scratch/validate/TallyTrace.first.cfg"},
                new String[] {"F", "1", "expected trace-rejected at=2, got trace-rejected at=3", "check", "scratch/validate/TallyTrace.wrongat.cfg"},
                new String[] {"F", "1", "EmptyTrace has no initial state (Init allows none)", "validate", "--log", vlog + "tally-seed1.ndjson",
                        "--spec", "scratch/validate/EmptyTrace.cfg"},
                new String[] {"F", "2", "refusing to run scratch/validate-lint/impl", "validate", "scratch/validate-lint/impl/bad.py"},
                new String[] {"F", "2", "refusing to run scratch/validate-lint/files/impl", "validate", "scratch/validate-lint/files/impl/writes.py"}));
        if (findPython() != null) {
            runs.add(new String[] {"F", "0", "trace accepted: the spec matched all 4 entries", "validate", "scratch/validate/impl/tally.py", "--seed", "2"});
            // An implementation in a subfolder of impl/: the trace cfg is found from the enclosing impl/, with no --spec.
            runs.add(new String[] {"F", "0", "(TallyTrace.cfg against", "validate", "scratch/validate/impl/handoff/handoff_tally.py", "--seed", "2"});
        } else System.out.println("skip [F] ./tla validate scratch/validate/impl/tally.py --seed 2  (no Python 3.10 or newer on PATH)");
        Path template = roots.get("S").resolve("my-system-template");
        mkdirs(template);
        writeString(template.resolve("TEMPLATE.md"), "fixture\n");
        for (String[] r : runs) {
            Path root = roots.get(r[0]);
            List<String> cmd = new ArrayList<>(List.of(javaBin(), "-Dtla.root=" + toolRoot));
            String cp = engineClassPath();
            if (cp.endsWith(".java")) cmd.add(cp);
            else cmd.addAll(List.of("-cp", cp, "Tla"));
            cmd.addAll(List.of("--root", root.toString(), "--no-color"));
            cmd.addAll(Arrays.asList(r).subList(3, r.length));
            ProcResult pr = exec(cmd, root, 600);
            boolean negative = r[2].startsWith("!");
            String text = negative ? r[2].substring(1) : r[2];
            boolean ok = String.valueOf(pr.exit).equals(r[1]) && pr.output.contains(text) != negative;
            String name = "[" + r[0] + "] ./tla " + String.join(" ", Arrays.asList(r).subList(3, r.length)) + "  exits " + r[1]
                    + (text.isEmpty() ? "" : negative ? ", never says \"" + text + "\"" : ", says \"" + text + "\"");
            expect.accept(name, ok);
            if (!ok) System.out.println(pr.output.lines().map(l -> "       | " + l).collect(Collectors.joining("\n")));
        }
        // The CI check of the checkpoint trace tables (scripts/ci/trace-tables.mjs): the course's
        // tables match generated/traces/, and a copy with one wrong cell is refused.
        Path tt = toolRoot.resolve("scripts/ci/trace-tables.mjs");
        String croissant = "checkpoints/CP2-after-08/traces/1-last-croissant";
        boolean haveNode;
        try { haveNode = exec(List.of("node", "--version"), toolRoot, 10).exit == 0; } catch (Setup e) { haveNode = false; }
        if (haveNode && Files.isRegularFile(tt) && Files.isRegularFile(toolRoot.resolve(croissant + "/TASK.md"))) {
            ProcResult good = exec(List.of("node", tt.toString(), "--root", toolRoot.toString()), toolRoot, 60);
            expect.accept("node scripts/ci/trace-tables.mjs: the checkpoint trace tables match generated/traces/", good.exit == 0 && good.output.contains(" 0 errors"));
            if (good.exit != 0) System.out.println(good.output.lines().map(l -> "       | " + l).collect(Collectors.joining("\n")));
            Path t = copies.resolve("T");
            copyTree(toolRoot.resolve(croissant), t.resolve(croissant));
            copyTree(toolRoot.resolve("generated/traces/" + croissant), t.resolve("generated/traces/" + croissant));
            Path task = t.resolve(croissant + "/TASK.md");
            String row8 = "| 8 | `\"Done\"` | `\"Unlock\"` | `1` | `1` | `-1` |";
            String tx = readString(task);
            writeString(task, tx.replace(row8, "| 8 | `\"Done\"` | `\"Unlock\"` | `1` | `1` | `0` |"));
            ProcResult bad = exec(List.of("node", tt.toString(), "--root", t.toString()), toolRoot, 60);
            expect.accept("node scripts/ci/trace-tables.mjs: refuses a table whose state 8 disagrees with the trace",
                    tx.contains(row8) && bad.exit == 1 && bad.output.contains("state 8, column stock: the table says 0"));
        } else System.out.println("skip node scripts/ci/trace-tables.mjs (no node on PATH, or no checkpoint trace tables)");
        if (findPython() != null)
            expect.accept("[F] ./tla validate leaves no __pycache__ in the implementation folder (AUTHORING §8.1)",
                    !Files.exists(roots.get("F").resolve("scratch/validate/impl/__pycache__"))
                    && !Files.exists(roots.get("F").resolve("scratch/validate/impl/handoff/__pycache__")));
        System.out.println((failures.isEmpty() ? out.style(Style.OK, "selftest passed: ") : out.style(Style.BAD, "selftest failed: "))
                + (count[0] - failures.size()) + " of " + count[0]);
        return failures.isEmpty() ? 0 : 1;
    }

    /**
     * Make a capstone's spec/ look solved, as a learner would leave it: each .tla replaced by the
     * reference, each cfg keeping its own `\* @key:` header (with @goal) over the reference's body.
     */
    static void solveLike(Path spec, Path solution) {
        for (Path p : listDir(spec)) {
            String n = p.getFileName().toString();
            Path q = solution.resolve(n);
            if (!Files.isRegularFile(p) || !Files.isRegularFile(q)) continue;
            if (n.endsWith(".tla")) copyFile(q, p);
            else if (n.endsWith(".cfg")) {
                List<String> a = readLines(p), b = readLines(q);
                int i = 0, j = 0;
                while (i < a.size() && Cfg.HEADER.matcher(a.get(i)).matches()) i++;
                while (j < b.size() && Cfg.HEADER.matcher(b.get(j)).matches()) j++;
                List<String> outl = new ArrayList<>(a.subList(0, i));
                outl.addAll(b.subList(j, b.size()));
                writeString(p, String.join("\n", outl) + "\n");
            }
        }
    }

    /**
     * How a child engine is launched: from the compiled classes this engine runs from (the shim's
     * cache folder for this exact source), else from the source file.
     */
    String engineClassPath() {
        try {
            var src = Tla.class.getProtectionDomain().getCodeSource();
            if (src != null) {
                Path classes = Path.of(src.getLocation().toURI());
                if (Files.isRegularFile(classes.resolve("Tla.class"))) return classes.toString();
            }
        } catch (Exception ignored) { }
        return toolRoot.resolve("scripts/Tla.java").toString();
    }
}
