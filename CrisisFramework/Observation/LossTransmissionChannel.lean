/-
관측층 — 손실 전달 사슬의 공시 경로

규율: L-14(값을 담지 않는다), L-10(관측층은 무차원), D-2(docstring 3항목),
      D-3(실제 역사 사례), T-2(반증 조건), T-3(분류), A-3(witness), A-8(논리 결합의 증거).

**값을 담지 않는다.** 이 파일은 어느 공시 경로가 무엇을 내는지의 명세만 담고 금액을 담지 않는다.
금액은 회계층이 익스포저와 담보와 자기자본을 수로 맞대어 낸다.

**채널을 사슬의 칸마다 가르지 않고 하나로 둔다.** 장부에 닿은 손실의 금액과 그것을 낳은 상환 실패와
두 부담의 가름이 전부 같은 결손을 내므로, 칸마다 채널을 세우면 증거 인스턴스와 정리가 그 자리마다
되풀이된다. `network-9` 가 세운 두 채널이 같은 꼴로 섰다.

**금액의 칸이 묻는 것은 보유자의 장부에 손실로 닿은 금액이다.** 회계층의 생존자 부담은 부도 뒤의
회수와 제3자의 보전 앞의 몫이고 그 가운데 자기자본에 닿는 부분이 회계 체제와 회수와 보전에 따라
갈리므로, 회수 앞의 청구액을 내는 경로는 그 칸에서 거짓이다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import CrisisFramework.Observation.AssetCompositionChannel
import CrisisFramework.Observation.CompetencyQuestion
import CrisisFramework.Observation.SwapLineChannel

namespace CrisisFramework.Observation

/--
손실 전달 사슬의 공시 경로.

**대응 비형식 개념:** 어느 보유자의 자기자본이 어느 의무자의 상환 실패로 줄었는지를 공표 수치에서
읽을 수 있는가. 그 읽기가 서려면 보유자의 장부에 손실로 닿은 금액과 그것을 낳은 상환 실패가 같은
경로에서 함께 나와야 하며, 둘 가운데 하나만 내는 경로로는 그 귀속이 서지 않는다. 회수와 보전 앞의
청구액은 장부에 닿은 금액이 아니다.

**이 정의가 배제하는 사례:**
손상 판정이 체제에 따라 갈리는 자리. 역사적 원가에 손상을 붙인 실무 체제에서 그 판정이 유사 거래의
할인율로 이뤄지면 시가에 가까워지므로, 같은 상환 실패가 체제마다 다른 금액으로 장부에 서거나 서지
않는다. 이 명세는 어느 경로가 그 금액을 내는가만 받으며 그 금액을 정하는 체제를 받지 않는다
(Plantin · Sapra · Shin 2007).
조달처: E-16 §2-5 「장부가 평가익을 반영하지 않으니 실현하려고 판다」

**기각한 대체 정의:**
읽는 칸을 하나로 두는 안. 그 귀속이 금액과 상환 실패의 곱으로만 서므로 칸을 하나로 두면 어느 쪽이
빠져서 귀속이 서지 않는지가 구조에 남지 않는다. 두 부담의 가름을 읽는 칸을 두지 않는 안도 기각했다.
증거금 규범이 그 가름을 자기 문면으로 들고 그 문면이 공시 경로의 하나이므로, 그 칸을 빼면 규범이 드는
것과 수치가 내는 것이 같은 자리에서 맞대어지지 않는다.

**수 체계를 받지 않는다.** 칸이 전부 판정과 열거이며 수를 들지 않는다.
-/
-- DD:CF-5077
structure LossTransmissionChannel (Party : Type) where
  /-- 그 경로가 보유자의 장부에 손실로 닿은 금액을 보유자별로 내는가. -/
  readsSurvivorLoss : Bool
  /-- 그 경로가 그 부담을 낳은 상환 실패를 의무자 단위로 내는가. -/
  readsObligorFailure : Bool
  /-- 그 경로가 두 부담의 가름을 문면으로 드는가. -/
  statesBearerSplit : Bool
  /-- 그 경로의 공시를 받는 쪽. -/
  recipient : DisclosureRecipient
  /-- 그 경로가 내는 값의 성질. -/
  provenance : MeasurementProvenance
  deriving Repr

/--
witness (A-3).

**무엇을 증거하는가.** `LossTransmissionChannel` 이 비어 있지 않다. 세 칸을 하나도 내지 않는 경로이며
존재 정리는 이 값을 딛지 않는다.
-/
-- DD:CF-5077
def LossTransmissionChannel.noSource : LossTransmissionChannel Unit where
  readsSurvivorLoss := false
  readsObligorFailure := false
  statesBearerSplit := false
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
그 경로가 귀속을 답하는가.

**대응 비형식 개념:** 그 경로 하나로 어느 상환 실패가 어느 보유자의 자기자본을 줄였는지가 서는가.
장부에 닿은 금액과 상환 실패를 함께 내야 서므로 두 칸의 곱이다.

**이 정의가 배제하는 사례:**
두 경로를 맞대어 귀속을 복원하는 자리. 감독 보고가 의무자 단위를 내고 공시가 금액을 낼 때 그 둘을
맞대면 귀속이 설 수 있으나, 받는 쪽이 갈려 한쪽만 보는 관측자에게는 그 맞댐이 서지 않는다. 이 판정은
한 경로를 단위로 두며 경로 사이의 맞댐을 받지 않는다(BCBS · IOSCO 2020).
조달처: E-43 §2-5 「자본은 그 주체의 활동 전체가 공유한다」

**기각한 대체 정의:**
세 칸의 곱으로 두는 안. 두 부담의 가름을 문면으로 드는 것은 규범이 이미 하는 일이고 그것이 수치의
귀속을 세우지 않으므로, 그 칸을 곱에 넣으면 규범을 드는 경로가 귀속을 답하는 것으로 읽힌다. 합으로
두는 안도 기각했다. 합으로 두면 금액만 내는 경로가 귀속을 답하는 것이 되어 그 결손이 사라진다. 의무자가
어느 절차에 들었는지를 가리지 않고 상환 실패를 담는지의 칸을 이 곱에 넣는 안도 기각했다. 그 칸은 도산
절차의 청구 기록이 두 칸을 다 낸다고 둘 때 그 범위를 막으려는 것인데, 그 기록의 금액은 회수와 청구의
이전 앞의 신고액이어서 금액의 칸이 그 기록에서 이미 거짓이고(E-114 §5-2 · E-114 §5-4), 넣으면 범위가
넓은 경로가 서는 자리에서 관측 판정이 성립으로 바뀌어 짝마다 장부에 닿은 금액이 재어지지 않는다는
판정과 어긋난다.

**수 체계를 받지 않는다.** 판정이 참거짓이며 수를 들지 않는다.
-/
-- DD:CF-5077
def LossTransmissionChannel.answersAttribution {Party : Type}
    (c : LossTransmissionChannel Party) : Bool :=
  c.readsSurvivorLoss && c.readsObligorFailure

/--
손상 공시의 경로.

**대응 비형식 개념:** 보유자가 자기 장부에서 인식한 손상을 공표하는 자리. 그 금액이 기간 합계로 나오고
그것을 낳은 개별 상환 실패가 그 자리에서 나오지 않는다.

**이 정의가 배제하는 사례:**
그 금액이 체제에 따라 서지 않는 자리. 손상을 붙이지 않은 역사적 원가 체제에서는 그 상환 실패가 장부에
금액으로 서지 않으므로, 같은 사건에서 이 경로가 아무 값도 내지 않는다. 이 값은 그 체제가 손상을 붙인
자리를 받으며 붙이지 않은 체제를 받지 않는다(Plantin · Sapra · Shin 2007).
조달처: E-16 §6 「역사적 원가에 손상(impairment)을 붙인 실무 체제에 대한 저자들의 예측」

**기각한 대체 정의:**
받는 쪽을 감독자로 두는 안. 손상이 재무제표의 자리이고 그 제표가 일반 독자에게 공표되므로 받는 쪽이
공개 독자다. 값의 성질을 추정으로 두는 안도 기각했다. 그 금액이 공표된 제표의 수치이고 작성자의 추정이
그 안에 들어 있더라도 그 경로가 내는 것은 공표된 보고다.

**수 체계를 받지 않는다.** 다섯 칸이 전부 판정과 열거다.
-/
-- DD:CF-5077
def impairmentDisclosure : LossTransmissionChannel Unit where
  readsSurvivorLoss := true
  readsObligorFailure := false
  statesBearerSplit := false
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
증거금 규범이 드는 경로.

**대응 비형식 개념:** 규범이 두 부담의 가름을 자기 문면으로 드는 자리. 마진이 채무자 부담이고 자본이
생존자 부담이라는 것을 그 문면이 적으나 어느 보유자가 얼마를 졌는지는 적지 않는다.

**이 정의가 배제하는 사례:**
규범이 재는 손실이 실현된 손실이 아닌 자리. 개별 익스포저에 걸린 자본 요건이 상대방이 부도났을 때의
손실이 아니라 그 부도 확률로 가중된 손실을 덮도록 설계되어 있으므로, 그 문면이 드는 금액은 실현된
부담이 아니다. 이 값은 그 가름을 드는 칸만 참으로 두고 금액을 내는 두 칸을 거짓으로 둔다
(BCBS · IOSCO 2020).
조달처: E-43 §2-5 「부도 확률로 가중된 손실을 덮도록 설계되어 있다」

**기각한 대체 정의:**
이 경로를 목록에 두지 않는 안. 목록에 두지 않으면 규범이 그 가름을 드는 사실이 관측층에 서지 않고, 그
가름을 용어집이 등재한 근거가 어느 경로에도 닿지 않는다. 금액을 내는 칸을 참으로 두는 안도 기각했다.
그 규범이 드는 것은 요건의 산정 기준이고 실현된 부담의 금액이 아니다. 받는 쪽을 감독 당국으로 두는
안도 기각했다. 그 규범은 바젤위원회와 국제증권감독기구가 함께 공표한 보고서여서 누구나 그 문면을
읽고, 같은 층의 담보 사슬 정의역 경로 파일이 정책의 문면을 드는 경로의 받는 쪽을 공개 독자로 둔다.

**수 체계를 받지 않는다.** 칸이 전부 판정과 열거다.
-/
-- DD:CF-5077
def marginRequirementNorm : LossTransmissionChannel Unit where
  readsSurvivorLoss := false
  readsObligorFailure := false
  statesBearerSplit := true
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
도산 절차의 청구 기록의 경로.

**대응 비형식 개념:** 도산 사건에 든 채무자에 대해 채권자마다 사건이 열린 날 기준의 청구액과 담보
재산의 가치와 담보된 몫과 담보되지 않은 몫을 드는 기록. 의무자의 도산 사건과 그 의무자에 대한 청구를
짝마다 내되, 그 금액은 채권자가 신고한 회수 앞의 청구액이어서 보유자의 장부에 손실로 닿은 금액이
아니다(E-114 §2-2 · E-114 §5-1 · E-114 §5-2). 그 기록이 의무자 단위로 내는 것은 그 채무자의 도산
사건이고, 청구마다의 불이행은 담보된 청구와 리스에 기초한 청구에서만 금액으로 선다(E-114 §5-5).

**이 정의가 배제하는 사례:**
청구가 거래된 자리. 청구 신고서의 지침이 청구를 액면보다 낮은 값에 사들이는 주체를 들고 신고서가 취득한
청구에서 넘긴 마지막 보유자의 이름만 적게 하고 그 값을 적게 하지 않으므로, 신고한 보유자와 그 전에
청구를 판 보유자가 갈리고 판 쪽이 진 몫은 이 기록에 서지 않는다(Official Form 410 지침 2024).
조달처: E-114 §2-5 「일부 주체가 청구를 액면보다 낮은 값에 사들이려 하며」

**기각한 대체 정의:**
금액의 칸을 참으로 두는 안. 그 기록이 드는 담보되지 않은 몫이 생존자 부담과 같은 꼴이나 채권자가
신고한 회수 앞의 값이어서(E-114 §5-2 · E-114 §5-5), 참으로 두면 손상 공시가 같은 칸에서 내는 장부에
닿은 손실과 칸의 뜻이 갈린다. 상환 실패의 칸을 거짓으로 두는 안도 기각했다. 그 칸이 묻는 것은 그
부담을 낳은 실패가 어느 의무자의 것인가이고 그 기록이 채무자의 도산 사건을 공개 기록으로 내므로
거짓이며, 두면 그 기록이 귀속에 닿는 자리가 목록에서 사라진다.

**수 체계를 받지 않는다.** 칸이 전부 판정과 열거다.
-/
-- DD:CF-5077
def bankruptcyClaimRecord : LossTransmissionChannel Unit where
  readsSurvivorLoss := false
  readsObligorFailure := true
  statesBearerSplit := true
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
손실 전달 사슬의 공시 경로 목록.

**대응 비형식 개념:** 손실 전달 사슬을 묻는 관측자가 가진 경로 전량. 이 목록이 전수라고 주장하지
않으며, `network-10` 이 조달한 자리에서 나온 손상 공시와 증거금 규범과 `bypass2-14` 가 조달한 도산
절차의 청구 기록이다.

**이 정의가 배제하는 사례:**
목록 밖의 경로. 중앙은행이 담보 틀의 적격성 판정에서 쓰는 내부 자료가 그 부류이며, 그 자료가 공시로
나오지 않으므로 이 목록이 받지 않는다. 영란은행의 틀이 자기 공시가 불완전함을 문면으로 적는 것이 그
자리다(영란은행 2026).
조달처: E-49 §2-13 「그리고 정부보증 은행채 제도의 적격성이 재량으로 심사된다」

**기각한 대체 정의:**
전수라고 적는 안. 뭉치 밖의 경로를 `network-10` 이 조사하지 않았으므로 전수 주장을 세울 근거가 없다.
목록을 두지 않고 판정을 경로마다 따로 쓰는 안도 기각했다. 목록이 없으면 관측 결과를 내는 함수가 받을
변이 서지 않는다. 도산 절차의 청구 기록을 경로로 더하지 않고 이 목록과 분류 문단의 문면만 고치는 안도
기각했다. 그러면 목록이 `bypass2` 가 확보한 경로를 빠뜨리고, 상환 실패를 의무자 단위로 내는 경로가
실재한다는 것이 관측 판정에 들지 않아 결손이 어느 재료에서 서는지가 흐려진다.

**수 체계를 받지 않는다.** 목록이 경로를 들며 수를 들지 않는다.
-/
-- DD:CF-5077
def lossTransmissionChannels : List (LossTransmissionChannel Unit) :=
  [impairmentDisclosure, marginRequirementNorm, bankruptcyClaimRecord]

/--
그 목록에서 귀속이 관측되는가.

**대응 비형식 개념:** 가진 경로 가운데 하나라도 귀속을 답하면 관측이 서고, 하나도 답하지 않으면 측정
소스가 없어서 판정되지 않는다.

**이 정의가 배제하는 사례:**
판정되지 않는 까닭이 소스의 부재가 아닌 자리. 담보 계약의 두 양식이 신용보전금액을 한 식으로 두면서
법적 성질로 갈리므로 같은 사건의 판정이 법문에서 갈리는 자리가 있고, 그것은 소스의 부재가 아니라 법문의
모호다. 이 함수는 그 까닭을 내지 않고 소스의 부재만 낸다(ISDA 1995 · 1994).
조달처: E-43 §2-7 「둘 다 신용보전금액을 익스포저에 독립금액을 더하고 문턱을 뺀 값으로 두며, 음수가 되면 0 으로」

**기각한 대체 정의:**
거짓을 내는 안. 소스가 없다는 것과 그 명제가 거짓이라는 것이 다르고, 관측층이 그 둘을 가르는 열거를
이미 들고 있으므로 거짓을 내면 그 가름이 사라진다. 경로의 수를 받아 임계를 두는 안도 기각했다. 하나가
답하면 귀속이 서므로 임계가 하나보다 클 근거가 없다.

**수 체계를 받지 않는다.** 판정이 열거를 내며 수를 들지 않는다.
-/
-- DD:CF-5077
def lossTransmissionObserved {Party : Type}
    (chs : List (LossTransmissionChannel Party)) : ObservedTruth :=
  if chs.any (fun c => c.answersAttribution) then ObservedTruth.holds
  else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource

/--
귀속 판정의 두 인자가 각각 홀로 값을 가른다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 두 인자 가운데 하나만 참인 경로에서 그 판정이
참을 내는 것. 네 증인이 그 네 조합을 전부 들므로 그런 배치가 설 수 없고, 반증은 그 곱이 합으로 바뀐
구현에서만 온다.

**가정을 두지 않는다.** 증인이 네 조합을 자기 값으로 들고 가정이 서지 않는다.

**T-3 분류:** 보조 보정이 아니다. 논리 결합을 세우는 자리마다 각 인자가 홀로 값을 가르는 경로를
증거로 들라는 요구가 이 자리에 걸리고, 그 증거가 없으면 그 결합을 뒤집은 변이가 통과한다.
-/
-- DD:CF-5077
theorem loss_transmission_answer_pins_each_conjunct :
    ∃ c₁ c₂ c₃ c₄ : LossTransmissionChannel Unit,
      c₁.answersAttribution = true ∧ c₂.answersAttribution = false ∧
        c₃.answersAttribution = false ∧ c₄.answersAttribution = false ∧
          c₂.readsSurvivorLoss = true ∧ c₃.readsObligorFailure = true ∧
            c₄.readsSurvivorLoss = false ∧ c₄.readsObligorFailure = false := by
  -- 두 인자가 함께 참인 경로와 금액만 내는 손상 공시와 상환 실패만 내는 도산 절차의 청구 기록과 두
  -- 인자가 함께 거짓인 규범을 든다. 세 칸을 하나도 내지 않는 증거 인스턴스는 딛지 않는다. 칸마다
  -- 정의를 계산하면 값이 나오므로 `rfl` 로 닫힌다.
  exact ⟨
    { readsSurvivorLoss := true, readsObligorFailure := true, statesBearerSplit := false,
      recipient := DisclosureRecipient.publicReader,
      provenance := MeasurementProvenance.officialReport },
    impairmentDisclosure,
    bankruptcyClaimRecord,
    marginRequirementNorm,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/--
그 경로 목록에서 귀속이 판정되지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 그 목록의 어느 경로가 장부에 닿은 금액과 상환
실패를 함께 내는 것. 손상 공시가 장부에 닿은 금액을 보유자 단위로 내되 상환 실패를 내지 않고, 도산
절차의 청구 기록이 상환 실패를 의무자 단위로 내되 장부에 닿은 금액을 내지 않으며, 규범이 가름만
드므로 그런 경로가 그 목록에 없다. 반증은 의무자와 보유자의 짝마다 장부에 닿은 금액을 내는 경로가
그 목록에 더해지는 회차에서 온다.

**가정을 두지 않는다.** 그 목록이 상수이므로 가정이 서지 않는다.

**T-3 분류:** 보조 보정이 아니다. 이 진술이 `network-10` 이 세운 관측층 산출이며, 이 목록의 경로로는
의무자와 보유자의 짝마다 장부에 닿은 금액이 서지 않는다는 것이 관측층에 등재되는 결손이다. 목록 밖의
경로는 이 진술이 재지 않는다.
-/
-- DD:CF-5077
theorem loss_transmission_observed_undetermined :
    lossTransmissionObserved lossTransmissionChannels
      = ObservedTruth.undetermined UndeterminedReason.noMeasurementSource := by
  -- 목록이 상수이고 판정이 그 위의 계산이므로 `rfl` 로 닫힌다.
  rfl

end CrisisFramework.Observation
