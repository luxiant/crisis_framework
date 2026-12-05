#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""논문의 장 하나를 줄인 결과가 줄이기 과제의 고정 조건을 지키는지를 재는 결정 세션의 설비.

**이 모듈은 검증 스크립트가 부르지 않는다.** 논문을 약 300쪽으로 줄이는 과제(`papers/tasks/t19-` 부터
`t29-` 까지)의 에이전트와, 그 브랜치를 병합하기 전의 결정 세션이 부른다.

받는 판과 지금의 작업 트리에서 장 파일 하나를 맞대어 다섯 축을 잰다.

- 정의 환경과 정리 환경의 문면이 받는 판과 같은가(환경). 순서와 글자가 모두 같아야 한다.
- 받는 판의 장이 세운 라벨 가운데 지금 어느 장 파일도 세우지 않는 라벨을 다른 장 파일이 가리키는가(라벨).
- 지금 장이 `\\lean` 으로 드는 이름이 받는 판의 장이나 받는 판의 부록 C 에 있는가(새 이름). 부록 C 가 든
  이름은 장이 그 정의를 한 문장으로 설명하며 `\\lean` 으로 부르는 자리라서 새 이름으로 세지 않는다.
- 지금 장이 인용하는 열쇠가 받는 판의 장에도 있는가(새 인용).
- 장 파일의 바이트 수가 상한을 넘는가(크기). 상한을 주지 않으면 재지 않는다.

하나라도 서면 비영으로 끝난다. 환경 밖의 산문에 남은 엠대시와 「reject」 와 「auxiliary lemma」 의
수는 판정에 들지 않고 보고만 한다.

    python3 scripts/shrink_check.py <받는 커밋> <장 파일> [<바이트 상한>]
"""

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ENV = re.compile(r"\\begin\{(definition|theorem)\}.*?\\end\{\1\}", re.S)
LABEL = re.compile(r"\\label\{([^}]*)\}")
LEAN = re.compile(r"\\lean\{([^}]*)\}")
CATENTRY = re.compile(r"\\catentry\{[^}]*\}\{([^}]*)\}")
CITE = re.compile(r"\\(?:text|paren|auto|full)?cites?\*?(?:\[[^\]]*\])*\{([^}]*)\}")
CITES = re.compile(r"\\(?:text|paren)cites((?:\[[^\]]*\])*\{[^}]*\})+")


def keys(text: str) -> set[str]:
    out: set[str] = set()
    for m in CITE.finditer(text):
        out.update(k.strip() for k in m.group(1).split(","))
    for m in CITES.finditer(text):
        for g in re.findall(r"\{([^}]*)\}", m.group(0)):
            out.update(k.strip() for k in g.split(","))
    return {k for k in out if k}


def main(argv: list[str]) -> int:
    if len(argv) < 3:
        print(__doc__)
        return 2
    commit, rel = argv[1], argv[2]
    limit = int(argv[3]) if len(argv) > 3 else None
    old = subprocess.run(["git", "-C", str(ROOT), "show", f"{commit}:{rel}"], check=True,
                         capture_output=True, text=True).stdout
    new = (ROOT / rel).read_text()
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

    others = [p for p in (ROOT / "papers/chapters").glob("*.tex") if p.resolve() != (ROOT / rel).resolve()]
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
        ["git", "-C", str(ROOT), "show", f"{commit}:papers/chapters/C-catalog.tex"],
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

    prose = ENV.sub("", "\n".join(l for l in new.split("\n") if not l.lstrip().startswith("%")))
    print(f"보고만: 엠대시 {prose.count(chr(0x2014))} · reject {len(re.findall(r'reject', prose, re.I))}"
          f" · auxiliary lemma {len(re.findall(r'auxiliary lemma', prose, re.I))}")
    print("통과" if fail == 0 else f"실패 {fail}")
    return 0 if fail == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
