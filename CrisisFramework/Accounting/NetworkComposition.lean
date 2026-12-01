/-
회계층 — 한 망 위에서 청구권 여럿의 합성

규율: L-4(`ℝ` 금지), L-15(회계층은 `ℤ`), L-12(통화 간 환산 금지), L-9(import 방향은 단방향),
      A-1(`axiom` 금지), A-8(변이 검사), C-1·C-2(`noncomputable` 과 `Classical` 금지),
      C-9(전면 `simp` 금지), D-1·D-2(docstring 3항목), D-3(배제 사례는 실제 문면),
      D-7(용어집 선행 등록), T-2(반증 조건), T-3(기여 분류), T-4·T-5(가정의 명시와 그 배제 사례),
      T-6(존재 형태).

**이 파일이 세우는 것은 청구권 여럿을 한 망에서 합성하는 진술과 그 진술이 준거의 불일치로 막히는
자리다.** 신용장을 개설은행의 조건부 의무와 개설의뢰인의 상환 의무로 쪼개면 두 다리가 따로 서는데, 끝점과
통화와 금액이 맞으면 그 둘이 순포지션의 축에서 대금 청구권 하나와 같은 일을 한다.

**두 다리를 한 판정 아래에서 센다.** 결제한 개설인이 결제한 날보다 늦지 않게 개설의뢰인에게서 상환을
받으므로(E-122 §2-3) 두 다리가 개설은행의 결제라는 한 사건에 매이고, 이 파일은 그 둘을 신용장 묶음의
판정 하나가 함께 세게 한다. 대금 청구권은 기초 계약의 준거법 아래의 판정이 센다. 두 판정이 같으면
합성이 서고, 두 판정이 갈리면 합성이 서지 않는 배치가 두 방향으로 실재한다.

**법의 연결을 구조에 들이지 않는다.** 신용장의 교부가 지급 의무를 정지시키고 부도가 나면 통지를 거쳐
매수인에게 바로 청구한다는 미국 통일상법전의 문면과, 신용장을 조건부 지급으로 두고 매도인의 귀책과
소유권의 이전으로 갈래를 가르는 영국 판결이 같은 물음에 다르게 답한다(E-122 §3-1). 어느 한쪽의 규칙을
판정으로 세우면 그 불일치를 한 법역의 규칙으로 해소하게 되므로, 이 파일은 그 갈림을 문면으로 적는 데
그친다.

**관측층의 명세를 새로 두지 않는다.** 기초 계약의 준거법 아래의 판정을 내는 공시 경로가 없다는 것을 판정
준거의 공시 경로 파일이 `contract_law_verdict_observed_undetermined` 로 들고, 신용장 칸의 금액과 통화는
교역 금융의 공시 경로 파일이 다룬다.

**수 체계: `ℤ`.** 청구권의 금액이 그 시점의 판독에서 얻는 항이므로 기여의 정의가 환경을 받는다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import CrisisFramework.Accounting.NetPosition
import CrisisFramework.Definition.AdjudicationAuthority

open Finset
open CrisisFramework.Definition

namespace CrisisFramework.Accounting

/--
한 청구권이 한 당사자의 그 통화 순포지션에 더하는 값.

**대응 비형식 개념:** 그 청구권 하나가 그 당사자의 받을 것과 줄 것에 하는 일. 그 당사자가 권리자이면
평가한 금액을 더하고 의무자이면 같은 값을 빼며, 표시 통화가 그 통화가 아니면 아무것도 하지 않는다.
순포지션이 이 값을 청구권 집합 위에서 더한 것이다.

**이 정의가 배제하는 사례:**
신용장의 다리가 따로 대금을 치르는 것으로 읽는 자리. 개설은행의 확약만 세면 매도인이 받을 것과 개설은행이
줄 것이 서나 매수인 쪽은 움직이지 않으며, 개설의뢰인의 상환이 함께 서야 매수인 쪽이 움직인다. 결제한
개설인이 결제한 날보다 늦지 않게 개설의뢰인에게서 상환을 받으므로, 이 값은 다리를 따로 세고 두 다리의 짝은
합성의 정리가 든다.
조달처: E-122 §2-3 「개설의뢰인에 대한 상환 청구가 개설은행의 결제와 같은 사건에 매인다」

**기각한 대체 정의:**
기여를 순포지션의 피가수로만 두고 따로 세우지 않는 안. 그러면 청구권 하나가 하는 일을 드는 자리가 없어 두
다리와 대금 청구권을 맞대는 진술이 순포지션 전체의 등식으로만 서고, 청구권 집합을 새로 지어야 그 진술을
적을 수 있다. 권리자 쪽과 의무자 쪽을 두 함수로 가르는 안도 기각했다. 개설은행의 몫이 두 다리 사이에서
상쇄되는 것이 한 값의 더하기와 빼기에서 서는데, 둘로 가르면 그 상쇄를 다시 맞추어야 한다.

**통화를 인자로 받고 그 통화의 청구권만 센다.** 통화 간 환산을 금지하는 요구가 색인 없는 값을 막는다.

**금액이 항이므로 환경을 받는다.**
-/
-- DD:CF-5260
def claimContribution {Party Obs Ext Lvl Currency : Type} [DecidableEq Party]
    [DecidableEq Currency] (e : Env ℤ Obs Ext Lvl) (c : Currency) (p : Party)
    (x : Claim Party ℤ Obs Ext Lvl Currency) : ℤ :=
  if x.currency = c then
    (if x.holder = p then evalTerm e x.amount else 0)
      - (if x.obligor = p then evalTerm e x.amount else 0)
  else 0

/--
순포지션은 청구권마다의 기여를 청구권 집합 위에서 더한 것이다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
순포지션이 청구권마다의 기여를 더한 값과 다른 사례가 관측되어야 한다. 그 관측은 순포지션이 청구권
하나하나의 몫으로 쪼개지지 않는다는 뜻이며, 그러면 청구권 여럿의 합성을 청구권 단위에서 진술할 수 없다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 두 정의를 전개하면 같은 식이 되므로 기여 목록에 들지 않는다. 합성의 정리를
순포지션의 축에 잇는 자리다.
-/
-- DD:CF-5260
theorem netPosition_eq_sum_claimContribution
    {ι Party Obs Ext Lvl Currency : Type} [DecidableEq Party] [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (p : Party)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) :
    netPosition e c p S = ∑ i ∈ S.index, claimContribution e c p (S.assign i) := rfl

/--
개설은행을 거친 두 다리가 대금 청구권 하나와 같은 일을 한다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
개설은행의 확약과 개설의뢰인의 상환이 매도인과 매수인과 개설은행을 끝점으로 맞추고 통화와 금액이 대금
청구권과 같은데도, 어느 당사자의 순포지션에 두 다리가 더하는 값이 대금 청구권이 더하는 값과 다른 사례가
관측되어야 한다. 그 관측은 개설은행이 받을 것과 줄 것이 같은 값으로 상쇄되지 않는다는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 끝점의 맞춤 셋과 통화의 같음 둘과 금액의 같음 둘을 진술문의 인자로 둔다.
확약의 권리자가 대금 청구권의 권리자이고, 상환의 의무자가 대금 청구권의 의무자이며, 확약의 의무자가 상환의
권리자다. 그 가정이 배제하는 것은 개설의뢰인이 아닌 당사자가 상환하는 배치이며, 그 배치에서는 상환의
의무자가 매수인과 갈려 매수인 쪽이 움직이지 않는다.

**그 배치가 실재할 수 있다.** 신용장 규범을 다룬 법학 편의 기록이 상환하는 당사자를 신용장 밖의 약정이
정한다고 적는다.
조달처: E-34 §3-1 「신용장에 적힌 개설의뢰인과 실제로 상환하는 당사자가 다를 수 있다」

**T-3 분류:** 기여다. 신용장을 청구권 여럿으로 쪼개며 잃었던 다리 사이의 이음을 순포지션의 축에서 드는
유일한 자리이며, 정의를 전개한 뒤 당사자마다의 경우 나눔을 거쳐 닫힌다.

**금액의 같음을 평가한 값에 둔다.** 금액이 항이므로 두 다리의 항이 글자로 같을 필요는 없고 그 시점의
판독에서 같은 값을 내면 된다.
-/
-- DD:CF-5260
theorem claimContribution_compose_through_issuer
    {Party Obs Ext Lvl Currency : Type} [DecidableEq Party] [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (p : Party)
    (price undertaking reimbursement : Claim Party ℤ Obs Ext Lvl Currency)
    (hSeller : undertaking.holder = price.holder)
    (hBuyer : reimbursement.obligor = price.obligor)
    (hIssuer : undertaking.obligor = reimbursement.holder)
    (hCurU : undertaking.currency = price.currency)
    (hCurR : reimbursement.currency = price.currency)
    (hAmtU : evalTerm e undertaking.amount = evalTerm e price.amount)
    (hAmtR : evalTerm e reimbursement.amount = evalTerm e price.amount) :
    claimContribution e c p undertaking + claimContribution e c p reimbursement
      = claimContribution e c p price := by
  -- 두 다리의 끝점과 통화와 금액을 대금 청구권의 것으로 바꾸면 개설은행이 받을 것과 줄 것이 같은 값으로
  -- 남는다. 통화가 맞는 갈래에서 당사자가 매도인인가와 개설은행인가와 매수인인가로 나누면 각 갈래가
  -- 정수의 덧셈으로 닫힌다.
  unfold claimContribution
  rw [hCurU, hCurR, hAmtU, hAmtR, hSeller, hBuyer, hIssuer]
  by_cases hc : price.currency = c
  · rw [if_pos hc, if_pos hc, if_pos hc]
    by_cases h1 : price.holder = p <;> by_cases h2 : reimbursement.holder = p <;>
      by_cases h3 : price.obligor = p <;>
      simp only [h1, h2, h3, if_true, if_false] <;> omega
  · rw [if_neg hc, if_neg hc, if_neg hc, add_zero]

/--
판정이 그 청구권을 세게 할 때만 센 기여.

**대응 비형식 개념:** 한 청구권이 그 시점의 판정 아래에서 실제로 치러질 것으로 서는가에 따라 순포지션에
더하는 값. 판정이 참이면 그 청구권의 기여를 세고 거짓이면 세지 않는다. 신용장의 두 다리는 신용장 묶음의
판정 하나가 함께 세게 하고, 대금 청구권은 기초 계약의 준거법 아래의 판정이 세게 한다.

**이 정의가 배제하는 사례:**
대금 채무가 신용장의 사건에 어떻게 매이는지를 한 규칙으로 정하는 읽기. 미국 통일상법전의 문면은 신용장의
교부로 지급 의무가 정지되고 부도가 나면 통지를 거쳐 매수인에게 바로 청구한다고 적고, 영국 판결은 신용장을
조건부 지급으로 두고 매도인의 귀책과 소유권의 이전으로 갈래를 가른다. 이 정의는 판정을 인자로 받기만 하고
그 판정을 정하는 규칙을 고르지 않는다.
조달처: E-122 §3-1 「대금 채무가 신용장의 사건에 어떻게 매이는지가 한 규칙으로 서지 않고」

**기각한 대체 정의:**
신용장의 교부가 대금 채무를 정지시키고 결제가 그 채무를 소멸시키며 부도가 그 채무를 되살린다는 규칙을
판정으로 세우는 안. 그 규칙이 법역마다 갈려 어느 한 법역의 규칙으로 두 판정의 불일치를 해소하게 되고,
뭉치 안 문헌 사이의 차이를 봉합하지 말고 기록하라는 요구가 제도 사이의 차이에도 그대로 걸린다. 대금
청구권에 열림과 정지와 소멸의 상태를 두고 신용장의 사건이 그 상태를 옮기게 하는 안도 기각했다. 관계의
상태를 축으로 삼는 설계를 청구권 타입의 대체 후보에서 기각한 결정(`CF-637`)과 같은 자리에 걸린다.

**판정을 받고 계산하지 않는다.** 그 판정이 서류의 심사와 법정지의 법과 계약의 해석을 거쳐 서므로 이 정의가
그것을 재지 않으며, 판정 준거의 해소가 그 판정을 내는 한 자리다.

**금액이 항이므로 환경을 받는다.**
-/
-- DD:CF-5260
def dueContribution {Party Obs Ext Lvl Currency : Type} [DecidableEq Party]
    [DecidableEq Currency] (e : Env ℤ Obs Ext Lvl) (c : Currency) (p : Party) (owed : Bool)
    (x : Claim Party ℤ Obs Ext Lvl Currency) : ℤ :=
  if owed then claimContribution e c p x else 0

/--
두 판정이 같으면 두 다리의 센 기여가 대금 청구권의 센 기여와 같다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
신용장 묶음의 판정과 기초 계약의 판정이 같고 두 다리가 끝점과 통화와 금액을 맞추는데도, 어느 당사자의
순포지션에 두 다리가 더하는 값이 대금 청구권이 더하는 값과 다른 사례가 관측되어야 한다. 두 판정이 참이면
그 관측은 합성의 정리가 깨진다는 뜻이고, 두 판정이 거짓이면 세지 않은 청구권이 값을 낸다는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 합성의 정리의 가정 일곱에 두 판정이 같다는 가정을 더해 진술문의 인자로
둔다. 그 가정이 배제하는 것은 두 판정이 갈리는 배치이며, 그 배치에서 합성이 서지 않는 자리가 실재한다는
것을 이 파일의 두 존재 정리가 든다.

**T-3 분류:** 기여다. 합성이 두 판정의 같음에 걸린다는 것을 구조 안의 명제로 드는 유일한 자리이며, 두
판정이 모두 거짓인 갈래를 함께 받는다.
-/
-- DD:CF-5260
theorem dueContribution_compose_of_agree
    {Party Obs Ext Lvl Currency : Type} [DecidableEq Party] [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (p : Party) (creditOwed contractOwed : Bool)
    (price undertaking reimbursement : Claim Party ℤ Obs Ext Lvl Currency)
    (hSeller : undertaking.holder = price.holder)
    (hBuyer : reimbursement.obligor = price.obligor)
    (hIssuer : undertaking.obligor = reimbursement.holder)
    (hCurU : undertaking.currency = price.currency)
    (hCurR : reimbursement.currency = price.currency)
    (hAmtU : evalTerm e undertaking.amount = evalTerm e price.amount)
    (hAmtR : evalTerm e reimbursement.amount = evalTerm e price.amount)
    (hAgree : creditOwed = contractOwed) :
    dueContribution e c p creditOwed undertaking + dueContribution e c p creditOwed reimbursement
      = dueContribution e c p contractOwed price := by
  -- 두 판정을 하나로 맞춘 뒤 그 판정이 거짓인 갈래는 세 기여가 다 영이고, 참인 갈래는 합성의 정리다.
  unfold dueContribution
  rw [hAgree]
  cases contractOwed
  · rw [if_neg Bool.false_ne_true, if_neg Bool.false_ne_true, if_neg Bool.false_ne_true,
      add_zero]
  · rw [if_pos rfl, if_pos rfl, if_pos rfl]
    exact claimContribution_compose_through_issuer e c p price undertaking reimbursement
      hSeller hBuyer hIssuer hCurU hCurR hAmtU hAmtR

/--
합성이 막히는 배치의 증거가 쓰는 당사자.

**대응 비형식 개념:** 신용장 거래의 매수인과 매도인과 개설은행. 매수인이 개설의뢰인이고 매도인이
수익자이며, 확인은행은 그 배치가 쓰지 않는다.

**이 정의가 배제하는 사례:**
확인은행이 낀 배치. 확인 신용장은 매도인의 금융시장에서 영업하는 기관의 직접 의무를 함께 싣는데, 이 열거는
그 기관을 들지 않으므로 확인은행의 확약이 개설은행의 확약과 겹쳐 서는 배치를 증거가 담지 않는다. 합성이
막히는 자리는 개설은행만으로 보인다.
조달처: E-122 §2-1 「확인 신용장은 매도인의 금융시장에서 영업하는 그런 기관의 직접 의무를 함께 싣는다」

**기각한 대체 정의:**
당사자를 자연수나 불린으로 두는 안. 자연수는 증거마다 어느 수가 어느 당사자인지를 정리 밖에서 정해야 하고,
불린은 당사자가 둘뿐이어서 개설은행의 몫이 두 다리 사이에서 상쇄되는 자리를 보이지 못한다. 확인은행을 넷째
생성자로 더하는 안도 기각했다. 존재 정리가 그 생성자를 쓰지 않아 쓰지 않는 원소가 열거에 선다.

**용어집의 선행 등록을 받지 않는다.** 이 열거는 존재 정리의 증거를 세우려고 둔 표현 수단이고, 원 문헌이 그
셋을 묶는 개념을 자기 문면으로 세우지 않는다. 용어집에 서는 것은 신용장과 청구권이다.
-/
-- DD:CF-5261
inductive CompositionWitnessParty where
  /-- 매수인. 신용장의 개설의뢰인이고 대금 청구권의 의무자다. -/
  | buyer
  /-- 매도인. 신용장의 수익자이고 대금 청구권의 권리자다. -/
  | seller
  /-- 개설은행. 확약의 의무자이고 상환의 권리자다. -/
  | issuer
  deriving DecidableEq, Repr

/--
신용장 묶음이 결제를 내지 않는데 기초 계약의 판정이 대금을 내는 배치에서 합성이 서지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
두 다리가 끝점과 통화와 금액을 맞추는 어느 배치에서든, 신용장 묶음의 해소된 판정이 거짓이고 기초 계약의
판정이 참일 때 매도인의 순포지션에 두 다리가 더하는 값이 대금 청구권이 더하는 값과 같아야 한다. 그 관측은
판정의 갈림이 합성을 막지 않는다는 뜻이며, 그러면 그 갈림이 순포지션의 축에서 아무 일도 하지 않는다.

**존재 형태로 진술하는 까닭(T-6):**
막힘은 판정이 갈리는 배치를 실제로 들어야 보이고, 두 판정이 같은 배치에서는 합성이 서므로 전칭은 거짓이다.

**가정을 두지 않는다.** 증거를 직접 들어 존재를 보인다.

**T-3 분류:** 기여다. 합성의 진술이 준거의 불일치로 막히는 자리를 판정 준거의 구조 위에서 드는 유일한
자리이며, 그 배치에서 두 판정이 갈린다는 것을 갈림의 판정이 함께 낸다.

**영국 판결이 든 규칙이 이 배치의 한 꼴이다.** 매도인이 일치하지 않는 서류를 내어 은행이 지급하지 않았더라도
매수인이 물품을 받아들이고 소유권이 넘어갔으면, 매도인이 매수인에게 대금을 청구할 수 있다고 그 판결이 적는다.
신용장 묶음이 결제를 내지 않는데 기초 계약의 판정이 대금을 내는 것이다.
조달처: E-122 §2-5 「매도인이 귀책이 있어도 1979 년 물품매매법 제49조 제1항에 따라 대금을 청구할 수 있다」
-/
-- DD:CF-5261
theorem exists_composition_blocked_credit_unpaid :
    ∃ (e : Env ℤ Unit Unit Unit) (V : AuthorityVerdict Unit) (contractLaw : Unit → Bool)
      (price undertaking reimbursement : Claim CompositionWitnessParty ℤ Unit Unit Unit Unit),
      undertaking.holder = price.holder ∧ reimbursement.obligor = price.obligor
        ∧ undertaking.obligor = reimbursement.holder
        ∧ undertaking.currency = price.currency ∧ reimbursement.currency = price.currency
        ∧ evalTerm e undertaking.amount = evalTerm e price.amount
        ∧ evalTerm e reimbursement.amount = evalTerm e price.amount
        ∧ V.resolve () = false ∧ contractLaw () = true
        ∧ verdictsDiverge V contractLaw () = true
        ∧ dueContribution e () CompositionWitnessParty.seller (V.resolve ()) undertaking
            + dueContribution e () CompositionWitnessParty.seller (V.resolve ()) reimbursement
          ≠ dueContribution e () CompositionWitnessParty.seller (contractLaw ()) price := by
  -- 증인은 매수인이 매도인에게 지는 대금 청구권과, 개설은행이 매도인에게 지는 확약과, 매수인이
  -- 개설은행에 지는 상환이 다 같은 통화와 금액으로 선 배치다. 어느 층도 다스리지 않고 바닥 층이 거짓을
  -- 내는 판정이 두 다리를 세지 않고 기초 계약의 판정이 대금을 세므로, 매도인 쪽에서 왼쪽이 영이고
  -- 오른쪽이 금액이다. 칸마다 계산하면 값이 나오므로 `decide` 로 닫힌다.
  refine ⟨{ ops := { mul := fun a b => a * b
                     add := fun a b => a + b
                     le := fun a b => decide (a ≤ b)
                     lt := fun a b => decide (a < b)
                     lvlAtLeast := fun _ _ => true
                     lvlEq := fun _ _ => true }
            reading := { obs := fun _ => 0, extLvl := fun _ => () } },
          AuthorityVerdict.trivial, fun _ => true,
          { obligor := CompositionWitnessParty.buyer
            holder := CompositionWitnessParty.seller
            currency := ()
            amount := Term.const 1
            trigger := TriggerFamily.constant (Trigger.le (Term.const 0) (Term.const 1))
            inception := 0
            expiry := 0
            exercisable := fun _ => true },
          { obligor := CompositionWitnessParty.issuer
            holder := CompositionWitnessParty.seller
            currency := ()
            amount := Term.const 1
            trigger := TriggerFamily.constant (Trigger.le (Term.const 0) (Term.const 1))
            inception := 0
            expiry := 0
            exercisable := fun _ => true },
          { obligor := CompositionWitnessParty.buyer
            holder := CompositionWitnessParty.issuer
            currency := ()
            amount := Term.const 1
            trigger := TriggerFamily.constant (Trigger.le (Term.const 0) (Term.const 1))
            inception := 0
            expiry := 0
            exercisable := fun _ => true }, ?_⟩
  decide

/--
신용장 묶음이 결제를 내는데 기초 계약의 판정이 대금을 내지 않는 배치에서 합성이 서지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
두 다리가 끝점과 통화와 금액을 맞추는 어느 배치에서든, 신용장 묶음의 해소된 판정이 참이고 기초 계약의
판정이 거짓일 때 매수인의 순포지션에 두 다리가 더하는 값이 대금 청구권이 더하는 값과 같아야 한다. 그 관측은
매수인이 상환한 몫이 기초 계약의 판정 아래에서도 치른 대금으로 선다는 뜻이며, 그러면 신용장과 기초 계약의
독립이 순포지션의 축에서 아무 일도 하지 않는다.

**존재 형태로 진술하는 까닭(T-6):**
막힘은 판정이 갈리는 배치를 실제로 들어야 보이고, 두 판정이 같은 배치에서는 합성이 서므로 전칭은 거짓이다.

**가정을 두지 않는다.** 증거를 직접 들어 존재를 보인다.

**T-3 분류:** 기여다. 앞의 정리와 반대 방향의 막힘을 드는 유일한 자리이며, 두 방향이 다 서야 그 막힘이 어느
한 판정의 결함이 아니라 두 판정의 독립에서 온다는 것이 선다.

**신용장과 기초 계약의 독립이 이 배치를 낳는다.** 국제표준은행관행을 다룬 기록이 같은 선적이 한쪽에서
일치하는 제시이고 다른 쪽에서 계약 위반인 것을 제도가 끊어 놓은 결과로 적는다. 개설은행이 결제하고
매수인이 상환하는데 기초 계약의 판정이 대금을 세지 않는 것이다.
조달처: E-67 §4-2 「다른 쪽에서 계약 위반인 것은 제도가 끊어 놓은 결과다」
-/
-- DD:CF-5261
theorem exists_composition_blocked_contract_unowed :
    ∃ (e : Env ℤ Unit Unit Unit) (V : AuthorityVerdict Unit) (contractLaw : Unit → Bool)
      (price undertaking reimbursement : Claim CompositionWitnessParty ℤ Unit Unit Unit Unit),
      undertaking.holder = price.holder ∧ reimbursement.obligor = price.obligor
        ∧ undertaking.obligor = reimbursement.holder
        ∧ undertaking.currency = price.currency ∧ reimbursement.currency = price.currency
        ∧ evalTerm e undertaking.amount = evalTerm e price.amount
        ∧ evalTerm e reimbursement.amount = evalTerm e price.amount
        ∧ V.resolve () = true ∧ contractLaw () = false
        ∧ verdictsDiverge V contractLaw () = true
        ∧ dueContribution e () CompositionWitnessParty.buyer (V.resolve ()) undertaking
            + dueContribution e () CompositionWitnessParty.buyer (V.resolve ()) reimbursement
          ≠ dueContribution e () CompositionWitnessParty.buyer (contractLaw ()) price := by
  -- 증인은 앞 정리와 같은 세 청구권이다. 모든 층이 다스리고 참을 내는 판정이 두 다리를 세고 기초 계약의
  -- 판정이 대금을 세지 않으므로, 매수인 쪽에서 왼쪽이 상환의 금액만큼 음이고 오른쪽이 영이다. 칸마다
  -- 계산하면 값이 나오므로 `decide` 로 닫힌다.
  refine ⟨{ ops := { mul := fun a b => a * b
                     add := fun a b => a + b
                     le := fun a b => decide (a ≤ b)
                     lt := fun a b => decide (a < b)
                     lvlAtLeast := fun _ _ => true
                     lvlEq := fun _ _ => true }
            reading := { obs := fun _ => 0, extLvl := fun _ => () } },
          ⟨fun _ _ => true, fun _ _ => true⟩, fun _ => false,
          { obligor := CompositionWitnessParty.buyer
            holder := CompositionWitnessParty.seller
            currency := ()
            amount := Term.const 1
            trigger := TriggerFamily.constant (Trigger.le (Term.const 0) (Term.const 1))
            inception := 0
            expiry := 0
            exercisable := fun _ => true },
          { obligor := CompositionWitnessParty.issuer
            holder := CompositionWitnessParty.seller
            currency := ()
            amount := Term.const 1
            trigger := TriggerFamily.constant (Trigger.le (Term.const 0) (Term.const 1))
            inception := 0
            expiry := 0
            exercisable := fun _ => true },
          { obligor := CompositionWitnessParty.buyer
            holder := CompositionWitnessParty.issuer
            currency := ()
            amount := Term.const 1
            trigger := TriggerFamily.constant (Trigger.le (Term.const 0) (Term.const 1))
            inception := 0
            expiry := 0
            exercisable := fun _ => true }, ?_⟩
  decide

end CrisisFramework.Accounting
