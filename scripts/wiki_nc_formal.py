"""형식층 갈래 검사의 음성 대조 주입.

`scripts/wiki_formal.py` 가 든 검사의 주입 함수와 그 사례 목록을 든다. 주입이 어느 단위에
사는지는 그 주입이 겨눈 검사가 사는 단위에서 유도한다.
"""

from __future__ import annotations

import re
from pathlib import Path
import wiki_common
import wiki_formal
from wiki_nc_common import _fixed_cq, add_stub_deferred, edit, ko_word, load, pick, save


def id_no(cf) -> int:
    """`CF-<n>` 의 번호. 형식이 아니면 -1 이다.

    검사 10 이 지목한 항목과 폐기 레코드의 번호로 가르므로, 그 검사를 겨누는 주입이 같은 가름을
    쓰려면 여기서도 번호를 읽어야 한다."""
    m = re.match(r"CF-(\d+)$", str(cf or ""))
    return int(m.group(1)) if m else -1


def inj_10(root):
    """폐기된 id 를 폐기 뒤에 선 항목의 `related` 에 넣는다.

    **지목하는 항목을 박지 않고 유도한다.** 이 주입은 그 항목을 `CF-24` 로 박아 두었는데, 검사
    10 이 폐기 레코드보다 번호가 앞선 항목의 지목을 실패가 아니라 보고로 돌리므로 그 지목은
    구조적으로 실패가 될 수 없다. `collateral-5` 가 받은 판에서 이미 죽어 있었고, 그래서 검사
    10 이 음성 대조를 받지 않는 상태로 여러 회차를 지났다.

    그래서 번호가 가장 작은 폐기 레코드를 고르고, 그 번호보다 큰 살아 있는 결정 항목 가운데
    번호가 가장 큰 것이 그 폐기 대상을 들게 한다. 원장이 자라면 고르는 항목이 함께 뒤로 가므로
    유도가 스스로 유지된다. `related` 는 덮지 않고 덧붙인다. 덮으면 그 항목이 원래 들고 있던
    지목이 사라져 같은 사본에서 다른 검사가 함께 흔들린다."""
    rets = load(root, "retirements")["retirements"]
    first = min(rets, key=lambda q: id_no(q.get("id")))
    dead = first["target"]
    retired = {q["target"] for q in rets if q.get("target")}
    live = [e for e in load(root, "decisions")["decisions"]
            if id_no(e.get("id")) > id_no(first.get("id")) and e.get("id") not in retired]
    if not live:
        raise SystemExit("폐기 레코드보다 뒤에 선 살아 있는 결정 항목이 없어 주입 대상이 없다")
    tgt = max(live, key=lambda e: id_no(e.get("id")))
    related = list(tgt.get("related") or [])
    if dead in related or first.get("id") in related:
        raise SystemExit(f"{tgt['id']} 가 이미 {dead} 나 {first['id']} 를 들어 주입이 조건을 만들지 못한다")
    edit(root, "decisions", tgt["id"],
         lambda e: e.__setitem__("related", list(e.get("related") or []) + [dead]))
    return tgt["id"]


def inj_13(root):
    """없는 id 를 **줄 주석**에 적는다.

    검사 13 의 유니버스가 줄 주석으로 좁혀졌으므로 주입도 줄 주석이어야 걸린다. 블록 주석에
    같은 줄을 적으면 잡히지 않는 것이 좁힘의 뜻이다(SPEC §2.1)."""
    f = root / "CrisisFramework" / "Glossary" / "Core.lean"
    f.write_text(f.read_text(encoding="utf-8") + "\n-- DD:CF-9999\n", encoding="utf-8")


def inj_14(root):
    d = pick(root, "decisions", lambda e: e.get("layer") == "definition")
    f = root / "CrisisFramework" / "Accounting" / "Aggregation.lean"
    f.write_text(f.read_text(encoding="utf-8") + f"\n-- DD:{d['id']}\n", encoding="utf-8")


def inj_14_meta_kept(root):
    """회계층 파일에서 메타 층 항목을 지목한다. 잡히지 않아야 한다.

    메타 층 표지의 면제가 받는 쪽이다. 같은 자리에서 정의층 항목을 지목한 항이 잡히는 것과 짝을
    이룬다."""
    d = pick(root, "decisions", lambda e: e.get("layer") == "meta")
    f = root / "CrisisFramework" / "Accounting" / "Aggregation.lean"
    f.write_text(f.read_text(encoding="utf-8") + f"\n-- DD:{d['id']}\n", encoding="utf-8")
    return d["id"]


def inj_24_missing(root):
    """상주 문서에 없는 규율 ID 를 적는다. 미실재는 선언으로 면제되지 않는다.

    토큰은 검사 23·24 의 계열에 들면서 어느 항목의 `names` 에도 없는 것이어야 한다. 계열 밖의
    글자를 쓰면 애초에 규율 ID 로 읽히지 않아 주입이 조건을 만들지 못한다."""
    f = root / "CLAUDE.md"
    f.write_text(f.read_text(encoding="utf-8")
                 + "\n음성 대조가 주입한 줄이며 Q-99 를 든다.\n", encoding="utf-8")


def _retired_token(root) -> str:
    """첫 폐기 레코드의 대상이 든 규율 ID. 그 대상이 규율 ID 를 들지 않으면 주입 자리가 없다."""
    dead_id = load(root, "retirements")["retirements"][0]["target"]
    tok = None
    for reg in ("decisions", "deferred"):
        for e in load(root, reg)[reg]:
            if e["id"] == dead_id and e.get("names"):
                tok = e["names"][0]
    if not tok:
        raise SystemExit("폐기된 항목이 규율 ID 를 들지 않아 주입 대상이 없다")
    return tok


def inj_24_retired(root):
    """선언되지 않은 폐기 규율을 적는다. CLAUDE.md 는 폐기 지목 선언을 두지 않는다."""
    tok = _retired_token(root)
    f = root / "CLAUDE.md"
    f.write_text(f.read_text(encoding="utf-8")
                 + f"\n음성 대조가 주입한 줄이며 {tok} 을 근거로 든다.\n", encoding="utf-8")
    return tok


def inj_24_declared_kept(root):
    """폐기 지목 선언 줄과 함께 그 폐기 규율을 적는다. 잡히지 않아야 한다.

    폐기 지목 선언의 면제가 받는 쪽이다. 선언 없이 같은 규율을 적은 항이 잡히는 것과 짝을 이룬다."""
    tok = _retired_token(root)
    f = root / "CLAUDE.md"
    f.write_text(f.read_text(encoding="utf-8")
                 + f"\n**폐기 지목:** {tok}\n\n음성 대조가 주입한 줄이며 {tok} 을 근거로 든다.\n",
                 encoding="utf-8")
    return tok


def _inj_10_prose(root, rel: str) -> str:
    """그 문서의 말미에 폐기된 원장 ID 를 든 줄을 더한다."""
    dead = next((q["target"] for q in load(root, "retirements")["retirements"]
                 if q.get("target")), None)
    if dead is None:
        raise SystemExit("폐기 레코드가 대상을 들지 않아 주입 대상이 없다")
    f = root / rel
    if not f.is_file():
        raise SystemExit(f"{rel} 이 없어 주입 대상이 없다")
    f.write_text(f.read_text(encoding="utf-8")
                 + f"\n음성 대조가 주입한 줄이며 {dead} 를 든다.\n", encoding="utf-8")
    return dead


def inj_10_history_kept(root):
    """역사 기록인 종료 문서에 폐기된 원장 ID 를 적는다. 잡히지 않아야 한다.

    역사 기록의 면제가 받는 쪽이다. 같은 줄을 상주 문서에 적은 항이 잡히는 것과 짝을 이룬다."""
    phases = sorted((root / "docs" / "phases").glob("*-closure.md"))
    if not phases:
        raise SystemExit("종료 문서가 없어 주입 대상이 없다")
    return _inj_10_prose(root, str(phases[0].relative_to(root)))


def inj_10_history_neighbor(root):
    """역사 기록이 아닌 상주 문서에 폐기된 원장 ID 를 적는다."""
    return _inj_10_prose(root, "docs/reading-queue-v0.md")


def inj_10_dead_owner_kept(root):
    """폐기된 결정 항목의 `related` 에 폐기 뒤의 폐기된 id 를 넣는다. 잡히지 않아야 한다.

    폐기된 항목 자신의 지목을 면제하는 쪽이다. 살아 있는 항목에 같은 것을 넣은 항이 잡히는 것과
    짝을 이룬다. 폐기 레코드보다 번호가 뒤인 항목을 골라 폐기 전 지목의 면제가 끼지 않게 한다."""
    rets = load(root, "retirements")["retirements"]
    first = min(rets, key=lambda q: id_no(q.get("id")))
    dead = first["target"]
    retired = {q["target"] for q in rets if q.get("target")}
    owners = [e for e in load(root, "decisions")["decisions"]
              if e.get("id") in retired and e.get("id") != dead
              and id_no(e.get("id")) > id_no(first.get("id"))]
    if not owners:
        raise SystemExit("폐기 레코드보다 뒤에 선 폐기된 결정 항목이 없어 주입 대상이 없다")
    tgt = max(owners, key=lambda e: id_no(e.get("id")))
    if dead in (tgt.get("related") or []) or first.get("id") in (tgt.get("related") or []):
        raise SystemExit(f"{tgt['id']} 가 이미 {dead} 나 {first['id']} 를 들어 주입이 조건을 만들지 못한다")
    edit(root, "decisions", tgt["id"],
         lambda e: e.__setitem__("related", list(e.get("related") or []) + [dead]))
    return tgt["id"]


def inj_10_early_kept(root):
    """폐기 레코드보다 번호가 앞선 살아 있는 항목의 `related` 에 그 대상을 넣는다. 잡히지 않아야 한다.

    폐기 전 지목의 면제가 받는 쪽이며 그 지목은 실패가 아니라 보고로 간다. 번호가 뒤인 항목에 같은
    것을 넣은 항이 잡히는 것과 짝을 이룬다."""
    rets = load(root, "retirements")["retirements"]
    last = max(rets, key=lambda q: id_no(q.get("id")))
    dead = last["target"]
    retired = {q["target"] for q in rets if q.get("target")}
    live = [e for e in load(root, "decisions")["decisions"]
            if id_no(e.get("id")) < id_no(last.get("id")) and e.get("id") not in retired
            and e.get("id") != dead]
    if not live:
        raise SystemExit("폐기 레코드보다 앞선 살아 있는 결정 항목이 없어 주입 대상이 없다")
    tgt = max(live, key=lambda e: id_no(e.get("id")))
    if dead in (tgt.get("related") or []) or last.get("id") in (tgt.get("related") or []):
        raise SystemExit(f"{tgt['id']} 가 이미 {dead} 나 {last['id']} 를 들어 주입이 조건을 만들지 못한다")
    edit(root, "decisions", tgt["id"],
         lambda e: e.__setitem__("related", list(e.get("related") or []) + [dead]))
    return tgt["id"]


def inj_25(root):
    """최상위 선언 하나의 표지를 지운다."""
    f = root / "CrisisFramework" / "Glossary" / "Core.lean"
    lines = f.read_text(encoding="utf-8").split("\n")
    for i, ln in enumerate(lines):
        if ln.strip().startswith("-- DD:"):
            del lines[i]
            break
    else:
        raise SystemExit("지울 표지가 없다")
    f.write_text("\n".join(lines), encoding="utf-8")


def _boundary_decls(root: Path):
    """경계 안 선언. **검증기의 수집기를 그대로 불러 쓰고 전사하지 않는다.**

    경계와 머리말 표를 여기서 다시 읽으면 한쪽을 고칠 때 다른 쪽이 조용히 낡고, 주입이
    경계 밖을 겨누게 되어도 그것을 어느 검사도 잡지 않는다."""
    led = wiki_common.Ledger(root)
    since, forms = wiki_common.heading_rules(led)
    inside = [] if since is None else [d for d in led.doc_decls() if d.no >= since]
    return inside, forms


def _append_para(root: Path, d, para: str) -> None:
    """그 선언의 docstring 말미에 문단 하나를 더한다.

    선언 줄보다 앞에 선 마지막 `/-- -/` 블록이 그 선언의 docstring 이라는 것은 검증기의
    수집기가 쓰는 규칙과 같다. 그 규칙을 전사하지 않으려고 같은 정규식을 불러 쓴다."""
    f = root / d.rel
    text = f.read_text(encoding="utf-8")
    cut = sum(len(x) for x in text.splitlines(keepends=True)[:d.line - 1])
    blocks = [m for m in wiki_common.DOC_BLOCK.finditer(text) if m.end() <= cut]
    if not blocks:
        raise SystemExit(f"{d.full} 의 docstring 블록을 찾지 못했다")
    end = blocks[-1].end() - 2            # 닫는 `-/` 앞
    f.write_text(text[:end] + f"\n{para}\n" + text[end:], encoding="utf-8")


def _inj_33_para(root, para: str) -> str:
    """경계 안 선언 가운데 그 낱말을 들지 않는 것 하나의 docstring 에 문단을 더한다.

    기각 레지스터가 그 선언을 `for_decl` 로 들지 않는 것이 주입의 조건이다. 이미 드는 선언을
    고르면 좌변에 들어도 미포착이 서지 않아 주입이 조건을 만들지 못한다."""
    inside, _forms = _boundary_decls(root)
    claimed = {str(e.get("for_decl")) for e in load(root, "rejected")["rejected"]
               if e.get("for_decl")}
    word = wiki_formal.REJECTION_WORD
    for d in inside:
        if d.full in claimed or any(word in p for p in d.paras):
            continue
        _append_para(root, d, para)
        return d.full
    raise SystemExit("경계 안에 주입할 선언이 없다")


def inj_33_heading(root):
    """경계 안 선언의 문단에 **머리말로** 그 예약 낱말을 두고 기각 레지스터에 대응 항목을
    두지 않는다. 좌에서 우로가 실패해야 한다.

    머리말을 `HEADING` 블록의 형 그대로 두어 검사 34 가 함께 걸리지 않게 한다. 걸리면 어느
    검사가 주입을 잡았는지가 갈리지 않는다."""
    return _inj_33_para(root, f"**{wiki_formal.REJECTION_WORD}:** 음성 대조가 주입한 문단이다.")


def inj_33_body(root):
    """경계 안 선언의 문단에 **본문으로만** 그 낱말을 둔다. 잡히지 않아야 한다.

    그 방향을 재지 않으면 「머리말로 좁혔다」와 「여전히 본문을 본다」가 갈리지 않는다."""
    return _inj_33_para(
        root,
        f"**음성 대조가 주입한 문단이다.** 본문에서만 {wiki_formal.REJECTION_WORD} 를 든다.")


def inj_33_right(root):
    """`for_decl` 값을 없는 선언 이름으로 바꾼다. 우에서 좌로가 실패한다."""
    doc = load(root, "rejected")
    e = next((x for x in doc["rejected"] if x.get("for_decl")), None)
    if e is None:
        raise SystemExit("for_decl 을 든 기각 항목이 없어 주입 대상이 없다")
    e["for_decl"] = "CrisisFramework.Definition.NoSuchDeclaration"
    save(root, "rejected", doc)
    return e["for_decl"]


def inj_34_period(root):
    """경계 안 머리말의 마침표를 지운다. 그 머리말이 형과 달라져 실패한다.

    예약 낱말을 들고 마침표로 닫는 머리말만 고른다. 자유 머리말은 형에 걸리지 않으므로
    마침표를 지워도 통과하고, 그러면 주입이 조건을 만들지 못한다."""
    inside, forms = _boundary_decls(root)
    for d in inside:
        f = root / d.rel
        text = f.read_text(encoding="utf-8")
        for p in d.paras:
            head = wiki_common.para_heading(p)
            if not head or not head.endswith(".") or not any(w in head for w in forms):
                continue
            old = f"**{head}**"
            if old not in text:
                continue          # 두 줄에 걸친 머리말은 원문에 그 꼴로 서지 않는다
            f.write_text(text.replace(old, f"**{head[:-1]}**", 1), encoding="utf-8")
            return head
    raise SystemExit("마침표로 닫는 예약 머리말이 경계 안에 없다")


def inj_34_boundary_kept(root):
    """경계 밖 머리말의 마침표를 지운다. 잡히지 않아야 한다.

    머리말 경계의 면제가 받는 쪽이다. 경계 안에서 같은 것을 지운 항이 잡히는 것과 짝을 이룬다.
    경계와 선언은 검증기의 수집기로 고른다."""
    led = wiki_common.Ledger(root)
    since, forms = wiki_common.heading_rules(led)
    if since is None:
        raise SystemExit("HEADING 블록에 경계가 없어 주입 대상이 없다")
    for d in led.doc_decls():
        if d.no >= since:
            continue
        f = root / d.rel
        text = f.read_text(encoding="utf-8")
        for p in d.paras:
            head = wiki_common.para_heading(p)
            if not head or not head.endswith(".") or not any(w in head for w in forms):
                continue
            if not any(wiki_common.heading_matches(x, head) for w in forms if w in head
                       for x in forms[w]):
                continue          # 이미 형을 어긴 머리말은 마침표를 지워도 새로 어기지 않는다
            old = f"**{head}**"
            # 그 파일에서 한 번만 서는 머리말만 고른다. 여러 번 서면 첫 자리가 문단의 머리가 아닌
            # 곳일 수 있고, 그러면 고친 자리를 검사가 머리말로 읽지 않아 주입이 공허해진다.
            if text.count(old) != 1:
                continue
            f.write_text(text.replace(old, f"**{head[:-1]}**", 1), encoding="utf-8")
            return head
    raise SystemExit("마침표로 닫고 형에 맞는 예약 머리말이 경계 밖에 없다")


def inj_34_empty(root):
    """`HEADING` 블록을 비운다. 비어 있으면 통과가 아니라 실패다."""
    f = root / "docs" / "baseline.md"
    text = f.read_text(encoding="utf-8")
    new = re.sub(r"<!-- HEADING:BEGIN -->\n.*?<!-- HEADING:END -->",
                 "<!-- HEADING:BEGIN -->\n<!-- HEADING:END -->",
                 text, count=1, flags=re.S)
    if new == text:
        raise SystemExit("HEADING 블록을 찾지 못했다")
    f.write_text(new, encoding="utf-8")


def _excl_block(root: Path) -> list[str]:
    """사본의 `EXCL` 블록이 든 분할 이름. 주입 셋이 유니버스를 이것으로 읽는다."""
    text = (root / "docs" / "baseline.md").read_text(encoding="utf-8")
    m = wiki_formal.EXCL_BLOCK.search(text)
    if m is None:
        raise SystemExit("EXCL 블록을 찾지 못했다")
    return [x.group(1) for x in
            map(wiki_formal.EXCL_LINE.match, m.group(1).splitlines()) if x]


def _excl_paras(root: Path):
    """사본의 등록 관계 선언과 그 배타성 문단.

    문단마다 (문면, 모든 쌍이 배타적이라 적었는가) 를 든다. 그 판별을 검증기의 함수로 하므로
    주입과 판정이 같은 것을 읽는다. 전사하면 한쪽을 고칠 때 다른 쪽이 조용히 낡는다.
    """
    led = wiki_common.Ledger(root)
    forms = wiki_common.heading_rules(led)[1].get(wiki_formal.EXCLUSIVITY_WORD, [])
    got = wiki_formal.excl_registry(led)
    if got is None:
        raise SystemExit("등록 관계를 드는 선언이 없어 주입 대상이 없다")
    decl, parts, excl = got
    paras = []
    for p in decl.paras:
        head = wiki_common.para_heading(p)
        if head is None:
            continue
        for f in forms:
            if wiki_formal.heading_fill(f, head) is not None:
                paras.append((p, wiki_formal.EXCL_ALL_MARK in f))
                break
    return led, decl, parts, excl, paras


def inj_38_para(root):
    """`EXCL` 블록의 분할에서 배타성 문단을 지운다. 그 분할의 문단이 없으면 실패해야 한다.

    지울 문단을 그 블록이 든 분할의 것에서 고른다. 선언의 첫 배타성 문단을 고르면 그 블록 밖의
    분할의 문단이 앞에 설 때 주입이 검사의 유니버스 밖에 떨어져 실패가 서지 않으며, 그 어긋남이
    음성 대조에서 기대와 어긋난 항으로만 드러난다. 고르는 꼴은 모든 쌍이 배타적이라 적은 분할의
    한 쌍을 지우는 주입과 같고 그 판별을 검증기의 함수로 한다.
    """
    led, decl, _parts, _excl, paras = _excl_paras(root)
    if not paras:
        raise SystemExit("배타성 문단이 없어 주입 대상이 없다")
    labels = wiki_formal.concept_labels(led, decl.rel)
    forms = wiki_common.heading_rules(led)[1][wiki_formal.EXCLUSIVITY_WORD]
    para = None
    for name in _excl_block(root):
        label = labels.get(name)
        if not label:
            continue
        for p, _is_all in paras:
            head = wiki_common.para_heading(p) or ""
            if any((fill := wiki_formal.heading_fill(f, head)) is not None and fill.startswith(label)
                   for f in forms):
                para = p
                break
        if para is not None:
            break
    if para is None:
        raise SystemExit("EXCL 블록이 든 분할의 배타성 문단이 없어 주입 대상이 없다")
    f = root / decl.rel
    text = f.read_text(encoding="utf-8")
    if text.count(para + "\n\n") != 1:
        raise SystemExit("배타성 문단의 문면을 파일에서 한 번으로 찾지 못했다")
    f.write_text(text.replace(para + "\n\n", "", 1), encoding="utf-8")
    return wiki_common.para_heading(para)


def inj_38_pair(root):
    """모든 쌍이 배타적이라 적은 분할의 배타 관계 한 쌍을 지운다.

    문단은 그대로 두고 관계만 지운다. 그 방향을 재지 않으면 「문단과 관계를 함께 본다」와
    「문단만 본다」가 갈리지 않는다.
    """
    led, decl, parts, _excl, paras = _excl_paras(root)
    labels = wiki_formal.concept_labels(led, decl.rel)
    forms = wiki_common.heading_rules(led)[1][wiki_formal.EXCLUSIVITY_WORD]
    all_form = next(f for f in forms if wiki_formal.EXCL_ALL_MARK in f)
    target = None
    for name in _excl_block(root):
        label = labels.get(name)
        cells = parts.get(name) or []
        if not label or len(cells) < 2:
            continue
        for para, is_all in paras:
            fill = wiki_formal.heading_fill(all_form, wiki_common.para_heading(para) or "")
            if is_all and fill is not None and fill.startswith(label):
                target = (name, cells[0], cells[1])
                break
        if target:
            break
    if target is None:
        raise SystemExit("모든 쌍이 배타적이라 적은 분할이 없어 주입 대상이 없다")
    name, a, b = target
    f = root / decl.rel
    lines = f.read_text(encoding="utf-8").splitlines()
    want = {frozenset((a, b))}
    for i, ln in enumerate(lines):
        m = wiki_formal.EXCLUDES_ROW.search(ln)
        if m and frozenset(m.groups()) in want:
            del lines[i]
            f.write_text("\n".join(lines) + "\n", encoding="utf-8")
            return f"{name}: {a} 와 {b}"
    raise SystemExit(f"`{a}` 와 `{b}` 의 배타 관계 줄을 찾지 못했다")


def inj_38_empty(root):
    """`EXCL` 블록을 비운다. 비어 있으면 통과가 아니라 실패다.

    이 항이 없으면 블록이 비었을 때 통과시키는 구현이 음성 대조를 통과한다. 검사 34 의 같은
    항이 그 사유로 이미 서 있다.
    """
    f = root / "docs" / "baseline.md"
    text = f.read_text(encoding="utf-8")
    new = re.sub(r"<!-- EXCL:BEGIN -->\n.*?<!-- EXCL:END -->",
                 "<!-- EXCL:BEGIN -->\n<!-- EXCL:END -->",
                 text, count=1, flags=re.S)
    if new == text:
        raise SystemExit("EXCL 블록을 찾지 못했다")
    f.write_text(new, encoding="utf-8")


def _nc62(root):
    """사본의 등록 관계와 겹침 문단의 형. 검증기의 수집기를 그대로 써서 주입과 판정이 같은 자리를 본다."""
    led = wiki_common.Ledger(root)
    got = wiki_formal.excl_registry(led)
    if got is None:
        raise SystemExit("등록 관계를 드는 선언이 없어 주입 대상이 없다")
    decl, _parts, excl = got
    forms = wiki_common.heading_rules(led)[1].get(wiki_formal.OVERLAP_WORD) or []
    if len(forms) != 1:
        raise SystemExit("겹침 문단의 형이 하나가 아니어서 주입 대상을 고를 수 없다")
    return led, decl, excl, forms[0]


def inj_62_excl(root):
    """`OVERLAP` 블록의 한 쌍을 배타 관계가 등록된 쌍으로 바꾼다.

    같은 상위 개념의 정제이면서 배타 관계가 등록된 쌍을 고른다. 정제의 조건까지 맞추어 두어야 이
    주입이 배타의 단언을 겨누며, 정제가 아닌 쌍을 고르면 다른 단언이 먼저 걸려 그 단언이 재어지지
    않는다. 쌍을 박지 않고 등록 관계에서 유도한다.
    """
    led, decl, excl, _form = _nc62(root)
    refines = wiki_formal.registry_refines(led, decl)
    target = next((p for p in sorted(tuple(sorted(x)) for x in excl)
                   if refines.get(p[0], set()) & refines.get(p[1], set())), None)
    if target is None:
        raise SystemExit("같은 상위 개념의 정제이면서 배타 관계가 등록된 쌍이 없어 주입 대상이 없다")
    f = root / "docs" / "baseline.md"
    text = f.read_text(encoding="utf-8")
    m = wiki_formal.OVERLAP_BLOCK.search(text)
    first = next((ln for ln in (m.group(1).splitlines() if m else [])
                  if wiki_formal.OVERLAP_LINE.match(ln)), None)
    if first is None:
        raise SystemExit("OVERLAP 블록의 쌍을 찾지 못했다")
    body = m.group(1).replace(first, f"OVERLAP={target[0]}|{target[1]}", 1)
    f.write_text(text[:m.start(1)] + body + text[m.end(1):], encoding="utf-8")
    return f"{target[0]}|{target[1]}"


def inj_62_name(root):
    """겹침 문단 하나의 머리말에서 한 개념의 이름을 지운다.

    문단은 남기고 이름 하나만 지운다. 문단을 통째로 지우는 주입은 형과 맞는 문단을 고르는
    자리만 재고, 쌍과 문단을 두 이름으로 맺는 자리를 재지 않는다.
    """
    led, decl, _excl, form = _nc62(root)
    labels = wiki_formal.concept_labels(led, decl.rel)
    for a, b in wiki_formal.overlap_pairs(led):
        la, lb = labels.get(a), labels.get(b)
        if not la or not lb:
            continue
        for p in decl.paras:
            head = wiki_common.para_heading(p)
            fill = wiki_formal.heading_fill(form, head) if head is not None else None
            if fill is None or la not in fill or lb not in fill:
                continue
            f = root / decl.rel
            text = f.read_text(encoding="utf-8")
            raw = f"**{head}**"
            if text.count(raw) != 1:
                raise SystemExit("겹침 문단의 머리말을 파일에서 한 번으로 찾지 못했다")
            f.write_text(text.replace(raw, f"**{head.replace(lb, '', 1)}**", 1), encoding="utf-8")
            return f"{a}|{b}"
    raise SystemExit("OVERLAP 블록의 쌍을 든 겹침 문단이 없어 주입 대상이 없다")


# 검사 48 의 주입이 세우는 사본의 파일. **주입이 제 대상을 세운다.** 경계 안 표지를 가진 선언이
# 받은 판에 아직 없으므로 기존 선언을 굽히는 꼴로는 이 주입이 서지 않으며, 경계가 뒤 회차에
# 올라가도 같은 사유로 공허해지지 않는다. 자리를 정의층에 두는 까닭은 그 검사의 유니버스가
# 형식층 docstring 이라는 것이다.
NC48_FILE = ("CrisisFramework", "Definition", "NcSourcingProbe.lean")


NC48_DECL = "ncSourcingProbe"


# 실재하지 않는 절 번호. 추출 기록의 절이 두 자리를 넘지 않으므로 이 꼴이 어느 기록에도 없다.
NC48_GHOST_SECTION = "99-99"


def _nc48_material(root):
    """사본에서 조달처 줄이 설 재료를 고른다.

    (기록 번호, 절 번호, 그 절에 있는 구절, 그 기록의 다른 절에 있는 구절) 을 낸다. **재료를
    검증기의 수집기로 고른다.** 꼴을 전사하면 그 검사가 꼴을 고칠 때 이 주입이 조용히
    공허해지고, 번호를 박으면 기록이 늘거나 절이 덧붙을 때 다른 자리를 겨누게 된다.
    """
    led = wiki_common.Ledger(root)
    _since, minlen = wiki_formal.sourcing_rules(led)
    if minlen is None:
        raise SystemExit("사본의 SOURCING 블록에서 구절의 최소 길이를 읽지 못했다")
    want = minlen + 8          # 짧게 줄이는 주입이 하한 아래로 내려갈 여유를 둔다
    d = root / "docs" / "extractions"
    for f in sorted(d.glob("extraction-*.md")):
        m = wiki_common.EXTRACTION_FILE_NO.match(f.name)
        if m is None:
            continue
        secs = wiki_formal.extraction_sections(f)
        picked = []
        for no in sorted(secs):
            body = wiki_formal.fold(secs[no])
            # 낫표와 Lean 의 주석 표지를 담은 구절은 쓰지 않는다. 앞은 조달처 줄의 울타리를
            # 닫아 버리고 뒤는 docstring 을 닫아 버린다.
            if any(x in body for x in ("「", "」", "-/", "/-")):
                continue
            if len(body) >= want:
                picked.append((no, body[:want]))
            if len(picked) == 2:
                break
        if len(picked) < 2:
            continue
        (no_a, phrase), (_no_b, other) = picked
        if other in wiki_formal.fold(secs[no_a]):
            continue           # 다른 절의 구절이 그 절에도 있으면 그 주입이 공허해진다
        return int(m.group(1)), no_a, phrase, other
    raise SystemExit("조달처 줄의 재료가 될 절 둘을 가진 추출 기록이 없다")


def _nc48_plant(root, bend, inside: bool = True):
    """경계 안 표지를 가진 선언을 사본에 세우고 그 조달처 줄을 굽힌다.

    굽히지 않은 꼴은 그 검사를 통과하므로, 굽힌 자리 하나만이 새 위반 줄을 낸다. `inside` 가
    거짓이면 표지를 경계 바로 앞의 번호로 두어 조달처 경계의 면제가 받는 자리에 세운다. `dotted`
    는 조달처 줄을 그대로 두고 점으로 이은 절 번호를 든 문단을 더한다.
    """
    led = wiki_common.Ledger(root)
    since, minlen = wiki_formal.sourcing_rules(led)
    if since is None:
        raise SystemExit("사본의 SOURCING 블록에서 경계를 읽지 못했다")
    rec, sec, phrase, other = _nc48_material(root)
    extra = ""
    if bend == "dotted":
        src = f"조달처: E-{rec:02d} §{sec} 「{phrase}」"
        extra = f"그 구조는 E-{rec:02d} §{sec}.9 의 꼴을 따른다.\n\n"
    elif bend == "phrase":
        src = f"조달처: E-{rec:02d} §{sec} 「{other}」"
    elif bend == "section":
        src = f"조달처: E-{rec:02d} §{NC48_GHOST_SECTION} 「{phrase}」"
    elif bend == "short":
        src = f"조달처: E-{rec:02d} §{sec} 「{phrase[:minlen - 1]}」"
    elif bend == "drop":
        src = ""
    else:
        raise SystemExit(f"굽히는 꼴을 알 수 없다: {bend!r}")
    para = ["**이 정의가 배제하는 사례:**",
            "음성 대조가 세운 사본 안의 사례이며 리포의 어느 판에도 들어가지 않는다."]
    if src:
        para.append(src)
    f = root.joinpath(*NC48_FILE)
    f.write_text(
        "/-\n정의층 — 음성 대조의 조달처 프로브\n\n"
        "이 파일은 음성 대조가 사본에만 세우는 것이며 리포의 어느 판에도 들어가지 않는다.\n-/\n\n"
        "namespace CrisisFramework.Definition\n\n"
        "/--\n음성 대조가 세운 선언.\n\n"
        "**대응 비형식 개념:** 없다.\n\n"
        + "\n".join(para) + "\n\n"
        + extra
        + "**기각한 대체 정의:**\n기각한 것이 없다.\n\n"
        "**수 체계를 받지 않는다.**\n-/\n"
        f"-- DD:CF-{since if inside else since - 1}\n"
        f"def {NC48_DECL} : Bool := true\n\n"
        "end CrisisFramework.Definition\n", encoding="utf-8")
    return f"CrisisFramework.Definition.{NC48_DECL}: E-{rec:02d} §{sec}"


def inj_48_phrase(root):
    """조달처 줄의 구절을 그 기록의 다른 절에 있는 구절로 바꾼다."""
    return _nc48_plant(root, "phrase")


def inj_48_drop(root):
    """경계 안 선언의 조달처 줄을 지운다."""
    return _nc48_plant(root, "drop")


def inj_48_section(root):
    """지목의 절 번호를 실재하지 않는 것으로 바꾼다."""
    return _nc48_plant(root, "section")


def inj_48_short(root):
    """구절을 최소 길이 아래로 줄인다."""
    return _nc48_plant(root, "short")


def inj_48_dotted_kept(root):
    """조달처 줄을 그대로 두고 점으로 이은 절 번호를 든 지목을 더한다. 잡히지 않아야 한다.

    점 꼴 지목의 면제가 받는 쪽이다. 붙임표 꼴로 실재하지 않는 절을 든 항이 잡히는 것과 짝을 이룬다."""
    return _nc48_plant(root, "dotted")


def inj_48_boundary_kept(root):
    """경계 밖 표지를 가진 선언의 조달처 줄을 지운다. 잡히지 않아야 한다.

    조달처 경계의 면제가 받는 쪽이다. 경계 안 표지로 같은 것을 지운 항이 잡히는 것과 짝을 이룬다."""
    return _nc48_plant(root, "drop", inside=False)


def inj_57_numeral(root):
    """그 머리 블록에 항의 수를 수사로 적는다.

    수는 고정 절의 줄 수에서 얻고 관형형으로 적는다. 관형형을 받는 꼴이 이 검사의 고유한 자리이므로,
    기수형으로만 주입하면 그 꼴이 빠져도 이 주입이 통과한다. 수사의 두 표는 검증기에서 가져온다.
    """
    f = root / wiki_formal.CQ_FIXED_FILE
    text = f.read_text(encoding="utf-8")
    m = wiki_formal.CQ_HEAD_BLOCK.match(text)
    if m is None:
        raise SystemExit(f"{wiki_formal.CQ_FIXED_FILE} 의 머리 블록을 찾지 못해 주입할 자리가 없다")
    word = ko_word(len(_fixed_cq(root)))
    for card, attr in wiki_formal.CQ_KO_ATTRIBUTIVE.items():
        if word.endswith(card):
            word = word[:-len(card)] + attr
            break
    sentence = f"이 파일은 {word} 물음을 든다."
    f.write_text(text[:m.end(1)] + sentence + "\n" + text[m.end(1):], encoding="utf-8")
    return sentence


def _inj_60_target(root):
    """회계층 파일 가운데 이름공간을 닫는 줄이 한 번 서는 첫 파일과 그 줄."""
    anchor = "\nend CrisisFramework.Accounting\n"
    for f in sorted((root / wiki_formal.CURRENCY_GUARD_DIR).glob("*.lean")):
        src = f.read_text(encoding="utf-8")
        if src.count(anchor) == 1:
            return f, src, anchor
    raise SystemExit("이름공간을 닫는 줄이 한 번 서는 회계층 파일이 없어 주입할 자리가 없다")


def _inj_60_put(root, name, binders, args):
    f, src, anchor = _inj_60_target(root)
    decl = (f"\ndef {name} {{ι Party Obs Ext Lvl Currency : Type}}{binders}\n"
            f"    (e : Env ℤ Obs Ext Lvl){args} (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) : ℤ :=\n"
            f"  ∑ i ∈ S.index, evalTerm e (S.assign i).amount\n")
    # 주입한 합의 항이 금액을 평가하고 표시 통화 판정을 들지 않음을 넣기 전에 단언한다. 그 둘이
    # 서지 않으면 이 주입이 겨눈 자리가 서지 않는다.
    terms = [t for t in wiki_formal.sum_terms(decl) if wiki_formal.CURRENCY_GUARD_AMOUNT.search(t)]
    if len(terms) != 1 or wiki_formal.CURRENCY_GUARD_CUR.search(terms[0]):
        raise SystemExit("주입할 선언의 합의 항이 겨눈 꼴이 아니다")
    f.write_text(src.replace(anchor, decl + anchor), encoding="utf-8")
    return name


def inj_60_unguarded(root):
    """가드 없는 합을 하나 더한다. 통화를 받지 않고 금액을 그대로 더하는 선언이다."""
    return _inj_60_put(root, "injectedUnguardedTotal", "", "")


def inj_60_binder_only(root):
    """타입클래스 바인더와 통화 인자만 더하고 합의 항은 그대로 둔 선언을 주입한다.

    가드를 선언 본문 전량에서 찾는 꼴이면 바인더의 결정 가능 등식이나 통화 인자를 가드로 읽어 이
    주입을 놓친다. 그 거짓 음성을 재는 항이며, 바인더와 인자가 주입한 문면에 실제로 서는지를 넣기
    전에 단언한다.
    """
    binders = " [DecidableEq Currency]"
    args = " (c : Currency)"
    name = _inj_60_put(root, "injectedBinderOnlyTotal", binders, args)
    f, src, _anchor = _inj_60_target(root)
    if binders.strip() not in src or args.strip() not in src:
        raise SystemExit("주입한 선언에 바인더와 통화 인자가 서지 않는다")
    return name


# 이 단위가 거느리는 음성 대조의 사례. 하네스가 단위 순서로 이 목록을 이어
# 붙이며 사례의 손 열거를 들지 않는다. **선언으로 두는 까닭은** 이 목록을 읽는
# 검사가 뿌리의 소스를 텍스트로 읽으므로 모듈의 값을 모으는 꼴이면 그 검사가
# 읽을 문면이 없다는 것이다.
def _inj_66_put(root, para: str) -> str:
    """주입할 문단을 수집기가 낸 첫 선언의 docstring 말미에 더한다. 그 선언의 이름을 낸다."""
    led = wiki_common.Ledger(root)
    d = next((x for x in led.doc_decls() if x.paras), None)
    if d is None:
        raise SystemExit("docstring 을 가진 선언이 없어 주입 대상이 없다")
    _append_para(root, d, para)
    return d.full


def inj_66_dead(root):
    """폐기된 원장 번호를 든 구멍 등재 구절을 넣는다. 번호가 가장 작은 폐기 대상을 골라 박지 않는다."""
    rets = load(root, "retirements")["retirements"]
    dead = min((q["target"] for q in rets if q.get("target")), key=id_no)
    return _inj_66_put(root, f"그 결손은 구멍으로 등재되어 있다(`{dead}`).")


def inj_66_uncited(root):
    """번호를 들지 않은 구멍 등재 구절을 넣는다. 계수가 상한을 넘어 실패해야 한다."""
    return _inj_66_put(root, "그 결손은 구멍으로 등재되어 있다.")


def inj_66_wrapped(root):
    """줄바꿈으로 갈린 구멍 등재 구절을 번호 없이 넣는다. 공백을 접지 않고 찾으면 놓치는 꼴이다."""
    return _inj_66_put(root, "그 결손은 구멍으로\n등재되어 있다.")


def inj_66_live_kept(root):
    """살아 있는 이연 번호를 든 구멍 등재 구절을 넣는다. 적발이 늘지 않아야 한다."""
    dead = {q["target"] for q in load(root, "retirements")["retirements"] if q.get("target")}
    live = [e["id"] for e in load(root, "deferred")["deferred"] if e.get("id") not in dead]
    # 원장에 살아 있는 이연이 없으면 사본에만 뼈대 항을 세워 그 번호를 든다.
    hole = max(live, key=id_no) if live else add_stub_deferred(root, "CF-9066", None)
    return _inj_66_put(root, f"그 결손은 구멍으로 등재되어 있다(`{hole}`).")


def inj_66_other_kept(root):
    """구멍을 그 구절이 아닌 꼴로 드는 문면을 넣는다. 적발이 늘지 않아야 한다."""
    return _inj_66_put(root, "그 결손을 구멍으로 남길지는 뒤의 페이즈가 정한다.")


def inj_66_spaced(root):
    """구멍과 조사를 줄바꿈으로 띄어 쓴 등재 구절을 번호 없이 넣는다. 공백을 접으면 띄어 쓴 꼴이 된다."""
    return _inj_66_put(root, "그 결손은 구멍\n으로 등재되어 있다.")


def inj_66_remaining(root):
    """구멍으로 남아 있다고 적는 구절을 번호 없이 넣는다. 구멍이 서 있다는 주장이므로 적발이 늘어야 한다."""
    return _inj_66_put(root, "그 결손은 구멍으로 남아 있다.")


def inj_66_hypothetical_kept(root):
    """등재하면 결손이 구멍으로 올라간다는 가정문을 넣는다. 구멍이 서 있다는 주장이 아니므로 적발이 늘지 않아야 한다."""
    return _inj_66_put(root, "그 관계를 등재하면 그 결손이 구멍으로 올라간다.")



# ------------------------------------------------------------------ 검사 67 · 68

def _live_last(root, reg: str) -> str:
    """사본의 그 레지스터에서 마지막 살아 있는 항목의 번호. 박아 두면 그 항목이 폐기되는 회차마다 깨진다."""
    dead = {q["target"] for q in load(root, "retirements")["retirements"] if q.get("target")}
    for e in reversed(load(root, reg)[reg]):
        if e.get("id") and e["id"] not in dead:
            return e["id"]
    raise SystemExit(f"{reg} 레지스터에 살아 있는 항목이 없어 주입이 조건을 만들지 못한다")


def _first_section(root) -> tuple[int, str]:
    """번호가 가장 작은 추출 기록과 그 첫 절. 지목이 닿는 자리를 사본에서 고른다."""
    led = wiki_common.Ledger(root)
    for n in range(1, 1000):
        f = wiki_common.extraction_record(led, n)
        if f is None:
            continue
        secs = wiki_formal.extraction_sections(f)
        if secs:
            return n, next(iter(secs))
    raise SystemExit("절을 가진 추출 기록이 없어 주입이 조건을 만들지 못한다")


def _inj_67_put(root, recv: str | None = None, hole: str | None = None,
                sec: str | None = None, swap: tuple[str, str] | None = None) -> str:
    """꼴에 맞는 판정 문단을 짓고, 주어진 자리를 바꾸어 수집기가 낸 첫 선언의 docstring 말미에 더한다.

    받는 결정과 새 구멍과 지목은 사본에서 고른다. 주입마다 그 가운데 하나만 어긋나게 바꾼다."""
    n, first = _first_section(root)
    recv = recv or _live_last(root, "decisions")
    if hole is None:
        # 원장에 살아 있는 이연이 없으면 사본에만 뼈대 항을 세워 새 구멍으로 든다.
        dead = {q["target"] for q in load(root, "retirements")["retirements"] if q.get("target")}
        live = any(e.get("id") and e["id"] not in dead for e in load(root, "deferred")["deferred"])
        hole = _live_last(root, "deferred") if live else add_stub_deferred(root, "CF-9067", None)
    para = (f"**{wiki_formal.JUDGMENT_WORD} 판정:** 주장은 음성 대조가 넣은 문단의 주장이며, 그 자리는 이음이다. "
            "이 주장이 거짓이려면\n그 문단이 그리는 관측이 서야 한다. "
            f"이 판정을 원장의 `{recv}` 이 받는다.\n"
            f"- 인자 1 · 공표 실측 · 음성 대조의 지목(E-{n} §{sec or first})\n"
            "- 인자 2 · 측정 불가 · 반사실 미평가(`counterfactualUnevaluated`). 얻지 않은 조달의 액수를 요구한다\n"
            "- 결합 · 측정 불가\n"
            "- 우회 · 특징짓기 · 인자 2 · 주장을 상한으로 약하게 한다\n"
            "- 우회 뒤의 결합 · 공표 실측\n"
            f"- 새 구멍 · `{hole}` · 인자 2 · 음성 대조가 넣은 남는 독해")
    if swap is not None:
        assert para.count(swap[0]) == 1, swap[0]
        para = para.replace(swap[0], swap[1], 1)
    return _inj_66_put(root, para)


def inj_67_combined(root):
    """결합을 인자의 가장 낮은 등급과 다르게 둔 문단을 넣는다."""
    return _inj_67_put(root, swap=("- 결합 · 측정 불가", "- 결합 · 공표 실측"))


def inj_67_receiver(root):
    """없는 원장 번호를 판정을 받는 항목으로 든 문단을 넣는다. 원장의 가장 큰 번호 다음 번호를 쓴다."""
    top = max(id_no(e.get("id")) for reg in wiki_common.REGISTERS for e in load(root, reg)[reg])
    return _inj_67_put(root, recv=f"CF-{top + 1}")


def inj_67_dead_hole(root):
    """폐기된 이연을 새 구멍으로 든 문단을 넣는다. 번호가 가장 작은 폐기된 이연을 고른다."""
    dead = {q["target"] for q in load(root, "retirements")["retirements"] if q.get("target")}
    holes = [e["id"] for e in load(root, "deferred")["deferred"] if e.get("id") in dead]
    if not holes:
        raise SystemExit("폐기된 이연 항목이 없어 주입이 조건을 만들지 못한다")
    return _inj_67_put(root, hole=min(holes, key=id_no))


def inj_67_section(root):
    """실재하지 않는 절을 지목한 인자를 든 문단을 넣는다."""
    return _inj_67_put(root, sec="999-1")


def inj_67_ok_kept(root):
    """꼴에 맞는 문단을 넣는다. 적발이 늘지 않아야 한다."""
    return _inj_67_put(root)


def inj_68_dead(root):
    """폐기된 원장 번호를 든 문장을 넣는다. 번호가 가장 작은 폐기 대상을 고른다."""
    rets = load(root, "retirements")["retirements"]
    dead = min((q["target"] for q in rets if q.get("target")), key=id_no)
    return _inj_66_put(root, f"그 결손을 `{dead}` 가 든다.")


def inj_68_kept(root):
    """폐기 레코드의 번호와 살아 있는 번호를 든 문장을 넣는다. 적발이 늘지 않아야 한다."""
    rets = load(root, "retirements")["retirements"]
    if not rets:
        raise SystemExit("폐기 레코드가 없어 주입이 조건을 만들지 못한다")
    last = max(rets, key=lambda q: id_no(q.get("id")))
    return _inj_66_put(root, f"그 처분은 `{last['id']}` 가 들고 대체는 `{_live_last(root, 'decisions')}` 다.")


# ------------------------------------------------------------ 검사 69 ~ 73 · 소스 문면만 읽어 서는 검사

def _layer_files(root: Path, top: str) -> list[Path]:
    files = sorted((root / "CrisisFramework" / top).glob("*.lean"))
    if not files:
        raise SystemExit(f"CrisisFramework/{top}/ 에 형식층 파일이 없어 주입할 자리가 없다")
    return files


def _module_of(root: Path, f: Path) -> str:
    return ".".join(f.relative_to(root).with_suffix("").parts)


def _add_import(f: Path, line: str) -> None:
    """마지막 import 줄 뒤에 한 줄을 더한다. import 줄이 없으면 주입할 자리가 없다."""
    lines = f.read_text(encoding="utf-8").split("\n")
    idx = [i for i, ln in enumerate(lines) if ln.startswith("import ")]
    if not idx:
        raise SystemExit(f"{f.name} 에 import 줄이 없어 주입할 자리가 없다")
    lines.insert(idx[-1] + 1, line)
    f.write_text("\n".join(lines), encoding="utf-8")


def _append(f: Path, code: str) -> None:
    f.write_text(f.read_text(encoding="utf-8").rstrip("\n") + "\n\n" + code + "\n", encoding="utf-8")


def _glossary(root: Path) -> Path:
    f = root / wiki_formal.GLOSSARY_DIR / "Core.lean"
    if not f.is_file():
        raise SystemExit("용어집 파일이 없어 주입할 자리가 없다")
    return f


def inj_69_upward(root):
    """정의층 파일에 회계층 모듈을 들이는 줄을 넣는다."""
    target = _module_of(root, _layer_files(root, "Accounting")[0])
    _add_import(_layer_files(root, "Definition")[0], f"import {target}")


def inj_69_glossary(root):
    """용어집에 정의층 모듈을 들이는 줄을 넣는다.

    용어집 파일이 import 줄을 들지 않으므로 파일의 맨 앞에 둔다. Lean 이 import 를 파일의 첫 명령으로만
    받으므로 그 자리가 실제로 그 줄이 설 수 있는 자리다.
    """
    f = _glossary(root)
    f.write_text(f"import {_module_of(root, _layer_files(root, 'Definition')[0])}\n"
                 + f.read_text(encoding="utf-8"), encoding="utf-8")


def inj_69_outside(root):
    """층 디렉터리 밖에 형식층 파일을 둔다."""
    (root / "CrisisFramework" / "InjectedStray.lean").write_text(
        "import Mathlib.Data.Nat.Notation\n\ndef injectedStray : ℕ := 0\n", encoding="utf-8")


def inj_69_kept(root):
    """정의층 파일에 같은 층의 import 와 회계층 모듈을 든 주석 줄을 넣는다. 잡히지 않아야 한다."""
    defs = _layer_files(root, "Definition")
    if len(defs) < 2:
        raise SystemExit("정의층 파일이 둘보다 적어 같은 층의 import 를 만들 수 없다")
    upper = _module_of(root, _layer_files(root, "Accounting")[0])
    _add_import(defs[0], f"import {_module_of(root, defs[1])}\n-- import {upper}")


def inj_70_prop_def(root):
    """용어집에 개념을 받아 명제를 내는 정의를 넣는다."""
    _append(_glossary(root), "def injectedConceptProp (c : Concept) : Prop := True")


def inj_70_theorem(root):
    """용어집에 정리를 넣는다."""
    _append(_glossary(root), "theorem injectedGlossaryTheorem : True := trivial")


def inj_70_bool_ctor(root):
    """참거짓을 받는 생성자를 든 귀납 타입을 용어집에 넣는다."""
    _append(_glossary(root), "inductive InjectedFlag where\n  | flag (b : Bool)")


def inj_70_kept(root):
    """주석에 정리의 낱말을 적고 인자 없는 생성자를 든 귀납 타입을 더한다. 잡히지 않아야 한다."""
    _append(_glossary(root), "-- theorem injected : Prop\n/- lemma instance structure Bool → -/\n"
            "inductive InjectedTag where\n  | tagA\n  | tagB\n  deriving DecidableEq, Repr")


def _relation_type(root: Path) -> tuple[Path, str, str]:
    m = None
    for ln in wiki_common._baseline_block(wiki_common.Ledger(root), wiki_formal.RELATIONS_BLOCK).splitlines():
        m = wiki_formal.RELATION_TYPE_LINE.match(ln) or m
    if m is None:
        raise SystemExit("RELATIONS 블록에서 관계 타입을 읽지 못해 주입할 자리가 없다")
    f = _glossary(root)
    head = f"inductive {m.group(1)} where\n"
    src = f.read_text(encoding="utf-8")
    if src.count(head) != 1:
        raise SystemExit("관계 타입의 머리 줄이 한 번 서지 않아 주입할 자리가 없다")
    return f, src, head


def inj_71_extra(root):
    """관계 타입에 다섯째 생성자를 넣는다."""
    f, src, head = _relation_type(root)
    f.write_text(src.replace(head, head + "  | injectedRel (a b : Concept)\n"), encoding="utf-8")


def inj_71_missing(root):
    """관계 타입의 생성자 하나를 지운다. 블록의 마지막 관계를 고른다."""
    f, src, head = _relation_type(root)
    led = wiki_common.Ledger(root)
    names = [m.group(1) for ln in wiki_common._baseline_block(led, wiki_formal.RELATIONS_BLOCK).splitlines()
             for m in [wiki_formal.RELATION_LINE.match(ln)] if m]
    i = src.index(head)
    body = src[i:]
    m = re.search(r"^[ \t]+\|[ \t]*" + re.escape(names[-1]) + r"\b[^\n]*\n", body, re.M)
    if m is None:
        raise SystemExit("지울 생성자가 관계 타입에 서지 않는다")
    f.write_text(src[:i] + body[:m.start()] + body[m.end():], encoding="utf-8")


def inj_71_newtype(root):
    """개념을 인자로 받는 생성자를 든 새 귀납 타입을 넣는다."""
    _append(_glossary(root), "inductive InjectedPair where\n  | pair (a b : Concept)")


def inj_71_kept(root):
    """주석에 다섯째 관계를 적고 개념의 열거에 인자 없는 생성자를 더한다. 잡히지 않아야 한다."""
    f = _glossary(root)
    src = f.read_text(encoding="utf-8")
    head = "inductive Concept where\n"
    if src.count(head) != 1:
        raise SystemExit("개념의 열거 머리 줄이 한 번 서지 않아 주입할 자리가 없다")
    src = src.replace(head, head + "  | injectedConcept\n")
    f.write_text(src.rstrip("\n") + "\n\n-- | fifthRelation (a b : Concept)\n", encoding="utf-8")


def _simp_target(root: Path) -> Path:
    return _layer_files(root, "Accounting")[0]


def inj_72_simp(root):
    """only 없는 simp 를 넣는다."""
    _append(_simp_target(root), "example : True := by simp")


def inj_72_norm_num(root):
    """보조정리를 더한 norm_num 을 넣는다."""
    _append(_simp_target(root), "example : (2 : ℤ) + 2 = 4 := by norm_num [Int.add_comm]")


def inj_72_linarith(root):
    """linarith 를 넣는다. 피하는 꼴이 없는 전술이다."""
    _append(_simp_target(root), "example (a : ℤ) (h : a ≤ 1) : a ≤ 2 := by linarith only [h]")


def inj_72_field_simp(root):
    """방출기를 주지 않은 field_simp 를 넣는다."""
    _append(_simp_target(root), "example : True := by field_simp")


def inj_72_kept(root):
    """only 를 든 simp 와 설정 괄호 뒤의 only 와 방출기를 준 field_simp 와 simp 속성을 넣는다.

    잡히지 않아야 한다. 설정 괄호와 속성의 괄호를 건너뛰지 않는 꼴이면 이 항이 적발로 선다.
    """
    _append(_simp_target(root),
            "example : True := by simp only [and_self]\n"
            "example : True := by simp (config := { decide := true }) +arith only []\n"
            "example : True := by field_simp (disch := assumption)\n"
            "example : True := by aesop (config := { enableSimp := false })\n"
            "attribute [simp] Int.add_comm\n"
            "@[simp] theorem injectedSimpAttr : True := trivial")


def _stem_target(root: Path) -> Path:
    return _layer_files(root, "Definition")[0]


def inj_73_def(root):
    """어간을 이름으로 든 정의를 넣는다."""
    _append(_stem_target(root), "def liquidity : ℕ := 0")


def inj_73_binder(root):
    """어간을 이름으로 든 바인더를 넣는다."""
    _append(_stem_target(root), "def injectedFn (capital : ℕ) : ℕ := capital")


def inj_73_index(root):
    """어간에 첨자를 붙인 존재 변수를 넣는다."""
    _append(_stem_target(root), "theorem injectedEx : ∃ margin₁ : ℕ, margin₁ = margin₁ := ⟨0, rfl⟩")


def inj_73_kept(root):
    """한정어를 든 식별자와 어간을 든 주석과 import 줄을 넣는다. 잡히지 않아야 한다."""
    f = _stem_target(root)
    _add_import(f, "import CrisisFramework.Definition.Collateral")
    _append(f, "-- capital money\n/- liquidity collateral -/\n"
            "def liquidityBalanceSheetCapacity : ℕ := 0")

# 검사 74 부터 78 의 주입이 사본에 세우는 프로브 파일. 리포의 어느 판에도 들어가지 않는다.
NCDOC_FILE = ("CrisisFramework", "Definition", "NcDocProbe.lean")


def _ncdoc_plant(root: Path, body: str) -> str:
    """정의층에 프로브 파일을 세우고 그 이름공간 안에 선언 문면을 둔다."""
    f = root.joinpath(*NCDOC_FILE)
    f.write_text("/-\n정의층 — 음성 대조의 문서화 문면 프로브\n\n"
                 "이 파일은 음성 대조가 사본에만 세우는 것이며 리포의 어느 판에도 들어가지 않는다.\n-/\n\n"
                 "namespace CrisisFramework.Definition\n\n" + body.rstrip("\n") + "\n\n"
                 "end CrisisFramework.Definition\n", encoding="utf-8")
    return "/".join(NCDOC_FILE)


def _d2_doc(skip: str = "", dup: str = "", empty: str = "") -> str:
    """D-2 의 세 머리말을 든 문서화 문면. 낱말을 주면 그 문단을 빼거나 겹치거나 비운다."""
    items = [("대응 비형식 개념", "**대응 비형식 개념:** 음성 대조가 세운 개념이다."),
             ("배제하는 사례", "**이 정의가 배제하는 사례:** 음성 대조가 세운 사례이며 리포의 어느 판에도 들지 않는다."),
             ("기각한 대체 정의", "**기각한 대체 정의:** 기각한 것이 없다.")]
    out = ["음성 대조가 세운 선언."]
    for w, para in items:
        if w == skip:
            continue
        out.append(para.split("**", 2)[0] + "**" + para.split("**")[1] + "**" if w == empty else para)
        if w == dup:
            out.append(para)
    out.append("**수 체계를 받지 않는다.**")
    return "/--\n" + "\n\n".join(out) + "\n-/"


def _heading_since(root: Path) -> int:
    since, _forms = wiki_common.heading_rules(wiki_common.Ledger(root))
    if since is None:
        raise SystemExit("HEADING 블록에 경계가 없어 주입 대상이 없다")
    return since


def inj_74_missing(root):
    """문서화 문면이 없는 선언을 넣는다."""
    return _ncdoc_plant(root, "-- DD:CF-1\ndef ncNoDoc : Bool := true")


def inj_74_plain(root):
    """문서화 문면 자리에 일반 주석 블록을 둔 선언을 넣는다."""
    return _ncdoc_plant(root, "/- 일반 주석이다. -/\n-- DD:CF-1\ndef ncPlainComment : Bool := true")


def inj_74_after_field(root):
    """구조체의 필드 뒤에 바로 선 선언을 넣는다. 필드 문면을 그 선언의 문서화 문면으로 세지 않아야 한다."""
    return _ncdoc_plant(root, "/-- 음성 대조가 세운 구조체. -/\n-- DD:CF-1\nstructure NcFieldHost where\n"
                              "  /-- 필드의 문면. -/\n  x : Bool\ndef ncAfterField : Bool := true")


def inj_74_kept(root):
    """문서화 문면과 선언 사이에 줄 주석을 더한다. 잡히지 않아야 한다."""
    return _ncdoc_plant(root, "/-- 음성 대조가 세운 선언. -/\n-- 줄 주석이다.\n\n-- DD:CF-1\n"
                              "def ncCommentBetween : Bool := true")


def _ncd2(root, **kw) -> str:
    return _ncdoc_plant(root, _d2_doc(**kw) + f"\n-- DD:CF-{_heading_since(root)}\ndef ncD2Probe : Bool := true")


def inj_75_drop(root):
    """경계 안의 정의에서 대응 비형식 개념의 문단을 지운다."""
    return _ncd2(root, skip="대응 비형식 개념")


def inj_75_dup(root):
    """같은 머리말의 문단을 겹쳐 든다."""
    return _ncd2(root, dup="기각한 대체 정의")


def inj_75_empty(root):
    """머리말만 두고 본문을 비운다."""
    return _ncd2(root, empty="대응 비형식 개념")


def inj_75_d8_kept(root):
    """witness 와 상수 족 함수를 세 항목 없이 넣는다. 잡히지 않아야 한다."""
    since = _heading_since(root)
    return _ncdoc_plant(root,
        f"/-- witness (A-3). 음성 대조가 세운 증거다. -/\n-- DD:CF-{since}\ndef ncWitnessProbe : Bool := true\n\n"
        f"/-- 한 값을 모든 시점에 두는 족. -/\n-- DD:CF-{since}\n"
        f"def NcProbeFamily.constant (b : Bool) : ℕ → Bool := fun _ => b")


def _d2legacy(root: Path) -> list[str]:
    rows = wiki_formal._block_lines(wiki_common.Ledger(root), wiki_formal.D2LEGACY_BLOCK) or []
    return [m.group(1) for m in map(wiki_formal.D2LEGACY_LINE.match, rows) if m]


def _decl_of(root: Path, name: str):
    led = wiki_common.Ledger(root)
    d = next((x for x in led.doc_decls() if x.full.removeprefix("CrisisFramework.") == name), None)
    if d is None:
        raise SystemExit(f"`{name}` 을 사본에서 찾지 못했다")
    return d


def inj_75_legacy_kept(root):
    """소급 목록의 선언의 문서화 문면에 문단을 더한다. 잡히지 않아야 한다."""
    names = _d2legacy(root)
    if not names:
        raise SystemExit("D2LEGACY 블록이 비어 주입 대상이 없다")
    _append_para(root, _decl_of(root, names[0]), "음성 대조가 더한 문단이다.")
    return names[0]


def inj_75_legacy_full(root):
    """소급 목록의 선언에 세 항목을 다 채운다. 그 줄을 걷으라는 실패가 서야 한다."""
    names = _d2legacy(root)
    if not names:
        raise SystemExit("D2LEGACY 블록이 비어 주입 대상이 없다")
    d = _decl_of(root, names[0])
    for para in ("**대응 비형식 개념:** 음성 대조가 채운 항목이다.",
                 "**이 정의가 배제하는 사례:** 음성 대조가 채운 항목이다.",
                 "**기각한 대체 정의:** 음성 대조가 채운 항목이다."):
        _append_para(root, _decl_of(root, names[0]), "\n" + para)
    return names[0]


def _nct2(root, doc: str, no: int | None = None) -> str:
    n = _heading_since(root) if no is None else no
    return _ncdoc_plant(root, doc + f"\n-- DD:CF-{n}\ntheorem ncT2Probe : True := trivial")


def inj_76_drop(root):
    """경계 안의 정리에서 반증 조건의 문단을 지운다."""
    return _nct2(root, "/--\n음성 대조가 세운 정리.\n\n**가정을 두지 않는다.**\n-/")


def inj_76_body_only(root):
    """그 낱말을 머리말이 아닌 본문으로만 든다."""
    return _nct2(root, "/--\n음성 대조가 세운 정리. 이 명제가 거짓이려면 무엇이 관측되어야 하는가를 본문에만 든다.\n\n"
                       "**가정을 두지 않는다.**\n-/")


def inj_76_dup(root):
    """반증 조건의 문단을 겹쳐 든다."""
    p = "**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 음성 대조가 세운 조건이다."
    return _nct2(root, f"/--\n음성 대조가 세운 정리.\n\n{p}\n\n{p}\n\n**가정을 두지 않는다.**\n-/")


def inj_76_boundary_kept(root):
    """경계 밖의 표지를 단 정리를 반증 조건 없이 넣는다. 잡히지 않아야 한다."""
    return _nct2(root, "/--\n음성 대조가 세운 정리.\n\n**가정을 두지 않는다.**\n-/", _heading_since(root) - 1)


def _prereg_since(root: Path) -> int:
    rows = wiki_formal._block_lines(wiki_common.Ledger(root), wiki_formal.PREREG_BLOCK) or []
    ms = [m for m in map(wiki_formal.PREREG_SINCE_LINE.match, rows) if m]
    if len(ms) != 1:
        raise SystemExit("PREREG 블록에 경계가 없어 주입 대상이 없다")
    return int(ms[0].group(1))


def _nc77(root, paras: list[str], no: int | None = None) -> str:
    n = _prereg_since(root) if no is None else no
    doc = "/--\n" + "\n\n".join(["음성 대조가 세운 구조체."] + paras) + "\n-/"
    return _ncdoc_plant(root, doc + f"\n-- DD:CF-{n}\nstructure NcPreregProbe where\n  /-- 필드. -/\n  x : Bool")


def inj_77_missing(root):
    """경계 안의 표지를 단 구조체를 판정 문단 없이 넣는다."""
    return _nc77(root, [])


def inj_77_ghost(root):
    """받는다고 적고 실재하지 않는 생성자를 든다."""
    return _nc77(root, ["**용어집의 선행 등록을 받는다.** `Concept.ncNoSuchConcept` 를 받는다."])


def inj_77_both(root):
    """두 형을 겹쳐 든다."""
    return _nc77(root, ["**용어집의 선행 등록을 받는다.** `Concept.constraint` 를 받는다.",
                        "**용어집의 선행 등록을 받지 않는다.** 음성 대조가 세운 사유다."])


def inj_77_boundary_kept(root):
    """경계 밖의 표지를 단 구조체를 판정 문단 없이 넣는다. 잡히지 않아야 한다."""
    return _nc77(root, [], _prereg_since(root) - 1)


def _v4_material(root: Path):
    """(용어집 파일, 분할마다의 사례 문단, 소급 목록). 고르는 쪽을 검증기의 함수로 한다."""
    led = wiki_common.Ledger(root)
    got = wiki_formal.excl_registry(led)
    if got is None:
        raise SystemExit("등록 관계를 드는 선언이 없어 주입 대상이 없다")
    decl, parts, _excl = got
    labels = wiki_formal.concept_labels(led, decl.rel)
    form = wiki_common.heading_rules(led)[1][wiki_formal.V4_WORD][0]
    paras = {}
    for p in decl.paras:
        fill = wiki_formal.heading_fill(form, wiki_common.para_heading(p) or "")
        if fill is None:
            continue
        cand = [nm for nm in parts if labels.get(nm) and fill.startswith(labels[nm])]
        if cand:
            paras[max(cand, key=lambda nm: len(labels[nm]))] = p
    rows = wiki_formal._block_lines(led, wiki_formal.V4LEGACY_BLOCK) or []
    legacy = [m.group(1) for m in map(wiki_formal.V4LEGACY_LINE.match, rows) if m]
    return root / decl.rel, paras, legacy


def _v4_sourced(root: Path):
    f, paras, legacy = _v4_material(root)
    for name, p in sorted(paras.items()):
        if name not in legacy and any(wiki_formal.SOURCING_LINE.match(ln.strip()) for ln in p.splitlines()):
            return f, name, p
    raise SystemExit("조달처 줄을 든 블록 밖 분할의 사례 문단이 없어 주입 대상이 없다")


def _v4_replace(f: Path, old: str, new: str) -> None:
    text = f.read_text(encoding="utf-8")
    if text.count(old) != 1:
        raise SystemExit("사례 문단의 문면을 파일에서 한 번으로 찾지 못했다")
    f.write_text(text.replace(old, new, 1), encoding="utf-8")


def inj_78_drop_para(root):
    """분할의 사례 문단을 지운다."""
    f, name, p = _v4_sourced(root)
    _v4_replace(f, p + "\n\n", "")
    return name


def inj_78_phrase(root):
    """조달처 줄의 구절을 그 절에 없는 것으로 바꾼다."""
    f, name, p = _v4_sourced(root)
    ln = next(x for x in p.splitlines() if wiki_formal.SOURCING_LINE.match(x.strip()))
    m = wiki_formal.SOURCING_LINE.match(ln.strip())
    _v4_replace(f, ln, ln.replace(f"「{m.group(3)}」", "「음성 대조가 바꾼 구절이며 어느 절에도 없다」"))
    return name


def inj_78_drop_sourcing(root):
    """블록 밖 분할의 조달처 줄을 지운다."""
    f, name, p = _v4_sourced(root)
    kept = "\n".join(x for x in p.splitlines() if not wiki_formal.SOURCING_LINE.match(x.strip()))
    _v4_replace(f, p, kept)
    return name


def inj_78_section(root):
    """조달처 줄의 절 번호를 실재하지 않는 것으로 바꾼다."""
    f, name, p = _v4_sourced(root)
    ln = next(x for x in p.splitlines() if wiki_formal.SOURCING_LINE.match(x.strip()))
    m = wiki_formal.SOURCING_LINE.match(ln.strip())
    _v4_replace(f, ln, ln.replace(f"§{m.group(2)}", f"§{NC48_GHOST_SECTION}", 1))
    return name


def inj_78_legacy_kept(root):
    """블록에 든 분할의 사례 문단에 문장을 더한다. 잡히지 않아야 한다."""
    f, paras, legacy = _v4_material(root)
    name = next((nm for nm in legacy if nm in paras), None)
    if name is None:
        raise SystemExit("V4LEGACY 블록이 든 분할의 사례 문단이 없어 주입 대상이 없다")
    _v4_replace(f, paras[name], paras[name] + " 음성 대조가 더한 문장이다.")
    return name


CASES = [
    ("10", "wiki10-ghost-ref", "폐기된 id 를 related 에 넣는다", inj_10, None),
    ("13", "wiki13-dd-target", "없는 id 를 줄 주석에 적는다", inj_13, None),
    ("14", "wiki14-dd-layer", "회계층 파일에서 정의층 항목을 지목한다", inj_14, None),
    ("24", "wiki24-doc-rule-ghost", "상주 문서에 없는 규율 ID 를 적는다", inj_24_missing, None),
    ("24", "wiki24-doc-rule-ghost", "선언되지 않은 폐기 규율을 적는다", inj_24_retired, None),
    ("25", "wiki25-marker-missing", "최상위 선언 하나의 표지를 지운다", inj_25, None),
    ("33", "wiki33-rejection-registered", "경계 안 문단의 머리말에 그 예약 낱말을 둔다", inj_33_heading, None),
    ("33", "wiki33-rejection-registered", "경계 안 문단의 본문에만 그 낱말을 둔다", inj_33_body, None, "nocatch"),
    ("33", "wiki33-rejection-registered", "for_decl 값을 없는 선언 이름으로 바꾼다", inj_33_right, None),
    ("34", "wiki34-heading-form", "경계 안 머리말의 마침표를 지운다", inj_34_period, None),
    ("34", "wiki34-heading-form", "HEADING 블록을 비운다", inj_34_empty, None),
    ("38", "wiki38-partition-exclusivity", "EXCL 블록의 분할에서 배타성 문단을 지운다", inj_38_para, None),
    ("38", "wiki38-partition-exclusivity", "모든 쌍이 배타적이라 적은 분할의 배타 관계 한 쌍을 지운다", inj_38_pair, None),
    ("38", "wiki38-partition-exclusivity", "EXCL 블록을 비운다", inj_38_empty, None),
    ("48", "wiki48-extraction-sourcing", "조달처 줄의 구절을 그 기록의 다른 절에 있는 구절로 바꾼다", inj_48_phrase, None),
    ("48", "wiki48-extraction-sourcing", "경계 안 선언의 조달처 줄을 지운다", inj_48_drop, None),
    ("48", "wiki48-extraction-sourcing", "지목의 절 번호를 실재하지 않는 것으로 바꾼다", inj_48_section, None),
    ("48", "wiki48-extraction-sourcing", "구절을 최소 길이 아래로 줄인다", inj_48_short, None),
    ("57", "wiki57-cq-count-numeral", "그 머리 블록에 항의 수를 수사로 적는다", inj_57_numeral, None),
    ("60", "wiki60-currency-guard", "가드 없는 합을 하나 더한다", inj_60_unguarded, None),
    ("60", "wiki60-currency-guard", "타입클래스 바인더와 통화 인자만 더한 선언을 주입한다", inj_60_binder_only, None),
    ("62", "wiki62-overlap-paragraph", "OVERLAP 블록의 한 쌍을 배타 관계가 등록된 쌍으로 바꾼다", inj_62_excl, None),
    ("62", "wiki62-overlap-paragraph", "겹침 문단 하나의 머리말에서 한 개념의 이름을 지운다", inj_62_name, None),
    ("66", "wiki66-hole-claim", "폐기된 원장 번호를 든 구멍 등재 구절을 넣는다", inj_66_dead, None),
    ("66", "wiki66-hole-claim", "번호를 들지 않은 구멍 등재 구절을 넣는다", inj_66_uncited, None),
    ("66", "wiki66-hole-claim", "줄바꿈으로 갈린 구멍 등재 구절을 번호 없이 넣는다", inj_66_wrapped, None),
    ("66", "wiki66-hole-claim", "살아 있는 이연 번호를 든 구멍 등재 구절을 넣는다", inj_66_live_kept, None, "nocatch"),
    ("66", "wiki66-hole-claim", "구멍을 그 구절이 아닌 꼴로 드는 문면을 넣는다", inj_66_other_kept, None, "nocatch"),
    ("66", "wiki66-hole-claim", "구멍과 조사를 띄어 쓴 등재 구절을 번호 없이 넣는다", inj_66_spaced, None),
    ("66", "wiki66-hole-claim", "구멍으로 남아 있다고 적는 구절을 번호 없이 넣는다", inj_66_remaining, None),
    ("66", "wiki66-hole-claim", "등재하면 결손이 구멍으로 올라간다는 가정문을 넣는다", inj_66_hypothetical_kept, None, "nocatch"),
    ("67", "wiki67-judgment-paragraph", "결합을 인자의 가장 낮은 등급과 다르게 둔 문단을 넣는다", inj_67_combined, None),
    ("67", "wiki67-judgment-paragraph", "없는 원장 번호를 판정을 받는 항목으로 든 문단을 넣는다", inj_67_receiver, None),
    ("67", "wiki67-judgment-paragraph", "폐기된 이연을 새 구멍으로 든 문단을 넣는다", inj_67_dead_hole, None),
    ("67", "wiki67-judgment-paragraph", "실재하지 않는 절을 지목한 인자를 든 문단을 넣는다", inj_67_section, None),
    ("67", "wiki67-judgment-paragraph", "꼴에 맞는 문단을 넣는다", inj_67_ok_kept, None, "nocatch"),
    ("68", "wiki68-formal-retired-ref", "폐기된 원장 번호를 든 문장을 넣는다", inj_68_dead, None),
    ("68", "wiki68-formal-retired-ref", "폐기 레코드의 번호와 살아 있는 번호를 든 문장을 넣는다", inj_68_kept, None, "nocatch"),
    ("69", "wiki69-import-direction", "정의층 파일에 회계층 모듈을 들이는 줄을 넣는다", inj_69_upward, None),
    ("69", "wiki69-import-direction", "용어집에 정의층 모듈을 들이는 줄을 넣는다", inj_69_glossary, None),
    ("69", "wiki69-import-direction", "층 디렉터리 밖에 형식층 파일을 둔다", inj_69_outside, None),
    ("69", "wiki69-import-direction", "정의층 파일에 같은 층의 import 와 회계층 모듈을 든 주석 줄을 넣는다", inj_69_kept, None, "nocatch"),
    ("70", "wiki70-glossary-property", "용어집에 개념을 받아 명제를 내는 정의를 넣는다", inj_70_prop_def, None),
    ("70", "wiki70-glossary-property", "용어집에 정리를 넣는다", inj_70_theorem, None),
    ("70", "wiki70-glossary-property", "참거짓을 받는 생성자를 넣는다", inj_70_bool_ctor, None),
    ("70", "wiki70-glossary-property", "주석에 정리의 낱말을 적고 인자 없는 생성자를 든 귀납 타입을 더한다", inj_70_kept, None, "nocatch"),
    ("71", "wiki71-glossary-relation", "관계 타입에 다섯째 생성자를 넣는다", inj_71_extra, None),
    ("71", "wiki71-glossary-relation", "관계 타입의 생성자 하나를 지운다", inj_71_missing, None),
    ("71", "wiki71-glossary-relation", "개념을 인자로 받는 생성자를 든 새 귀납 타입을 넣는다", inj_71_newtype, None),
    ("71", "wiki71-glossary-relation", "주석에 다섯째 관계를 적고 개념의 열거에 생성자를 더한다", inj_71_kept, None, "nocatch"),
    ("72", "wiki72-default-simp", "only 없는 simp 를 넣는다", inj_72_simp, None),
    ("72", "wiki72-default-simp", "보조정리를 더한 norm_num 을 넣는다", inj_72_norm_num, None),
    ("72", "wiki72-default-simp", "linarith 를 넣는다", inj_72_linarith, None),
    ("72", "wiki72-default-simp", "방출기를 주지 않은 field_simp 를 넣는다", inj_72_field_simp, None),
    ("72", "wiki72-default-simp", "only 를 든 simp 와 설정 괄호 뒤의 only 와 방출기를 준 field_simp 와 simp 속성을 넣는다", inj_72_kept, None, "nocatch"),
    ("73", "wiki73-stem-standalone", "어간을 이름으로 든 정의를 넣는다", inj_73_def, None),
    ("73", "wiki73-stem-standalone", "어간을 이름으로 든 바인더를 넣는다", inj_73_binder, None),
    ("73", "wiki73-stem-standalone", "어간에 첨자를 붙인 존재 변수를 넣는다", inj_73_index, None),
    ("73", "wiki73-stem-standalone", "한정어를 든 식별자와 어간을 든 주석과 import 줄을 넣는다", inj_73_kept, None, "nocatch"),
    ("10", "wiki10-ghost-ref", "역사 기록인 종료 문서에 폐기된 원장 ID 를 적는다", inj_10_history_kept, None, "nocatch"),
    ("10", "wiki10-ghost-ref", "역사 기록이 아닌 상주 문서에 폐기된 원장 ID 를 적는다", inj_10_history_neighbor, None),
    ("10", "wiki10-ghost-ref", "폐기된 결정 항목의 related 에 폐기된 id 를 넣는다", inj_10_dead_owner_kept, None, "nocatch"),
    ("10", "wiki10-ghost-ref", "폐기 레코드보다 앞선 항목의 related 에 그 대상을 넣는다", inj_10_early_kept, None, "nocatch"),
    ("14", "wiki14-dd-layer", "회계층 파일에서 메타 층 항목을 지목한다", inj_14_meta_kept, None, "nocatch"),
    ("24", "wiki24-doc-rule-ghost", "폐기 지목 선언 줄과 함께 그 폐기 규율을 적는다", inj_24_declared_kept, None, "nocatch"),
    ("34", "wiki34-heading-form", "경계 밖 머리말의 마침표를 지운다", inj_34_boundary_kept, None, "nocatch"),
    ("48", "wiki48-extraction-sourcing", "점으로 이은 절 번호를 든 지목을 더한다", inj_48_dotted_kept, None, "nocatch"),
    ("48", "wiki48-extraction-sourcing", "경계 밖 표지를 가진 선언의 조달처 줄을 지운다", inj_48_boundary_kept, None, "nocatch"),
    ("74", "wiki74-docstring-present", "문서화 문면이 없는 선언을 넣는다", inj_74_missing, None),
    ("74", "wiki74-docstring-present", "문서화 문면 자리에 일반 주석 블록을 둔 선언을 넣는다", inj_74_plain, None),
    ("74", "wiki74-docstring-present", "구조체의 필드 뒤에 바로 선 선언을 넣는다", inj_74_after_field, None),
    ("74", "wiki74-docstring-present", "문서화 문면과 선언 사이에 줄 주석을 더한다", inj_74_kept, None, "nocatch"),
    ("75", "wiki75-d2-items", "경계 안의 정의에서 대응 비형식 개념의 문단을 지운다", inj_75_drop, None),
    ("75", "wiki75-d2-items", "같은 머리말의 문단을 겹쳐 든다", inj_75_dup, None),
    ("75", "wiki75-d2-items", "머리말만 두고 본문을 비운다", inj_75_empty, None),
    ("75", "wiki75-d2-items", "witness 와 상수 족 함수를 세 항목 없이 넣는다", inj_75_d8_kept, None, "nocatch"),
    ("75", "wiki75-d2-items", "소급 목록의 선언에 문단을 더한다", inj_75_legacy_kept, None, "nocatch"),
    ("75", "wiki75-d2-items", "소급 목록의 선언에 세 항목을 다 채운다", inj_75_legacy_full, None),
    ("76", "wiki76-t2-falsification", "경계 안의 정리에서 반증 조건의 문단을 지운다", inj_76_drop, None),
    ("76", "wiki76-t2-falsification", "그 낱말을 머리말이 아닌 본문으로만 든다", inj_76_body_only, None),
    ("76", "wiki76-t2-falsification", "반증 조건의 문단을 겹쳐 든다", inj_76_dup, None),
    ("76", "wiki76-t2-falsification", "경계 밖의 정리를 반증 조건 없이 넣는다", inj_76_boundary_kept, None, "nocatch"),
    ("77", "wiki77-d7-preregistration", "경계 안의 표지를 단 구조체를 판정 문단 없이 넣는다", inj_77_missing, None),
    ("77", "wiki77-d7-preregistration", "받는다고 적고 실재하지 않는 생성자를 든다", inj_77_ghost, None),
    ("77", "wiki77-d7-preregistration", "두 형을 겹쳐 든다", inj_77_both, None),
    ("77", "wiki77-d7-preregistration", "경계 밖의 표지를 단 구조체를 판정 문단 없이 넣는다", inj_77_boundary_kept, None, "nocatch"),
    ("78", "wiki78-v4-cases", "분할의 사례 문단을 지운다", inj_78_drop_para, None),
    ("78", "wiki78-v4-cases", "조달처 줄의 구절을 그 절에 없는 것으로 바꾼다", inj_78_phrase, None),
    ("78", "wiki78-v4-cases", "블록 밖 분할의 조달처 줄을 지운다", inj_78_drop_sourcing, None),
    ("78", "wiki78-v4-cases", "조달처 줄의 절 번호를 실재하지 않는 것으로 바꾼다", inj_78_section, None),
    ("78", "wiki78-v4-cases", "블록에 든 분할의 사례 문단에 문장을 더한다", inj_78_legacy_kept, None, "nocatch"),
]


# 면제의 경계 양쪽을 찌르는 사례. (면제의 이름, 쪽, 주입 함수) 이며 쪽은 경계 안쪽에서 잡히지 않아야
# 하는 「안」과 경계 바로 바깥에서 잡히는 「밖」이다. 검사 65 가 이 목록을 사례 목록과 값 정본의 면제
# 등록에 맞댄다.
EXEMPT_EDGES = [
    ("역사 기록", "안", inj_10_history_kept),
    ("역사 기록", "밖", inj_10_history_neighbor),
    ("폐기된 항목 자신의 지목", "안", inj_10_dead_owner_kept),
    ("폐기된 항목 자신의 지목", "밖", inj_10),
    ("폐기 전 지목", "안", inj_10_early_kept),
    ("폐기 전 지목", "밖", inj_10),
    ("메타 층 표지", "안", inj_14_meta_kept),
    ("메타 층 표지", "밖", inj_14),
    ("폐기 지목 선언", "안", inj_24_declared_kept),
    ("폐기 지목 선언", "밖", inj_24_retired),
    ("머리말 경계", "안", inj_34_boundary_kept),
    ("머리말 경계", "밖", inj_34_period),
    ("점 꼴 지목", "안", inj_48_dotted_kept),
    ("점 꼴 지목", "밖", inj_48_section),
    ("조달처 경계", "안", inj_48_boundary_kept),
    ("조달처 경계", "밖", inj_48_drop),
    ("D-2 소급 목록", "안", inj_75_legacy_kept),
    ("D-2 소급 목록", "밖", inj_75_drop),
    ("선행 등록 경계", "안", inj_77_boundary_kept),
    ("선행 등록 경계", "밖", inj_77_missing),
    ("V-4 소급 목록", "안", inj_78_legacy_kept),
    ("V-4 소급 목록", "밖", inj_78_drop_sourcing),
]
