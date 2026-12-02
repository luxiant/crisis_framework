/-
정의층 — 몫의 아래 경계로 센 번짐과 절단이 참 몫으로 센 번짐과 절단의 아래 경계라는 것

규율: L-9(import 방향은 단방향), L-10(무차원 + 시점 인덱스 `ℕ`), A-1(`axiom` 금지), A-8(변이 검사),
      C-1·C-2(`noncomputable` 과 `Classical` 금지), C-9(전면 `simp` 금지), D-1(docstring), T-2(반증 조건),
      T-3(분류), T-4·T-5(가정의 명시와 배제 사례).

**이 파일은 선언을 새로 세우지 않고 정리만 둔다.** 번짐의 셈은 `OwnershipReach` 가 세웠고 절단은 `SanctionCut` 이
세웠다. 이 파일은 그 셈을 공표된 몫의 아래 경계로 돌렸을 때 그 판정이 참 몫으로 돌린 판정의 아래 경계인지를 묻는다.

**아래 경계의 망은 간선의 색인과 보유자와 발행 주체가 참 망과 같고 몫만 작거나 같은 망이다.** 공표된 소유 자료가 몫의
하단을 드는 자리에서 그 하단으로 망을 세워 셈을 돌리면, 그 망에서 선 받침과 도출과 증서와 사슬이 참 망에서도 서는가가
이 파일의 물음이다. 그 물음이 서려면 공표의 간선이 참 망의 간선과 하나씩 맞아야 하며, 관측층이 경로마다 직접 보유를
가르는가와 그 몫이 발행 자본에 대한 몫인가를 칸으로 묻는 것이 그 맞음을 묻는 것이다.

**연산의 법칙을 진술문의 가정으로 든다.** 이 층의 수 체계가 매개변수이고 연산 구조가 법칙을 들지 않으므로, 덧셈과
곱셈이 이하의 비교에 대해 단조라는 것과 문턱을 넘는 몫보다 크거나 같은 몫도 문턱을 넘는다는 것을 정리마다 가정으로
받는다. `OwnershipReach` 에서 셈을 맞대는 정리들이 곱의 법칙을 가정으로 받은 선례를 따른다.

**한 사람의 셈에는 아래 경계의 망과 다른 길이 하나 더 있다.** 영국 회사 등록소의 등록부는 직접과 간접을 한 구간으로
합치므로 간선마다의 몫을 내지 않고(E-131 §7-3), 한 회사의 등록부가 사슬의 가장 가까운 등록 대상 관련 법인에서 멈추고 그
위의 보유자는 그 법인의 등록부에 선다(E-132 §5-1). 그래서 한 법인을 거쳐 보유하는 사람의 증서를 그 법인의 받침에 과반
지분을 이어 붙여 세우는 정리를 함께 둔다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import CrisisFramework.Definition.SanctionCut

namespace CrisisFramework.Definition

/--
받치는 간선 열의 몫의 합이 아래 경계의 망에서 서면 참 망에서도 서고 그 합 이상이다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 열의 간선마다 아래 경계의 몫이 참 몫 이하인데, 그 열의 몫의 합이 아래 경계의 망에서는 서고 참 망에서는 서지 않거나
아래 경계의 합보다 작아야 한다. 그 관측은 덧셈이 이하의 비교에 대해 단조가 아니라는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 덧셈이 두 인자에서 이하의 비교에 대해 단조라는 것을 진술문의 인자로 두고, 그 열의
간선마다 아래 경계의 몫이 참 몫 이하라는 것을 결론의 전제로 둔다. 앞의 가정이 배제하는 것은 이하의 비교가 덧셈과 맞물리지
않는 연산 구조이며, 몫을 축척된 정수로 두고 덧셈과 비교를 정수의 것으로 두면 그 가정이 선다.

**T-3 분류:** 보조 보정이다. 그 진술이 아래의 받침 정리의 단계이고, 그 단계가 홀로 구조 안의 명제로 드는 몫을 번짐의
아래 경계를 드는 정리가 함께 든다.
-/
-- DD:CF-5337
theorem StakeNet.supportSum_le_of_lowerBound {EIdx Entity Num Lvl : Type} (ops : Ops Num Lvl)
    (L N : StakeNet EIdx Entity Num)
    (hadd : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.add a b) (ops.add a' b') = true) :
    ∀ (ks : List EIdx), (∀ k ∈ ks, ops.le (L.assign k).share (N.assign k).share = true) →
      ∀ a, StakeNet.supportSum ops L ks = some a →
        ∃ b, StakeNet.supportSum ops N ks = some b ∧ ops.le a b = true := by
  -- 열의 길이로 귀납한다. 한 원소의 열은 그 간선의 몫이고, 더 긴 열은 머리 간선의 몫과 꼬리의 합을
  -- 더한 것이므로 덧셈의 단조가 두 부등식을 하나로 묶는다.
  intro ks
  induction ks with
  | nil => intro _ a h; simp only [StakeNet.supportSum, reduceCtorEq] at h
  | cons k ks ih =>
    intro hle a h
    cases ks with
    | nil =>
      simp only [StakeNet.supportSum, Option.some.injEq] at h
      subst h
      exact ⟨_, rfl, hle k (List.mem_cons_self ..)⟩
    | cons k' ks' =>
      have hrest : ∀ j ∈ k' :: ks', ops.le (L.assign j).share (N.assign j).share = true :=
        fun j hj => hle j (List.mem_cons_of_mem _ hj)
      simp only [StakeNet.supportSum] at h ⊢
      cases hs : StakeNet.supportSum ops L (k' :: ks') with
      | none => rw [hs] at h; simp only [Option.map_none, reduceCtorEq] at h
      | some s =>
        rw [hs] at h
        simp only [Option.map_some, Option.some.injEq] at h
        obtain ⟨t, ht, hst⟩ := ih hrest s hs
        rw [ht]
        exact ⟨_, rfl, h ▸ hadd _ _ _ _ (hle k (List.mem_cons_self ..)) hst⟩

/--
아래 경계의 망에서 한 주체를 문턱 위로 받치는 간선 열은 참 망에서도 그 주체를 받친다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
간선의 색인과 보유자와 발행 주체가 같고 몫만 작거나 같은 두 망에서, 자격이 넓어지는 쪽으로 옮겨도 아래 경계의 망에서
받치는 열이 참 망에서는 받치지 않아야 한다. 그 관측은 몫의 합이 문턱을 넘는다는 판정이 몫을 늘리면 거짓이 될 수 있다는
뜻이며, 그러면 공표된 하단으로 센 받침이 참 받침의 아래 경계가 아니게 된다.

**가정과 그 배제 사례(T-4·T-5):** 두 망의 색인이 같다는 것과 간선마다 보유자와 발행 주체가 같고 몫이 작거나 같다는
것과, 아래 경계 쪽의 자격이 참 쪽의 자격을 함의한다는 것과, 덧셈의 단조와 문턱을 넘는 몫보다 크거나 같은 몫도 문턱을
넘는다는 것을 진술문의 인자로 둔다. 간선의 맞음이 배제하는 것은 공표가 직접과 간접을 합친 보유를 한 간선으로 드는
자리이며, 영국 회사 등록소의 등록부가 그 부류다(E-131 §7-3). 비교의 가정이 배제하는 것은 미만과 이하가 이행하지 않는
연산 구조다.

**T-3 분류:** 보조 보정이다. 그 진술이 번짐의 아래 경계를 드는 정리의 단계이고, 그 단계가 홀로 드는 몫을 그 정리가 함께
든다.
-/
-- DD:CF-5337
theorem StakeNet.supports_of_lowerBound {EIdx Entity Num Lvl : Type} [DecidableEq EIdx]
    [DecidableEq Entity] (ops : Ops Num Lvl) (L N : StakeNet EIdx Entity Num) (θ : Num)
    (eligL eligN : Entity → Bool) (e : Entity) (ks : List EIdx)
    (hidx : L.index = N.index)
    (hedge : ∀ k ∈ N.index, (L.assign k).holder = (N.assign k).holder ∧
      (L.assign k).issuer = (N.assign k).issuer ∧
      ops.le (L.assign k).share (N.assign k).share = true)
    (helig : ∀ h, eligL h = true → eligN h = true)
    (hadd : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.add a b) (ops.add a' b') = true)
    (hlt : ∀ a b, ops.lt θ a = true → ops.le a b = true → ops.lt θ b = true)
    (hs : L.supports ops θ eligL e ks = true) : N.supports ops θ eligN e ks = true := by
  -- 열의 간선이 서로 다르다는 것은 그대로 옮기고, 간선마다 색인과 자격과 발행 주체를 두 망의 맞음으로
  -- 옮기며, 몫의 합은 앞 정리로 참 망의 합 이상이 되므로 비교의 가정이 문턱을 넘는 것을 옮긴다.
  simp only [StakeNet.supports, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hs ⊢
  obtain ⟨⟨hnd, hall⟩, hsum⟩ := hs
  have hall' : ∀ k ∈ ks,
      k ∈ N.index ∧ eligN (N.assign k).holder = true ∧ (N.assign k).issuer = e := by
    intro k hk
    obtain ⟨⟨hkL, hel⟩, hiss⟩ := hall k hk
    have hkN : k ∈ N.index := hidx ▸ hkL
    obtain ⟨hh, hi, _⟩ := hedge k hkN
    exact ⟨hkN, helig _ (hh ▸ hel), hi ▸ hiss⟩
  have hle : ∀ k ∈ ks, ops.le (L.assign k).share (N.assign k).share = true :=
    fun k hk => (hedge k (hall' k hk).1).2.2
  refine ⟨⟨hnd, fun k hk => ⟨⟨(hall' k hk).1, (hall' k hk).2.1⟩, (hall' k hk).2.2⟩⟩, ?_⟩
  cases hL : StakeNet.supportSum ops L ks with
  | none =>
    rw [hL] at hsum
    exact absurd hsum (by simp only [Bool.false_eq_true, not_false_eq_true])
  | some a =>
    rw [hL] at hsum
    obtain ⟨b, hb, hab⟩ := StakeNet.supportSum_le_of_lowerBound ops L N hadd ks hle a hL
    rw [hb]
    exact hlt a b hsum hab

/--
아래 경계의 망에서 옳은 걸린 자들의 합산의 도출은 참 망에서도 옳다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
간선의 색인과 보유자와 발행 주체가 같고 몫만 작거나 같은 두 망에서, 아래 경계의 망에서 옳은 도출이 참 망에서 옳지 않아야
한다. 그 관측은 걸린 자들의 합산이 몫을 늘리면 앞서 걸린 주체를 놓칠 수 있다는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 받침 정리의 가정에서 자격의 함의를 뺀 것을 진술문의 인자로 둔다. 도출의 항마다 자격이
열거의 구성원임과 앞선 항의 주체로 같은 꼴이므로 그 함의가 저절로 선다. 배제하는 것은 받침 정리와 같다.

**T-3 분류:** 보조 보정이다. 그 진술이 번짐의 아래 경계를 드는 정리의 단계이고, 그 단계가 홀로 드는 몫을 그 정리가 함께
든다.
-/
-- DD:CF-5337
theorem StakeNet.pooledValid_of_lowerBound {EIdx Entity Num Lvl : Type} [DecidableEq EIdx]
    [DecidableEq Entity] (ops : Ops Num Lvl) (L N : StakeNet EIdx Entity Num) (θ : Num)
    (D : Designation Entity)
    (hidx : L.index = N.index)
    (hedge : ∀ k ∈ N.index, (L.assign k).holder = (N.assign k).holder ∧
      (L.assign k).issuer = (N.assign k).issuer ∧
      ops.le (L.assign k).share (N.assign k).share = true)
    (hadd : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.add a b) (ops.add a' b') = true)
    (hlt : ∀ a b, ops.lt θ a = true → ops.le a b = true → ops.lt θ b = true) :
    ∀ (d : List (Entity × List EIdx)) (prior : List Entity),
      L.pooledValid ops θ D prior d = true → N.pooledValid ops θ D prior d = true := by
  -- 도출의 길이로 귀납하며, 항마다 받침 정리를 같은 자격으로 부르고 앞선 항의 주체를 하나씩 더한다.
  intro d
  induction d with
  | nil => intro prior _; rfl
  | cons x rest ih =>
    intro prior h
    obtain ⟨e, ks⟩ := x
    simp only [StakeNet.pooledValid, Bool.and_eq_true] at h ⊢
    exact ⟨StakeNet.supports_of_lowerBound ops L N θ _ _ e ks hidx hedge (fun _ h => h) hadd hlt
      h.1, ih _ h.2⟩

/--
과반 지분의 관계가 넓어지면 그 관계로 선 사슬이 넓은 관계에서도 선다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
좁은 관계의 모든 쌍이 넓은 관계에 드는데, 좁은 관계로 선 과반 지분의 사슬이 넓은 관계에서 서지 않아야 한다. 그 관측은
사슬의 판정이 고리마다의 관계에만 기대지 않는다는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 좁은 관계가 넓은 관계에 든다는 것을 진술문의 인자로 둔다. 그 가정이 배제하는 것은
아래 경계 쪽이 과반 지분이라고 적은 쌍이 참 관계에서 과반 지분이 아닌 자리다. 공표된 자료에서 과반 지분을 읽을 때 그
자료가 그 관계를 아래 경계로 내는지는 관측층의 소유 자료 경로가 칸으로 묻는다.

**T-3 분류:** 보조 보정이다. 그 진술이 한 사람의 증서를 옮기는 정리의 단계이고, 그 단계가 홀로 드는 몫을 그 정리가 함께
든다.
-/
-- DD:CF-5337
theorem majorityChain_mono {Entity : Type} (mL mN : Entity → Entity → Bool)
    (hm : ∀ a b, mL a b = true → mN a b = true) :
    ∀ (qs : List Entity) (a : Entity), majorityChain mL a qs = true →
      majorityChain mN a qs = true := by
  -- 사슬의 길이로 귀납하며 고리마다 관계의 함의를 부른다.
  intro qs
  induction qs with
  | nil => intro a _; rfl
  | cons q qs ih =>
    intro a h
    simp only [majorityChain, Bool.and_eq_true] at h ⊢
    exact ⟨hm _ _ h.1, ih q h.2⟩

/--
아래 경계의 망에서 한 사람의 과반 지분 사슬로 선 증서는 참 망에서도 그 주체를 받친다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
간선이 맞고 몫만 작거나 같은 두 망과 넓어지는 과반 지분과 공동 약정의 관계에서, 아래 경계 쪽에서 선 증서가 참 쪽에서 그
주체를 받치지 않아야 한다. 그 관측은 한 사람의 셈이 몫과 관계를 늘리면 거짓이 될 수 있다는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 받침 정리의 망과 연산의 가정에 더해, 아래 경계 쪽의 과반 지분과 공동 약정의 관계가 참
쪽의 관계에 든다는 것을 진술문의 인자로 둔다. 배제하는 것은 받침 정리와 과반 지분의 사슬 정리가 배제하는 것이다.

**T-3 분류:** 보조 보정이다. 그 진술이 번짐의 아래 경계를 드는 정리의 단계이고, 그 단계가 홀로 드는 몫을 그 정리가 함께
든다.
-/
-- DD:CF-5337
theorem StakeNet.reachedByPerson_of_lowerBound {EIdx Entity Num Lvl : Type} [DecidableEq EIdx]
    [DecidableEq Entity] (ops : Ops Num Lvl) (L N : StakeNet EIdx Entity Num) (θ : Num)
    (D : Designation Entity) (mL mN jL jN : Entity → Entity → Bool)
    (certs : Finset (Entity × List (List Entity) × List EIdx)) (e : Entity)
    (hidx : L.index = N.index)
    (hedge : ∀ k ∈ N.index, (L.assign k).holder = (N.assign k).holder ∧
      (L.assign k).issuer = (N.assign k).issuer ∧
      ops.le (L.assign k).share (N.assign k).share = true)
    (hm : ∀ a b, mL a b = true → mN a b = true)
    (hj : ∀ a b, jL a b = true → jN a b = true)
    (hadd : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.add a b) (ops.add a' b') = true)
    (hlt : ∀ a b, ops.lt θ a = true → ops.le a b = true → ops.lt θ b = true)
    (h : L.reachedByPerson ops θ D mL jL certs e = true) :
    N.reachedByPerson ops θ D mN jN certs e = true := by
  -- 같은 증서를 그대로 들고, 사슬은 관계의 함의로, 받침은 받침 정리로 옮긴다. 자격은 사람과 공동 약정의
  -- 상대와 사슬의 끝의 셋이며 공동 약정의 함의만 쓰인다.
  simp only [StakeNet.reachedByPerson, decide_eq_true_eq] at h ⊢
  obtain ⟨c, hc, hl, hch, hs⟩ := h
  refine ⟨c, hc, hl, ?_, ?_⟩
  · simp only [List.all_eq_true] at hch ⊢
    exact fun ch hmem => majorityChain_mono mL mN hm ch c.1 (hch ch hmem)
  · refine StakeNet.supports_of_lowerBound ops L N θ _ _ e c.2.2 hidx hedge ?_ hadd hlt hs
    intro x hx
    simp only [Bool.or_eq_true, decide_eq_true_eq] at hx ⊢
    rcases hx with (hx | hx) | hx
    · exact Or.inl (Or.inl hx)
    · exact Or.inl (Or.inr (hj _ _ hx))
    · exact Or.inr hx

/--
아래 경계의 망에서 선 사슬 값은 참 망에서도 같은 머리와 꼬리로 서고 그 몫 이상이다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
간선이 맞고 몫만 작거나 같은 두 망에서, 아래 경계의 망에서 선 사슬 값이 참 망에서 서지 않거나 다른 머리와 꼬리로 서거나
그 몫보다 작아야 한다. 그 관측은 곱이 이하의 비교에 대해 단조가 아니라는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 두 망의 색인이 같고 간선이 맞는다는 것과, 곱셈이 두 인자에서 이하의 비교에 대해
단조라는 것을 진술문의 인자로 둔다. 곱의 가정이 배제하는 것은 몫이 음인 값을 받는 연산 구조이며, 거기서는 음의 인자를
곱하면 작은 몫이 큰 곱을 낼 수 있다. 몫이 영 이상이고 곱이 실제 곱이거나 그것을 몫의 눈금에 맞추어 내림한 값이면 그
가정이 선다.

**T-3 분류:** 보조 보정이다. 그 진술이 번짐의 아래 경계를 드는 정리의 단계이고, 그 단계가 홀로 드는 몫을 그 정리가 함께
든다.
-/
-- DD:CF-5337
theorem StakeNet.chainValue_of_lowerBound {EIdx Entity Num Lvl : Type} [DecidableEq EIdx]
    [DecidableEq Entity] (ops : Ops Num Lvl) (L N : StakeNet EIdx Entity Num)
    (hidx : L.index = N.index)
    (hedge : ∀ k ∈ N.index, (L.assign k).holder = (N.assign k).holder ∧
      (L.assign k).issuer = (N.assign k).issuer ∧
      ops.le (L.assign k).share (N.assign k).share = true)
    (hmul : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.mul a b) (ops.mul a' b') = true) :
    ∀ (p : List EIdx) (h i : Entity) (s : Num), L.chainValue ops p = some (h, i, s) →
      ∃ s', N.chainValue ops p = some (h, i, s') ∧ ops.le s s' = true := by
  -- 사슬의 길이로 귀납한다. 한 간선의 사슬은 그 간선의 맞음에서, 더 긴 사슬은 꼬리의 값과 머리 간선의
  -- 맞음에서 같은 머리와 꼬리가 나오고 곱의 단조가 몫의 부등식을 묶는다.
  intro p
  induction p with
  | nil => intro h i s hv; simp only [StakeNet.chainValue, reduceCtorEq] at hv
  | cons k ks ih =>
    intro h i s hv
    cases ks with
    | nil =>
      unfold StakeNet.chainValue at hv ⊢
      split at hv
      · rename_i hkL
        have hkN : k ∈ N.index := hidx ▸ hkL
        obtain ⟨hh, hi, hle⟩ := hedge k hkN
        simp only [Option.some.injEq, Prod.mk.injEq] at hv
        obtain ⟨rfl, rfl, rfl⟩ := hv
        rw [if_pos hkN, hh, hi]
        exact ⟨_, rfl, hle⟩
      · simp only [reduceCtorEq] at hv
    | cons k' ks' =>
      unfold StakeNet.chainValue at hv ⊢
      split at hv
      · rename_i hkL
        have hkN : k ∈ N.index := hidx ▸ hkL
        obtain ⟨hh, hi, hle⟩ := hedge k hkN
        rw [if_pos hkN]
        split at hv
        · simp only [reduceCtorEq] at hv
        · rename_i h' i' s' hrest
          obtain ⟨t, ht, hst⟩ := ih h' i' s' hrest
          rw [ht]
          split at hv
          · rename_i hiss
            simp only [Option.some.injEq, Prod.mk.injEq] at hv
            obtain ⟨rfl, rfl, rfl⟩ := hv
            dsimp only
            rw [← hi, if_pos hiss, hh]
            exact ⟨_, rfl, hmul _ _ _ _ hle hst⟩
          · simp only [reduceCtorEq] at hv
      · simp only [reduceCtorEq] at hv

/--
고른 셈마다 몫의 아래 경계로 센 번짐이 참 몫으로 센 번짐의 아래 경계다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
간선이 맞고 몫만 작거나 같은 두 망에서, 같은 기준과 열거와 사슬과 도출과 관계와 증서로 셈을 돌렸을 때 아래 경계의
망에서는 번짐이 서고 참 망에서는 서지 않아야 한다. 그 관측은 어느 셈에서 몫을 늘리면 번짐을 거둘 수 있다는 뜻이며,
그러면 공표된 하단으로 센 번짐이 참 번짐의 아래 경계라는 읽기가 그 셈에서 무너진다.

**가정과 그 배제 사례(T-4·T-5):** 두 망의 색인이 같고 간선이 맞는다는 것과, 덧셈과 곱셈의 단조와 기준의 문턱을 넘는
몫보다 크거나 같은 몫도 문턱을 넘는다는 것을 진술문의 인자로 둔다. 배제하는 것은 받침 정리와 사슬 값 정리가 배제하는
것이다. 열거되어 잘린 갈래와 대리의 갈래는 망을 읽지 않으므로 가정 없이 그대로 옮는다.

**T-3 분류:** 기여다. 공표된 몫의 하단으로 셈을 돌린 판정이 셈마다 참 판정의 아래 경계라는 것을 구조 안의 명제로
드는 유일한 자리이고, 관측층의 소유 자료 경로가 몫의 하단을 내는가와 직접 보유를 가르는가를 칸으로 묻는 까닭이 이
진술의 가정이다.
-/
-- DD:CF-5337
theorem StakeNet.reachesByCounting_of_lowerBound {EIdx Entity Num Lvl : Type} [DecidableEq EIdx]
    [DecidableEq Entity] (counting : OwnershipCounting) (ops : Ops Num Lvl)
    (L N : StakeNet EIdx Entity Num) (C : ReachCriteria Entity Num) (D : Designation Entity)
    (chains : Finset (List EIdx)) (derivations : Finset (List (Entity × List EIdx)))
    (majority jointWith : Entity → Entity → Bool)
    (certificates : Finset (Entity × List (List Entity) × List EIdx))
    (actingFor : Entity → Entity → Bool) (principals : Finset Entity) (e : Entity)
    (hidx : L.index = N.index)
    (hedge : ∀ k ∈ N.index, (L.assign k).holder = (N.assign k).holder ∧
      (L.assign k).issuer = (N.assign k).issuer ∧
      ops.le (L.assign k).share (N.assign k).share = true)
    (hadd : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.add a b) (ops.add a' b') = true)
    (hmul : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.mul a b) (ops.mul a' b') = true)
    (hlt : ∀ a b, ops.lt C.threshold a = true → ops.le a b = true →
      ops.lt C.threshold b = true)
    (h : L.reachesByCounting counting ops C D chains derivations majority jointWith certificates
      actingFor principals e = true) :
    N.reachesByCounting counting ops C D chains derivations majority jointWith certificates
      actingFor principals e = true := by
  -- 번짐의 논리합을 갈래로 나눈다. 열거와 대리의 갈래는 망을 읽지 않으므로 그대로 옮기고, 소유의 갈래는 셈마다
  -- 사슬 값 정리와 도출 정리와 증서 정리를 부른다.
  simp only [StakeNet.reachesByCounting, Bool.or_eq_true] at h ⊢
  rcases h with (h | h) | h
  · exact Or.inl (Or.inl h)
  · refine Or.inl (Or.inr ?_)
    cases counting with
    | chainProduct =>
      simp only [StakeNet.reachedByCounting, StakeNet.reachedByOwnership, Bool.and_eq_true,
        decide_eq_true_eq] at h ⊢
      obtain ⟨hest, p, hp, hq⟩ := h
      refine ⟨hest, p, hp, ?_⟩
      unfold StakeNet.chainQualifies at hq ⊢
      split at hq
      · simp only [Bool.false_eq_true] at hq
      · rename_i h0 i0 s0 hv
        obtain ⟨s', hv', hss⟩ := StakeNet.chainValue_of_lowerBound ops L N hidx hedge hmul p h0 i0 s0 hv
        rw [hv']
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hq ⊢
        exact ⟨hq.1, hlt _ _ hq.2 hss⟩
    | pooledWhole =>
      simp only [StakeNet.reachedByCounting, StakeNet.reachedByPooled, Bool.and_eq_true,
        decide_eq_true_eq] at h ⊢
      obtain ⟨hest, d, hd, hv, hmem⟩ := h
      exact ⟨hest, d, hd,
        StakeNet.pooledValid_of_lowerBound ops L N C.threshold D hidx hedge hadd hlt d [] hv, hmem⟩
    | personMajority =>
      simp only [StakeNet.reachedByCounting, Bool.and_eq_true] at h ⊢
      exact ⟨h.1, StakeNet.reachedByPerson_of_lowerBound ops L N C.threshold D majority majority
        jointWith jointWith certificates e hidx hedge (fun _ _ h => h) (fun _ _ h => h) hadd hlt h.2⟩
  · exact Or.inr h

/--
조치의 목록이 아래 경계의 망에서 한 주체의 변을 자르면 참 망에서도 자른다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
간선이 맞고 몫만 작거나 같은 두 망에서, 같은 조치와 구간과 갈래와 시점으로 판정했을 때 아래 경계의 망에서는 그 변이
잘리고 참 망에서는 잘리지 않아야 한다. 그 관측은 절단이 번짐의 아래 경계를 넘어 몫에 따로 기댄다는 뜻이며, 그러면 공표된
하단으로 센 절단이 잘렸다는 쪽의 아래 경계라는 읽기가 무너진다.

**가정과 그 배제 사례(T-4·T-5):** 번짐 정리와 같은 망과 연산의 가정을 진술문의 인자로 둔다. 조치의 구간과 갈래와 유예는
망을 읽지 않으므로 그대로 옮는다. 배제하는 것은 번짐 정리가 배제하는 것이다.

**T-3 분류:** 기여다. 제재 문면의 절단을 묻는 항의 조립이 아래 경계 함수에 거는 계약을, 그 함수가 공표된 하단의 망에서
절단을 돌린 판정일 때 이 층이 받친다는 것을 구조 안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5337
theorem cutByAnyMeasure_of_lowerBound {EIdx Entity Num Lvl Measure Target : Type}
    [DecidableEq EIdx] [DecidableEq Entity]
    (counting : OwnershipCounting) (ops : Ops Num Lvl) (L N : StakeNet EIdx Entity Num)
    (C : ReachCriteria Entity Num) (Dg : Designation Entity) (chains : Finset (List EIdx))
    (derivations : Finset (List (Entity × List EIdx))) (majority jointWith : Entity → Entity → Bool)
    (certificates : Finset (Entity × List (List Entity) × List EIdx))
    (actingFor : Entity → Entity → Bool) (principals : Finset Entity)
    (R : ProhibitionTiming Measure Target) (P : ProhibitedDealKind Measure)
    (ms : List Measure) (x : Target) (e : Entity) (t : ℕ) (k : NetworkKind)
    (hidx : L.index = N.index)
    (hedge : ∀ k ∈ N.index, (L.assign k).holder = (N.assign k).holder ∧
      (L.assign k).issuer = (N.assign k).issuer ∧
      ops.le (L.assign k).share (N.assign k).share = true)
    (hadd : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.add a b) (ops.add a' b') = true)
    (hmul : ∀ a a' b b', ops.le a a' = true → ops.le b b' = true →
      ops.le (ops.mul a b) (ops.mul a' b') = true)
    (hlt : ∀ a b, ops.lt C.threshold a = true → ops.le a b = true →
      ops.lt C.threshold b = true)
    (h : cutByAnyMeasure counting ops L C Dg chains derivations majority jointWith certificates
      actingFor principals R P ms x e t k = true) :
    cutByAnyMeasure counting ops N C Dg chains derivations majority jointWith certificates
      actingFor principals R P ms x e t k = true := by
  -- 조치의 목록에서 자르는 조치 하나를 꺼내 그 번짐을 번짐 정리로 옮기고, 갈래와 구간은 그대로 둔다.
  simp only [cutByAnyMeasure, List.any_eq_true] at h ⊢
  obtain ⟨m, hm, hcut⟩ := h
  refine ⟨m, hm, ?_⟩
  simp only [cutsEdgeAt, Bool.and_eq_true] at hcut ⊢
  exact ⟨⟨StakeNet.reachesByCounting_of_lowerBound counting ops L N C Dg chains derivations
    majority jointWith certificates actingFor principals e hidx hedge hadd hmul hlt hcut.1.1,
    hcut.1.2⟩, hcut.2⟩

/--
같은 망에서 자격이 넓어지면 한 주체를 받치는 간선 열이 그대로 받친다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
좁은 자격의 보유자가 모두 넓은 자격을 갖는데, 좁은 자격으로 받치는 열이 넓은 자격으로 받치지 않아야 한다. 그 관측은 받침의
판정이 자격을 넓히면 거짓이 될 수 있다는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 좁은 자격이 넓은 자격을 함의한다는 것을 진술문의 인자로 둔다. 배제하는 것은 자격이
보유자 밖의 무엇에 걸리는 판정이며, 받침의 판정이 자격을 보유자에게만 묻으므로 그 자리가 서지 않는다.

**T-3 분류:** 보조 보정이다. 그 진술이 과반 지분으로 증서를 이어 붙이는 정리의 단계이고, 그 단계가 홀로 드는 몫을 그 정리가
함께 든다.
-/
-- DD:CF-5337
theorem StakeNet.supports_mono_eligible {EIdx Entity Num Lvl : Type} [DecidableEq EIdx]
    [DecidableEq Entity] (ops : Ops Num Lvl) (N : StakeNet EIdx Entity Num) (θ : Num)
    (elig1 elig2 : Entity → Bool) (e : Entity) (ks : List EIdx)
    (helig : ∀ h, elig1 h = true → elig2 h = true)
    (hs : N.supports ops θ elig1 e ks = true) : N.supports ops θ elig2 e ks = true := by
  -- 받침의 세 조건 가운데 자격만 바뀌므로 간선마다 자격의 함의를 부른다.
  simp only [StakeNet.supports, Bool.and_eq_true, List.all_eq_true] at hs ⊢
  obtain ⟨⟨hnd, hall⟩, hsum⟩ := hs
  exact ⟨⟨hnd, fun k hk => ⟨⟨(hall k hk).1.1, helig _ (hall k hk).1.2⟩, (hall k hk).2⟩⟩, hsum⟩

/--
한 법인의 받침에 그 법인의 과반 지분을 이어 붙이면 그 법인을 거쳐 보유하는 열거된 사람의 증서가 선다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
열거된 사람이 한 법인의 과반 지분을 갖고 그 사람과 그 공동 약정의 상대와 그 법인과 그 법인의 과반 지분 사슬의 끝이 가진
간선이 한 주체를 문턱 위로 받치는데, 그 사람에서 그 법인을 거쳐 그 사슬로 이어지는 증서가 한 사람의 셈에서 그 주체를
받치지 않아야 한다. 그 관측은 한 사람의 셈이 과반 지분의 사슬을 이어 붙여 서지 않는다는 뜻이며, E-94 §4-2 가 영국 제재
규정의 부칙 1 에서 읽은 간접 보유의 규칙과 어긋난다.

**가정과 그 배제 사례(T-4·T-5):** 그 사람이 열거되었다는 것과 그 사람이 그 법인의 과반 지분을 갖는다는 것과, 그 법인에서
시작하는 사슬들이 과반 지분의 사슬이라는 것과, 그 사람과 그 공동 약정의 상대와 그 법인과 그 사슬의 끝이 보유한 간선 열이
그 주체를 문턱 위로 받친다는 것을 진술문의 인자로 둔다. 과반 지분의 가정이 배제하는 것은 그 사람이 과반에 못 미치는 몫으로
그 법인을 보유하는 자리이며, 영국 제재 규정이 간접 보유의 사슬을 고리마다 과반 지분으로 재므로(E-94 §4-2) 그 자리의 법인
보유는 그 셈이 애초에 그 사람의 보유로 세지 않는다.

**T-3 분류:** 기여다. 한 회사의 등록부가 사슬을 가장 가까운 등록 대상 관련 법인에서 멈출 때(E-132 §5-1), 그 법인의 등록부가
드는 과반 지분과 아래 회사의 등록부가 드는 그 법인의 보유를 이어 붙여 그 법인을 거쳐 보유하는 사람의 증서를 세운다는 것을
구조 안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5337
theorem StakeNet.reachedByPerson_of_majority_link {EIdx Entity Num Lvl : Type} [DecidableEq EIdx]
    [DecidableEq Entity] (ops : Ops Num Lvl) (N : StakeNet EIdx Entity Num) (θ : Num)
    (D : Designation Entity) (majority jointWith : Entity → Entity → Bool) (p b : Entity)
    (chs : List (List Entity)) (ks : List EIdx) (e : Entity)
    (hp : D.listedAnywhere p = true) (hpb : majority p b = true)
    (hch : chs.all (majorityChain majority b) = true)
    (hs : N.supports ops θ (fun h => decide (h = p) || jointWith p h || decide (h = b)
      || decide (∃ ch ∈ chs, ch.getLast? = some h)) e ks = true) :
    N.reachedByPerson ops θ D majority jointWith {(p, [b] :: chs.map (b :: ·), ks)} e = true := by
  -- 증서의 사슬은 그 법인 하나로 된 사슬과 그 법인을 앞에 붙인 사슬들이다. 앞의 것은 그 법인을 끝으로
  -- 두어 그 법인의 보유를 자격에 넣고, 뒤의 것은 사슬의 끝을 그대로 두어 그 끝의 보유를 자격에 넣는다.
  -- 그 사람과 그 공동 약정의 상대는 증서의 자격에 그대로 든다.
  simp only [StakeNet.reachedByPerson, decide_eq_true_eq]
  refine ⟨_, Finset.mem_singleton_self _, hp, ?_, ?_⟩
  · simp only [List.all_cons, List.all_map, majorityChain, hpb, Bool.and_true, Bool.true_and]
    simp only [List.all_eq_true, Function.comp_apply, majorityChain, hpb, Bool.true_and] at hch ⊢
    exact hch
  · exact StakeNet.supports_mono_eligible ops N θ _ _ e ks (fun x hx => by
      simp only [Bool.or_eq_true, decide_eq_true_eq] at hx ⊢
      rcases hx with ((rfl | hx) | rfl) | ⟨ch, hch, hlast⟩
      · exact Or.inl (Or.inl rfl)
      · exact Or.inl (Or.inr hx)
      · exact Or.inr ⟨[x], List.mem_cons_self .., rfl⟩
      · refine Or.inr ⟨b :: ch, List.mem_cons_of_mem _ (List.mem_map_of_mem hch), ?_⟩
        simp only [List.getLast?_cons, hlast, Option.getD_some]) hs

end CrisisFramework.Definition
