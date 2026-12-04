#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""논문이 드는 셈 가운데 여러 줄의 프로그램이 내는 것을 커밋 하나에서 다시 내는 결정 세션의 상주 설비.

**이 모듈은 검증 스크립트가 부르지 않는다.** 논문의 수는 명령의 출력으로만 들어가고(작성 규칙 1.6 (4)),
부록 B 가 그 명령을 든다. 장을 쓴 에이전트들이 보고의 본문에만 적은 프로그램을 이 파일로 옮겨, 공개
전의 결정 세션과 논문의 독자가 명령 하나로 같은 수를 다시 내게 한다.

**입력은 커밋 하나의 트리다.** 파일은 `git show <커밋>:<경로>` 로 읽고 목록은 `git ls-tree` 로 뽑으므로
작업 트리의 상태가 출력에 들지 않는다. 출력의 꼬리표는 영어다. 논문의 독자가 부록 B 와 맞대어 읽기
때문이다.

    python3 scripts/paper_numbers.py <절> [--root 리포 뿌리] [--commit 커밋]
    python3 scripts/paper_numbers.py selftest

절은 여섯과 `all` 이다.

- `ledger`    12장의 원장 셈. 레지스터의 크기와 이연 항목의 층과 재개 트리거와 끝남과 대체의 사슬.
- `reach`     12장의 셈. 2장부터 10장까지의 배정된 Lean 파일이 닿는 구멍과 닿지 않는 구멍의 사슬.
- `cqfin`     12장의 표. CQ-fin 의 항목마다 원장의 처분과 마지막 살아 있는 처분.
- `chainends` 13장의 셈. 이연 항목의 수와 대체의 사슬이 끝나는 레지스터.
- `tested`    11장과 13장의 셈. 보조 논증 판정 문단과 노트북이 검정하는 문단과 자료 목록의 항목.
- `trailers`  부록 A 의 표. 커밋을 공동 저자 트레일러의 모델 이름으로 센다.

음성 대조는 임시 리포에 작은 원장과 장과 노트북과 커밋을 세우고, 절마다 입력을 하나 바꾸면 그 절의
출력이 바뀌는지를 잰다.
"""

import argparse
import collections
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REGISTERS = ("decisions", "deferred", "rejected", "retirements")
JUDGMENT = "보조 논증 판정:"


def tally(items) -> dict:
    """센 값을 열쇠의 차례로 낸다. 집합을 도는 차례가 해시에 따라 달라도 출력이 같게 한다."""
    return dict(sorted(collections.Counter(items).items(), key=lambda kv: str(kv[0])))


class Tree:
    """커밋 하나의 트리를 읽는 자리."""

    def __init__(self, root: Path, commit: str):
        self.root = root
        self.commit = commit
        self._paths: list[str] | None = None

    def git(self, *args: str, env: dict | None = None) -> str:
        out = subprocess.run(["git", "-C", str(self.root), *args], capture_output=True,
                             text=True, encoding="utf-8", env=env)
        if out.returncode != 0:
            raise SystemExit(f"git {' '.join(args)} 가 실패했다: {out.stderr.strip()}")
        return out.stdout

    def paths(self) -> list[str]:
        if self._paths is None:
            self._paths = self.git("ls-tree", "-r", "--name-only", self.commit).splitlines()
        return self._paths

    def text(self, path: str) -> str:
        return self.git("show", f"{self.commit}:{path}")

    def json(self, path: str):
        return json.loads(self.text(path))

    def register(self, name: str) -> list[dict]:
        return self.json(f"docs/decisions/{name}.json")[name]


def section_ledger(t: Tree, out) -> None:
    regs = {n: t.register(n) for n in REGISTERS}
    reg = {e["id"]: n for n, xs in regs.items() for e in xs}
    D, R = regs["deferred"], regs["retirements"]
    ids = {e["id"] for e in D}
    layer = {e["id"]: e["layer"] for e in D}
    kind = lambda e: (e["reopen_when"] or {}).get("kind") or "null"
    C = collections.Counter
    out("1 entries per register:", {n: len(xs) for n, xs in regs.items()})
    out("2 retirements by register of target:", tally((reg.get(r["target"]) for r in R)))
    ret = {r["target"]: r for r in R}
    out("3 deferred items with a retirement:", sum(i in ret for i in ids),
        "without:", sum(i not in ret for i in ids))
    out("4 deferred by layer:", tally((layer.values())))
    out("5 deferred by trigger kind:", tally((kind(e) for e in D)))
    out("6 trigger kind, meta:", tally((kind(e) for e in D if e["layer"] == "meta")))
    out("7 trigger kind, not meta:", tally((kind(e) for e in D if e["layer"] != "meta")))
    arcs = t.json("docs/arcs.json")["arcs"]
    att: dict[str, list[str]] = {}
    for a in arcs:
        for h in a["holes"]:
            att.setdefault(h, []).append(a["name"])
    issued = C(e["origin"]["arc"] for e in D)
    issued_meta = C(e["origin"]["arc"] for e in D if e["layer"] == "meta")
    out("8 per arc: name status | issued (meta) | attached (meta) | phases")
    for a in arcs:
        n = a["name"]
        out("  ", n, a["status"], "|", issued[n], issued_meta[n], "|", len(a["holes"]),
            sum(layer.get(h) == "meta" for h in a["holes"]), "|", len(a["phases"]))
    out("9 attached ids", sum(len(a["holes"]) for a in arcs), "distinct", len(att),
        "by more than one arc", sum(len(v) > 1 for v in att.values()),
        "not in deferred", sum(h not in ids for h in att))
    na = sorted(i for i in ids if i not in att)
    origin = {e["id"]: e["origin"]["arc"] for e in D}
    out("10 deferred attached by no arc:", len(na), "by layer", tally((layer[i] for i in na)),
        "by origin arc", tally((origin[i] for i in na)))

    def cls(i: str) -> str:
        rb = ret[i].get("replaced_by")
        return reg.get(rb, "none") if rb else "none"

    if any(i not in ret for i in ids):
        out("11-23 skipped: a deferred item has no retirement")
        return
    out("11 ending by register of replaced_by:", tally((cls(i) for i in ids)))
    out("12 replaced_by null:", sum("replaced_by" in ret[i] and ret[i]["replaced_by"] is None for i in ids),
        "field absent:", sum("replaced_by" not in ret[i] for i in ids))
    out("13 ending, meta:", tally((cls(i) for i in ids if layer[i] == "meta")),
        "not meta:", tally((cls(i) for i in ids if layer[i] != "meta")))

    def terminal(i: str) -> tuple[str, int]:
        n = 0
        while cls(i) == "deferred":
            i = ret[i]["replaced_by"]
            n += 1
        return cls(i), n

    out("14 end of the chain of replacements:", tally((terminal(i)[0] for i in ids)),
        "longest chain (replacements):", max(terminal(i)[1] for i in ids))
    out("15 replaced by a deferred item of another layer:",
        sum(cls(i) == "deferred" and layer[ret[i]["replaced_by"]] != layer[i] for i in ids))
    out("16 meta by origin arc:", tally((e["origin"]["arc"] for e in D if e["layer"] == "meta")))
    out("17 meta by origin arc and trigger kind:",
        sorted(C((e["origin"]["arc"], kind(e)) for e in D if e["layer"] == "meta").items()))
    out("18 retired in each arc:", tally((ret[i]["origin"]["arc"] for i in ids)))
    out("19 attached meta in total:", sum(layer.get(h) == "meta" for a in arcs for h in a["holes"]))
    out("20 unattached retired in the arc in which they were written:",
        sum(ret[i]["origin"]["arc"] == origin[i] for i in na), "in another arc:",
        sum(ret[i]["origin"]["arc"] != origin[i] for i in na))
    longest = max(sorted(ids), key=lambda i: terminal(i)[1])
    chain = [longest]
    while cls(chain[-1]) == "deferred":
        chain.append(ret[chain[-1]]["replaced_by"])
    out("21 longest replacement chain:", " -> ".join(chain), "-> ends in", cls(chain[-1]),
        ret[chain[-1]].get("replaced_by"))
    out("22 items without replaced_by field:",
        sorted((r["id"], r["target"]) for r in R if r["target"] in ids and "replaced_by" not in r))
    out("23 deferred items not meta:", sum(layer[i] != "meta" for i in ids))


ASSIGN = re.compile(r"^% assigned: (\S+)$")
DOC = re.compile(r"/-[-!](.*?)-/", re.S)
IDRE = re.compile(r"CF-\d+")
DD = re.compile(r"^\s*-- DD:(CF-\d+)", re.M)


def section_reach(t: Tree, out) -> None:
    D = t.register("deferred")
    allD = {e["id"]: e for e in D}
    nonmeta = {e["id"]: e for e in D if e["layer"] != "meta"}
    assign: dict[str, list[str]] = {}
    for p in t.paths():
        m = re.fullmatch(r"papers/chapters/([^/]+)\.tex", p)
        if not m:
            continue
        for line in t.text(p).split("\n"):
            a = ASSIGN.match(line)
            if a and a.group(1).endswith(".lean"):
                assign.setdefault(m.group(1), []).append(a.group(1))
    per_chapter: dict[str, set[str]] = {}
    named_by_docstring: set[str] = set()
    for ch in sorted(assign):
        s: set[str] = set()
        for f in assign[ch]:
            text = t.text(f)
            named = set()
            for d in DOC.findall(text):
                named |= set(IDRE.findall(d))
            markers = set(DD.findall(text))
            named_by_docstring |= {i for i in named if i in allD}
            h = {i for i in named if i in nonmeta}
            h |= {i for i, e in nonmeta.items() if set(e.get("related", [])) & markers}
            s |= h
        per_chapter[ch] = s
    reached = set().union(*per_chapter.values()) if per_chapter else set()
    for ch, s in per_chapter.items():
        out(ch, len(s))
    unr = set(nonmeta) - reached
    out("reached (union)", len(reached))
    out("nonmeta", len(nonmeta))
    out("unreached nonmeta", len(unr))
    multi = collections.Counter(i for s in per_chapter.values() for i in s)
    out("reached by more than one chapter", sum(1 for v in multi.values() if v > 1))
    out("deferred items that a docstring of an assigned file names", len(named_by_docstring))
    out("unreached by layer", tally((nonmeta[i]["layer"] for i in unr)))
    out("unreached by origin arc", tally((nonmeta[i]["origin"]["arc"] for i in unr)))
    out("assigned Lean files", sum(len(v) for v in assign.values()))
    ret = {r["target"]: r for r in t.register("retirements")}

    def path(i: str) -> list[str]:
        seq = [i]
        while seq[-1] in ret and ret[seq[-1]].get("replaced_by") in allD:
            seq.append(ret[seq[-1]]["replaced_by"])
        return seq

    into_reached = [i for i in unr if any(j in reached for j in path(i)[1:])]
    into_meta = [i for i in unr if any(allD[j]["layer"] == "meta" for j in path(i)[1:])]
    out("unreached whose chain leads to a reached hole", len(into_reached))
    out("unreached whose chain passes to a meta item", len(into_meta), sorted(into_meta))
    out("unreached whose replacement is an unreached hole",
        sum(i in ret and ret[i].get("replaced_by") in unr for i in unr))


def section_cqfin(t: Tree, out) -> None:
    dec = t.register("decisions")
    dead = {r["target"] for r in t.register("retirements")}
    base = t.text("docs/baseline.md")
    block = base.split("<!-- CQFIN:BEGIN -->")[1].split("<!-- CQFIN:END -->")[0]
    items = [l.split("|") for l in block.strip().split("\n")]
    num = lambda i: int(i[3:])
    results = []
    for it in items:
        n, name = it[0].split("=")[1], it[1]
        cq = f"CQ-fin-{n}"
        ds = [(e["origin"]["date"], num(e["id"]), e["id"], c["kind"], e["id"] in dead, e["origin"]["phase"])
              for e in dec for c in (e.get("cq_disposition") or []) if c["cq"] == cq]
        live = sorted(d for d in ds if not d[4])
        last = live[-1] if live else None
        results.append(last[3] if last else None)
        out(cq, name, "dispositions",
            [(d[2], d[3], d[5], "retired" if d[4] else "live") for d in sorted(ds)],
            "| latest live:", (last[2], last[3], last[5]) if last else None)
    out("items", len(items), "latest live disposition cleared:", results.count("cleared"),
        "hole:", results.count("hole"))


def section_chainends(t: Tree, out) -> None:
    D, R = t.register("deferred"), t.register("retirements")
    reg = {e["id"]: n for n in REGISTERS for e in t.register(n)}
    ret = {r["target"]: r for r in R}
    ids = [e["id"] for e in D]

    def end(i: str) -> str:
        while reg.get(ret[i].get("replaced_by")) == "deferred":
            i = ret[i]["replaced_by"]
        return reg.get(ret[i].get("replaced_by"), "none")

    out("deferred items", len(D), "with a retirement", sum(i in ret for i in ids),
        "not meta", sum(e["layer"] != "meta" for e in D))
    if all(i in ret for i in ids):
        out("chain ends", sorted(collections.Counter(end(i) for i in ids).items()))
    else:
        out("chain ends skipped: a deferred item has no retirement")


DECL = re.compile(r"/--(.*?)-/\s*(?:(?:--[^\n]*|@\[[^\]]*\])\s*)*"
                  r"(?:theorem|def|abbrev|structure|inductive)\s+([A-Za-z0-9_.]+)", re.S)
NOTEBOOK = re.compile(r"notebooks/t\d\d-[a-z0-9-]+/[^/]+\.ipynb")
ENTRIES = "**Entries of the data manifest.**"


def section_tested(t: Tree, out) -> None:
    names: set[str] = set()
    read_entries: set[str] = set()
    notebooks = sorted(p for p in t.paths() if NOTEBOOK.fullmatch(p))
    manifest = t.json("data/manifest.json")["entries"]
    ids = {e["id"] for e in manifest}
    for f in notebooks:
        cell = [x for x in t.json(f)["cells"] if x["cell_type"] == "markdown"][0]
        src = "".join(cell["source"])
        names |= {n.rstrip(".") for n in re.findall(r"CrisisFramework\.[A-Za-z0-9_.]+", src)}
        for line in src.split("\n"):
            if line.startswith(ENTRIES):
                read_entries |= {x for x in re.findall(r"`([^`]+)`", line) if x in ids}
    judged: set[str] = set()
    paragraphs = 0
    files = 0
    for p in t.paths():
        if not (p.startswith("CrisisFramework/") and p.endswith(".lean")):
            continue
        text = t.text(p)
        k = text.count(JUDGMENT)
        paragraphs += k
        files += k > 0
        for m in DECL.finditer(text):
            if JUDGMENT in m.group(1):
                judged.add(m.group(2).split(".")[-1])
    tested = sorted(n for n in names if n.split(".")[-1] in judged)
    out("judgment paragraphs", paragraphs, "files with one", files, "declarations with one", len(judged))
    out("notebook task directories", len({f.rsplit("/", 1)[0] for f in notebooks}))
    out("declarations named in first Markdown cells", len(names), "of which with a judgment paragraph",
        len(tested))
    out("paragraphs that no notebook tests", paragraphs - len(tested))
    out("manifest entries", len(manifest), "with redistribution false",
        sum(e.get("redistribution") is False for e in manifest),
        "read by the notebooks", len(read_entries))


def section_trailers(t: Tree, out) -> None:
    env = dict(os.environ, TZ="UTC")
    log = t.git("log", "--date=format-local:%Y-%m-%d",
                "--format=%ad%x09%(trailers:key=Co-Authored-By,valueonly,separator=%x3B)",
                t.commit, env=env)
    by: dict[str, list[str]] = collections.defaultdict(list)
    several = 0
    for line in log.split("\n"):
        if not line:
            continue
        day, _, trailers = line.partition("\t")
        found = [re.sub(r"\s*<[^>]*>$", "", x).strip() for x in trailers.split(";") if x.strip()]
        several += len(found) > 1
        by[found[0] if found else "(no co-author trailer)"].append(day)
    for name, days in sorted(by.items(), key=lambda kv: (min(kv[1]), kv[0])):
        out(f"{name}\t{len(days)}\t{min(days)}\t{max(days)}")
    every = [d for days in by.values() for d in days]
    out(f"(all commits)\t{len(every)}\t{min(every)}\t{max(every)}")
    out("commits with more than one co-author trailer", several)


SECTIONS = {
    "ledger": section_ledger,
    "reach": section_reach,
    "cqfin": section_cqfin,
    "chainends": section_chainends,
    "tested": section_tested,
    "trailers": section_trailers,
}


def run(section: str, root: Path, commit: str) -> list[str]:
    lines: list[str] = []
    out = lambda *a: lines.append(" ".join(str(x) for x in a))
    t = Tree(root, commit)
    names = list(SECTIONS) if section == "all" else [section]
    for n in names:
        if section == "all":
            out(f"== {n}")
        SECTIONS[n](t, out)
    return lines


# ── 음성 대조 ──────────────────────────────────────────────────────────────

def _fixture(root: Path) -> None:
    """임시 리포에 절마다 한 번씩 닿는 작은 입력을 세운다."""
    def w(path: str, body) -> None:
        p = root / path
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(body if isinstance(body, str) else json.dumps(body, ensure_ascii=False), encoding="utf-8")

    origin = lambda arc: {"arc": arc, "phase": f"{arc}-1", "date": "2026-01-01"}
    w("docs/decisions/decisions.json", {"decisions": [
        {"id": "CF-1", "origin": origin("a"), "cq_disposition": [{"cq": "CQ-fin-1", "kind": "cleared"}]},
        {"id": "CF-2", "origin": origin("a"), "cq_disposition": None}]})
    w("docs/decisions/deferred.json", {"deferred": [
        {"id": "CF-3", "layer": "definition", "origin": origin("a"), "reopen_when": {"kind": "artifact"},
         "related": ["CF-2"]},
        {"id": "CF-4", "layer": "meta", "origin": origin("a"), "reopen_when": None, "related": []},
        {"id": "CF-5", "layer": "accounting", "origin": origin("b"), "reopen_when": None, "related": []}]})
    w("docs/decisions/rejected.json", {"rejected": []})
    w("docs/decisions/retirements.json", {"retirements": [
        {"id": "CF-6", "target": "CF-3", "origin": origin("a"), "replaced_by": "CF-1"},
        {"id": "CF-7", "target": "CF-4", "origin": origin("b"), "replaced_by": None},
        {"id": "CF-8", "target": "CF-5", "origin": origin("b"), "replaced_by": "CF-3"}]})
    w("docs/arcs.json", {"arcs": [{"name": "a", "status": "closed", "holes": ["CF-3", "CF-4"],
                                   "phases": ["a-1"]}]})
    w("docs/baseline.md", "<!-- CQFIN:BEGIN -->\nCQFIN=1|First|x\n<!-- CQFIN:END -->\n")
    w("CrisisFramework/Definition/A.lean",
      "/-- 문서. CF-3 를 든다.\n\n보조 논증 판정: 대리 추정 -/\n-- DD:CF-9\ndef alpha : Nat := 0\n")
    w("papers/chapters/02-one.tex", "% assigned: CrisisFramework/Definition/A.lean\n\\chapter{One}\n")
    w("notebooks/t01-one/one.ipynb", {"cells": [{"cell_type": "markdown", "source": [
        "Tests `CrisisFramework.Definition.alpha`.\n", ENTRIES + " `m-1`, `m-x`.\n"]}]})
    w("data/manifest.json", {"entries": [{"id": "m-1", "redistribution": True},
                                         {"id": "m-2", "redistribution": False}]})


def _commit(root: Path, message: str) -> str:
    env = dict(os.environ, GIT_AUTHOR_DATE="2026-01-02T00:00:00Z", GIT_COMMITTER_DATE="2026-01-02T00:00:00Z")
    for args in (["add", "-A"], ["-c", "user.name=t", "-c", "user.email=t@example.invalid", "commit",
                                  "-q", "--allow-empty", "-m", message]):
        subprocess.run(["git", "-C", str(root), *args], check=True, capture_output=True, env=env)
    return subprocess.run(["git", "-C", str(root), "rev-parse", "HEAD"], check=True,
                          capture_output=True, text=True).stdout.strip()


def selftest() -> int:
    """절마다 입력을 하나 바꾸면 그 절의 출력이 바뀌고, 다른 커밋을 고르면 그 커밋의 트리를 읽는지를 잰다."""
    failures = []
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        subprocess.run(["git", "init", "-q", str(root)], check=True)
        _fixture(root)
        base = _commit(root, "base\n\nCo-Authored-By: Model A <noreply@example.invalid>")
        before = {n: run(n, root, base) for n in SECTIONS}

        def mutate(path: str, old: str, new: str) -> None:
            p = root / path
            s = p.read_text(encoding="utf-8")
            assert s.count(old) == 1, (path, old)
            p.write_text(s.replace(old, new), encoding="utf-8")

        mutate("docs/decisions/retirements.json", '"replaced_by": "CF-1"', '"replaced_by": null')
        mutate("papers/chapters/02-one.tex", "% assigned: CrisisFramework/Definition/A.lean\n", "")
        mutate("docs/decisions/decisions.json", '"kind": "cleared"', '"kind": "hole"')
        mutate("CrisisFramework/Definition/A.lean", "보조 논증 판정: 대리 추정", "판정 없음")
        changed = _commit(root, "changed")
        after = {n: run(n, root, changed) for n in SECTIONS}
        for n in SECTIONS:
            if before[n] == after[n]:
                failures.append(f"{n}: 입력을 바꾸어도 출력이 같다")
        if run("trailers", root, base) != before["trailers"]:
            failures.append("trailers: 앞 커밋을 골라도 그 커밋까지의 역사를 읽지 않는다")
        if not any("Model A\t1" in l for l in before["trailers"]):
            failures.append("trailers: 트레일러의 이름을 세지 않는다")
        if not any(l.startswith("(no co-author trailer)\t1") for l in after["trailers"]):
            failures.append("trailers: 트레일러가 없는 커밋을 세지 않는다")
        if run("cqfin", root, base) != before["cqfin"]:
            failures.append("cqfin: 앞 커밋을 골라도 그 커밋의 트리를 읽지 않는다")
    for f in failures:
        print("음성 대조 실패:", f)
    print(f"음성 대조: 절 {len(SECTIONS)} · 실패 {len(failures)}")
    return 1 if failures else 0


def main(argv: list[str]) -> int:
    if argv[:1] == ["selftest"]:
        return selftest()
    ap = argparse.ArgumentParser(description="Recompute the counts of the paper at one commit.")
    ap.add_argument("section", choices=[*SECTIONS, "all"])
    ap.add_argument("--root", type=Path, default=ROOT)
    ap.add_argument("--commit", default="HEAD")
    a = ap.parse_args(argv)
    for line in run(a.section, a.root, a.commit):
        print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
