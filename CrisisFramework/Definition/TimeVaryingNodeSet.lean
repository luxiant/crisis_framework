/-
정의층 — 시점마다의 노드 집합과 그 승계

규율: L-9(import 방향은 단방향), L-10(정의층은 무차원이며 시점 인덱스 `ℕ` 만 예외),
      L-13(정의층 대상은 시점 인덱스를 갖는 족으로 정의한다), A-1(`axiom` 금지),
      A-3(witness 의무), A-8(변이 검사와 논리 결합의 증거), C-1·C-2(`noncomputable` 과
      `Classical` 금지), C-3(판정 술어는 `Decidable`), C-9(전면 `simp` 금지),
      D-1·D-2(docstring 3항목), D-3(배제 사례는 실제 문면), D-7(용어집 선행 등록),
      D-8(witness 의 서술), T-2(반증 조건), T-3(기여 분류), T-4(가정의 명시),
      T-6(존재 형태).

**이 파일이 세우는 것은 노드 집합이 시점에 따라 바뀌는 것을 담는 자리다.** 중앙은행이 풋을 직접
떠안지 않고 별도 법인을 세워 손실을 흡수할 대차대조표를 만들었다는 것이 원전에 서 있는데(E-11 §3-1),
노드를 받는 선언은 노드를 시점과 무관한 타입 매개변수로 받고 시점마다 어느 노드가 서는지와 나간 노드의
자리를 누가 잇는지를 드는 자리가 없었다.

**노드의 타입을 시점에 딸리게 하지 않고 시점마다의 구성원과 승계를 따로 든다.** 노드 타입을 시점에
딸린 타입으로 두면 노드를 받는 선언 전량의 서명이 바뀌고 고정한 역량 질문의 서명이 함께 바뀌는데, 그
서명은 새 항과 열거의 원소와 판정 불가의 까닭의 세분으로만 고친다. 그래서 노드 타입을 그 지평 안에서
노드로 설 수 있는 주체를 담는 고정된 타입으로 두고, 그 가운데 어느 것이 그 시점에 서는지와 그 자리를
누가 잇는지를 이 파일의 구조가 든다. 망의 종류의 시대 지위와 노드 상태 배정의 족이 같은 꼴로 앞서 섰다.

**그 길의 대가는 둘이다.** 앞으로 설 노드를 타입이 미리 담아야 하고, 시점마다의 족이 그 시점의 구성원
밖의 노드를 다루지 않는다는 것을 서명이 막지 않는다. 뒤의 것은 망의 이어짐에 대해 이 파일의 판정이
진술로 든다.

**소속을 유한 집합으로 두지 않고 불린을 내는 함수로 둔다.** 유한 집합의 타입이 몫의 건전성과 명제
외연성을 끌어오고, 관측층의 공리 기준선이 비어 있어 그 층이 이 구조를 서명에서 받는 순간 초과가 선다.
망의 이어짐이 같은 사유로 같은 길을 갔다. 노드 집합 족은 그대로 두며, 그 족이 정의층의 실효 기준선의
사유로 들리는 자리를 이 파일이 건드리지 않는다.

**이 파일은 수를 시점 인덱스로만 쓴다.** 그 밖의 자리에 수가 서지 않는다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import Mathlib.Data.Nat.Notation
import CrisisFramework.Definition.Constraint
import CrisisFramework.Definition.NetworkKind

namespace CrisisFramework.Definition

/--
시점마다의 노드 집합과 그 승계.

**대응 비형식 개념:** 어느 시점에 어느 의사결정 단위가 노드로 서는가와, 한 노드의 자리를 다음 시점에
어느 노드가 잇는가. 원전이 중앙은행이 별도 법인을 세운 것을 노드 집합이 고정된 것이 아니라는 함의로
읽는다(E-11 §3-1).

**이 정의가 배제하는 사례:**
어느 법인의 묶음이 한 노드인가. 법인 사이의 관계를 드는 두 공개 자료가 연결과 지배를 날짜와 함께
들지만 그 둘 어디에도 결정 단위를 드는 칸이 없는데, 이 구조는 노드 타입을 주어진 것으로 받아 그 노드가
서는지와 그 자리를 누가 잇는지만 든다. 그래서 법인의 묶임이 바뀌어 노드의 경계가 옮겨 가는 것을 이
구조가 정하지 않고, 그것은 소속과 승계를 주는 쪽이 받는다.
조달처: E-86 §4-2 「두 자료 어디에도 어느 법인의 묶음이 하나의 결정 단위로 행동하는지를 드는 칸이 없다」

**기각한 대체 정의:**
노드 타입을 시점에 딸린 타입으로 두는 안. 그 시점에 없는 노드를 타입이 막으나 노드를 받는 선언 전량의
서명과 고정한 역량 질문의 서명이 함께 바뀌며, 두 노드가 하나로 합쳐지는 것은 타입의 의존만으로 담기지
않아 승계를 드는 자리가 여전히 필요하다. 소속을 유한 집합의 족으로 두는 안도 기각했다. 그 타입이 몫의
건전성과 명제 외연성을 끌어와 관측층이 이 구조를 서명에서 받는 순간 그 층의 공리 기준선을 넘는다.
승계를 선택값으로 두는 안도 기각했다. 한 노드의 자리가 둘 이상으로 갈리는 분할을 담지 못한다. 승계를 두
노드를 받는 불린 관계로 두는 안도 기각했다. 분할은 담으나 뒤를 잇는 노드가 없다는 판정이 노드 타입
전량을 훑어야 서서 임의의 타입에서 계산되지 않는다.

**용어집의 선행 등록을 받지 않는다.** 이 구조가 대응하는 것은 의사결정 단위의 집합이 시점에 따라 바뀌는
것인데 원전이 그것을 자기 문면으로 세우지 않는다. 원전이 세우는 것은 법인의 변환이고 그 관계가 의사결정
단위의 배정이 아니며(E-86 §3-4 · E-86 §4-2), 확정 결정이 법인을 의사결정 단위에 대한 관측 투영으로 두므로
이 구조는 노드를 시점에 놓으려고 세운 표현 수단이다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**
-/
-- DD:CF-5242
structure TimeVaryingNodeSet (Node : Type) where
  /-- 그 시점에 그 노드가 노드로 서는가. -/
  present : ℕ → Node → Bool
  /-- 그 시점에서 다음 시점으로 넘어갈 때 그 노드의 자리를 받는 노드들. 그 노드가 다음 시점에 서지 않으면
      목록이 빈 것이 뒤를 잇는 노드 없는 나감이고 하나인 것이 흡수이며 둘 이상인 것이 분할이다. 그 노드가
      다음 시점에도 서면 목록은 그 노드에서 떼어 나간 자리를 받는 노드들이다. -/
  successors : ℕ → Node → List Node

/-- witness (A-3). **무엇을 증거하는가.** 시점마다의 노드 집합 구조체가 비어 있지 않다. 어느 시점에도
어느 노드도 서지 않고 어느 노드의 자리도 잇지 않는 집합 하나를 든다. -/
-- DD:CF-5242
def TimeVaryingNodeSet.empty (Node : Type) : TimeVaryingNodeSet Node where
  present := fun _ _ => false
  successors := fun _ _ => []

/--
그 노드가 그 시점과 다음 시점 사이에 들어오는가.

**대응 비형식 개념:** 어느 시점에 노드로 서지 않던 주체가 다음 시점에 노드로 서는 것. 원전이 위기
대응으로 손실을 흡수할 대차대조표를 새로 세운 자리가 그것이다(E-11 §3-1).

**이 정의가 배제하는 사례:**
들어온 노드가 누구의 무엇을 받아 섰는가. 중앙은행이 풋을 직접 떠안지 않고 별도 법인을 세웠는데, 이
판정은 그 법인이 다음 시점에 선다는 것만 들고 그 자리가 어느 노드에서 왔는지는 승계의 목록이 든다.
그래서 앞선 노드 없이 새로 세워진 노드와 분할로 생긴 노드가 이 판정에서 갈리지 않는다.
조달처: E-11 §3-1 「연준은 직접 풋을 인수하지 않고」

**기각한 대체 정의:**
들어옴을 다음 시점의 소속만으로 두는 안. 그러면 앞 시점에도 서 있던 노드가 들어온 것으로 세어져
들어옴과 머묾이 접힌다. 들어옴을 어느 노드의 승계 목록에 드는 것으로 두는 안도 기각했다. 앞선 노드
없이 새로 서는 노드를 놓치고, 이미 서 있던 노드가 다른 노드를 흡수하는 자리를 들어온 것으로 센다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**

**수 체계를 받지 않는다.** 인덱스를 뺀 나머지가 판정이다.
-/
-- DD:CF-5242
def TimeVaryingNodeSet.entered {Node : Type} (S : TimeVaryingNodeSet Node) (t : ℕ) (x : Node) :
    Bool :=
  !S.present t x && S.present (t + 1) x

/--
그 노드가 그 시점과 다음 시점 사이에 나가는가.

**대응 비형식 개념:** 어느 시점에 노드로 서던 주체가 다음 시점에 노드로 서지 않는 것. 합병과 분할과
실패가 다 그 자리를 거친다.

**이 정의가 배제하는 사례:**
회계 단위의 경계가 옮겨 가는 연결. 한 은행이 유동성 풋이 걸린 기업어음을 사들인 뒤 그 기구들을 4분기에
연결했는데, 이 판정은 노드로 서는지만 읽으므로 그 연결이 그 기구들을 나가게 하지 않는다. 연결이 결정의
경계를 옮겼는지는 소속을 주는 쪽이 정하고 이 판정이 정하지 않는다.
조달처: E-92 §2-3 「그 매입이 연결 여부를 다시 따지는 사건이 되어」

**기각한 대체 정의:**
나감을 승계의 목록이 비지 않은 것으로 두는 안. 그러면 자리를 떼어 주고도 서 있는 노드가 나간 것으로
세어지고, 뒤를 잇는 노드 없이 나간 노드가 빠진다. 나감을 다음 시점의 소속만으로 두는 안도 기각했다.
그러면 앞 시점에도 서지 않던 주체가 나간 것으로 세어진다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**

**수 체계를 받지 않는다.** 인덱스를 뺀 나머지가 판정이다.
-/
-- DD:CF-5242
def TimeVaryingNodeSet.exited {Node : Type} (S : TimeVaryingNodeSet Node) (t : ℕ) (x : Node) :
    Bool :=
  S.present t x && !S.present (t + 1) x

/--
그 노드가 그 자리를 받는 노드 없이 나가는가.

**대응 비형식 개념:** 노드가 나가고 그 자리를 다음 시점의 어느 노드도 받지 않는 것. 정리되어 문을 닫는
자리가 그것이다.

**이 정의가 배제하는 사례:**
나간 노드가 낸 청구권이 어떻게 되는가. 주 인가 당국이 한 은행의 문을 닫았는데 예금자 전량이 손실 없이
돌려받고 주주와 일부 무담보 채권자는 보호받지 못했으므로, 같은 노드가 낸 청구권의 갈래마다 처분이
갈렸다. 이 판정은 나감과 그 자리를 받는 노드의 유무만 들고, 그 노드가 낸 청구권이 갈래마다 어디로
가는지를 담지 않는다.
조달처: E-98 §3-1 「같은 날 주 인가 당국이 문을 닫은 시그니처은행에도 같은 예외를 알린다」

**기각한 대체 정의:**
이 판정을 따로 세우지 않고 나감과 승계 목록의 비어 있음을 부르는 쪽이 매번 잇게 하는 안. 문을 닫는
나감과 다른 노드에 흡수되는 나감이 원전에서 다른 사건으로 서는데, 그 둘을 가르는 자리가 선언으로
서지 않으면 그 갈림이 부르는 자리마다 다시 짜인다. 승계 목록의 길이로 가르는 안도 기각했다. 길이를
세면 이 층에 시점 인덱스가 아닌 수가 들어온다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**

**수 체계를 받지 않는다.** 인덱스를 뺀 나머지가 판정이다.
-/
-- DD:CF-5242
def TimeVaryingNodeSet.exitedWithoutSuccessor {Node : Type} (S : TimeVaryingNodeSet Node) (t : ℕ)
    (x : Node) : Bool :=
  S.exited t x && (S.successors t x).isEmpty

/--
앞의 노드가 나가며 그 자리를 뒤의 노드 하나가 받는가.

**대응 비형식 개념:** 노드가 나가고 그 자리 전부를 다음 시점에 서는 다른 노드 하나가 받는 것. 합병으로
사라지는 쪽과 남는 쪽의 관계가 그것이다.

**이 정의가 배제하는 사례:**
합병이 어느 갈래였는가. 한 감독 당국의 변환 표가 앞선 법인과 뒤를 잇는 법인과 날짜에 더해 그 합병이
인가가 사라지는 것인지 인가가 남는 것인지를 따로 드는데, 이 판정은 누가 나가고 누가 그 자리를 받는지만
들어 그 둘을 가르지 않는다.
조달처: E-86 §3-4 「변환 표가 앞선 법인과 뒤를 잇는 법인과 변환의 날짜와 갈래를 들고」

**기각한 대체 정의:**
흡수를 승계 목록이 뒤의 노드를 품는 것으로 두는 안. 그러면 한 노드의 자리가 둘로 갈리는 분할이 그
둘 각각으로의 흡수로 세어진다. 받는 노드가 다음 시점에 서는지를 묻지 않는 안도 기각했다. 그러면 목록이
다음 시점에 서지 않는 노드를 들 때 그 노드가 자리를 받은 것으로 세어진다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**

**수 체계를 받지 않는다.** 인덱스를 뺀 나머지가 판정이다.
-/
-- DD:CF-5242
def TimeVaryingNodeSet.absorbedInto {Node : Type} [BEq Node] (S : TimeVaryingNodeSet Node) (t : ℕ)
    (x y : Node) : Bool :=
  S.exited t x && S.present (t + 1) y && S.successors t x == [y]

/--
노드 상태 배정의 족에서 소속을 읽은 시점마다의 노드 집합.

**대응 비형식 개념:** 노드 상태 배정의 족이 그 시점에 상태를 주는 주체를 그 시점의 노드로 읽는 것. 그
족의 문서화 문면이 주체가 새로 생기는 것을 그 타입에 미리 든 자리가 상태를 얻는 것으로 담는다고 적으므로,
그 족과 이 구조가 같은 소속을 내야 한다.

**이 정의가 배제하는 사례:**
색인에 들면서 상태를 갖지 않는 주체. 원전의 회계틀이 은행과 비은행 채권자 부문을 같은 색인 집합에 두고
대차대조표 항등식을 은행에만 세우는데, 이 유도는 상태를 갖는 주체만 노드로 읽으므로 그 채권자 부문은
색인에 들되 이 집합에 서지 않는다.
조달처: E-51 §10 「은행과 비은행 채권자가 같은 색인 집합의 원소로 서고 대차대조표 항등식은 은행만 갖는다」

**기각한 대체 정의:**
소속을 배정과 따로 두고 둘이 같다는 것을 정리로 세우는 안. 두 자리가 서고 그 둘이 갈릴 수 있으며, 같음을
보이려면 쓰는 자리마다 그 정리를 불러야 한다. 노드 상태 배정의 족에 승계를 필드로 더하는 안도 기각했다.
그 선언을 고치면 그 witness 와 원장 표지가 함께 움직이고, 승계가 상태와 색인이 다른 자리여서 한 구조에
두면 상태를 갖지 않는 주체의 승계를 적을 자리가 서지 않는다.

**수 체계를 매개변수로 받는다.**
-/
-- DD:CF-5242
def TimeVaryingNodeSet.ofAssignment {Party Num Currency Asset : Type}
    (F : NodeStateAssignmentFamily Party Num Currency Asset) (succ : ℕ → Party → List Party) :
    TimeVaryingNodeSet Party where
  present := fun t p => ((F t).stateOf p).isSome
  successors := succ

/--
시점마다의 노드 집합의 증거가 서는 주체의 열거.

**대응 비형식 개념:** 없다. 들어옴과 두 갈래의 나감과 자리를 떼어 주고도 서 있는 것이 한 증거 위에서 함께
서야 판정 넷이 갈리는 것이 증거로 서며, 이 열거는 그 자리를 채우는 표현 수단이다.

**이 정의가 배제하는 사례:**
증거의 주체 타입을 원소가 하나인 타입으로 두는 자리. 중앙은행이 서 있는 채로 별도 법인이 새로 서는 것이
원전의 사례이므로 한 시점에 선 주체와 서지 않은 주체가 함께 있어야 하는데, 원소가 하나이면 그 둘이 한
증거에 담기지 않는다.
조달처: E-11 §3-1 「정책 주체가 노드를 신설해서 경계 자체를 바꾼다」

**기각한 대체 정의:**
증거의 주체를 자연수로 두는 안. 이 층이 자연수를 시점 인덱스로만 쓰므로 노드의 이름으로 쓰면 그 예외를
벗어나고, 선례가 증거용 주체마다 열거를 세운다. 망의 이어짐의 증거 열거를 다시 쓰는 안도 기각했다. 그
열거의 원소가 둘이어서 판정 넷을 가르는 다섯 자리가 서지 않는다.

**용어집의 선행 등록을 받지 않는다.** 원소의 이름이 증거의 자리를 가리키는 색인이고 비형식 개념에
대응하지 않는다.
-/
-- DD:CF-5242
inductive NodeSetWitnessNode where
  /-- 모든 시점에 서는 정책 주체. 첫 시점에 자리의 일부를 새 법인에 떼어 준다. -/
  | policyAuthority
  /-- 첫 시점에 서지 않고 그 뒤에 서는 별도 법인. -/
  | facilityVehicle
  /-- 모든 시점에 서며 나간 노드의 자리를 받는 노드. -/
  | acquirer
  /-- 첫 시점에 서고 그 뒤에 나가며 그 자리를 받는 노드에게 넘기는 노드. -/
  | absorbedNode
  /-- 첫 시점에 서고 그 뒤에 나가며 그 자리를 받는 노드가 없는 노드. -/
  | closedNode
  deriving DecidableEq, Repr

/--
들어옴과 두 갈래의 나감과 자리를 떼어 줌을 함께 내는 증거.

**대응 비형식 개념:** 정책 주체가 서 있는 채로 자리의 일부를 새 법인에 떼어 주고, 한 노드가 다른 노드에
흡수되며, 다른 한 노드가 자리를 받는 노드 없이 나가는 배치이며, 존재 정리와 논리 결합의 증거가 이 한 값을
딛는다.

**이 정의가 배제하는 사례:**
노드 집합이 모든 시점에 같다고 보는 자리. 원전이 정책 주체가 노드를 새로 세워 경계를 바꾼다고 적으므로,
모든 시점에 모든 주체를 참으로 두는 값을 증거로 쓰면 그 신설이 증거에서 지워진다.
조달처: E-11 §3-1 「정책 주체가 노드를 신설해서 경계 자체를 바꾼다」

**기각한 대체 정의:**
구조가 비어 있지 않음을 보이는 인스턴스를 존재 정리의 증거로 쓰는 안. 그 값이 무엇인지가 우연이고 존재
정리가 그것을 증거로 쓰면 그 정리가 그 값에 매달리며, 그 값을 뒤에 고치면 정리가 조용히 다른 것을 말하게
된다. 망의 이어짐의 증거가 같은 안을 같은 사유로 기각했다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**
-/
-- DD:CF-5242
def nodeSetWitness : TimeVaryingNodeSet NodeSetWitnessNode where
  present := fun t x =>
    match x with
    | NodeSetWitnessNode.policyAuthority => true
    | NodeSetWitnessNode.facilityVehicle =>
      match t with
      | 0 => false
      | _ + 1 => true
    | NodeSetWitnessNode.acquirer => true
    | NodeSetWitnessNode.absorbedNode =>
      match t with
      | 0 => true
      | _ + 1 => false
    | NodeSetWitnessNode.closedNode =>
      match t with
      | 0 => true
      | _ + 1 => false
  successors := fun t x =>
    match x with
    | NodeSetWitnessNode.policyAuthority =>
      match t with
      | 0 => [NodeSetWitnessNode.facilityVehicle]
      | _ + 1 => []
    | NodeSetWitnessNode.facilityVehicle => []
    | NodeSetWitnessNode.acquirer => []
    | NodeSetWitnessNode.absorbedNode =>
      match t with
      | 0 => [NodeSetWitnessNode.acquirer]
      | _ + 1 => []
    | NodeSetWitnessNode.closedNode => []

/--
뒤늦게 노드로 서는 주체가 있다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
어느 주체든 앞 시점에 서지 않았으면 다음 시점에도 서지 않아야 한다. 그 관측은 노드 집합이 새 노드를 받지
않는다는 뜻이며, 그러면 중앙은행이 별도 법인을 세운 자리가 이 구조에 담길 것이 없어진다.

**존재 형태로 진술하는 까닭(T-6):**
노드 집합이 새 노드를 받는다는 것은 들어오는 자리를 실제로 들어야 보이고, 임의의 시점과 주체에 대한
전칭으로는 그 들어옴이 진술되지 않는다. 소속이 모든 시점에 같은 값을 주는 집합이 있으므로 전칭은 거짓이다.

**가정을 두지 않는다.** 증거를 직접 들어 존재를 보인다.

**T-3 분류:** 기여다. 노드 집합이 시점에 따라 바뀐다는 것을 노드 타입의 서명을 고치지 않은 구조가 실제로
담음을 보이므로 기여 목록에 든다.
-/
-- DD:CF-5242
theorem exists_node_entering_later :
    ∃ t : ℕ, ∃ x : NodeSetWitnessNode, nodeSetWitness.entered t x = true := by
  exact ⟨0, NodeSetWitnessNode.facilityVehicle, rfl⟩

/--
나감이 그 자리를 받는 노드가 있는가로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
나가는 노드가 전부 그 자리를 받는 노드를 갖거나 전부 갖지 않아야 한다. 그 관측은 흡수와 문을 닫는 것이
한 갈래로 접힌다는 뜻이며, 그러면 승계를 드는 자리가 쓸모를 잃는다.

**존재 형태로 진술하는 까닭(T-6):**
두 갈래가 함께 선다는 것은 갈리는 두 노드를 실제로 들어야 보이고, 승계가 모든 노드에 빈 목록을 주는 집합이
있으므로 흡수에 대한 전칭은 거짓이다.

**가정을 두지 않는다.** 증거를 직접 들어 존재를 보인다.

**T-3 분류:** 기여다. 나감의 두 갈래가 이 구조에서 실제로 갈림을 보이고, 소속만 드는 자리로는 그 갈림이 서지
않는다는 설계가 이 정리로 재어지므로 기여 목록에 든다.
-/
-- DD:CF-5242
theorem exists_exit_split_by_successor :
    ∃ t : ℕ, ∃ x y z : NodeSetWitnessNode,
      nodeSetWitness.exitedWithoutSuccessor t x = true
        ∧ nodeSetWitness.absorbedInto t y z = true := by
  exact ⟨0, NodeSetWitnessNode.closedNode, NodeSetWitnessNode.absorbedNode,
    NodeSetWitnessNode.acquirer, rfl, rfl⟩

/--
들어옴의 판정이 각 인자에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 어느 인자 하나만 참인 자리에서 참을 내야 한다. 그 관측은 그 판정이 논리곱이 아니라는 뜻이며,
그러면 앞 시점에도 서 있던 노드나 다음 시점에도 서지 않는 주체가 들어온 것으로 세어진다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 증거의 값을 전개하면 증명이 닫히므로 기여 목록에 들지 않는다. 결론을 부정한
사본이 컴파일에 실패하는 것만으로는 그 사본이 어느 증거 위에서 재어졌는지가 서지 않으므로, 각 인자가 홀로
참인 자리를 이 정리가 든다.
-/
-- DD:CF-5242
theorem entered_pins_each_conjunct :
    nodeSetWitness.entered 0 NodeSetWitnessNode.policyAuthority = false
      ∧ nodeSetWitness.entered 1 NodeSetWitnessNode.closedNode = false
      ∧ nodeSetWitness.entered 0 NodeSetWitnessNode.facilityVehicle = true := by
  exact ⟨rfl, rfl, rfl⟩

/--
나감의 판정이 각 인자에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 어느 인자 하나만 참인 자리에서 참을 내야 한다. 그 관측은 그 판정이 논리곱이 아니라는 뜻이며,
그러면 다음 시점에도 서 있는 노드나 앞 시점에도 서지 않던 주체가 나간 것으로 세어진다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 증거의 값을 전개하면 증명이 닫히므로 기여 목록에 들지 않는다. 결론을 부정한
사본이 컴파일에 실패하는 것만으로는 그 사본이 어느 증거 위에서 재어졌는지가 서지 않으므로, 각 인자가 홀로
참인 자리를 이 정리가 든다.
-/
-- DD:CF-5242
theorem exited_pins_each_conjunct :
    nodeSetWitness.exited 0 NodeSetWitnessNode.policyAuthority = false
      ∧ nodeSetWitness.exited 1 NodeSetWitnessNode.closedNode = false
      ∧ nodeSetWitness.exited 0 NodeSetWitnessNode.closedNode = true := by
  exact ⟨rfl, rfl, rfl⟩

/--
받는 노드 없는 나감의 판정이 각 인자에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 어느 인자 하나만 참인 자리에서 참을 내야 한다. 그 관측은 그 판정이 논리곱이 아니라는 뜻이며,
그러면 흡수된 노드나 나가지 않고 서 있는 노드가 문을 닫은 것으로 세어진다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 증거의 값을 전개하면 증명이 닫히므로 기여 목록에 들지 않는다. 결론을 부정한
사본이 컴파일에 실패하는 것만으로는 그 사본이 어느 증거 위에서 재어졌는지가 서지 않으므로, 각 인자가 홀로
참인 자리를 이 정리가 든다.
-/
-- DD:CF-5242
theorem exitedWithoutSuccessor_pins_each_conjunct :
    nodeSetWitness.exitedWithoutSuccessor 0 NodeSetWitnessNode.absorbedNode = false
      ∧ nodeSetWitness.exitedWithoutSuccessor 0 NodeSetWitnessNode.acquirer = false
      ∧ nodeSetWitness.exitedWithoutSuccessor 0 NodeSetWitnessNode.closedNode = true := by
  exact ⟨rfl, rfl, rfl⟩

/--
흡수의 판정이 각 인자에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 어느 인자 하나가 거짓인 자리에서 참을 내야 한다. 그 관측은 그 판정이 세 인자의 논리곱이 아니라는
뜻이며, 그러면 자리를 떼어 주고도 서 있는 정책 주체가 새 법인에 흡수된 것으로 세어지거나, 나간 노드가
자리를 넘기지 않은 노드나 다음 시점에 서지 않는 노드에 흡수된 것으로 세어진다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 증거의 값을 전개하면 증명이 닫히므로 기여 목록에 들지 않는다. 결론을 부정한
사본이 컴파일에 실패하는 것만으로는 그 사본이 어느 증거 위에서 재어졌는지가 서지 않으므로, 인자마다 그
인자만 거짓인 자리를 이 정리가 든다. 받는 노드가 다음 시점에 서지 않는 배치는 증거에 없으므로 증거의 승계
목록만 갱신 문법으로 바꾼 값을 정리 안에 든다.
-/
-- DD:CF-5242
theorem absorbedInto_pins_each_conjunct :
    nodeSetWitness.absorbedInto 0 NodeSetWitnessNode.absorbedNode
        NodeSetWitnessNode.policyAuthority = false
      ∧ nodeSetWitness.absorbedInto 0 NodeSetWitnessNode.policyAuthority
          NodeSetWitnessNode.facilityVehicle = false
      ∧ ({ nodeSetWitness with
            successors := fun _ _ => [NodeSetWitnessNode.closedNode] }).absorbedInto 0
          NodeSetWitnessNode.absorbedNode NodeSetWitnessNode.closedNode = false
      ∧ nodeSetWitness.absorbedInto 0 NodeSetWitnessNode.absorbedNode
          NodeSetWitnessNode.acquirer = true := by
  exact ⟨rfl, rfl, rfl, rfl⟩

/--
그 시점의 이어짐이 그 시점에 노드로 선 두 노드만 잇는가.

**대응 비형식 개념:** 어느 종류의 망에서 이어지는 쌍의 두 끝이 그 시점의 노드로 서는가. 노드 타입을 시점과
무관하게 두므로 이어짐의 족이 그 시점에 서지 않은 노드를 잇는 것을 서명이 막지 않으며, 이 판정이 그 자리를
진술로 든다.

**이 정의가 배제하는 사례:**
두 노드가 서 있는 채로 이어짐만 끝나는 것. 앞선 위기에 세워진 임시 약정들이 그 위기가 가라앉은 뒤
만료되도록 두어졌는데, 약정의 두 당사자가 그대로 선 채 이어짐만 사라졌으므로 이 판정은 그 만료를 걸지 않고
참으로 남는다. 이어짐이 끝나는 것은 시점마다의 이어짐이 든다.
조달처: E-61 §4-3 「그 위기가 가라앉은 뒤 그 라인들이 만료되도록 두어졌다」

**기각한 대체 정의:**
이 판정을 그 시점과 종류마다 모든 쌍을 훑는 전칭으로 두는 안. 노드 타입 전량을 훑어야 서서 임의의
타입에서 계산되지 않는다. 이어짐 구조체에 소속을 필드로 더하는 안도 기각했다. 그 선언을 고치면 그
witness 와 원장 표지가 함께 움직이고, 이어짐을 쓰는 선언이 소속을 쓰지 않는 자리까지 그 값을 지어 넣게
된다.

**인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.**

**수 체계를 받지 않는다.** 인덱스를 뺀 나머지가 판정이다.
-/
-- DD:CF-5243
def TimeVaryingNodeSet.linkRespectsPresence {Node : Type} (S : TimeVaryingNodeSet Node)
    (F : NetworkMembershipFamily Node) (t : ℕ) (k : NetworkKind) (a b : Node) : Bool :=
  !(F t).linked k a b || (S.present t a && S.present t b)

/--
들어오기 전의 노드를 잇는 이어짐이 그 판정에서 걸린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
어느 이어짐의 족이든 그 시점에 서지 않은 노드를 잇지 않아야 한다. 그 관측은 노드 타입이 시점과 무관한데도
시점마다의 족이 그 시점의 구성원 밖을 다루지 않는다는 것이 서명에서 따라 나온다는 뜻이며, 그러면 이
판정이 걸 것이 없어진다.

**존재 형태로 진술하는 까닭(T-6):**
서명이 그 자리를 막지 않는다는 것은 걸리는 이어짐을 실제로 들어야 보이고, 어느 쌍도 잇지 않는 족에서는
판정이 모든 쌍에 참을 내므로 전칭은 거짓이다.

**가정을 두지 않는다.** 증거를 직접 들어 존재를 보인다.

**T-3 분류:** 기여다. 노드 타입의 서명을 고치지 않은 길의 대가가 어디에 서는지를 구조 안의 명제로 드는
유일한 자리이므로 기여 목록에 든다.
-/
-- DD:CF-5243
theorem exists_link_to_absent_node :
    ∃ (F : NetworkMembershipFamily NodeSetWitnessNode) (t : ℕ) (k : NetworkKind)
      (a b : NodeSetWitnessNode),
      (F t).linked k a b = true ∧ nodeSetWitness.linkRespectsPresence F t k a b = false := by
  exact ⟨NetworkMembership.constant ⟨fun _ _ _ => true⟩, 0, NetworkKind.collateralPledge,
    NodeSetWitnessNode.policyAuthority, NodeSetWitnessNode.facilityVehicle, rfl, rfl⟩

/--
이어짐의 소속 판정이 각 인자에서 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 이어진 쌍의 한 끝만 서는 자리에서 참을 내거나, 두 끝이 다 서는 이어진 쌍에서 거짓을 내야 한다.
그 관측은 그 판정이 이어지지 않음과 두 끝의 소속의 논리곱을 논리합으로 묶은 것이 아니라는 뜻이며, 그러면
들어오기 전의 노드를 잇는 이어짐이 걸리지 않거나 정상인 이어짐이 걸린다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 증거의 값을 전개하면 증명이 닫히므로 기여 목록에 들지 않는다. 결론을 부정한
사본이 컴파일에 실패하는 것만으로는 그 사본이 어느 증거 위에서 재어졌는지가 서지 않으므로, 두 결합이
갈리는 자리와 이어진 쌍의 두 끝이 각각 홀로 서지 않는 자리를 이 정리가 든다.
-/
-- DD:CF-5243
theorem linkRespectsPresence_pins_each_conjunct :
    nodeSetWitness.linkRespectsPresence (NetworkMembership.constant ⟨fun _ _ _ => true⟩) 0
        NetworkKind.collateralPledge NodeSetWitnessNode.policyAuthority
        NodeSetWitnessNode.acquirer = true
      ∧ nodeSetWitness.linkRespectsPresence (NetworkMembership.constant ⟨fun _ _ _ => true⟩) 0
          NetworkKind.collateralPledge NodeSetWitnessNode.policyAuthority
          NodeSetWitnessNode.facilityVehicle = false
      ∧ nodeSetWitness.linkRespectsPresence (NetworkMembership.constant ⟨fun _ _ _ => true⟩) 0
          NetworkKind.collateralPledge NodeSetWitnessNode.facilityVehicle
          NodeSetWitnessNode.policyAuthority = false
      ∧ nodeSetWitness.linkRespectsPresence (NetworkMembership.constant ⟨fun _ _ _ => false⟩) 0
          NetworkKind.collateralPledge NodeSetWitnessNode.policyAuthority
          NodeSetWitnessNode.facilityVehicle = true := by
  exact ⟨rfl, rfl, rfl, rfl⟩

end CrisisFramework.Definition

