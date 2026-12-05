#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""논문의 장 하나를 줄인 결과가 줄이기 과제의 고정 조건을 지키는지를 재는 결정 세션의 설비.

**이 모듈은 검증 스크립트가 부르지 않는다.** 논문을 약 300쪽으로 줄이는 과제(`papers/tasks/t19-` 부터
`t29-` 까지)와 배제 사례를 되살리는 과제(`t30-` 부터 `t33-` 까지)의 에이전트와, 그 브랜치를 병합하기 전의
결정 세션이 부른다.

받는 판과 지금의 작업 트리에서 장 파일 하나를 맞대어 다섯 축을 재고, `--excluded` 를 주면 여섯째 축을 더 잰다.

- 정의 환경과 정리 환경의 문면이 받는 판과 같은가(환경). 순서와 글자가 모두 같아야 한다.
- 받는 판의 장이 세운 라벨 가운데 지금 어느 장 파일도 세우지 않는 라벨을 다른 장 파일이 가리키는가(라벨).
- 지금 장이 `\\lean` 으로 드는 이름이 받는 판의 장이나 받는 판의 부록 C 에 있는가(새 이름). 부록 C 가 든
  이름은 장이 그 정의를 한 문장으로 설명하며 `\\lean` 으로 부르는 자리라서 새 이름으로 세지 않는다.
- 지금 장이 인용하는 열쇠가 받는 판의 장에도 있는가(새 인용).
- 장 파일의 바이트 수가 상한을 넘는가(크기). 상한을 주지 않으면 재지 않는다.
- 장이 진술한 정의 환경마다, 그 환경이 든 선언 가운데 문서화 문면이 「이 정의가 배제하는 사례」를 드는 것이
  있으면 그 환경의 끝에서 다음 정의 환경이나 정리 환경이나 절 명령까지의 문면에 「exclud」 가 서는가(배제 사례).
  문서화 문면은 작업 트리의 `CrisisFramework/` 에서 읽는다.

하나라도 서면 비영으로 끝난다. 환경 밖의 산문에 남은 엠대시와 「reject」 와 「auxiliary lemma」 의
수는 판정에 들지 않고 보고만 한다.

    python3 scripts/shrink_check.py <받는 커밋> <장 파일> [<바이트 상한>] [--excluded]
    python3 scripts/shrink_check.py selftest

`selftest` 는 음성 대조다. 임시 리포에 장 둘과 부록 C 와 형식층 파일 하나를 세워 커밋하고, 축마다 어긋남을
하나 주입한 작업 트리에서 그 축이 실패를 내는지와, 주입하지 않은 작업 트리에서 통과하는지를 잰다.
"""

import contextlib
import io
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ENV = re.compile(r"\\begin\{(definition|theorem)\}.*?\\end\{\1\}", re.S)
LABEL = re.compile(r"\\label\{([^}]*)\}")
LEAN = re.compile(r"\\lean\{([^}]*)\}")
CATENTRY = re.compile(r"\\catentry\{[^}]*\}\{([^}]*)\}")
CITE = re.compile(r"\\(?:text|paren|auto|full)?cites?\*?(?:\[[^\]]*\])*\{([^}]*)\}")
CITES = re.compile(r"\\(?:text|paren)cites((?:\[[^\]]*\])*\{[^}]*\})+")
DEFENV = re.compile(r"\\begin\{definition\}\[([^\]]*)\].*?\\end\{definition\}", re.S)
NEXT = re.compile(r"\\begin\{(?:definition|theorem)\}|\\(?:chapter|section|subsection)\*?\{")
DECL = re.compile(r"^(?:@\[[^\]]*\]\s*)?(?:private\s+|noncomputable\s+|protected\s+)*"
                  r"(?:def|theorem|lemma|structure|inductive|abbrev|instance|class|opaque|axiom)\s+([^\s:({\[]+)")
EXCLUDED_HEAD = "이 정의가 배제하는 사례"


def keys(text: str) -> set[str]:
    out: set[str] = set()
    for m in CITE.finditer(text):
        out.update(k.strip() for k in m.group(1).split(","))
    for m in CITES.finditer(text):
        for g in re.findall(r"\{([^}]*)\}", m.group(0)):
            out.update(k.strip() for k in g.split(","))
    return {k for k in out if k}


def docstrings(root: Path) -> dict[str, str]:
    """작업 트리의 형식층 파일에서 선언의 전체 이름마다 바로 앞에 선 문서화 문면을 모은다."""
    out: dict[str, str] = {}
    for f in sorted((root / "CrisisFramework").rglob("*.lean")):
        lines = f.read_text().split("\n")
        ns: list[str] = []
        doc = None
        i = 0
        while i < len(lines):
            line = lines[i]
            m = re.match(r"^namespace\s+(\S+)", line)
            if m:
                ns.append(m.group(1))
                i += 1
                continue
            m = re.match(r"^end\s+(\S+)", line)
            if m and ns and ns[-1] == m.group(1):
                ns.pop()
                i += 1
                continue
            if line.startswith("/--"):
                j = i
                while not (lines[j].rstrip().endswith("-/") and (j > i or len(lines[j].strip()) > 3)):
                    j += 1
                doc = "\n".join(lines[i:j + 1])
                i = j + 1
                continue
            m = DECL.match(line)
            if m:
                out[".".join(ns + [m.group(1)])] = doc or ""
                doc = None
            i += 1
    return out


def check(root: Path, commit: str, rel: str, limit: int | None, excluded: bool) -> int:
    """받는 판 `commit` 과 `root` 의 작업 트리에서 장 파일 `rel` 을 맞대고 실패한 축의 수를 돌려준다."""
    old = subprocess.run(["git", "-C", str(root), "show", f"{commit}:{rel}"], check=True,
                         capture_output=True, text=True).stdout
    new = (root / rel).read_text()
    fail = 0

    a = [m.group(0) for m in ENV.finditer(old)]
    b = [m.group(0) for m in ENV.finditer(new)]
    same = a == b
    print(f"환경: 받는 판 {len(a)} · 지금 {len(b)} · 같음 {same}")
    if not same:
        fail += 1
        for i, (x, y) in enumerate(zip(a, b)):
            if x != y:
                print(f"  처음 갈린 환경 {i + 1}: {x[:120]!r}")
                break

    others = [p for p in (root / "papers/chapters").glob("*.tex") if p.resolve() != (root / rel).resolve()]
    elsewhere = set()
    for p in others:
        t = p.read_text()
        elsewhere.update(LABEL.findall(t))
        elsewhere.update("decl:" + n for n in CATENTRY.findall(t))
    gone = set(LABEL.findall(old)) - set(LABEL.findall(new)) - elsewhere
    hits = []
    for lab in sorted(gone):
        for p in others:
            if lab in p.read_text():
                hits.append((lab, p.name))
    print(f"라벨: 사라졌고 어느 장 파일도 세우지 않는 라벨 {len(gone)} · 다른 장이 가리키는 것 {len(hits)}")
    for lab, name in hits:
        print(f"  {lab} ← {name}")
    fail += bool(hits)

    listed = set(CATENTRY.findall(subprocess.run(
        ["git", "-C", str(root), "show", f"{commit}:papers/chapters/C-catalog.tex"],
        capture_output=True, text=True).stdout))
    new_names = set(LEAN.findall(new)) - set(LEAN.findall(old)) - listed
    print(f"새 이름: {len(new_names)}")
    for n in sorted(new_names):
        print(f"  {n}")
    fail += bool(new_names)

    new_keys = keys(new) - keys(old)
    print(f"새 인용: {len(new_keys)}")
    for k in sorted(new_keys):
        print(f"  {k}")
    fail += bool(new_keys)

    size = len(new.encode("utf-8"))
    print(f"크기: 받는 판 {len(old.encode('utf-8'))} · 지금 {size} · 상한 {limit}")
    if limit is not None and size > limit:
        fail += 1

    if excluded:
        docs = docstrings(root)
        stated = 0
        missing: list[str] = []
        for m in DEFENV.finditer(new):
            names = [n for n in LEAN.findall(m.group(1)) if EXCLUDED_HEAD in docs.get(n, "")]
            if not names:
                continue
            stated += len(names)
            nxt = NEXT.search(new, m.end())
            gap = new[m.end():nxt.start() if nxt else len(new)]
            gap = "\n".join(l for l in gap.split("\n") if not l.lstrip().startswith("%"))
            if not re.search(r"exclud", gap, re.I):
                missing.extend(names)
        print(f"배제 사례: 문서화 문면이 배제 사례를 드는 진술 선언 {stated} · 환경 뒤에 배제 사례 문장이 없는 것 {len(missing)}")
        for n in missing:
            print(f"  {n}")
        fail += bool(missing)

    prose = ENV.sub("", "\n".join(l for l in new.split("\n") if not l.lstrip().startswith("%")))
    print(f"보고만: 엠대시 {prose.count(chr(0x2014))} · reject {len(re.findall(r'reject', prose, re.I))}"
          f" · auxiliary lemma {len(re.findall(r'auxiliary lemma', prose, re.I))}")
    print("통과" if fail == 0 else f"실패 {fail}")
    return fail


FIXTURE_LEAN = """namespace X

/--
정의 하나.

**이 정의가 배제하는 사례:**
사례 하나.
-/
def f : Nat := 0

end X
"""

FIXTURE_CH = """\\chapter{One}\\label{ch:one}

\\begin{definition}[\\lean{X.f}]%
\\label{decl:X.f}
The value \\texttt{f} is zero.
\\end{definition}

The docstring excludes one case \\parencite{key-a}.

\\section{Two}\\label{sec:one:two}
"""

FIXTURE_OTHER = """\\chapter{Other}\\label{ch:other}

\\Cref{decl:X.f} and \\cref{sec:one:two} are cited here.
"""

FIXTURE_CAT = """\\catentry{def}{X.g}
"""


def selftest() -> int:
    """축마다 어긋남 하나를 주입해 그 축이 실패를 내는지와, 주입하지 않은 트리가 통과하는지를 잰다."""
    cases = [
        ("주입 없음", lambda t: t, None, True, 0),
        ("환경", lambda t: t.replace("is zero.", "is one."), None, True, 1),
        ("라벨", lambda t: t.replace("\\label{sec:one:two}", ""), None, True, 1),
        ("새 이름", lambda t: t + "\nSee \\lean{X.h}.\n", None, True, 1),
        ("부록 C 의 이름", lambda t: t + "\nSee \\lean{X.g}.\n", None, True, 0),
        ("새 인용", lambda t: t + "\nSee \\parencite{key-b}.\n", None, True, 1),
        ("크기", lambda t: t, 10, True, 1),
        ("배제 사례", lambda t: t.replace("The docstring excludes one case", "The docstring states one case"),
         None, True, 1),
        ("배제 사례 축을 재지 않음", lambda t: t.replace("The docstring excludes one case",
                                                   "The docstring states one case"), None, False, 0),
    ]
    bad = 0
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        files = {"papers/chapters/01-one.tex": FIXTURE_CH, "papers/chapters/02-other.tex": FIXTURE_OTHER,
                 "papers/chapters/C-catalog.tex": FIXTURE_CAT, "CrisisFramework/X.lean": FIXTURE_LEAN}
        for rel, text in files.items():
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_text(text, encoding="utf-8")
        for args in (["init", "-q"], ["add", "-A"],
                     ["-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "-m", "base"]):
            subprocess.run(["git", "-C", d, *args], check=True, capture_output=True)
        rel = "papers/chapters/01-one.tex"
        for name, edit, limit, excluded, want in cases:
            (root / rel).write_text(edit(FIXTURE_CH), encoding="utf-8")
            with contextlib.redirect_stdout(io.StringIO()):
                got = check(root, "HEAD", rel, limit, excluded)
            ok = got == want
            bad += not ok
            print(f"{'OK' if ok else 'FAIL'} {name}: 실패한 축 {got} · 기대 {want}")
    print("음성 대조 통과" if bad == 0 else f"음성 대조 실패 {bad}")
    return 0 if bad == 0 else 1


def main(argv: list[str]) -> int:
    if argv[1:2] == ["selftest"]:
        return selftest()
    excluded = "--excluded" in argv
    argv = [a for a in argv if a != "--excluded"]
    if len(argv) < 3:
        print(__doc__)
        return 2
    limit = int(argv[3]) if len(argv) > 3 else None
    return 0 if check(ROOT, argv[1], argv[2], limit, excluded) == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
