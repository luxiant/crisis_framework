/-
관측층 — 소유 관계를 공표하는 경로와 그 경로로 제재 문면의 절단에서 잘렸다는 쪽을 읽는 조립

규율: L-14(관측층은 값을 담지 않고 사상의 명세만 담는다), L-10(관측층은 무차원이며 수치 리터럴도
      금지), L-9(import 방향은 단방향), A-1(`axiom` 금지), A-3(witness 의무), A-8(변이 검사와
      논리 결합의 증거), C-1·C-2(`noncomputable` 과 `Classical` 금지), C-9(전면 `simp` 금지),
      D-1·D-2(docstring 3항목), D-3(배제 사례는 실제 문면), D-7(용어집 선행 등록),
      T-2(반증 조건), T-3(기여 분류), T-4(가정의 명시).

이 파일은 수를 한 번도 쓰지 않는다. 경로가 무엇을 내는가만 `Bool` 로 들고, 시점과 주체는 매개변수로
받아 구체 타입을 박지 않는다.

**이 파일이 세우는 것은 소유 관계를 공표하는 경로와, 그 경로가 셈의 아래 경계를 낼 때 열거되지 않은 주체가
잘렸다는 쪽을 읽는 조립이다.** 제재 문면을 읽는 기존 조립은 열거되지 않은 주체에서 그 종류를 자르는 조치가
있으면 측정 소스 없음을 낸다. 공표된 소유 자료가 몫의 하단을 드는 자리가 있으므로(E-86 §3-2 · E-131 §4-1),
그 하단으로 셈을 돌린 판정이 참 판정의 아래 경계이면 잘렸다는 쪽이 그 자료에서 선다. 그 아래 경계의 셈은
정의층의 `OwnershipLowerBound` 가 세운다.

**경로가 한 셈을 받친다는 판정이 그 경로가 내는 것을 셈마다 묻는다.** 공시를 받는 쪽이 공중이고 값이 보고된
값이며, 두 주체 사이의 관계를 내고 발행 자본에 대한 몫의 아래 경계를 내며, 법인 보유자를 등록 식별자로 집고
관계가 선 날과 그친 날을 관계 자신의 날로 내야 한다. 그 위에 간선마다 몫을 세는 셈은 바로 잇는 관계의 가름을
요구하고, 한 사람의 셈은 과반 지분을 내는 것을 요구한다. 한 사람의 셈이 직접과 간접의 보유를 함께 그 사람의
보유로 세고(E-94 §4-3) 등록부의 구간도 그 둘을 합친 몫이므로(E-131 §4-5) 그 셈에는 바로 잇는 관계의 가름이
필요하지 않고, 한 등록부가 사슬을 가장 가까운 등록 대상 관련 법인에서 멈추므로(E-132 §5-1) 등록부들을 잇는
과반 지분이 필요하다.

**관계 자신의 날을 요구하는 것은 답이 시점마다 서기 때문이다.** 기존 조립이 제재의 문면을 읽는 경로에 시점의
축을 요구하는 것과 같은 축이다. 영국 회사 등록소의 목록 자원은 날짜 칸이 등록소가 알게 된 날이고(E-131 §7-5),
회사가 확인한 날부터 열나흘 안에 알리므로 한 시점의 등록부가 실제의 보유보다 늦게 바뀔 수 있다(E-132 §5-3).
그래서 그 자원의 구간으로 시점의 아래 경계를 세우면 이미 끝난 보유로 잘렸다고 답하는 자리가 선다.

**이 파일의 산출은 조달된 경로 가운데 어느 것도 어느 셈도 받치지 않는다는 것이다.** 미국 은행 조직의 관계 표와
법인식별기호의 관계 기록은 발행 자본에 대한 몫만 빠지고, 영국 회사 등록소의 목록 자원은 한 사람의 셈에서 관계
자신의 날만 빠진다. 그래서 새 조립의 답이 조달된 경로 목록 아래에서 기존 조립의 답과 같고, 그 결손이 소스
없음으로 이 자리에 등재된다. 무엇을 재야 하는지는 경로 구조체의 칸이 정하므로 그 결손은 정의의 공백이 아니라
그 값을 내는 공표의 부재다.

**아래 경계 함수가 참이면 절단이 참이라는 것은 입력의 계약이다.** 열거와 소유 자료를 한 주체로 잇는 동일성
연결과 관계의 시점이 그 계약에 든다. 그 함수가 간선의 색인과 보유자와 발행 주체가 참 망과 같고 몫만 작거나
같은 망에서 절단을 돌린 판정이면, `OwnershipLowerBound` 의 절단 정리가 그 계약을 채운다.

**제재 문면을 읽는 기존 조립을 그대로 두고 이 조립을 그 옆에 둔다.** 기존 조립을 고치면 그 조립의 정리 여럿의
진술이 바뀐다. 관측층 번짐 명세도 고치지 않는다. 경로마다 갈리는 답을 물음마다 하나의 값으로 접으면 경로마다
빠진 칸이 다르다는 산출이 그 값에서 사라진다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import CrisisFramework.Observation.SanctionCutChannel

namespace CrisisFramework.Observation

open CrisisFramework.Definition

/--
소유 관계를 공표하는 경로.

**대응 비형식 개념:** 한 공표가 두 주체 사이의 소유 관계에서 무엇을 내는가. 셈을 공표된 몫의 아래 경계로 돌리려면
관계의 두 끝과 그 몫의 기준과 바로 잇는 관계의 가름이나 과반 지분과 관계의 날과 보유자의 식별이 함께 서야 하고,
경로마다 그 가운데 내는 것이 다르므로 칸마다 따로 받는다.

**이 정의가 배제하는 사례:**
공표된 자료가 지분의 백분율을 들면 그 값을 제재 규정이 세는 몫의 하단으로 읽는 자리. 미국 은행 조직의 자료 사전이
그 백분율을 의결권 있는 증권의 한 종류에 대한 몫으로 정하므로, 그렇게 읽으면 증권의 한 종류에 대한 몫이 발행 자본
전체에 대한 몫의 아래 경계로 서는데 앞의 몫은 뒤의 몫보다 클 수 있다.
조달처: E-86 §9-1 「그러므로 그 백분율은 발행 자본 전체에 대한 몫이 아니라 증권의 한 종류에 대한 몫이다」

**기각한 대체 정의:**
몫의 칸 하나로 경로가 아래 경계를 내는가를 받는 안. 칸이 줄어드나 몫의 기준이 어긋난 경로와 관계의 날을 내지 않는
경로와 바로 잇는 관계를 가르지 않는 경로가 같은 값으로 서고, 그 갈림이 이 파일의 산출을 받치는 자리이므로 접으면
결손의 꼴이 사라진다. 셈의 종류마다 경로를 따로 세우는 안도 기각했다. 한 공표가 여러 셈에 쓰이므로 그 공표의 칸이
셈마다 중복으로 서고, 한 셈에서 받치지 못하는 까닭과 다른 셈에서 받치지 못하는 까닭이 같은 칸에서 오는지가 경로의
가름으로 미리 접힌다.

**용어집의 선행 등록을 받지 않는다.** 공시 경로는 측정 사상을 담는 그릇이어서 형식화의 표현 수단이며, 용어집에 서는
것은 그 경로가 측정하는 소유를 통한 번짐이다.

**값을 담지 않는다.**
-/
-- DD:CF-5338
structure OwnershipDataChannel where
  /-- 그 경로가 두 주체 사이의 관계를 그 두 끝과 함께 내는가. -/
  readsRelation : Bool
  /-- 그 경로가 발행 자본에 대한 몫의 아래 경계를 내는가. 증권의 한 종류에 대한 몫이나 회계 연결의 계량만 내면
      거짓이다. -/
  boundsCapitalShare : Bool
  /-- 그 경로가 바로 잇는 관계를 사이에 다른 주체가 끼는 관계와 갈라 내는가. -/
  separatesDirectHolding : Bool
  /-- 그 경로가 과반 지분의 관계를 아래 경계로 내는가. -/
  readsMajorityStake : Bool
  /-- 그 경로가 관계가 선 날과 그친 날을 그 관계 자신의 날로 내는가. 등록소가 알게 된 날만 내면 거짓이다. -/
  readsRelationDates : Bool
  /-- 그 경로가 법인 보유자를 그 자료 밖에서도 쓰이는 등록 식별자로 집는가. -/
  identifiesHolderByRegistration : Bool
  /-- 그 경로의 공시를 받는 쪽. -/
  recipient : DisclosureRecipient
  /-- 그 경로가 내는 값의 성질. -/
  provenance : MeasurementProvenance

/--
미국 연방준비제도의 국가정보센터가 공개하는 관계 표를 소유 자료 경로로 읽은 것.

**대응 비형식 개념:** 미국 은행 조직과 그 법인 사이의 소유 이력을 부모와 자식과 시작일과 관계의 수준을 열쇠로 드는
공개 자료(E-86 §3-1). 지분 칸과 관계의 수준과 관계가 처음 선 날과 기록의 시작일과 종료일을 함께 들고(E-86 §3-2 ·
E-86 §3-3), 법인을 그 자료 밖에서도 쓰이는 등록 식별자로 집을 수 있다(E-86 §9-5).

**이 정의가 배제하는 사례:**
비은행 회사의 지분 칸을 발행 자본에 대한 몫의 하단으로 읽는 자리. 자료 사전이 비은행 회사와 규정 K 의 투자에서 그
칸이 의결권 있는 증권의 한 종류에 대한 소유 몫의 구간에서 아래 값을 든다고 적으므로, 그 값은 그 종류의 하단이고 발행
자본 전체의 하단이 아니다.
조달처: E-86 §9-1 「의결권 있는 증권의 한 종류에 대한 소유 몫의 구간에서 아래 값을 든다고 적는다」

**기각한 대체 정의:**
몫의 칸을 참으로 두는 안. 은행과 지주회사의 직접 보유자에서 정확한 백분율이 서나 그 백분율도 의결권 있는 증권의 한
종류의 발행 주식에 대한 몫이다(E-86 §9-1). 과반 지분의 칸을 참으로 두는 안도 기각했다. 지배 표지가 감독 법령 아래의
지배를 의결권 증권의 일정 몫 이상의 보유와 이사 과반의 선임과 지배적 영향력의 행사로 풀므로(E-86 §3-2), 그 표지가
참인 관계가 과반 지분의 관계로 서지 않는다.

**값을 담지 않는다.**
-/
-- DD:CF-5338
def nicRelationshipOwnershipChannel : OwnershipDataChannel where
  readsRelation := true
  boundsCapitalShare := false
  separatesDirectHolding := true
  readsMajorityStake := false
  readsRelationDates := true
  identifiesHolderByRegistration := true
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
영국 회사 등록소가 공개 자료 API 의 목록 자원으로 내는 중대한 지배력을 가진 사람의 등록부를 소유 자료 경로로 읽은 것.

**대응 비형식 개념:** 회사마다 중대한 지배력을 가진 개인과 등록 대상 관련 법인을 지배의 성질의 구간과 함께 드는 공개
등록부. 구간이 지분과 의결권의 몫을 사 분의 일 초과와 절반 초과의 하단으로 들고(E-131 §4-1), 법인 보유자를 그 등록부의
등록 번호로 집는다(E-131 §3-2).

**이 정의가 배제하는 사례:**
목록 자원의 날짜 칸을 관계가 선 날과 그친 날로 읽는 자리. 법이 등록 대상이 된 날과 그친 날을 등록 사항과 통지에 들게
하는데 그 칸은 등록소가 알게 된 날로 적히고, 회사가 확인한 날부터 열나흘 안에 알리므로, 그 칸으로 시점의 아래 경계를
세우면 등록소에 아직 알려지지 않은 끝난 보유가 그 시점에 산 보유로 선다.
조달처: E-132 §5-3 「한 시점의 등록부는 실제의 보유보다 확인과 통지에 걸린 만큼 늦게 바뀔 수 있다」

**기각한 대체 정의:**
관계의 날 칸을 참으로 두는 안. 목록 자원의 날짜 칸이 등록소가 그 사람을 알게 된 날과 그친 것을 알게 된 날로 적힌다
(E-131 §7-5). 바로 잇는 관계의 칸을 참으로 두는 안도 기각했다. 한 열쇠의 구간이 직접 보유와 간접 보유를 합친 몫의
구간이다(E-131 §4-5). 과반 지분의 칸을 거짓으로 두는 안도 기각했다. 의결권의 절반 넘는 구간이 그 보유자가 의결권의
과반을 갖는다는 아래 경계를 내고 과반 지분의 첫 경우가 의결권의 과반을 갖는 것이며(E-131 §4-1 · E-131 §2-3), 한 회사의
등록부가 사슬을 가장 가까운 등록 대상 관련 법인에서 멈추므로 등록부들을 그 과반 지분으로 잇는다(E-132 §5-1).

**값을 담지 않는다.**
-/
-- DD:CF-5338
def ukPscRegisterOwnershipChannel : OwnershipDataChannel where
  readsRelation := true
  boundsCapitalShare := true
  separatesDirectHolding := false
  readsMajorityStake := true
  readsRelationDates := false
  identifiesHolderByRegistration := true
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
법인식별기호의 관계 기록을 소유 자료 경로로 읽은 것.

**대응 비형식 개념:** 법인이 보고하고 발급 기관이 검증 수준을 붙여 공표하는 법인 사이의 관계 기록(E-86 §2-4). 직접
연결과 최종 연결의 부모를 가르고 관계 자체의 유효 기간을 시작일과 종료일로 들며(E-86 §2-1 · E-86 §2-2), 법인이
처음부터 법인식별기호로 집힌다(E-86 §9-5).

**이 정의가 배제하는 사례:**
계량 칸의 백분율을 소유의 몫으로 읽는 자리. 관계 기록 형식의 측정 방법 열거가 회계 연결 하나를 들고 단위 열거가
백분율 하나를 드므로, 그 값을 몫의 하단으로 읽으면 연결의 계량이 소유의 아래 경계로 선다.
조달처: E-86 §9-4 「그러므로 그 형식이 드는 백분율은 회계 연결의 계량이고 소유의 몫이 아니다」

**기각한 대체 정의:**
몫의 칸을 참으로 두는 안. 연결의 뜻을 관계의 한정 칸이 드는 회계 기준이 정하고(E-86 §2-1), 그 백분율이 연결의
계량이다. 바로 잇는 관계의 칸을 거짓으로 두는 안도 기각했다. 직접 연결이 가장 가까운 완전 연결 부모를 들고 최종
연결이 가장 먼 완전 연결 부모를 들어 두 관계가 갈린다(E-86 §2-1). 값의 성질을 공식 보고가 아닌 것으로 두는 안도
기각했다. 검증 전의 기록은 공표하지 않고 공표된 기록은 발급 기관이 검증 수준을 붙인 보고이며(E-86 §2-4), 읽는 쪽이
유도한 추정도 여러 계열을 이어 붙인 것도 아니다.

**값을 담지 않는다.**
-/
-- DD:CF-5338
def gleifRelationshipOwnershipChannel : OwnershipDataChannel where
  readsRelation := true
  boundsCapitalShare := false
  separatesDirectHolding := true
  readsMajorityStake := false
  readsRelationDates := true
  identifiesHolderByRegistration := true
  recipient := DisclosureRecipient.publicReader
  provenance := MeasurementProvenance.officialReport

/--
조달된 소유 자료 경로의 목록.

**대응 비형식 개념:** 이 프로젝트의 뭉치가 든 문면에서 두 주체 사이의 소유나 연결을 공표하는 자료. 미국 은행 조직의
관계 표와 영국 회사 등록소의 등록부와 법인식별기호의 관계 기록이 그것이다.

**이 정의가 배제하는 사례:**
제재 목록의 자회사와 모회사 칸을 소유 자료 경로로 넣는 자리. 영국 목록의 PDF 꼴에서 자회사의 칸이 지점을 자회사와
함께 열거하는 항이 있으므로, 그 칸을 넣으면 회사법의 자회사 관계가 아닌 값이 소유의 관계로 선다.
조달처: E-84 §9-3 「그러므로 그 칸은 회사법의 자회사 관계를 드는 값이 아니고, 소유로 번진 주체의 열거로 읽을 수 없다」

**기각한 대체 정의:**
체제마다 경로를 하나씩만 두는 안. 미국 체제에 관계 표만 두면 법인식별기호의 관계 기록이 같은 결손을 다른 기준에서
낸다는 것이 목록에서 사라지고, 두 경로가 모두 발행 자본에 대한 몫을 내지 않는다는 것이 한 경로의 사정으로 읽힌다.

**값을 담지 않는다.**
-/
-- DD:CF-5338
def ownershipDataChannels : List OwnershipDataChannel :=
  [nicRelationshipOwnershipChannel, ukPscRegisterOwnershipChannel, gleifRelationshipOwnershipChannel]

/--
그 경로가 시점마다의 소유 관계에서 발행 자본에 대한 몫의 아래 경계를 공중에게 보고된 값으로 내는가.

**대응 비형식 개념:** 셈이 무엇이든 공표된 몫으로 시점마다의 잘림을 아래 경계로 세우려면 함께 서야 하는 것. 공시를
받는 쪽이 공중이고 값이 보고된 값이며, 두 주체 사이의 관계와 발행 자본에 대한 몫의 하단과 법인 보유자의 등록
식별자와 관계 자신의 날을 내야 한다.

**이 정의가 배제하는 사례:**
등록부의 한 시점의 구간으로 그 시점의 보유를 아래 경계로 세우는 자리. 회사가 확인한 날부터 열나흘 안에 등록소에
알리므로 그 등록부가 실제의 보유보다 늦게 바뀔 수 있고, 관계 자신의 날을 묻지 않으면 이미 끝난 보유로 그 시점에
잘렸다고 답하게 된다.
조달처: E-132 §5-3 「한 시점의 등록부는 실제의 보유보다 확인과 통지에 걸린 만큼 늦게 바뀔 수 있다」

**기각한 대체 정의:**
관계 자신의 날을 묻지 않고 시점의 건전성을 아래 경계 함수의 입력 계약에 맡기는 안. 판정이 넓어져 영국 회사 등록소의
목록 자원이 한 사람의 셈을 받치게 되나, 그 자원만으로는 그 계약을 채울 수 없으므로 받친다는 판정이 공표된 자료로 서지
않는 답을 허락한다. 공시를 받는 쪽과 값의 성질을 묻지 않는 안도 기각했다. 감독 당국에만 가는 보고나 읽는 쪽이 유도한
추정은 일반 관측자가 읽는 아래 경계가 아니다.

**값을 담지 않는다.**
-/
-- DD:CF-5338
def OwnershipDataChannel.boundsDatedShare (c : OwnershipDataChannel) : Bool :=
  (match c.recipient with
    | DisclosureRecipient.publicReader => true
    | DisclosureRecipient.investor => false
    | DisclosureRecipient.supervisor => false
    | DisclosureRecipient.contractParty => false)
  && (match c.provenance with
    | MeasurementProvenance.officialReport => true
    | MeasurementProvenance.staffEstimate => false
    | MeasurementProvenance.mixedSeries => false)
  && c.readsRelation && c.boundsCapitalShare && c.identifiesHolderByRegistration
  && c.readsRelationDates

/--
그 경로가 고른 셈을 공표된 몫의 아래 경계로 받치는가.

**대응 비형식 개념:** 경로가 시점마다의 몫의 하단을 낼 때 그 하단으로 그 셈을 돌린 판정이 참 판정의 아래 경계로
서는가. 간선마다 몫을 세는 셈은 그 간선이 참 망의 간선과 맞아야 하므로 바로 잇는 관계의 가름을 요구하고, 한 사람의
셈은 그 사람의 직접과 간접의 보유를 함께 세므로(E-94 §4-3) 그 가름 대신 등록부들을 잇는 과반 지분을 요구한다.

**이 정의가 배제하는 사례:**
직접과 간접을 합친 구간을 한 간선의 몫으로 넣어 간선마다 몫을 세는 셈을 돌리는 자리. 영국 회사 등록소의 등록부에서
한 열쇠의 구간이 두 보유를 합친 몫이므로, 그 구간을 간선의 몫으로 넣으면 걸린 중간 주체를 거친 보유가 그 간선의 몫에
겹쳐 들어 참 몫의 아래 경계가 아닌 값이 선다.
조달처: E-131 §7-3 「그러므로 걸린 중간 주체의 보유를 지분의 몫으로 정하는 셈은 이 등록부의 구간에서 아래 경계를 받지 못한다」

**기각한 대체 정의:**
셈마다 같은 판정을 쓰는 안. 한 사람의 셈에 바로 잇는 관계의 가름을 요구하면 그 셈이 합친 보유를 세는데도 합친 구간을
내는 등록부가 걸러지고, 간선마다 세는 셈에 그 가름을 요구하지 않으면 위의 자리가 선다. 한 사람의 셈에서 과반 지분을
묻지 않는 안도 기각했다. 한 회사의 등록부가 사슬을 가장 가까운 등록 대상 관련 법인에서 멈추므로(E-132 §5-1), 등록부들을
과반 지분으로 잇지 못하는 경로는 그 법인을 거쳐 보유하는 사람에게 닿지 못한다.

**값을 담지 않는다.**
-/
-- DD:CF-5338
def OwnershipDataChannel.boundsCount (c : OwnershipDataChannel) : OwnershipCounting → Bool
  | OwnershipCounting.chainProduct => c.boundsDatedShare && c.separatesDirectHolding
  | OwnershipCounting.pooledWhole => c.boundsDatedShare && c.separatesDirectHolding
  | OwnershipCounting.personMajority => c.boundsDatedShare && c.readsMajorityStake

/--
답할 항을 제재 문면의 경로 목록과 소유 자료 경로의 목록과 고른 셈과 열거의 구성원임과 조치의 갈래와 절단과 그 아래
경계에 걸어 조립한다.

**대응 비형식 개념:** 제재의 문면이 한 주체를 한 망에서 자르는지를 묻는 물음의 답이, 열거되지 않은 주체에서는 공표된
소유 자료로 세운 아래 경계에도 걸린다는 사실. 기존 조립과 같이 세 축과 열거와 번진 주체의 경로를 읽고, 열거되지 않은
주체에서 그 시점에 그 종류를 자르는 조치가 있을 때 그 셈을 받치는 경로가 있고 아래 경계가 서면 성립을 내며 아니면 측정
소스 없음을 낸다.

**이 정의가 배제하는 사례:**
열거되지 않은 주체를 공표된 소유 자료의 아래 경계가 문턱에 닿지 않는다고 해서 잘리지 않은 것으로 답하는 읽기. 영국의
일반 지침이 소수 지분만으로는 소유의 조건이 서지 않을 수 있으나 지배가 서면 그 조건이 선다고 적으므로, 그렇게 답하면
지배로 걸린 주체가 잘리지 않은 것으로 선다.
조달처: E-94 §4-4 「소수 지분만으로는 소유의 조건이 서지 않을 수 있으나 지배가 서면 그 조건이 선다고 적고」

**기각한 대체 정의:**
기존 조립을 고쳐 소유 자료 경로를 받게 하는 안. 그 조립의 정리 여럿의 진술이 바뀌고, 소유 자료를 읽지 않는 답과 읽는
답을 맞대는 자리가 사라진다. 셈을 경로의 목록에서 유도하고 인자로 받지 않는 안도 기각했다. 경로가 받치는 셈이 경로마다
다르고 그 셈은 조치를 낸 체제가 정하므로, 셈을 고르는 것은 경로가 아니라 물음이 묻는 조치의 몫이다.

**아래 경계 함수가 참이면 그 절단이 참이라는 것은 입력의 계약이다.** 열거와 소유 자료를 한 주체로 잇는 동일성 연결과
관계의 시점이 그 계약에 들고, 성립의 분기가 그 계약에 기댄다. 그 계약 아래에서 성립이 절단의 값과 맞는다는 것을 정리로
든다.

**값을 담지 않는다.**
-/
-- DD:CF-5338
def sanctionCutViaOwnership {Time Entity : Type} (chs : List SanctionCutChannel)
    (ochs : List OwnershipDataChannel) (counting : OwnershipCounting)
    (listed : Entity → Time → Bool) (kindCut : Time → NetworkKind → Bool)
    (cut ownedBelow : Entity → Time → NetworkKind → Bool) :
    CQ.SanctionTextCut Time Entity (fun _ => NetworkKind) where
  answer := fun e t k =>
    if readsThreeAxes chs then
      (if listed e t || readsPropagatedAxes chs then
        (if cut e t k then ObservedTruth.holds else ObservedTruth.fails)
      else if kindCut t k then
        (if ochs.any (fun c => c.boundsCount counting) && ownedBelow e t k then ObservedTruth.holds
         else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource)
      else ObservedTruth.fails)
    else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource

/--
시점이 붙은 몫의 판정이 각 인자에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 인자 하나만 거짓인 경로에서 참을 내야 한다. 그 관측은 그 판정이 논리곱이 아니라는 뜻이며, 그러면 관계 자신의
날을 내지 않는 경로나 감독 당국에만 가는 경로가 시점의 아래 경계를 내는 것으로 세어진다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 그 진술이 판정의 정의를 넘어 드는 몫을 갖지 않고 A-8 이 요구하는 증거를 드는 자리다. 목록의
경로가 전량 몫이나 관계의 날 가운데 하나를 내지 않으므로, 판정이 참인 자리와 인자 하나만 거짓인 자리를 경로 하나의 칸을
갱신 문법으로 바꾼 리터럴로 든다.
-/
-- DD:CF-5338
theorem OwnershipDataChannel.boundsDatedShare_pins_each_conjunct :
    ({ ukPscRegisterOwnershipChannel with readsRelationDates := true }).boundsDatedShare = true
      ∧ ukPscRegisterOwnershipChannel.boundsDatedShare = false
      ∧ nicRelationshipOwnershipChannel.boundsDatedShare = false
      ∧ ({ ukPscRegisterOwnershipChannel with
            readsRelationDates := true, recipient := DisclosureRecipient.supervisor }).boundsDatedShare = false
      ∧ ({ ukPscRegisterOwnershipChannel with
            readsRelationDates := true, provenance := MeasurementProvenance.staffEstimate }).boundsDatedShare = false
      ∧ ({ ukPscRegisterOwnershipChannel with
            readsRelationDates := true, readsRelation := false }).boundsDatedShare = false
      ∧ ({ ukPscRegisterOwnershipChannel with
            readsRelationDates := true, identifiesHolderByRegistration := false }).boundsDatedShare = false := by
  -- 칸의 값이 모두 리터럴이고 두 match 가 생성자에서 계산되므로 일곱 등식이 계산으로 닫힌다.
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/--
셈마다의 받침 판정이 각 인자에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 시점이 붙은 몫과 셈마다 더하는 칸 가운데 하나만 거짓인 경로에서 참을 내야 한다. 그 관측은 그 판정이 논리곱이
아니라는 뜻이며, 그러면 직접과 간접을 합친 구간을 내는 경로가 간선마다 세는 셈을 받치는 것으로 세어진다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 그 진술이 판정의 정의를 넘어 드는 몫을 갖지 않고 A-8 이 요구하는 증거를 드는 자리다. 목록의
경로가 어느 셈도 받치지 않으므로 참인 자리를 경로 하나의 칸을 갱신 문법으로 바꾼 리터럴로 든다.
-/
-- DD:CF-5338
theorem OwnershipDataChannel.boundsCount_pins_each_conjunct :
    ({ ukPscRegisterOwnershipChannel with readsRelationDates := true }).boundsCount
        OwnershipCounting.personMajority = true
      ∧ ({ ukPscRegisterOwnershipChannel with
            readsRelationDates := true, readsMajorityStake := false }).boundsCount OwnershipCounting.personMajority = false
      ∧ ukPscRegisterOwnershipChannel.boundsCount OwnershipCounting.personMajority = false
      ∧ ({ nicRelationshipOwnershipChannel with boundsCapitalShare := true }).boundsCount
          OwnershipCounting.chainProduct = true
      ∧ ({ nicRelationshipOwnershipChannel with
            boundsCapitalShare := true, separatesDirectHolding := false }).boundsCount OwnershipCounting.chainProduct = false
      ∧ nicRelationshipOwnershipChannel.boundsCount OwnershipCounting.chainProduct = false
      ∧ ({ nicRelationshipOwnershipChannel with boundsCapitalShare := true }).boundsCount
          OwnershipCounting.pooledWhole = true
      ∧ ({ nicRelationshipOwnershipChannel with
            boundsCapitalShare := true, separatesDirectHolding := false }).boundsCount OwnershipCounting.pooledWhole = false
      ∧ nicRelationshipOwnershipChannel.boundsCount OwnershipCounting.pooledWhole = false := by
  -- 셈의 생성자마다 판정의 갈래가 고정되고 칸의 값이 리터럴이므로 아홉 등식이 계산으로 닫힌다.
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/--
조달된 소유 자료 경로 가운데 어느 것도 어느 셈도 받치지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 목록의 어느 경로가 한 셈을 받쳐야 한다. 그 관측은 그 경로가 발행 자본에 대한 몫의 하단과 관계 자신의 날을 함께
공중에게 낸다는 뜻이며, 그러면 열거되지 않은 주체의 답을 측정 소스 없음으로 내는 분기가 그 셈에서 무너진다.

**가정을 두지 않는다.**

**T-3 분류:** 기여다. 증명은 칸의 값을 계산하면 닫히나, 조달된 공표가 시점이 붙은 몫의 아래 경계를 어느 셈에도 내지
않는다는 것을 구조 안의 명제로 드는 유일한 자리이고, 관측층이 그 결손을 소스 없음으로 등재하는 자리다.
-/
-- DD:CF-5338
theorem ownershipDataChannels_bound_no_counting :
    ownershipDataChannels.any (fun c => c.boundsCount OwnershipCounting.chainProduct) = false
      ∧ ownershipDataChannels.any (fun c => c.boundsCount OwnershipCounting.pooledWhole) = false
      ∧ ownershipDataChannels.any (fun c => c.boundsCount OwnershipCounting.personMajority)
        = false := by
  -- 목록과 칸의 값이 모두 리터럴이므로 세 접기가 계산으로 닫힌다.
  exact ⟨rfl, rfl, rfl⟩

/--
조달된 소유 자료 경로마다 칸 하나만 바꾸면 그 체제의 셈을 받친다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
미국 은행 조직의 관계 표나 법인식별기호의 관계 기록이 발행 자본에 대한 몫을 내도 걸린 자들의 합산을 받치지 못하거나, 영국
회사 등록소의 목록 자원이 관계 자신의 날을 내도 한 사람의 셈을 받치지 못해야 한다. 그 관측은 그 경로의 결손이 그 칸에
그치지 않는다는 뜻이다.

**가정을 두지 않는다.**

**T-3 분류:** 기여다. 경로마다 그 체제의 셈에서 빠진 것이 그 칸뿐이라는 것을 구조 안의 명제로 드는 유일한 자리이고, 소스
없음의 등재가 어느 칸의 공표를 기다리는지를 이 정리가 가른다.
-/
-- DD:CF-5338
theorem ownershipDataChannels_each_lack_one_field :
    nicRelationshipOwnershipChannel.boundsCapitalShare = false
      ∧ ({ nicRelationshipOwnershipChannel with boundsCapitalShare := true }).boundsCount
          OwnershipCounting.pooledWhole = true
      ∧ gleifRelationshipOwnershipChannel.boundsCapitalShare = false
      ∧ ({ gleifRelationshipOwnershipChannel with boundsCapitalShare := true }).boundsCount
          OwnershipCounting.pooledWhole = true
      ∧ ukPscRegisterOwnershipChannel.readsRelationDates = false
      ∧ ({ ukPscRegisterOwnershipChannel with readsRelationDates := true }).boundsCount
          OwnershipCounting.personMajority = true := by
  -- 칸의 투영과 갱신 문법의 리터럴이 계산되므로 여섯 등식이 계산으로 닫힌다.
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/--
조립이 성립을 내면 입력의 계약 아래에서 절단이 실제로 참이다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
아래 경계 함수가 참인 자리에서 절단이 참인데, 조립이 성립을 낸 주체가 그 시점에 그 종류에서 잘리지 않아야 한다. 그 관측은
성립의 분기가 절단의 값이나 그 아래 경계와 어긋난다는 뜻이다.

**가정과 그 배제 사례(T-4·T-5):** 그 주체와 시점과 종류에서 아래 경계 함수가 참이면 절단이 참이라는 계약을 진술문의 인자로
둔다. 계약이 배제하는 것은 아래 경계 함수가 공표된 소유 자료를 다른 주체에 잇거나 관계가 끝난 시점에 참을 내는 자리이며,
거기서는 잘리지 않은 주체에 성립을 낼 수 있다. 그 함수가 간선의 색인과 보유자와 발행 주체가 참 망과 같고 몫만 작거나 같은
망에서 절단을 돌린 판정이면 `OwnershipLowerBound` 의 절단 정리가 그 계약을 채운다.

**T-3 분류:** 기여다. 성립의 분기가 기대는 입력의 계약을 진술문의 가정으로 드러내고, 그 계약 아래에서 그 답이 건전하다는
것을 구조 안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5338
theorem cut_eq_true_of_sanctionCutViaOwnership_holds {Time Entity : Type}
    (chs : List SanctionCutChannel) (ochs : List OwnershipDataChannel) (counting : OwnershipCounting)
    (listed : Entity → Time → Bool) (kindCut : Time → NetworkKind → Bool)
    (cut ownedBelow : Entity → Time → NetworkKind → Bool) (e : Entity) (t : Time) (k : NetworkKind)
    (hcontract : ownedBelow e t k = true → cut e t k = true)
    (hans : (sanctionCutViaOwnership chs ochs counting listed kindCut cut ownedBelow).answer e t k
      = ObservedTruth.holds) :
    cut e t k = true := by
  -- 절단이 거짓이면 계약에서 아래 경계도 거짓이고, 그 둘을 넣으면 조립이 성립을 내는 분기가 하나도 서지
  -- 않는다. 조건식을 펼쳐 두 값을 넣고 남은 세 판정으로 나누면 계산으로 닫히며, 생성자가 다른 두 값의
  -- 등식은 생성자의 구별로 배제한다.
  cases hc : cut e t k with
  | true => rfl
  | false =>
    have hb : ownedBelow e t k = false := by
      cases ho : ownedBelow e t k with
      | false => rfl
      | true => exact absurd (hcontract ho) (by rw [hc]; exact Bool.false_ne_true)
    have hu : (sanctionCutViaOwnership chs ochs counting listed kindCut cut ownedBelow).answer e t k
        ≠ ObservedTruth.holds := by
      show (if readsThreeAxes chs then
          (if listed e t || readsPropagatedAxes chs then
            (if cut e t k then ObservedTruth.holds else ObservedTruth.fails)
          else if kindCut t k then
            (if ochs.any (fun c => c.boundsCount counting) && ownedBelow e t k then ObservedTruth.holds
             else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource)
          else ObservedTruth.fails)
        else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource) ≠ _
      rw [hc, hb, Bool.and_false]
      cases readsThreeAxes chs <;> cases listed e t || readsPropagatedAxes chs <;> cases kindCut t k <;>
        exact ObservedTruth.noConfusion
    exact absurd hans hu

/--
어느 경로도 고른 셈을 받치지 않으면 조립의 답이 기존 조립의 답과 같다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 셈을 받치는 경로가 목록에 없는데 두 조립의 답이 어느 주체와 시점과 종류에서 갈려야 한다. 그 관측은 받쳐지지 않는 소유
자료가 답을 바꾼다는 뜻이며, 그러면 소스 없음의 등재가 답에서 사라진다.

**가정과 그 배제 사례(T-4·T-5):** 그 목록의 어느 경로도 그 셈을 받치지 않는다는 것을 진술문의 인자로 둔다. 그 가정이
배제하는 것은 시점이 붙은 몫의 아래 경계를 내는 경로가 목록에 든 자리이며, 거기서는 아래 경계가 선 주체의 답이 측정 소스
없음에서 성립으로 바뀐다.

**T-3 분류:** 기여다. 조달된 경로 목록 아래에서 소유 자료를 읽는 조립이 기존 조립과 같은 답을 낸다는 것을, 받치는 경로의
부재와 함께 구조 안의 명제로 드는 유일한 자리다.
-/
-- DD:CF-5338
theorem sanctionCutViaOwnership_answer_eq_of_unbounded {Time Entity : Type}
    (chs : List SanctionCutChannel) (ochs : List OwnershipDataChannel) (counting : OwnershipCounting)
    (listed : Entity → Time → Bool) (kindCut : Time → NetworkKind → Bool)
    (cut ownedBelow : Entity → Time → NetworkKind → Bool) (e : Entity) (t : Time) (k : NetworkKind)
    (hnone : ochs.any (fun c => c.boundsCount counting) = false) :
    (sanctionCutViaOwnership chs ochs counting listed kindCut cut ownedBelow).answer e t k
      = (sanctionCutVia chs listed kindCut cut).answer e t k := by
  -- 받치는 경로가 없으면 성립의 분기의 조건이 거짓으로 접혀 측정 소스 없음만 남고, 그것이 기존 조립의
  -- 같은 분기다. 조건식을 펼쳐 그 값을 넣고 남은 세 판정으로 나누면 두 변이 같은 값으로 계산된다.
  show (if readsThreeAxes chs then
      (if listed e t || readsPropagatedAxes chs then
        (if cut e t k then ObservedTruth.holds else ObservedTruth.fails)
      else if kindCut t k then
        (if ochs.any (fun c => c.boundsCount counting) && ownedBelow e t k then ObservedTruth.holds
         else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource)
      else ObservedTruth.fails)
    else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource)
    = (if readsThreeAxes chs then
      (if listed e t || readsPropagatedAxes chs then
        (if cut e t k then ObservedTruth.holds else ObservedTruth.fails)
      else if kindCut t k then ObservedTruth.undetermined UndeterminedReason.noMeasurementSource
      else ObservedTruth.fails)
    else ObservedTruth.undetermined UndeterminedReason.noMeasurementSource)
  rw [hnone, Bool.false_and]
  cases readsThreeAxes chs <;> cases listed e t || readsPropagatedAxes chs <;> cases kindCut t k <;> rfl

/--
받치는 경로가 있으면 열거되지 않은 주체의 답이 받침과 아래 경계에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
관계 자신의 날을 내는 등록부 경로가 한 사람의 셈을 받치는 목록 아래에서, 아래 경계가 선 주체의 답이 성립이 아니거나 서지
않은 주체의 답이 측정 소스 없음이 아니어야 한다. 또는 받치는 경로가 없는 조달된 목록 아래에서 아래 경계가 선 주체의 답이
측정 소스 없음이 아니어야 한다. 그 관측은 성립의 분기가 받치는 경로와 아래 경계의 논리곱이 아니라는 뜻이다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 그 진술이 조립의 정의를 넘어 드는 몫을 갖지 않고 새 분기의 두 인자가 홀로 답을 가르는 증거를
드는 자리다. 조달된 목록에는 받치는 경로가 없으므로 받치는 자리를 경로 하나의 칸을 갱신 문법으로 바꾼 리터럴로 든다.
-/
-- DD:CF-5338
theorem sanctionCutViaOwnership_pins_bound_and_lower :
    (sanctionCutViaOwnership sanctionCutChannels
        [{ ukPscRegisterOwnershipChannel with readsRelationDates := true }]
        OwnershipCounting.personMajority (fun (_ : Unit) (_ : Unit) => false) (fun _ _ => true)
        (fun _ _ _ => true) (fun _ _ _ => true)).answer () () NetworkKind.financialMessaging
      = ObservedTruth.holds
      ∧ (sanctionCutViaOwnership sanctionCutChannels
          [{ ukPscRegisterOwnershipChannel with readsRelationDates := true }]
          OwnershipCounting.personMajority (fun (_ : Unit) (_ : Unit) => false) (fun _ _ => true)
          (fun _ _ _ => true) (fun _ _ _ => false)).answer () () NetworkKind.financialMessaging
        = ObservedTruth.undetermined UndeterminedReason.noMeasurementSource
      ∧ (sanctionCutViaOwnership sanctionCutChannels ownershipDataChannels
          OwnershipCounting.personMajority (fun (_ : Unit) (_ : Unit) => false) (fun _ _ => true)
          (fun _ _ _ => true) (fun _ _ _ => true)).answer () () NetworkKind.financialMessaging
        = ObservedTruth.undetermined UndeterminedReason.noMeasurementSource := by
  -- 경로의 칸과 함수들이 상수이므로 세 등식이 계산으로 닫힌다.
  exact ⟨rfl, rfl, rfl⟩

end CrisisFramework.Observation
