/-
회계층 — 상태마다의 담보 제약과 담보 가치와 남긴 여유

규율: L-4(`ℝ` 금지), L-15(회계층은 `ℤ`), L-12(통화 간 환산 금지), L-9(import 방향은 단방향),
      A-1(`axiom` 금지), C-1·C-2(`noncomputable` 과 `Classical` 금지), C-3(판정 술어의 `Decidable`),
      C-9(전면 `simp` 금지), A-6(기준선 차분), D-1·D-2(docstring 3항목), D-3(배제 사례는 실제 문면),
      T-2(반증 조건), T-3(기여 분류), T-4·T-5(가정의 명시와 그 배제 사례), T-6(존재 형태).

**이 파일이 세우는 것은 정의층의 상태 갈래 위에서 상태마다 약속한 상환과 담보 가치와 남긴 여유와 담보 제약의 판정이다.**
담보 제약 아래의 조달과 위험 관리를 세운 원 모형이 다음 시점의 상태마다 그 상태에서 약속한 상환이 그 상태의 담보 가치를 넘지
않는다는 제약을 세우고, 부채수용력과 재무 여유를 상태마다 정의한다(E-134 §2-1 · E-134 §2-2). 같은 층의 담보 여력 금액과 지속의
유동성 판정은 실현된 금액을 받으므로, 이 파일이 그 값들을 상태마다 든다.

**상태의 색인은 정의층의 상태 갈래가 든다.** 실현된 경로 위의 한 시점에 설 수 있었던 상태들과 그 가운데 실현된 상태를 그 갈래가
들고, 이 파일의 값은 상태 하나를 받아 그 상태에서 선다. 실현되지 않은 상태 아래로 다시 갈라지는 갈래는 들지 않는다.

**기재값과 판독을 상태마다 받고 그 값을 결정하지 않는다.** 상태마다의 확률과 가격의 결정은 동학층의 몫이며(E-134 §4-1), 이 층은
상태마다의 기재값 사상과 상태마다의 판독을 받아 쓴다. 같은 층의 부채수용력 파일이 기재값을 인자로 받는 관례와 같다.

**남긴 여유를 지속의 유동성 판정에 잇는다.** 원 모형에서 남긴 부채수용력과 대출 약정이 함께 그 상태의 순자산을 아끼는 꼴이므로
(E-134 §9-3), 실현된 상태의 여유가 지속의 유동성 판정이 받는 충격 시점의 차입 여력의 자리에 선다.

**수 체계: `ℤ`.** 금액과 몫이 둘 다 정수이며 같은 층의 담보 여력 금액과 같은 꼴로 몫과 기재값의 곱을 더하므로 나눗셈이 들어가지
않는다(L-15).

**통화마다 선다.** 약속과 담보 가치가 한 통화의 것이며 환산하지 않는다(L-12).

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import CrisisFramework.Accounting.ContinuationLiquidity
import CrisisFramework.Definition.StateBranch

open Finset
open CrisisFramework.Definition

namespace CrisisFramework.Accounting

/--
한 상태에서 그 주체가 그 통화로 약속한 상환.

**대응 비형식 개념:** 한 시점에 설 수 있었던 상태 하나에서 그 주체가 의무를 지는 청구권 가운데 그 상태의 판독으로 발동한 것의
금액을 그 통화로 모은 것. 원 모형의 담보 제약이 다음 시점의 상태마다 그 상태에서 약속한 상환을 그 상태의 담보 가치에 맞대므로
(E-134 §2-1), 발동하지 않은 청구권은 그 상태의 약속에 들지 않는다. 청구권마다의 약속은 정의층의 상태마다 읽는 약속이 발동과
금액의 쌍으로 내고, 이 합이 그 쌍을 그 주체와 그 통화로 모은다.

**이 정의가 배제하는 사례:**
그 주체가 받은 대출 약정. 원 모형이 대출 약정을 다음 시점의 한 상태에서 정한 크기의 대출을 주기로 하는 구속력 있는 약속으로
두므로(Rampini · Viswanathan 2010), 그 약정에서 의무를 지는 쪽은 대여자이고 그 주체는 받을 쪽이다. 이 합은 그 주체가 의무를 지는
청구권만 모으므로 그 약정이 그 상태에서 내줄 대출을 그 주체의 약속에 세지 않는다.
조달처: E-134 §9-1 「대출 약정을 다음 시점의 한 상태에서 정한 크기의 대출을 주기로 하는 구속력 있는 약속으로 두고」

**기각한 대체 정의:**
발동을 거르지 않고 그 주체의 청구권 금액 전량을 모으는 안. 같은 층의 부채 총계가 그 꼴인데, 원 모형의 상태 조건부 부채는 상태마다
다른 상환을 약속하므로 거르지 않으면 어느 상태에서만 갚기로 한 청구권이 다른 상태의 약속에도 선다. 유효기일이 그 시점인
청구권만 모으는 안도 기각했다. 원 모형이 장기 계약을 한 기간 부채의 연쇄로 집행되므로 무관하다고 적어(E-134 §2-1) 상태마다의
제약이 만기를 가르지 않으며, 거르면 같은 층의 부채 총계와 유니버스가 갈린다. 판독을 직접 받아 발동과 금액을 이 자리에서 다시
읽는 안도 기각했다. 정의층의 상태마다 읽는 약속이 그 자리를 이미 세웠으므로 다시 읽으면 두 자리가 갈릴 수 있다.

**통화마다 선다.** 표시 통화가 그 통화인 청구권만 모으므로 L-12 가 막는 환산이 합 안에 들지 않는다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.** 시점이 그 자리에 선다.

**수 체계를 받지 않는다.** 청구권 집합과 연산의 해석에 `ℤ` 를 넣으며 회계층의 기본 수 체계다.
-/
-- DD:CF-5387
def statePromisedRepayment {Idx Party Obs Ext Lvl Currency S : Type}
    [DecidableEq Party] [DecidableEq Currency]
    (ops : Ops ℤ Lvl) (R : StateReadingFamily S ℤ Obs Ext Lvl)
    (C : ClaimSet Idx Party ℤ Obs Ext Lvl Currency)
    (p : Party) (c : Currency) (t : ℕ) (s : S) : ℤ :=
  ∑ i ∈ C.index,
    (if (C.assign i).obligor = p ∧ (C.assign i).currency = c
          ∧ ((C.assign i).promiseIn ops R t s).1 = true
     then ((C.assign i).promiseIn ops R t s).2 else 0)

/--
한 상태의 담보 가치. 그 주체의 적격 몫을 그 상태의 기재값으로 모은 것이다.

**대응 비형식 개념:** 한 시점에 설 수 있었던 상태 하나에서 그 주체가 가진 몫 가운데 제약의 자산 측 적격성을 통과하고 그 기재값이
그 통화로 서는 것을 그 상태의 기재값으로 모은 값. 담보로 내놓은 몫과 들고 있는 몫을 함께 센다. 원 모형의 담보 제약이 그 상태의
자본 재판매 가치에 서고 같은 자본의 부채수용력이 상태마다 그 상태의 자본 가격으로 갈리므로(E-134 §2-1 · E-134 §3-1), 몫 집합과
적격성을 고정하고 기재값만 상태마다 받는다. 원 모형의 부채수용력이 이 값의 자리에 선다.

**이 정의가 배제하는 사례:**
원 모형의 담보 가능한 몫. 원 모형이 부채수용력을 그 상태의 자본 가격과 담보 가능한 몫과 자본의 곱으로 세우는데(Rampini ·
Viswanathan 2010), 이 값은 기재값의 합이어서 담보 가능한 몫을 곱하지 않는다. 그 몫이 하나보다 작은 원 모형의 배치에서는 이 값이
원 모형의 부채수용력보다 크다.
조달처: E-134 §2-2 「부채수용력이 그 상태의 자본 가격과 담보 가능한 몫과 자본의 곱으로 선다」

**기각한 대체 정의:**
담보로 내놓지 않고 들고 있는 몫만 세는 안. 같은 층의 통화별 담보 여력 금액이 그 꼴인데, 원 모형의 담보 제약이 자본 전량의 재판매
가치에 서고 담보로 내놓은 몫은 그 주체가 이미 약속한 상환을 받치므로, 그 몫을 빼고 약속을 다시 빼면 같은 담보가 여유에서 두 번
빠진다. 담보 가능한 몫을 평가율로 곱하는 안도 기각했다. 곱하면 여유가 그 비율의 분모를 곱한 단위로 서서 지속의 유동성 판정이
받는 금액과 단위가 갈리고, 같은 층의 금액 판본이 받는 쪽이 매길 값을 세지 않은 관례와도 갈린다. 기재값을 시점과 상태마다 받는
안도 기각했다. 같은 층의 금액 판본이 기재값 사상을 받고 시점을 그 사상을 주는 쪽이 들게 한 관례를 따른다.

**통화마다 선다.** 기재값이 그 통화로 서는 몫만 모으므로 L-12 가 막는 환산이 합 안에 들지 않는다.

**수 체계를 매개변수로 받는다.** 몫 집합이 수 체계를 받고 이 선언이 그 자리에 `ℤ` 를 넣으며, 기재값 사상이 상태와 자산을 받아
금액을 내므로 시점은 그 사상을 주는 쪽이 든다.
-/
-- DD:CF-5387
def stateCollateralValueIn {SIdx Asset Party PIdx Currency S : Type}
    [DecidableEq Party] [DecidableEq Currency]
    (H : ShareSet SIdx Asset Party PIdx ℤ)
    (k : Constraint ℤ Currency Asset) (carryingCurrency : Asset → Currency)
    (carrying : S → Asset → ℤ) (p : Party) (c : Currency) (s : S) : ℤ :=
  ∑ i ∈ H.index,
    (if (H.assign i).holder = p ∧ k.assetEligible (H.assign i).asset = true
          ∧ carryingCurrency (H.assign i).asset = c
     then (H.assign i).share * carrying s (H.assign i).asset else 0)

/--
한 상태에 남긴 여유. 그 상태의 담보 가치에서 그 상태에 약속한 상환을 뺀 것이다.

**대응 비형식 개념:** 한 시점에 설 수 있었던 상태 하나에서 그 주체가 그 통화로 더 약속할 수 있었던 상환. 원 모형이 부채수용력보다
덜 약속하면 그 상태에 재무 여유가 남는다고 적고, 부채수용력을 다 쓰지 않고 상태마다 여유를 남기는 것을 위험 관리로 든다
(E-134 §2-2). 용어집의 부채수용력이 제약에 물리기까지 더 질 수 있는 부채의 양이어서 이 값이 그 개념을 상태마다 든다. 음이면 그
상태의 담보 제약이 이미 깨졌다는 뜻이다.

**이 정의가 배제하는 사례:**
대출 약정으로 늘린 그 상태의 순자산. 원 모형이 약정을 받은 기업의 그 상태 순자산이 약정한 대출의 음의 가치만큼 늘고 같은 액수의
상태 조건부 증권을 사는 것과 같다고 적으므로(Rampini · Viswanathan 2010), 약정을 받은 주체는 그 상태에 여유와 다른 꼴의 재원을
갖는다. 이 값은 담보 가치에서 약속을 뺀 것이어서 그 몫을 담지 않으며, 같은 층의 지속의 유동성 판정이 받은 약정의 미사용분을
따로 받는다.
조달처: E-134 §9-2 「약정을 받은 기업은 그 상태의 순자산이 그 음의 가치의 크기만큼 늘고」

**기각한 대체 정의:**
음수를 영으로 자르는 안. 같은 층의 부채수용력 여지가 같은 안을 기각한 사유와 같이, 자르면 제약이 이미 깨진 상태와 여유가 영인
상태가 한 값으로 접혀 담보 제약의 판정이 그 값에서 복원되지 않는다. 여유를 참거짓으로만 내는 안도 기각했다. 지속의 유동성 판정이
충격 시점의 차입 여력을 금액으로 받으므로 그 크기가 필요하다. 여유를 상태 갈래의 칸으로 저장하는 안도 기각했다. 같은 층의 담보물
여력이 저장하지 않고 두 값의 차로 유도한 선례를 따르며, 저장하면 담보 가치나 약속이 바뀌어도 그 수가 어긋난 채 남는다.

**통화마다 선다.** 두 값이 같은 통화의 것이어서 그 차에 환산이 들지 않는다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.** 시점이 그 자리에 선다.

**수 체계를 받지 않는다.** 두 값이 `ℤ` 이며 회계층의 기본 수 체계다.
-/
-- DD:CF-5387
def stateSlack {SIdx Asset Party PIdx Idx Obs Ext Lvl Currency S : Type}
    [DecidableEq Party] [DecidableEq Currency]
    (H : ShareSet SIdx Asset Party PIdx ℤ)
    (k : Constraint ℤ Currency Asset) (carryingCurrency : Asset → Currency)
    (carrying : S → Asset → ℤ) (ops : Ops ℤ Lvl) (R : StateReadingFamily S ℤ Obs Ext Lvl)
    (C : ClaimSet Idx Party ℤ Obs Ext Lvl Currency)
    (p : Party) (c : Currency) (t : ℕ) (s : S) : ℤ :=
  stateCollateralValueIn H k carryingCurrency carrying p c s
    - statePromisedRepayment ops R C p c t s

/--
한 상태의 담보 제약 판정.

**대응 비형식 개념:** 한 시점에 설 수 있었던 상태 하나에서 그 주체가 그 통화로 약속한 상환이 그 상태의 담보 가치를 넘지 않는가.
원 모형의 첫 명제가 집행의 한계를 한 기간 앞의 상태 조건부 부채에 걸린 상태 조건부 담보 제약과 같다고 들므로(E-134 §2-1), 그
제약이 상태마다 하나씩 선다.

**이 정의가 배제하는 사례:**
부채수용력을 다 쓴 상태와 여유를 남긴 상태의 가름. 원 모형이 부채수용력을 다 쓰기로 한 기업은 대출 약정도 마련하지 않는다고
적으므로(Rampini · Viswanathan 2010), 그 기업의 상태마다 약속이 담보 가치에 닿는다. 이 판정은 그 자리에서도 참을 내어 두 상태를
가르지 않으며, 그 가름은 같은 파일의 남긴 여유가 든다.
조달처: E-134 §9-3 「부채수용력을 다 쓰기로 한 기업은 대출 약정도 마련하지 않는다고」

**기각한 대체 정의:**
갈래의 상태 전량에 걸친 판정을 하나로 내는 안. 상태마다의 판정을 논리곱으로 묶으면 판정 반환 함수의 논리 결합이 되어 증거 정리를
요구하고, 실현된 경로 위의 각 시점에서 그 갈래의 상태마다 따로 잴 수 있으므로(E-134 §8-3) 묶을 까닭이 없다. 비율로 두는 안도
기각했다. 분모가 양변에 서서 나눗셈이 들어오고 L-15 가 비율 제약을 교차곱의 정수 부등식으로 쓰게 한다. 부채 측 상한까지 상태마다
세워 실효 조달 한도로 판정하는 안도 기각했다. 원 모형의 제약이 담보 쪽 하나이고, 부채 측 상한이 받는 자기자본은 그 상태의 자산
가격과 동학이 정하므로 상태마다 세우려면 그 값의 결정이 이 층에 들어온다.

**판정이 계산으로 나온다(C-3).** 반환 타입이 `Bool` 이므로 판정이 그 타입의 `DecidableEq` 에서 나온다.

**통화마다 선다.** 비교하는 두 값이 같은 통화의 것이다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.** 시점이 그 자리에 선다.

**수 체계를 받지 않는다.** 비교하는 두 값이 `ℤ` 이며 회계층의 기본 수 체계다.
-/
-- DD:CF-5387
def meetsStateCollateralConstraint {SIdx Asset Party PIdx Idx Obs Ext Lvl Currency S : Type}
    [DecidableEq Party] [DecidableEq Currency]
    (H : ShareSet SIdx Asset Party PIdx ℤ)
    (k : Constraint ℤ Currency Asset) (carryingCurrency : Asset → Currency)
    (carrying : S → Asset → ℤ) (ops : Ops ℤ Lvl) (R : StateReadingFamily S ℤ Obs Ext Lvl)
    (C : ClaimSet Idx Party ℤ Obs Ext Lvl Currency)
    (p : Party) (c : Currency) (t : ℕ) (s : S) : Bool :=
  decide (statePromisedRepayment ops R C p c t s
    ≤ stateCollateralValueIn H k carryingCurrency carrying p c s)

/--
한 상태의 담보 제약 판정은 그 상태에 남긴 여유가 음이 아닌가와 같다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 한 상태에서 약속이 담보 가치를 넘지 않는데 여유가 음이거나, 약속이 담보 가치를
넘는데 여유가 음이 아닌 배치. 여유가 두 값의 차로 서므로 그런 배치가 설 수 없고, 반증은 여유가 판정과 다른 값을 빼는 구현에서만
온다.

**가정을 두지 않는다.**

**T-3 분류:** 기여다. 정의를 전개하고 정수 산술로 닫히나, 원 모형이 담보 제약이 그 여유가 음이 아니라는 것과 같다고 적는 자리
(E-134 §2-2)를 구조 안의 명제로 드는 유일한 자리다. 여유를 저장하지 않고 유도하기로 한 설계가 판정과 같은 부등식을 쓴다는 것이 그
설계의 요건이며, 같은 층의 담보물 여력이 같은 형으로 섰다.
-/
-- DD:CF-5387
theorem meetsStateCollateralConstraint_eq_decide_zero_le_stateSlack
    {SIdx Asset Party PIdx Idx Obs Ext Lvl Currency S : Type}
    [DecidableEq Party] [DecidableEq Currency]
    (H : ShareSet SIdx Asset Party PIdx ℤ)
    (k : Constraint ℤ Currency Asset) (carryingCurrency : Asset → Currency)
    (carrying : S → Asset → ℤ) (ops : Ops ℤ Lvl) (R : StateReadingFamily S ℤ Obs Ext Lvl)
    (C : ClaimSet Idx Party ℤ Obs Ext Lvl Currency)
    (p : Party) (c : Currency) (t : ℕ) (s : S) :
    meetsStateCollateralConstraint H k carryingCurrency carrying ops R C p c t s
      = decide (0 ≤ stateSlack H k carryingCurrency carrying ops R C p c t s) := by
  -- 두 판정을 펼쳐 약속과 담보 가치를 원자로 접은 뒤, 두 명제가 서로를 함의함을 정수 산술로 보인다.
  -- 전면 `simp` 와 `linarith` 를 쓰지 않는다.
  unfold meetsStateCollateralConstraint stateSlack
  generalize statePromisedRepayment ops R C p c t s = a
  generalize stateCollateralValueIn H k carryingCurrency carrying p c s = b
  exact decide_eq_decide.mpr ⟨fun h => by omega, fun h => by omega⟩

/--
실현된 상태에 남긴 여유는 실현된 경로의 판독과 실현된 상태의 기재값만으로 선다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 실현된 경로의 판독이 같고 실현된 상태의 기재값이 같은 두 배치에서 실현된 상태의
여유가 갈리는 것. 그러면 여유가 실현된 경로 위의 값 밖의 무엇에 기대어, 상태마다의 여유가 실현된 경로 위의 판정과 맞물리지 않는다.

**가정과 그 배제 사례(T-4·T-5):** 두 상태마다의 판독 족이 실현된 경로에서 같다는 것과 두 기재값 사상이 실현된 상태에서 같다는 것을
진술에 명시한다. 뒤의 가정이 배제하는 자리는 실현된 상태의 같은 자산에 기재값이 둘로 서는 배치이며, 장부금액과 공정가치를 함께
드는 자산 부담 서식이 그 부류다(E-45 §2-3). 그 자리에서는 어느 값을 기재값으로 받는가에 따라 실현된 상태의 여유가 갈린다.

**T-3 분류:** 기여다. 정의의 전개와 바꿔 쓰기로 닫히나, 상태마다의 여유가 실현된 상태에서는 실현된 경로의 판독과 기재값만으로 서서
실현된 경로 위의 판정과 맞물린다는 것을 구조 안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5387
theorem stateSlack_realized_eq_of_realized_eq
    {SIdx Asset Party PIdx Idx Obs Ext Lvl Currency S : Type}
    [DecidableEq Party] [DecidableEq Currency]
    (H : ShareSet SIdx Asset Party PIdx ℤ)
    (k : Constraint ℤ Currency Asset) (carryingCurrency : Asset → Currency)
    (carrying₁ carrying₂ : S → Asset → ℤ) (ops : Ops ℤ Lvl)
    (R₁ R₂ : StateReadingFamily S ℤ Obs Ext Lvl)
    (C : ClaimSet Idx Party ℤ Obs Ext Lvl Currency)
    (p : Party) (c : Currency) (B : StateBranchFamily S) (t : ℕ)
    (hReading : R₁.realizedOn B = R₂.realizedOn B)
    (hCarrying : carrying₁ (B t).realized = carrying₂ (B t).realized) :
    stateSlack H k carryingCurrency carrying₁ ops R₁ C p c t (B t).realized
      = stateSlack H k carryingCurrency carrying₂ ops R₂ C p c t (B t).realized := by
  -- 실현된 경로의 판독이 같다는 가정을 그 시점에서 읽어 실현된 상태의 판독이 같다는 등식을 얻고, 여유와 그 두 값과 약속을
  -- 펼친 뒤 실현된 상태의 판독과 기재값을 바꿔 쓴다.
  have hR : R₁ t (B t).realized = R₂ t (B t).realized := congrFun hReading t
  unfold stateSlack stateCollateralValueIn statePromisedRepayment Claim.promiseIn
  rw [hR, hCarrying]

/--
몫이 음이 아니고 한 상태의 기재값이 자산마다 다른 상태보다 크지 않으며 약속이 그 상태에서 작지 않으면, 그 상태에 남긴 여유가 다른
상태보다 크지 않다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 몫이 음이 아니고 기재값이 자산마다 한 상태에서 다른 상태보다 크지 않으며 약속이
그 상태에서 작지 않은데, 그 상태의 여유가 다른 상태보다 큰 배치. 담보 가치가 몫과 기재값의 곱의 합이므로 그런 배치가 설 수 없고,
반증은 담보 가치가 기재값 밖의 값을 더하는 구현에서만 온다.

**가정과 그 배제 사례(T-4·T-5):** 몫이 음이 아니라는 것과 기재값이 자산마다 한 상태에서 다른 상태보다 크지 않다는 것과 약속이 그
상태에서 작지 않다는 것을 진술에 명시한다. 몫의 가정이 배제하는 자리는 공매도를 음의 몫으로 받는 배치이며, 같은 층의 적격성 단조
정리가 같은 가정을 같은 사유로 든다. 기재값의 가정이 배제하는 자리는 한 상태에서 어떤 자산의 값은 내리고 다른 자산의 값은 오르는
배치이며, 그 자리에서는 여유의 순서가 몫의 구성에 달린다. 약속의 가정이 배제하는 자리는 가격이 낮은 상태에 덜 약속해 여유를 남기는
위험 관리이며(E-134 §2-2), 그 자리에서는 가격이 낮은 상태의 여유가 더 클 수 있다.

**T-3 분류:** 기여다. 원 모형이 남긴 부채수용력의 값이 그 상태의 자산 가격에 달려 가격이 떨어지는 상태에서 남긴 여력도 함께 준다고
적는 자리(E-134 §3-2)를 구조 안의 명제로 드는 유일한 자리다.

**유한집합의 합 보조정리를 쓰지 않는다.** 핀된 판의 그 보조정리들이 선택공리를 끌어오는 것이 실측됐으므로 색인의 귀납으로 세우며,
같은 층의 적격성 단조 정리가 같은 길을 갔다.
-/
-- DD:CF-5387
theorem stateSlack_le_of_carrying_le
    {SIdx Asset Party PIdx Idx Obs Ext Lvl Currency S : Type}
    [DecidableEq Party] [DecidableEq Currency]
    (H : ShareSet SIdx Asset Party PIdx ℤ)
    (k : Constraint ℤ Currency Asset) (carryingCurrency : Asset → Currency)
    (carrying : S → Asset → ℤ) (ops : Ops ℤ Lvl) (R : StateReadingFamily S ℤ Obs Ext Lvl)
    (C : ClaimSet Idx Party ℤ Obs Ext Lvl Currency)
    (p : Party) (c : Currency) (t : ℕ) (s₁ s₂ : S)
    (hShare : ∀ i ∈ H.index, 0 ≤ (H.assign i).share)
    (hCarrying : ∀ a : Asset, carrying s₁ a ≤ carrying s₂ a)
    (hPromise : statePromisedRepayment ops R C p c t s₂
                  ≤ statePromisedRepayment ops R C p c t s₁) :
    stateSlack H k carryingCurrency carrying ops R C p c t s₁
      ≤ stateSlack H k carryingCurrency carrying ops R C p c t s₂ := by
  -- 두 담보 가치가 같은 색인 위에 서고 항의 조건이 같으므로, 색인의 항마다 부등식을 세워 부분합으로 올린다. 부분합 부등식을
  -- `Finset.cons_induction` 으로 직접 세우고 `Finset.sum_le_sum` 과 `linarith` 를 쓰지 않는다.
  have key : ∀ (u : Finset SIdx) (F G : SIdx → ℤ),
      (∀ i ∈ u, F i ≤ G i) → ∑ i ∈ u, F i ≤ ∑ i ∈ u, G i := by
    intro u F G h
    induction u using Finset.cons_induction with
    | empty => rw [Finset.sum_empty, Finset.sum_empty]
    | cons a u ha ih =>
        rw [Finset.sum_cons, Finset.sum_cons]
        exact add_le_add (h a (Finset.mem_cons_self a u))
          (ih fun i hi => h i (Finset.mem_cons_of_mem hi))
  have hValue : stateCollateralValueIn H k carryingCurrency carrying p c s₁
      ≤ stateCollateralValueIn H k carryingCurrency carrying p c s₂ := by
    unfold stateCollateralValueIn
    refine key _ _ _ fun i hi => ?_
    -- 조건이 서면 몫이 음이 아니어서 곱이 기재값을 따라 오르고, 서지 않으면 두 항이 다 영이다. 판정 명제를 `by_cases` 로
    -- 가르므로 배중률을 쓰지 않는다.
    by_cases h : (H.assign i).holder = p ∧ k.assetEligible (H.assign i).asset = true
        ∧ carryingCurrency (H.assign i).asset = c
    · rw [if_pos h, if_pos h]
      exact Int.mul_le_mul_of_nonneg_left (hCarrying _) (hShare i hi)
    · rw [if_neg h, if_neg h]
  unfold stateSlack
  omega

/--
실현된 경로 위의 값이 같아도 실현되지 않은 상태에 남긴 여유가 갈려, 그 여유를 충격 시점의 차입 여력으로 받는 지속의 유동성 판정이
갈리는 배치가 있다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 실현된 상태의 기재값이 같은 두 기재값 사상과 같은 상태마다의 판독을 어떻게
골라도, 실현되지 않은 상태의 여유를 충격 시점의 차입 여력으로 받은 지속의 유동성 판정이 늘 같아야 한다. 그러면 실현된 경로 위의 값이
실현되지 않은 상태의 지속 판정까지 정한다.

**가정을 두지 않는다.**

**존재 형태로 진술하는 까닭(T-6):** 실현된 경로 위의 값이 실현되지 않은 상태의 여유를 정하지 못한다는 것은 모든 배치에서 서는
성질이 아니라 그 둘이 갈리는 배치가 있다는 것이므로 반례 하나로 선다. 반례는 실현된 상태와 그 밖의 상태 하나를 갖는 갈래에서 실현된
상태의 기재값은 같고 그 밖의 상태의 기재값만 다른 두 사상을 든다.

**T-3 분류:** 기여다. 구체 값의 계산으로 닫히나, 남긴 여유를 지속의 유동성 판정이 받는 충격 시점의 차입 여력에 잇고 실현된 경로 위의
값이 실현되지 않은 상태의 그 입력을 정하지 못한다는 것을 구조 안의 명제로 드는 유일한 자리다. 원 모형이 쓰지 않고 남긴 부채수용력을
준비금의 셋째 꼴로 세우는 자리가 이것이며(E-134 §3-2), 이 아크에 걸렸던 구멍이 든 결손을 이 정리가 받고 그 구멍의 처분은 원장의
`CF-5395` 가 든다.
-/
-- DD:CF-5387
theorem exists_unrealized_stateSlack_decides_continuation :
    ∃ (H : ShareSet Unit Unit Unit Unit ℤ) (k : Constraint ℤ Unit Unit)
      (carrying₁ carrying₂ : Bool → Unit → ℤ) (ops : Ops ℤ Unit)
      (R : StateReadingFamily Bool ℤ Unit Unit Unit)
      (C : ClaimSet Unit Unit ℤ Unit Unit Unit Unit)
      (B : StateBranchFamily Bool) (t : ℕ) (s : Bool) (need : ℤ),
      carrying₁ (B t).realized = carrying₂ (B t).realized
        ∧ s ∈ (B t).alternatives ∧ s ≠ (B t).realized
        ∧ meetsContinuationNeed need
            (stateSlack H k (fun _ => ()) carrying₁ ops R C () () t s) 0 0 = true
        ∧ meetsContinuationNeed need
            (stateSlack H k (fun _ => ()) carrying₂ ops R C () () t s) 0 0 = false := by
  -- 몫 하나를 든 몫 집합과 청구권이 없는 청구권 집합에서, 실현된 상태가 참이고 그 밖의 상태가 거짓인 갈래를 둔다. 두 기재값
  -- 사상은 실현된 상태에서 같고 그 밖의 상태에서만 다르며, 그 상태의 여유가 재투자 수요를 덮는지가 두 사상에서 갈린다.
  refine ⟨{ index := {()},
            assign := fun _ => { asset := (), holder := (), share := 1,
                                 kind := ShareKind.held, pledge := none } },
          { liabilityCap := fun _ => 0, assetEligible := fun _ => true },
          fun s _ => bif s then 1 else 2, fun s _ => bif s then 1 else 0,
          { mul := fun a b => a * b, add := fun a b => a + b,
            le := fun a b => decide (a ≤ b), lt := fun a b => decide (a < b),
            lvlAtLeast := fun _ _ => true, lvlEq := fun _ _ => true },
          fun _ _ => { obs := fun _ => 0, extLvl := fun _ => () },
          { index := ∅,
            assign := fun _ => { obligor := (), holder := (), currency := (),
                                 amount := Term.const 0,
                                 trigger := TriggerFamily.constant
                                   (Trigger.le (Term.const 0) (Term.const 0)),
                                 inception := 0, expiry := 0, exercisable := fun _ => true } },
          fun _ => { realized := true, alternatives := {false} },
          0, false, 1, rfl, ?_, ?_, ?_, ?_⟩
  · -- 그 밖의 상태가 갈래의 집합에 드는지는 유한 집합의 소속이므로 계산으로 닫는다.
    decide
  · -- 두 상태가 다른지는 참과 거짓의 비교이므로 계산으로 닫는다.
    decide
  · -- 앞 사상에서 그 상태의 여유가 재투자 수요를 덮으므로 판정이 참으로 계산된다.
    decide
  · -- 뒤 사상에서 그 상태의 여유가 재투자 수요에 못 미치므로 판정이 거짓으로 계산된다.
    decide

end CrisisFramework.Accounting
