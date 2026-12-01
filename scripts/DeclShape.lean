/-
검증 스크립트의 `step12-declshape` 단계가 쓰는 메타프로그램이다. 그 단계가 이 파일의 머리에 형식층 모듈
전량의 수입을 붙이고 말미에 음성 대조의 합성 선언과 보고 명령을 붙인 사본을 임시 디렉터리에 세워 `lean`
으로 돌린다. 이 파일 자신은 `Lean` 만 수입하므로 그대로 돌리면 정의만 서고 아무것도 재지 않는다.

이 파일은 판정하지 않고 관계만 낸다. 판정은 그 단계의 파이썬 쪽이 이 관계와 주석을 걷어낸 사본에서 훑은
선언 목록과 값 정본의 블록에서 낸다. 관계를 낸 쪽과 판정한 쪽을 가르는 까닭은 음성 대조의 합성 선언이
같은 판정을 지나야 그 대조가 판정의 꼴을 재기 때문이다.

이 프로젝트의 상수는 이름 머리가 `CrisisFramework` 인 모듈에 선 것과 수입되지 않고 사본 자신에 선
것이며, 뒤의 것은 음성 대조가 더하는 합성 선언을 받는 자리다. 이 메타프로그램 자신의 이름 공간은 뺀다.
내부 성분을 든 이름과 매크로 범위를 든 이름도 뺀다.

보고는 환경 변수 `DECLSHAPE_OUT` 이 가리키는 파일에 줄 단위로 쓴다. 줄의 꼴은 여덟이다.

  STRUCT<탭><구조체><탭><모듈><탭><필드 타입이 쓰는 이 프로젝트의 구조체를 쉼표로 이은 것><탭><자연수 필드 유무>
  WIT<탭><상수><탭><구조체><탭><꼴>
  PRED<탭><상수><탭><모듈><탭><판정 가능성 인스턴스의 합성 여부>
  FAM<탭><정의><탭><공역이 쓰는 이 프로젝트의 구조체를 쉼표로 이은 것>
  USE<탭><상수><탭><구조체>
  DER<탭><정의><탭><결과의 구조체><탭><데이터 인자가 쓰는 이 프로젝트의 구조체를 쉼표로 이은 것>
  SUBEQ<탭><결론이 등식인 정리><탭><좌변의 머리가 뺄셈인가><탭><우변의 머리가 뺄셈인가>
  END<탭><앞선 줄의 수>

WIT 는 바인더가 타입 매개변수와 인스턴스 바인더뿐인 상수가 그 구조를 결과의 머리로 들거나 그 구조의
`Inhabited` 나 `Nonempty` 를 결과로 드는 자리이고, 꼴은 앞이 `term` 이고 뒤가 `inhabited` 와
`nonempty` 다. PRED 는 바인더를 펼친 결론이 명제의 종류인 정의와 귀납 타입이며 정리는 들지 않는다.
FAM 은 값의 몸이 람다를 벗긴 뒤 자연수를 정의역으로 드는 함수 타입인 정의다. USE 는 상수의 타입 안에서
정의역이 자연수이거나 이름이 `Time` 인 바인더인 함수 타입을 찾아 그 공역의 결과 머리가 구조체인 자리다.
-/
import Lean
open Lean Meta

namespace DeclShape

/-- 이 프로젝트의 상수인가. 수입되지 않은 상수는 사본 자신에 선 것이다. -/
def isProject (env : Environment) (n : Name) : Bool :=
  match env.getModuleIdxFor? n with
  | some idx =>
    match env.header.moduleNames[idx.toNat]? with
    | some m => m.getRoot == `CrisisFramework
    | none => false
  | none => env.contains n

/-- 상수가 선 모듈의 이름. 사본 자신에 선 것은 그 사실을 든다. -/
def moduleOf (env : Environment) (n : Name) : String :=
  match env.getModuleIdxFor? n with
  | some idx => (env.header.moduleNames[idx.toNat]?.map toString).getD "?"
  | none => "<사본>"

/-- 판정의 유니버스에 드는 이름인가. 이 메타프로그램의 이름 공간과 보조 이름을 뺀다. -/
def keep (env : Environment) (n : Name) : Bool :=
  isProject env n && !n.isInternal && !n.hasMacroScopes && !(`DeclShape).isPrefixOf n

/-- 이 프로젝트의 구조체인가. -/
def isProjectStructure (env : Environment) (n : Name) : Bool :=
  isProject env n && isStructure env n

/-- 식이 쓰는 이 프로젝트의 구조체. 이름 순으로 낸다. -/
def structsIn (env : Environment) (e : Expr) : Array Name :=
  (e.getUsedConstants.filter (isProjectStructure env)).qsort (fun a b => a.toString < b.toString)

/-- 람다를 벗긴 몸. -/
partial def stripLam : Expr → Expr
  | .lam _ _ b _ => stripLam b
  | .mdata _ e => stripLam e
  | e => e

/-- 전칭의 바인더를 벗긴 결론의 머리 상수. -/
partial def resultHead : Expr → Option Name
  | .forallE _ _ b _ => resultHead b
  | .mdata _ e => resultHead e
  | e => e.getAppFn.constName?

/-- 타입 안에서 정의역이 자연수이거나 이름이 `Time` 인 바인더인 함수 타입의 결과 머리를 모은다.
바인더의 이름을 바깥에서 안쪽의 차례로 들고 다녀 묶인 변수가 어느 바인더를 가리키는지를 읽는다. -/
partial def timeArrows (names : Array Name) (e : Expr) (acc : Array Name) : Array Name :=
  match e with
  | .forallE n d b _ =>
    let isTime : Bool :=
      match d with
      | .const c _ => c == ``Nat
      | .bvar i => decide (i < names.size) && names[names.size - 1 - i]! == `Time
      | _ => false
    let acc := if isTime then
        match resultHead b with
        | some h => acc.push h
        | none => acc
      else acc
    timeArrows (names.push n) b (timeArrows names d acc)
  | .lam n d b _ => timeArrows (names.push n) b (timeArrows names d acc)
  | .letE n t v b _ => timeArrows (names.push n) b (timeArrows names v (timeArrows names t acc))
  | .app f a => timeArrows names a (timeArrows names f acc)
  | .mdata _ x => timeArrows names x acc
  | .proj _ _ x => timeArrows names x acc
  | _ => acc

def join (xs : Array Name) : String := ",".intercalate (xs.toList.map toString)

def flag (b : Bool) : String := if b then "true" else "false"

/-- 구조체 한 줄. 필드 타입은 생성자의 타입에서 매개변수 뒤의 바인더로 읽고, 축약을 편 꼴과 편 꼴을 함께
본다. 축약 족을 필드로 든 구조체가 그 족의 공역과 자연수를 함께 쓰는 것을 놓치지 않으려는 것이다. -/
def structRow (env : Environment) (n : Name) : MetaM String := do
  let ctor := getStructureCtor env n
  let cinfo ← getConstInfo ctor.name
  forallTelescope cinfo.type fun xs _ => do
    let mut refs : Array Name := #[]
    let mut nat := false
    for i in [ctor.numParams:xs.size] do
      let t ← inferType xs[i]!
      let tr ← whnfR t
      for c in structsIn env t ++ structsIn env tr do
        if !refs.contains c then refs := refs.push c
      if t.getUsedConstants.contains ``Nat || tr.getUsedConstants.contains ``Nat then nat := true
    let sorted := refs.qsort (fun a b => a.toString < b.toString)
    return s!"STRUCT\t{n}\t{moduleOf env n}\t{join sorted}\t{flag nat}"

/-- witness 의 줄. 바인더가 타입 매개변수와 인스턴스 바인더뿐인 상수가 결과로 드는 구조체를 낸다. -/
def witnessRow (env : Environment) (n : Name) (ci : ConstantInfo) : MetaM (Option String) := do
  forallTelescopeReducing ci.type fun xs body => do
    for x in xs do
      let ld ← x.fvarId!.getDecl
      if ld.binderInfo.isInstImplicit then continue
      if !(← whnf (← inferType x)).isSort then return none
    let body ← whnfR body
    match body.getAppFn.constName? with
    | some h =>
      if isProjectStructure env h then
        return some s!"WIT\t{n}\t{h}\tterm"
      else if h == ``Inhabited || h == ``Nonempty then
        match body.appArg!.getAppFn.constName? with
        | some s =>
          if isProjectStructure env s then
            let how := if h == ``Inhabited then "inhabited" else "nonempty"
            return some s!"WIT\t{n}\t{s}\t{how}"
          else return none
        | none => return none
      else return none
    | none => return none

/-- 판정 술어의 줄. 결론이 명제의 종류인 정의와 귀납 타입에서 바인더를 펼친 자리에 판정 가능성
인스턴스가 합성되는지를 낸다. 합성이 예외를 내면 합성되지 않은 것으로 받는다. -/
def predRow (env : Environment) (n : Name) (ci : ConstantInfo) : MetaM (Option String) := do
  forallTelescopeReducing ci.type fun xs body => do
    if !(← whnf body).isProp then return none
    let app := mkAppN (mkConst n (ci.levelParams.map mkLevelParam)) xs
    let ok ← try
        pure (← synthInstance? (mkApp (mkConst ``Decidable) app)).isSome
      catch _ => pure false
    return some s!"PRED\t{n}\t{moduleOf env n}\t{flag ok}"

/-- 족의 줄. 값의 몸이 자연수를 정의역으로 드는 함수 타입인 정의의 공역이 쓰는 구조체를 낸다. -/
def famRow (env : Environment) (n : Name) (v : DefinitionVal) : MetaM (Option String) := do
  match stripLam v.value with
  | .forallE _ d c _ =>
    if d.isConstOf ``Nat then
      let cr ← whnfR c
      let mut refs : Array Name := #[]
      for x in structsIn env c ++ structsIn env cr do
        if !refs.contains x then refs := refs.push x
      return some s!"FAM\t{n}\t{join (refs.qsort (fun a b => a.toString < b.toString))}"
    else return none
  | _ => return none

/-- 유도의 줄. 결과의 머리가 구조체인 정의가 데이터 인자로 받는 구조체를 낸다. -/
def derRow (env : Environment) (n : Name) (ci : ConstantInfo) : MetaM (Option String) := do
  forallTelescopeReducing ci.type fun xs body => do
    let some h := (← whnfR body).getAppFn.constName? | return none
    if !isProjectStructure env h then return none
    let mut refs : Array Name := #[]
    for x in xs do
      let ld ← x.fvarId!.getDecl
      if ld.binderInfo.isInstImplicit then continue
      let t ← inferType x
      if (← whnf t).isSort then continue
      let tr ← whnfR t
      for c in structsIn env t ++ structsIn env tr do
        if !refs.contains c then refs := refs.push c
    if refs.isEmpty then return none
    return some s!"DER\t{n}\t{h}\t{join (refs.qsort (fun a b => a.toString < b.toString))}"

/-- 등식의 줄. 정리의 결론이 등식이면 두 변의 머리가 뺄셈인지를 함께 낸다. 뺄셈이 없는 등식도 내는
까닭은 음성 대조의 합성 정리가 보고에 섰는지를 그 줄로 재기 때문이다. -/
def subRow (n : Name) (ci : ConstantInfo) : MetaM (Option String) := do
  forallTelescope ci.type fun _ body => do
    let body ← instantiateMVars body
    match body.eq? with
    | some (_, l, r) =>
      let ls := l.isAppOf ``HSub.hSub
      let rs := r.isAppOf ``HSub.hSub
      return some s!"SUBEQ\t{n}\t{flag ls}\t{flag rs}"
    | none => return none

def main : MetaM Unit := do
  let env ← getEnv
  let some path ← IO.getEnv "DECLSHAPE_OUT" | throwError "DECLSHAPE_OUT 가 없다"
  let names := (env.constants.fold (init := #[]) fun acc n ci =>
    if keep env n then acc.push (n, ci) else acc).qsort (fun a b => a.1.toString < b.1.toString)
  let mut out : Array String := #[]
  for (n, ci) in names do
    if isStructure env n then
      out := out.push (← structRow env n)
    match ci with
    | .thmInfo _ =>
      if let some s ← subRow n ci then out := out.push s
    | .defnInfo v =>
      if let some s ← witnessRow env n ci then out := out.push s
      if let some s ← predRow env n ci then out := out.push s
      if let some s ← famRow env n v then out := out.push s
      if let some s ← derRow env n ci then out := out.push s
    | .opaqueInfo _ =>
      if let some s ← witnessRow env n ci then out := out.push s
      if let some s ← predRow env n ci then out := out.push s
    | .inductInfo _ =>
      if let some s ← predRow env n ci then out := out.push s
    | _ => pure ()
    for h in timeArrows #[] ci.type #[] do
      if isProjectStructure env h then out := out.push s!"USE\t{n}\t{h}"
  out := out.push s!"END\t{out.size}"
  IO.FS.writeFile path ("\n".intercalate out.toList ++ "\n")

end DeclShape
