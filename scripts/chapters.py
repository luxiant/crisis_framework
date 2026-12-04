#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""논문의 장 파일이 리포의 파일을 장마다 하나씩 맡는지를 재는 결정 세션의 상주 설비.

**이 모듈은 검증 스크립트가 부르지 않는다.** 논문의 장 구성은 집필 페이즈의 결정이고, 장을 쓰는
결정 세션과 에이전트가 장 파일을 고친 뒤에 이 모듈을 불러 배정이 깨지지 않았는지를 잰다.

**배정의 범위는 셋이다.** 형식층의 추적된 Lean 파일 전량과, `notebooks/` 아래에서 추적된 노트북을
드는 과제 디렉터리 전량과, 자료 목록이다. 범위는 `git ls-files` 로 뽑고 손으로 열거하지 않는다.
과제 디렉터리는 끝에 빗금을 붙인 경로로 센다.

**배정 줄은 장 파일 머리의 LaTeX 주석이며 꼴이 `% assigned: <경로>` 하나로 고정된다.** 그 꼴은 값
정본의 고정 꼴 블록이 든다. 장 파일은 `papers/main.tex` 가 `\\include{chapters/<이름>}` 으로 들이는
파일이며, 주석으로 막힌 줄의 들임은 세지 않는다.

맞대는 축은 다섯이다.

- 범위의 항목마다 배정 줄이 하나 있는가(미포착).
- 배정 줄의 경로마다 범위의 항목인가(유령).
- 한 경로가 배정 줄 둘 이상에 서는가(중복). 같은 장 안의 되풀이도 중복으로 센다.
- `assigned` 를 담은 주석 줄 가운데 고정 꼴에 맞지 않는 줄이 있는가(어긋난 줄).
- `main.tex` 의 들임과 `papers/chapters/` 의 `.tex` 파일이 양방향으로 맞는가.

하나라도 서면 비영으로 끝난다.

    python3 scripts/chapters.py [리포 뿌리]      배정을 재고 장마다의 배정 수를 낸다
    python3 scripts/chapters.py selftest          임시 리포에 축마다 어긋남을 주입하는 음성 대조

음성 대조는 두 쪽을 잰다. 축마다 어긋남을 하나 주입하면 적발이 늘고, 경로를 고정 꼴 밖의 평문
주석으로만 더하면 적발이 줄지 않는다.
"""

import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSIGN = re.compile(r"^% assigned: (\S+)$")
NEAR = re.compile(r"assigned", re.IGNORECASE)
INCLUDE = re.compile(r"^\s*\\include\{chapters/([^}]+)\}\s*$")
TASK_DIR = re.compile(r"^(notebooks/t\d\d-[a-z0-9-]+/)[^/]+\.ipynb$")
MANIFEST = "data/manifest.json"


def scope(root: Path) -> list[str]:
    """배정의 범위. 형식층의 Lean 파일과 노트북 과제 디렉터리와 자료 목록."""
    out = subprocess.run(["git", "-C", str(root), "ls-files"], check=True,
                         capture_output=True, text=True).stdout.split("\n")
    items: set[str] = set()
    for p in out:
        if p.startswith("CrisisFramework/") and p.endswith(".lean"):
            items.add(p)
        m = TASK_DIR.match(p)
        if m:
            items.add(m.group(1))
        if p == MANIFEST:
            items.add(p)
    return sorted(items)


def includes(root: Path) -> list[str]:
    text = (root / "papers" / "main.tex").read_text(encoding="utf-8")
    return [m.group(1) for line in text.split("\n") if (m := INCLUDE.match(line))]


def read(root: Path) -> dict:
    """장 파일마다의 배정 줄과 어긋난 줄, 그리고 들임과 장 파일의 맞댐."""
    chdir = root / "papers" / "chapters"
    files = sorted(p.stem for p in chdir.glob("*.tex")) if chdir.is_dir() else []
    inc = includes(root)
    assigned: dict[str, list[str]] = {}
    near: list[str] = []
    for name in files:
        lines = (chdir / f"{name}.tex").read_text(encoding="utf-8").split("\n")
        for n, line in enumerate(lines, 1):
            m = ASSIGN.match(line)
            if m:
                assigned.setdefault(m.group(1), []).append(name)
            elif line.lstrip().startswith("%") and NEAR.search(line) and ":" in line \
                    and re.search(r"assigned\s*:", line, re.IGNORECASE):
                near.append(f"{name}.tex:{n}: {line.strip()}")
    return {
        "files": files,
        "includes": inc,
        "assigned": assigned,
        "near": near,
        "inc_dup": sorted({x for x in inc if inc.count(x) > 1}),
        "inc_missing_file": sorted(set(inc) - set(files)),
        "file_not_included": sorted(set(files) - set(inc)),
    }


def judge(root: Path) -> dict:
    sc = scope(root)
    r = read(root)
    a = r["assigned"]
    r["scope"] = sc
    r["miss"] = sorted(set(sc) - set(a))
    r["ghost"] = sorted(set(a) - set(sc))
    r["dup"] = sorted(p for p, chs in a.items() if len(chs) > 1)
    r["fail"] = sum(len(r[k]) for k in ("miss", "ghost", "dup", "near", "inc_dup",
                                        "inc_missing_file", "file_not_included"))
    return r


def report(r: dict) -> None:
    per: dict[str, int] = {}
    for p, chs in r["assigned"].items():
        for c in chs:
            per[c] = per.get(c, 0) + 1
    print(f"[장 배정] 범위 {len(r['scope'])} · 배정 줄 {sum(per.values())} · "
          f"미포착 {len(r['miss'])} · 유령 {len(r['ghost'])} · 중복 {len(r['dup'])} · "
          f"어긋난 줄 {len(r['near'])}")
    print(f"[장 파일] 들임 {len(r['includes'])} · 장 파일 {len(r['files'])} · "
          f"들임 중복 {len(r['inc_dup'])} · 파일 없는 들임 {len(r['inc_missing_file'])} · "
          f"들이지 않은 파일 {len(r['file_not_included'])}")
    for name in r["includes"]:
        print(f"    {name}\t{per.get(name, 0)}")
    for k, head in (("miss", "미포착"), ("ghost", "유령"), ("dup", "중복"), ("near", "어긋난 줄"),
                    ("inc_dup", "들임 중복"), ("inc_missing_file", "파일 없는 들임"),
                    ("file_not_included", "들이지 않은 파일")):
        for x in r[k]:
            print(f"  {head}: {x}")


def _fixture(tmp: Path) -> Path:
    """음성 대조의 임시 리포. 범위의 세 갈래를 하나 이상씩 든다."""
    root = tmp / "repo"
    for rel in ("CrisisFramework/Definition/A.lean", "CrisisFramework/Accounting/B.lean",
                "notebooks/t01-alpha/alpha.ipynb", "notebooks/lib/manifest.py", MANIFEST):
        (root / rel).parent.mkdir(parents=True, exist_ok=True)
        (root / rel).write_text("x\n", encoding="utf-8")
    (root / "papers" / "chapters").mkdir(parents=True)
    (root / "papers" / "main.tex").write_text(
        "\\documentclass{report}\n\\begin{document}\n\\include{chapters/01-one}\n"
        "\\include{chapters/02-two}\n% \\include{chapters/99-off}\n\\end{document}\n",
        encoding="utf-8")
    (root / "papers" / "chapters" / "01-one.tex").write_text(
        "% assigned: CrisisFramework/Definition/A.lean\n"
        "% assigned: CrisisFramework/Accounting/B.lean\n\\chapter{One}\n", encoding="utf-8")
    (root / "papers" / "chapters" / "02-two.tex").write_text(
        "% assigned: notebooks/t01-alpha/\n% assigned: data/manifest.json\n\\chapter{Two}\n",
        encoding="utf-8")
    subprocess.run(["git", "-C", str(root), "init", "-q"], check=True)
    subprocess.run(["git", "-C", str(root), "add", "-A"], check=True)
    return root


def _edit(root: Path, rel: str, old: str, new: str) -> None:
    p = root / rel
    t = p.read_text(encoding="utf-8")
    assert t.count(old) == 1, (rel, old)
    p.write_text(t.replace(old, new), encoding="utf-8")


def selftest() -> int:
    bad = 0
    with tempfile.TemporaryDirectory() as d:
        base = _fixture(Path(d))
        r0 = judge(base)
        if r0["fail"] != 0 or len(r0["scope"]) != 4:
            print(f"  기준 리포가 통과하지 않는다: {r0['fail']} · 범위 {len(r0['scope'])}")
            bad += 1
        one = "papers/chapters/01-one.tex"
        two = "papers/chapters/02-two.tex"
        cases = [
            ("미포착", "miss", lambda r: _edit(r, one, "% assigned: CrisisFramework/Accounting/B.lean\n", "")),
            ("유령", "ghost", lambda r: _edit(r, two, "\\chapter{Two}", "% assigned: CrisisFramework/Nope.lean\n\\chapter{Two}")),
            ("중복", "dup", lambda r: _edit(r, two, "\\chapter{Two}", "% assigned: CrisisFramework/Definition/A.lean\n\\chapter{Two}")),
            ("같은 장의 되풀이", "dup", lambda r: _edit(r, one, "\\chapter{One}", "% assigned: CrisisFramework/Definition/A.lean\n\\chapter{One}")),
            ("어긋난 줄", "near", lambda r: _edit(r, one, "% assigned: CrisisFramework/Accounting/B.lean", "%  Assigned:  CrisisFramework/Accounting/B.lean")),
            ("들이지 않은 파일", "file_not_included", lambda r: _edit(r, "papers/main.tex", "\\include{chapters/02-two}\n", "")),
            ("파일 없는 들임", "inc_missing_file", lambda r: _edit(r, "papers/main.tex", "\\end{document}", "\\include{chapters/03-three}\n\\end{document}")),
            ("들임 중복", "inc_dup", lambda r: _edit(r, "papers/main.tex", "\\end{document}", "\\include{chapters/01-one}\n\\end{document}")),
            ("범위에 든 새 과제", "miss", lambda r: ((r / "notebooks/t02-beta").mkdir(),
                                                (r / "notebooks/t02-beta/beta.ipynb").write_text("x\n"),
                                                subprocess.run(["git", "-C", str(r), "add", "-A"], check=True))),
        ]
        for label, key, inject in cases:
            root = Path(d) / f"case-{label}"
            shutil.copytree(base, root)
            inject(root)
            r = judge(root)
            ok = r["fail"] > r0["fail"] and len(r[key]) > 0
            print(f"  주입 {label}: 적발 {r0['fail']} → {r['fail']} · {key} {len(r[key])} · {'섰다' if ok else '서지 않았다'}")
            bad += 0 if ok else 1
        # 고정 꼴 밖의 평문 주석이 경로를 들어도 적발이 줄지 않고 늘지도 않는다.
        root = Path(d) / "case-plain"
        shutil.copytree(base, root)
        _edit(root, one, "\\chapter{One}",
              "% This chapter draws on CrisisFramework/Accounting/B.lean and notebooks/t01-alpha/.\n\\chapter{One}")
        _edit(root, one, "% assigned: CrisisFramework/Accounting/B.lean\n", "")
        r = judge(root)
        ok = r["miss"] == ["CrisisFramework/Accounting/B.lean"] and r["fail"] == 1
        print(f"  평문 주석만 남긴 배정: 미포착 {len(r['miss'])} · 적발 {r['fail']} · {'섰다' if ok else '서지 않았다'}")
        bad += 0 if ok else 1
    print(f"[음성 대조] 어긋남 {bad}")
    return 1 if bad else 0


def main(argv: list[str]) -> int:
    if argv and argv[0] == "selftest":
        return selftest()
    root = Path(argv[0]).resolve() if argv else ROOT
    r = judge(root)
    report(r)
    return 1 if r["fail"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
