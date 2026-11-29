/-
관측층 — 자기 담보화의 공시 경로

규율: L-14(관측층은 값을 담지 않고 사상의 명세만 담는다), L-10(무차원), L-9(import 방향은
      단방향), A-3(witness 의무), D-1·D-2(docstring 3항목), D-8(witness 의 서술),
      C-9(전면 `simp` 금지), A-8(논리 결합마다 홀로 값을 가르는 자리의 증거),
      T-2(반증 조건), T-3(기여 분류).

**이 파일이 세우는 것은 자기 담보화의 두 재료가 어느 공시에서 읽히고 그 공시가 어느 제공을 덮는가의
명세다.** 정의층이 그 판정을 제공자와 담보물 발행자의 같음으로 세우므로 그 둘이 다 읽혀야 그 판정이
관측된다. 같은 증권이 누가 들고 있는지에 따라 다른 등급을 받으므로 그 판정은 증권이 아니라 제공에
붙는다(E-49 §3-4).

**두 재료가 한 공개 서식에서 함께 읽히는 자리는 머니마켓펀드가 레포로 받은 담보다.** 그 펀드의 월간
보유 보고 서식이 레포마다 거래상대와 담보 증권의 발행자를 들게 하므로 그 범위에서 제공마다 두 재료가
맞대어지나(E-113 §4-1), 담보를 받은 쪽이 그 펀드가 아닌 제공은 그 서식에 서지 않는다(E-113 §4-3).
중앙은행이 받는 담보를 제공 단위로 드는 공시는 이 읽기가 확보한 경로에 없다.

**범위를 칸으로 두고 답 판정의 논리곱에 넣는다.** 경로가 담보를 받은 쪽을 가리지 않고 제공을 담는지를
칸으로 들어, 두 재료를 내는 경로가 서도 그 범위 밖의 제공이 재어지지 않는다는 것을 답 판정이 낸다. 같은
층의 통화별 담보 여력 경로와 소유권 경로가 덮는 범위의 칸을 답 판정에 넣은 꼴을 따른다.

**값을 담지 않는다.** 등급도 금액도 이 파일에 서지 않고 그것을 내는 경로가 있는가만 선다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import CrisisFramework.Observation.AssetCompositionChannel
import CrisisFramework.Observation.CompetencyQuestion
import CrisisFramework.Observation.SwapLineChannel

namespace CrisisFramework.Observation

/--
자기 담보화의 공시 경로.

**대응 비형식 개념:** 한 공시가 그 판정의 재료를 내는가와 그 공시가 어느 제공을 덮는가. 내놓은 당사자와
담보물의 발행자가 재료이고 경로마다 내는 것과 덮는 제공이 다르다.

**이 정의가 배제하는 사례:**
증권의 발행자가 공표되면 그 판정이 선다고 보는 읽기. 같은 증권이 누가 들고 있는지에 따라 다른 등급을
받으므로 발행자만으로는 그 판정이 서지 않고 내놓은 당사자가 함께 서야 한다(영란은행).
조달처: E-49 §3-4 「같은 증권이 누가 들고 있는지에 따라 다른 등급을 받는다」

**기각한 대체 정의:**
등급의 이동을 드는 칸을 두지 않는 안. 정책이 그 이동을 문면으로 적는 것과 그 이동이 걸린 제공을 공시가
집어내는 것이 다른 사실인데, 빼면 이 결손이 규칙의 부재로 읽힌다. 두 재료를 한 칸으로 접는 안도
기각했다. 월간 보유 보고 서식이 거래상대와 담보의 발행자를 서로 다른 항목으로 들게 하므로(E-113 §3-2 ·
E-113 §3-3) 두 재료가 공시에서 따로 서고, 접으면 한 재료만 내는 경로가 서는 자리에서 결손이 어느
재료에 있는지가 갈리지 않는다. 범위를 칸으로 두지 않는 안도 기각했다. 그러면 그 서식이 그 판정을 답하는
것으로 서서, 중앙은행이 등급을 내리는 담보까지 재어지는 것으로 읽힌다.

**값을 담지 않는다.**
-/
-- DD:CF-5064
structure SelfCollateralizationChannel (Party : Type) where
  /-- 그 경로가 제공마다 내놓은 당사자를 내는가. -/
  readsPledgeProvider : Bool
  /-- 그 경로가 그 담보물의 발행자를 내는가. -/
  readsSecurityIssuer : Bool
  /-- 그 경로가 담보를 받은 쪽을 가리지 않고 제공을 담는가. -/
  coversEveryReceiver : Bool
  /-- 그 경로가 등급의 이동을 문면으로 드는가. -/
  statesGradeStep : Bool
  /-- 그 경로의 공시를 받는 쪽. -/
  recipient : DisclosureRecipient
  /-- 그 경로가 내는 값의 성질. -/
  provenance : MeasurementProvenance

/-- witness (A-3). **무엇을 증거하는가.** `SelfCollateralizationChannel` 이 비어 있지 않다. 어느
칸도 내지 않는 경로 하나를 든다. -/
-- DD:CF-5064
def SelfCollateralizationChannel.noSource : SelfCollateralizationChannel Unit where
  readsPledgeProvider := false
  readsSecurityIssuer := false
  coversEveryReceiver := false
  statesGradeStep := false
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
그 경로가 자기 담보화를 답하는가.

**대응 비형식 개념:** 한 경로만으로 모든 제공에서 그 판정이 재어지는가. 재료 둘이 다 한 경로에서 읽히고
그 경로가 담보를 받은 쪽을 가리지 않고 제공을 담아야 그 판정이 그 경로에서 재어진다.

**이 정의가 배제하는 사례:**
두 재료가 한 서식에서 맞대어지면 그 판정이 모든 제공에서 재어진다고 보는 읽기. 월간 보유 보고 서식이
레포마다 거래상대와 담보의 발행자를 한 공개 서식에서 맞대게 하나 그 범위가 펀드가 받은 담보로
닫히므로(E-113 §4-3), 그렇게 보면 그 범위 밖의 제공이 재어진 것으로 선다(미국 증권거래위원회).
조달처: E-113 §4-1 「담보를 내놓은 쪽과 그 담보의 발행자가 한 공개 서식에서 맞대어진다」

**기각한 대체 정의:**
등급의 이동을 드는 칸을 이 논리곱에 함께 넣는 안. 그 칸은 그 경로가 무엇을 내는가가 아니라 그 규범이
무엇을 적는가이며, 넣으면 정책이 그 이동을 적는 사실이 그 이동이 관측된다는 것으로 세어진다. 범위의
칸을 이 논리곱에 넣지 않고 관측 판정에 따로 거는 안도 기각했다. 그러면 이 판정이 그 경로가 덮는
제공에서 두 재료를 내는지를 묻는 채로 남고 관측 판정의 몸에 논리곱이 하나 더 서며, 같은 층의 통화별
담보 여력 경로와 소유권 경로가 덮는 범위의 칸을 답 판정에 넣은 꼴과 갈린다.

**값을 담지 않는다.** 칸들의 논리곱이며 수 타입을 언급하지 않는다.
-/
-- DD:CF-5064
def SelfCollateralizationChannel.answersSelfCollateralization {Party : Type}
    (ch : SelfCollateralizationChannel Party) : Bool :=
  ch.readsPledgeProvider && ch.readsSecurityIssuer && ch.coversEveryReceiver

/--
적격담보 정책을 공표하는 경로.

**대응 비형식 개념:** 중앙은행이 어느 담보를 어느 등급으로 받는지를 공표하는 문서. 담은 자산의
조성자에 거는 등급의 이동을 문면으로 들고 그 이동이 걸린 제공은 들지 않는다. 그 이동이 자기 발행의
배치에 걸리는 것은 발행자가 담은 자산을 스스로 조성한 자리다(E-49 §2-9).

**이 정의가 배제하는 사례:**
정책이 그 배치를 적으면 그 배치가 공시된다고 보는 읽기. 그 정책이 참가자가 조성한 자산을 담은 증권을
한 등급 아래에서 고려한다고 적으면서 어느 참가자가 어느 증권을 내놓았는지는 적지 않으므로, 그렇게 보면
규칙의 문면이 값을 가진 관측으로 선다(영란은행).
조달처: E-49 §2-9 「증권화를 담은 증권화는 받지 않는다」

**기각한 대체 정의:**
이 경로를 두지 않는 안. 정책이 그 이동을 적는다는 사실이 사라지고, 이 결손이 규칙의 부재인지 공시의
결손인지가 갈리지 않는다.

**값을 담지 않는다.**
-/
-- DD:CF-5064
def collateralEligibilityPolicy : SelfCollateralizationChannel Unit where
  readsPledgeProvider := false
  readsSecurityIssuer := false
  coversEveryReceiver := false
  statesGradeStep := true
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
증권 단위 보유 명세를 공표하는 경로.

**대응 비형식 개념:** 보유 증권마다 발행자와 범주와 금액을 공개 웹사이트에 올리게 하는 규칙. 그
발행자는 펀드가 보유한 증권의 발행자이고, 펀드가 레포로 받은 담보는 범주로만 가르며 레포에서 이름 칸이
무엇을 드는지를 적지 않는다(E-113 §2-1). 그래서 제공의 두 재료를 어느 쪽도 내지 않고, 월간 보유 보고
서식의 공개분으로 가는 링크를 둘 뿐이다(E-113 §2-2).

**이 정의가 배제하는 사례:**
웹사이트 명세의 이름 칸이 레포에서 받은 담보의 발행자를 든다고 보는 읽기. 그 항이 레포에서 그 칸이
무엇을 드는지를 적지 않고 담보를 범주로만 가르므로, 그렇게 보면 범주가 발행자로 읽힌다(미국
증권거래위원회).
조달처: E-113 §2-1 「담보 증권의 명세를 들게 하지 않는다」

**기각한 대체 정의:**
이 경로가 받은 담보의 발행자를 낸다고 두는 안. 그 규칙이 보유 증권마다 발행자의 이름을 들게 하나 그
발행자는 펀드가 보유한 증권의 발행자이고 레포의 담보는 범주로만 가르므로, 낸다고 두면 보유 증권의
발행자가 받은 담보의 발행자로 읽힌다.

**값을 담지 않는다.**
-/
-- DD:CF-5064
def securityLevelHoldingDisclosure : SelfCollateralizationChannel Unit where
  readsPledgeProvider := false
  readsSecurityIssuer := false
  coversEveryReceiver := false
  statesGradeStep := false
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
머니마켓펀드의 월간 보유 보고 서식을 공표하는 경로.

**대응 비형식 개념:** 머니마켓펀드가 매월 내는 포트폴리오 보유 보고의 공개 서식. 매월 다섯째 영업일까지
내고(E-113 §3-1), 레포마다 발행자 칸에 거래상대를 들고 담보 증권마다 발행자의 이름과 LEI 를 들게
한다(E-113 §3-2 · E-113 §3-3). 그래서 펀드가 레포로 받은 담보에서 두 재료를 다 내나, 담보를 받은 쪽이
그 펀드가 아닌 제공은 덮지 않는다.

**이 정의가 배제하는 사례:**
그 서식이 담보를 받은 쪽을 가리지 않고 제공을 담는다고 보는 읽기. 그 서식이 머니마켓펀드가 보유한 것을
드는 규범이므로 담보를 받은 쪽이 그 펀드가 아닌 제공은 그 서식에 서지 않고, 그렇게 보면 중앙은행이 받는
담보의 판정까지 재어지는 것으로 선다(미국 증권거래위원회).
조달처: E-113 §4-3 「담보를 받은 쪽이 머니마켓펀드가 아닌 제공은 이 경로에 서지 않는다」

**기각한 대체 정의:**
이 경로가 담보를 받은 쪽을 가리지 않고 제공을 담는다고 두는 안. 그러면 이 경로가 그 판정을 답하는 것으로
서서 중앙은행이 받는 담보까지 재어지는 것으로 읽힌다. 이 경로가 제공자를 내지 않는다고 두는 안도
기각했다. 그 서식이 레포의 발행자 칸에 거래상대를 들게 하므로 거짓이며, 그러면 결손의 자리가 재료로
옮겨져 범위의 결손이 흐려진다.

**값을 담지 않는다.**
-/
-- DD:CF-5064
def moneyMarketFundHoldingsReport : SelfCollateralizationChannel Unit where
  readsPledgeProvider := true
  readsSecurityIssuer := true
  coversEveryReceiver := false
  statesGradeStep := false
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
자기 담보화의 공시 경로 목록.

**대응 비형식 개념:** 이 읽기가 확보한 경로 전부. 두 재료를 다 내는 경로는 월간 보유 보고 서식뿐이고 그
범위가 펀드가 레포로 받은 담보로 닫히며, 어느 경로도 담보를 받은 쪽을 가리지 않고 제공을 담지 않는다.

**이 정의가 배제하는 사례:**
경로가 여럿이면 그 합집합이 모든 제공을 덮는다고 보는 읽기. 영란은행의 정책이 등급을 내리는 배치는 그
은행이 받는 담보에 걸리고 두 재료를 내는 서식은 펀드가 받은 담보만 들므로(E-113 §4-3), 합쳐도 그 은행이
받는 담보의 두 재료는 서지 않는다(영란은행).
조달처: E-49 §2-9 「참가자가 originate 한 자산을 담은 커버드본드와 증권화는 Level B 로 받지 않고」

**기각한 대체 정의:**
목록을 비우고 소스 없음을 바로 적는 안. 그러면 월간 보유 보고 서식이 펀드가 받은 담보에서 두 재료를 다
낸다는 사실이 사라지고, 이 결손이 재료가 아니라 범위에서 선다는 것이 갈리지 않는다.

**값을 담지 않는다.**
-/
-- DD:CF-5064
def selfCollateralizationChannels : List (SelfCollateralizationChannel Unit) :=
  [collateralEligibilityPolicy, securityLevelHoldingDisclosure, moneyMarketFundHoldingsReport]

/--
자기 담보화가 그 경로 목록에서 관측되는가.

**대응 비형식 개념:** 그 판정의 값을 외부 관측자가 모든 제공에서 낼 수 있는가. 낼 수 있으면 성립을 내고
낼 수 없으면 측정 소스 없음을 낸다.

**이 정의가 배제하는 사례:**
발행자가 공표되어 있으면 그 판정이 재어진다고 보는 읽기. 같은 증권이 누가 들고 있는지에 따라 다른 등급을
받으므로 발행자만으로는 그 판정이 서지 않는다(영란은행).
조달처: E-49 §3-4 「같은 증권이 누가 들고 있는지에 따라 다른 등급을 받는다」

**기각한 대체 정의:**
구조가 그 대상을 담지 않는다는 까닭을 내는 안. 정의층이 그 판정을 세우므로 담는 대상이 있으며, 그러면
조달로 풀릴 수 있는 결손이 구조의 결손으로 적힌다. 귀속이 유일하지 않다는 까닭을 내는 안도 기각했다.
제공자는 제공마다 하나로 정해지고 월간 보유 보고 서식이 그 범위에서 그것을 공시하므로, 귀속의 유일성은
이 자리의 까닭이 아니다.

**값을 담지 않는다.** 목록 접기와 열거의 생성자만 쓴다.
-/
-- DD:CF-5064
def selfCollateralizationObserved {Party : Type}
    (chs : List (SelfCollateralizationChannel Party)) : ObservedTruth :=
  if chs.any (fun c => c.answersSelfCollateralization) then ObservedTruth.holds
  else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource

/--
그 답이 각 인자에서 홀로 값을 가른다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 어느 인자 하나가 거짓인 자리에서 참을 내야 한다. 그 관측은 그 판정이 논리곱이 아니라는 뜻이며,
그러면 두 재료를 내되 범위가 닫힌 경로나 재료 하나를 내지 않는 경로가 그 판정을 답하는 것으로 세어진다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 경로의 값을 전개하면 증명이 닫히므로 기여 목록에 들지 않는다. 결론을
부정한 사본이 컴파일에 실패하는 것만으로는 그 사본이 어느 증거 위에서 재어졌는지가 서지 않으므로, 각
인자가 홀로 값을 가르는 자리를 이 정리가 든다.

**갱신 문법으로 각 인자가 홀로 값을 가르는 자리를 든다.** 칸이 모두 참인 경로가 실재하는 인스턴스에
서지 않으므로 새 경로를 세우지 않고, 월간 보유 보고 서식의 범위의 칸만 바꾼 것과 거기서 재료의 칸을
하나씩 더 바꾼 것을 리터럴로 든다.
-/
-- DD:CF-5064
theorem self_collateralization_answer_pins_each_conjunct :
    collateralEligibilityPolicy.answersSelfCollateralization = false
      ∧ securityLevelHoldingDisclosure.answersSelfCollateralization = false
      ∧ moneyMarketFundHoldingsReport.answersSelfCollateralization = false
      ∧ ({ moneyMarketFundHoldingsReport with
            coversEveryReceiver := true } :
              SelfCollateralizationChannel Unit).answersSelfCollateralization = true
      ∧ ({ moneyMarketFundHoldingsReport with
            coversEveryReceiver := true, readsPledgeProvider := false } :
              SelfCollateralizationChannel Unit).answersSelfCollateralization = false
      ∧ ({ moneyMarketFundHoldingsReport with
            coversEveryReceiver := true, readsSecurityIssuer := false } :
              SelfCollateralizationChannel Unit).answersSelfCollateralization = false := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/--
월간 보유 보고 서식이 두 재료를 다 내되 담보를 받은 쪽을 가리지 않고 제공을 담지는 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 서식이 두 재료 가운데 하나를 내지 않거나 담보를 받은 쪽을 가리지 않고 제공을 담아야 한다. 앞의 관측은
레포의 발행자 칸이나 담보의 명세가 그 재료를 들지 않는다는 뜻이고 뒤의 관측은 그 서식이 펀드가 받은 담보
밖의 제공까지 든다는 뜻이며, 어느 쪽이든 이 결손이 범위에서 선다는 판정이 바뀐다.

**가정을 두지 않는다.**

**T-3 분류:** 기여다. 자기 담보화의 두 재료가 한 공개 서식에서 함께 읽히되 그 범위가 펀드가 받은 담보로
닫힌다는 것을 드는 유일한 자리이며, 이 결손이 재료가 아니라 범위에서 선다는 것이 해소 경로를 가르므로
기여 목록에 든다.
-/
-- DD:CF-5064
theorem holdings_report_reads_both_materials_within_scope :
    moneyMarketFundHoldingsReport.readsPledgeProvider = true
      ∧ moneyMarketFundHoldingsReport.readsSecurityIssuer = true
      ∧ moneyMarketFundHoldingsReport.coversEveryReceiver = false := by
  exact ⟨rfl, rfl, rfl⟩

/--
자기 담보화의 관측이 측정 소스 없음으로 선다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 경로 목록에서 답이 성립으로 서야 한다. 그 관측은 그 판정의 값이 공시에서 모든 제공에 대해 재어진다는
뜻이며, 그러면 `network-8` 이 정의층에 세운 자기 담보화의 판정이 공시된 값으로 닫히고 그 결손이 기록될
자리가 없다.

**가정을 두지 않는다.**

**T-3 분류:** 기여다. 관측층에 등재되는 소스 없음이 타입으로 서는 것을 보이고, 그 등재가 `network-8` 이
정의층에 세운 판정에서 두 재료를 내는 경로가 선 뒤에도 실제로 선다는 것이 이 정리의 산출이므로 기여
목록에 든다.
-/
-- DD:CF-5064
theorem self_collateralization_observed_undetermined :
    selfCollateralizationObserved selfCollateralizationChannels
      = ObservedTruth.undetermined UndeterminedReason.noMeasurementSource := by
  rfl

end CrisisFramework.Observation
