/-
회계층 — 측정된 위험이 정하는 위험 예산과 부채 측 한도

규율: L-4(`ℝ` 금지), L-15(회계층은 `ℤ`), L-12(통화 간 환산 금지), A-1(`axiom` 금지),
      C-1·C-2(`noncomputable` 과 `Classical` 금지), C-3(판정 술어의 `Decidable`), C-9(전면 `simp` 금지),
      A-6(기준선 차분), D-1·D-2(docstring 3항목), D-3(배제 사례는 실제 문면),
      T-2(반증 조건), T-3(기여 분류), T-4·T-5(가정의 명시와 그 배제 사례), T-6(존재 형태).

**이 파일이 세우는 것은 측정된 위험에서 위험 예산과 부채 측 한도로 가는 사상이다.** 포지션마다의 단위 위험을
포지션 금액에 곱해 더한 값이 자기자본에 스케일을 곱한 값을 넘지 않는다는 교차곱 부등식이 정본이다. 단위 위험은
마진이거나 단위 VaR 이거나 위험가중에 자본 비율의 최저치를 곱한 값이며, 세 꼴이 그 한 부등식으로 접힌다
(E-01 §1 · E-04 §9 · E-56 §15-3).

**부채 측 한도는 스케일에서 단위 위험을 뺀 배율을 포지션 금액에 곱해 더한 값이다.** 대차대조표 항등식 아래에서
위험 예산의 여유가 이 값에서 부채에 스케일을 곱한 값을 뺀 여유와 같으며, 원편이 마진 제약을 대차대조표 항등식에
대입해 부채수용력을 얻은 자리가 그것이다(E-04 §2-2 · §11-1). 레버리지 상한은 스케일을 단위 위험으로 나눈 유도
표현으로 두고 함수로 세우지 않는다.

**단위 위험의 값을 정하지 않고 받는다.** 분위수와 감독 공식이 실수를 부르므로 그 값의 결정이 동학층에 있고, 이 층은
기재값을 받듯이 그 값을 받는다(E-01 §3 · L-4). 내부등급법의 위험가중이 정규분포의 함수와 로그로 정해지는 것이 그
부류다(E-56 §15-3).

**수 체계: `ℤ`.** 금액이 최소 화폐단위의 정수이고 단위 위험이 스케일된 정수이며, 비율의 제약은 스케일을 양변에 곱한
정수 부등식으로 쓴다(L-15).

**통화마다 서고 환산하지 않는다.** 합은 표시 통화가 그 통화인 포지션만 더하고, 자기자본과 부채도 그 통화의 값을
받는다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import CrisisFramework.Accounting.DebtCapacity

open Finset

namespace CrisisFramework.Accounting

/--
표시 통화가 그 통화인 포지션의 금액을 더한 값.

**대응 비형식 개념:** 그 주체의 자산 쪽 총액 가운데 그 통화로 표시된 몫. 대차대조표 항등식이 이 값을 그 통화의 부채와
자기자본의 합과 같게 두며, 원편의 투자자마다의 항등식이 내부 부채청구권과 내부 자본청구권과 외부 자산의 합을 부채와
자기자본의 합으로 닫는 자리다(E-04 §10).

**이 정의가 배제하는 사례:**
레버리지 비율의 노출 측정치. 감독 규범이 그 측정치를 대차대조표 노출에 파생 노출과 증권금융거래 노출과 부외 항목을 더한
합으로 두므로, 대차대조표의 자산 총액과 같은 양이 아니다. 이 값은 대차대조표 항등식이 부채와 자기자본에 맞대는 자산 쪽
총액이며 부외 항목을 더하지 않는다.
조달처: E-56 §10-1 「노출 측정치를 대차대조표 노출과 파생 노출과 증권금융거래 노출과 부외 항목의 합으로 둔다」

**기각한 대체 정의:**
통화를 가리지 않고 모든 포지션을 더하는 안. 그 합은 다른 통화의 금액을 한 값으로 더하므로 회계층의 통화 간 환산 금지에
닿는다(L-12). 포지션 금액을 청구권 집합의 금액 항을 평가해 받는 안도 기각했다. 포지션에는 누구의 부채도 아닌 외부 자산이
들고(E-04 §2-1), 그 기재값은 기재된 정수로 받는다.

**통화를 인자로 받고 그 통화의 금액만 더한다.** 다른 통화의 금액은 피가수로 들어가지 않는다(L-12).
-/
-- DD:CF-5298
def positionTotal {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (amount : ι → ℤ) (c : Currency) : ℤ :=
  ∑ i ∈ S, (if cur i = c then amount i else 0)

/--
표시 통화가 그 통화인 포지션마다 단위 위험을 금액에 곱해 더한 값.

**대응 비형식 개념:** 측정된 위험이 그 주체의 자본에서 쓰는 몫. 원편의 마진 제약이 자산마다의 마진을 포지션에 곱한 합을
경제적 자본 아래에 두고(E-04 §9 · §11-1), 감독 규범의 표준방법이 노출마다의 위험가중을 노출 금액에 곱해 더한 값에 자본 비율의
최저치를 곱해 자본과 맞댄다(E-56 §15-1 · §15-3). 단위 위험이 마진이면 앞의 것이고 위험가중에 최저치를 곱한 값이면 뒤의
것이다.

**이 정의가 배제하는 사례:**
시장 위험의 내부 모형 자본. 감독 규범이 그 자본을 은행 전체의 포트폴리오에서 위험 부류 사이의 상관에 감독의 제약을 두지
않고 재므로, 포지션마다의 단위 위험을 금액에 곱해 더한 값으로 서지 않는다. 이 값은 포지션마다 더하는 꼴만 받는다.
조달처: E-56 §15-4 「위험 부류 사이의 상관에 감독의 제약을 두지 않은 자본 요건을 은행 전체 수준에서 재게 한다」

**기각한 대체 정의:**
주체 하나에 단위 위험 하나를 두는 안. 그 꼴은 이 값에서 그 통화의 포지션마다 단위 위험이 같은 특수한 경우이며, 같은 파일의
정리가 그 경우를 부채 측 상한의 정수 배수와 잇는다. 단위 위험을 유리수로 받는 안도 기각했다. 회계층은 정수를 쓰고 비율의
제약은 스케일을 양변에 곱해 정수 부등식으로 쓴다(L-15).

**단위 위험은 받기만 한다.** 그 값의 결정은 동학층에 있다(L-4). 받는 값은 측정된 위험이며, 은행이 쓰는 변동성이
균형 변동성 자신인 합리적 기대 균형에서는 그 값이 실제 위험과 같고 과거 실현으로 추정하는 방식에서는
갈린다(E-89 §4-2). 실제 위험은 모형이 계산하는 값이어서 그 측정 소스가 구조적으로 없다(E-89 §5-1).
-/
-- DD:CF-5298
def measuredRiskUse {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (unitRisk amount : ι → ℤ) (c : Currency) : ℤ :=
  ∑ i ∈ S, (if cur i = c then unitRisk i * amount i else 0)

/--
위험 예산의 판정.

**대응 비형식 개념:** 측정된 위험이 쓰는 몫이 자기자본에 스케일을 곱한 값을 넘지 않는가. 원편이 마진의 합을 경제적 자본
아래에 두고 경제적 자본을 자기자본 아래에 두며, 부채수용력을 얻을 때 경제적 자본을 자기자본과 같게 둔다(E-04 §11-1). 감독
규범의 위험 기반 자본 요건이 위험가중자산에 비율을 곱한 값을 자본에 맞대는 꼴로 늘 걸린다(E-56 §15-1).

**이 정의가 배제하는 사례:**
산출 하한이 걸린 위험 기반 자본 요건. 감독 규범이 요건에 쓰는 위험가중자산을 은행이 지정한 방법으로 잰 합과 표준방법으로만
잰 합의 정해진 몫 가운데 큰 쪽으로 두므로, 그 요건은 위험 예산 둘이 함께 걸리는 자리다. 이 판정은 예산 하나를 재고, 그 요건을
받으려면 단위 위험이 다른 두 판정을 함께 걸어야 한다.
조달처: E-56 §15-2 「한 합에 맞대는 위험 예산 하나가 아니라 위험 예산 둘이 함께 걸린다」

**기각한 대체 정의:**
레버리지 상한을 스케일을 단위 위험으로 나눈 값으로 계산해 맞대는 안. 정수의 나눗셈이 나머지를 버리므로 상한을 넘은 포지션이
넘지 않은 것으로 읽힐 수 있고, 교차곱으로 맞대면 그 버림이 서지 않는다(L-15). 경제적 자본을 자기자본과 따로 받아 두 부등식을
함께 판정하는 안도 기각했다. 원편이 부채수용력을 얻는 자리에서 둘을 같게 두므로, 둘을 따로 받으면 그 차인 지급능력의 완충이
이 판정의 입력이 되고 그 값을 정하는 것은 주체의 선택이다(E-04 §11-1).

**판정이 계산으로 나온다(C-3).** 반환 타입이 `Bool` 이므로 판정이 그 타입의 `DecidableEq` 에서 나온다.
-/
-- DD:CF-5298
def meetsMeasuredRiskBudget {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (unitRisk amount : ι → ℤ) (c : Currency)
    (scale equity : ℤ) : Bool :=
  decide (measuredRiskUse S cur unitRisk amount c ≤ scale * equity)

/--
측정된 위험에서 부채 측 한도로 가는 사상.

**대응 비형식 개념:** 측정된 위험이 정하는 부채수용력. 원편이 마진 제약을 대차대조표 항등식에 대입해 투자자마다의 부채를
보유 자산에 1 에서 마진을 뺀 값을 곱한 합 아래에 두고 그것을 부채수용력이라 부른다(E-04 §2-2 · §11-1). 스케일된 정수에서
그 배율이 스케일에서 단위 위험을 뺀 값이므로, 부채에 스케일을 곱한 값이 이 값을 넘지 않는 것이 그 상한이다.

**이 정의가 배제하는 사례:**
다른 투자자의 부채수용력에 다시 걸리는 상한. 원편의 회계틀에서 투자자마다의 상한이 다른 투자자의 부채에 대한 보유를 통해
그 투자자의 부채수용력에 대해 증가하므로, 한 주체의 이 값만으로는 체계의 부채수용력이 서지 않는다. 이 값은 포지션 금액을
받기만 하고 그 금액이 다른 투자자의 부채인지를 들지 않으며, 그 재귀는 같은 층의 체계 파일이 받는다.
조달처: E-04 §2-2 「투자자 j의 부채수용력은 다른 모든 투자자의 부채수용력에 대해 증가한다」

**기각한 대체 정의:**
자기자본에 레버리지 상한을 곱한 값에서 부채를 빼는 안. 단위 위험이 포지션마다 다르면 레버리지 상한이 하나로 서지 않고,
하나일 때도 그 상한이 스케일을 단위 위험으로 나눈 값이어서 나눗셈이 든다(L-15). 음수를 영으로 자르는 안도 기각했다. 그
자름이 위험 예산이 이미 넘친 자리와 아직 여유가 있는 자리를 같은 값으로 접으므로, 같은 파일의 항등식이 드는 여유의 같음이
그 값에서 복원되지 않는다.

**단위 위험은 받기만 한다.** 그 값의 결정은 동학층에 있다(L-4).
-/
-- DD:CF-5298
def measuredDebtCapacity {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (unitRisk amount : ι → ℤ) (c : Currency)
    (scale : ℤ) : ℤ :=
  ∑ i ∈ S, (if cur i = c then (scale - unitRisk i) * amount i else 0)

/--
대차대조표 항등식 아래에서 위험 예산의 여유와 부채 측 한도의 여유가 같다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 통화의 포지션 총액이 부채와 자기자본의 합과 같은데, 측정된 위험이 쓰는 몫과 부채 측 한도의 합이 부채와 자기자본에 각각
스케일을 곱한 값의 합과 다른 배치가 관측되어야 한다. 두 값이 같은 포지션 금액에 단위 위험과 그것을 스케일에서 뺀 값을 곱하므로
그 합이 포지션 총액에 스케일을 곱한 값이며, 반증은 두 값이 서로 다른 포지션이나 다른 통화를 더하는 구현에서만 온다.

**가정과 그 배제 사례(T-4·T-5):** 그 통화의 포지션 총액이 부채와 자기자본의 합과 같다는 대차대조표 항등식을 진술에 명시한다.
그 가정이 배제하는 것은 자산 쪽 총액에 부외 항목을 더한 측정치를 쓰는 자리이며, 레버리지 비율의 노출 측정치가 그
부류다(E-56 §10-1).

**T-3 분류:** 기여다. 증명이 합의 선형성과 가정의 대입으로 닫히나, 원편이 마진 제약을 대차대조표 항등식에 대입해 부채수용력을
얻은 자리를 구조 안의 명제로 드는 유일한 자리다. 위험 예산의 여유는 자기자본에 스케일을 곱한 값에서 측정된 위험이 쓰는 몫을
뺀 값이고 부채 측 한도의 여유는 부채 측 한도에서 부채에 스케일을 곱한 값을 뺀 값인데, 그 같음을 두 합의 등식으로 쓰는 것은
뺄셈을 머리에 둔 등식이 순액으로 닫은 꼴로 읽히기 때문이다.
-/
-- DD:CF-5298
theorem measuredRiskUse_add_measuredDebtCapacity {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (unitRisk amount : ι → ℤ) (c : Currency)
    (scale debt equity : ℤ)
    (hBal : positionTotal S cur amount c = debt + equity) :
    measuredRiskUse S cur unitRisk amount c + measuredDebtCapacity S cur unitRisk amount c scale
      = scale * debt + scale * equity := by
  -- 두 합을 한 합으로 모으고 항마다 통화의 가드를 갈라 스케일과 금액의 곱으로 접은 뒤, 스케일을 합
  -- 밖으로 꺼내 대차대조표 항등식을 대입한다. 전면 `simp` 와 `linarith` 를 쓰지 않는다.
  unfold measuredRiskUse measuredDebtCapacity
  unfold positionTotal at hBal
  rw [← Finset.sum_add_distrib]
  have hTerm : ∀ i ∈ S, ((if cur i = c then unitRisk i * amount i else 0)
      + (if cur i = c then (scale - unitRisk i) * amount i else 0))
      = scale * (if cur i = c then amount i else 0) := by
    intro i _
    by_cases h : cur i = c
    · rw [if_pos h, if_pos h, if_pos h]
      ring
    · rw [if_neg h, if_neg h, if_neg h]
      ring
  rw [Finset.sum_congr rfl hTerm, ← Finset.mul_sum, hBal]
  ring

/--
포지션 금액이 음이 아니면 단위 위험이 오를 때 부채 측 한도가 늘지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 통화의 포지션 금액이 전부 음이 아니고 포지션마다 단위 위험이 오르거나 그대로인데, 부채 측 한도가 늘어난 배치가 관측되어야
한다. 포지션마다 배율이 줄거나 그대로이고 금액이 음이 아니므로 항마다 곱이 늘지 않으며, 반증은 음의 금액을 지닌 배치에서
온다.

**가정과 그 배제 사례(T-4·T-5):** 그 통화의 포지션 금액이 음이 아니라는 가정과 포지션마다 단위 위험이 오르거나 그대로라는
가정을 진술에 명시한다. 앞 가정이 배제하는 자리는 공매도 포지션이며, 원편이 자본청구권과 외부 자산의 몫이 공매도를 뜻하는
음수를 가질 수 있다고 적는다(E-04 §2-1). 그 자리에서는 단위 위험이 오르면 그 포지션의 항이 오히려 는다.

**T-3 분류:** 기여다. 초석 명제의 첫 절, 곧 상환 실패 가능성에 대한 평가가 바뀌어 제약이 조인다는 절이 형식층에 서는 첫
자리이며, 측정된 위험이 오를 때 부채 측 한도가 조인다는 것을 구조 안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5298
theorem measuredDebtCapacity_le_of_unitRisk_le {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (unitRisk₁ unitRisk₂ amount : ι → ℤ) (c : Currency)
    (scale : ℤ)
    (hAmount : ∀ i ∈ S, cur i = c → 0 ≤ amount i)
    (hRisk : ∀ i ∈ S, cur i = c → unitRisk₁ i ≤ unitRisk₂ i) :
    measuredDebtCapacity S cur unitRisk₂ amount c scale
      ≤ measuredDebtCapacity S cur unitRisk₁ amount c scale := by
  -- 부분합의 부등식을 `Finset.cons_induction` 으로 직접 세우고, 항마다 통화의 가드를 갈라 배율의
  -- 부등식에 음이 아닌 금액을 곱한다. `Finset.sum_le_sum` 과 `linarith` 를 쓰지 않는다.
  have sumLe : ∀ (s : Finset ι) (F G : ι → ℤ),
      (∀ i ∈ s, F i ≤ G i) → ∑ i ∈ s, F i ≤ ∑ i ∈ s, G i := by
    intro s F G h
    induction s using Finset.cons_induction with
    | empty => rw [Finset.sum_empty, Finset.sum_empty]
    | cons a t ha ih =>
        rw [Finset.sum_cons, Finset.sum_cons]
        exact add_le_add (h a (Finset.mem_cons_self a t))
          (ih fun i hi => h i (Finset.mem_cons_of_mem hi))
  unfold measuredDebtCapacity
  refine sumLe _ _ _ fun i hi => ?_
  by_cases h : cur i = c
  · rw [if_pos h, if_pos h]
    have hr := hRisk i hi h
    exact Int.mul_le_mul_of_nonneg_right (by omega) (hAmount i hi h)
  · rw [if_neg h, if_neg h]

/--
같은 포지션과 부채와 자기자본에서 단위 위험만 오른 뒤에 위험 예산이 넘치는 배치가 있다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
대차대조표 항등식이 서는 어느 배치에서도 단위 위험이 오른 뒤의 판정이 오르기 전의 판정과 같다는 것이 관측되어야 한다. 그러면
측정된 위험이 위험 예산을 조이는 자리가 이 구조에 없다.

**존재 형태로 진술하는 까닭(T-6):**
단위 위험이 오를 때 예산이 넘치는지는 오르는 폭과 그 전의 여유가 정하고 그 크기가 구조에서 유도되지 않으므로, 전칭으로 세우면
거짓이다. 여유가 큰 주체에서는 단위 위험이 올라도 예산이 넘치지 않는다.

**가정을 두지 않는다.** 포지션 하나와 통화 하나의 배치를 구체 정수로 든다.

**T-3 분류:** 기여다. 같은 부채와 자기자본이 평가만 바뀌어 제약을 넘게 되는 자리를 구조 안의 명제로 드는 유일한 자리이며,
초석 명제의 첫 절이 말하는 조임이 판정의 뒤집힘으로 서는 것을 보인다.
-/
-- DD:CF-5298
theorem exists_meetsMeasuredRiskBudget_true_false :
    ∃ (amount unitRisk₁ unitRisk₂ : Unit → ℤ) (scale debt equity : ℤ),
      positionTotal ({()} : Finset Unit) (fun _ => ()) amount () = debt + equity ∧
      (∀ i ∈ ({()} : Finset Unit), unitRisk₁ i ≤ unitRisk₂ i) ∧
      meetsMeasuredRiskBudget ({()} : Finset Unit) (fun _ => ()) unitRisk₁ amount () scale equity
        = true ∧
      meetsMeasuredRiskBudget ({()} : Finset Unit) (fun _ => ()) unitRisk₂ amount () scale equity
        = false := by
  -- 포지션 하나의 금액과 두 단위 위험과 스케일과 부채와 자기자본을 구체 정수로 들어 증거한다. 합과
  -- 판정이 계산으로 나오므로 `decide` 로 닫힌다.
  refine ⟨fun _ => 10, fun _ => 40, fun _ => 60, 100, 5, 5, ?_, ?_, ?_, ?_⟩
  · decide
  · intro _ _
    show (40 : ℤ) ≤ 60
    decide
  · decide
  · decide

/--
단위 위험이 하나인 주체에서 제약의 정수 배수 상한이 그 단위 위험과 맞으면, 그 상한을 지키는 부채는 위험 예산도 지킨다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 통화의 포지션마다 단위 위험이 같은 값이고 그 값과 자기자본이 음이 아니며, 그 값에 상한에 하나를 더한 값을 곱한 것이
스케일을 넘지 않고 부채가 상한과 자기자본의 곱을 넘지 않는데, 위험 예산이 넘치는 배치가 관측되어야 한다. 측정된 위험이 쓰는
몫이 그 단위 위험에 부채와 자기자본의 합을 곱한 값이어서 상한과 자기자본을 거쳐 스케일과 자기자본의 곱 아래에 서므로, 반증은
단위 위험이나 자기자본이 음인 배치에서 온다.

**가정과 그 배제 사례(T-4·T-5):** 가정을 전부 진술에 명시한다. 그 통화의 포지션마다 단위 위험이 같다는 것과 그 값과 자기자본이
음이 아니라는 것과 그 값에 상한에 하나를 더한 값을 곱한 것이 스케일을 넘지 않는다는 것과 대차대조표 항등식과 부채가 상한을
지킨다는 것이다. 단위 위험이 같다는 가정이 배제하는 자리는 포지션마다 단위 위험이 다른 주체이며, 그 자리에서는 부채 측 상한을
정수 배수 하나로 둘 수 없다. 원편이 자산마다 다른 마진을 두는 것이 그 부류이고(E-04 §2-4), 그 주체는 같은 파일의 항등식이
받는다. 자기자본이 음이 아니라는 가정이 배제하는 자리는 자기자본이 음이 되어 곱의 방향이 뒤집히는 배치다.

**T-3 분류:** 기여다. 같은 층의 부채수용력 여지가 받는 정수 배수 상한과 측정된 위험의 사상을 잇는 유일한 자리이며, 그 상한이
단위 위험 하나에서 오는 레버리지 상한의 정수 판본이라는 것을 든다.

**나눗셈으로 배수를 계산하지 않는다.** 레버리지 상한은 스케일을 단위 위험으로 나눈 값이고 부채의 배수는 그 값에서
자기자본의 몫인 하나를 뺀 것이어서, 그 나눗셈의 내림에서 하나를 뺀 배수가 이 정리의 연결 가정을 지킨다. 그 계산을 함수로
세우면 내림이 들어오므로 연결은 교차곱의 가정으로만 둔다(L-15).
-/
-- DD:CF-5298
theorem meetsMeasuredRiskBudget_of_meetsLiabilityCapAmount {ι Currency : Type}
    [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (unitRisk amount : ι → ℤ) (c : Currency)
    (scale debt equity cap m : ℤ)
    (hOne : ∀ i ∈ S, cur i = c → unitRisk i = m)
    (hm : 0 ≤ m) (hEquity : 0 ≤ equity) (hLink : m * (cap + 1) ≤ scale)
    (hBal : positionTotal S cur amount c = debt + equity)
    (hCap : meetsLiabilityCapAmount debt cap equity = true) :
    meetsMeasuredRiskBudget S cur unitRisk amount c scale equity = true := by
  -- 단위 위험이 하나이므로 측정된 위험이 쓰는 몫이 그 값과 포지션 총액의 곱으로 접힌다. 상한의 판정을
  -- 펼쳐 부채가 상한과 자기자본의 곱을 넘지 않는다는 것을 받고, 곱의 단조를 정수 곱셈 보조정리로 받아
  -- 마무리를 `omega` 로 둔다. 전면 `simp` 와 `linarith` 를 쓰지 않는다.
  have hUse : measuredRiskUse S cur unitRisk amount c = m * positionTotal S cur amount c := by
    unfold measuredRiskUse positionTotal
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i hi => ?_
    by_cases h : cur i = c
    · rw [if_pos h, if_pos h, hOne i hi h]
    · rw [if_neg h, if_neg h, Int.mul_zero]
  have hd : debt ≤ cap * equity := of_decide_eq_true hCap
  have h1 : m * debt ≤ m * (cap * equity) := Int.mul_le_mul_of_nonneg_left hd hm
  have h2 : m * (cap + 1) * equity ≤ scale * equity :=
    Int.mul_le_mul_of_nonneg_right hLink hEquity
  have e1 : m * (debt + equity) = m * debt + m * equity := by ring
  have e2 : m * (cap * equity) + m * equity = m * (cap + 1) * equity := by ring
  unfold meetsMeasuredRiskBudget
  rw [hUse, hBal]
  exact decide_eq_true (by omega)

end CrisisFramework.Accounting
