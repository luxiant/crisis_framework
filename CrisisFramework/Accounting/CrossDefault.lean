/-
회계층 — 교차 디폴트의 문턱 판정

규율: L-4(`ℝ` 금지), L-15(회계층은 `ℤ`), L-12(통화 간 환산 금지), A-1(`axiom` 금지),
      C-1·C-2(`noncomputable` 과 `Classical` 금지), C-3(판정 술어의 `Decidable`), C-9(전면 `simp` 금지),
      A-6(기준선 차분), D-1·D-2(docstring 3항목), D-3(배제 사례는 실제 문면), D-7(용어집 선행 등록),
      T-2(반증 조건), T-3(기여 분류), T-4·T-5(가정의 명시와 그 배제 사례), T-6(존재 형태).

**이 파일이 세우는 것은 교차 디폴트의 사유가 디폴트한 특정 채무의 금액으로 문턱에 이르는지를 가르는
판정이다.** 정의층의 신호의 출처 판정은 발동한 청구권의 수를 자연수의 문턱과 맞대는데, 교차 디폴트의
문턱은 디폴트한 특정 채무의 금액에 걸린다(E-35 §8-1). 기본계약의 인쇄 양식이 그 사유를 제5조 (a)(vi) 에
두고 특정 채무와 문턱 금액의 값을 별표에 맡긴다(E-124 §0).

**판정은 사유가 선다는 값과 서지 않는다는 값에 더해 환산이 있어야 가려진다는 값을 낸다.** 디폴트한 채무가
없으면 서지 않고, 문턱 통화로 표시된 디폴트 채무의 합이 문턱에 이르면 서며, 이르지 않을 때 다른 통화로
표시된 디폴트 채무 가운데 금액이 양수인 것이 있으면 환산이 있어야 가려진다는 값을 내고 없으면 서지 않는다.
다른 통화의 금액은 어느 환율로 옮겨도 음수가 되지 않으므로 사유가 선다는 값과 서지 않는다는 값은 환산에
흔들리지 않는다(E-124 §4-1).

**수 체계: `ℤ`.** 금액과 고정 금액의 문턱과 백분율의 기준값이 정수이고, 백분율은 분자와 분모를 교차곱으로
맞댄다(L-15).

**통화마다 서고 환산하지 않는다.** 합은 표시 통화가 문턱 통화인 청구권만 더한다. 다른 통화로 표시된 디폴트
채무 전량의 문턱 통화 상당액은 정리가 모든 값에 대해 진술하는 인자로만 서고, 그 값을 정하는 환산은 이
파일이 받지 않는다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import Mathlib.Algebra.BigOperators.Ring.Finset
import CrisisFramework.Definition.Claim

open Finset
open CrisisFramework.Definition

namespace CrisisFramework.Accounting

/--
표시 통화가 그 통화이고 술어가 참인 청구권의 평가 금액을 더한 값.

**대응 비형식 개념:** 교차 디폴트의 문턱과 맞대는 디폴트한 특정 채무의 금액 가운데 문턱의 통화로 표시된 몫.
인쇄 양식이 첫 갈래에서 특정 채무의 합계 금액이나 약정의 원금 합계를 들고 둘째 갈래에서 지급하지 않은 금액의
합계를 들며(E-124 §2-1 · §2-2), 그 금액이 여러 통화로 표시될 수 있다(E-124 §3-1).

**이 정의가 배제하는 사례:**
다른 통화로 표시된 채무를 문턱의 통화로 옮겨 더한 합. 한 별표가 다른 통화로 표시된 특정 채무를 문턱의
통화로 환산하고 그 환율을 상대방이 합리적으로 고르게 하는데, 그 환율은 계약의 문면에도 공표된 수치에도 서지
않으므로 이 정의는 그 몫을 더하지 않는다.
조달처: E-124 §2-7 「다른 통화로 표시된 특정 채무를 문턱의 통화로 환산하고, 그 환율을 상대방이」

**기각한 대체 정의:**
술어 없이 그 통화의 청구권 전량을 더하는 안. 교차 디폴트는 디폴트한 특정 채무만 문턱과 맞대므로 고르는
술어가 있어야 한다. 회계층에서 통화의 가드를 인라인으로 쓴 앞선 선언들을 이 정의로 다시 쓰는 안도 기각했다.
그 가드가 의무자와 권리자가 다르다는 조건을 함께 걸고 증명이 그 꼴에 기대므로 선언마다 본문과 증명을 고쳐야
하는데, 이 정의가 서는 까닭에 그 일이 들지 않는다.

**통화를 인자로 받고 그 통화의 금액만 더한다.** 다른 통화의 금액은 피가수로 들어가지 않는다(L-12).

**금액이 항이므로 환경을 받는다.**
-/
-- DD:CF-5275
def guardedTotal {ι Party Obs Ext Lvl Currency : Type} [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (p : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) : ℤ :=
  ∑ i ∈ S.index,
    (if (S.assign i).currency = c ∧ p i = true then evalTerm e (S.assign i).amount else 0)

/--
교차 디폴트의 문턱 금액의 꼴.

**대응 비형식 개념:** 별표가 정하는 문턱 금액. 고정 금액이거나 자기자본이나 순자산가치의 백분율이며, 둘
가운데 큰 쪽이나 작은 쪽으로 서기도 한다(E-124 §2-5). 2002년 판의 제14조가 그 값을 별표에서 그렇게 정한
금액으로 정의한다(E-124 §2-2).

**이 정의가 배제하는 사례:**
백분율의 기준값을 통화별 금액에서 다시 세우는 읽기. 한 별표가 자기자본을 최근의 연결 대차대조표에서 읽고 그
값에 누적 환산 조정을 넣으므로, 그 값은 통화별 금액을 환산해 연결한 재무제표의 값이다. 그래서 이 타입은
기준값을 기재된 정수로 받는다.
조달처: E-124 §4-3 「그 값은 통화별 금액에서 다시 세울 수 있는 것이 아니라 재무제표에 기재된 값으로 받아야 한다」

**기각한 대체 정의:**
문턱을 정수 하나로 받는 안. 큰 쪽과 작은 쪽으로 정한 문턱과 백분율로 정한 문턱을 부르는 쪽이 미리 계산해야
하고, 그 계산이 나눗셈을 요구한다. 백분율을 유리수로 받는 안도 기각했다. 회계층은 정수를 쓰고 비율의 제약은
분모를 양변에 곱해 정수 부등식으로 쓴다(L-15). 기준값을 통화별 순자산의 정의로 잇는 안도 기각했다. 그
자기자본이 당사자 밖 주체의 값이기도 하다(E-124 §2-6 · §3-3).

**용어집의 선행 등록을 받는다.** 그 요구의 판별 시험이 그 개념을 원 문헌이 자기 문면으로 세우는가를 묻는데,
2002년 판 기본계약의 제14조가 문턱 금액을 정의하므로 이 타입은 `Concept.thresholdAmount` 의 형식이다.
-/
-- DD:CF-5277
inductive ThresholdSpec where
  /-- 고정 금액. -/
  | amount (a : ℤ)
  /-- 기준값의 백분율. 분자와 분모와 재무제표에 기재된 기준값을 든다. -/
  | share (num den : ℕ) (base : ℤ)
  /-- 두 문턱 가운데 큰 쪽. -/
  | greater (s t : ThresholdSpec)
  /-- 두 문턱 가운데 작은 쪽. -/
  | lesser (s t : ThresholdSpec)
  deriving DecidableEq, Repr

/--
금액이 문턱에 이르는가.

**대응 비형식 개념:** 인쇄 양식이 디폴트한 특정 채무의 금액이 문턱 금액 이상일 것을 요구하는 자리
(E-124 §2-1 · §2-2). 큰 쪽으로 정한 문턱에는 두 문턱에 다 이르러야 하고, 작은 쪽으로 정한 문턱에는 하나에
이르면 된다.

**이 정의가 배제하는 사례:**
문턱보다 커야 사유가 선다는 읽기. 협회의 지침이 미지급 금액이 문턱보다 크면 사유가 설 수 있다고 적으나 인쇄
양식은 문턱 이상이면 서게 적으므로, 이 정의는 같음을 포함한다.
조달처: E-126 §2-4 「지침은 미지급 금액이 문턱보다 크면 사유가 설 수 있다고 적으나, 인쇄 양식은 문턱 이상이면 서게 적는다」

**기각한 대체 정의:**
백분율의 문턱을 기준값에 분자를 곱하고 분모로 나눈 정수와 맞대는 안. 정수의 나눗셈이 나머지를 버리므로
문턱에 이르지 않은 금액이 이른 것으로 읽힐 수 있다. 교차곱으로 맞대면 그 버림이 서지 않는다(L-15).

**분모가 영인 백분율은 이 정의가 거르지 않는다.** 분모가 영이면 그 문턱은 분자와 기준값의 곱이 영 이하일 때만
이르고, 어느 금액에서든 그보다 큰 금액에서 이르는 문턱을 요구하는 정리가 그 꼴을 가정으로 뺀다.
-/
-- DD:CF-5277
def ThresholdSpec.meets : ThresholdSpec → ℤ → Bool
  | .amount a, x => decide (a ≤ x)
  | .share num den base, x => decide ((num : ℤ) * base ≤ (den : ℤ) * x)
  | .greater s t, x => s.meets x && t.meets x
  | .lesser s t, x => s.meets x || t.meets x

/--
교차 디폴트 판정이 내는 값.

**대응 비형식 개념:** 디폴트한 특정 채무의 금액이 문턱에 이르는지를 문턱 통화로 표시된 채무만으로 가린 결과.
문턱 통화의 합만으로 판정이 서는 경우와 환산이 있어야 서는 경우가 갈린다(E-124 §4-1).

**이 정의가 배제하는 사례:**
환산이 있어야 가려지는 자리를 서지 않음으로 접는 읽기. 별표마다 환산의 규칙이 상대방이나 사유를 주장하는 쪽이
고르는 환율이거나 날만 정하거나 규칙을 두지 않으므로, 그 자리의 판정은 계약 밖의 선택에 매인다.
조달처: E-124 §3-1 「그 환산은 상대방이나 사유를 주장하는 쪽이 고르는 환율에 기대거나, 날만 정하고 환율의 출처를 비우거나, 규칙을 아예 두지 않는다」

**기각한 대체 정의:**
참거짓으로 두는 안. 환산이 있어야 가려지는 경우를 어느 한쪽으로 접어야 하는데, 서는 쪽으로 접으면 사유가
서지 않을 수 있는 자리를 섰다고 하고 서지 않는 쪽으로 접으면 그 반대가 된다. 환산한 상당액을 판정의 입력으로 받는 안도
기각했다. 그 값을 정하는 자리가 당사자의 선택이거나 비어 있어 공표에서 읽히지 않으므로 채울 소스가 없다
(E-124 §4-2).

**용어집의 선행 등록을 받지 않는다.** 이 값은 문턱 통화의 합만으로 가린 결과를 담는 형식화의 표현 수단이고,
원 문헌이 그 값을 자기 문면으로 세우지 않는다. 용어집에 서는 것은 교차 디폴트와 문턱 금액이다.
-/
-- DD:CF-5276
inductive CrossDefaultVerdict where
  /-- 사유가 선다. 받아들일 수 있는 어느 상당액에서도 그렇다. -/
  | met
  /-- 사유가 서지 않는다. 받아들일 수 있는 어느 상당액에서도 그렇다. -/
  | notMet
  /-- 환산이 있어야 가려진다. -/
  | needsConversion
  deriving DecidableEq, Repr

/--
디폴트한 채무를 고르는 술어와 문턱과 문턱 통화로 가린 교차 디폴트의 판정.

**대응 비형식 개념:** 교차 디폴트의 사유가 서는가. 두 판의 두 갈래가 모두 디폴트의 발생을 먼저 요구하고
(E-124 §4-1), 디폴트한 특정 채무의 금액이 문턱에 이르러야 사유가 선다(E-124 §2-1 · §2-2).

**이 정의가 배제하는 사례:**
발동한 청구권의 수를 문턱과 맞대는 판정. 원편이 교차 디폴트의 문턱을 디폴트한 의무의 수가 아니라 그 채무의
금액에 걸고 의무 하나의 디폴트로도 사유가 설 수 있다고 적으므로, 이 정의는 수를 세지 않고 금액을 더한다.
조달처: E-35 §8-1 「그 사유를 가르는 문턱은 디폴트한 의무의 수가 아니라 그 채무의 금액에 걸린다」

**기각한 대체 정의:**
통화마다 따로 문턱과 맞대는 안. 문턱 금액이 한 통화로 정해지고 갈래마다의 합계를 그 문턱과 맞대므로
(E-124 §3-1), 통화마다 맞대면 여러 통화에 걸친 디폴트가 합쳐서 문턱에 이르는 자리를 놓친다. 두 갈래의 금액을
따로 더해 한 약정을 두 번 세는 안도 기각했다. 2002년 판에서 한 약정이 두 갈래에 함께 들 때의 셈을 인쇄 양식과
해설이 가리지 않으므로(E-124 §2-2 · E-127 §2-1), 이 정의는 술어가 고른 청구권을 한 번씩 더한다.

**디폴트한 채무를 고르는 술어는 부르는 쪽이 정한다.** 특정 채무의 범위와 사유가 걸리는 주체와 기한 전 만기의
문구가 별표마다 다르므로(E-124 §2-3 · §2-4 · §2-8), 이 정의가 그것을 열거하지 않는다. 2002년 판은 두 갈래의
채무를 하나의 술어로 합쳐 한 번 판정하고, 1992년 판은 갈래마다 판정해 묶거나 두 갈래를 합친 술어로 한 번
판정한다(E-127 §3-1).

**일수 경과의 간주 규정은 받지 않는다.** 한 별표가 회사 쪽에 신용 계약의 채무가 처음 만기를 선언할 수 있게 된
날부터 정해진 일수가 지나도록 그 채무불이행이 치유되지 않으면 교차 디폴트가 있다고 보는데(E-124 §2-8), 그
규정은 상태가 시작된 날을 알아야 하므로 이 판정이 받지 않는다.
-/
-- DD:CF-5276
def crossDefaultVerdict {ι Party Obs Ext Lvl Currency : Type} [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (s : ThresholdSpec) (d : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) : CrossDefaultVerdict :=
  if decide (∃ i ∈ S.index, d i = true) = false then .notMet
  else if s.meets (guardedTotal e c d S) = true then .met
  else if decide (∃ i ∈ S.index, d i = true ∧ (S.assign i).currency ≠ c
      ∧ 0 < evalTerm e (S.assign i).amount) = true then .needsConversion
  else .notMet

/--
두 판정을 한 갈래라도 서면 서는 묶음으로 합친 값.

**대응 비형식 개념:** 1992년 판의 교차 디폴트가 기한 전 만기의 갈래와 지급 불이행의 갈래를 저마다 문턱과 맞대는
자리(E-124 §2-1). 두 갈래 가운데 하나가 서면 사유가 선다.

**이 정의가 배제하는 사례:**
2002년 판의 합산. 그 판의 첫 갈래의 원금 합계는 그 홀로 또는 둘째 갈래의 금액과 함께 문턱 이상이면 되므로,
갈래마다 따로 판정해 묶으면 두 갈래를 더해야 이르는 자리를 놓친다. 그 판은 두 갈래의 채무를 하나의 술어로
합쳐 한 번 판정한다.
조달처: E-124 §2-2 「첫 갈래의 원금 합계는 그 홀로 또는 둘째 갈래의 금액과 함께 문턱 이상이면 되고」

**기각한 대체 정의:**
1992년 판을 언제나 갈래마다 따로 판정하는 안. 그 판을 낸 협회의 해설이 두 갈래를 따로 선 두 시험으로 본 것을
몇몇의 읽기로 들므로(E-127 §2-1 · §3-1), 이 묶음은 그 읽기를 쓰는 자리에서만 쓰고 합산의 읽기는 하나의
술어로 판정한다. 환산이 있어야 가려진다는 값을 서지 않음으로 접고 묶는 안도 기각했다. 한 갈래가 그 값이면
그 갈래가 환산에 따라 서기도 하므로, 다른 갈래가 서지 않는 한 묶음도 그 값이어야 한다.

**상대방 쪽에 진 채무에 금액을 묻지 않는 문턱도 이 묶음으로 합친다.** 한 별표가 회사나 그 신용보강 제공자가
상대방이나 그 관계회사에 지는 특정 채무에서는 문턱이 그 채무의 어떤 금액이든 된다고 정하므로(E-124 §2-5), 그
채무만 고르는 술어를 영의 고정 금액에 맞댄 판정을 하나 더 세워 본래의 문턱에 맞댄 판정과 이 묶음으로 합친다.
협회의 해설도 금액을 묻지 않으려면 문턱을 영으로 정하라고 권한다(E-127 §2-2). 문턱 통화로 표시된 그 범위의
채무의 금액이 음수가 아니면 영의 문턱에 맞댄 판정은 그 범위의 디폴트가 있는지로 가려지고 환산에 기대지
않는다(E-124 §4-1).
-/
-- DD:CF-5280
def CrossDefaultVerdict.either : CrossDefaultVerdict → CrossDefaultVerdict → CrossDefaultVerdict
  | .met, _ => .met
  | _, .met => .met
  | .notMet, .notMet => .notMet
  | _, _ => .needsConversion

/--
다른 통화로 표시된 디폴트 채무 전량의 문턱 통화 상당액이 주어졌을 때 교차 디폴트의 사유가 서는가.

**대응 비형식 개념:** 별표가 정한 환산으로 다른 통화의 디폴트 채무를 문턱의 통화로 옮겨 더했을 때 그 합이
문턱에 이르고 디폴트가 하나라도 있는 것. 그 환산을 상대방이나 사유를 주장하는 쪽이나 계산 대리인이 정하거나
아무도 정하지 않는다(E-124 §2-7 · E-126 §2-1).

**이 정의가 배제하는 사례:**
문턱을 채무의 통화로 옮기는 환산. 한 별표가 문턱 금액의 다른 통화 상당액을 그 금액을 사는 데 드는 그 통화의
금액으로 정하는데, 디폴트한 채무가 두 통화 이상에 걸치면 그 합을 어느 통화로 맞댈지가 서지 않는다. 이 정의는
문턱의 통화로 맞대므로 그 방향을 받지 않는다.
조달처: E-124 §2-7 「디폴트한 채무가 두 통화 이상에 걸칠 때 그 합을 어느 통화로 맞댈지를 정하지 않는다」

**기각한 대체 정의:**
청구권마다 환산한 값을 받아 합의 항으로 넣는 안. 그 합은 다른 통화의 금액을 환산해 피가수로 넣으므로 회계층의
통화 간 환산의 금지에 닿는다(L-12). 상당액 하나를 받으면 회계층은 환산을 하지 않고 그 결과를 인자로 받기만
한다.

**상당액은 정리가 모든 값에 대해 진술하는 인자다.** 그 값을 정하는 환산은 이 파일이 받지 않고, 판정은 그 값을
입력으로 받지 않는다.

**축약으로 둔다.** 판정 술어의 판정 가능성이 그 몸을 펼친 자리에서 합성되도록 한다(C-3).
-/
-- DD:CF-5281
abbrev crossDefaultEventGiven {ι Party Obs Ext Lvl Currency : Type} [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (s : ThresholdSpec) (d : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) (extra : ℤ) : Prop :=
  (∃ i ∈ S.index, d i = true) ∧ s.meets (guardedTotal e c d S + extra) = true

/--
다른 통화로 표시된 디폴트 채무 전량의 문턱 통화 상당액으로 받아들일 수 있는 값인가. 음수가 아니고, 금액이 양수인
다른 통화의 디폴트 채무가 없으면 영이다.

**대응 비형식 개념:** 별표가 정한 환산이 낼 수 있는 상당액의 범위. 다른 통화의 금액은 어느 환율로 옮겨도 음수가
되지 않는다(E-124 §4-1).

**이 정의가 배제하는 사례:**
환율의 출처를 정하지 않은 별표에서 그 날의 환율이 여럿일 수 있는 자리. 이 정의는 상당액이 어느 환율에서 왔는지를
묻지 않고 그 값의 범위만 가르므로, 그 여럿 가운데 어느 것이 쓰였는지를 판정에 들이지 않는다.
조달처: E-124 §4-2 「날만 정한 별표는 그 날의 환율이 여럿일 수 있음을 가리지 않고」

**기각한 대체 정의:**
상당액을 다른 통화의 금액마다 양수의 환율을 곱한 값으로 두는 안. 환율과 금액의 곱을 회계층이 세우면 환산을 하는
것이고(L-12), 작은 금액의 상당액이 최소 화폐단위 아래로 떨어지는 자리를 가를 규약이 따로 필요하다. 그래서 금액이
양수인 다른 통화의 채무가 있을 때 상당액이 영인 것을 막지 않는다.

**금액이 양수인 다른 통화의 디폴트 채무가 있는지는 판정이 환산이 있어야 가려진다는 값을 내는 조건과 같은 꼴로 잰다.**

**축약으로 둔다.** 판정 술어의 판정 가능성이 그 몸을 펼친 자리에서 합성되도록 한다(C-3).
-/
-- DD:CF-5281
abbrev AdmissibleEquivalent {ι Party Obs Ext Lvl Currency : Type} [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (d : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) (extra : ℤ) : Prop :=
  0 ≤ extra ∧ (decide (∃ i ∈ S.index, d i = true ∧ (S.assign i).currency ≠ c
      ∧ 0 < evalTerm e (S.assign i).amount) = false → extra = 0)

/--
문턱에 이른 금액보다 큰 금액은 같은 문턱에 이른다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
어느 별표의 문턱에서 한 금액은 문턱에 이르는데 그보다 큰 금액이 이르지 않는 사례가 관측되어야 한다. 그 관측은
문턱이 금액의 하한이 아니라는 뜻이며, 그러면 다른 통화의 상당액을 더해도 사유가 서는 판정이 흔들리지 않는다는
진술이 무너진다.

**가정과 그 배제 사례(T-4·T-5):** 두 금액의 대소를 진술문의 인자로 둔다. 그 가정은 맞댈 두 금액을 고르는
것이며 별표의 어느 문턱도 배제하지 않는다.

**T-3 분류:** 기여다. 고정 금액과 백분율과 큰 쪽과 작은 쪽의 문턱이 다 금액의 하한이라는 것을 구조 안의 명제로
드는 유일한 자리이며, 사유가 선다는 판정이 환산에 흔들리지 않는다는 정리가 이 단조성에 기댄다.
-/
-- DD:CF-5281
theorem ThresholdSpec.meets_mono (s : ThresholdSpec) {x y : ℤ} (hxy : x ≤ y) :
    s.meets x = true → s.meets y = true := by
  induction s with
  | amount a =>
    intro h
    have h' : a ≤ x := of_decide_eq_true h
    exact decide_eq_true (le_trans h' hxy)
  | share num den base =>
    intro h
    have h' : (num : ℤ) * base ≤ (den : ℤ) * x := of_decide_eq_true h
    have hd : (0 : ℤ) ≤ (den : ℤ) := Int.natCast_nonneg den
    exact decide_eq_true (le_trans h' (Int.mul_le_mul_of_nonneg_left hxy hd))
  | greater s t ihs iht =>
    intro h
    have hs : s.meets x = true := (Bool.and_eq_true _ _).mp h |>.1
    have ht : t.meets x = true := (Bool.and_eq_true _ _).mp h |>.2
    exact (Bool.and_eq_true _ _).mpr ⟨ihs hs, iht ht⟩
  | lesser s t ihs iht =>
    intro h
    rcases (Bool.or_eq_true _ _).mp h with hs | ht
    · exact (Bool.or_eq_true _ _).mpr (Or.inl (ihs hs))
    · exact (Bool.or_eq_true _ _).mpr (Or.inr (iht ht))

/--
판정이 사유가 선다고 내면, 받아들일 수 있는 어느 상당액에서도 사유가 선다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
문턱 통화로 표시된 디폴트 채무의 합이 이미 문턱에 이르렀는데, 다른 통화의 디폴트 채무를 어떤 환율로 옮겨 더했을
때 사유가 서지 않는 사례가 관측되어야 한다. 그 관측은 음수의 상당액이 섰다는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 상당액이 받아들일 수 있는 값이라는 것을 진술문의 인자로 둔다. 그 가정이
배제하는 것은 다른 통화의 금액을 옮긴 값이 음수인 자리이며, 그 자리는 다른 통화의 금액이 어느 환율로 옮겨도
음수가 되지 않는다는 것에서 서지 않는다(E-124 §4-1).

**T-3 분류:** 기여다. 사유가 선다는 판정이 환산에 흔들리지 않는다는 것을 구조 안의 명제로 드는 유일한
자리다.
-/
-- DD:CF-5281
theorem crossDefaultEvent_of_verdict_met {ι Party Obs Ext Lvl Currency : Type} [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (s : ThresholdSpec) (d : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) :
    crossDefaultVerdict e c s d S = .met →
      ∀ extra, AdmissibleEquivalent e c d S extra → crossDefaultEventGiven e c s d S extra := by
  intro hv extra hadm
  unfold crossDefaultVerdict at hv
  by_cases h0 : decide (∃ i ∈ S.index, d i = true) = false
  · rw [if_pos h0] at hv
    exact absurd hv (by decide)
  · rw [if_neg h0] at hv
    by_cases h1 : s.meets (guardedTotal e c d S) = true
    · have hd : decide (∃ i ∈ S.index, d i = true) = true := by
        cases h : decide (∃ i ∈ S.index, d i = true)
        · exact absurd h h0
        · rfl
      exact ⟨of_decide_eq_true hd,
        ThresholdSpec.meets_mono s (Int.le_add_of_nonneg_right hadm.1) h1⟩
    · rw [if_neg h1] at hv
      by_cases h2 : decide (∃ i ∈ S.index, d i = true ∧ (S.assign i).currency ≠ c
          ∧ 0 < evalTerm e (S.assign i).amount) = true
      · rw [if_pos h2] at hv
        exact absurd hv (by decide)
      · rw [if_neg h2] at hv
        exact absurd hv (by decide)

/--
판정이 사유가 서지 않는다고 내면, 받아들일 수 있는 어느 상당액에서도 사유가 서지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
디폴트한 채무가 없거나, 문턱 통화의 합이 문턱에 못 미치고 다른 통화의 디폴트 채무가 금액이 다 영 이하인데도,
어떤 환산에서 사유가 서는 사례가 관측되어야 한다. 그 관측은 금액이 양수인 채무 없이 상당액이 양수가 되었다는
뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 상당액이 받아들일 수 있는 값이라는 것을 진술문의 인자로 둔다. 그 가정이
배제하는 것은 금액이 양수인 다른 통화의 디폴트 채무가 없는데 상당액이 양수인 자리다.

**T-3 분류:** 기여다. 사유가 서지 않는다는 판정이 환산에 흔들리지 않는다는 것을 구조 안의 명제로 드는
유일한 자리다.
-/
-- DD:CF-5281
theorem not_crossDefaultEvent_of_verdict_notMet {ι Party Obs Ext Lvl Currency : Type}
    [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (s : ThresholdSpec) (d : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) :
    crossDefaultVerdict e c s d S = .notMet →
      ∀ extra, AdmissibleEquivalent e c d S extra → ¬ crossDefaultEventGiven e c s d S extra := by
  intro hv extra hadm hev
  unfold crossDefaultVerdict at hv
  by_cases h0 : decide (∃ i ∈ S.index, d i = true) = false
  · have hd : decide (∃ i ∈ S.index, d i = true) = true := decide_eq_true hev.1
    rw [h0] at hd
    exact absurd hd (by decide)
  · rw [if_neg h0] at hv
    by_cases h1 : s.meets (guardedTotal e c d S) = true
    · rw [if_pos h1] at hv
      exact absurd hv (by decide)
    · rw [if_neg h1] at hv
      by_cases h2 : decide (∃ i ∈ S.index, d i = true ∧ (S.assign i).currency ≠ c
          ∧ 0 < evalTerm e (S.assign i).amount) = true
      · rw [if_pos h2] at hv
        exact absurd hv (by decide)
      · have h2' : decide (∃ i ∈ S.index, d i = true ∧ (S.assign i).currency ≠ c
            ∧ 0 < evalTerm e (S.assign i).amount) = false := by
          cases h : decide (∃ i ∈ S.index, d i = true ∧ (S.assign i).currency ≠ c
              ∧ 0 < evalTerm e (S.assign i).amount)
          · rfl
          · exact absurd h h2
        have hz : extra = 0 := hadm.2 h2'
        have hm := hev.2
        rw [hz, Int.add_zero] at hm
        exact h1 hm

/--
판정이 환산이 있어야 가려진다고 내면, 사유가 서지 않는 상당액과 서는 상당액이 둘 다 받아들일 수 있는 값으로 있다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
문턱 통화의 합이 문턱에 못 미치고 금액이 양수인 다른 통화의 디폴트 채무가 있는데, 받아들일 수 있는 모든 상당액에서
사유가 같은 쪽으로 가려지는 문턱이 관측되어야 한다. 그 관측은 환산이 있어야 가려진다는 값이 환산에 기대지
않는 자리를 덮는다는 뜻이며, 그러면 그 값을 서지 않음이나 섬으로 접을 수 있다.

**존재 형태로 진술하는 까닭(T-6):**
환산이 있어야 가려진다는 값이 말하는 것은 환산에 따라 사유가 서기도 하고 서지 않기도 한다는 것이므로, 두
쪽을 가르는 상당액을 실제로 들어야 그 값의 뜻이 선다. 어느 상당액이 별표의 환산이 낼 값인지는 판정이 정하지 않는다.

**가정과 그 배제 사례(T-4·T-5):** 문턱이 어느 금액에서든 그보다 크거나 같은 금액에서 이르는 꼴이라는 것을
진술문의 인자로 둔다. 그 가정이 배제하는 것은 분모가 영이고 분자와 기준값의 곱이 양수인 백분율처럼 어떤
금액으로도 이르지 않는 문턱이며, 그 문턱에서는 사유가 서는 상당액이 없다.

**T-3 분류:** 기여다. 환산이 있어야 가려진다는 값이 환산에 기대는 자리를 정확히 가른다는 것을 구조 안의
명제로 드는 유일한 자리다.
-/
-- DD:CF-5281
theorem exists_admissible_split_of_verdict_needsConversion {ι Party Obs Ext Lvl Currency : Type}
    [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c : Currency) (s : ThresholdSpec) (d : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency)
    (hreach : ∀ x, ∃ y, x ≤ y ∧ s.meets y = true) :
    crossDefaultVerdict e c s d S = .needsConversion →
      ∃ extra₁ extra₂, AdmissibleEquivalent e c d S extra₁ ∧ AdmissibleEquivalent e c d S extra₂ ∧
        ¬ crossDefaultEventGiven e c s d S extra₁ ∧ crossDefaultEventGiven e c s d S extra₂ := by
  intro hv
  unfold crossDefaultVerdict at hv
  by_cases h0 : decide (∃ i ∈ S.index, d i = true) = false
  · rw [if_pos h0] at hv
    exact absurd hv (by decide)
  · rw [if_neg h0] at hv
    by_cases h1 : s.meets (guardedTotal e c d S) = true
    · rw [if_pos h1] at hv
      exact absurd hv (by decide)
    · rw [if_neg h1] at hv
      by_cases h2 : decide (∃ i ∈ S.index, d i = true ∧ (S.assign i).currency ≠ c
          ∧ 0 < evalTerm e (S.assign i).amount) = true
      · obtain ⟨y, hy, hmy⟩ := hreach (guardedTotal e c d S)
        have hd : decide (∃ i ∈ S.index, d i = true) = true := by
          cases h : decide (∃ i ∈ S.index, d i = true)
          · exact absurd h h0
          · rfl
        refine ⟨0, y - guardedTotal e c d S, ⟨Int.le_refl 0, fun _ => rfl⟩,
          ⟨Int.sub_nonneg_of_le hy, fun h => absurd h (by rw [h2]; decide)⟩, ?_, ?_⟩
        · intro hev
          have hm := hev.2
          rw [Int.add_zero] at hm
          exact h1 hm
        · refine ⟨of_decide_eq_true hd, ?_⟩
          have hsum : guardedTotal e c d S + (y - guardedTotal e c d S) = y := by omega
          rw [hsum]
          exact hmy
      · rw [if_neg h2] at hv
        exact absurd hv (by decide)

/--
두 갈래의 판정을 묶은 값이 사유가 선다고 내면, 받아들일 수 있는 어느 두 상당액에서도 한 갈래의 사유가 선다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
1992년 판의 한 갈래나 상대방 쪽에 진 채무만 고른 영의 문턱의 판정이 문턱 통화의 합만으로 문턱에 이르렀는데, 두
갈래의 다른 통화 채무를 어떤 환율로 옮겨도 두 갈래가 다 서지 않는 사례가 관측되어야 한다.

**가정과 그 배제 사례(T-4·T-5):** 두 갈래마다 상당액이 받아들일 수 있는 값이라는 것을 진술문의 인자로 둔다. 그
가정이 배제하는 것은 한 갈래의 상당액이 음수인 자리다. 갈래마다 문턱과 문턱 통화를 따로 받으므로, 두 갈래가
같은 문턱을 쓰는 1992년 판의 읽기와 한 갈래가 영의 문턱을 쓰는 별표를 다 받는다.

**T-3 분류:** 기여다. 갈래마다 판정해 묶는 자리에서도 사유가 선다는 판정이 환산에 흔들리지 않는다는 것을 구조
안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5281
theorem crossDefaultEvent_of_either_met {ι Party Obs Ext Lvl Currency : Type} [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c₁ c₂ : Currency) (s₁ s₂ : ThresholdSpec) (d₁ d₂ : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) :
    (crossDefaultVerdict e c₁ s₁ d₁ S).either (crossDefaultVerdict e c₂ s₂ d₂ S) = .met →
      ∀ x₁ x₂, AdmissibleEquivalent e c₁ d₁ S x₁ → AdmissibleEquivalent e c₂ d₂ S x₂ →
        crossDefaultEventGiven e c₁ s₁ d₁ S x₁ ∨ crossDefaultEventGiven e c₂ s₂ d₂ S x₂ := by
  intro h x₁ x₂ h₁ h₂
  cases hv₁ : crossDefaultVerdict e c₁ s₁ d₁ S <;> cases hv₂ : crossDefaultVerdict e c₂ s₂ d₂ S <;>
    rw [hv₁, hv₂] at h <;> simp only [CrossDefaultVerdict.either] at h <;>
    first
    | exact Or.inl (crossDefaultEvent_of_verdict_met e c₁ s₁ d₁ S hv₁ x₁ h₁)
    | exact Or.inr (crossDefaultEvent_of_verdict_met e c₂ s₂ d₂ S hv₂ x₂ h₂)
    | exact absurd h (by decide)

/--
두 갈래의 판정을 묶은 값이 사유가 서지 않는다고 내면, 받아들일 수 있는 어느 두 상당액에서도 두 갈래가 다 서지
않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
1992년 판의 두 갈래나 영의 문턱을 합친 두 갈래가 다 디폴트가 없거나 문턱 통화의 합이 문턱에 못 미치고 금액이
양수인 다른 통화 채무가 없는데, 어떤 환산에서 한 갈래의 사유가 서는 사례가 관측되어야 한다.

**가정과 그 배제 사례(T-4·T-5):** 두 갈래마다 상당액이 받아들일 수 있는 값이라는 것을 진술문의 인자로 둔다. 그
가정이 배제하는 것은 금액이 양수인 다른 통화 채무가 없는 갈래에서 상당액이 양수인 자리다. 갈래마다 문턱과 문턱
통화를 따로 받는다.

**T-3 분류:** 기여다. 갈래마다 판정해 묶는 자리에서도 사유가 서지 않는다는 판정이 환산에 흔들리지 않는다는 것을
구조 안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5281
theorem not_crossDefaultEvent_of_either_notMet {ι Party Obs Ext Lvl Currency : Type}
    [DecidableEq Currency]
    (e : Env ℤ Obs Ext Lvl) (c₁ c₂ : Currency) (s₁ s₂ : ThresholdSpec) (d₁ d₂ : ι → Bool)
    (S : ClaimSet ι Party ℤ Obs Ext Lvl Currency) :
    (crossDefaultVerdict e c₁ s₁ d₁ S).either (crossDefaultVerdict e c₂ s₂ d₂ S) = .notMet →
      ∀ x₁ x₂, AdmissibleEquivalent e c₁ d₁ S x₁ → AdmissibleEquivalent e c₂ d₂ S x₂ →
        ¬ (crossDefaultEventGiven e c₁ s₁ d₁ S x₁ ∨ crossDefaultEventGiven e c₂ s₂ d₂ S x₂) := by
  intro h x₁ x₂ h₁ h₂ hev
  cases hv₁ : crossDefaultVerdict e c₁ s₁ d₁ S <;> cases hv₂ : crossDefaultVerdict e c₂ s₂ d₂ S <;>
    rw [hv₁, hv₂] at h <;> simp only [CrossDefaultVerdict.either] at h <;>
    first
    | exact absurd h (by decide)
    | (rcases hev with hev | hev
       · exact not_crossDefaultEvent_of_verdict_notMet e c₁ s₁ d₁ S hv₁ x₁ h₁ hev
       · exact not_crossDefaultEvent_of_verdict_notMet e c₂ s₂ d₂ S hv₂ x₂ h₂ hev)

end CrisisFramework.Accounting
