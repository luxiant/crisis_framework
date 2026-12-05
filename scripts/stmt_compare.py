#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""논문의 영어 진술과 Lean 진술을 맞대는 결정 세션의 상주 설비(작성 규칙 1.6 (3)).

**이 모듈은 검증 스크립트가 부르지 않는다.** 공개 전의 결정 세션이 커밋 하나의 장 원천과 형식층에서
대조의 재료를 내고, 그 재료를 결정 세션이 읽는다. `paper-2` 의 대조가 리포 밖에서 돌린 스크립트 다섯을
이 파일로 옮겼고, `paper-3` 회의록의 `낙착-4-(7)` 이 더한 두 축(가정의 등식과 환경 밖의 진술 문장)을
같은 파일에 세웠다.

**장은 커밋 하나의 트리에서 읽는다.** `git show <커밋>:<경로>` 로 읽으므로 작업 트리의 상태가 출력에
들지 않는다. Lean 출력만은 작업 트리의 빌드에서 나오므로, `print` 는 작업 트리의 형식층이 받는 커밋의
형식층과 같은지를 먼저 재고 다르면 멈춘다.

    python3 scripts/stmt_compare.py envs <커밋> <out.json>
    python3 scripts/stmt_compare.py prose <커밋> <envs.json> <out.json>
    python3 scripts/stmt_compare.py print <커밋> <envs.json> [<prose.json>] <print.out>
    python3 scripts/stmt_compare.py pair <envs.json> <print.out> <outdir>
    python3 scripts/stmt_compare.py ids <envs.json> <print.out>
    python3 scripts/stmt_compare.py hyps <envs.json> <print.out> <out.txt>
    python3 scripts/stmt_compare.py changed <앞 커밋> <커밋>
    python3 scripts/stmt_compare.py selftest

- `envs`    장의 정의 환경과 정리 환경마다 장, 줄, 종류, 선택 인자의 `\\lean` 이름, `decl:` 라벨, 본문을 낸다.
- `prose`   환경 밖의 줄 가운데 `\\lean{..}` 이나 `\\cref{decl:..}` 로 선언을 부르는 줄을 낸다. 원천이 한 줄에
            한 문장을 두므로 줄이 문장이며, 「states that」 꼴의 줄을 따로 표시한다.
- `print`   두 목록이 부르는 선언마다 종류와 시그니처와 값(정의)과 필드와 생성자를 찍는 Lean 파일을 쓰고
            `lake env lean` 으로 돌린다.
- `pair`    환경마다 그 Lean 출력을 붙인 장별 파일을 쓰고, 환경의 종류와 선언의 종류가 어긋나는 것과
            Lean 에 없는 이름을 낸다.
- `ids`     환경의 본문이 `\\texttt`, `\\mathtt`, `\\lean` 으로 드는 식별자 가운데 그 환경의 Lean 출력에 없는 것을 낸다.
- `hyps`    정리 환경 가운데 Lean 시그니처의 가정이 등식이나 부등식을 드는 것을 골라, 영어 본문과 그 가정을
            나란히 낸다. 등식의 양변이 무엇인지는 사람이 읽는다.
- `changed` 두 커밋에 함께 선 환경 가운데 본문이 바뀐 것을 낱말 차이로 낸다. 앞 커밋은 마지막으로 대조를
            마친 커밋이다.

음성 대조는 임시 리포에 장 하나와 가짜 Lean 출력을 세우고, 축마다 어긋남을 하나 주입하면 그 축이 그것을
내고 주입하지 않은 원천에서는 내지 않는지를 잰다.
"""

import difflib
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CHAPTERS = "papers/chapters"
BEGIN = re.compile(r"\\begin\{(definition|theorem)\}")
LEAN = re.compile(r"\\lean\{([^}]*)\}")
LABEL = re.compile(r"\\label\{decl:([^}]*)\}")
CREF = re.compile(r"\\[cC]ref\{([^}]*)\}")
TT = re.compile(r"\\(?:texttt|mathtt|lean)\{((?:[^{}]|\{[^{}]*\})*)\}")
TOK = re.compile(r"[A-Za-z_][A-Za-z0-9_'.!?]*")
STATES = re.compile(r"\bstates?\s+that\b")
REL = re.compile(r"=|≠|↔")


def git(root, *args):
    return subprocess.run(["git", "-C", str(root), *args], check=True, capture_output=True, text=True).stdout


def chapter_files(root, commit):
    names = git(root, "ls-tree", "--name-only", commit, CHAPTERS + "/").split()
    return [n for n in names if n.endswith(".tex")]


def optional_arg(src, i):
    """src[i] 에서 여는 선택 인자의 (내용, 끝)을 낸다. 선택 인자가 없으면 ("", i)."""
    if i >= len(src) or src[i] != "[":
        return "", i
    depth = 0
    for j in range(i, len(src)):
        if src[j] == "[":
            depth += 1
        elif src[j] == "]":
            depth -= 1
            if depth == 0:
                return src[i + 1:j], j + 1
    raise ValueError("unclosed optional argument")


def norm(s):
    s = re.sub(r"%\s*\n", "", s)
    return re.sub(r"\s+", " ", s).strip()


def envs_of(root, commit):
    recs = []
    for path in chapter_files(root, commit):
        src = git(root, "show", f"{commit}:{path}")
        for m in BEGIN.finditer(src):
            kind = m.group(1)
            arg, k = optional_arg(src, m.end())
            end = src.index("\\end{%s}" % kind, k)
            body = src[k:end]
            recs.append({
                "chapter": Path(path).stem,
                "line": src.count("\n", 0, m.start()) + 1,
                "kind": kind,
                "names": LEAN.findall(arg),
                "labels": LABEL.findall(body),
                "text": norm(LABEL.sub("", body)),
            })
    return recs


def prose_of(root, commit, recs):
    """환경 밖의 줄 가운데 선언을 부르는 줄. 이름은 `\\lean` 과 `decl:` 꼬리표에서 뽑는다."""
    rows = []
    for path in chapter_files(root, commit):
        src = git(root, "show", f"{commit}:{path}")
        inside = 0
        for no, line in enumerate(src.split("\n"), 1):
            code = re.sub(r"(?<!\\)%.*$", "", line)
            opens = len(BEGIN.findall(code))
            closes = len(re.findall(r"\\end\{(?:definition|theorem)\}", code))
            if inside or opens:
                inside += opens - closes
                continue
            names = list(LEAN.findall(code))
            for group in CREF.findall(code):
                names += [g.strip()[5:] for g in group.split(",") if g.strip().startswith("decl:")]
            if names:
                rows.append({"chapter": Path(path).stem, "line": no, "names": sorted(set(names)),
                             "states": bool(STATES.search(code)), "text": code.strip()})
    return rows


def parse_print(out):
    decls = {}
    for block in ("\n" + out).split("\n@@@ ")[1:]:
        name, _, rest = block.strip().partition("\n")
        decls[name.strip()] = rest
    return decls


def kind_of(entry):
    return entry.split("\n", 1)[0].removeprefix("KIND ").strip()


def lean_source(names, modules):
    body = "\n".join("import " + m for m in modules) + "\n"
    return body + PRINTER.replace("NAMES", ",\n".join("  `" + n for n in names))


PRINTER = r"""
open Lean Elab Command Meta

set_option pp.proofs false
set_option pp.fieldNotation true
set_option pp.funBinderTypes true

def cmpNames : Array Name := #[
NAMES
]

def cmpKind (ci : ConstantInfo) : String :=
  match ci with
  | .thmInfo _ => "theorem"
  | .defnInfo _ => "def"
  | .axiomInfo _ => "axiom"
  | .opaqueInfo _ => "opaque"
  | .inductInfo _ => "inductive"
  | .ctorInfo _ => "constructor"
  | .recInfo _ => "recursor"
  | .quotInfo _ => "quot"

run_cmd liftTermElabM do
  let env ← getEnv
  for n in cmpNames do
    match env.find? n with
    | none => IO.println s!"@@@ {n}\nKIND missing\n"
    | some ci =>
      let sig ← PrettyPrinter.ppSignature n
      let mut out := s!"@@@ {n}\nKIND {cmpKind ci}"
      if isStructure env n then
        out := out ++ " structure"
      if isClass env n then
        out := out ++ " class"
      out := out ++ s!"\nSIG {sig.fmt.pretty 100}"
      match ci with
      | .defnInfo d =>
        let v ← ppExpr d.value
        out := out ++ s!"\nVAL {v.pretty 100}"
      | .inductInfo i =>
        if isStructure env n then
          for f in getStructureFields env n do
            let pn := n ++ f
            if env.contains pn then
              let fs ← PrettyPrinter.ppSignature pn
              out := out ++ s!"\nFIELD {fs.fmt.pretty 100}"
            else
              out := out ++ s!"\nFIELD {f} (no projection)"
        else
          for c in i.ctors do
            let cs ← PrettyPrinter.ppSignature c
            out := out ++ s!"\nCTOR {cs.fmt.pretty 100}"
      | _ => pure ()
      IO.println (out ++ "\n")
"""


def pair(recs, decls):
    """환경마다의 읽을 거리와, 종류의 어긋남과 Lean 에 없는 이름."""
    by, kind_bad, missing = {}, [], []
    for i, r in enumerate(recs):
        lines = [f"### [{i}] {r['chapter']}:{r['line']} {r['kind']}", r["text"], "----"]
        for n in r["names"]:
            entry = decls.get(n, "KIND missing")
            k = kind_of(entry)
            if k == "missing":
                missing.append((r["chapter"], r["line"], n))
            elif (r["kind"] == "theorem") != (k == "theorem"):
                kind_bad.append((r["chapter"], r["line"], r["kind"], n, k))
            lines.append(f"@@@ {n}\n{entry.strip()}")
        by.setdefault(r["chapter"], []).append("\n".join(lines))
    return by, kind_bad, missing


def ids(recs, decls, alltoks):
    """환경의 본문이 식별자로 드는 것 가운데 그 환경의 Lean 출력에 없는 것."""
    flags = []
    for i, r in enumerate(recs):
        toks = set()
        for t in TOK.findall(" ".join(decls.get(n, "") for n in r["names"])):
            parts = t.split(".")
            toks.add(t)
            toks.update(parts)
            toks.update(".".join(parts[k:]) for k in range(len(parts)))
        hits = []
        for m in TT.findall(r["text"]):
            ident = re.sub(r"\{\}", "", m.replace("\\_", "_").replace("\\allowbreak", "").replace("\\", "")).strip()
            if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_'.!?]*", ident) or ident in toks:
                continue
            where = "repo" if (ident in alltoks or ident.split(".")[-1] in alltoks) else "NOWHERE"
            hits.append(f"{ident}({where})")
        if hits:
            flags.append((i, r["chapter"], r["line"], hits))
    return flags


def binders(sig):
    """`이름 이항들 : 결론` 꼴의 시그니처에서 맨 바깥 이항 묶음들과 결론을 낸다."""
    opens, closes = "([{⦃", ")]}⦄"
    groups, depth, start, i = [], 0, None, 0
    while i < len(sig):
        c = sig[i]
        if c in opens:
            if depth == 0:
                start = i
            depth += 1
        elif c in closes:
            depth -= 1
            if depth == 0 and start is not None:
                groups.append(sig[start:i + 1])
                start = None
        elif c == ":" and depth == 0 and sig[i:i + 2] != ":=":
            return groups, sig[i + 1:].strip()
        i += 1
    return groups, ""


def hyps(recs, decls):
    """정리 환경 가운데 가정이 등식이나 부등식이나 동치를 드는 것."""
    rows = []
    for i, r in enumerate(recs):
        if r["kind"] != "theorem":
            continue
        found = []
        for n in r["names"]:
            m = re.search(r"^SIG (.*?)(?=^\w+ |\Z)", decls.get(n, ""), re.S | re.M)
            if not m:
                continue
            groups, concl = binders(" ".join(m.group(1).split()))
            hs = [g for g in groups if ":" in g and REL.search(g.split(":", 1)[1])]
            if hs:
                found.append((n, hs, concl))
        if found:
            rows.append((i, r, found))
    return rows


def changed(root, base, commit):
    old = {tuple(r["names"]): r for r in envs_of(root, base)}
    rows = []
    for r in envs_of(root, commit):
        o = old.get(tuple(r["names"]))
        if o and o["text"] != r["text"]:
            a, b = o["text"].split(" "), r["text"].split(" ")
            diff = []
            for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(a=a, b=b, autojunk=False).get_opcodes():
                if tag != "equal":
                    diff.append(f"[-{' '.join(a[i1:i2])}-]{{+{' '.join(b[j1:j2])}+}}")
            rows.append((r["chapter"], r["line"], r["names"], diff, r["text"]))
    return rows


def all_tokens(root):
    src = git(root, "grep", "-h", "-o", "-E", r"[A-Za-z_][A-Za-z0-9_'.!?]*", "--", "CrisisFramework/*.lean")
    toks = set()
    for t in src.split():
        toks.add(t)
        toks.update(t.split("."))
    return toks


def main(argv):
    if not argv:
        print(__doc__)
        return 2
    cmd, args = argv[0], argv[1:]
    if cmd == "selftest":
        return selftest()
    if cmd == "envs":
        recs = envs_of(ROOT, args[0])
        Path(args[1]).write_text(json.dumps(recs, ensure_ascii=False, indent=1), encoding="utf-8")
        mism = [r for r in recs if sorted(set(r["names"])) != sorted(set(r["labels"]))]
        print("environments", len(recs), "theorems", sum(r["kind"] == "theorem" for r in recs),
              "names", len({n for r in recs for n in r["names"]}), "name-label divergences", len(mism))
        for r in mism:
            print(" ", r["chapter"], r["line"], r["names"], r["labels"])
        return 1 if mism else 0
    if cmd == "prose":
        recs = json.loads(Path(args[1]).read_text(encoding="utf-8"))
        rows = prose_of(ROOT, args[0], recs)
        Path(args[2]).write_text(json.dumps(rows, ensure_ascii=False, indent=1), encoding="utf-8")
        print("prose lines naming declarations", len(rows), "of which state what a declaration states",
              sum(r["states"] for r in rows), "names", len({n for r in rows for n in r["names"]}))
        return 0
    if cmd == "print":
        commit, envs_path, out = args[0], args[1], args[-1]
        if subprocess.run(["git", "-C", str(ROOT), "diff", "--quiet", commit, "--", "CrisisFramework"]).returncode:
            print("the formal layers of the working tree differ from", commit)
            return 1
        names = {n for r in json.loads(Path(envs_path).read_text(encoding="utf-8")) for n in r["names"]}
        for extra in args[2:-1]:
            names |= {n for r in json.loads(Path(extra).read_text(encoding="utf-8")) for n in r["names"]}
        files = git(ROOT, "ls-tree", "-r", "--name-only", commit, "CrisisFramework/").split()
        mods = [f[:-5].replace("/", ".") for f in files if f.endswith(".lean")]
        with tempfile.TemporaryDirectory() as d:
            src = Path(d, "StmtPrint.lean")
            src.write_text(lean_source(sorted(names), mods), encoding="utf-8")
            res = subprocess.run(["lake", "env", "lean", str(src)], cwd=ROOT, capture_output=True, text=True)
        Path(out).write_text(res.stdout, encoding="utf-8")
        print("modules", len(mods), "names", len(names), "exit", res.returncode)
        if res.returncode:
            print(res.stderr[-2000:])
        return res.returncode
    if cmd == "pair":
        recs = json.loads(Path(args[0]).read_text(encoding="utf-8"))
        decls = parse_print(Path(args[1]).read_text(encoding="utf-8"))
        by, kind_bad, missing = pair(recs, decls)
        Path(args[2]).mkdir(parents=True, exist_ok=True)
        for ch, items in by.items():
            Path(args[2], ch + ".txt").write_text("\n\n".join(items) + "\n", encoding="utf-8")
        print("environments", len(recs), "kind divergences", len(kind_bad), "names missing from Lean", len(missing))
        for b in kind_bad + missing:
            print(" ", *b)
        return 1 if kind_bad or missing else 0
    if cmd == "ids":
        recs = json.loads(Path(args[0]).read_text(encoding="utf-8"))
        decls = parse_print(Path(args[1]).read_text(encoding="utf-8"))
        flags = ids(recs, decls, all_tokens(ROOT))
        for i, ch, line, hits in flags:
            print(f"[{i}] {ch}:{line}: {' '.join(hits)}")
        print("flagged environments", len(flags), "of which name an identifier found nowhere",
              sum(any("NOWHERE" in h for h in f[3]) for f in flags))
        return 0
    if cmd == "hyps":
        recs = json.loads(Path(args[0]).read_text(encoding="utf-8"))
        decls = parse_print(Path(args[1]).read_text(encoding="utf-8"))
        rows = hyps(recs, decls)
        with open(args[2], "w", encoding="utf-8") as fh:
            for i, r, found in rows:
                fh.write(f"### [{i}] {r['chapter']}:{r['line']}\n{r['text']}\n")
                for n, hs, concl in found:
                    fh.write(f"@@@ {n}\n" + "\n".join("  HYP " + h for h in hs) + f"\n  CONCL {concl}\n")
                fh.write("----\n\n")
        print("theorem environments whose Lean hypotheses state a relation", len(rows))
        return 0
    if cmd == "changed":
        rows = changed(ROOT, args[0], args[1])
        for ch, line, names, diff, _ in rows:
            print(f"### {ch}:{line} {names[0] if names else ''}")
            for d in diff:
                print("   ", d)
        print("environments whose text changed", len(rows))
        return 0
    print(__doc__)
    return 2


# ---- 음성 대조 ----

FIXTURE = r"""% assigned: CrisisFramework/Definition/A.lean
\chapter{One}
\begin{definition}[\lean{X.f}]%
\label{decl:X.f}
For a number $n$, \texttt{f} $n$ is $n + 1$.
\end{definition}
\begin{theorem}[\lean{X.f_pos}]%
\label{decl:X.f_pos}
If $n = m$, then \texttt{f} $n$ is positive.
\end{theorem}
\Cref{decl:X.f_pos} states that every value of \texttt{f} is positive.
"""

PRINT = """@@@ X.f
KIND def
SIG X.f (n : Nat) : Nat
VAL fun n => n + 1

@@@ X.f_pos
KIND theorem
SIG X.f_pos (n m : Nat) (h : n = m) : 0 < X.f n
"""


def _repo(d, text):
    root = Path(d)
    subprocess.run(["git", "init", "-q", str(root)], check=True)
    for k, v in (("user.email", "selftest@example.invalid"), ("user.name", "selftest")):
        subprocess.run(["git", "-C", str(root), "config", k, v], check=True)
    (root / CHAPTERS).mkdir(parents=True)
    (root / CHAPTERS / "02-one.tex").write_text(text, encoding="utf-8")
    subprocess.run(["git", "-C", str(root), "add", "-A"], check=True)
    subprocess.run(["git", "-C", str(root), "commit", "-q", "-m", "fixture"], check=True)
    return root, git(root, "rev-parse", "HEAD").strip()


def selftest():
    """축마다 주입한 어긋남을 내고, 주입하지 않은 원천에서는 내지 않는지를 잰다."""
    failures = []
    decls = parse_print(PRINT)
    with tempfile.TemporaryDirectory() as d1, tempfile.TemporaryDirectory() as d2:
        root, base = _repo(d1, FIXTURE)
        recs = envs_of(root, base)
        if [r["names"] for r in recs] != [["X.f"], ["X.f_pos"]]:
            failures.append("envs: 환경 둘의 이름을 뽑지 못한다")
        _, kb, ms = pair(recs, decls)
        if kb or ms:
            failures.append("pair: 맞는 원천에서 어긋남을 낸다")
        bad = parse_print(PRINT.replace("KIND theorem", "KIND def"))
        if not pair(recs, bad)[1]:
            failures.append("pair: 정리 환경이 정의를 부르는 것을 내지 못한다")
        if not pair(recs, parse_print(PRINT.split("@@@ X.f_pos")[0]))[2]:
            failures.append("pair: Lean 에 없는 이름을 내지 못한다")
        toks = {"f", "X", "X.f", "Nat"}
        if ids(recs, decls, toks):
            failures.append("ids: 맞는 원천에서 식별자를 낸다")
        root2, base2 = _repo(d2, FIXTURE.replace("\\texttt{f} $n$ is $n + 1$", "\\texttt{g} $n$ is $n + 1$"))
        if not ids(envs_of(root2, base2), decls, toks):
            failures.append("ids: Lean 출력에 없는 식별자를 내지 못한다")
        rows = hyps(recs, decls)
        if [r[1]["names"] for r in rows] != [["X.f_pos"]] or "n = m" not in rows[0][2][0][1][0]:
            failures.append("hyps: 등식 가정을 든 정리를 고르지 못한다")
        if hyps(recs, parse_print(PRINT.replace("(h : n = m) ", ""))):
            failures.append("hyps: 등식 가정이 없는 정리를 고른다")
        prose = prose_of(root, base, recs)
        if [p["names"] for p in prose] != [["X.f_pos"]] or not prose[0]["states"]:
            failures.append("prose: 환경 밖의 진술 문장을 뽑지 못한다")
        if changed(root, base, base):
            failures.append("changed: 같은 커밋에서 바뀐 환경을 낸다")
        p = root / CHAPTERS / "02-one.tex"
        p.write_text(FIXTURE.replace("If $n = m$", "If $n \\le m$"), encoding="utf-8")
        subprocess.run(["git", "-C", str(root), "commit", "-q", "-am", "changed"], check=True)
        later = git(root, "rev-parse", "HEAD").strip()
        rows = changed(root, base, later)
        if len(rows) != 1 or not any("{+\\le+}" in x for x in rows[0][3]):
            failures.append("changed: 바뀐 환경을 낱말 차이로 내지 못한다")
    for f in failures:
        print("FAIL", f)
    print("selftest", "failures", len(failures))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
