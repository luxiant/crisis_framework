#!/usr/bin/env python3
"""`step12-declshape` 의 본문. 선언의 꼴을 Lean 으로 읽어 A-3 과 C-3 과 L-13 과 L-12 를 잰다.

주석을 걷어낸 사본에서 선언 목록을 훑고, `scripts/DeclShape.lean` 의 사본을 형식층 모듈 전량과 음성 대조의
합성 선언과 함께 임시 디렉터리에 세워 빌드 도구가 세운 환경의 `lean` 으로 돌린 뒤, 그 보고를
`scripts/vstep_declshape.py` 가 판정한다. 주석을 걷어낸 사본을 읽으므로 그 사본을 지우는 발동조건 문법의
`Prop` 금지 단계보다 앞에 선다.

Lean 을 빌드 도구를 거치지 않고 직접 부른다. 그 환경은 step11-leanenv 가 한 번 들였다.
"""

import shutil
import tempfile
from pathlib import Path

import vstep_declprobe
import vstep_declshape

INDENT = " " * 7


def run(ctx) -> None:
    work = Path(tempfile.mkdtemp())
    try:
        if not ctx.stripped:
            ctx.bad("주석을 걷어낸 사본이 없어 선언 목록을 훑을 수 없다")
            return
        vstep_declprobe.run(str(work), ctx.stripped, list(ctx.targets))
        decls: dict[str, str] = {}
        for ln in (work / "decls.tsv").read_text(encoding="utf-8").splitlines():
            if ln:
                layer, name = ln.split("\t")
                decls[name] = layer
        probe = work / "DeclShapeRun.lean"
        probe.write_text(vstep_declshape.compose(str(ctx.root), list(ctx.targets)), encoding="utf-8")
        out = work / "declshape.tsv"
        env = dict(ctx.env)
        env[vstep_declshape.OUT_ENV] = str(out)
        p = ctx.run([ctx.lean_bin(), str(probe)], env=env, merge=True)
        if p.rc != 0 or not out.is_file():
            ctx.indent(p.out.rstrip("\n"))
            ctx.bad("선언의 꼴 프로브가 서지 않았다")
            return
        timeless, errs = vstep_declshape.read_timeless(str(ctx.root / ctx.baseline_doc))
        rows = vstep_declshape.run(out.read_text(encoding="utf-8").splitlines(), decls, timeless, errs)
        for kind, msg in rows:
            if kind == "ok":
                ctx.ok(msg)
            elif kind == "bad":
                ctx.bad(msg)
            elif kind == "rep":
                ctx.rep(msg)
            else:
                ctx.write(INDENT + msg + "\n")
    finally:
        shutil.rmtree(work, ignore_errors=True)
