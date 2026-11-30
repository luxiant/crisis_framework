#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""보조 논증의 판정 문단의 꼴을 재는 결정 세션의 설비.

**판정 문단의 꼴과 지목을 재는 측정의 정본은 원장 검증기의 검사 67 이다.** 그 측정은 형식층 갈래 검사의
단위가 들고 이 설비는 그것을 부르기만 하며, 측정을 두 자리에 두면 한쪽을 고칠 때 다른 쪽이 조용히 낡는다.
이 설비가 드는 몫은 둘이다. 하나는 결정 세션이 판정 문단을 고치며 문단마다의 적발을 검증기 전량을 돌리지
않고 보는 자리이고, 다른 하나는 리포의 기록과 원장을 딛는 합성 문단으로 어긋남을 하나씩 주입한 사본마다
그 측정이 적발을 내는지를 재는 자기 시험이다.

쓰는 꼴은 둘이다.

    python3 -I scripts/aux_judgment.py report [--root 리포]
    python3 -I scripts/aux_judgment.py selftest [--root 리포]

`report` 는 리포의 판정 문단마다 적발을 내고, 적발이 하나라도 있으면 종료 코드 1 로 끝난다. `selftest` 는
꼴에 맞는 합성 문단의 적발이 영인지와, 어긋남을 하나씩 주입한 사본마다 적발이 서는지를 잰다. 합성 문단이
판정을 받는 결정과 새 구멍은 원장 번호로 박아 두지 않고 지금의 원장에서 결정 레지스터와 이연 레지스터의
마지막 살아 있는 항목을 꺼낸다. 박아 두면 그 항목이 폐기되는 회차마다 꼴에 맞는 문단에서 적발이 서서 자기
시험이 깨진다.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from wiki_common import Ledger, para_heading  # noqa: E402
from wiki_formal import JUDGMENT_WORD, JudgmentCtx, judgment_findings, judgment_paragraphs  # noqa: E402

ROOT = HERE.parent


SAMPLE = """**보조 논증 판정:** 주장은 합성 문단의 주장이며, 그 자리는 이음이다. 이 주장이 거짓이려면
합성 문단이 그리는 관측이 서야 한다. 이 판정을 원장의 `@RECV@` 이 받는다.
- 인자 1 · 공표 실측 · 할인율의 격자(E-49 §2-11)
- 인자 2 · 제한 실측 · 감독 지표(E-56 §2-7)
- 인자 3 · 측정 불가 · 반사실 미평가(`counterfactualUnevaluated`). 얻지 않은 조달의 액수를 요구한다
- 결합 · 측정 불가
- 우회 · 특징짓기 · 인자 3 · 주장을 상한으로 약하게 한다
- 우회 뒤의 결합 · 제한 실측
- 새 구멍 · `@HOLE@` · 인자 3 · 합성 문단의 남는 독해"""

MUTANTS = (
    ("결합이 가장 낮은 등급과 다르다", "- 결합 · 측정 불가", "- 결합 · 제한 실측"),
    ("측정 불가가 아닌 인자에 우회를 걸었다", "- 우회 · 특징짓기 · 인자 3", "- 우회 · 특징짓기 · 인자 2"),
    ("지목이 없다", "감독 지표(E-56 §2-7)", "감독 지표"),
    ("지목이 닿지 않는다", "(E-49 §2-11)", "(E-49 §99-1)"),
    ("까닭의 생성자가 열거에 없다", "`counterfactualUnevaluated`", "`counterfactualMissing`"),
    ("인자의 번호가 이어지지 않는다", "- 인자 2 ·", "- 인자 4 ·"),
    ("반증의 문장이 없다", "이 주장이 거짓이려면", "이 주장이 틀리려면"),
    ("자리의 낱말이 없다", "그 자리는 이음이다", "그 자리는 연결이다"),
    ("우회 뒤의 결합이 다르다", "- 우회 뒤의 결합 · 제한 실측", "- 우회 뒤의 결합 · 공표 실측"),
    ("우회의 꼴이 여섯에 없다", "- 우회 · 특징짓기", "- 우회 · 약화"),
    ("받는 항목이 결정 레지스터에 없다", "`@RECV@` 이 받는다", "`@HOLE@` 이 받는다"),
    ("새 구멍이 이연 레지스터에 없다", "- 새 구멍 · `@HOLE@`", "- 새 구멍 · `@RECV@`"),
    ("측정 불가에 우회가 없다", "- 우회 · 특징짓기 · 인자 3 · 주장을 상한으로 약하게 한다\n", ""),
)


def _last_live(ctx: JudgmentCtx, reg: str) -> str:
    """그 레지스터의 마지막 살아 있는 항목의 번호. 합성 문단이 박아 둔 번호에 매이지 않게 한다."""
    for e in reversed(ctx.led.reg[reg]):
        cid = e.get("id")
        if cid and cid not in ctx.led.dead:
            return cid
    raise AssertionError("%s 레지스터에 살아 있는 항목이 없다" % reg)


def _ctx(root: Path) -> JudgmentCtx:
    ctx = JudgmentCtx(Ledger(root))
    assert not ctx.problems, "판정이 딛는 실물을 세우지 못했다: %r" % ctx.problems
    return ctx


def selftest(root: Path) -> list[str]:
    ctx = _ctx(root)
    recv, hole = _last_live(ctx, "decisions"), _last_live(ctx, "deferred")

    def fill(s: str) -> str:
        return s.replace("@RECV@", recv).replace("@HOLE@", hole)

    sample = fill(SAMPLE)
    base = judgment_findings(sample, ctx)
    assert not base, "꼴에 맞는 합성 문단에서 적발이 섰다: %r" % base
    out = ["꼴에 맞는 합성 문단의 적발이 영이다 (받는 결정 %s · 새 구멍 %s)" % (recv, hole)]
    for name, a, b in MUTANTS:
        a, b = fill(a), fill(b)
        assert sample.count(a) == 1, "주입 자리가 하나가 아니다: %s" % name
        got = judgment_findings(sample.replace(a, b, 1), ctx)
        assert got, "주입이 잡히지 않았다: %s" % name
        out.append("주입 %s: 적발 %d" % (name, len(got)))
    free = sample.replace("**보조 논증 판정:**", "**합성 문단.**", 1)
    assert para_heading(free) != ctx.form, "자유 머리말 대조의 머리말이 형과 같다"
    out.append("판정 문단이 아닌 문단은 대상에 들지 않는다")
    return out


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["report", "selftest"])
    ap.add_argument("--root", default=str(ROOT))
    a = ap.parse_args(argv)
    root = Path(a.root).resolve()
    if a.mode == "selftest":
        for line in selftest(root):
            print("OK", line)
        return 0
    ctx = _ctx(root)
    rows = judgment_paragraphs(ctx.led)
    bad = 0
    print("명령: python3 -I scripts/aux_judgment.py report --root %s" % root)
    print("유니버스: 선언의 문서화 문면에서 머리말이 예약 낱말 `%s` 을 든 문단" % JUDGMENT_WORD)
    print("판정 문단 %d · 그 문단이 선 선언 %d" % (len(rows), len({d for _f, d, _p in rows})))
    for f, d, p in rows:
        got = judgment_findings(p, ctx)
        bad += len(got)
        print("%s %s: 적발 %d" % (f, d, len(got)))
        for g in got:
            print("  " + g)
    print("적발 합계 %d" % bad)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
