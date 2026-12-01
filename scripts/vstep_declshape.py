"""선언의 꼴을 Lean 으로 읽어 A-3 과 C-3 과 L-13 과 L-12 를 재는 단계의 판정 모듈.

`scripts/verify.sh` 의 `step12-declshape` 단계가 이 모듈을 부른다. 단계는 `scripts/DeclShape.lean` 의
머리에 형식층 모듈 전량의 수입을 붙이고 말미에 이 모듈이 든 합성 선언과 보고 명령을 붙인 사본을 Lean 으로
돌리며, 그 메타프로그램이 낸 관계의 줄과 주석을 걷어낸 사본에서 훑은 선언 목록과 값 정본의 블록을 이
모듈이 판정한다.

**유니버스는 선언 목록이다.** 구조체 명령과 파생이 자동으로 세우는 보조 선언은 그 목록에 서지 않으므로
판정의 유니버스에서 빠진다. witness 와 족과 유도와 쓰는 자리를 찾는 쪽은 이 프로젝트의 상수 전량을 본다.
파생이 세운 `Inhabited` 인스턴스가 witness 로 서는 자리가 그 까닭이다.

**음성 대조는 이 단계가 실행마다 스스로 잰다.** 합성 선언은 `DeclShapeControl` 이름 공간에 서고 이 모듈이
그 이름마다 층과 기대를 든다. 위반을 든 합성 선언이 적발되지 않거나 위반이 아닌 합성 선언이 적발되면
그 단계가 실패한다. 가드를 뜻하지 않는 문면을 더한 합성 선언은 데이터 인자를 받는 정의와 무관한 판정
가능성 인스턴스와 정의역이 참거짓인 족과 그 구조를 받아 참거짓을 내는 정의이며, 그 문면이 적발을 줄이지
않는지를 같은 자리에서 잰다. 합성 선언은 리포의 Lean 파일에 서지 않으므로 재빌드를 부르지 않는다.

**L-13 의 놓임은 여섯 꼴의 고정점이다.** 족의 공역과 그 공역의 타입 인자에 서는 구조체가 놓이고, 놓인
구조체의 필드 타입을 따라 닿는 성분과, 필드 타입에 자연수를 든 구조체와, 어느 상수의 타입이 자연수나
이름이 `Time` 인 바인더에서 그 구조로 가는 함수를 드는 구조체와, 놓인 구조체를 필드로 품는 묶음과, 놓인
구조체를 데이터 인자로 받아 그 구조를 내는 정의가 선 구조체가 놓인다. 놓이지 않은 정의층 구조체는 값
정본의 `TIMELESS` 블록에 이름과 사유로 선언되어야 하고, 블록의 이름이 정의층 구조체가 아니거나 이미
놓였으면 그것도 적발한다. 블록의 선언은 L-13 의 요구가 드는 판정 조건이므로 면제가 아니다.

**L-12 의 차 연산은 보고만 한다.** 결론이 등식이고 한 변의 머리가 뺄셈인 회계층 정리를 내며, 그것이
순액으로 닫은 것인지는 페이즈를 닫는 리뷰가 읽는다.
"""
import os
import re

LEAN_SRC = "scripts/DeclShape.lean"
REPORT_CMD = "\n#eval DeclShape.main\n"
OUT_ENV = "DECLSHAPE_OUT"

TIMELESS_BEGIN = "<!-- TIMELESS:BEGIN -->"
TIMELESS_END = "<!-- TIMELESS:END -->"
TIMELESS_LINE = re.compile(r"^TIMELESS=([^|\s]+)\|(.+)$")

DEFINITION = "Definition"
GLOSSARY = "Glossary"
ACCOUNTING = ("Accounting", "Accounting/Rat")

# 놓임의 꼴과 그 차례. 보고에서 구조체마다 처음 놓인 꼴을 드는 차례이며 판정에는 쓰지 않는다.
MODES = ("fam", "comp", "nat", "use", "cont", "der")
MODE_KO = {"fam": "족의 공역", "comp": "성분", "nat": "자연수 필드", "use": "시점 함수",
           "cont": "묶음", "der": "유도"}

CONTROL_NS = "DeclShapeControl"

# 음성 대조의 합성 선언. 이름 공간 하나에 세우고 이 프로젝트의 선언을 가리키지 않으므로 실제 판정과
# 서로 닿지 않는다.
CONTROL_LEAN = """
namespace DeclShapeControl

structure NoWitness where
  flag : Bool

structure DataOnly where
  flag : Bool

def DataOnly.ofFlag (b : Bool) : DataOnly := ⟨b⟩

structure TypeParamWitness (α : Type) where
  pick : α → Bool

def TypeParamWitness.trivial {α : Type} : TypeParamWitness α := ⟨fun _ => true⟩

structure InhabitedWitness where
  flag : Bool

instance : Inhabited InhabitedWitness := ⟨⟨true⟩⟩

structure GlossaryScoped where
  flag : Bool

def UndecidablePred (f : Nat → Bool) : Prop := ∀ n, f n = true

instance unrelatedDecidable : Decidable ((1 : Nat) = 1) := inferInstance

inductive EvenPred : Nat → Prop
  | zero : EvenPred 0
  | step (n : Nat) : EvenPred n → EvenPred (n + 2)

def DecidedPred (b : Bool) : Prop := b = true

instance (b : Bool) : Decidable (DecidedPred b) := inferInstanceAs (Decidable (b = true))

abbrev ReducibleDecidedPred (b : Bool) : Prop := b = true

structure Unplaced where
  flag : Bool

def Unplaced.trivial : Unplaced := ⟨true⟩

def Unplaced.read (u : Unplaced) : Bool := u.flag

structure BoolIndexed where
  flag : Bool

def BoolIndexed.trivial : BoolIndexed := ⟨true⟩

abbrev BoolIndexedFamily := Bool → BoolIndexed

structure Placed where
  flag : Bool

def Placed.trivial : Placed := ⟨true⟩

abbrev PlacedFamily := Nat → Placed

structure Component where
  flag : Bool

def Component.trivial : Component := ⟨true⟩

structure Holder where
  part : Component

def Holder.trivial : Holder := ⟨Component.trivial⟩

abbrev HolderFamily := Nat → Holder

structure Stamped where
  stamp : Nat

def Stamped.trivial : Stamped := ⟨0⟩

structure UseSited where
  flag : Bool

def UseSited.trivial : UseSited := ⟨true⟩

def readUseSited (Time : Type) (s : Time → UseSited) (t : Time) : Bool := (s t).flag

structure Container where
  inner : Placed

def Container.trivial : Container := ⟨Placed.trivial⟩

structure Derived where
  flag : Bool

def Derived.trivial : Derived := ⟨true⟩

def Derived.ofPlaced (p : Placed) : Derived := ⟨p.flag⟩

structure DeclaredTimeless where
  flag : Bool

def DeclaredTimeless.trivial : DeclaredTimeless := ⟨true⟩

structure StaleDeclared where
  flag : Bool

def StaleDeclared.trivial : StaleDeclared := ⟨true⟩

abbrev StaleDeclaredFamily := Nat → StaleDeclared

structure ObservationUnplaced where
  flag : Bool

def ObservationUnplaced.trivial : ObservationUnplaced := ⟨true⟩

theorem subClosed (a b : Int) : a - b = a + -b := Int.sub_eq_add_neg

theorem subNested (a b : Int) : (a - b) * 0 = 0 := Int.mul_zero _

theorem subOtherLayer (a b : Int) : a - b = a + -b := Int.sub_eq_add_neg

end DeclShapeControl
"""


def _c(name: str) -> str:
    return f"{CONTROL_NS}.{name}"


# 합성 선언의 층. 판정의 유니버스가 선언 목록의 층을 쓰듯이 합성 선언은 이 표의 층을 쓴다.
CONTROL_LAYER = {_c(n): DEFINITION for n in (
    "UndecidablePred", "EvenPred", "DecidedPred", "ReducibleDecidedPred",
    "Unplaced", "BoolIndexed", "Placed", "Component", "Holder", "Stamped", "UseSited",
    "Container", "Derived", "DeclaredTimeless", "StaleDeclared", "subOtherLayer")}
# witness 의 합성 구조체는 관측층으로 매긴다. 정의층으로 매기면 시점에 놓이지 않은 구조체로 L-13 에도
# 걸려 두 축의 기대가 섞인다.
for _n in ("NoWitness", "DataOnly", "TypeParamWitness", "InhabitedWitness"):
    CONTROL_LAYER[_c(_n)] = "Observation"
CONTROL_LAYER[_c("GlossaryScoped")] = GLOSSARY
CONTROL_LAYER[_c("ObservationUnplaced")] = "Observation"
CONTROL_LAYER[_c("subClosed")] = "Accounting"
CONTROL_LAYER[_c("subNested")] = "Accounting"

# 합성 선언에 대한 선언의 블록. 실재하지 않는 이름 하나와 이미 놓인 구조체 하나를 함께 든다.
CONTROL_TIMELESS = {
    _c("DeclaredTimeless"): "합성 선언",
    _c("StaleDeclared"): "합성 선언",
    _c("Ghost"): "합성 선언",
}

# 축마다 적발되어야 하는 합성 이름. 그 밖의 합성 선언은 적발되지 않아야 한다.
CONTROL_EXPECT = {
    "A-3": {_c("NoWitness"), _c("DataOnly")},
    "C-3": {_c("UndecidablePred"), _c("EvenPred")},
    "L-13 놓이지 않음": {_c("Unplaced"), _c("BoolIndexed")},
    "L-13 이미 놓임": {_c("StaleDeclared")},
    "L-13 실재하지 않음": {_c("Ghost")},
    "L-12": {_c("subClosed")},
}


def compose(root: str, files: list[str]) -> str:
    """수입과 메타프로그램과 합성 선언과 보고 명령을 이은 사본의 문면."""
    imports = "".join("import %s\n" % f[:-len(".lean")].replace("/", ".") for f in files)
    body = open(os.path.join(root, LEAN_SRC), encoding="utf-8").read()
    assert body.count("\nimport Lean\n") == 1, "메타프로그램의 수입 줄이 하나가 아니다"
    return imports + body + "\n" + CONTROL_LEAN + REPORT_CMD


def read_timeless(path: str) -> tuple[dict[str, str] | None, list[str]]:
    """값 정본의 `TIMELESS` 블록. 블록이 없으면 None 과 그 사유를 낸다."""
    text = open(path, encoding="utf-8").read()
    i, j = text.find(TIMELESS_BEGIN), text.find(TIMELESS_END)
    if i < 0 or j < 0 or j < i:
        return None, [f"{os.path.basename(path)} 에 TIMELESS 블록이 없다"]
    rows: dict[str, str] = {}
    errs: list[str] = []
    for ln in text[i + len(TIMELESS_BEGIN):j].splitlines():
        ln = ln.strip()
        if not ln:
            continue
        m = TIMELESS_LINE.match(ln)
        if m is None:
            errs.append(f"TIMELESS 블록의 꼴이 다른 줄: {ln}")
            continue
        name, reason = m.group(1), m.group(2).strip()
        if name in rows:
            errs.append(f"TIMELESS 블록이 같은 이름을 두 번 든다: {name}")
        rows[name] = reason
    return rows, errs


def parse(lines: list[str]) -> dict:
    """메타프로그램의 보고를 관계로 읽는다. 꼴이 다른 줄과 말미의 계수가 어긋나면 터뜨린다."""
    rel = {"STRUCT": {}, "WIT": [], "PRED": {}, "FAM": [], "USE": [], "DER": [], "SUBEQ": []}
    end = None
    body = [ln for ln in lines if ln != ""]
    for k, ln in enumerate(body):
        f = ln.split("\t")
        tag = f[0]
        if tag == "STRUCT" and len(f) == 5:
            rel["STRUCT"][f[1]] = ({x for x in f[3].split(",") if x}, f[4] == "true")
        elif tag == "WIT" and len(f) == 4:
            rel["WIT"].append((f[1], f[2], f[3]))
        elif tag == "PRED" and len(f) == 4:
            rel["PRED"][f[1]] = f[3] == "true"
        elif tag == "FAM" and len(f) == 3:
            rel["FAM"].append((f[1], {x for x in f[2].split(",") if x}))
        elif tag == "USE" and len(f) == 3:
            rel["USE"].append((f[1], f[2]))
        elif tag == "DER" and len(f) == 4:
            rel["DER"].append((f[1], f[2], {x for x in f[3].split(",") if x}))
        elif tag == "SUBEQ" and len(f) == 4:
            rel["SUBEQ"].append((f[1], f[2] == "true", f[3] == "true"))
        elif tag == "END" and len(f) == 2:
            assert k == len(body) - 1, "END 줄 뒤에 줄이 있다"
            end = int(f[1])
        else:
            raise AssertionError(f"보고의 꼴이 다른 줄: {ln!r}")
    assert end is not None, "보고에 END 줄이 없다"
    assert end == len(body) - 1, f"END 가 든 줄의 수 {end} 와 앞선 줄의 수 {len(body) - 1} 가 다르다"
    return rel


def placement(rel: dict) -> dict[str, str]:
    """구조체마다 처음 놓인 꼴. 여섯 꼴을 차례로 되풀이해 고정점에서 닫는다."""
    structs = rel["STRUCT"]
    mode: dict[str, str] = {}

    def add(names, m) -> bool:
        grew = False
        for s in names:
            if s not in mode:
                mode[s] = m
                grew = True
        return grew

    fam = set()
    for _, refs in rel["FAM"]:
        fam |= refs
    add(sorted(fam), "fam")
    nat = sorted(s for s, (_, n) in structs.items() if n)
    use = sorted({h for _, h in rel["USE"]})
    while True:
        grew = False
        # 성분: 놓인 구조체의 필드 타입을 따라 닿는 구조체
        stack = list(mode)
        while stack:
            x = stack.pop()
            for y in sorted(structs.get(x, (set(), False))[0]):
                if y not in mode:
                    mode[y] = "comp"
                    stack.append(y)
                    grew = True
        grew |= add(nat, "nat")
        grew |= add(use, "use")
        grew |= add(sorted(s for s, (refs, _) in structs.items() if refs & set(mode)), "cont")
        grew |= add(sorted(h for _, h, refs in rel["DER"] if refs & set(mode)), "der")
        if not grew:
            return mode


def verdicts(rel: dict, layer_of: dict[str, str], timeless: dict[str, str], mode: dict[str, str]) -> dict:
    """한 유니버스의 판정. 실제 선언과 합성 선언에 따로 부른다."""
    structs = rel["STRUCT"]
    wit: dict[str, list[tuple[str, str]]] = {}
    for c, s, how in rel["WIT"]:
        wit.setdefault(s, []).append((c, how))
    a3 = sorted(s for s in structs if s in layer_of and layer_of[s] != GLOSSARY)
    a3_missing = [s for s in a3 if not wit.get(s)]
    a3_forms = {"term": 0, "inhabited": 0, "nonempty": 0}
    for s in a3:
        for how in {h for _, h in wit.get(s, [])}:
            a3_forms[how] += 1
    # 층을 가리지 않는다. 판정 술어가 아닌 명제를 내는 정의가 서면 그 회차가 이름을 가진 면제를 세운다.
    c3 = sorted(p for p in rel["PRED"] if p in layer_of)
    c3_missing = [p for p in c3 if not rel["PRED"][p]]
    l13 = sorted(s for s in structs if layer_of.get(s) == DEFINITION)
    l13_set = set(l13)
    unplaced = [s for s in l13 if s not in mode and s not in timeless]
    stale = [s for s in sorted(timeless) if s in l13_set and s in mode]
    ghost = [s for s in sorted(timeless) if s not in l13_set]
    by_mode = {m: sum(1 for s in l13 if mode.get(s) == m) for m in MODES}
    declared = [s for s in l13 if s not in mode and s in timeless]
    l12 = sorted(n for n, ls, rs in rel["SUBEQ"] if layer_of.get(n) in ACCOUNTING and (ls or rs))
    return {"a3": a3, "a3_missing": a3_missing, "a3_forms": a3_forms,
            "c3": c3, "c3_missing": c3_missing,
            "l13": l13, "unplaced": unplaced, "stale": stale, "ghost": ghost,
            "by_mode": by_mode, "declared": declared, "l12": l12}


def control_mismatch(v: dict) -> list[str]:
    """합성 선언의 판정이 기대와 어긋난 자리. 축마다 양방향으로 맞댄다."""
    got = {
        "A-3": set(v["a3_missing"]),
        "C-3": set(v["c3_missing"]),
        "L-13 놓이지 않음": set(v["unplaced"]),
        "L-13 이미 놓임": set(v["stale"]),
        "L-13 실재하지 않음": set(v["ghost"]),
        "L-12": set(v["l12"]),
    }
    out = []
    for axis, want in CONTROL_EXPECT.items():
        for n in sorted(want - got[axis]):
            out.append(f"{axis}: 적발되어야 할 합성 선언 {n} 가 적발되지 않았다")
        for n in sorted(got[axis] - want):
            out.append(f"{axis}: 적발되지 않아야 할 합성 선언 {n} 가 적발되었다")
    return out


def run(lines: list[str], decls: dict[str, str], timeless: dict[str, str] | None,
        timeless_errs: list[str]) -> list[tuple[str, str]]:
    """판정 행. 갈래는 ok 와 bad 와 rep 와 item 이다."""
    out: list[tuple[str, str]] = []
    rel = parse(lines)
    mode = placement(rel)

    # 합성 선언이 실제 선언 목록에 겹치면 두 판정이 섞이므로 먼저 단언한다.
    assert not any(n.startswith(CONTROL_NS + ".") for n in decls), "선언 목록에 합성 선언의 이름이 있다"
    missing_controls = sorted(n for n in CONTROL_LAYER
                              if n not in rel["STRUCT"] and n not in rel["PRED"]
                              and n not in {s for s, _, _ in rel["SUBEQ"]})
    for n in missing_controls:
        out.append(("bad", f"음성 대조의 합성 선언 {n} 가 보고에 서지 않았다"))
    cv = verdicts(rel, CONTROL_LAYER, CONTROL_TIMELESS, mode)
    mism = control_mismatch(cv)
    for m in mism:
        out.append(("bad", "음성 대조가 어긋났다 — " + m))
    if not mism and not missing_controls:
        out.append(("ok", f"음성 대조 합성 선언 {len(CONTROL_LAYER)} 의 기대가 전부 섰다 ("
                    + " · ".join(f"{a} {len(w)}" for a, w in CONTROL_EXPECT.items()) + ")"))

    if timeless is None:
        for e in timeless_errs:
            out.append(("bad", e))
        timeless = {}
    else:
        for e in timeless_errs:
            out.append(("bad", e))
    v = verdicts(rel, decls, timeless, mode)

    for s in v["a3_missing"]:
        out.append(("bad", f"A-3 witness 가 없는 구조체: {s}"))
    if not v["a3_missing"]:
        f = v["a3_forms"]
        out.append(("ok", f"A-3 용어집 밖 구조체 {len(v['a3'])} 마다 witness 가 선다"
                    f" (결과의 머리로 드는 상수가 선 구조체 {f['term']} · Inhabited {f['inhabited']}"
                    f" · Nonempty {f['nonempty']})"))

    for p in v["c3_missing"]:
        out.append(("bad", f"C-3 Decidable 인스턴스가 합성되지 않는 판정 술어: {p}"))
    if not v["c3"]:
        out.append(("rep", "C-3 판정 술어 0 — 명제를 내는 정의와 명제 위의 귀납 타입이 선언 목록에 없다"))
    elif not v["c3_missing"]:
        out.append(("ok", f"C-3 판정 술어 {len(v['c3'])} 마다 Decidable 인스턴스가 합성된다"))

    for s in v["unplaced"]:
        out.append(("bad", f"L-13 시점에 놓이지 않고 TIMELESS 블록에 선언되지도 않은 정의층 구조체: {s}"))
    for s in v["stale"]:
        out.append(("bad", f"L-13 TIMELESS 블록이 든 구조체가 이미 시점에 놓였다: {s} ({MODE_KO[mode[s]]})"))
    for s in v["ghost"]:
        out.append(("bad", f"L-13 TIMELESS 블록이 든 이름이 선언 목록의 정의층 구조체가 아니다: {s}"))
    if not (v["unplaced"] or v["stale"] or v["ghost"]):
        bm = v["by_mode"]
        out.append(("ok", f"L-13 정의층 구조체 {len(v['l13'])} 가 시점에 놓이거나 선언되었다 ("
                    + " · ".join(f"{MODE_KO[m]} {bm[m]}" for m in MODES)
                    + f" · 선언 {len(v['declared'])})"))
    out.append(("rep", f"L-13 시점에 따라 변하지 않는다고 선언한 정의층 구조체 {len(v['declared'])}"))
    for s in v["declared"]:
        out.append(("item", f"{s} — {timeless.get(s, '')}"))

    out.append(("rep", f"L-12 결론이 등식이고 한 변의 머리가 뺄셈인 회계층 정리 {len(v['l12'])}."
                " 실패시키지 않는다. 순액으로 닫았는지는 페이즈를 닫는 리뷰가 읽는다"))
    for n in v["l12"]:
        out.append(("item", n))
    return out
