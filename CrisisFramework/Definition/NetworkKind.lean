/-
정의층 — 망의 종류와 노드 쌍의 이어짐

규율: L-9(import 방향은 단방향), L-10(정의층은 무차원이며 시점 인덱스 `ℕ` 만 예외),
      L-13(정의층 대상은 시점 인덱스를 갖는 족으로 정의한다), A-1(`axiom` 금지),
      A-3(witness 의무), A-8(변이 검사와 논리 결합의 증거), C-1·C-2(`noncomputable` 과
      `Classical` 금지), C-3(판정 술어는 `Decidable`), C-9(전면 `simp` 금지),
      D-1·D-2(docstring 3항목), D-3(배제 사례는 실제 문면), D-7(용어집 선행 등록),
      D-8(witness 의 서술), T-2(반증 조건), T-3(기여 분류), T-4(가정의 명시),
      T-6(존재 형태).

**이 파일이 세우는 것은 같은 노드 집합 위에 여러 그래프가 선다는 것을 담는 자리다.** `collateral` 과
`currency` 와 `claim` 아크가 담보의 사슬과 자산 몫의 소유와 중앙은행 사이의 약정과 통화 불일치의 전달과
교역 금융의 다리를 각각 세웠는데, 그 망들이 같은 주체 집합 위의 다른 그래프라는 것을 담는 자리가 서지
않았다.

**망의 종류를 열거로 두고 이어짐을 그 종류 위의 술어로 둔다.** 담보 제공의 집합과 자산 몫의 집합과
통화 교환 약정의 망이 유한 집합 색인과 배정 함수의 쌍으로 서 있고, `bypass2-12` 가 빌드 타깃 밖의
사본에서 그 구조를 서명에서 받는 정리의 공리 출력을 재었을 때 몫의 건전성과 명제 외연성이 섰다. 그
합이 회계층 전반의 항등식에 쓰이므로 그 그릇을 바꾸는 것은 그 층 전량을 다시 쓰는 일이다. 통화 불일치의
전달과 교역 금융의 대응은 불린 값의 관계로 서 있다. 그래서 그릇을 전역으로 바꾸지 않고 그 위에 색인을
쓰지 않는 술어를 세워 **관측층이 공리 기준선을 비운 채로 망을 받는 길**을 낸다.

**종류의 시대 의존을 열거가 아니라 술어가 든다.** 단계 열거의 시대 의존이 미결로 열려 있고 답할
항이 망의 종류를 시점에 딸린 타입으로 받아 그것을 타입으로 드러내는데, 그 타입을 시점마다 실제로
다르게 세우면 그 답의 공역이 시점마다 갈려 고정한 서명을 어긴다. 그래서 상수 족으로 그 자리를 채우고
그 종류가 그 시점에 섰는지를 별도 술어가 든다.

**이 파일은 수를 시점 인덱스로만 쓴다.** 그 밖의 자리에 수가 서지 않는다.

**폐기 지목:** K-8. 그 미결은 폐기 레코드 `CF-4718` 이 해소했고 대체가 규율 ID 를 들지 않는다. 이 파일의 머리와 두 조달처 줄이 그 미결을 드는 것은 종류의 시대 의존을 술어로 받은 설계의 사유이며, 조달처 줄은 추출 기록의 구절을 그대로 옮기는 자리이고 그 구절이 그 미결이 열려 있던 시점의 문면이므로 그 지목이 역사 서술이다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import Mathlib.Data.Nat.Notation

namespace CrisisFramework.Definition
/--
망의 종류.

**대응 비형식 개념:** 없다. 이 열거는 원소마다 대응하는 형식층 구조가 서 있고 그 구조의 이름을
그대로 옮기므로, 같은 노드 집합 위에 여러 그래프가 선다는 것을 담는 색인이며 비형식 개념에
대응하지 않는다. 그 구조를 앞 아크가 세웠는지 그 원소를 더하는 아크가 함께 세우는지는 이 판정을
바꾸지 않는다.

**이 정의가 배제하는 사례:**
한 편이 중앙은행 통화 교환 약정의 망을 상시 무제한과 기한부 한도의 두 종류로 가른 것. 그 가름이
기간 축과 한도 축과 주체 묶음을 함께 움직이는데 같은 회차에 조달된 다른 발행자의 공시가 상시이면서
한도를 받는 상대방을 들어 그 묶임을 깨뜨리므로, 축의 조합을 원소로 두면 그 조합이 실물에서 갈릴 때
열거가 거짓이 된다.
조달처: E-62 §2-1 「이 편의 두 종류 가름이 주요 묶음을 드는 요약이고 전수 분류가 아니다」

**기각한 대체 정의:**
망의 종류를 담보와 자금조달과 결제처럼 기능으로 가르는 안. 이름이 짧아지나 한 기능이 여러 구조에
걸쳐 그 원소가 어느 선언을 가리키는지가 서지 않으며, 구조의 이름으로 두면 그 대응이 단사이고
구조가 늘 때 원소를 더하는 것이 그 자리에서 유도된다. 종류를 타입 클래스로 두고 각 망 구조가
인스턴스를 갖게 하는 안도 기각했다. 종류를 값으로 받는 술어를 세울 수 없고, 이 열거를 받는 답할
항이 그 종류를 인자로 받으므로 값이어야 한다.

**수 체계를 받지 않는다.**
-/
-- DD:CF-3740
inductive NetworkKind where
  /-- 담보 제공의 사슬. -/
  | collateralPledge
  /-- 자산 몫의 소유. -/
  | ownershipShare
  /-- 중앙은행 사이의 통화 교환 약정. -/
  | centralBankSwap
  /-- 통화 불일치가 제약으로 옮겨 가는 전달. -/
  | currencyMismatchTransmission
  /-- 교역에 붙는 자금조달 다리. -/
  | tradeFinanceLink
  /-- 금융 전문이 오가는 고리. -/
  | financialMessaging
  deriving DecidableEq, Repr

/--
그 종류가 그 시점에 섰는가.

**대응 비형식 개념:** 한 시점에 어느 종류의 망이 실재하는가. 망의 종류가 시점에 따라 새로 생기므로
열거의 원소 전량이 모든 시점에 서지 않는다.

**이 정의가 배제하는 사례:**
한 보고서가 업계의 은행지급확약을 새로 도입된 방식으로 든 것. 은행이 서류를 직접 다루지 않고 자료
대조로 지급을 확약하므로 앞선 열거가 그 조건을 가르지 못하며, 종류를 시점과 무관한 상수로 두면 그
도입이 구조에서 사라진다.
조달처: E-24 §3-1 「결제 방식의 종류가 시점에 따라 새로 생긴 사례이므로 K-8 의 실례이기도 하다」

**기각한 대체 정의:**
열거 자체를 시점으로 색인된 타입족으로 두는 안. 시대 의존이 타입에 서나 그 열거를 받는 답할 항의
공역이 시점마다 갈려 고정한 서명을 어기며, 그 항의 기각 문단이 층 위의 술어로 두면 층을 더하는
것이 새 삼항을 더할 뿐 옛 삼항의 답을 바꾸지 않는다고 이미 적는다. 종류마다 처음 선 시점을 필드로
두는 안도 기각했다. 사라지는 종류를 담지 못하는데 한 발행자의 상대방 집합이 늘어나고 줄어들며 그
줄어듦이 폐기가 아니라 만료다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**
-/
-- DD:CF-3741
structure NetworkVintage where
  /-- 그 시점에 그 종류의 망이 섰는가. -/
  present : ℕ → NetworkKind → Bool

/--
노드 쌍이 그 종류의 망에서 이어지는가.

**대응 비형식 개념:** 두 주체 사이에 그 종류의 고리가 있는가. 담보 제공의 집합과 자산 몫의 집합과
통화 교환 약정의 망은 색인 집합과 배정 함수의 쌍이어서 그 위에서 쌍의 이어짐이 유도되고, 통화 불일치의
전달과 교역 금융의 대응은 불린 값의 관계로 서 있다. 그 유도와 관계를 거치지 않고 쌍을 바로 받는 자리가
따로 선다.

**이 정의가 배제하는 사례:**
한 발행자의 상대방 표가 자기 쌍만 들고 그 상대방들이 서로 맺은 약정을 들지 않는 것. 그 표에서
유도되는 이어짐이 그 발행자를 한쪽 끝으로 갖는 쌍에 한정되므로, 이어짐을 한 망 구조에서만 읽으면
그 밖의 쌍이 이어지지 않은 것으로 선다.
조달처: E-60 §4-1 「그 상대방들이 서로 또는 제삼자와 맺은 약정을 들지 않는다」

**기각한 대체 정의:**
종류마다 색인 집합과 배정 함수를 갖는 구조체를 두는 안. 담보 제공과 자산 몫과 통화 교환 약정의 망과
같은 꼴이 되나 그 색인이 유한 집합이어서 그 구조를 서명에서 받는 정리가 몫의 건전성과 명제 외연성을
끌어오고, 관측층의 공리 기준선이 비어 있어 그 층이 이 대상을 서명에서 받는 순간 초과가 선다. 이어짐을 청구권의 색인으로 두는 안도 기각했다. 자산 몫의 소유처럼
청구권을 색인으로 쓰지 않는 종류가 열거에 들어 있어 한 색인 타입으로 묶이지 않는다.

**수 체계를 받지 않는다.**
-/
-- DD:CF-3742
structure NetworkMembership (Node : Type) where
  /-- 그 종류의 망에서 앞의 노드와 뒤의 노드가 이어지는가. -/
  linked : NetworkKind → Node → Node → Bool

/--
시점마다의 이어짐 (L-13).

**대응 비형식 개념:** 어느 시점에 어느 쌍이 그 종류의 망에서 이어지는가. 한 발행자의 상대방 집합이
시점에 따라 늘고 줄므로 이어짐이 시점에 걸린다.

**이 정의가 배제하는 사례:**
앞선 위기에 세워진 임시 약정들이 그 위기가 가라앉은 뒤 만료되도록 두어진 것. 이어짐을 시점과 무관한
상수로 두면 그 만료가 구조에서 사라지고 한번 선 쌍이 영구히 서는 것으로 읽힌다.
조달처: E-61 §4-3 「그 위기가 가라앉은 뒤 그 라인들이 만료되도록 두어졌다」

**기각한 대체 정의:**
이어짐 구조체 안에 시점을 받는 필드를 더하는 안. 필드를 더하면 그 구조체를 받는 선언이 전부 그 필드를
채워야 하고 시점을 쓰지 않는 자리까지 값을 지어 넣게 되며, 족으로 올리면 기존 구조체가 그대로 서고
시점을 쓰지 않는 자리가 상수 축약으로 닫힌다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**
-/
-- DD:CF-3742
abbrev NetworkMembershipFamily (Node : Type) := ℕ → NetworkMembership Node

/-- witness (A-3). **무엇을 증거하는가.** 시대 지위 구조체가 비어 있지 않다. 어느 시점에도 어느
종류도 서지 않는 지위 하나를 든다. -/
-- DD:CF-3741
def NetworkVintage.trivial : NetworkVintage where
  present := fun _ _ => false

/-- witness (A-3). **무엇을 증거하는가.** 이어짐 구조체가 비어 있지 않다. 어느 쌍도 어느 종류에서
이어지지 않는 이어짐 하나를 든다. -/
-- DD:CF-3742
def NetworkMembership.trivial : NetworkMembership Unit where
  linked := fun _ _ _ => false

/-- 한 이어짐을 모든 시점에 두는 족. 선례가 같은 꼴을 둔다. -/
-- DD:CF-3742
def NetworkMembership.constant {Node : Type} (M : NetworkMembership Node) :
    NetworkMembershipFamily Node := fun _ => M

/--
두 종류의 망이 같은 쌍을 잇는가.

**대응 비형식 개념:** 한 쌍이 여러 종류의 망에 함께 드는가. `network` 아크의 판별선이 노드 위의
그래프를 어떻게 합성하는가이고 그 합성이 서려면 같은 쌍이 여러 그래프에 드는 자리가 먼저 표현되어야 한다.

**이 정의가 배제하는 사례:**
한 편이 선진국이 자기 망을 영구화하고 신흥국이 한 발행자를 중심으로 병행 망을 발전시켰다고 적은 것.
그 두 망이 같은 노드 집합 위에 서는데 각 발행자의 공시가 자기 상대방만 들어 한 문면에서는 그 겹침이
유도되지 않으며, 종류를 받지 않는 단일 이어짐으로 두면 두 망이 한 그래프로 접혀 그 겹침이 사라진다.
조달처: E-62 §4-1 「각 중앙은행의 공시가 자기 상대방만 드는 데 비해 이 편이 빠진 쪽을 서술하므로」

**기각한 대체 정의:**
종류의 목록을 받아 그 전량에서 이어지는지를 접는 안. 종류가 늘어도 서명이 그대로이나 목록을 받으면
그 접기가 빈 목록에서 참을 내어 아무 쌍도 잇지 않는 자리가 둘 다 이어지는 것으로 선다. 겹침을
종류의 쌍이 아니라 그 쌍의 집합으로 두는 안도 기각했다. 유한 집합이 몫의 건전성을 끌어오고 이 대상이
관측층의 서명에 드는 자리가 그 초과를 낸다.

**수 체계를 받지 않는다.**
-/
-- DD:CF-3742
def NetworkMembership.linkedInBoth {Node : Type} (M : NetworkMembership Node)
    (k₁ k₂ : NetworkKind) (a b : Node) : Bool :=
  M.linked k₁ a b && M.linked k₂ a b

/--
이어짐의 증거가 서는 주체의 열거.

**대응 비형식 개념:** 없다. 이어짐이 주체 둘을 받으므로 그 양변이 서로 다른 값으로 서야 한 종류에서만
이어지는 배치가 증거로 서며, 이 열거는 그 자리를 채우는 표현 수단이다.

**이 정의가 배제하는 사례:**
증거의 주체 타입을 단위 타입으로 두는 자리. 한 편이 선진국 망과 병행 망을 같은 노드 집합 위의 두
망으로 서술하므로 겹치는 쌍과 겹치지 않는 쌍이 함께 서야 하는데, 단위 타입에서는 쌍이 하나뿐이어서
그 갈림이 증거에 담기지 않는다.
조달처: E-62 §4-1 「그 선진국 망이 일부 신흥국이 그 발행자와 스왑 약정을 체결하려 했는데도 신흥국을 계속 배제한다고 적는다」

**기각한 대체 정의:**
증거의 주체를 불린 타입으로 두는 안. 선언이 하나 줄지만 불린이 판정의 타입이어서 노드로 쓰면 이어짐의
값과 노드의 값이 같은 타입으로 서고, 선례가 증거용 주체마다 열거를 세운다.
-/
-- DD:CF-3742
inductive NetworkWitnessNode where
  /-- 두 종류의 망에 함께 드는 주체. -/
  | inBoth
  /-- 한 종류의 망에만 드는 주체. -/
  | inOne
  deriving DecidableEq, Repr

/--
한 종류에서만 이어지는 쌍과 두 종류에서 이어지는 쌍을 함께 내는 증거.

**대응 비형식 개념:** 같은 노드 집합 위에서 종류마다 다른 쌍이 이어지는 배치이며, 존재 정리와 논리
결합의 증거가 이 한 값을 딛는다.

**이 정의가 배제하는 사례:**
망의 종류가 달라도 같은 쌍이 이어진다고 보는 자리. 한 편이 그 선진국 망이 신흥국을 계속 배제한다고
적어 종류마다 드는 주체가 갈리는 것을 밝히므로, 모든 종류에서 같은 쌍을 잇는 값을 증거로 쓰면 그
배제가 증거에서 지워진다.
조달처: E-62 §4-1 「각 중앙은행의 공시가 자기 상대방만 드는 데 비해 이 편이 빠진 쪽을 서술하므로」

**기각한 대체 정의:**
구조가 비어 있지 않음을 보이는 인스턴스를 존재 정리의 증거로 쓰는 안. `currency-3` 과 `currency-4` 가
같은 안을 기각하면서 그 인스턴스의 값이 무엇인지가 우연이고 존재 정리가 그것을 증거로 쓰면 그 정리가 그 값에
매달린다고 적었으며, 그 값을 뒤에 고치면 정리가 조용히 다른 것을 말하게 된다.
-/
-- DD:CF-3742
def networkMembershipWitness : NetworkMembership NetworkWitnessNode where
  linked := fun k a b =>
    match k, a, b with
    | NetworkKind.centralBankSwap, NetworkWitnessNode.inBoth, NetworkWitnessNode.inBoth => true
    | NetworkKind.centralBankSwap, NetworkWitnessNode.inBoth, NetworkWitnessNode.inOne => true
    | NetworkKind.collateralPledge, NetworkWitnessNode.inBoth, NetworkWitnessNode.inBoth => true
    | NetworkKind.collateralPledge, NetworkWitnessNode.inOne, NetworkWitnessNode.inBoth => true
    | _, _, _ => false

/--
한 종류가 뒤늦게 서는 시대 지위의 증거.

**대응 비형식 개념:** 어느 종류가 첫 시점에 서지 않고 그 뒤에 서는 배치이며, 존재 정리가 이 값을
딛는다.

**이 정의가 배제하는 사례:**
망의 종류가 모든 시점에 같다고 보는 자리. 한 보고서가 업계가 은행지급확약을 새로 도입했다고 적고
그것이 결제 방식의 종류가 시점에 따라 새로 생긴 사례이므로, 모든 시점에 모든 종류를 참으로 두는 값을
증거로 쓰면 그 도입이 증거에서 지워진다.
조달처: E-24 §3-1 「결제 방식의 종류가 시점에 따라 새로 생긴 사례이므로 K-8 의 실례이기도 하다」

**기각한 대체 정의:**
종류가 사라지는 배치를 증거로 두는 안. 한 발행자의 임시 약정이 만료되도록 두어진 것이 그 사례이나
이 증거가 딛는 정리가 어느 시점에 서지 않는 종류의 존재를 들므로 생김과 사라짐 가운데 하나면 족하고,
둘을 함께 담으면 그 정리가 어느 쪽을 딛는지가 흐려진다.
-/
-- DD:CF-3741
def networkVintageWitness : NetworkVintage where
  present := fun t k =>
    match t, k with
    | 0, NetworkKind.tradeFinanceLink => false
    | _, _ => true

/--
어느 시점에 서지 않는 망의 종류가 있다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
망의 종류 전량이 모든 시점에 서야 한다. 그 관측은 종류의 열거가 시대에 걸리지 않는다는 뜻이며,
그러면 시대 지위 구조체가 담을 것이 없어지고 단계 열거의 시대 의존이 이 자리에서 사라진다.

**존재 형태로 진술하는 까닭(T-6):**
종류가 시점에 따라 생긴다는 것은 서지 않는 자리를 실제로 들어야 보이고, 임의의 시점과 종류에 대한
전칭으로는 그 생김이 진술되지 않는다. 시대 지위가 어느 종류에도 참을 주는 값을 가질 수 있으므로
전칭은 거짓이고 존재가 그 갈림을 든다.

**가정을 두지 않는다.** 증거를 직접 들어 존재를 보인다.

**T-3 분류:** 기여다. 망의 종류가 시대에 걸린다는 것을 구조가 실제로 담음을 보이고, 그 담김이
답할 항의 공역을 고정한 채로 선다는 설계가 이 정리로 재어지므로 기여 목록에 든다.
-/
-- DD:CF-3741
theorem exists_kind_absent_at_some_time :
    ∃ t : ℕ, ∃ k : NetworkKind, networkVintageWitness.present t k = false := by
  exact ⟨0, NetworkKind.tradeFinanceLink, rfl⟩

/--
같은 쌍이 한 종류에서 이어지고 다른 종류에서 이어지지 않는 자리가 있다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
어느 쌍이든 한 종류에서 이어지면 모든 종류에서 이어져야 한다. 그 관측은 종류가 이어짐을 가르지
않는다는 뜻이며, 그러면 여러 망이 한 그래프로 접혀 `network` 아크의 판별선이 묻는 합성이 물음으로
서지 않는다.

**존재 형태로 진술하는 까닭(T-6):**
같은 노드 집합 위에 다른 그래프가 선다는 것은 갈리는 쌍을 실제로 들어야 보이고, 임의의 쌍에 대한
전칭으로는 그 갈림이 진술되지 않는다. 이어짐이 모든 종류에서 같은 값을 주는 배치를 가질 수 있으므로
전칭은 거짓이다.

**가정을 두지 않는다.** 증거를 직접 들어 존재를 보인다.

**T-3 분류:** 기여다. `network` 아크의 판별선이 묻는 합성의 전제가 구조에서 실제로 성립함을
보이므로 기여 목록에 든다.
-/
-- DD:CF-3742
theorem exists_pair_linked_in_one_kind_only :
    ∃ a b : NetworkWitnessNode,
      networkMembershipWitness.linked NetworkKind.centralBankSwap a b = true
        ∧ networkMembershipWitness.linked NetworkKind.collateralPledge a b = false := by
  exact ⟨NetworkWitnessNode.inBoth, NetworkWitnessNode.inOne, rfl, rfl⟩

/--
두 종류의 겹침을 묻는 판정이 각 인자에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 어느 인자 하나만 참인 자리에서 참을 내야 한다. 그 관측은 그 판정이 논리곱이 아니라는
뜻이며, 그러면 한 종류에서만 이어지는 쌍이 겹치는 쌍으로 세어진다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 증거의 값을 전개하면 증명이 닫히므로 기여 목록에 들지 않는다. 결론을
부정한 사본이 컴파일에 실패하는 것만으로는 그 사본이 어느 증거 위에서 재어졌는지가 서지 않으므로,
각 인자가 홀로 참인 자리를 이 정리가 든다.
-/
-- DD:CF-3742
theorem linkedInBoth_pins_each_conjunct :
    networkMembershipWitness.linkedInBoth NetworkKind.centralBankSwap
        NetworkKind.collateralPledge NetworkWitnessNode.inBoth NetworkWitnessNode.inOne = false
      ∧ networkMembershipWitness.linkedInBoth NetworkKind.centralBankSwap
          NetworkKind.collateralPledge NetworkWitnessNode.inOne NetworkWitnessNode.inBoth = false
      ∧ networkMembershipWitness.linkedInBoth NetworkKind.centralBankSwap
          NetworkKind.collateralPledge NetworkWitnessNode.inBoth NetworkWitnessNode.inBoth = true
      ∧ networkMembershipWitness.linked NetworkKind.centralBankSwap
          NetworkWitnessNode.inBoth NetworkWitnessNode.inOne = true
      ∧ networkMembershipWitness.linked NetworkKind.collateralPledge
          NetworkWitnessNode.inOne NetworkWitnessNode.inBoth = true := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

end CrisisFramework.Definition
