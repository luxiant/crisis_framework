# -*- coding: utf-8 -*-
"""원장 검증기의 검사 가운데 형식층의 Lean 선언과 그 문서화 문면을 유니버스로 드는 검사.

이 단위가 자기 검사의 목록을 `CHECKS` 로 선언하고 러너가 그 목록을 이어 붙인다.
검사의 번호와 단계 id 는 그 선언이 들고 이 파일이 그 계수를 들지 않는다.
"""
from __future__ import annotations

import re
from pathlib import Path

from wiki_common import (
    COUNT_KO_TENS,
    COUNT_KO_UNIT,
    DocDecl,
    EXTRACTION_POINTER,
    HISTORY_PATHS,
    ID_FORM,
    Ledger,
    NAMESPACE_END,
    RESIDENT_DOCS,
    RULE_TOKEN,
    Report,
    TOP_DECL,
    _baseline_block,
    _lean_code,
    doc_pointers,
    exempt,
    extraction_record,
    heading_matches,
    heading_rules,
    para_heading,
)

# 검사 14 의 대응표. SPEC §3.2 가 든다. `meta` 는 층에 갇히지 않으므로 건너뛴다.
LAYER_DIR = {
    "glossary": "CrisisFramework/Glossary",
    "definition": "CrisisFramework/Definition",
    "accounting": "CrisisFramework/Accounting",
    "dynamics": "CrisisFramework/Dynamics",
    "observation": "CrisisFramework/Observation",
}


# 폐기 지목의 면제 선언. 문서 머리에 이 형으로 한 줄을 두고 면제되는 ID 를 열거한다.
DECLARE_LINE = re.compile(r"^\s*\*\*폐기 지목:\*\*(.*)$")


CF_TOKEN = re.compile(r"(?<![0-9A-Za-z-])CF-(\d+)(?![0-9A-Za-z-])")


def check_10(led: Ledger) -> Report:
    r = Report("10", "wiki10-ghost-ref", "폐기된 id 를 살아 있는 것처럼 참조하는 자리가 있는가", "fail")
    dead = led.dead
    early: list[str] = []
    early_owners: list[str] = []

    def id_no(cf) -> int:
        """`CF-<n>` 의 번호. 형식이 아니면 -1 이라 가름에 쓰이지 않는다."""
        m = ID_FORM.match(str(cf or ""))
        return int(m.group(1)) if m else -1

    def judge(e: dict, ref: str, msg: str) -> None:
        """원장 안의 지목 하나를 가른다. 폐기 전이면 보고하고, 폐기 뒤면 승인하거나 실패시킨다."""
        retirer = led.retired_by.get(ref)
        if retirer is not None and id_no(e.get("id")) < id_no(retirer) and exempt("폐기 전 지목"):
            early.append(msg)
            if e.get("id") not in early_owners:
                early_owners.append(e.get("id"))
            return
        if retirer is not None and retirer in (e.get("related") or []):
            return
        r.bad(msg)

    # 폐기 전에 쓰인 지목은 그 시점에 산 대상을 가리킨 역사이므로 실패가 아니라 보고다. ID 가 단조
    # 증가하므로 지목한 항목이 폐기 레코드보다 앞서는지로 가른다. 폐기 뒤에 쓰인 지목만 그 폐기
    # 레코드를 related 에 들 때 승인한다(SPEC §2.1, CF-661).
    # 원장 안. 폐기 레코드 자신의 target 과 original 은 제외한다(SPEC §2.1).
    for name, e in led.entries:
        # 그 자신이 폐기된 항목은 보지 않는다. 폐기된 항목의 지목을 고치는 길이 없고, 그 문면도
        # 폐기 시점의 앎을 담은 역사이기 때문이다.
        if e.get("id") in dead and exempt("폐기된 항목 자신의 지목"):
            continue
        for ref in e.get("related", []) or []:
            if ref in dead:
                judge(e, ref, f"{e.get('id')}: related 가 폐기된 {ref} 를 든다")
        rw = e.get("reopen_when")
        if isinstance(rw, dict) and rw.get("ref") in dead:
            judge(e, rw.get("ref"),
                  f"{e.get('id')}: reopen_when.ref 가 폐기된 {rw.get('ref')} 를 든다")
        if name == "retirements" and exempt("폐기 레코드"):
            continue
        for f in ("statement", "basis", "reason", "candidate", "for"):
            for m in CF_TOKEN.finditer(str(e.get(f) or "")):
                if m.group(0) in dead:
                    judge(e, m.group(0),
                          f"{e.get('id')}: {f} 가 폐기된 {m.group(0)} 를 든다")
    # Lean 의 DD: 표지. 이 자리는 고칠 수 있으므로 폐기와 함께 고치며 가름을 받지 않는다.
    for f, ln, ref in led.dd_markers():
        if ref in dead:
            r.bad(f"{f.relative_to(led.root)}:{ln}: DD: 표지가 폐기된 {ref} 를 가리킨다")
    # docs/ 산문. 역사 기록은 유니버스 밖이다. 그 문면은 그 시점의 앎을 담으므로 낡은 지목이
    # 정당하고 소급해 고치지 않는다. 검사 24 가 쓰는 `HISTORY_PATHS` 를 같이 쓴다(SPEC §2.1).
    for f in led.doc_files:
        rel = str(f.relative_to(led.root))
        if any(rel.startswith(h) for h in HISTORY_PATHS) and exempt("역사 기록"):
            continue
        for i, line in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
            for m in CF_TOKEN.finditer(line):
                if m.group(0) in dead:
                    r.bad(f"{f.relative_to(led.root)}:{i}: 산문이 폐기된 {m.group(0)} 를 든다")
    r.note(f"폐기된 id {len(dead)}건을 유니버스로 훑었다. 유니버스 밖: {list(HISTORY_PATHS)}")
    r.note(f"폐기 전에 쓰인 지목 {len(early)}건 · 그것을 든 항목 {len(early_owners)}개")
    # 보고 줄과 실패 줄을 줄 머리(`-` 와 `·`)로만 가르면 받는 쪽이 눈으로 가르게 된다. 각 줄이
    # 스스로 「폐기 전에 쓰인 지목」임을 들어 문면으로도 갈리게 한다(CF-683).
    for msg in early:
        r.note(f"폐기 전에 쓰인 지목 — {msg}")
    return r


def check_13(led: Ledger) -> Report:
    r = Report("13", "wiki13-dd-target",
               "Lean 줄 주석의 DD: 표지가 실재하고 폐기되지 않은 id 를 가리키는가", "fail")
    marks = led.dd_markers()
    r.note(f"DD: 표지 {len(marks)}개")
    for f, ln, ref in marks:
        if not ID_FORM.match(ref):
            r.bad(f"{f.relative_to(led.root)}:{ln}: 표지 `{ref}` 가 CF-<n> 형식이 아니다")
        elif ref not in led.by_id:
            r.bad(f"{f.relative_to(led.root)}:{ln}: 표지가 없는 항목 {ref} 를 가리킨다")
        elif ref in led.dead:
            r.bad(f"{f.relative_to(led.root)}:{ln}: 표지가 폐기된 {ref} 를 가리킨다")
    return r


def check_14(led: Ledger) -> Report:
    r = Report("14", "wiki14-dd-layer", "DD: 항목의 layer 가 그 파일이 사는 층과 같은가", "fail")
    n = 0
    for f, ln, ref in led.dd_markers():
        e = led.by_id.get(ref)
        if e is None:
            continue
        layer = e.get("layer")
        if layer == "meta" and exempt("메타 층 표지"):
            continue          # 층에 갇히지 않으므로 건너뛴다(SPEC §3.2)
        n += 1
        want = LAYER_DIR.get(layer)
        rel = str(f.relative_to(led.root))
        if want is None:
            r.bad(f"{rel}:{ln}: {ref} 의 layer `{layer}` 가 대응표에 없다")
        elif not rel.startswith(want + "/"):
            r.bad(f"{rel}:{ln}: {ref} 의 layer 가 `{layer}` 인데 파일이 그 층에 없다")
    r.note(f"meta 가 아닌 표지 {n}개를 봤다")
    return r


def check_24(led: Ledger) -> Report:
    r = Report("24", "wiki24-doc-rule-ghost",
               "상주 문서와 Lean 주석의 규율 ID 토큰이 실재하고, 폐기됐으면 그 문서가 선언했는가",
               "fail")
    total = missing = retired = declared = 0
    for rel, text in led.rule_scan_targets():
        # 문서 머리의 선언 줄을 읽어 거기 열거된 ID 의 폐기 지목을 면제한다.
        allow: set = set()
        for line in text.splitlines():
            m = DECLARE_LINE.match(line)
            if m:
                allow |= {x.group(0) for x in RULE_TOKEN.finditer(m.group(1))}
        for i, line in enumerate(text.splitlines(), 1):
            if DECLARE_LINE.match(line) and exempt("폐기 지목 선언"):
                continue                      # 선언 줄 자신은 면제의 근거이지 지목이 아니다
            for m in RULE_TOKEN.finditer(line):
                tok = m.group(0)
                total += 1
                owner = led.name_owner.get(tok)
                if owner is None:
                    missing += 1
                    r.bad(f"{rel}:{i}: `{tok}` 이 어느 항목의 names 에도 없다")
                elif owner in led.dead:
                    if tok in allow and exempt("폐기 지목 선언"):
                        declared += 1
                    else:
                        retired += 1
                        r.bad(f"{rel}:{i}: 폐기된 규율 `{tok}`({owner}) 를 드는데 "
                              f"문서 머리의 폐기 지목 선언에 없다")
    r.note(f"규율 ID 토큰 {total}건. 미실재 {missing} · 선언 없는 폐기 지목 {retired} · "
           f"선언으로 면제된 폐기 지목 {declared}")
    r.note(f"유니버스: 상주 문서 {len(RESIDENT_DOCS) + 1} · Lean {len(led.lean_files)}. "
           f"유니버스 밖: {list(HISTORY_PATHS)}")
    return r


def check_25(led: Ledger) -> Report:
    r = Report("25", "wiki25-marker-missing",
               "Lean 의 최상위 def·theorem·inductive·structure·abbrev 선언마다 DD: 표지가 붙었는가",
               "fail")
    marks = led.dd_markers()
    n_decl = n_mark = missing = 0
    for f in led.lean_files:
        lines = f.read_text(encoding="utf-8").splitlines()
        decls = [(i, m.group(1), m.group(2))
                 for i, ln in enumerate(lines, 1)
                 for m in [TOP_DECL.match(ln)] if m]
        # 그 파일의 표지가 선 줄. 검사 13 과 같은 유니버스라 블록 주석은 들지 않는다.
        mark_lines = sorted(ln for g, ln, _ in marks if g == f)
        n_decl += len(decls)
        n_mark += len(mark_lines)
        prev = 0
        for line_no, kind, name in decls:
            # 앞 선언과 이 선언 사이에 선 표지가 이 선언의 것이다.
            if any(prev < m < line_no for m in mark_lines):
                pass
            else:
                missing += 1
                r.bad(f"{f.relative_to(led.root)}:{line_no}: 최상위 {kind} `{name}` 에 "
                      f"DD: 표지가 없다")
            prev = line_no
    r.note(f"최상위 선언 {n_decl} · 표지 {n_mark} · 누락 {missing}")
    r.note("example 은 정의도 정리도 아니므로 대상이 아니다(SPEC §2.1)")
    return r


# 기각 문단을 가리키는 **예약 낱말**. 검사 33 의 좌변이 이것으로 선다.
#
# 본문의 부분 문자열을 재던 상수를 예약 낱말로 갈음했다. 그 낱말은 기각을 가리키는 머리말에만
# 서는 것이 아니라 산문 안에서도 서므로, 본문을 재면 기각 문단이 아닌 자리에 기각 레지스터의
# 등재가 요구된다. 상수를 지우지 않고 남기는 것은 `HEADING` 블록에서 이 낱말을 골라낼 다른
# 열이 없기 때문이며, 그 항의 규율 ID 를 드는 항이 셋이라 ID 로는 골라지지 않는다. 그래서
# 상수가 남되 **단언이 지키는 부류로 옮겨 간다**(SPEC §2.1).
REJECTION_WORD = "기각한 대체 정의"


def check_33(led: Ledger) -> Report:
    r = Report("33", "wiki33-rejection-registered",
               "경계 안 선언의 docstring 기각 문단마다 기각 레지스터에 for_decl 로 그 선언을 "
               "드는 항목이 있고, for_decl 을 든 항목 전량에 대해 그 선언이 실재하고 그 "
               "docstring 이 기각 문단을 드는가", "fail")
    since, forms = heading_rules(led)
    if since is None:
        r.bad("docs/baseline.md 의 HEADING 블록에 HEADING_SINCE 가 없다")
        return r
    # 상수가 그 블록에 실재하는지 단언한다. 블록에서 빠지면 좌변이 조용히 비므로, 박아 둔
    # 값이 아니라 단언이 지키는 값이 된다.
    if REJECTION_WORD not in forms:
        r.bad(f"docs/baseline.md 의 HEADING 블록에 예약 낱말 `{REJECTION_WORD}` 이 없다")
        return r
    decls = led.doc_decls()
    inside = [d for d in decls if d.no >= since or not exempt("머리말 경계")]

    def has_rejection(d: DocDecl) -> bool:
        """머리말이 그 예약 낱말을 드는 문단을 하나라도 갖는가.

        본문이 아니라 머리말을 본다. 머리말의 뜻과 낱말을 드는지의 판정은 검사 34 가 쓰는
        것과 같은 것을 쓴다(SPEC §2.1).
        """
        return any(h is not None and REJECTION_WORD in h
                   for h in (para_heading(p) for p in d.paras))

    # 좌변. 기각 문단을 하나라도 든 경계 안 선언의 완전 이름.
    left = {d.full: d for d in inside if has_rejection(d)}
    # 우변. `for_decl` 을 든 기각 항목이 가리키는 완전 이름과 그것을 든 항목의 id.
    right: dict[str, list[str]] = {}
    for e in led.reg["rejected"]:
        if e.get("for_decl"):
            right.setdefault(str(e["for_decl"]), []).append(str(e.get("id")))

    missed = ghost = 0
    for full, d in sorted(left.items()):
        if full not in right:
            missed += 1
            r.bad(f"{d.rel}:{d.line}: `{full}` 의 docstring 이 기각 문단을 드는데 기각 "
                  f"레지스터에 그것을 for_decl 로 드는 항목이 없다")
    by_full = {d.full: d for d in decls}
    for full in sorted(right):
        d = by_full.get(full)
        ids = ", ".join(right[full])
        if d is None:
            # 깨진 참조는 경계와 무관하다. 기각 레지스터가 없는 선언을 가리키는 것은 경계
            # 안이든 밖이든 결함이다.
            ghost += 1
            r.bad(f"기각 항목 {ids} 의 for_decl `{full}` 에 해당하는 선언이 리포 소스에 없다")
        elif not has_rejection(d):
            ghost += 1
            r.bad(f"기각 항목 {ids} 의 for_decl `{full}` 의 docstring 이 기각 문단을 "
                  f"들지 않는다")
            # 이 판정에 경계를 걸지 않는다. 경계를 선언의 표지에 걸면 표지가 경계보다 앞인
            # 선언이 좌변과 우변에서 함께 빠지는데, `for_decl` 이 소급되지 않은 선택 필드라
            # 그것을 든 항목은 전부 경계 뒤에 쓰였다. 그래서 경계를 항목 쪽으로 옮긴 것이
            # 소급이 아니다. 좌변은 그대로 경계 안으로 좁혀 둔다(SPEC §2.1).
    # 계수를 맞대지 않는다. 한 선언에 원장 항목이 둘 이상인 것과 기각 문단이 둘 이상인 것이
    # 있어 양쪽 계수가 갈리므로 존재 검사로 둔다(SPEC §2.1).
    outside = sum(1 for d in decls if d.no < since and has_rejection(d))
    r.note(f"유니버스 선언 {len(inside)} · 좌변 {len(left)} · 우변 {len(right)} "
           f"· 좌→우 미포착 {missed} · 우→좌 유령 {ghost} · 경계 HEADING_SINCE={since}")
    r.note(f"경계 밖에서 기각 문단을 든 선언 {outside} "
           f"(소급하지 않기로 한 미등재분의 크기이며 실패가 아니라 보고다)")
    return r


def check_34(led: Ledger) -> Report:
    r = Report("34", "wiki34-heading-form",
               "경계 안 선언의 docstring 문단 머리말이 예약 낱말을 들면 HEADING 블록이 그 "
               "낱말에 둔 형과 같은가", "fail")
    since, forms = heading_rules(led)
    # 블록이 비어 있으면 통과가 아니라 실패다. 가리킬 대상이 없는데 통과시키면 이 검사가
    # 공허해지고, 머리말이 검사 33 의 좌변 앵커이므로 그 탐지도 함께 조용히 빈다.
    if not forms:
        r.bad("docs/baseline.md 의 HEADING 블록이 없거나 비어 있다")
        return r
    if since is None:
        r.bad("docs/baseline.md 의 HEADING 블록에 HEADING_SINCE 가 없다")
        return r
    for word in sorted(forms):
        for form in forms[word]:
            if form.count("*") > 1:
                r.bad(f"HEADING 블록의 형 `{form}` 에 `*` 가 둘 이상이다")
    if r.violations:
        return r

    n_para = n_res = n_free = outside = 0
    for d in led.doc_decls():
        inside = d.no >= since or not exempt("머리말 경계")
        for p in d.paras:
            head = para_heading(p)
            if head is None:
                continue
            hit = sorted(w for w in forms if w in head)
            if inside:
                n_para += 1
                if hit:
                    n_res += 1
                else:
                    n_free += 1
            if not hit:
                continue
            # 한 머리말이 예약 낱말 둘을 들면 그 둘의 형을 합집합으로 받는다.
            if any(heading_matches(f, head) for w in hit for f in forms[w]):
                continue
            if inside:
                r.bad(f"{d.rel}:{d.line}: `{d.full}` 의 머리말 `{head}` 가 예약 낱말 "
                      f"{' · '.join(hit)} 에 걸린 형과 다르다")
            else:
                outside += 1
    r.note(f"유니버스 문단 {n_para} · 예약 낱말을 드는 머리말 {n_res} · 자유 {n_free} "
           f"· 예약 낱말 {len(forms)} · 형 {sum(len(v) for v in forms.values())} "
           f"· 경계 HEADING_SINCE={since}")
    r.note(f"경계 밖에서 형을 어기는 머리말 {outside} "
           f"(소급하지 않기로 한 미정리분의 크기이며 실패가 아니라 보고다)")
    return r


# 검사 38 이 읽는 V-8 의 대상 분할. `docs/baseline.md` §5 의 `EXCL` 블록이며 정본은 같은 파일의
# §7-2-1 이다. 등록 관계를 드는 선언이 하나라 표지도 하나이고 그 번호가 머리말의 경계보다 앞서서
# 경계를 번호로는 가를 수 없으므로, 분할의 이름을 레지스터로 닫는다(SPEC §2.1).
EXCL_BLOCK = re.compile(r"<!-- EXCL:BEGIN -->\n(.*?)<!-- EXCL:END -->", re.S)


EXCL_LINE = re.compile(r"^EXCL=(\S+)$")


# 배타성 문단을 가리키는 **예약 낱말**. 검사 38 이 이것으로 `HEADING` 블록에서 두 형을 꺼내고
# 머리말이 이것을 드는 문단을 고르며, 그 낱말이 블록에 실재하는지를 단언이 지킨다. 검사 33 의
# `REJECTION_WORD` 와 같은 형이다. **두 형의 문면에 실제로 서는 낱말이어야 고르는 자리가 비지
# 않으므로 「배타성」이 아니라 「배타적」이다.** 「배타」만 쓰면 두 형이 함께 걸린다.
EXCLUSIVITY_WORD = "배타적"


# 배타성 문단의 두 꼴을 가르는 조각. 블록의 한 줄이 예약 낱말과 조항과 형만 들고 꼴을 가를 열을
# 두지 않으므로 형의 문면으로 가르며, 그 조각이 두 형 가운데 한쪽에만 서는 것을 단언이 지킨다.
EXCL_ALL_MARK = "모든 쌍이 배타적"


# 검사 38 이 읽는 등록 관계의 선언. 분할과 배타 관계가 전부 그 하나에 서므로 자리를 상수로 둔다.
# 선언이 둘로 갈리면 이 상수가 가리키는 자리가 비어 그 사실이 실패로 드러난다.
EXCL_DECL = "CrisisFramework.Glossary.registry"


# 등록 관계의 본문에서 분할과 배타 관계를 뽑는 꼴. 칸의 목록이 두 줄에 걸친 자리가 이미 있으므로
# 줄 단위로 읽지 않고 본문을 통째로 훑는다.
PARTITIONS_ROW = re.compile(r"\.partitions\s+\.(\w+)\s*\[([^\]]*)\]", re.S)


EXCLUDES_ROW = re.compile(r"\.excludes\s+\.(\w+)\s+\.(\w+)")


PART_ITEM = re.compile(r"\.(\w+)")


# 생성자와 그 docstring. 첫 마디가 그 개념의 한국어 이름이고 배타성 문단의 머리말이 그 이름으로
# 분할을 드므로, 식별자로 선 `EXCL` 블록과 한국어로 선 머리말을 맺는 자리가 이것이다.
CTOR_DOC = re.compile(r"/--\s*(.*?)\s*-/\s*\n\s*\|\s*(\w+)", re.S)


def heading_fill(form: str, head: str) -> str | None:
    """형의 가변 구간에 든 문면. 형과 머리말이 맞지 않으면 None 이다.

    맞는지의 판정은 `heading_matches` 를 그대로 부르고 이 함수는 그 자리의 문면만 꺼낸다. 두
    구현이 갈리면 같은 머리말이 한쪽에서 맞고 다른 쪽에서 비므로 판정을 나누어 쓰지 않는다.
    가변 구간이 하나인 형만 받으며, 그것을 검사 38 이 부르기 전에 단언한다.
    """
    if not heading_matches(form, head):
        return None
    pre, suf = form.split("*", 1)
    return head[len(pre):len(head) - len(suf)]


def registry_code(led: Ledger, d: DocDecl) -> str:
    """등록 관계를 드는 선언의 본문에서 주석을 지우고 코드만 남긴 것.

    본문은 그 선언이 선 줄부터 다음 최상위 선언이나 이름공간의 끝까지다. 검사 38 과 62 가 같은
    본문을 읽으므로 그 자리를 하나로 둔다. 둘로 두면 한쪽의 범위가 바뀔 때 다른 쪽이 옛 범위를
    읽고, 그 어긋남은 두 검사가 같은 선언에서 다른 관계를 보는 꼴로만 남는다.
    """
    lines = (led.root / d.rel).read_text(encoding="utf-8").splitlines()
    end = len(lines)
    for i in range(d.line, len(lines)):
        if TOP_DECL.match(lines[i]) or NAMESPACE_END.match(lines[i]):
            end = i
            break
    return _lean_code("\n".join(lines[d.line - 1:end]))


def excl_registry(led: Ledger) -> tuple[DocDecl, dict[str, list[str]], set[frozenset]] | None:
    """등록 관계를 드는 선언과 그 본문이 든 분할과 배타 관계. 선언이 없으면 None 이다.

    본문은 그 선언이 선 줄부터 다음 최상위 선언이나 이름공간의 끝까지다. 분할은 이름마다 칸의
    목록이고 배타 관계는 순서를 묻지 않는 쌍의 집합이다. V-2 가 그 관계를 대칭으로 두므로
    등록된 순서를 판정에 쓰지 않는다.
    """
    d = next((x for x in led.doc_decls() if x.full == EXCL_DECL), None)
    if d is None:
        return None
    body = registry_code(led, d)
    parts = {m.group(1): PART_ITEM.findall(m.group(2))
             for m in PARTITIONS_ROW.finditer(body)}
    excl = {frozenset(m.groups()) for m in EXCLUDES_ROW.finditer(body)}
    return d, parts, excl


def concept_labels(led: Ledger, rel: str) -> dict[str, str]:
    """생성자 이름과 그 docstring 의 첫 마디. 그 마디가 그 개념의 한국어 이름이다.

    `EXCL` 블록은 분할을 식별자로 들고 배타성 문단의 머리말은 한국어 이름으로 드므로 둘을 맺는
    자리가 있어야 한다. 그 이름을 블록에 다시 적지 않는 까닭은 같은 이름이 두 자리에 살면
    한쪽을 고칠 때 다른 쪽이 조용히 낡기 때문이고, 생성자 docstring 의 첫 마디가 그 이름의
    정본으로 이미 서 있다(SPEC §0.2).
    """
    out: dict[str, str] = {}
    for m in CTOR_DOC.finditer((led.root / rel).read_text(encoding="utf-8")):
        doc = re.sub(r"\s+", " ", m.group(1)).strip()
        out.setdefault(m.group(2), doc.split(".")[0].strip())
    return out


def check_38(led: Ledger) -> Report:
    r = Report("38", "wiki38-partition-exclusivity",
               "EXCL 블록이 든 분할마다 배타성 문단이 하나 있고, 모든 쌍이 배타적이라 적은 "
               "분할은 그 쌍마다 배타 관계가 등록되어 있으며, 배타적이지 않은 쌍이 있다고 적은 "
               "분할은 등록되지 않은 쌍을 갖는가", "fail")
    # 유니버스. 블록이 비어 있으면 통과가 아니라 실패다. 가리킬 대상이 없는데 통과시키면 이
    # 검사가 공허해진다. 검사 28 과 34 와 35 와 37 이 같은 요구를 둔다.
    names = [m.group(1) for m in
             map(EXCL_LINE.match, _baseline_block(led, EXCL_BLOCK).splitlines()) if m]
    if not names:
        r.bad("docs/baseline.md 의 EXCL 블록이 없거나 비어 있다")
        return r
    _, forms = heading_rules(led)
    # 예약 낱말과 두 꼴을 가르는 조각이 그 블록에 실재하는지 단언한다. 블록에서 빠지면 좌변이
    # 조용히 비므로, 박아 둔 값이 아니라 단언이 지키는 값이 된다(검사 33 과 같은 형).
    if EXCLUSIVITY_WORD not in forms:
        r.bad(f"docs/baseline.md 의 HEADING 블록에 예약 낱말 `{EXCLUSIVITY_WORD}` 이 없다")
        return r
    all_forms = [f for f in forms[EXCLUSIVITY_WORD] if EXCL_ALL_MARK in f]
    some_forms = [f for f in forms[EXCLUSIVITY_WORD] if EXCL_ALL_MARK not in f]
    if len(all_forms) != 1 or len(some_forms) != 1:
        r.bad(f"docs/baseline.md 의 HEADING 블록에서 예약 낱말 `{EXCLUSIVITY_WORD}` 의 형이 "
              f"`{EXCL_ALL_MARK}` 를 든 것 {len(all_forms)} 과 들지 않은 것 "
              f"{len(some_forms)} 으로 갈리지 않는다")
        return r
    # 가변 구간이 하나인 것을 단언한다. `heading_fill` 이 그 형만 받고, 검사 34 도 둘 이상인
    # 형을 위반으로 내므로 그 제한이 두 검사에 같이 걸린다.
    for f in forms[EXCLUSIVITY_WORD]:
        if f.count("*") != 1:
            r.bad(f"HEADING 블록의 형 `{f}` 가 가변 구간을 하나 두지 않는다")
    if r.violations:
        return r

    got = excl_registry(led)
    if got is None:
        r.bad(f"등록 관계를 드는 선언 `{EXCL_DECL}` 이 리포 소스에 없다")
        return r
    decl, parts, excl = got
    labels = concept_labels(led, decl.rel)

    # 배타성 문단. 머리말이 예약 낱말을 드는 것을 먼저 고르고 그 뒤에 두 형과 맞대어, 가변
    # 구간의 문면과 두 꼴 가운데 어느 것인지를 함께 얻는다. 고르는 자리를 검사 34 와 같은 꼴로
    # 두므로 낱말을 드는데 어느 형과도 맞지 않는 머리말이 그 검사에서와 같이 위반으로 선다.
    paras: list[tuple[str, bool]] = []
    for p in decl.paras:
        head = para_heading(p)
        if head is None or EXCLUSIVITY_WORD not in head:
            continue
        fill = heading_fill(all_forms[0], head)
        if fill is not None:
            paras.append((fill, True))
            continue
        fill = heading_fill(some_forms[0], head)
        if fill is not None:
            paras.append((fill, False))
            continue
        r.bad(f"{decl.rel}:{decl.line}: `{decl.full}` 의 머리말 `{head}` 가 예약 낱말 "
              f"`{EXCLUSIVITY_WORD}` 을 드는데 그 낱말의 두 형 가운데 어느 것과도 맞지 않는다")

    n_all = n_pair = 0
    for name in names:
        # ㉠ 블록의 이름이 그 선언에서 분할로 실재하는가. 유령 이름을 막는다.
        if name not in parts:
            r.bad(f"EXCL 블록의 `{name}` 을 분할로 드는 partitions 행이 `{EXCL_DECL}` 에 없다")
            continue
        label = labels.get(name)
        if not label:
            r.bad(f"EXCL 블록의 `{name}` 의 한국어 이름을 그 생성자의 docstring 에서 "
                  f"읽을 수 없다")
            continue
        # ㉡ 그 분할의 배타성 문단이 하나인가. 머리말의 가변 구간이 그 한국어 이름으로 시작하는
        # 것을 그 분할의 문단으로 본다. 그 이름에 한정어가 붙어 선 자리가 있어 완전일치로는
        # 맺히지 않는다.
        hit = [x for x in paras if x[0].startswith(label)]
        if len(hit) != 1:
            r.bad(f"{decl.rel}:{decl.line}: EXCL 블록의 `{name}`(`{label}`) 에 걸린 배타성 "
                  f"문단이 {len(hit)} 개다. 하나여야 한다")
            continue
        _, is_all = hit[0]
        cells = parts[name]
        pairs = [frozenset((a, b)) for i, a in enumerate(cells) for b in cells[i + 1:]]
        n_pair += len(pairs)
        missing = [tuple(sorted(x)) for x in pairs if x not in excl]
        if is_all:
            n_all += 1
            # ㉢ 모든 쌍이 배타적이라 적었으면 그 쌍마다 배타 관계가 서야 한다.
            if missing:
                r.bad(f"`{name}` 의 배타성 문단이 모든 쌍이 배타적이라 적는데 배타 관계가 없는 "
                      f"쌍이 있다: " + " · ".join(f"{a} 와 {b}" for a, b in missing))
        elif not missing:
            # ㉣ 배타적이지 않은 쌍이 있다고 적었으면 등록되지 않은 쌍이 하나 이상 있어야 한다.
            # **어느 쌍인지를 본문에서 파싱하지 않는다.** 머리말이 꼴만 가르고 쌍의 판정은 배타
            # 관계의 실물이 내므로, 본문을 읽으면 검사 33 의 좌변을 머리말로 좁힌 결정이 든
            # 오탐의 위험이 이 자리에 다시 선다(SPEC §2.1).
            r.bad(f"`{name}` 의 배타성 문단이 배타적이지 않은 쌍이 있다고 적는데 그 칸의 모든 "
                  f"쌍에 배타 관계가 등록되어 있다")
    outside = sum(1 for p in parts if p not in names)
    r.note(f"EXCL 블록의 분할 {len(names)} · 모든 쌍이 배타적인 것 {n_all} · 쌍의 전량 "
           f"{n_pair} · 블록에 들지 않은 분할 {outside}")
    r.note("블록에 들지 않은 분할은 소급되지 않고 미정리분의 크기만 보고된다(SPEC §2.1)")
    return r


# 검사 62 가 읽는 V-9 의 대상 쌍. `docs/baseline.md` 의 `OVERLAP` 블록이며 한 줄이 쌍 하나를 들고
# 두 개념의 생성자 이름을 세로줄로 가른다. 같은 상위 개념의 정제로 선 쌍 전량을 유니버스로 열면
# 배타가 등록되지 않은 쌍이 많아 그 전량에 문단을 요구하게 되므로, 검사 38 의 `EXCL` 블록과 같은
# 형으로 유니버스를 블록으로 닫는다(SPEC §2.1).
OVERLAP_BLOCK = re.compile(r"<!-- OVERLAP:BEGIN -->\n(.*?)<!-- OVERLAP:END -->", re.S)


OVERLAP_LINE = re.compile(r"^OVERLAP=(\w+)\|(\w+)$")


# 겹침 문단의 형을 `HEADING` 블록에서 꺼내는 **예약 낱말**. 그 블록의 다른 행과 같이 이 낱말이 자기
# 형의 문면에 서므로, 검사 34 가 이 낱말을 든 머리말을 그 형과 맞댄다. 이 검사는 머리말을 낱말로
# 고르지 않고 형과 맞대어 고른다. 형과 맞는 머리말은 이 낱말을 반드시 들고, 낱말을 들면서 형과 맞지
# 않는 머리말은 검사 34 가 받는다. 그 낱말이 블록에 실재하는지와 형이 하나인지를 단언이 지킨다.
OVERLAP_WORD = "겹치되"


REFINES_ROW = re.compile(r"\.refines\s+\.(\w+)\s+\.(\w+)")


def overlap_pairs(led: Ledger) -> list[tuple[str, str]]:
    """`OVERLAP` 블록이 든 쌍. 블록의 줄 순서를 지킨다."""
    return [(m.group(1), m.group(2)) for m in
            map(OVERLAP_LINE.match, _baseline_block(led, OVERLAP_BLOCK).splitlines()) if m]


def registry_refines(led: Ledger, d: DocDecl) -> dict[str, set[str]]:
    """등록 관계의 본문이 든 정제. 하위 개념마다 그 상위 개념의 집합을 낸다."""
    out: dict[str, set[str]] = {}
    for m in REFINES_ROW.finditer(registry_code(led, d)):
        out.setdefault(m.group(1), set()).add(m.group(2))
    return out


def check_62(led: Ledger) -> Report:
    r = Report("62", "wiki62-overlap-paragraph",
               "OVERLAP 블록이 든 쌍마다 두 개념이 같은 상위 개념의 정제로 등록되어 있고 배타 관계가 "
               "등록되지 않았으며, 두 개념의 한국어 이름을 머리말에 함께 든 겹침 문단이 하나 서는가",
               "fail")
    # 유니버스. 블록이 비어 있으면 통과가 아니라 실패다. 가리킬 대상이 없는데 통과시키면 이
    # 검사가 공허해진다. 검사 38 이 같은 요구를 둔다.
    pairs = overlap_pairs(led)
    if not pairs:
        r.bad("docs/baseline.md 의 OVERLAP 블록이 없거나 비어 있다")
        return r
    _, forms = heading_rules(led)
    if OVERLAP_WORD not in forms:
        r.bad(f"docs/baseline.md 의 HEADING 블록에 예약 낱말 `{OVERLAP_WORD}` 이 없다")
        return r
    # 형이 하나이고 가변 구간이 하나인 것을 단언한다. `heading_fill` 이 그 형만 받으며, 형이 둘이면
    # 어느 것으로 고를지가 서지 않는다.
    if len(forms[OVERLAP_WORD]) != 1 or forms[OVERLAP_WORD][0].count("*") != 1:
        r.bad(f"docs/baseline.md 의 HEADING 블록에서 예약 낱말 `{OVERLAP_WORD}` 의 형이 "
              f"{len(forms[OVERLAP_WORD])} 개이거나 가변 구간을 하나 두지 않는다. 형 하나에 "
              f"가변 구간 하나여야 한다")
        return r
    form = forms[OVERLAP_WORD][0]

    got = excl_registry(led)
    if got is None:
        r.bad(f"등록 관계를 드는 선언 `{EXCL_DECL}` 이 리포 소스에 없다")
        return r
    decl, _parts, excl = got
    refines = registry_refines(led, decl)
    labels = concept_labels(led, decl.rel)

    # 겹침 문단. 머리말이 형과 맞는 문단을 고르고 그 가변 구간의 문면을 얻는다. 쌍과 문단을 맺는
    # 것은 그 문면이 두 개념의 한국어 이름을 함께 드는가이며, 이름의 순서와 그 사이의 조사는 보지
    # 않는다.
    fills: list[str] = []
    for p in decl.paras:
        head = para_heading(p)
        fill = heading_fill(form, head) if head is not None else None
        if fill is not None:
            fills.append(fill)

    used: set[int] = set()
    for a, b in pairs:
        # ㉠ 두 개념이 같은 상위 개념의 정제로 등록되어 있는가. 유령 이름과 정제가 아닌 쌍을 막는다.
        if not (refines.get(a, set()) & refines.get(b, set())):
            r.bad(f"OVERLAP 블록의 `{a}` 와 `{b}` 가 `{EXCL_DECL}` 에서 같은 상위 개념의 정제로 "
                  f"등록되어 있지 않다")
        # ㉡ 그 쌍에 배타 관계가 등록되지 않았는가. 등록되어 있으면 겹친다는 문단이 거짓이 된다.
        if frozenset((a, b)) in excl:
            r.bad(f"OVERLAP 블록의 `{a}` 와 `{b}` 에 `{EXCL_DECL}` 이 배타 관계를 등록하고 있다")
        la, lb = labels.get(a), labels.get(b)
        if not la or not lb:
            r.bad(f"OVERLAP 블록의 `{a if not la else b}` 의 한국어 이름을 그 생성자의 "
                  f"docstring 에서 읽을 수 없다")
            continue
        # ㉢ 그 쌍을 드는 겹침 문단이 하나인가.
        hit = [i for i, fill in enumerate(fills) if la in fill and lb in fill]
        used.update(hit)
        if len(hit) != 1:
            r.bad(f"{decl.rel}:{decl.line}: OVERLAP 블록의 `{a}`(`{la}`) 와 `{b}`(`{lb}`) 를 "
                  f"머리말에 함께 든 겹침 문단이 {len(hit)} 개다. 하나여야 한다")

    # 미정리분. 같은 상위 개념의 정제로 선 쌍 가운데 블록에 들지 않은 것이며, 배타 관계가 등록된
    # 것과 등록되지 않은 것을 갈라 낸다. 앞의 것은 이미 정리된 쌍이고 뒤의 것이 겹침 여부가 문면에
    # 서지 않은 쌍이다.
    by_parent: dict[str, set[str]] = {}
    for child, parents in refines.items():
        for parent in parents:
            by_parent.setdefault(parent, set()).add(child)
    siblings: set[frozenset] = set()
    for kids in by_parent.values():
        ks = sorted(kids)
        siblings.update(frozenset((x, y)) for i, x in enumerate(ks) for y in ks[i + 1:])
    outside = siblings - {frozenset(p) for p in pairs}
    n_excl = sum(1 for s in outside if s in excl)
    r.note(f"OVERLAP 블록의 쌍 {len(pairs)} · 겹침 문단 {len(fills)} · 블록의 쌍에 맺히지 않은 "
           f"겹침 문단 {len(fills) - len(used)}")
    r.note(f"같은 상위 개념의 정제로 선 쌍 {len(siblings)} · 블록에 들지 않은 것 {len(outside)} "
           f"(배타 관계가 등록된 것 {n_excl} · 등록되지 않은 것 {len(outside) - n_excl})")
    r.note("블록에 들지 않은 정제 쌍은 소급되지 않고 미정리분의 크기만 보고된다(SPEC §2.1)")
    return r


# 검사 48·49 가 읽는 `SOURCING` 블록. `docs/baseline.md` §5 가 경계와 구절의 최소 길이를 들며,
# 값을 코드에 박지 않고 그 블록이 들게 한다(SPEC §2.1).
SOURCING_BLOCK = re.compile(r"<!-- SOURCING:BEGIN -->\n(.*?)<!-- SOURCING:END -->", re.S)


SOURCING_SINCE_LINE = re.compile(r"^SOURCING_SINCE=(\d+)$")


SOURCING_MINLEN_LINE = re.compile(r"^SOURCING_MINLEN=(\d+)$")


# 배제 사례 문단을 가리키는 **예약 낱말**. 검사 48 의 둘째 몫이 이 낱말로 그 문단을 고르며,
# 검사 33 이 기각 문단을 고르는 것과 같은 형이다. 그 낱말이 `HEADING` 블록에 실재하는지를
# 단언하므로 박아 둔 값이 아니라 **단언이 지키는 값**이다(SPEC §2.1).
EXCLUSION_WORD = "배제하는 사례"


# 조달처 줄의 꼴. 배제 사례 문단의 말미에 서고 기록 번호와 절 번호와 낫표로 감싼 구절을 든다.
# 문단의 공백을 접은 뒤에 맞대므로 줄을 걸쳐 쓴 구절도 한 꼴로 읽힌다.
SOURCING_LINE = re.compile(
    r"조달처:\s*E-(\d{1,3})\s*§\s*(\d+(?:-\d+)*)\s*「([^」]+)」[.\s]*$")


# 추출 기록의 절 제목과 그 파일 이름의 번호. 절 제목은 머리 기호 둘 이상에 번호와 마침표가
# 따르는 줄이며 번호가 그 절의 이름이다.
EXTRACTION_HEADING = re.compile(r"^#{2,}\s*(\d+(?:-\d+)*)\.\s")


def fold(s: str) -> str:
    """공백을 하나로 접고 앞뒤를 떼어 낸다.

    줄을 걸쳐 쓴 문면을 한 꼴로 맞대는 수단이다. 접지 않으면 두 줄에 걸친 조달처 줄과 그
    구절이 지목한 절의 문면과 결코 같아지지 않아 그 자리가 전부 위반으로 잡힌다. 머리말의
    줄바꿈을 접는 `para_heading` 이 같은 사유로 같은 일을 한다.
    """
    return re.sub(r"\s+", " ", s).strip()


def sourcing_rules(led: Ledger) -> tuple[int | None, int | None]:
    """`SOURCING` 블록이 든 경계와 구절의 최소 길이."""
    since: int | None = None
    minlen: int | None = None
    for line in _baseline_block(led, SOURCING_BLOCK).splitlines():
        m = SOURCING_SINCE_LINE.match(line)
        if m:
            since = int(m.group(1))
            continue
        m = SOURCING_MINLEN_LINE.match(line)
        if m:
            minlen = int(m.group(1))
    return since, minlen


def extraction_sections(path: Path) -> dict[str, str]:
    """추출 기록의 절 번호별 본문. 하위 절의 문면은 그 상위 절의 본문에도 든다.

    하위를 품게 두는 까닭은 `§8` 을 지목한 구절이 `§8-3` 에 서 있는 것이 그 절 **안**에 있는
    것이라는 데 있다. 품지 않으면 상위 절을 지목한 자리가 전부 미착지로 잡힌다.

    같은 번호의 절이 둘이면 두 본문을 잇는다. 뒤의 것으로 덮으면 앞 절에 선 구절이 조용히
    사라지고, 그 꼴은 그 기록 자신의 결함이므로 이 사상이 가리지 않는다.
    """
    lines = path.read_text(encoding="utf-8").splitlines()
    heads = [(i, m.group(1)) for i, ln in enumerate(lines)
             for m in [EXTRACTION_HEADING.match(ln)] if m]
    out: dict[str, str] = {}
    for k, (i, no) in enumerate(heads):
        end = len(lines)
        for j, nxt in heads[k + 1:]:
            if not nxt.startswith(no + "-"):
                end = j
                break
        body = "\n".join(lines[i + 1:end])
        out[no] = out[no] + "\n" + body if no in out else body
    return out


def check_48(led: Ledger) -> Report:
    r = Report("48", "wiki48-extraction-sourcing",
               "형식층 docstring 의 추출 기록 지목이 실재하는 기록의 실재하는 절에 닿고, "
               "경계 안 선언의 배제 사례 문단이 조달처 줄을 들며 그 구절이 지목한 그 절 안에 "
               "있는가", "fail")
    since, minlen = sourcing_rules(led)
    # 블록을 읽지 못하면 통과가 아니라 실패다. 경계가 없으면 둘째 몫의 유니버스가 서지 않고
    # 최소 길이가 없으면 구절의 하한이 서지 않는다. 검사 33 과 34 와 41 이 같은 요구를 둔다.
    if since is None:
        r.bad("docs/baseline.md 의 SOURCING 블록에 SOURCING_SINCE 가 없다")
        return r
    if minlen is None:
        r.bad("docs/baseline.md 의 SOURCING 블록에 SOURCING_MINLEN 이 없다")
        return r
    _since, forms = heading_rules(led)
    # 예약 낱말이 그 블록에 실재하는지 단언한다. 블록에서 빠지면 둘째 몫의 좌변이 조용히
    # 비므로, 박아 둔 값이 아니라 단언이 지키는 값이 된다. 검사 33 이 같은 자리를 둔다.
    if EXCLUSION_WORD not in forms:
        r.bad(f"docs/baseline.md 의 HEADING 블록에 예약 낱말 `{EXCLUSION_WORD}` 이 없다")
        return r

    cache: dict[int, dict[str, str]] = {}

    def secs(n: int) -> dict[str, str]:
        """그 번호의 기록의 절 모음. 기록마다 한 번만 읽는다."""
        if n not in cache:
            f = extraction_record(led, n)
            cache[n] = extraction_sections(f) if f is not None else {}
        return cache[n]

    # ㉠ 착지. 지목이 실재하는 기록의 실재하는 절에 닿는가.
    ptrs = doc_pointers(led)
    landed = 0
    for rel, line, n, sec in ptrs:
        f = extraction_record(led, n)
        if f is None:
            r.bad(f"{rel}:{line}: 지목 `E-{n:02d} §{sec}` 의 번호에 해당하는 추출 기록이 없다")
            continue
        if sec not in secs(n):
            r.bad(f"{rel}:{line}: 지목 `E-{n:02d} §{sec}` 의 절이 `{f.name}` 에 없다")
            continue
        landed += 1
    # ㉡ 조달처. 경계 안 선언의 배제 사례 문단마다 말미의 조달처 줄과 그 구절을 본다.
    n_in = n_out = 0
    for d in led.doc_decls():
        for p in d.paras:
            head = para_heading(p)
            if head is None or EXCLUSION_WORD not in head:
                continue
            m = SOURCING_LINE.search(fold(p))
            if d.no < since and exempt("조달처 경계"):
                # 경계 밖은 소급하지 않는다. 그 문면이 영구 문면이고 D-2 가 요구하는 세
                # 항목이 경계 이전에도 서 있으므로, 조달처만 뒤에 걸린 것이다.
                if m is None:
                    n_out += 1
                continue
            n_in += 1
            if m is None:
                r.bad(f"{d.rel}:{d.line}: `{d.full}` 의 배제 사례 문단이 말미에 조달처 "
                      f"줄을 들지 않는다")
                continue
            n, sec, phrase = int(m.group(1)), m.group(2), fold(m.group(3))
            if sec not in secs(n):
                continue          # 착지의 몫이 그 자리를 이미 냈다
            if len(phrase) < minlen:
                r.bad(f"{d.rel}:{d.line}: `{d.full}` 의 조달처 구절의 길이 {len(phrase)} 가 "
                      f"최소 길이 {minlen} 보다 짧다")
                continue
            if phrase not in fold(secs(n)[sec]):
                r.bad(f"{d.rel}:{d.line}: `{d.full}` 의 조달처 구절이 지목한 "
                      f"`E-{n:02d} §{sec}` 안에 없다")
    r.note(f"형식층 docstring 의 지목 {len(ptrs)} · 그 가운데 착지한 것 {landed} "
           f"· 지목이 가리킨 기록 {len({n for _r, _l, n, _s in ptrs})}")
    r.note(f"경계 안 선언의 배제 사례 문단 {n_in} · 경계 SOURCING_SINCE={since} "
           f"· 구절의 최소 길이 SOURCING_MINLEN={minlen}")
    r.note(f"경계 밖에서 조달처 줄을 들지 않는 배제 사례 문단 {n_out} "
           f"(소급하지 않기로 한 미조달분의 크기이며 실패가 아니라 보고다)")
    return r


# 검사 57 의 유니버스. CQ 고정 파일의 머리 블록과 값 정본의 CQ 고정 절 둘로 닫는다. 영구 문면 전량으로
# 열면 다른 것을 세는 수사가 거짓 양성으로 서고 그 가운데 참인 것이 묻힌다(SPEC §2.1).
CQ_FIXED_FILE = "CrisisFramework/Observation/CompetencyQuestion.lean"


CQ_FIXED_SECTION_DOC = "docs/baseline.md"


# 머리 블록은 파일 맨 앞의 `/- -/` 다. docstring 의 `/--` 는 머리가 아니므로 받지 않는다.
CQ_HEAD_BLOCK = re.compile(r"\A\s*/-(?!-)(.*?)-/", re.S)


CQ_FIXED_SECTION_HEAD = re.compile(r"^## \d+\. CQ 고정 절")


CQ_NEXT_SECTION = re.compile(r"^## ", re.M)


# 걷어내는 것 둘. 기계 판독 블록은 값을 줄로 들어 번호가 수사처럼 읽히고, 식별자는 `CQ-fin-12`
# 처럼 번호를 품어 `CQ-fin` 뒤에 수가 오는 꼴로 읽힌다. 블록 이름을 대문자 꼴로만 받아 이 꼴이
# 검사 46 의 유니버스에 들지 않게 한다.
MACHINE_BLOCK = re.compile(r"<!--\s*[A-Z][A-Z0-9]*:BEGIN\s*-->.*?<!--\s*[A-Z][A-Z0-9]*:END\s*-->", re.S)


IDENTIFIER_WITH_NO = re.compile(r"(?<![0-9A-Za-z-])[A-Za-z]+(?:-[A-Za-z]+)*-[0-9]+(?![0-9A-Za-z-])")


# 수사의 꼴. 검사 40 의 두 표에서 지어 쓰고, 관형형을 더한다. 관형형이 없으면 「열한 물음」 처럼
# 명사를 꾸미는 자리가 그물 밖에 남으며 이 검사가 찾는 것이 바로 그 자리다. 아라비아 숫자도 받는다.
CQ_KO_ATTRIBUTIVE = {"하나": "한", "둘": "두", "셋": "세", "넷": "네", "스물": "스무"}


_CQ_UNITS = [w for u in COUNT_KO_UNIT for w in {u, CQ_KO_ATTRIBUTIVE.get(u, u)}]


_CQ_TENS = [w for t in COUNT_KO_TENS for w in {t, CQ_KO_ATTRIBUTIVE.get(t, t)}]


CQ_NUMERAL = "(?:" + "|".join(sorted(
    set(_CQ_UNITS + _CQ_TENS + [t + u for t in COUNT_KO_TENS for u in _CQ_UNITS]),
    key=len, reverse=True)) + r"|[0-9]+)"


# 꼴 둘. ㉠ 수사가 「물음」·「항」·「선언」을 바로 꾸미는 자리이며 수량 단위 「개」와 조사 「의」가
# 사이에 끼는 것을 받는다. 「항목」 은 다른 낱말이라 뺀다. 서수 「째」 는 수사 뒤에 붙어 명사와
# 떨어지므로 이 꼴에 들지 않는다. ㉡ `CQ-fin` 뒤에 수사가 바로 오는 자리이며, 수사 뒤에는 조사
# 하나까지만 받아 「세운다」 같은 낱말의 머리가 수사로 읽히지 않게 한다.
CQ_COUNT_MODIFIER = re.compile(
    r"(?<![0-9A-Za-z가-힣])(" + CQ_NUMERAL + r")\s*(?:개\s*)?(?:의\s*)?(물음|항(?!목)|선언)")


CQ_COUNT_AFTER_ID = re.compile(
    r"`?CQ-fin`?\s*(" + CQ_NUMERAL + r")(?!째)"
    r"(?=[^가-힣]|$|(?:의|이|가|은|는|을|를|과|와|에|도|만|이다|이며|이고|으로|로)(?![가-힣]))")


def cq_count_universe(led: Ledger, r: Report) -> list[tuple[str, str]]:
    """검사 57 의 (표시 이름, 걷어낸 뒤의 문면). 자리를 찾지 못하면 그 사실을 실패로 낸다."""
    out: list[tuple[str, str]] = []
    f = led.root / CQ_FIXED_FILE
    if not f.is_file():
        r.bad(f"{CQ_FIXED_FILE} 이 없다")
    else:
        m = CQ_HEAD_BLOCK.match(f.read_text(encoding="utf-8"))
        if m is None:
            r.bad(f"{CQ_FIXED_FILE} 의 머리 블록을 찾지 못했다")
        else:
            out.append((f"{CQ_FIXED_FILE} 의 머리 블록", m.group(1)))
    g = led.root / CQ_FIXED_SECTION_DOC
    if not g.is_file():
        r.bad(f"{CQ_FIXED_SECTION_DOC} 이 없다")
    else:
        lines = g.read_text(encoding="utf-8").splitlines(keepends=True)
        at = next((i for i, ln in enumerate(lines) if CQ_FIXED_SECTION_HEAD.match(ln)), None)
        if at is None:
            r.bad(f"{CQ_FIXED_SECTION_DOC} 에서 CQ 고정 절의 제목을 찾지 못했다")
        else:
            body = "".join(lines[at:])
            nxt = CQ_NEXT_SECTION.search(body, len(lines[at]))
            out.append((f"{CQ_FIXED_SECTION_DOC} 의 CQ 고정 절",
                        body[:nxt.start()] if nxt else body))
    return [(name, IDENTIFIER_WITH_NO.sub(" ", MACHINE_BLOCK.sub(" ", text)))
            for name, text in out]


def check_57(led: Ledger) -> Report:
    r = Report("57", "wiki57-cq-count-numeral",
               "CQ 고정 파일의 머리 블록과 값 정본의 고정 절이 그 항의 계수를 수사로 들지 않는가",
               "fail")
    places = cq_count_universe(led, r)
    hits = 0
    for name, text in places:
        found = ([m.group(0) for m in CQ_COUNT_MODIFIER.finditer(text)]
                 + [m.group(0) for m in CQ_COUNT_AFTER_ID.finditer(text)])
        hits += len(found)
        for h in found:
            r.bad(f"{name} 에 CQ 항의 계수를 드는 수사가 선다: 「{h}」")
        r.note(f"{name} — 걷어낸 뒤 {len(text)} 글자")
    r.note(f"유니버스 {len(places)} 자리 · 적발 {hits}")
    return r


# 검사 60 이 읽는 자리와 꼴. 유니버스는 회계층 파일 전량이고 `Rat/` 도 든다. 층을 정하는 것이
# 디렉터리이므로 그 아래를 전부 훑는다.
CURRENCY_GUARD_DIR = "CrisisFramework/Accounting"


# 최상위 선언의 머리. 주석과 문서화 문면을 걷어낸 뒤에 읽으므로 머리말 줄이 끼지 않는다.
CURRENCY_GUARD_DECL = re.compile(
    r"^(?:@\[[^\]\n]*\]\s*)?(?:(?:private|protected|noncomputable|partial|unsafe)\s+)*"
    r"(def|theorem|lemma|abbrev|instance|example|structure|inductive|class|opaque)\b"
    r"[ \t]*([^\s:({\[]*)", re.M)


# 선언이 아닌 최상위 명령. 마지막 선언의 몸이 그 뒤 명령까지 번지지 않게 끊는다.
CURRENCY_GUARD_STOP = re.compile(
    r"^(?:end|namespace|section|open|variable|universe|set_option|attribute|#\w+)\b", re.M)


# 청구권의 금액 항을 평가하는 문면. 색인이 다른 색인의 투영을 거쳐도 받는다.
CURRENCY_GUARD_AMOUNT = re.compile(
    r"evalTerm\s+[\w.']+\s+\(\s*[\w.']+\.assign\s+(?:[\w.']+|\([^()]*\)(?:\.[\w']+)*)\s*\)\.amount")


# 청구권의 표시 통화를 비교하는 문면. 좌변이든 우변이든 받는다.
CURRENCY_GUARD_CUR = re.compile(r"\.currency\s*=|=\s*\((?:[^()]|\([^()]*\))*\)\.currency\b")


CURRENCY_GUARD_OPEN = "([{⟨"


CURRENCY_GUARD_CLOSE = ")]}⟩"


def sum_terms(code: str) -> list[str]:
    """코드 문면의 합 기호마다 그 합의 항.

    바인더 뒤 첫 쉼표에서 시작해 괄호 균형을 따라가고, 같은 깊이의 비교 연산자나 정의 기호나
    전술 진입에서 멈춘다. 그 합을 감싼 괄호가 닫혀도 멈춘다. 항을 선언 본문 전량으로 잡으면
    타입클래스 바인더의 결정 가능 등식이 그 안에 들어 가드로 읽히므로 항으로 좁힌다.
    """
    out: list[str] = []
    n = len(code)
    for m in re.finditer("∑", code):
        # 바인더의 쉼표. 바인더 안의 괄호는 건너뛴다.
        k, depth = m.end(), 0
        while k < n:
            ch = code[k]
            if ch in CURRENCY_GUARD_OPEN:
                depth += 1
            elif ch in CURRENCY_GUARD_CLOSE:
                depth -= 1
            elif ch == "," and depth == 0:
                break
            k += 1
        if k >= n:
            continue
        start = k = k + 1
        depth = 0
        while k < n:
            ch = code[k]
            if ch in CURRENCY_GUARD_OPEN:
                depth += 1
            elif ch in CURRENCY_GUARD_CLOSE:
                if depth == 0:
                    break
                depth -= 1
            elif depth == 0:
                if code.startswith(":=", k):
                    break
                if ch in "≤≥≠":
                    break
                if ch == "=" and not code.startswith("=>", k):
                    break
                if ch in "<>" and not code.startswith(("<;>", "<|", "<-", "<$>"), k) \
                        and not (ch == ">" and k > 0 and code[k - 1] in "=-<|"):
                    break
                if code.startswith("by", k) and (k == 0 or not (code[k - 1].isalnum()
                                                                  or code[k - 1] in "_.'")) \
                        and (k + 2 >= n or not (code[k + 2].isalnum() or code[k + 2] in "_'")):
                    break
            k += 1
        out.append(code[start:k])
    return out


def currency_guard_decls(root: Path) -> list[tuple[str, str, int, int]]:
    """유니버스의 선언마다 (파일, 이름, 그 선언의 금액 합의 수, 그 가운데 표시 통화 판정이 든 수)."""
    res: list[tuple[str, str, int, int]] = []
    d = root / CURRENCY_GUARD_DIR
    for f in sorted(d.rglob("*.lean")):
        code = _lean_code(f.read_text(encoding="utf-8"))
        heads = list(CURRENCY_GUARD_DECL.finditer(code))
        for i, h in enumerate(heads):
            end = heads[i + 1].start() if i + 1 < len(heads) else len(code)
            stop = CURRENCY_GUARD_STOP.search(code, h.end(), end)
            body = code[h.start():stop.start() if stop else end]
            terms = [t for t in sum_terms(body) if CURRENCY_GUARD_AMOUNT.search(t)]
            if not terms:
                continue
            guarded = sum(1 for t in terms if CURRENCY_GUARD_CUR.search(t))
            res.append((str(f.relative_to(root)), h.group(2) or h.group(1), len(terms), guarded))
    return res


def check_60(led: Ledger) -> Report:
    r = Report("60", "wiki60-currency-guard",
               "회계층에서 합의 피가수가 청구권의 금액 항을 평가하는 선언마다 그 합의 항에 "
               "표시 통화 판정이 드는가", "fail")
    if not (led.root / CURRENCY_GUARD_DIR).is_dir():
        r.bad(f"{CURRENCY_GUARD_DIR}/ 가 없다")
        return r
    decls = currency_guard_decls(led.root)
    # 유니버스가 비면 어느 선언도 적발되지 않아 0 으로 난다. 검사 58 과 59 가 같은 요구를 둔다.
    if not decls:
        r.bad(f"{CURRENCY_GUARD_DIR}/ 에서 합의 항이 청구권의 금액 항을 평가하는 선언을 하나도 "
              "찾지 못했다")
        return r
    hit = [(f, n, t, g) for f, n, t, g in decls if g < t]
    for f, n, t, g in hit:
        r.bad(f"{f} 의 `{n}` 이 청구권의 금액을 더하는 합 {t} 가운데 {t - g} 의 항에 표시 통화 "
              "판정을 두지 않는다")
    r.note(f"유니버스의 선언 {len(decls)} · 모든 합의 항에 표시 통화 판정이 든 것 "
           f"{len(decls) - len(hit)} · 들지 않은 것 {len(hit)}")
    if hit:
        r.note("적발된 선언: " + " · ".join(f"`{n}`" for _f, n, _t, _g in hit))
    return r


# 형식층 문면이 결손을 구멍으로 등재되었다고 적는 구절. 그 구절이 선 문단이 살아 있는 이연 항목의
# 번호를 들어야 구멍의 폐기가 그 문면에 닿는다. 번호 없이 서면 구멍이 폐기되어도 폐기된 번호를 산 것처럼
# 드는 자리를 재는 검사 10 이 그 문면을 보지 못한다(SPEC §2).
# **구멍과 조사 사이의 공백을 허용하고 구멍으로 남아 있다고 적는 꼴을 함께 받는다**(CF-4987). 줄바꿈이
# 그 사이에 들어가 공백을 접은 문면에 띄어 쓴 꼴이 서고, 남아 있다고 적는 자리도 구멍이 서 있다는 주장이다.
# 등재하면 결손이 구멍으로 올라간다는 가정문은 구멍이 서 있다는 주장이 아니므로 받지 않는다.
HOLECLAIM_PHRASE = re.compile(r"구멍 ?으로 (?:등재|남아 있)")
HOLECLAIM_BLOCK = re.compile(r"<!-- HOLECLAIM:BEGIN -->\n(.*?)<!-- HOLECLAIM:END -->", re.S)
HOLECLAIM_LINE = re.compile(r"^HOLECLAIM_UNCITED=([0-9]+)$", re.M)
# 주석 블록. 선언의 docstring 과 모듈 문서와 파일 머리의 블록 주석을 함께 받는다. 그 구절이 파일 머리에도
# 서므로 docstring 만 받으면 그 자리가 그물 밖에 남는다.
COMMENT_BLOCK = re.compile(r"/-(.*?)-/", re.S)
PARA_SEP = re.compile(r"\n[ \t]*\n")


def hole_claim_paras(led: Ledger) -> list[tuple[str, int, list[str]]]:
    """형식층 파일의 주석 블록을 빈 줄로 가른 문단 가운데 그 구절이 선 것. (경로, 줄, 그 문단이 든 원장 번호) 다.

    **구절을 공백을 접은 뒤에 찾는다.** 그 구절이 줄바꿈으로 갈린 자리가 있어 접지 않으면 그 문단이 그물
    밖으로 빠진다. 문단을 단위로 두는 까닭은 요구가 같은 문단이 번호를 드는 것이기 때문이다.
    """
    out: list[tuple[str, int, list[str]]] = []
    for f in led.lean_files:
        src = f.read_text(encoding="utf-8")
        rel = str(f.relative_to(led.root))
        for b in COMMENT_BLOCK.finditer(src):
            body, base = b.group(1), b.start(1)
            seps = list(PARA_SEP.finditer(body))
            starts = [0] + [m.end() for m in seps]
            ends = [m.start() for m in seps] + [len(body)]
            for s, e in zip(starts, ends):
                para = body[s:e]
                if not HOLECLAIM_PHRASE.search(fold(para)):
                    continue
                lead = len(para) - len(para.lstrip())
                line = src.count("\n", 0, base + s + lead) + 1
                ids = sorted({f"CF-{m.group(1)}" for m in CF_TOKEN.finditer(para)},
                             key=lambda x: int(x[3:]))
                out.append((rel, line, ids))
    return out


def check_66(led: Ledger) -> Report:
    r = Report("66", "wiki66-hole-claim",
               "형식층 문면이 결손을 구멍으로 등재되었거나 남아 있다고 적는 문단마다 폐기된 원장 번호를 들지 않고, "
               "살아 있는 이연 항목의 번호를 들지 않은 문단의 계수가 값 정본의 상한을 넘지 않는가", "fail")
    m = HOLECLAIM_LINE.search(_baseline_block(led, HOLECLAIM_BLOCK))
    if m is None:
        r.bad("docs/baseline.md 의 HOLECLAIM 블록에서 HOLECLAIM_UNCITED 를 읽지 못했다")
        return r
    cap = int(m.group(1))
    live_holes = {e.get("id") for e in led.reg["deferred"] if e.get("id") not in led.dead}
    paras = hole_claim_paras(led)
    uncited: list[str] = []
    for rel, line, ids in paras:
        for i in ids:
            if i in led.dead:
                r.bad(f"{rel}:{line}: 구멍으로 등재되었다는 문단이 폐기된 {i} 를 든다")
        if not any(i in live_holes for i in ids):
            uncited.append(f"{rel}:{line}")
    r.note(f"그 구절이 선 문단 {len(paras)} · 살아 있는 이연 번호를 든 문단 {len(paras) - len(uncited)} · "
           f"번호를 들지 않은 문단 {len(uncited)} · 상한 HOLECLAIM_UNCITED={cap}")
    if len(uncited) > cap:
        r.bad(f"번호를 들지 않은 문단 {len(uncited)} 이 HOLECLAIM_UNCITED={cap} 보다 많다. 새로 선 자리에 "
              f"살아 있는 이연 번호를 든다: " + ", ".join(uncited))
    elif len(uncited) < cap:
        r.note(f"번호를 들지 않은 문단 {len(uncited)} 이 HOLECLAIM_UNCITED={cap} 보다 {cap - len(uncited)} 적다. "
               "그 값은 줄어들 수 있고 늘어날 수 없으므로 블록을 지금의 계수로 다시 심을 수 있다")
    return r



# ------------------------------------------------------------ 검사 67 · 보조 논증의 판정 문단
#
# 판정 문단은 머리말이 값 정본의 머리말 블록이 예약 낱말 `보조 논증` 에 둔 형인 문단이다. 그 형을 이 단위가
# 상수로 들지 않고 그 블록에서 꺼낸다. 문단은 「주장은」 으로 시작하는 산문과 목록의 항으로 서고, 한 선언이
# 주장을 둘 이상 들면 「주장은」 으로 시작하는 줄에서 산문과 항이 되풀이된다.
#
# **등급과 자리와 우회의 꼴의 낱말은 박아 둔 값이 아니라 단언이 지키는 값이다.** 그 낱말을 정한 원장 항목의
# 문면에 낱말이 실재하는지를 검사가 재고, 원장이 수정되지 않으므로 그 문면은 구조적으로 바뀌지 않는다.
# 판정 불가 까닭의 생성자 목록은 이 단위가 들지 않고 관측층 소스에서 뽑는다.
JUDGMENT_WORD = "보조 논증"
JUDGMENT_GRADES = ("공표 실측", "제한 실측", "대리 추정", "측정 불가")
JUDGMENT_SITES = ("이음", "넓힘", "정당화", "행태 전제")
JUDGMENT_FORMS = ("특징짓기", "물음 밖", "외생 입력", "기존 규율의 흡수", "범위 밖", "쓰는 자리의 단언")
JUDGMENT_WORDS_FROM = ((JUDGMENT_GRADES, "CF-4961"), (JUDGMENT_SITES, "CF-4960"),
                       (JUDGMENT_FORMS, "CF-4873"))
JUDGMENT_REASON_FILE = "CrisisFramework/Observation/CompetencyQuestion.lean"
JUDGMENT_REASON_BLOCK = re.compile(r"inductive UndeterminedReason where\n(.*?)\n\s*deriving", re.S)
JUDGMENT_REASON_CTOR = re.compile(r"^\s*\|\s*(\w+)\s*$", re.M)
JUDGMENT_ITEM = re.compile(r"^- (인자 (\d+)|결합|우회 뒤의 결합|우회|새 구멍) · (.*)$", re.S)
JUDGMENT_RECEIVER = re.compile(r"이 판정을 원장의 `?(CF-\d+)`? (?:이|가) 받는다")
JUDGMENT_CF = re.compile(r"\bCF-\d+\b")
JUDGMENT_BACKTICK = re.compile(r"`([^`]+)`")


class JudgmentCtx:
    """판정이 딛는 리포의 실물. 원장과 추출 기록과 판정 불가 까닭의 생성자와 머리말의 형이다.

    **실물을 세우지 못한 사유를 단언으로 터뜨리지 않고 `problems` 에 모은다.** 검사가 그 사유를 실패로
    내야 검증기의 다른 검사가 그대로 돌기 때문이다.
    """

    def __init__(self, led: Ledger):
        self.led = led
        self.problems: list[str] = []
        _since, forms = heading_rules(led)
        fs = forms.get(JUDGMENT_WORD) or []
        self.form = fs[0] if len(fs) == 1 else None
        if self.form is None:
            self.problems.append(f"docs/baseline.md 의 HEADING 블록에서 예약 낱말 `{JUDGMENT_WORD}` 의 형이 "
                                 f"하나로 서지 않는다: {fs}")
        for words, src in JUDGMENT_WORDS_FROM:
            e = led.by_id.get(src)
            if e is None:
                self.problems.append(f"낱말을 정한 원장 항목 {src} 가 없다")
                continue
            text = (e.get("statement") or "") + (e.get("basis") or "")
            missing = [w for w in words if w not in text]
            if missing:
                self.problems.append(f"원장 항목 {src} 의 문면에 낱말이 없다: {missing}")
        f = led.root / JUDGMENT_REASON_FILE
        m = JUDGMENT_REASON_BLOCK.search(f.read_text(encoding="utf-8")) if f.is_file() else None
        self.reasons = set(JUDGMENT_REASON_CTOR.findall(m.group(1))) if m else set()
        if not self.reasons:
            self.problems.append(f"{JUDGMENT_REASON_FILE} 에서 판정 불가 까닭의 생성자를 찾지 못했다")
        self._secs: dict[int, dict[str, str]] = {}

    def lands(self, n: int, sec: str) -> bool:
        if n not in self._secs:
            f = extraction_record(self.led, n)
            self._secs[n] = extraction_sections(f) if f is not None else {}
        return sec in self._secs[n]

    def live(self, reg: str, cid: str) -> bool:
        return any(e.get("id") == cid for e in self.led.reg[reg]) and cid not in self.led.dead


def judgment_blocks(body: str) -> list[tuple[str, list[tuple[str, str | None, str]]]]:
    """본문을 주장의 묶음으로 가른다. 묶음은 (산문, [(항의 갈래, 인자 번호, 설명)]) 이다."""
    blocks: list[list] = []
    cur_items: list[list] | None = None
    for raw in body.split("\n"):
        ln = raw.strip()
        if not ln:
            continue
        if ln.startswith("주장은") and (not blocks or cur_items):
            blocks.append([ln, []])
            cur_items = blocks[-1][1]
            continue
        if not blocks:
            blocks.append([ln, []])
            cur_items = blocks[-1][1]
            continue
        if ln.startswith("- "):
            m = JUDGMENT_ITEM.match(ln)
            if m:
                kind = "인자" if m.group(1).startswith("인자") else m.group(1)
                cur_items.append([kind, m.group(2), m.group(3)])
            else:
                cur_items.append(["?", None, ln])
            continue
        if cur_items:
            cur_items[-1][2] += " " + ln
        else:
            blocks[-1][0] += " " + ln
    return [(fold(p), [(k, n, fold(t)) for k, n, t in items]) for p, items in blocks]


def _judgment_grade_min(gs: list[str]) -> str | None:
    return max(gs, key=JUDGMENT_GRADES.index) if gs else None


def judgment_findings(text: str, ctx: JudgmentCtx) -> list[str]:
    """판정 문단 하나의 적발.

    재는 것은 셋이다. 산문이 「주장은」 으로 시작하고 「그 자리는」 이 든 문장이 자리의 낱말 넷 가운데 하나만
    들며 「이 주장이 거짓이려면」 이 서고, 첫 묶음이 판정을 받는 결정을 들며 그 항목이 살아 있는가. 인자의 항이
    `- 인자 <번호> · <등급> · <설명>` 이고 번호가 하나부터 이어지며, 측정 불가가 아닌 등급은 실재하는 기록의
    실재하는 절을 지목하고 대리 추정은 전제를 들며 측정 불가는 판정 불가 까닭의 생성자를 하나 백틱으로 드는가.
    결합이 인자의 가장 낮은 등급과 같고, 결합이 측정 불가이면 측정 불가인 인자마다 우회나 새 구멍이 서며, 우회의
    꼴과 우회 뒤의 결합이 맞고 새 구멍의 항목이 살아 있는가.
    """
    out: list[str] = []
    head = para_heading(text)
    if head != ctx.form:
        return [f"머리말이 형 `{ctx.form}` 와 다르다: {head!r}"]
    body = text.split("**", 2)[2] if text.count("**") >= 2 else ""
    blocks = judgment_blocks(body)
    if not blocks:
        return ["본문이 없다"]
    for bi, (prose, items) in enumerate(blocks, 1):
        tag = f"주장 {bi}"
        if not prose.startswith("주장은"):
            out.append(f"{tag}: 산문이 「주장은」 으로 시작하지 않는다")
        sents = [s for s in re.split(r"(?<=다)\.\s*", prose) if "그 자리는" in s]
        if len(sents) != 1:
            out.append(f"{tag}: 「그 자리는」 이 든 문장이 하나가 아니다")
        else:
            hit = [w for w in JUDGMENT_SITES if w in sents[0]]
            if len(hit) != 1:
                out.append(f"{tag}: 그 자리의 낱말이 하나가 아니다: {hit!r}")
        if "이 주장이 거짓이려면" not in prose:
            out.append(f"{tag}: 「이 주장이 거짓이려면」 이 없다")
        if bi == 1:
            m = JUDGMENT_RECEIVER.search(prose)
            if not m:
                out.append(f"{tag}: 판정을 받는 원장 항목이 없다")
            elif not ctx.live("decisions", m.group(1)):
                out.append(f"{tag}: 판정을 받는 {m.group(1)} 가 결정 레지스터에 살아 있지 않다")
        factors: dict[int, str] = {}
        order: list[int] = []
        combined: list[str] = []
        after: list[str] = []
        bypassed: dict[int, list[str]] = {}
        for kind, num, desc in items:
            parts = [x.strip() for x in desc.split(" · ")]
            if kind == "인자":
                n = int(num)
                order.append(n)
                g = parts[0]
                if g not in JUDGMENT_GRADES:
                    out.append(f"{tag} 인자 {n}: 등급 {g!r} 이 넷 가운데 하나가 아니다")
                    continue
                factors[n] = g
                rest = desc[len(g):]
                if g != "측정 불가":
                    ptrs = EXTRACTION_POINTER.findall(rest)
                    if not ptrs:
                        out.append(f"{tag} 인자 {n}: 추출 기록의 지목이 없다")
                    for rn, sec in ptrs:
                        if not ctx.lands(int(rn), sec):
                            out.append(f"{tag} 인자 {n}: 지목 E-{rn} §{sec} 이 닿지 않는다")
                    if g == "대리 추정" and "전제" not in rest:
                        out.append(f"{tag} 인자 {n}: 대리 추정이 전제를 들지 않는다")
                else:
                    ctors = [c for c in JUDGMENT_BACKTICK.findall(rest) if c in ctx.reasons]
                    if len(ctors) != 1:
                        out.append(f"{tag} 인자 {n}: 판정 불가 까닭의 생성자가 하나가 아니다: "
                                   f"{JUDGMENT_BACKTICK.findall(rest)!r}")
            elif kind == "결합":
                combined.append(parts[0])
            elif kind == "우회 뒤의 결합":
                after.append(parts[0])
            elif kind in ("우회", "새 구멍"):
                if len(parts) < 3 or not re.fullmatch(r"인자 \d+", parts[1]):
                    out.append(f"{tag} {kind}: 꼴이 `<꼴이나 원장 번호> · 인자 <번호> · <설명>` 이 아니다")
                    continue
                n = int(parts[1].split()[1])
                if kind == "우회":
                    if parts[0] not in JUDGMENT_FORMS:
                        out.append(f"{tag} 우회: 꼴 {parts[0]!r} 이 여섯 가운데 하나가 아니다")
                    bypassed.setdefault(n, []).append("우회")
                else:
                    cid = parts[0].strip("`")
                    if not JUDGMENT_CF.fullmatch(cid) or not ctx.live("deferred", cid):
                        out.append(f"{tag} 새 구멍: {parts[0]!r} 가 이연 레지스터에 살아 있지 않다")
                    bypassed.setdefault(n, []).append("새 구멍")
            else:
                out.append(f"{tag}: 꼴을 알 수 없는 항: {desc[:60]!r}")
        if not order:
            out.append(f"{tag}: 인자의 항이 없다")
        elif order != list(range(1, len(order) + 1)):
            out.append(f"{tag}: 인자의 번호가 하나부터 이어지지 않는다: {order!r}")
        want = _judgment_grade_min(list(factors.values()))
        if len(combined) != 1:
            out.append(f"{tag}: 결합의 항이 하나가 아니다")
        elif want is not None and combined[0] != want:
            out.append(f"{tag}: 결합 {combined[0]!r} 이 인자의 가장 낮은 등급 {want!r} 과 다르다")
        for n in bypassed:
            if n not in factors:
                out.append(f"{tag}: 우회나 새 구멍이 없는 인자 {n} 을 가리킨다")
        detour = {n for n, ks in bypassed.items() if "우회" in ks}
        for n in detour:
            if factors.get(n) not in (None, "측정 불가"):
                out.append(f"{tag}: 측정 불가가 아닌 인자 {n} 에 우회를 걸었다")
        if want == "측정 불가":
            for n, g in factors.items():
                if g == "측정 불가" and n not in bypassed:
                    out.append(f"{tag}: 측정 불가인 인자 {n} 에 우회도 새 구멍도 없다")
        elif detour:
            out.append(f"{tag}: 결합이 측정 불가가 아닌데 우회가 섰다")
        if detour:
            rest_min = _judgment_grade_min([g for n, g in factors.items() if n not in detour])
            if len(after) != 1:
                out.append(f"{tag}: 우회 뒤의 결합의 항이 하나가 아니다")
            elif rest_min is None or after[0] != rest_min:
                out.append(f"{tag}: 우회 뒤의 결합 {after[0]!r} 이 남은 인자의 가장 낮은 등급 "
                           f"{rest_min!r} 과 다르다")
        elif after:
            out.append(f"{tag}: 우회가 없는데 우회 뒤의 결합이 섰다")
    return out


def judgment_paragraphs(led: Ledger) -> list[tuple[str, str, str]]:
    """형식층 선언의 문서화 문면에서 머리말이 예약 낱말 `보조 논증` 을 든 문단. (파일, 선언, 문단) 이다."""
    out = []
    for d in led.doc_decls():
        for p in d.paras:
            h = para_heading(p)
            if h is not None and JUDGMENT_WORD in h:
                out.append((d.rel, d.full, p))
    return out


def check_67(led: Ledger) -> Report:
    r = Report("67", "wiki67-judgment-paragraph",
               "형식층 선언의 판정 문단마다 꼴이 맞고, 판정을 받는 결정과 새 구멍의 항목이 살아 있으며, "
               "인자가 지목한 추출 기록의 절이 실재하는가", "fail")
    ctx = JudgmentCtx(led)
    if ctx.problems:
        for p in ctx.problems:
            r.bad(p)
        return r
    rows = judgment_paragraphs(led)
    # 판정 문단이 하나도 없으면 통과가 아니라 실패다. 머리말의 형이 바뀌어 수집이 비면 이 검사가 공허하게
    # 통과하며, 검사 34 와 38 이 블록이 비었을 때 같은 요구를 둔다.
    if not rows:
        r.bad(f"머리말이 예약 낱말 `{JUDGMENT_WORD}` 을 든 판정 문단이 하나도 없다")
        return r
    found = 0
    for rel, full, p in rows:
        for g in judgment_findings(p, ctx):
            found += 1
            r.bad(f"{rel} {full}: {g}")
    r.note(f"판정 문단 {len(rows)} · 그 문단이 선 선언 {len({d for _f, d, _p in rows})} · 적발 {found}")
    return r


# ------------------------------------------------------------ 검사 68 · 형식층 문면의 폐기된 번호
#
# 유니버스는 형식층 파일의 줄 전량에서 표지 줄을 뺀 것이다. 표지 줄은 검사 10 과 13 이 보고, 구멍 등재의 구절이
# 선 문단은 검사 66 이 보며, 원장 안의 지목은 검사 10 이 본다. 그 밖의 문면이 폐기된 항목을 드는 자리를 보는
# 검사가 없어 구멍이 폐기되어도 그 번호를 든 문장이 그대로 남았다. 폐기 레코드 자신의 번호와 대체 항목의
# 번호는 폐기된 번호가 아니므로 받는다.


def formal_retired_refs(led: Ledger) -> tuple[int, list[tuple[str, int, str]]]:
    """형식층 파일의 표지 줄 밖 문면이 드는 원장 번호의 수와, 그 가운데 폐기 레코드의 대상인 것."""
    dd = {(f, ln) for f, ln, _ref in led.dd_markers()}
    n = 0
    out: list[tuple[str, int, str]] = []
    for f in led.lean_files:
        rel = str(f.relative_to(led.root))
        for i, line in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
            if (f, i) in dd:
                continue
            for m in CF_TOKEN.finditer(line):
                n += 1
                if m.group(0) in led.dead:
                    out.append((rel, i, m.group(0)))
    return n, out


def check_68(led: Ledger) -> Report:
    r = Report("68", "wiki68-formal-retired-ref",
               "형식층 파일의 표지 줄 밖 문면이 폐기 레코드의 대상인 원장 번호를 들지 않는가", "fail")
    n, hits = formal_retired_refs(led)
    for rel, i, cid in hits:
        r.bad(f"{rel}:{i}: 표지 줄 밖 문면이 폐기된 {cid} 를 든다. 그 폐기 레코드({led.retired_by.get(cid)})나 "
              "대체 항목으로 고친다")
    r.note(f"형식층 파일 {len(led.lean_files)} · 표지 줄 밖 원장 번호 {n} · 폐기된 번호 {len(led.dead)}")
    return r


# ------------------------------------------------------------ 검사 69 ~ 73 · 소스 문면만 읽어 서는 검사
#
# 다섯 검사가 함께 쓰는 보조. 주석과 문서화 문면은 공용 설비의 `_lean_code` 가 걷고, 그 함수가 남기는
# 문자열 리터럴은 이 자리가 덮는다. 리터럴 안의 낱말이 전술이나 식별자로 세어지지 않아야 하기 때문이다.
STRING_LITERAL = re.compile(r'"(?:\\.|[^"\\\n])*"')


def code_only(src: str) -> str:
    """주석과 문서화 문면과 문자열 리터럴의 안쪽을 걷어낸 코드. 자리 수와 줄 수가 그대로다."""
    return STRING_LITERAL.sub(lambda m: '"' + " " * (len(m.group(0)) - 2) + '"', _lean_code(src))


def line_of(code: str, pos: int) -> int:
    return code.count("\n", 0, pos) + 1


# 형식층의 층 디렉터리와 L-9 의 의존 방향이 정하는 순위. 순위가 작을수록 아래 층이다. **이 값은 박아 둔
# 값이 아니라 구조적으로 불변인 값이다.** L-9 가 관측층에서 동학층과 회계층을 거쳐 정의층으로 가는 한
# 방향을 고정하고 L-11 이 층을 디렉터리로 가르므로, 그 둘이 바뀌지 않는 한 이 표가 바뀌지 않는다. 용어집은
# 층이 아니라 네 층 전체의 선행 조건이어서 순위를 갖지 않는다. 회계층 아래의 유리수 디렉터리는 L-15 가 층을
# 새로 세우지 않는다고 적으므로 회계층의 순위를 받는다.
LAYER_RANK = {"Definition": 0, "Accounting": 1, "Dynamics": 2, "Observation": 3}
GLOSSARY_TOP = "Glossary"
IMPORT_LINE = re.compile(
    r"^[ \t]*(?:(?:public|private|meta)[ \t]+)*import[ \t]+(?:all[ \t]+)?([^\n]*)$", re.M)
REPO_MODULE = re.compile(r"^CrisisFramework\.([A-Za-z0-9_]+)\.")


def formal_top(led: Ledger, f: Path) -> str | None:
    """형식층 파일이 선 층 디렉터리의 이름. 층 디렉터리 밖이면 `None` 이다."""
    parts = f.relative_to(led.root / "CrisisFramework").parts
    if len(parts) < 2 or (parts[0] not in LAYER_RANK and parts[0] != GLOSSARY_TOP):
        return None
    return parts[0]


def repo_imports(code: str) -> list[tuple[int, str]]:
    """코드의 import 줄이 드는 리포의 모듈. (줄, 모듈 이름) 이다. 한 줄이 여럿을 들 수 있다."""
    out: list[tuple[int, str]] = []
    for m in IMPORT_LINE.finditer(code):
        for mod in m.group(1).split():
            if mod == "CrisisFramework" or mod.startswith("CrisisFramework."):
                out.append((line_of(code, m.start()), mod))
    return out


def check_69(led: Ledger) -> Report:
    r = Report("69", "wiki69-import-direction",
               "형식층 파일이 리포의 모듈을 들일 때 그 대상의 층이 자기 층과 같거나 L-9 의 의존 방향에서 "
               "아래에 있고, 용어집이 리포의 모듈을 들이지 않으며, 층 디렉터리 밖의 형식층 파일이 없는가", "fail")
    if not led.lean_files:
        r.bad("CrisisFramework/ 에서 형식층 파일을 하나도 찾지 못했다")
        return r
    pairs: dict[tuple[str, str], int] = {}
    n = 0
    for f in led.lean_files:
        rel = str(f.relative_to(led.root))
        top = formal_top(led, f)
        if top is None:
            r.bad(f"{rel} 이 층 디렉터리 밖에 있어 층이 서지 않는다")
            continue
        for line, mod in repo_imports(code_only(f.read_text(encoding="utf-8"))):
            n += 1
            m = REPO_MODULE.match(mod)
            tgt = m.group(1) if m else None
            if tgt not in LAYER_RANK and tgt != GLOSSARY_TOP:
                r.bad(f"{rel}:{line}: `{mod}` 은 층 디렉터리 밖의 모듈이다")
                continue
            pairs[(top, tgt)] = pairs.get((top, tgt), 0) + 1
            if top == GLOSSARY_TOP:
                r.bad(f"{rel}:{line}: 용어집이 리포의 모듈 `{mod}` 을 들인다")
            elif tgt != GLOSSARY_TOP and LAYER_RANK[tgt] > LAYER_RANK[top]:
                r.bad(f"{rel}:{line}: {top} 층이 그 위의 {tgt} 층 모듈 `{mod}` 을 들인다")
    # 유니버스가 비면 어느 import 도 적발되지 않아 0 으로 난다. 검사 58 과 59 와 60 이 같은 요구를 둔다.
    if n == 0:
        r.bad("형식층 파일에서 리포의 모듈을 들이는 import 를 하나도 찾지 못했다")
    r.note(f"형식층 파일 {len(led.lean_files)} · 리포의 모듈을 들이는 import {n}")
    r.note("층의 쌍: " + " · ".join(f"{a}→{b} {c}" for (a, b), c in sorted(pairs.items())))
    return r


# 용어집 파일의 최상위 선언과 귀납 타입의 생성자. 용어집의 선언은 열 영에서 서므로 그 자리만 받는다.
GLOSSARY_DIR = "CrisisFramework/Glossary"
GLOSSARY_DECL = re.compile(
    r"^(?:@\[[^\]\n]*\][ \t]*)*((?:(?:private|protected|noncomputable|partial|unsafe|nonrec)[ \t]+)*)"
    r"(theorem|lemma|example|instance|class|structure|abbrev|opaque|axiom|def|inductive|deriving[ \t]+instance)"
    r"\b[ \t]*([^\s:({\[]*)", re.M)
GLOSSARY_STOP = re.compile(
    r"^(?:@\[|(?:(?:private|protected|noncomputable|partial|unsafe|nonrec)[ \t]+)*"
    r"(?:theorem|lemma|example|instance|class|structure|abbrev|opaque|axiom|def|inductive|deriving|namespace|end|section|open|variable|set_option|universe|attribute)\b)",
    re.M)
GLOSSARY_FORBIDDEN_KIND = ("theorem", "lemma", "example", "instance", "class", "structure",
                           "abbrev", "opaque", "axiom", "deriving instance")
# 명제와 참거짓과 함수를 드는 낱말. 화살표와 전칭이 함수 타입이고, 바인더를 든 정의도 함수다.
PROPERTY_TYPE = re.compile(r"(?<![\w.'])(?:Prop|Bool)(?![\w'])|→|->|∀|Π")
GLOSSARY_CTOR = re.compile(r"^[ \t]+\|[ \t]*([^\s:({\[]+)([^\n]*)$", re.M)


def glossary_decls(led: Ledger) -> list[tuple[str, int, str, str, str]]:
    """용어집 파일의 최상위 선언. (경로, 줄, 갈래, 이름, 그 선언의 본문) 이다."""
    out: list[tuple[str, int, str, str, str]] = []
    for f in led.lean_files:
        rel = str(f.relative_to(led.root))
        if not rel.startswith(GLOSSARY_DIR + "/"):
            continue
        code = code_only(f.read_text(encoding="utf-8"))
        heads = list(GLOSSARY_DECL.finditer(code))
        for h in heads:
            stop = GLOSSARY_STOP.search(code, h.end())
            body = code[h.start():stop.start() if stop else len(code)]
            kind = re.sub(r"\s+", " ", h.group(2))
            out.append((rel, line_of(code, h.start()), kind, h.group(3), body))
    return out


def split_header(body: str) -> tuple[str, str]:
    """선언의 머리를 바인더 쪽과 타입 쪽으로 가른다. 괄호 밖의 첫 콜론이 그 경계다.

    머리는 `:=` 와 `where` 와 줄 머리의 `|` 가운데 먼저 오는 자리에서 끝난다.
    """
    ends = [x for x in (body.find(":="), body.find(" where"), body.find("\n  |"), body.find("\n|"))
            if x >= 0]
    head = body[:min(ends)] if ends else body
    depth = 0
    for i, c in enumerate(head):
        if c in "([{⦃⟨":
            depth += 1
        elif c in ")]}⦄⟩":
            depth -= 1
        elif c == ":" and depth == 0:
            return head[:i], head[i + 1:]
    return head, ""


def check_70(led: Ledger) -> Report:
    r = Report("70", "wiki70-glossary-property",
               "용어집 파일의 최상위 선언이 귀납 타입과 데이터를 드는 정의뿐이고, 정의의 타입과 바인더와 생성자의 "
               "인자와 귀납 타입의 머리에 명제나 참거짓이나 함수가 서지 않는가", "fail")
    decls = glossary_decls(led)
    if not decls:
        r.bad(f"{GLOSSARY_DIR}/ 에서 최상위 선언을 하나도 찾지 못했다")
        return r
    n_ctor = 0
    for rel, line, kind, name, body in decls:
        where = f"{rel}:{line}: `{name}`" if name else f"{rel}:{line}"
        if kind in GLOSSARY_FORBIDDEN_KIND:
            r.bad(f"{where} 이 {kind} 선언이다. 용어집은 개념의 존재와 관계만 든다(V-1)")
            continue
        binders, typ = split_header(body.split("\n", 1)[0] if kind == "inductive" else body)
        if kind == "def":
            if re.search(r"[(\[{⦃]", binders[len(kind):]):
                r.bad(f"{where} 이 바인더를 받는 정의다. 개념을 받아 값을 내는 함수는 성질이다(V-1)")
            if PROPERTY_TYPE.search(typ):
                r.bad(f"{where} 의 타입이 명제나 참거짓이나 함수를 든다(V-1)")
        elif kind == "inductive":
            if PROPERTY_TYPE.search(typ):
                r.bad(f"{where} 의 머리가 명제나 참거짓이나 함수를 든다(V-1)")
            for c in GLOSSARY_CTOR.finditer(body):
                n_ctor += 1
                if PROPERTY_TYPE.search(c.group(2)):
                    r.bad(f"{rel}:{line_of(body, c.start()) + line - 1}: `{name}.{c.group(1)}` 의 인자가 "
                          "명제나 참거짓이나 함수를 든다(V-1)")
    kinds: dict[str, int] = {}
    for _rel, _line, kind, _name, _body in decls:
        kinds[kind] = kinds.get(kind, 0) + 1
    r.note(f"용어집의 최상위 선언 {len(decls)} · 생성자 {n_ctor} · 갈래 "
           + " · ".join(f"{k} {v}" for k, v in sorted(kinds.items())))
    return r


RELATIONS_BLOCK = re.compile(r"<!-- RELATIONS:BEGIN -->\n(.*?)<!-- RELATIONS:END -->", re.S)
RELATION_TYPE_LINE = re.compile(r"^RELATION_TYPE=(\w+)$")
RELATION_LINE = re.compile(r"^RELATION=(\w+)$")


def check_71(led: Ledger) -> Report:
    r = Report("71", "wiki71-glossary-relation",
               "용어집의 관계 타입의 생성자가 값 정본의 RELATIONS 블록이 든 관계와 양방향으로 맞고, 그 밖의 귀납 "
               "타입이 인자를 받는 생성자를 들지 않는가", "fail")
    rtype, names, bad_lines = None, [], []
    for ln in _baseline_block(led, RELATIONS_BLOCK).splitlines():
        if not ln.strip():
            continue
        m = RELATION_TYPE_LINE.match(ln)
        if m and rtype is None:
            rtype = m.group(1)
            continue
        m = RELATION_LINE.match(ln)
        if m:
            names.append(m.group(1))
        else:
            bad_lines.append(ln)
    for ln in bad_lines:
        r.bad(f"RELATIONS 블록의 줄 `{ln}` 이 꼴에 맞지 않는다")
    if rtype is None or not names:
        r.bad("docs/baseline.md 의 RELATIONS 블록에서 관계 타입과 관계의 이름을 읽지 못했다")
        return r
    found = False
    n_ind = 0
    for rel, line, kind, name, body in glossary_decls(led):
        if kind != "inductive":
            continue
        n_ind += 1
        ctors = [(c.group(1), c.group(2).strip()) for c in GLOSSARY_CTOR.finditer(body)]
        if name == rtype:
            found = True
            got = [c for c, _sig in ctors]
            for c in sorted(set(got) - set(names)):
                r.bad(f"{rel}:{line}: 관계 타입 `{rtype}` 의 생성자 `{c}` 가 RELATIONS 블록에 없다(V-2)")
            for c in sorted(set(names) - set(got)):
                r.bad(f"RELATIONS 블록의 관계 `{c}` 가 `{rtype}` 의 생성자로 서지 않는다(V-2)")
            continue
        for c, sig in ctors:
            takes = sig and not (sig.startswith(":") and not PROPERTY_TYPE.search(sig))
            if takes:
                r.bad(f"{rel}:{line}: `{name}.{c}` 가 인자를 받는다. 관계 타입 밖에서 관계를 세우지 않는다(V-2)")
    if not found:
        r.bad(f"{GLOSSARY_DIR}/ 에서 관계 타입 `{rtype}` 을 찾지 못했다")
    r.note(f"관계 {len(names)} · 용어집의 귀납 타입 {n_ind}")
    return r


# 기본 simp 집합에 닿는 전술과 그 집합을 피하는 꼴. 값 정본의 DEFAULTSIMP 블록이 든다.
DEFAULTSIMP_BLOCK = re.compile(r"<!-- DEFAULTSIMP:BEGIN -->\n(.*?)<!-- DEFAULTSIMP:END -->", re.S)
DEFAULTSIMP_LINE = re.compile(r"^DEFAULTSIMP=([A-Za-z_][\w]*)\|(only|disch|nosimp|none)$")
DEFAULTSIMP_DIRS = ("CrisisFramework/Definition", "CrisisFramework/Accounting",
                    "CrisisFramework/Observation")
# 속성의 괄호. `@[simp]` 와 `attribute [simp]` 의 낱말은 전술의 호출이 아니다.
ATTRIBUTE_SPAN = re.compile(r"@\[[^\]]*\]|\battribute[ \t]*\[[^\]]*\]")
CONFIG_SHORT = re.compile(r"[+-][A-Za-z_][\w.]*")


def _balanced(code: str, i: int) -> int:
    """`code[i]` 의 여는 괄호에 짝이 되는 닫는 괄호 다음 자리."""
    depth = 0
    for j in range(i, len(code)):
        if code[j] == "(":
            depth += 1
        elif code[j] == ")":
            depth -= 1
            if depth == 0:
                return j + 1
    return len(code)


def tactic_tail(code: str, j: int) -> tuple[list[str], str]:
    """전술 이름 뒤의 설정 괄호와 더하기와 빼기의 설정을 건너뛴다. (괄호들, 그 뒤의 문면) 이다."""
    groups: list[str] = []
    while True:
        k = j
        while k < len(code) and code[k] in " \t\n":
            k += 1
        if k < len(code) and code[k] == "(":
            e = _balanced(code, k)
            groups.append(code[k:e])
            j = e
            continue
        m = CONFIG_SHORT.match(code, k)
        if m:
            j = m.end()
            continue
        return groups, code[k:k + 40]


def escaped(escape: str, groups: list[str], rest: str) -> bool:
    if escape == "only":
        return re.match(r"only\b", rest) is not None
    if escape == "disch":
        return any(re.match(r"\(\s*(?:disch|discharger)\s*:=", g) for g in groups)
    if escape == "nosimp":
        return any("enableSimp:=false" in re.sub(r"\s+", "", g) for g in groups)
    return False


def check_72(led: Ledger) -> Report:
    r = Report("72", "wiki72-default-simp",
               "정의층과 회계층과 관측층에서 값 정본의 DEFAULTSIMP 블록이 든 전술이 그 집합을 피하는 꼴 없이 "
               "호출되지 않는가. example 도 대상이다", "fail")
    rows: dict[str, str] = {}
    for ln in _baseline_block(led, DEFAULTSIMP_BLOCK).splitlines():
        if not ln.strip():
            continue
        m = DEFAULTSIMP_LINE.match(ln)
        if m is None or m.group(1) in rows:
            r.bad(f"DEFAULTSIMP 블록의 줄 `{ln}` 이 꼴에 맞지 않거나 이름이 겹친다")
            continue
        rows[m.group(1)] = m.group(2)
    if not rows:
        r.bad("docs/baseline.md 의 DEFAULTSIMP 블록에서 전술을 하나도 읽지 못했다")
        return r
    names = sorted(rows, key=len, reverse=True)
    token = re.compile(r"(?<![\w.'])(" + "|".join(re.escape(x) for x in names) + r")([?!%]*)(?![\w'])")
    files = [f for f in led.lean_files
             if any(str(f.relative_to(led.root)).startswith(d + "/") for d in DEFAULTSIMP_DIRS)]
    if not files:
        r.bad("정의층과 회계층과 관측층에서 형식층 파일을 하나도 찾지 못했다")
        return r
    seen, hit = 0, 0
    for f in files:
        rel = str(f.relative_to(led.root))
        code = ATTRIBUTE_SPAN.sub(lambda m: " " * len(m.group(0)), code_only(f.read_text(encoding="utf-8")))
        for m in token.finditer(code):
            seen += 1
            groups, rest = tactic_tail(code, m.end())
            if escaped(rows[m.group(1)], groups, rest):
                continue
            hit += 1
            r.bad(f"{rel}:{line_of(code, m.start())}: `{m.group(0)}` 이 기본 simp 집합에 닿는다(C-9)")
    r.note(f"블록의 전술 {len(rows)} · 대상 파일 {len(files)} · 그 이름의 등장 {seen} · 그 집합을 피하는 꼴 "
           f"{seen - hit} · 적발 {hit}")
    return r


STEMS_BLOCK = re.compile(r"<!-- STEMS:BEGIN -->\n(.*?)<!-- STEMS:END -->", re.S)
IDENT_TOKEN = re.compile(r"(?<![\w'])\.?[^\W\d][\w'!?]*(?:\.[^\W\d][\w'!?]*)*")
# 마디 끝의 첨자. 같은 이름의 두 사례를 가를 뿐 어느 분기인지를 들지 않으므로 떼고 맞댄다.
INDEX_SUFFIX = re.compile(r"[\d'!?₀-₉]+$")


def check_73(led: Ledger) -> Report:
    r = Report("73", "wiki73-stem-standalone",
               "형식층의 식별자 가운데 점으로 가른 마지막 마디가 끝의 첨자를 떼고 값 정본의 STEMS 블록이 든 어간과 "
               "대소문자 없이 같은 것이 없는가. import 줄의 모듈 이름은 그 밖이다", "fail")
    stems = {ln.strip().lower() for ln in _baseline_block(led, STEMS_BLOCK).splitlines() if ln.strip()}
    if not stems:
        r.bad("docs/baseline.md 의 STEMS 블록에서 어간을 하나도 읽지 못했다")
        return r
    if not led.lean_files:
        r.bad("CrisisFramework/ 에서 형식층 파일을 하나도 찾지 못했다")
        return r
    n = 0
    for f in led.lean_files:
        rel = str(f.relative_to(led.root))
        code = IMPORT_LINE.sub(lambda m: " " * len(m.group(0)), code_only(f.read_text(encoding="utf-8")))
        for m in IDENT_TOKEN.finditer(code):
            n += 1
            last = m.group(0).lstrip(".").split(".")[-1]
            if INDEX_SUFFIX.sub("", last).lower() in stems:
                r.bad(f"{rel}:{line_of(code, m.start())}: `{m.group(0)}` 이 오염 어간을 한정어 없이 쓴다(D-5)")
    r.note(f"형식층 파일 {len(led.lean_files)} · 식별자 토큰 {n} · 어간 {len(stems)}")
    return r


# 검사 74 부터 78 이 함께 쓰는 선언 읽기. 선언의 갈래를 그 줄의 머리에서 읽는다. `DocDecl` 이 갈래를 들지
# 않으므로 그 자리를 하나로 두고, 검사마다 따로 읽으면 한쪽만 고쳐질 때 두 검사가 같은 선언을 다른 갈래로
# 본다.
_DECL_KIND: dict[tuple[str, int], str] = {}


def decl_kind(led: Ledger, d: DocDecl) -> str:
    """그 선언의 갈래. `TOP_DECL` 의 첫 무리이며 `def` 와 `theorem` 과 `inductive` 와 `structure` 와 `abbrev` 다."""
    key = (d.rel, d.line)
    if key not in _DECL_KIND:
        line = (led.root / d.rel).read_text(encoding="utf-8").splitlines()[d.line - 1]
        m = TOP_DECL.match(line)
        _DECL_KIND[key] = m.group(1) if m else ""
    return _DECL_KIND[key]


def comment_spans(src: str) -> list[tuple[int, int, bool]]:
    """주석 블록마다 (여는 자리, 닫는 자리의 끝, 문서화 문면인가). 중첩은 바깥 블록 하나로 센다.

    `_lean_code` 와 같은 깊이 셈으로 블록을 가르고, 줄 주석 안의 `/-` 는 블록을 열지 않는다. 문서화 문면은
    여는 자리가 `/--` 인 블록이다.
    """
    out: list[tuple[int, int, bool]] = []
    i, depth, start, n = 0, 0, 0, len(src)
    while i < n:
        if depth == 0 and src.startswith("--", i):
            j = src.find("\n", i)
            i = n if j < 0 else j
            continue
        if src.startswith("/-", i):
            if depth == 0:
                start = i
            depth += 1
            i += 2
            continue
        if depth and src.startswith("-/", i):
            depth -= 1
            i += 2
            if depth == 0:
                out.append((start, i, src.startswith("/--", start)))
            continue
        i += 1
    return out


def check_74(led: Ledger) -> Report:
    r = Report("74", "wiki74-docstring-present",
               "형식층과 용어집의 최상위 선언마다 그 선언 바로 앞에 문서화 문면이 붙어 있는가. 사이에는 빈 줄과 "
               "줄 주석만 설 수 있고, 앞 선언의 필드 문면이나 일반 주석 블록은 그 선언의 문서화 문면으로 세지 않는다",
               "fail")
    if not led.lean_files:
        r.bad("CrisisFramework/ 에서 형식층 파일을 하나도 찾지 못했다")
        return r
    n = n_doc = 0
    for f in led.lean_files:
        rel = str(f.relative_to(led.root))
        src = f.read_text(encoding="utf-8")
        lines = src.splitlines()
        starts = [0]
        for ln in lines:
            starts.append(starts[-1] + len(ln) + 1)
        ends = {}
        for a, b, is_doc in comment_spans(src):
            # 닫는 자리가 선 줄의 번호. 그 줄에서 끝나는 블록 가운데 마지막 것이 그 줄의 블록이다.
            k = max(i for i in range(len(starts)) if starts[i] <= b - 1)
            ends[k] = (a, is_doc)
        for i, ln in enumerate(lines):
            m = TOP_DECL.match(ln)
            if not m:
                continue
            n += 1
            # 거슬러 오르며 빈 줄과 줄 주석을 건너뛴다. 표지 줄이 그 사이에 서는 것이 받은 판의 꼴이다.
            j = i - 1
            while j >= 0 and (not lines[j].strip() or lines[j].lstrip().startswith("--")):
                j -= 1
            got = ends.get(j) if j >= 0 and lines[j].rstrip().endswith("-/") else None
            if got is None:
                r.bad(f"{rel}:{i + 1}: `{m.group(2)}` 의 바로 앞에 문서화 문면이 없다(D-1)")
                continue
            if not got[1]:
                r.bad(f"{rel}:{i + 1}: `{m.group(2)}` 의 바로 앞에 선 블록이 문서화 문면이 아니라 일반 주석이다(D-1)")
                continue
            n_doc += 1
    r.note(f"형식층 파일 {len(led.lean_files)} · 최상위 선언 {n} · 문서화 문면이 바로 앞에 붙은 것 {n_doc}")
    return r


# 검사 75 와 76 이 읽는 D-2 와 T-2 의 예약 낱말. 형은 `HEADING` 블록이 들고 검사가 그 낱말이 블록에
# 실재함을 단언한다. 낱말을 이 자리에 두는 까닭은 블록의 줄이 조항을 칸으로 들어도 한 조항의 형이 여럿일 수
# 있어, 조항 ID 로 형을 고르면 그 가운데 어느 것이 요구인지가 갈리지 않기 때문이다.
D2_WORDS = ("대응 비형식 개념", "배제하는 사례", "기각한 대체 정의")
T2_WORD = "거짓이려면"
WITNESS_WORD = "증거"
D2LEGACY_BLOCK = re.compile(r"<!-- D2LEGACY:BEGIN -->\n(.*?)<!-- D2LEGACY:END -->", re.S)
D2LEGACY_LINE = re.compile(r"^D2LEGACY=([^|\s]+)\|(.+)$")
# 상수 족 함수의 꼴. 이름의 마지막 마디가 `constant` 이고 명시 인자 하나를 받아 그 인자를 쓰지 않는 함수로
# 값을 둔다(D-8).
CONSTANT_BODY = re.compile(r":=\s*fun\s+_\s*=>")


def _block_lines(led: Ledger, pattern: re.Pattern) -> list[str] | None:
    """값 정본의 그 블록의 빈 줄 아닌 줄. 블록의 두 표지가 서지 않으면 None 이다."""
    p = led.root / "docs" / "baseline.md"
    m = pattern.search(p.read_text(encoding="utf-8")) if p.is_file() else None
    return None if m is None else [ln for ln in m.group(1).splitlines() if ln.strip()]


def _para_body(para: str) -> str:
    """머리말을 뗀 문단의 본문. 공백을 접는다."""
    m = re.match(r"^\*\*(.+?)\*\*", para, re.S)
    return re.sub(r"\s+", " ", para[m.end():] if m else para).strip()


def _heading_count(paras: list[str], form: str) -> tuple[int, int]:
    """머리말이 그 형과 같은 문단의 수와 그 가운데 본문이 빈 것의 수."""
    hit = [p for p in paras if (para_heading(p) or "") == form]
    return len(hit), sum(1 for p in hit if not _para_body(p))


def decl_source(led: Ledger, d: DocDecl) -> str:
    """선언의 줄부터 다음 최상위 선언이나 빈 줄 앞까지의 코드."""
    lines = (led.root / d.rel).read_text(encoding="utf-8").splitlines()
    out = []
    for k in range(d.line - 1, len(lines)):
        if k > d.line - 1 and (not lines[k].strip() or TOP_DECL.match(lines[k])):
            break
        out.append(lines[k])
    return "\n".join(out)


def explicit_binders(sig: str) -> int:
    """서명에서 깊이 0 의 둥근 괄호 바인더의 수. 결과 타입 앞까지만 센다."""
    depth, n, i = 0, 0, 0
    while i < len(sig):
        c = sig[i]
        if c in "({[⦃⟨":
            if depth == 0 and c == "(":
                n += 1
            depth += 1
        elif c in ")}]⦄⟩":
            depth -= 1
        elif c == ":" and depth == 0 and not sig.startswith(":=", i):
            break
        i += 1
    return n


def is_witness(d: DocDecl, witness_form: str) -> bool:
    """D-8 의 첫 부류. 첫 문단이 `witness` 로 열거나 무엇을 증거하는가의 형을 머리말로 든 문단이 선다."""
    first = re.sub(r"\s+", " ", d.paras[0]).strip() if d.paras else ""
    return first.startswith("witness") or any((para_heading(p) or "") == witness_form for p in d.paras)


def is_constant_family(led: Ledger, d: DocDecl) -> bool:
    """D-8 의 둘째 부류. 이름의 마지막 마디와 명시 인자의 수와 본문의 꼴로 읽는다."""
    if d.full.split(".")[-1] != "constant" or decl_kind(led, d) not in ("def", "abbrev"):
        return False
    src = decl_source(led, d)
    head = src.split(":=", 1)[0]
    sig = re.sub(r"^(def|abbrev)\s+\S+", "", head, count=1)
    return explicit_binders(sig) == 1 and CONSTANT_BODY.search(src) is not None


def check_75(led: Ledger) -> Report:
    r = Report("75", "wiki75-d2-items",
               "머리말의 경계 안에서 정리가 아닌 선언마다 D-2 의 머리말이 항목별로 본문을 든 문단으로 서고 겹쳐 서지 "
               "않는가. witness 와 상수 족 함수는 그 대상이 아니고 D2LEGACY 블록이 든 선언은 소급하지 않는다", "fail")
    since, forms = heading_rules(led)
    if since is None:
        r.bad("docs/baseline.md 의 HEADING 블록에 HEADING_SINCE 가 없다")
        return r
    for w in D2_WORDS + (WITNESS_WORD,):
        if len(forms.get(w, [])) != 1:
            r.bad(f"docs/baseline.md 의 HEADING 블록에서 예약 낱말 `{w}` 의 형이 하나가 아니다")
    rows = _block_lines(led, D2LEGACY_BLOCK)
    if rows is None:
        r.bad("docs/baseline.md 에 D2LEGACY 블록이 없다")
    if r.violations:
        return r
    legacy: dict[str, str] = {}
    for ln in rows:
        m = D2LEGACY_LINE.match(ln)
        if m is None or m.group(1) in legacy:
            r.bad(f"D2LEGACY 블록의 줄 `{ln}` 이 꼴에 맞지 않거나 이름이 겹친다")
            continue
        legacy[m.group(1)] = m.group(2)
    d2forms = [forms[w][0] for w in D2_WORDS]
    wform = forms[WITNESS_WORD][0]
    seen_legacy: set[str] = set()
    n_in = n_wit = n_const = n_leg = n_ok = outside = 0
    for d in led.doc_decls():
        if decl_kind(led, d) == "theorem":
            continue
        name = d.full.removeprefix("CrisisFramework.")
        inside = d.no >= since or not exempt("머리말 경계")
        if not inside:
            if not all(_heading_count(d.paras, f)[0] for f in d2forms):
                outside += 1
            continue
        n_in += 1
        if is_witness(d, wform):
            n_wit += 1
            continue
        if is_constant_family(led, d):
            n_const += 1
            continue
        counts = [_heading_count(d.paras, f) for f in d2forms]
        full = all(c == 1 and e == 0 for c, e in counts)
        if name in legacy and exempt("D-2 소급 목록"):
            seen_legacy.add(name)
            n_leg += 1
            if full:
                r.bad(f"{d.rel}:{d.line}: D2LEGACY 블록이 든 `{name}` 이 D-2 의 세 항목을 다 들었으므로 그 줄을 "
                      f"걷는다")
            continue
        for w, f, (c, e) in zip(D2_WORDS, d2forms, counts):
            if c == 0:
                r.bad(f"{d.rel}:{d.line}: `{name}` 에 머리말 `{f}` 를 든 문단이 없다(D-2)")
            elif c > 1:
                r.bad(f"{d.rel}:{d.line}: `{name}` 에 머리말 `{f}` 를 든 문단이 {c} 개다. 하나여야 한다(D-2)")
            elif e:
                r.bad(f"{d.rel}:{d.line}: `{name}` 의 머리말 `{f}` 를 든 문단에 본문이 없다(D-2)")
        if full:
            n_ok += 1
    for name in sorted(set(legacy) - seen_legacy):
        if exempt("D-2 소급 목록"):
            r.bad(f"D2LEGACY 블록이 든 `{name}` 이 머리말의 경계 안에서 정리가 아니고 witness 도 상수 족 함수도 "
                  f"아닌 선언으로 서지 않는다")
    r.note(f"경계 안의 정리 아닌 선언 {n_in} · witness {n_wit} · 상수 족 함수 {n_const} · 소급 목록 {n_leg} "
           f"· 세 항목을 다 든 것 {n_ok} · 경계 HEADING_SINCE={since}")
    r.note(f"경계 밖에서 세 항목 가운데 하나라도 들지 않는 정리 아닌 선언 {outside} "
           f"(소급하지 않기로 한 미정리분의 크기이며 실패가 아니라 보고다)")
    return r


def check_76(led: Ledger) -> Report:
    r = Report("76", "wiki76-t2-falsification",
               "머리말의 경계 안의 정리마다 반증 조건의 머리말을 든 문단이 본문과 함께 서고 겹쳐 서지 않는가", "fail")
    since, forms = heading_rules(led)
    if since is None:
        r.bad("docs/baseline.md 의 HEADING 블록에 HEADING_SINCE 가 없다")
        return r
    if len(forms.get(T2_WORD, [])) != 1:
        r.bad(f"docs/baseline.md 의 HEADING 블록에서 예약 낱말 `{T2_WORD}` 의 형이 하나가 아니다")
        return r
    form = forms[T2_WORD][0]
    n_in = n_ok = outside = 0
    for d in led.doc_decls():
        if decl_kind(led, d) != "theorem":
            continue
        c, e = _heading_count(d.paras, form)
        if not (d.no >= since or not exempt("머리말 경계")):
            if c != 1 or e:
                outside += 1
            continue
        n_in += 1
        name = d.full.removeprefix("CrisisFramework.")
        if c == 0:
            r.bad(f"{d.rel}:{d.line}: 정리 `{name}` 에 머리말 `{form}` 를 든 문단이 없다(T-2)")
        elif c > 1:
            r.bad(f"{d.rel}:{d.line}: 정리 `{name}` 에 그 머리말을 든 문단이 {c} 개다. 하나여야 한다(T-2)")
        elif e:
            r.bad(f"{d.rel}:{d.line}: 정리 `{name}` 의 반증 조건 문단에 본문이 없다(T-2)")
        else:
            n_ok += 1
    r.note(f"경계 안의 정리 {n_in} · 반증 조건 문단이 선 것 {n_ok} · 경계 HEADING_SINCE={since}")
    r.note(f"경계 밖에서 반증 조건 문단이 없거나 어긋난 정리 {outside} "
           f"(소급하지 않기로 한 미정리분의 크기이며 실패가 아니라 보고다)")
    return r


# 검사 77 이 읽는 D-7 의 선행 등록 판정. 예약 낱말과 경계는 값 정본이 들고, 개념의 생성자는 용어집의
# 개념 열거에서 읽는다. 받는다고 적은 문단이 개념을 드는 꼴은 `Concept.<생성자>` 하나로 고정한다.
PREREG_WORD = "선행 등록을 받"
PREREG_BLOCK = re.compile(r"<!-- PREREG:BEGIN -->\n(.*?)<!-- PREREG:END -->", re.S)
PREREG_SINCE_LINE = re.compile(r"^PREREG_SINCE=(\d+)$")
PREREG_CONCEPT = re.compile(r"`Concept\.(\w+)`")
CONCEPT_ENUM = re.compile(r"^inductive Concept where\n(.*?)\n\s*deriving", re.S | re.M)
CONCEPT_CTOR = re.compile(r"^\s*\|\s*(\w+)\s*$", re.M)
PREREG_DIRS = ("CrisisFramework/Definition/", "CrisisFramework/Accounting/",
               "CrisisFramework/Dynamics/", "CrisisFramework/Observation/")


def concept_ctors(led: Ledger) -> set[str]:
    """용어집의 개념 열거의 생성자 이름."""
    src = (led.root / "CrisisFramework" / "Glossary" / "Core.lean").read_text(encoding="utf-8")
    m = CONCEPT_ENUM.search(src)
    return set(CONCEPT_CTOR.findall(_lean_code(m.group(1)))) if m else set()


def check_77(led: Ledger) -> Report:
    r = Report("77", "wiki77-d7-preregistration",
               "선행 등록의 경계 안에서 형식층의 구조체와 귀납 타입마다 용어집의 선행 등록을 받는지를 판정한 문단이 "
               "하나 서고, 받는다고 적은 문단이 든 개념이 용어집의 개념 열거에 실재하는가", "fail")
    _since, forms = heading_rules(led)
    pforms = forms.get(PREREG_WORD, [])
    yes = [f for f in pforms if "받지" not in f]
    no = [f for f in pforms if "받지" in f]
    if len(yes) != 1 or len(no) != 1:
        r.bad(f"docs/baseline.md 의 HEADING 블록에서 예약 낱말 `{PREREG_WORD}` 의 형이 받는 것과 받지 않는 것 "
              f"하나씩으로 서지 않는다")
        return r
    rows = _block_lines(led, PREREG_BLOCK) or []
    ms = [m for m in map(PREREG_SINCE_LINE.match, rows) if m]
    if len(ms) != 1:
        r.bad("docs/baseline.md 의 PREREG 블록에 PREREG_SINCE 가 하나로 서지 않는다")
        return r
    since = int(ms[0].group(1))
    ctors = concept_ctors(led)
    if not ctors:
        r.bad("용어집의 개념 열거에서 생성자를 하나도 읽지 못했다")
        return r
    n_in = n_yes = n_no = outside = 0
    for d in led.doc_decls():
        if decl_kind(led, d) not in ("structure", "inductive") or not d.rel.startswith(PREREG_DIRS):
            continue
        heads = [(p, para_heading(p) or "") for p in d.paras]
        hit = [(p, h) for p, h in heads if PREREG_WORD in h]
        if not (d.no >= since or not exempt("선행 등록 경계")):
            if len(hit) != 1:
                outside += 1
            continue
        n_in += 1
        name = d.full.removeprefix("CrisisFramework.")
        if len(hit) != 1:
            r.bad(f"{d.rel}:{d.line}: `{name}` 에 선행 등록의 판정 문단이 {len(hit)} 개다. 하나여야 한다(D-7)")
            continue
        p, h = hit[0]
        body = _para_body(p)
        if h == yes[0]:
            names = PREREG_CONCEPT.findall(body)
            if not names:
                r.bad(f"{d.rel}:{d.line}: `{name}` 의 판정 문단이 받는다고 적고 `Concept.<생성자>` 를 들지 않는다")
            for c in names:
                if c not in ctors:
                    r.bad(f"{d.rel}:{d.line}: `{name}` 의 판정 문단이 든 `Concept.{c}` 이 용어집의 개념 열거에 없다")
            n_yes += 1
        elif h == no[0]:
            if not body:
                r.bad(f"{d.rel}:{d.line}: `{name}` 의 판정 문단이 받지 않는다고 적고 사유를 들지 않는다")
            n_no += 1
        else:
            r.bad(f"{d.rel}:{d.line}: `{name}` 의 머리말 `{h}` 가 선행 등록의 두 형 가운데 어느 것과도 맞지 않는다")
    r.note(f"경계 안의 구조체와 귀납 타입 {n_in} · 받는다 {n_yes} · 받지 않는다 {n_no} · 개념 {len(ctors)} "
           f"· 경계 PREREG_SINCE={since}")
    r.note(f"경계 밖에서 판정 문단이 하나로 서지 않는 구조체와 귀납 타입 {outside} "
           f"(소급하지 않기로 한 미정리분의 크기이며 실패가 아니라 보고다)")
    return r


# 검사 78 이 읽는 V-4 의 소급 목록. 조달처 줄을 들지 않는 받은 판의 분할을 이름으로 든다.
V4_WORD = "V-4 사례"
V4LEGACY_BLOCK = re.compile(r"<!-- V4LEGACY:BEGIN -->\n(.*?)<!-- V4LEGACY:END -->", re.S)
V4LEGACY_LINE = re.compile(r"^V4LEGACY=(\w+)$")


def check_78(led: Ledger) -> Report:
    r = Report("78", "wiki78-v4-cases",
               "등록 관계가 든 분할마다 그 이름으로 시작하는 V-4 사례 문단이 하나 서고, V4LEGACY 블록 밖의 분할은 그 "
               "문단이 조달처 줄을 들며 줄마다 지목이 실재하는 절에 닿고 구절이 최소 길이를 넘어 그 절 안에 서는가",
               "fail")
    _since, forms = heading_rules(led)
    if len(forms.get(V4_WORD, [])) != 1 or forms[V4_WORD][0].count("*") != 1:
        r.bad(f"docs/baseline.md 의 HEADING 블록에서 예약 낱말 `{V4_WORD}` 의 형이 가변 구간 하나를 둔 하나로 "
              f"서지 않는다")
        return r
    form = forms[V4_WORD][0]
    _s, minlen = sourcing_rules(led)
    if minlen is None:
        r.bad("docs/baseline.md 의 SOURCING 블록에 SOURCING_MINLEN 이 없다")
        return r
    rows = _block_lines(led, V4LEGACY_BLOCK)
    if rows is None:
        r.bad("docs/baseline.md 에 V4LEGACY 블록이 없다")
        return r
    legacy: list[str] = []
    for ln in rows:
        m = V4LEGACY_LINE.match(ln)
        if m is None or m.group(1) in legacy:
            r.bad(f"V4LEGACY 블록의 줄 `{ln}` 이 꼴에 맞지 않거나 이름이 겹친다")
            continue
        legacy.append(m.group(1))
    got = excl_registry(led)
    if got is None:
        r.bad(f"등록 관계를 드는 선언 `{EXCL_DECL}` 이 리포 소스에 없다")
        return r
    decl, parts, _excl = got
    labels = concept_labels(led, decl.rel)
    for name in legacy:
        if name not in parts:
            r.bad(f"V4LEGACY 블록의 `{name}` 을 분할로 드는 partitions 행이 `{EXCL_DECL}` 에 없다")
    # 사례 문단을 분할에 맺는다. 가변 구간이 그 이름으로 시작하는 분할 가운데 이름이 가장 긴 것에 맺어,
    # 한 이름이 다른 이름의 앞머리일 때 두 분할이 같은 문단을 함께 갖지 않게 한다.
    owner: dict[str, list[str]] = {}
    for p in decl.paras:
        head = para_heading(p)
        if head is None or V4_WORD not in head:
            continue
        fill = heading_fill(form, head)
        if fill is None:
            r.bad(f"{decl.rel}:{decl.line}: 머리말 `{head}` 가 예약 낱말 `{V4_WORD}` 을 드는데 그 형과 맞지 않는다")
            continue
        cand = [nm for nm in parts if labels.get(nm) and fill.startswith(labels[nm])]
        if not cand:
            r.bad(f"{decl.rel}:{decl.line}: 사례 문단 `{head}` 가 이름으로 시작하는 분할이 없다")
            continue
        owner.setdefault(max(cand, key=lambda nm: len(labels[nm])), []).append(p)
    cache: dict[int, dict[str, str]] = {}

    def secs(n: int) -> dict[str, str]:
        if n not in cache:
            f = extraction_record(led, n)
            cache[n] = extraction_sections(f) if f is not None else {}
        return cache[n]

    n_src = n_leg = n_lines = 0
    for name in sorted(parts):
        label = labels.get(name)
        if not label:
            r.bad(f"분할 `{name}` 의 한국어 이름을 그 생성자의 docstring 에서 읽을 수 없다")
            continue
        ps = owner.get(name, [])
        if len(ps) != 1:
            r.bad(f"{decl.rel}:{decl.line}: 분할 `{name}`(`{label}`) 의 V-4 사례 문단이 {len(ps)} 개다. 하나여야 한다")
            continue
        found = [m for m in (SOURCING_LINE.match(ln.strip()) for ln in ps[0].splitlines()) if m]
        if name in legacy and exempt("V-4 소급 목록"):
            n_leg += 1
            if found:
                r.bad(f"V4LEGACY 블록이 든 `{name}` 의 사례 문단이 조달처 줄을 들었으므로 그 줄을 걷는다")
            continue
        n_src += 1
        if not found:
            r.bad(f"{decl.rel}:{decl.line}: 분할 `{name}`(`{label}`) 의 사례 문단이 조달처 줄을 들지 않는다(V-4)")
            continue
        for m in found:
            n_lines += 1
            n, sec, phrase = int(m.group(1)), m.group(2), fold(m.group(3))
            if extraction_record(led, n) is None:
                r.bad(f"분할 `{name}` 의 조달처 `E-{n:02d} §{sec}` 의 번호에 해당하는 추출 기록이 없다")
                continue
            if sec not in secs(n):
                r.bad(f"분할 `{name}` 의 조달처 `E-{n:02d} §{sec}` 의 절이 그 기록에 없다")
                continue
            if len(phrase) < minlen:
                r.bad(f"분할 `{name}` 의 조달처 구절의 길이 {len(phrase)} 가 최소 길이 {minlen} 보다 짧다")
                continue
            if phrase not in fold(secs(n)[sec]):
                r.bad(f"분할 `{name}` 의 조달처 구절이 지목한 `E-{n:02d} §{sec}` 안에 없다")
    r.note(f"분할 {len(parts)} · 조달처를 요구받은 것 {n_src} · 그 조달처 줄 {n_lines} · 소급 목록 {n_leg} "
           f"· 구절의 최소 길이 SOURCING_MINLEN={minlen}")
    return r



# 이 단위가 드는 검사. 러너가 이 목록을 이어 붙여 손 열거를 걷는다.
CHECKS = (
    check_10,
    check_13,
    check_14,
    check_24,
    check_25,
    check_33,
    check_34,
    check_38,
    check_48,
    check_57,
    check_60,
    check_62,
    check_66,
    check_67,
    check_68,
    check_69,
    check_70,
    check_71,
    check_72,
    check_73,
    check_74,
    check_75,
    check_76,
    check_77,
    check_78,
)
