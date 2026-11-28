"""검사나 그 입력이나 원장을 바꾸는 커밋이 음성 대조를 돌린 트리에서만 서게 하는 커밋 앞 가드.

**검증 스크립트가 부르지 않는 결정 세션의 설비다.** 원장 검증기의 검사와 그 입력 블록과 원장을
바꾸는 커밋은 `scripts/wiki_negative_control.py` 를 커밋 앞에서 돌려야 하는데, 그 요구가 문면으로만
서 있으면 그 대조가 커밋 뒤에 도는 어긋남을 재는 자리가 없다. 그래서 대조가 통과한 시점의 인덱스
트리를 표지로 남기고, 커밋 직전에 걸린 깃 훅이 스테이징된 트리가 그 표지와 같은지를 단언한다.

명령은 셋이다.

- `install` 은 리포의 `.git/hooks/pre-commit` 에 이 설비의 `check` 를 부르는 훅을 건다. 훅은 리포에
  실리지 않으므로 클론을 받을 때마다 다시 건다.
- `stamp` 는 작업 트리가 인덱스와 같은지를 단언한 뒤 음성 대조를 돌리고, 종료 코드가 0 이며 그동안
  인덱스 트리가 움직이지 않았으면 그 트리를 `.git/nc-guard-stamp` 에 표지로 남긴다.
- `check` 는 스테이징된 변경이 지켜지는 경로에 닿을 때 표지의 트리가 지금의 인덱스 트리와 같은지를
  단언한다. 닿지 않으면 그냥 통과한다.

`--no-verify` 로 훅을 건너뛰는 커밋은 이 설비가 막지 못한다. 그 길은 결정 세션이 고르는 조작이어서
그 사실이 회차 기록에 남는다.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

# 지켜지는 경로. 원장 검증기의 검사 모듈과 음성 대조 설비와 검사가 읽는 값 정본과 원장과 원장 명세와
# 아크 값 정본이다. 경로는 리포 뿌리에서 본 꼴이다.
GUARDED = (
    re.compile(r"^scripts/check_wiki\.py$"),
    re.compile(r"^scripts/wiki_[^/]+\.py$"),
    re.compile(r"^docs/baseline\.md$"),
    re.compile(r"^docs/decisions/[^/]+$"),
    re.compile(r"^docs/arcs\.json$"),
)
STAMP = "nc-guard-stamp"
HOOK_MARK = "# nc_guard: 음성 대조 표지를 단언하는 커밋 앞 훅"
DEFAULT_COMMAND = [sys.executable, "scripts/wiki_negative_control.py"]


def git(root: Path, *args: str) -> str:
    out = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True)
    if out.returncode != 0:
        raise SystemExit(f"git {' '.join(args)} 가 실패했다: {out.stderr.strip()}")
    return out.stdout


def git_dir(root: Path) -> Path:
    d = Path(git(root, "rev-parse", "--git-dir").strip())
    return d if d.is_absolute() else root / d


def guarded(paths: list[str]) -> list[str]:
    return [p for p in paths if any(g.match(p) for g in GUARDED)]


def cmd_install(root: Path) -> int:
    hook = git_dir(root) / "hooks" / "pre-commit"
    body = ("#!/bin/sh\n" + HOOK_MARK + "\n"
            'root="$(git rev-parse --show-toplevel)" || exit 1\n'
            'exec python3 -I "$root/scripts/nc_guard.py" check --root "$root"\n')
    if hook.exists() and HOOK_MARK not in hook.read_text(encoding="utf-8", errors="replace"):
        print(f"{hook} 에 다른 훅이 서 있어 덮어쓰지 않는다", file=sys.stderr)
        return 1
    hook.parent.mkdir(parents=True, exist_ok=True)
    hook.write_text(body, encoding="utf-8")
    hook.chmod(0o755)
    print(f"훅을 걸었다: {hook}")
    return 0


def cmd_stamp(root: Path, command: list[str]) -> int:
    if git(root, "diff", "--name-only").strip():
        print("작업 트리에 스테이징되지 않은 변경이 있어 표지를 남기지 않는다. 먼저 git add 로 맞춘다",
              file=sys.stderr)
        return 1
    before = git(root, "write-tree").strip()
    started = time.time()
    run = subprocess.run(command, cwd=root)
    after = git(root, "write-tree").strip()
    if run.returncode != 0:
        print(f"음성 대조가 종료 코드 {run.returncode} 로 끝나 표지를 남기지 않는다", file=sys.stderr)
        return run.returncode
    if before != after:
        print("음성 대조가 도는 동안 인덱스 트리가 움직여 표지를 남기지 않는다", file=sys.stderr)
        return 1
    stamp = {"tree": after, "command": command, "seconds": round(time.time() - started, 1),
             "finished": time.strftime("%Y-%m-%dT%H:%M:%S%z")}
    (git_dir(root) / STAMP).write_text(json.dumps(stamp, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"표지를 남겼다: 트리 {after[:12]}")
    return 0


def cmd_check(root: Path) -> int:
    staged = [p for p in git(root, "diff", "--cached", "--name-only").splitlines() if p]
    hit = guarded(staged)
    if not hit:
        return 0
    tree = git(root, "write-tree").strip()
    path = git_dir(root) / STAMP
    stamp = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
    if stamp.get("tree") == tree:
        print(f"음성 대조 표지가 스테이징된 트리 {tree[:12]} 와 같다")
        return 0
    print("커밋을 멈춘다. 스테이징된 변경이 지켜지는 경로에 닿는데 음성 대조 표지가 이 트리의 것이 아니다.",
          file=sys.stderr)
    for p in hit:
        print(f"  - {p}", file=sys.stderr)
    print("  python3 -I scripts/nc_guard.py stamp 로 음성 대조를 돌린 뒤 다시 커밋한다", file=sys.stderr)
    return 1


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("action", choices=("install", "stamp", "check"))
    ap.add_argument("--root", default=".", help="리포 뿌리")
    ap.add_argument("--command", nargs=argparse.REMAINDER,
                    help="stamp 가 돌릴 명령. 주지 않으면 음성 대조 설비를 돌린다")
    a = ap.parse_args(argv)
    root = Path(git(Path(a.root).resolve(), "rev-parse", "--show-toplevel").strip())
    if a.action == "install":
        return cmd_install(root)
    if a.action == "stamp":
        return cmd_stamp(root, a.command or DEFAULT_COMMAND)
    return cmd_check(root)


if __name__ == "__main__":
    sys.exit(main())
