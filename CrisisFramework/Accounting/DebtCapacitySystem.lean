/-
회계층 — 투자자 사이의 보유가 잇는 부채수용력의 체계

규율: L-4(`ℝ` 금지), L-15(회계층은 `ℤ`), L-12(통화 간 환산 금지), A-1(`axiom` 금지),
      C-1·C-2(`noncomputable` 과 `Classical` 금지), C-9(전면 `simp` 금지), A-6(기준선 차분),
      D-1·D-2(docstring 3항목), D-3(배제 사례는 실제 문면), T-2(반증 조건), T-3(기여 분류),
      T-4·T-5(가정의 명시와 그 배제 사례).

**이 파일이 세우는 것은 투자자마다의 부채수용력이 다른 투자자의 부채에 대한 보유를 통해 서로에게 걸리는 체계다.**
원편이 투자자마다의 부채를 다른 투자자의 부채청구권과 자본청구권과 외부 자산에 1 에서 마진을 뺀 값을 곱한 합 아래에
두고, 부채를 행벡터로 모아 체계의 부등식을 세운다(E-04 §2-2 · §11-1). 이 파일은 부채청구권의 항을 계수로 받고
자본청구권과 외부 자산의 항을 외생 항으로 받는다.

**해를 구하지 않는다.** 원편이 부등식에서 역행렬의 꼴로 넘어가는 자리가 계수의 행 합이 1 보다 작다는 조건과 역행렬의
원소가 음이 아니라는 것에 기대고, 그 조건이 원편의 식에서 따라 나오지 않는다(E-04 §11-2 · §11-3). 이 파일은 그 조건을
정수의 부등식으로 진술에 드러내고, 체계를 지키는 부채 벡터가 반대 방향의 부등식을 지키는 어느 벡터도 넘지 못한다는
비교 정리를 세운다. 해가 서면 그 해가 반대 방향의 부등식을 지키므로 원편의 역행렬 꼴이 드는 상한이 이 정리에서 따라
나온다. 역행렬과 행렬식과 `ℚ` 를 들이지 않는다.

**수 체계: `ℤ`.** 계수는 1 에서 마진을 뺀 배율과 보유 몫을 곱한 값을 스케일된 정수로 든 것이고, 행 합의 조건이 스케일에서
하나를 뺀 값 아래로 선다(L-15).

**통화마다 서고 환산하지 않는다.** 체계의 합은 표시 통화가 그 통화인 투자자의 부채만 더하고, 체계의 부등식도 그 통화의
투자자에만 건다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

open Finset

namespace CrisisFramework.Accounting

/--
투자자 하나의 부채수용력의 상한. 표시 통화가 그 통화인 투자자마다 부채와 계수의 곱을 더하고 외생 항을 더한 값이다.

**대응 비형식 개념:** 원편이 투자자 j 의 부채를 묶는 상한. 다른 투자자 k 의 부채 가운데 j 가 보유한 몫에 그 부채청구권의
마진을 1 에서 뺀 값을 곱한 항과, 자본청구권과 외부 자산의 같은 꼴의 항을 더한 것이다(E-04 §2-2 · §11-1). 이 값에서 계수는
앞의 곱을 스케일된 정수로 든 것이고 외생 항은 뒤의 항들을 스케일한 것이다.

**이 정의가 배제하는 사례:**
다른 통화로 조달해 그 통화로 대출하는 투자자. 유럽 은행이 미국에서 달러를 조달해 미국에 대출하는 자리에서 그 부채와 청구권은
달러로 표시되므로, 유로의 체계는 그 부채를 합에 들이지 않고 달러의 체계가 따로 받는다. 이 값은 표시 통화가 그 통화인 투자자의
부채만 더하고 환산하지 않는다.
조달처: E-12 §2-1 「유럽 은행이 미국에서 달러를 조달(ΔL)해서 미국에 대출(ΔC)한다」

**기각한 대체 정의:**
체계의 해를 역행렬이나 크라메르 공식으로 계산해 부채수용력으로 두는 안. 핀된 판의 정방행렬 역원이 계산 불가여서 비구성적
요소의 금지에 걸리고(C-1), 계산 가능한 행렬식을 쓰면 행렬 타입과 그 공리 의존을 새로 지면서 비교 정리가 이미 드는 것 밖에
얻는 것이 없다. 보유 몫을 유리수로 받아 비율을 정본으로 두는 안도 기각했다. 그 몫은 모형의 입력이고 제약식의 정본은 교차곱
부등식이므로 스케일된 정수로 든다(L-15). 통화를 가리지 않고 모든 투자자의 부채를 더하는 안도 기각했다. 그 합은 다른 통화의
금액을 한 값으로 더한다(L-12).

**통화를 인자로 받고 그 통화의 부채만 더한다.** 외생 항도 그 통화의 값을 받는다.
-/
-- DD:CF-5299
def systemCapacityBound {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (c : Currency)
    (coef : ι → ι → ℤ) (ext : ι → ℤ) (debt : ι → ℤ) (j : ι) : ℤ :=
  ∑ k ∈ S, (if cur k = c then debt k * coef k j else 0) + ext j

/--
다른 투자자의 부채가 늘면 한 투자자의 부채수용력의 상한이 줄지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 투자자에 걸린 계수가 전부 음이 아니고 그 통화의 투자자마다 부채가 늘거나 그대로인데, 그 투자자의 상한이 준 배치가
관측되어야 한다. 항마다 부채와 음이 아닌 계수의 곱이 줄지 않으므로 그런 배치가 설 수 없고, 반증은 음의 계수를 지닌 배치에서
온다.

**가정과 그 배제 사례(T-4·T-5):** 그 투자자의 열의 계수가 음이 아니라는 가정과 그 통화의 투자자마다 부채가 늘거나 그대로라는
가정을 진술에 명시한다. 계수의 가정이 배제하는 자리는 다른 투자자의 부채를 공매도한 보유와 마진이 1 을 넘는 담보이며, 원편이
부채의 보유 비율을 음이 될 수 없게 두고 마진을 1 미만으로 두므로(E-04 §2-1 · §9) 그 자리는 원편의 틀 밖에 선다.

**T-3 분류:** 기여다. 증명이 항마다의 단조로 닫히나, 원편이 첫 명제로 드는 것, 곧 투자자의 부채수용력이 다른 투자자의
부채수용력에 대해 증가해 레버리지가 레버리지를 낳는다는 것을 구조 안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5299
theorem systemCapacityBound_le_of_debt_le {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (c : Currency)
    (coef : ι → ι → ℤ) (ext : ι → ℤ) (debt₁ debt₂ : ι → ℤ) (j : ι)
    (hCoef : ∀ k ∈ S, 0 ≤ coef k j)
    (hDebt : ∀ k ∈ S, cur k = c → debt₁ k ≤ debt₂ k) :
    systemCapacityBound S cur c coef ext debt₁ j
      ≤ systemCapacityBound S cur c coef ext debt₂ j := by
  -- 부분합의 부등식을 `Finset.cons_induction` 으로 직접 세우고, 항마다 통화의 가드를 갈라 부채의
  -- 부등식에 음이 아닌 계수를 곱한다. `Finset.sum_le_sum` 과 `linarith` 를 쓰지 않는다.
  have sumLe : ∀ (s : Finset ι) (F G : ι → ℤ),
      (∀ i ∈ s, F i ≤ G i) → ∑ i ∈ s, F i ≤ ∑ i ∈ s, G i := by
    intro s F G h
    induction s using Finset.cons_induction with
    | empty => rw [Finset.sum_empty, Finset.sum_empty]
    | cons a t ha ih =>
        rw [Finset.sum_cons, Finset.sum_cons]
        exact add_le_add (h a (Finset.mem_cons_self a t))
          (ih fun i hi => h i (Finset.mem_cons_of_mem hi))
  unfold systemCapacityBound
  have hSum : ∑ k ∈ S, (if cur k = c then debt₁ k * coef k j else 0)
      ≤ ∑ k ∈ S, (if cur k = c then debt₂ k * coef k j else 0) := by
    refine sumLe _ _ _ fun k hk => ?_
    by_cases h : cur k = c
    · rw [if_pos h, if_pos h]
      exact Int.mul_le_mul_of_nonneg_right (hDebt k hk h) (hCoef k hk)
    · rw [if_neg h, if_neg h]
  omega

/--
계수가 음이 아니고 행 합이 스케일보다 작으면, 체계를 지키는 부채 벡터는 반대 방향의 부등식을 지키는 어느 벡터도 넘지 못한다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
계수가 전부 음이 아니고 그 통화의 투자자마다 행 합이 스케일보다 작은 체계에서, 투자자마다 부채에 스케일을 곱한 값이 상한을
넘지 않는 부채 벡터와 상한이 스케일을 곱한 값을 넘지 않는 벡터가 함께 서는데 어느 투자자에서 앞의 것이 뒤의 것보다 큰 배치가
관측되어야 한다. 두 부등식을 빼면 투자자마다 음의 몫에 스케일을 곱한 값이 음의 몫의 가중합 아래에 서고, 더하면 음의 몫의 합에
스케일을 곱한 값이 그 합에 스케일에서 하나를 뺀 값을 곱한 값 아래에 서므로 그 합이 영이다. 반증은 행 합의 조건이 깨진
배치에서 온다.

**가정과 그 배제 사례(T-4·T-5):** 가정을 전부 진술에 명시한다. 계수가 음이 아니라는 것과 그 통화의 투자자마다 행 합이 스케일에서
하나를 뺀 값을 넘지 않는다는 것과 두 벡터의 부등식이다. 행 합의 가정이 원편 각주 4 의 조건이며 원편의 식에서 따라 나오지
않는다(E-04 §11-2). 그 가정이 배제하는 자리는 부채청구권의 마진이 영이고 그 부채를 투자자들이 나누어 전부 보유한 배치이며, 원편이
마진이 줄어 그 배율이 단위행렬에 다가가면 체계의 부채수용력이 빠르게 오를 수 있다고 적는 극한이 그 자리다. 그 자리에서는 반대
방향의 부등식을 지키는 벡터가 없을 수 있다.

**T-3 분류:** 기여다. 원편의 역행렬 꼴이 드는 것, 곧 체계를 지키는 부채가 체계를 등식으로 푼 해를 넘지 못한다는 것을 해를 구하지
않고 구조 안의 명제로 드는 유일한 자리다(E-04 §11-3).
-/
-- DD:CF-5299
theorem le_of_systemCapacityBound {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (c : Currency)
    (coef : ι → ι → ℤ) (ext : ι → ℤ) (scale : ℤ) (debt cap : ι → ℤ)
    (hCoef : ∀ k ∈ S, ∀ j ∈ S, 0 ≤ coef k j)
    (hRow : ∀ k ∈ S, cur k = c → ∑ j ∈ S, (if cur j = c then coef k j else 0) ≤ scale - 1)
    (hDebt : ∀ j ∈ S, cur j = c → scale * debt j ≤ systemCapacityBound S cur c coef ext debt j)
    (hCap : ∀ j ∈ S, cur j = c → systemCapacityBound S cur c coef ext cap j ≤ scale * cap j) :
    ∀ j ∈ S, cur j = c → debt j ≤ cap j := by
  -- 그 통화의 투자자마다 음의 몫을 두고, 두 부등식을 빼서 한 자리의 부등식을 세운 뒤 투자자에 걸쳐
  -- 더한다. 이중합의 교환과 부분합의 부등식과 한 항의 상계를 색인의 귀납으로 직접 세우며, 유한집합의
  -- 거름과 교환의 보조정리와 `linarith` 와 전면 `simp` 를 쓰지 않는다. 거름의 보조정리가 선택공리를
  -- 끌어오는 것이 핀된 판에서 실측됐다.
  have sumLe : ∀ (s : Finset ι) (F G : ι → ℤ),
      (∀ i ∈ s, F i ≤ G i) → ∑ i ∈ s, F i ≤ ∑ i ∈ s, G i := by
    intro s F G h
    induction s using Finset.cons_induction with
    | empty => rw [Finset.sum_empty, Finset.sum_empty]
    | cons a t ha ih =>
        rw [Finset.sum_cons, Finset.sum_cons]
        exact add_le_add (h a (Finset.mem_cons_self a t))
          (ih fun i hi => h i (Finset.mem_cons_of_mem hi))
  have sumNonneg : ∀ (s : Finset ι) (F : ι → ℤ), (∀ i ∈ s, 0 ≤ F i) → 0 ≤ ∑ i ∈ s, F i := by
    intro s F h
    induction s using Finset.cons_induction with
    | empty => rw [Finset.sum_empty]
    | cons a t ha ih =>
        rw [Finset.sum_cons]
        have h1 := h a (Finset.mem_cons_self a t)
        have h2 := ih fun i hi => h i (Finset.mem_cons_of_mem hi)
        omega
  have singleLe : ∀ (s : Finset ι) (F : ι → ℤ), (∀ i ∈ s, 0 ≤ F i) →
      ∀ j ∈ s, F j ≤ ∑ i ∈ s, F i := by
    intro s F h
    induction s using Finset.cons_induction with
    | empty => intro j hj; exact absurd hj (Finset.notMem_empty j)
    | cons a t ha ih =>
        intro j hj
        rw [Finset.sum_cons]
        have hrest := sumNonneg t F (fun i hi => h i (Finset.mem_cons_of_mem hi))
        rcases Finset.mem_cons.mp hj with hja | hjt
        · subst hja
          omega
        · have := ih (fun i hi => h i (Finset.mem_cons_of_mem hi)) j hjt
          have ha0 := h a (Finset.mem_cons_self a t)
          omega
  have sumComm : ∀ (s t : Finset ι) (F : ι → ι → ℤ),
      ∑ j ∈ s, ∑ k ∈ t, F k j = ∑ k ∈ t, ∑ j ∈ s, F k j := by
    intro s t F
    induction s using Finset.cons_induction with
    | empty =>
        rw [Finset.sum_empty]
        have h0 : ∀ k ∈ t, ∑ j ∈ (∅ : Finset ι), F k j = 0 := fun k _ => Finset.sum_empty
        rw [Finset.sum_congr rfl h0, Finset.sum_const_zero]
    | cons b u hb ih =>
        rw [Finset.sum_cons, ih]
        have h1 : ∀ k ∈ t, ∑ j ∈ Finset.cons b u hb, F k j = F k b + ∑ j ∈ u, F k j :=
          fun k _ => Finset.sum_cons hb
        rw [Finset.sum_congr rfl h1, Finset.sum_add_distrib]
  -- 음의 몫. 그 통화의 투자자에서만 서고 다른 투자자에서는 영이다.
  let n : ι → ℤ := fun j =>
    if cur j = c then (if cap j - debt j < 0 then -(cap j - debt j) else 0) else 0
  have hn0 : ∀ j, 0 ≤ n j := by
    intro j
    show 0 ≤ (if cur j = c then (if cap j - debt j < 0 then -(cap j - debt j) else 0) else 0)
    by_cases h : cur j = c
    · rw [if_pos h]
      by_cases hd : cap j - debt j < 0
      · rw [if_pos hd]
        omega
      · rw [if_neg hd]
    · rw [if_neg h]
  -- 열의 통화 가드를 계수에 접은 값. 행 합의 가정이 그 통화의 열만 더하므로 그 꼴에 맞춘다.
  let col : ι → ι → ℤ := fun k j => if cur j = c then coef k j else 0
  -- 한 자리의 부등식. 그 통화의 투자자에서는 두 부등식을 빼서 얻고, 다른 투자자에서는 왼쪽이 영이다.
  have hloc : ∀ j ∈ S, scale * n j ≤ ∑ k ∈ S, n k * col k j := by
    intro j hj
    have hRHS0 : 0 ≤ ∑ k ∈ S, n k * col k j := by
      refine sumNonneg _ _ fun k hk => Int.mul_nonneg (hn0 k) ?_
      show 0 ≤ (if cur j = c then coef k j else 0)
      by_cases h : cur j = c
      · rw [if_pos h]
        exact hCoef k hk j hj
      · rw [if_neg h]
    by_cases hcj : cur j = c
    · have hx := hDebt j hj hcj
      have hy := hCap j hj hcj
      unfold systemCapacityBound at hx hy
      have hdiff : ∑ k ∈ S, (if cur k = c then (cap k - debt k) * coef k j else 0)
          ≤ scale * (cap j - debt j) := by
        have e1 : ∑ k ∈ S, (if cur k = c then (cap k - debt k) * coef k j else 0)
            = ∑ k ∈ S, (if cur k = c then cap k * coef k j else 0)
              - ∑ k ∈ S, (if cur k = c then debt k * coef k j else 0) := by
          rw [← Finset.sum_sub_distrib]
          refine Finset.sum_congr rfl fun k _ => ?_
          by_cases h : cur k = c
          · rw [if_pos h, if_pos h, if_pos h]
            ring
          · rw [if_neg h, if_neg h, if_neg h]
            ring
        have e2 : scale * (cap j - debt j) = scale * cap j - scale * debt j := by ring
        rw [e1, e2]
        omega
      have hneg : ∑ k ∈ S, (if cur k = c then (-(cap k - debt k)) * coef k j else 0)
          = -(∑ k ∈ S, (if cur k = c then (cap k - debt k) * coef k j else 0)) := by
        rw [← Finset.sum_neg_distrib]
        refine Finset.sum_congr rfl fun k _ => ?_
        by_cases h : cur k = c
        · rw [if_pos h, if_pos h]
          ring
        · rw [if_neg h, if_neg h]
          ring
      have hbound : ∑ k ∈ S, (if cur k = c then (-(cap k - debt k)) * coef k j else 0)
          ≤ ∑ k ∈ S, n k * col k j := by
        refine sumLe _ _ _ fun k hk => ?_
        show (if cur k = c then (-(cap k - debt k)) * coef k j else 0)
          ≤ (if cur k = c then (if cap k - debt k < 0 then -(cap k - debt k) else 0) else 0)
            * (if cur j = c then coef k j else 0)
        rw [if_pos hcj]
        by_cases h : cur k = c
        · rw [if_pos h, if_pos h]
          refine Int.mul_le_mul_of_nonneg_right ?_ (hCoef k hk j hj)
          by_cases hd : cap k - debt k < 0
          · rw [if_pos hd]
          · rw [if_neg hd]
            omega
        · rw [if_neg h, if_neg h, Int.zero_mul]
      show scale * (if cur j = c then (if cap j - debt j < 0 then -(cap j - debt j) else 0) else 0)
        ≤ _
      rw [if_pos hcj]
      by_cases hd : cap j - debt j < 0
      · rw [if_pos hd, Int.mul_neg]
        rw [hneg] at hbound
        omega
      · rw [if_neg hd, Int.mul_zero]
        exact hRHS0
    · show scale * (if cur j = c then (if cap j - debt j < 0 then -(cap j - debt j) else 0) else 0)
        ≤ _
      rw [if_neg hcj, Int.mul_zero]
      exact hRHS0
  -- 투자자에 걸쳐 더하고 이중합을 바꾸어 행 합의 가정을 건다. 다른 통화의 투자자는 음의 몫이 영이다.
  have hsum : scale * ∑ j ∈ S, n j ≤ (scale - 1) * ∑ j ∈ S, n j := by
    calc scale * ∑ j ∈ S, n j = ∑ j ∈ S, scale * n j := Finset.mul_sum _ _ _
      _ ≤ ∑ j ∈ S, ∑ k ∈ S, n k * col k j := sumLe _ _ _ hloc
      _ = ∑ k ∈ S, ∑ j ∈ S, n k * col k j := sumComm S S (fun k j => n k * col k j)
      _ = ∑ k ∈ S, n k * ∑ j ∈ S, col k j :=
          Finset.sum_congr rfl (fun k _ => (Finset.mul_sum _ _ _).symm)
      _ ≤ ∑ k ∈ S, n k * (scale - 1) := by
          refine sumLe _ _ _ fun k hk => ?_
          by_cases hck : cur k = c
          · exact Int.mul_le_mul_of_nonneg_left (hRow k hk hck) (hn0 k)
          · have hz : n k = 0 := by
              show (if cur k = c then (if cap k - debt k < 0 then -(cap k - debt k) else 0)
                else 0) = 0
              rw [if_neg hck]
            rw [hz, Int.zero_mul, Int.zero_mul]
      _ = (scale - 1) * ∑ j ∈ S, n j := by
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl (fun k _ => by ring)
  have hN : ∑ j ∈ S, n j ≤ 0 := by
    have e : (scale - 1) * ∑ j ∈ S, n j = scale * ∑ j ∈ S, n j - ∑ j ∈ S, n j := by ring
    rw [e] at hsum
    omega
  -- 음의 몫의 합이 영 이하이고 항이 음이 아니므로 그 통화의 투자자마다 음의 몫이 영이다.
  intro j hj hcj
  have hnj := singleLe S n (fun i _ => hn0 i) j hj
  have hz : n j = 0 := le_antisymm (by omega) (hn0 j)
  have hz' : (if cap j - debt j < 0 then -(cap j - debt j) else 0) = 0 := by
    have hn : n j = (if cap j - debt j < 0 then -(cap j - debt j) else 0) := by
      show (if cur j = c then (if cap j - debt j < 0 then -(cap j - debt j) else 0) else 0) = _
      rw [if_pos hcj]
    rw [← hn]
    exact hz
  by_cases hd : cap j - debt j < 0
  · rw [if_pos hd] at hz'
    omega
  · omega

/--
외생 항이 큰 체계의 반대 부등식을 지키는 벡터는 외생 항이 작은 체계를 지키는 부채 벡터보다 작지 않다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
비교 정리의 조건이 서고 그 통화의 투자자마다 외생 항이 늘거나 그대로인데, 외생 항이 작은 체계를 지키는 부채 벡터가 어느
투자자에서 외생 항이 큰 체계의 반대 부등식을 지키는 벡터보다 큰 배치가 관측되어야 한다. 외생 항이 늘면 작은 쪽의 체계를 지키는
벡터가 큰 쪽의 체계도 지키므로 그런 배치가 설 수 없고, 반증은 비교 정리의 조건이 깨진 배치에서 온다.

**가정과 그 배제 사례(T-4·T-5):** 외생 항이 큰 체계에 비교 정리의 가정을 걸고, 그 통화의 투자자마다 외생 항이 늘거나 그대로라는
가정을 더해 진술에 명시한다. 외생 항의 가정이 배제하는 자리는 자본청구권과 외부 자산의 값이 내린 배치이며, 그 자리에서는 체계의
해가 작아질 수 있다.

**T-3 분류:** 기여다. 원편이 체계의 부채수용력이 자산의 시장 가격에 대해 증가한다고 적는 것을 구조 안의 명제로 드는 유일한
자리다(E-04 §11-3). 해가 두 부등식을 함께 지키므로, 외생 항이 커질 때 해가 작아지지 않는다는 것이 이 진술의 특수한 경우다.
-/
-- DD:CF-5299
theorem le_of_systemCapacityBound_of_ext_le {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (c : Currency)
    (coef : ι → ι → ℤ) (ext₁ ext₂ : ι → ℤ) (scale : ℤ) (debt cap : ι → ℤ)
    (hCoef : ∀ k ∈ S, ∀ j ∈ S, 0 ≤ coef k j)
    (hRow : ∀ k ∈ S, cur k = c → ∑ j ∈ S, (if cur j = c then coef k j else 0) ≤ scale - 1)
    (hExt : ∀ j ∈ S, cur j = c → ext₁ j ≤ ext₂ j)
    (hDebt : ∀ j ∈ S, cur j = c → scale * debt j ≤ systemCapacityBound S cur c coef ext₁ debt j)
    (hCap : ∀ j ∈ S, cur j = c → systemCapacityBound S cur c coef ext₂ cap j ≤ scale * cap j) :
    ∀ j ∈ S, cur j = c → debt j ≤ cap j := by
  -- 외생 항이 작은 체계를 지키는 벡터가 큰 체계도 지킨다는 것을 보이고 비교 정리를 건다.
  refine le_of_systemCapacityBound S cur c coef ext₂ scale debt cap hCoef hRow ?_ hCap
  intro j hj hcj
  have h := hDebt j hj hcj
  have he := hExt j hj hcj
  unfold systemCapacityBound at h ⊢
  omega

/--
계수가 큰 체계의 반대 부등식을 지키는 벡터는 계수가 작은 체계를 지키는 음이 아닌 부채 벡터보다 작지 않다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
큰 계수의 체계에 비교 정리의 조건이 서고 계수마다 작은 쪽이 큰 쪽을 넘지 않는데, 작은 계수의 체계를 지키는 음이 아닌 부채
벡터가 어느 투자자에서 큰 계수의 체계의 반대 부등식을 지키는 벡터보다 큰 배치가 관측되어야 한다. 부채가 음이 아니면 계수가
커질 때 상한이 줄지 않아 작은 쪽의 체계를 지키는 벡터가 큰 쪽의 체계도 지키므로 그런 배치가 설 수 없고, 반증은 음의 부채를
지닌 배치에서 온다.

**가정과 그 배제 사례(T-4·T-5):** 큰 계수의 체계에 비교 정리의 가정을 걸고, 계수마다 작은 쪽이 큰 쪽을 넘지 않는다는 것과 작은
계수의 체계를 지키는 부채 벡터가 그 통화의 투자자마다 음이 아니라는 것을 더해 진술에 명시한다. 부채가 음이 아니라는 가정이
배제하는 자리는 외생 항이 공매도로 음이 되어 체계를 지키는 벡터의 칸이 음인 배치이며(E-04 §2-1), 그 자리에서는 계수가 커질 때
상한이 오히려 준다.

**T-3 분류:** 기여다. 원편이 마진이 내리면 레버리지가 체계를 지나며 곱해져 총 부채수용력에 더 큰 영향을 준다고 적는 방향을 구조
안의 명제로 드는 유일한 자리다(E-04 §11-3). 부채청구권의 마진이 내리면 1 에서 마진을 뺀 배율이 커져 계수가 커진다.
-/
-- DD:CF-5299
theorem le_of_systemCapacityBound_of_coef_le {ι Currency : Type} [DecidableEq Currency]
    (S : Finset ι) (cur : ι → Currency) (c : Currency)
    (coef₁ coef₂ : ι → ι → ℤ) (ext : ι → ℤ) (scale : ℤ) (debt cap : ι → ℤ)
    (hCoef : ∀ k ∈ S, ∀ j ∈ S, 0 ≤ coef₂ k j)
    (hRow : ∀ k ∈ S, cur k = c → ∑ j ∈ S, (if cur j = c then coef₂ k j else 0) ≤ scale - 1)
    (hLe : ∀ k ∈ S, ∀ j ∈ S, coef₁ k j ≤ coef₂ k j)
    (hNonneg : ∀ k ∈ S, cur k = c → 0 ≤ debt k)
    (hDebt : ∀ j ∈ S, cur j = c → scale * debt j ≤ systemCapacityBound S cur c coef₁ ext debt j)
    (hCap : ∀ j ∈ S, cur j = c → systemCapacityBound S cur c coef₂ ext cap j ≤ scale * cap j) :
    ∀ j ∈ S, cur j = c → debt j ≤ cap j := by
  -- 작은 계수의 체계를 지키는 음이 아닌 벡터가 큰 계수의 체계도 지킨다는 것을 항마다의 단조로 보이고
  -- 비교 정리를 건다. 부분합의 부등식을 `Finset.cons_induction` 으로 직접 세운다.
  have sumLe : ∀ (s : Finset ι) (F G : ι → ℤ),
      (∀ i ∈ s, F i ≤ G i) → ∑ i ∈ s, F i ≤ ∑ i ∈ s, G i := by
    intro s F G h
    induction s using Finset.cons_induction with
    | empty => rw [Finset.sum_empty, Finset.sum_empty]
    | cons a t ha ih =>
        rw [Finset.sum_cons, Finset.sum_cons]
        exact add_le_add (h a (Finset.mem_cons_self a t))
          (ih fun i hi => h i (Finset.mem_cons_of_mem hi))
  refine le_of_systemCapacityBound S cur c coef₂ ext scale debt cap hCoef hRow ?_ hCap
  intro j hj hcj
  have h := hDebt j hj hcj
  unfold systemCapacityBound at h ⊢
  have hS : ∑ k ∈ S, (if cur k = c then debt k * coef₁ k j else 0)
      ≤ ∑ k ∈ S, (if cur k = c then debt k * coef₂ k j else 0) := by
    refine sumLe _ _ _ fun k hk => ?_
    by_cases hck : cur k = c
    · rw [if_pos hck, if_pos hck]
      exact Int.mul_le_mul_of_nonneg_left (hLe k hk j hj) (hNonneg k hk hck)
    · rw [if_neg hck, if_neg hck]
  omega

end CrisisFramework.Accounting
