/-
관측층 — 공적 유동성 풋 접근이 제약을 넓히는지의 공시 경로

규율: L-14(관측층은 값을 담지 않고 사상의 명세만 담는다), L-10(관측층은 수를 쓰지 않는다),
      A-3(witness 의무), D-1·D-2(docstring 3항목), D-3(배제 사례의 조달처),
      D-8(witness 예외), T-2(반증 조건), T-4(가정의 명시).

**넓힘의 두 축을 따로 받는다.** 부채 측 넓힘이 중앙은행의 대출 조건에서 오고 자산 측 넓힘이 적격
담보의 판정에서 오므로 소스가 둘이며, 한 칸으로 접으면 한쪽에 소스가 있는 것이 다른 쪽의 결손을
덮는다.

**접근과 적격성을 서로 다른 칸으로 받는다.** 한 중앙은행의 운영 참가 약관이 참가와 개별 제도의 접근을
기밀로 두므로 실제 접근은 그 약관으로 서지 않는다(E-78 §2-4). 다른 관할권의 규범과 공시가 상대방 자격의
요건과 그 일부를 기관 단위로 드는 목록을 공개하므로 적격성은 서나, 적격과 접근 사이에 운영 준비와 거래
시점의 재량이 선다(E-105 §5-2). 그래서 적격성을 접근의 칸에 담지 않고 따로 받는다.

**소스 없음을 경로마다 등재하고 전칭으로 등재하지 않는다.** 실제 접근을 기관 단위로 내는 공시는 읽은
문면 어디에도 없으나, 어떤 경로도 그 칸을 내지 못한다는 단정은 읽지 않은 다른 문면의 성질을 근거로 쓰는
것이 된다. 그 약관을 이 고리의 값으로 세우지 않았으며, 그 약관의 담보 부를 열지 않아 자산 측 넓힘의 칸을
정할 재료가 없다.

**주체의 타입을 매개변수로 받는다.** 넓힘의 정도를 드는 칸이 없으므로 이 파일에는 수 타입도 수치
리터럴도 없다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import CrisisFramework.Definition.PublicPutAccess

open CrisisFramework.Definition

namespace CrisisFramework.Observation

/--
공적 유동성 풋 접근이 제약을 넓히는지를 보는 공시 경로.

**대응 비형식 개념:** 어느 공시가 한 주체의 공적 유동성 풋 접근과 그 접근이 제약의 두 필드를
넓히는지를 읽을 재료를 내는가. 넓힘이 부채 측과 자산 측에 각각 서고 그 두 넓힘의 소스가 서로 다른 데서
나오므로 축을 따로 받는다. 그 주체가 대출 제도에 닿는지와 그 제도의 상대방 자격을 충족하는지가 서로 다른
관측이므로 둘도 따로 받는다.

**이 정의가 배제하는 사례:**
한 중앙은행의 적격 담보 목록 문서가 자기 말미에 적격 담보를 계속 검토하겠다고 적고 어떤 증권이든
언제든 거절할 권리를 유보하며 그 결과로 공표된 목록에 구속되지 않는다고 적는 것. 그 유보가 적격성
자체를 열어 두므로 그 목록으로는 자산 측 넓힘의 칸이 서지 않으며, 이 구조의 칸이 보는 것은 그 넓힘이고
목록의 내용이 아니다.
조달처: E-49 §11-2 「공표된 적격 증권 목록에 구속되지 않는다고 적는다」

**기각한 대체 정의:**
긴급 조달 접근의 공시 경로를 그대로 쓰고 이 경로를 세우지 않는 안. 그 경로가 주체의 단계와 그 단계가
닿는 풋을 이미 칸으로 들어 겹쳐 보이나, 그것이 보는 것은 접근이고 이 경로가 보는 것은 그 접근이 제약을
움직이는가여서 색인이 다르다. 넓힘의 두 축을 한 칸으로 접는 안도 기각했다. 부채 측 넓힘이 중앙은행의
대출 조건에서 오고 자산 측 넓힘이 적격 담보의 판정에서 오므로 소스가 둘이며, 한 칸으로 접으면 한쪽에
소스가 있는 것이 다른 쪽의 결손을 덮는다.

**값을 담지 않는다.**
-/
-- DD:CF-3080
structure PublicPutConstraintChannel (Entity : Type) where
  /-- 그 주체가 공적 유동성 풋에 닿는지를 이 경로가 보는가. -/
  coversAccess : Entity → Bool
  /-- 그 주체가 대출 제도의 공개된 상대방 자격을 충족하는지를 이 경로가 보는가. 접근의 칸과 따로 선다. -/
  coversEligibility : Entity → Bool
  /-- 이 경로가 그 접근이 부채 측 한도를 넓히는지를 가르는가. -/
  resolvesCapWidening : Bool
  /-- 이 경로가 그 접근이 자산 측 적격성을 넓히는지를 가르는가. -/
  resolvesEligibilityWidening : Bool

/--
witness 인스턴스 (A-3).

**무엇을 증거하는가.** `PublicPutConstraintChannel` 이 비어 있지 않음을 보인다. 어느
주체도 보지 않고 두 넓힘을 하나도 가르지 않는 경로다.
-/
-- DD:CF-3080
def PublicPutConstraintChannel.noSource {Entity : Type} :
    PublicPutConstraintChannel Entity where
  coversAccess := fun _ => false
  coversEligibility := fun _ => false
  resolvesCapWidening := false
  resolvesEligibilityWidening := false

/--
적격담보 공시를 그 고리의 경로로 읽은 것.

**대응 비형식 개념:** 중앙은행이 담보로 받는 자산의 범주를 공표하는 문면을 공적 풋 접근이
제약을 넓히는지 읽는 경로로 세운 것. 그 공시가 자산 측 넓힘의 재료로 보이나 가르는 것이 증권이어서
주체를 가르지 않고, 그 적격성조차 공시가 확정하지 않는다.

그 칸이 전량 거짓인 것이 이 선언의 산출이다. 소스 없음을 경로마다 등재하는 자리이며, 아무 주체도
보지 않는 경로가 비어 있지 않음을 보이는 witness 와 값이 같아도 드는 것이 다르다. 앞은 구조가 비어
있지 않음을 보이고 이것은 실재하는 공시가 그 칸을 내지 못함을 보인다.

**이 정의가 배제하는 사례:**
그 중앙은행이 모든 적격성 요청을 정해진 서식으로 받고 그 판정에 든 실사 비용을 해당 참가자에게 청구할
수 있다고 적는 것. 적격성의 관측자가 공시를 읽는 쪽이 아니라 요청을 낸 참가자이므로 공시를 읽는
경로로는 그 칸이 서지 않으며, 이 선언은 그 절차의 내용을 담지 않는다.
조달처: E-49 §11-3 「적격성 요청을 정해진 서식으로 받고 실사 비용을 청구할 수 있다」

**기각한 대체 정의:**
자산 측 넓힘 칸을 참으로 두는 안. 적격 담보의 범주가 공표되어 있어 넓힘이 읽히는 것처럼 보이나 그
공시가 자기 목록에 구속되지 않는다고 적으므로, 참으로 두면 확정되지 않은 것을 확정된 것으로 주장하게
된다. 이 경로를 세우지 않고 아무 주체도 보지 않는 경로 하나로 갈음하는 안도 기각했다. 그 경로는 구조가
비어 있지 않음을 보이는 자리여서 실재하는 공시를 들지 않으므로, 갈음하면 실재하는 공시가 그 칸을 내지
못한다는 사실이 어디에도 남지 않는다.

**값을 담지 않는다.**
-/
-- DD:CF-3080
def eligibleCollateralDisclosurePutChannel {Entity : Type} :
    PublicPutConstraintChannel Entity where
  coversAccess := fun _ => false
  coversEligibility := fun _ => false
  resolvesCapWidening := false
  resolvesEligibilityWidening := false

/--
적격담보 공시는 그 고리의 어느 칸도 내지 못한다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
중앙은행이 공표하는 적격담보 문면이 어느 주체가 공적 풋에 닿는지를 함께 가르거나, 그 접근이 부채 측
한도나 자산 측 적격성을 넓히는 정도를 정해야 한다. 그 문면이 자산의 범주를 가르고 상대방 자격을 따로
정하며 자기 목록에 구속되지 않는다고 적으므로, 이 명제가 거짓이면 그 공시가 세 색인을 함께 든다는
뜻이다.

**가정을 두지 않는다.**

**T-3 분류:** 기여다. 관측층에 등재되는 소스 없음이 이 프레임워크의 주요 산출물이며, 실재하는 공시가
그 칸을 내지 못한다는 것이 이 진술로 선다.
-/
-- DD:CF-3080
theorem eligibleCollateralDisclosurePutChannel_resolves_nothing {Entity : Type} :
    (∀ e : Entity,
      (eligibleCollateralDisclosurePutChannel (Entity := Entity)).coversAccess e = false) ∧
    (eligibleCollateralDisclosurePutChannel (Entity := Entity)).resolvesCapWidening = false ∧
    (eligibleCollateralDisclosurePutChannel (Entity := Entity)).resolvesEligibilityWidening
      = false := by
  exact ⟨fun _ => rfl, rfl, rfl⟩

/--
상대방 자격의 규칙과 기관 목록을 그 고리의 경로로 읽은 것.

**대응 비형식 개념:** 중앙은행이 대출 제도의 상대방 자격 요건을 공개하고 그 요건의 일부를 기관 단위의
목록으로 내는 문면을 공적 풋 접근을 보는 경로로 세운 것. 그 문면이 적격성을 내고 실제 접근은 내지
않으며, 자격 요건과 기관 목록을 함께 공개하는 관할권의 주체에서만 그 적격성이 기관 단위로 선다. 유로지역은
지급준비 대상 여부를 단 기관 목록을, 미국은 연준 서비스에 접근하는 기관의 등록부와 상설 레포 제도의
상대방 목록을 공개한다(E-105 §2-5 · E-105 §3-3 · E-105 §3-4). 그 관할권에 드는지를 입력으로 받는다.

**이 정의가 배제하는 사례:**
한 관할권이 지준 계정의 자격 요건을 공개하면서 참가 기관의 수만 공개하고 이름은 공개하지 않는 것. 그
관할권의 주체는 요건으로만 판정되고 기관 단위의 목록이 서지 않으므로, 이 경로는 그 주체의 적격성 칸을
입력이 정하게 하고 스스로 참으로 두지 않는다.
조달처: E-105 §4-3 「참가 기관의 수와 그 증감을 들고 이름을 들지 않는다」

**기각한 대체 정의:**
이 경로가 접근의 칸을 낸다고 두어 적격성을 그 칸에 담는 안. 칸을 늘리지 않으나 대리를 실측으로 읽게
만든다. 적격과 접근 사이에 운영 준비와 거래 시점의 재량이 서므로(E-105 §5-2), 그 칸이 참이면 그 주체가
닿는다는 판정이 공시에서 선 것처럼 읽힌다.

**값을 담지 않는다.**
-/
-- DD:CF-5019
def counterpartyEligibilityChannel {Entity : Type} (listed : Entity → Bool) :
    PublicPutConstraintChannel Entity where
  coversAccess := fun _ => false
  coversEligibility := listed
  resolvesCapWidening := false
  resolvesEligibilityWidening := false

/--
상대방 자격의 문면은 적격성을 내되 접근을 내지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
상대방 자격의 요건과 기관 목록을 드는 문면이 그 주체가 대출 제도에 실제로 닿는지를 함께 내거나, 목록을
공개하는 관할권의 주체에서 적격성을 내지 못해야 한다. 그 문면이 운영 준비와 거래 시점의 재량을 들지 않고
참가를 기밀로 두는 관할권도 있으므로, 앞의 관측은 공개된 문면이 적격과 접근을 함께 든다는 뜻이다.

**가정을 두지 않는다.**

**T-3 분류:** 기여다. 관측층에 등재되는 소스 없음이 이 프레임워크의 주요 산출물이며, 실재하는 공시가
접근의 대리인 적격성만 내고 접근 자체는 내지 못한다는 것이 이 진술로 선다.
-/
-- DD:CF-5019
theorem counterpartyEligibilityChannel_reads_eligibility_not_access {Entity : Type}
    (listed : Entity → Bool) (e : Entity) :
    (counterpartyEligibilityChannel listed).coversAccess e = false ∧
    (counterpartyEligibilityChannel listed).coversEligibility e = listed e := by
  exact ⟨rfl, rfl⟩

end CrisisFramework.Observation
