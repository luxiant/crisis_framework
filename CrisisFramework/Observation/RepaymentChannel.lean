/-
관측층 — 상환과 조정의 측정 채널

규율: L-14(값을 담지 않고 사상의 명세만 담는다), L-9(의존 방향), L-10(관측층 무차원),
      G-1(측정 방법이 다르면 다른 개념), D-1·D-2(docstring 3항목),
      A-3(witness 의무), D-8(witness 예외), T-2(반증 조건), T-4(가정의 명시).

**이 파일이 그 항의 답을 조립한다.** 채널이 무엇을 가를 수 있는지를 칸으로 들고, 그 칸을
읽어 답을 짓는 선언이 같은 파일에 선다. 조립을 막았던 사유가 둘이었고 둘 다 풀렸다. 아래 층의 판정을
직접 부르면 그 층이 정한 수 체계와 공리가 이 층으로 따라오는데 조립이 그 판정을 주체와 두 시점을 받는
사상으로 받으므로 그 자리가 서지 않고, 자산이 줄어든 까닭을 가르는 축이 회계층에 서서 조정 칸의 답이
설 근거가 생겼다.

**어느 판정도 읽지 않는 필드를 두지 않는다.** 그 원칙이 칸의 수를 정했다. 만기 분해의 칸을
처음에 두었는데 어느 판정도 그것을 읽지 않으므로 그 칸이 설 근거가 없다.

**판정마다 읽는 칸의 집합이 겹치면서 같지 않다.** 그 겹침과 어긋남이 그 항의 답이 여러 축으로
서 있다는 구조의 반영이다. 한쪽만 서는 경로가 있으므로 판정을 하나로 묶지 않는다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/

import CrisisFramework.Observation.CompetencyQuestion

namespace CrisisFramework.Observation

/--
상환과 조정의 측정 채널.

**대응 비형식 개념:** 어느 공표 경로가 한 주체의 상환 실패와 조정을 재는 데 필요한 값을 어디까지
가르는가. 재무제표와 감독 공시처럼 서로 다른 경로가 서로 다른 칸에서 막히므로 그 막힘의 자리를
칸으로 받는다.

**이 정의가 배제하는 사례:**
암묵적 유동성 풋(Claessens · Pozsar · Ratnovski · Singh 2012 · E-137 §2-3). 시장 조달이 마르자
은행이 자기 기구를 되받아 뜻밖의 노출을 떠안은 자리인데, 그 받침이 어느 경로의 칸에도 서지 않는다. 이 구조는 공표
수치가 무엇을 가르는가만 받으므로 공표되지 않는 받침은 칸으로 서지 않고, 그 결손은 채널의 결손이
아니라 구조의 결손이다.

**기각한 대체 정의:**
칸을 하나로 두고 그 항에 답할 수 있는가만 받는 안. 답이 서지 않을 때 어느 자리에서 막혔는지가
사라지는데, 두 총액이 읽히지 않는 것과 인출액이 읽히지 않는 것과 자산 감소의 까닭이 갈리지 않는
것이 서로 다른 결손이다. L-14 가 관측층에 등재되는 소스 없음을 주요 산출물로 들므로 그 결손이
칸으로 갈려야 산출이 된다. 만기 분해를 칸으로 두는 안도 기각했다. 어느 판정도 그 칸을 읽지
않는다.

**칸 여섯이 주체를 받는다.** 그 여섯이 두 총액을 가르는가와 액수를 통화별로 가르는가와 당장 내줄
수 있는 것과 유출액과 자산 감소의 까닭과 의무액과 지급액을 묻는 것이라 전부 그 주체의 성질이며, 보고
제도의 성질이 아니다. 같은 층의 다른 경로들이 그 판별선으로 주체를 받는 칸과 받지 않는 칸을 갈라 두었고,
이 경로가 그 관례보다 앞서 서서 칸 하나만 주체를 받고 있었다.

**유형별 입도가 이 색인의 특수한 경우로 담긴다.** 주체를 받는 칸은 같은 유형의 주체들이 같은 값을
받는 것을 허용하므로, 발행자 유형별 공시의 입도가 그 허용 안에 든다. 관측층이 사상의 명세만 담으므로
입도가 실물보다 고운 것이 결함이 아니며, 예대율 상한이 외국은행 국내지점에 적용되지 않는 것이 그
유형별 가름의 실물 근거다. 노드 종류에서 주체로 가는 사상이 없는 것이 이 자리에서는 결손을 내지
않는다.

**값을 담지 않는다.** 모든 칸이 판정이며 금액을 들지 않는다.
-/
-- DD:CF-1264
structure RepaymentChannel (Entity : Type) where
  /-- 그 주체가 이 경로의 공표 대상에 드는가. -/
  coversEntity : Entity → Bool
  /-- 그 주체의 자산 총액과 부채 총액을 함께 가르는가. -/
  resolvesTotals : Entity → Bool
  /-- 그 주체에 대해 이 경로가 드는 액수를 통화별로 가르는가. 회계층의 판정이 저마다 같은 통화의
      액수를 받고 통화 간 환산을 금지하므로, 가르지 않으면 어느 판정의 입력도 서지 않는다. -/
  resolvesCurrencySplit : Entity → Bool
  /-- 그 주체가 당장 내줄 수 있는 것의 액수를 가르는가. 그 범위는 감독 규범의 고유동성자산 첫째
      등급이며(`CF-1398`), 이 칸은 경로가 그 범위에 대응하는 값을 드는가를 묻는다. -/
  resolvesCashLike : Entity → Bool
  /-- 그 주체에게서 그 구간에 돌려달라는 요구로 빠져나간 액수를 가르는가. 기말 잔액의 차이가 아니라
      구간 중의 유출이다. -/
  resolvesWithdrawal : Entity → Bool
  /-- 그 주체의 자산이 줄어든 까닭을 가르는가. 그 까닭은 부채가 소멸하며 줄어든 감소와 자기자본이
      흡수한 감소이며, 회계층의
      판정이 두 시점의 두 총액으로 그 둘을 가른다(`CF-2003`). -/
  resolvesReductionCause : Entity → Bool
  /-- 그 주체에게 지급 의무가 선 액수와 그 구간에 내준 액수를 함께 가르는가. 회계층의 판정이 그 둘을
      받으므로 한쪽만 드는 경로는 이 칸이 거짓이다. -/
  resolvesRepaymentFailure : Entity → Bool

/--
witness (A-3).

**무엇을 증거하는가.** 어느 칸도 가르지 못하는 경로가 이 구조에 담긴다는 것. 소스가 전무한
자리를 구조가 표현할 수 있어야 L-14 의 소스 없음이 값으로 등재된다.
-/
-- DD:CF-1264
def RepaymentChannel.noSource {Entity : Type} : RepaymentChannel Entity where
  coversEntity := fun _ => false
  resolvesTotals := fun _ => false
  resolvesCurrencySplit := fun _ => false
  resolvesCashLike := fun _ => false
  resolvesWithdrawal := fun _ => false
  resolvesReductionCause := fun _ => false
  resolvesRepaymentFailure := fun _ => false

/--
지급능력을 답할 수 있는가.

**대응 비형식 개념:** 이 경로가 그 주체의 지급능력 조건이 성립했는지를 낼 수 있는가. 회계층의
판정이 통화로 색인된 두 총액을 받으므로 총액과 통화 분해가 함께 서야 한다.

**이 정의가 배제하는 사례:**
2020년 3월 미국 국채시장의 혼란(E-04 §2). 그 구간에 보유 주체의 두 총액이 공시되고 있었으므로
이 판정이 참을 내는데, 지급능력이 깨지지 않은 채 조달이 조인 것이 그 사건의 요지다. 이 판정은
답을 낼 수 있는가만 묻고 그 답이 위기를 설명하는가를 묻지 않는다.

**기각한 대체 정의:**
인출 충족의 판정과 하나로 묶어 그 항에 답할 수 있는가만 내는 안. 두 판정이 읽는 칸이 다르고
서로를 함의하지 않으므로, 묶으면 한쪽만 서는 경로에서 어느 쪽이 섰는지가 사라진다. 재무제표
경로가 바로 그 경우여서 두 총액은 읽히고 인출액은 읽히지 않는다.

**값을 담지 않는다.**
-/
-- DD:CF-1264
def RepaymentChannel.answersSolvency {Entity : Type}
    (C : RepaymentChannel Entity) (n : Entity) : Bool :=
  C.coversEntity n && C.resolvesTotals n && C.resolvesCurrencySplit n

/--
인출 충족을 답할 수 있는가.

**대응 비형식 개념:** 이 경로가 그 구간에 돌려달라는 요구를 당장 내줄 수 있는 것으로 맞추었는지를
낼 수 있는가. 회계층의 판정이 빠져나간 액수와 당장 내줄 수 있는 것의 액수를 받으며, 두 액수가
같은 통화의 것이어야 하므로 경로가 액수를 통화별로 가르는 것이 함께 서야 한다.

**이 정의가 배제하는 사례:**
노던록의 도매 조달이 마른 것(Adrian · Shin 2010 · E-03 §3-4). 그 자리에서 빠져나간 것이 롤오버 거부였고
만기가 와서 돌려준 것과 요구를 받아 돌려준 것이 공시에서 갈리지 않으므로, 이 판정이 참을 내는
경로에서도 그 둘이 섞인 값이 나온다. 요구인가를 가르는 칸은 이 구조에 없다.

**기각한 대체 정의:**
두 총액의 칸을 함께 요구하는 안. 인출 충족이 두 총액을 받지 않으므로 함께 요구하면 인출액과
현금성은 읽히는데 두 총액이 읽히지 않는 경로가 답하지 못하는 것으로 접히며, 그 접힘의 까닭이
판정의 과잉 요구라서 경로의 결손과 구별되지 않는다.

**값을 담지 않는다.**
-/
-- DD:CF-1264
def RepaymentChannel.answersWithdrawalCoverage {Entity : Type}
    (C : RepaymentChannel Entity) (n : Entity) : Bool :=
  C.coversEntity n && C.resolvesCashLike n && C.resolvesWithdrawal n
    && C.resolvesCurrencySplit n

/--
자산 감소를 답할 수 있는가.

**대응 비형식 개념:** 이 경로가 그 주체의 대차대조표가 줄었는지와 왜 줄었는지를 함께 낼 수
있는가. 조정이 일어났다는 답이 그 둘을 함께 요구한다. 까닭의 판정이 두 시점의 두 총액을 받는데
환산된 총계를 받으면 환율의 움직임이 부채의 소멸이나 자기자본의 흡수로 읽히므로, 경로가 액수를 통화별로 가르는 것이
함께 서야 한다.

**이 정의가 배제하는 사례:**
2007-08년 손실의 대차대조표 배분(Greenlaw · Hatzius · Kashyap · Shin 2008 · E-136 §2-1). 원편이
2008년 초의 미상환 주택담보 잔액에서 결국 날 신용 손실을 추정하고 그것이 어디에 얼마나 앉을지를
기관의 유형에 배분한 자리인데, 그 배분이 공표 수치가 아니라 저자들의 외삽과 가정으로 메워졌다. 그
추정을 경로로 두면 이 판정이 참을 내지만 공표 수치가 그 까닭을 가른 것이 아니다.

**기각한 대체 정의:**
자산 감소의 까닭을 읽지 않고 두 총액의 변화만으로 판정하는 안. 자산 총액이 줄었다는 것과 조정이
일어났다는 것이 다르며, 상환으로 부채가 소멸하면 자산도 함께 주는데 그것은 의무의 이행이고
조정이 아니다. 까닭을 읽지 않으면 그 둘이 같은 답을 받는다.

**값을 담지 않는다.**
-/
-- DD:CF-1264
def RepaymentChannel.answersReduction {Entity : Type}
    (C : RepaymentChannel Entity) (n : Entity) : Bool :=
  C.coversEntity n && C.resolvesTotals n && C.resolvesReductionCause n
    && C.resolvesCurrencySplit n

/--
상환 실패를 답할 수 있는가.

**대응 비형식 개념:** 이 경로가 지급 의무가 선 액수를 그 구간에 다 내주었는지를 낼 수 있는가.
회계층의 판정이 의무액과 지급액을 받으며, 두 액수가 통화를 가로지르면 한 통화의 초과 지급이 다른
통화의 미지급을 덮으므로 경로가 액수를 통화별로 가르는 것이 함께 서야 한다.

**이 정의가 배제하는 사례:**
2008년 9월 리먼브러더스의 파산 신청. 도산 절차의 등재가 상환 실패의 사실을 날짜와 함께 들지만
의무액과 지급액을 들지 않으므로, 이 판정이 그 등재만으로는 참을 내지 못한다. 실패했다는 사실이
공표되는 것과 그 두 액수가 공표되는 것이 다르다.

**기각한 대체 정의:**
지급능력 판정을 부르는 안. 두 판정이 읽는 칸이 다르고 서로를 함의하지 않으며 한쪽만 서는 경로가
양쪽에 다 있다. 부르면 실패를 가렸으나 지급능력 조건이 판정 불가인 경로가 답하지 못함으로 접히고,
그 접힘이 구조 자신이 인출 충족에서 기각한 과잉 요구와 같은 형이 된다. 두 총액의 칸을 함께 요구하는
안도 같은 사유로 기각했으며, 그 기각은 인출 충족의 판정에서 이미 섰다.

**값을 담지 않는다.**
-/
-- DD:CF-1353
def RepaymentChannel.answersRepaymentFailure {Entity : Type}
    (C : RepaymentChannel Entity) (n : Entity) : Bool :=
  C.coversEntity n && C.resolvesRepaymentFailure n && C.resolvesCurrencySplit n

/--
경로가 액수를 통화별로 가르지 못하면 어느 판정에서도 답을 내지 못한다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 액수를 통화별로 가르지 못하는 경로가 지급능력이나
인출 충족이나 자산 감소나 상환 실패를 답하는 것이 관측되어야 한다. 그러면 그 답이 통화를 가로지른
합을 받은 것이므로, 회계층이 통화 간 환산을 금지한 것이 그 판정 안에서 깨진다.

**가정과 그 배제 사례(T-4·T-5):** 가정이 하나이고 진술에 명시한다. 경로가 그 주체에 대해 액수를
통화별로 가르지 못한다는 것이다. 그 가정이 배제하는 자리는 액수를 통화별로 가르는 경로이며, 거기서는
다른 칸에 따라 판정이 참을 낼 수 있다.

**T-3 분류:** 기여다. 통화 분해의 칸이 이 경로의 판정 모두에 필요하다는 것을 구조 안의 명제로 드는
유일한 자리이며, 회계층이 판정마다 같은 통화의 액수를 받는 것이 관측의 자리에서 결손으로 되돌아오는
꼴이 경로마다 따로 재지 않아도 이 진술에서 선다. 정의를 펼치면 닫히는 증명이어도 그 몫이 있다.
-/
-- DD:CF-4969
theorem RepaymentChannel.answers_none_of_no_currency_split {Entity : Type}
    (C : RepaymentChannel Entity) (n : Entity) (h : C.resolvesCurrencySplit n = false) :
    C.answersSolvency n = false ∧ C.answersWithdrawalCoverage n = false ∧
    C.answersReduction n = false ∧ C.answersRepaymentFailure n = false := by
  -- 판정마다 통화 분해의 칸을 연쇄의 끝에 두었으므로, 정의를 펼쳐 그 칸을 가정으로 거짓으로 바꾸면
  -- 연쇄가 `b && false` 의 꼴이 되어 그 보조정리가 닫는다. `simp only` 로 정의만 펼치고 전면 `simp` 를
  -- 쓰지 않는다(C-9). 닫는 자리를 `simp` 에 맡기면 명제의 같음을 다시 쓰는 보조정리가 `propext` 를
  -- 끌어와 관측층의 기준선을 넘는 것이 실측됐으므로, 고쳐 쓰기와 그 보조정리로 닫는다.
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    · simp only [RepaymentChannel.answersSolvency,
        RepaymentChannel.answersWithdrawalCoverage, RepaymentChannel.answersReduction,
        RepaymentChannel.answersRepaymentFailure]
      rw [h]
      exact Bool.and_false _

/--
재무제표 경로.

**대응 비형식 개념:** 공표 재무제표에서 읽는 경로. 자산 총액과 부채 총액을 들고 공시 대상인
주체를 인자로 받으며, 두 시점의 두 총액이 서므로 자산이 줄어든 까닭을 회계층의 판정으로 가른다.

**이 정의가 배제하는 사례:**
화환신용장의 유효기일(UCP 600 제7조 (b)). 개설 시점에 의무가 서고 유효기일이 명시되나 실제
결제가 서류 제시에 달려 있으므로, 재무제표가 그 금액을 기재해도 그것이 어느 구간에 빠져나갈지는
그 공시에 서지 않는다. 그래서 이 경로의 인출액 칸이 거짓이다.

**기각한 대체 정의:**
모든 칸을 참으로 두는 안. 공표 재무제표의 액수는 표시 통화로 환산된 합이어서 통화별로 갈리지
않으므로 통화 분해의 칸이 거짓이다. 재무제표의 현금성자산은 단기이고 가치 변동 위험이 미미한 투자로
국채와 기업어음과 자산유동화기업어음과 레포와 머니펀드를 품는 회계 정의를 따르는데(E-09 §3-4),
고유동성자산이 금융기관과 그 계열의 채무를 전 범주에서 빼므로(E-49 §2-2) 그 첫째 등급과 달라
현금성의 칸이 거짓이다. 공시가 구간 중의 유출을 들지 않고 기말 잔액만 들어 인출액의 칸이 거짓이고,
상환의 결과를 기재하면서 의무액과 지급액을 따로 들지 않아 상환 실패의 칸이 거짓이다. 자산이 줄어든
까닭의 칸만 참이며, 회계층의 판정이 두 시점의 두 총액으로 부채가 소멸하며 줄어든 감소와 자기자본이
흡수한 감소를 가르기 때문이다.

**값을 담지 않는다.**
-/
-- DD:CF-1264
def financialStatementRepaymentChannel {Entity : Type} (discloses : Entity → Bool) :
    RepaymentChannel Entity where
  coversEntity := discloses
  resolvesTotals := fun _ => true
  resolvesCurrencySplit := fun _ => false
  resolvesCashLike := fun _ => false
  resolvesWithdrawal := fun _ => false
  resolvesReductionCause := fun _ => true
  resolvesRepaymentFailure := fun _ => false

/--
재무제표 경로는 네 판정 어느 것에서도 답을 내지 못한다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 공표 재무제표가 그 주체의 액수를 통화별로
가르는 것. 그것이 관측되면 통화 분해의 칸이 참으로 바뀌어, 두 총액과 자산이 줄어든 까닭을 이미
가르는 이 경로가 지급능력과 자산 감소를 답하므로 이 명제가 깨진다. 통화 분해가 서지 않는 한 당장
내줄 수 있는 것의 액수나 그 구간의 유출이나 의무액과 지급액이 공시되어도 판정이 거짓으로 남는다.

**가정과 그 배제 사례(T-4·T-5):** 그 주체가 공시 대상이라는 가정을 진술에 명시한다. 공시
대상이 아닌 주체에서는 대상 포괄의 칸이 거짓이어서 네 판정이 다른 까닭으로 거짓을 내므로, 이
명세가 재려는 것이 그 자리에서 흐려진다. 가정은 그 자리를 배제한다.

**이 정리가 소스 없음을 구조로 남긴다.** 두 총액과 자산이 줄어든 까닭이 읽히는데도 지급능력과 자산
감소를 답하지 못하는 것이 이 진술의 요지이며, 회계층의 판정이 같은 통화의 액수를 받기 때문이다.
L-12 가 환산을 금지한 것이 관측의 자리에서 결손으로 되돌아오고, 통화 분해의 칸이 거짓이면 판정마다
답을 내지 못한다는 같은 파일의 정리가 그 결손을 경로마다 따로 재지 않고 든다.

**갈래마다 막히는 칸이 다르다.** 지급능력과 자산 감소는 통화 분해의 칸에서만 막히고, 인출 충족은
그 칸에 더해 현금성과 인출액의 칸에서 막힌다. 상환 실패는 그 칸에 더해 공시가 상환의 결과를
기재하면서 의무액과 지급액을 따로 들지 않는 데서 막힌다. 재무제표가 이자비용과 차입금 상환액을
드나 그것이 의무액과 지급액으로 갈리지 않는다.
-/
-- DD:CF-1356
theorem financialStatementRepaymentChannel_answers_none {Entity : Type}
    (discloses : Entity → Bool) (n : Entity) (hn : discloses n = true) :
    (financialStatementRepaymentChannel discloses).answersSolvency n = false ∧
    (financialStatementRepaymentChannel discloses).answersWithdrawalCoverage n = false ∧
    (financialStatementRepaymentChannel discloses).answersReduction n = false ∧
    (financialStatementRepaymentChannel discloses).answersRepaymentFailure n = false := by
  -- 네 판정이 전부 칸의 `&&` 연쇄이므로, 경로의 칸 값을 그 자리에 넣고 대상 포괄의 칸을
  -- 가정으로 참으로 바꾼 뒤 `Bool` 의 계산으로 닫는다. 전면 `simp` 를 쓰지 않고 보조정리를
  -- 명시 고정한다(C-9). 네 갈래가 같은 꼴이므로 한 전술 블록을 넷에 함께 건다. 갈래가 셋에서
  -- 넷으로 늘었으므로 `refine` 의 구멍과 고정 목록이 하나씩 늘었다.
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    · simp only [RepaymentChannel.answersSolvency,
        RepaymentChannel.answersWithdrawalCoverage, RepaymentChannel.answersReduction,
        RepaymentChannel.answersRepaymentFailure, financialStatementRepaymentChannel]
      rw [hn]
      rfl

/--
`CQ-fin-9` 의 조립.

**대응 비형식 개념:** 상환 경로가 가르는 칸과 회계층의 세 판정 결과를 받아 그 주체의 상환 결과를
낸다. 경로가 상환 실패를 답하지 못하면 전량이 소스 없음으로 접히고, 답하면 실패 여부에 따라 지급능력
칸과 조정 칸 가운데 하나를 채운다.

**이 정의가 배제하는 사례:**
인출을 채권자 측 제약의 조임으로 다시 읽는 자리. 도매조달 은행의 런에서 인출을 수행한 쪽이 개인이
아니라 기관투자자였고 그 투자자가 내부 위험관리 규칙이나 규제 규칙에서 오는 제약을 지므로, 빌린 쪽의
상환 결과가 빌린 쪽의 성질만으로 서지 않는다. 이 조립은 한 주체의 두 시점을 받으며 그 주체에게 빌려
준 쪽의 제약을 받지 않는다.
조달처: E-50 §6 「인출을 수행한 쪽이 개인이 아니라 기관투자자였다」

**기각한 대체 정의:**
회계층의 판정을 직접 부르는 안. 그 판정이 회계층에 살고 그 층이 금액의 수 체계를 정하므로 관측층의
선언에 수 타입이 들어온다. L-14 가 그 자리를 막으며, 담보부 차입의 경로가 조립이 구조의 판정을
함수로 받는다는 관례를 이미 세웠다. 상환 실패와 지급능력과 조정을 한 판정으로 묶어 묻는 안도
기각했다. 답 타입의 세 생성자 가운데 앞의 둘이 저마다 칸을 하나씩 받으므로 실패 여부를 먼저 가린
뒤에야 어느 칸을 채울지가 정해지며, 묶으면 그 둘 가운데 하나만 서는 경로에서 답이 서지 않는다. 실패한
주체의 지급능력 칸을 언제나 반사실 미평가로 접는 안도 기각했다. 판정 불가 까닭의 세분이어서 그 항의
고정이 허락하는 개변에 드나, 두 총액이 런의 손상을 싣지 않은 구간에서 재어지는 지급능력의 값까지 잃어
실패한 주체의 답이 전부 판정 불가가 된다.

**보조 논증 판정:** 주장은 이 조립이 받은 지급능력 판정이 실패의 두 갈래를 가르는 지급능력 조건을
잰다는 것이며, 그 자리는 롤오버 게임을 다룬 편의 분해와 회계층의 지급능력 판정을 이 항의 지급능력 칸으로
잇는 이음이다. 이 주장이 거짓이려면 실패한 구간의 두 총액이 런의 손상을 실었거나 위험자산의 실현 가치와
달라, 런이 없던 세계에서 지급능력 조건을 지켰을 주체가 그 총액으로는 그 조건을 잃은 실패로 답되거나 그
반대가 되는 배치가 관측되어야 한다. 이 판정을 원장의 `CF-5166` 이 받는다. 회계층 사건 사상의 같은 이음을
`CF-5111` 이 같은 꼴로 판정했다.
- 인자 1 · 공표 실측 · 그 구간의 자산 총액과 부채 총액의 기재값. 바젤위원회의 바젤 프레임워크가 공표
  재무제표의 총자산을 레버리지 비율의 노출 측정치와 맞대는 표를 모든 은행에 분기마다 공시하게 하고
  (E-56 §10-1), 규제 연결 범위의 대차대조표를 장부금액으로 반기마다 공시하게 한다(E-56 §12-4)
- 인자 2 · 측정 불가 · 측정 소스 없음(`noMeasurementSource`). 그 자산 총액이 그 편의 지급능력 조건이 쓰는
  위험자산의 실현 수익을 드는지. 그 편이 지급능력 조건을 위험자산의 수익률이 실현되는 시점의 부등식으로
  두어 그 조건이 원장 항목만으로 서지 않고(E-17 §2-1), 그 편을 읽은 기록이 그 수익률의 미관측을 측정
  소스가 없는 막힘으로 둔다(E-17 §3-2)
- 인자 3 · 측정 불가 · 반사실 미평가(`counterfactualUnevaluated`). 그 두 총액이 런의 손상을 싣지 않은
  값인지. 그 편이 비유동성 성분을 런이 없었다면 생존했을 은행이 런으로 실패할 확률로 정의하고
  (E-17 §2-3), 지급능력 문턱 바로 위의 은행이 대차대조표 훼손만으로 실패한다고 적으며(E-17 §2-5), 런이
  없던 세계의 값은 실현되지 않아 사후에도 풀리지 않는다(E-17 §3-2)
- 결합 · 측정 불가
- 우회 · 특징짓기 · 인자 2 · 주장을 그 자산 총액이 위험자산의 실현 가치를 드는 구간으로 좁힌다
- 우회 · 특징짓기 · 인자 3 · 주장을 두 총액이 런의 손상을 싣지 않은 구간으로 좁히고, 그 손상이 실린
  구간에서는 그 편의 비유동성 성분이 지급능력을 잃은 실패로 답될 수 있다고 적는다
- 우회 뒤의 결합 · 공표 실측

**값을 담지 않는다.** 회계층의 세 판정을 주체와 두 시점을 받는 사상으로 받고 수 타입을 언급하지
않는다.
-/
-- DD:CF-2008
def repaymentAndAdjustmentFrom {Time Entity : Type}
    (ch : RepaymentChannel Entity)
    (failed : Entity → Time → Time → Bool)
    (solvent : Entity → Time → Time → Bool)
    (reduced : Entity → Time → Time → Bool) :
    CQ.RepaymentAndAdjustment Time Entity where
  answer := fun n t₁ t₂ =>
    if ch.answersRepaymentFailure n then
      (if failed n t₁ t₂ then
        (if ch.answersSolvency n then
          .failure (if solvent n t₁ t₂ then .holds else .fails)
         else .failure (.undetermined .noMeasurementSource))
       else
        (if ch.answersReduction n then
          .noFailure (if reduced n t₁ t₂ then .holds else .fails)
         else .noFailure (.undetermined .noMeasurementSource)))
    else .undetermined .noMeasurementSource

/--
경로가 상환 실패를 답하지 못하면 답이 전량 소스 없음으로 접힌다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 경로가 상환 실패 판정의 입력을 내지 못하는데
답이 실패 여부를 드는 생성자를 내는 것이 관측되어야 한다. 그러면 그 답이 경로가 내지 않은 입력을
쓴 것이므로 이 조립이 경로를 읽지 않는다.

**가정과 그 배제 사례(T-4·T-5):** 경로가 그 주체에 대해 상환 실패를 답하지 못한다는 것을 가정으로
진술에 명시한다. 그 가정을 떼면 실패 여부가 가려져 답이 접히지 않으므로 거짓이다. 재무제표 경로가
네 판정 전부에서 거짓을 낸다는 정리가 같은 파일에 서 있어 그 가정이 실제로 서는 자리가 실재한다.
-/
-- DD:CF-2010
theorem repaymentAndAdjustmentFrom_undetermined_of_no_failure_source
    {Time Entity : Type} (ch : RepaymentChannel Entity)
    (failed solvent reduced : Entity → Time → Time → Bool)
    (n : Entity) (t₁ t₂ : Time) (h : ch.answersRepaymentFailure n = false) :
    (repaymentAndAdjustmentFrom ch failed solvent reduced).answer n t₁ t₂
      = .undetermined .noMeasurementSource := by
  -- 조립의 첫 분기를 가정으로 닫는다. `simp only` 로 조립의 정의만 펼치고 전면 `simp` 를
  -- 쓰지 않는다. 같은 형이 화폐 위계 경로의 조립에 서 있다.
  simp only [repaymentAndAdjustmentFrom]
  rw [h]
  rfl

/--
실패한 쪽에서 경로가 지급능력을 답하지 못하면 그 칸이 접힌다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 경로가 상환 실패를 답하고 실패가 섰는데 지급능력
판정의 입력을 내지 못하면서 그 칸이 성립이나 불성립을 드는 것이 관측되어야 한다. 그러면 그 칸이
경로가 내지 않은 입력을 쓴 것이다.

**가정과 그 배제 사례(T-4·T-5):** 가정이 셋이고 전부 진술에 명시한다. 경로가 상환 실패를 답한다는
것과 그 구간에 실패가 섰다는 것과 경로가 지급능력을 답하지 못한다는 것이다. 셋째 가정이 배제하는
자리는 두 총액을 통화별로 가르는 경로이며 거기서 그 칸이 값을 받는다. **앞 항의 조립이 정리 둘을
가진 것과 수가 다른 까닭은 답 타입의 칸이 둘이어서 접힘의 자리가 하나 더 있다는 것이다.**
-/
-- DD:CF-2010
theorem repaymentAndAdjustmentFrom_failure_undetermined_of_no_solvency_source
    {Time Entity : Type} (ch : RepaymentChannel Entity)
    (failed solvent reduced : Entity → Time → Time → Bool)
    (n : Entity) (t₁ t₂ : Time)
    (hFail : ch.answersRepaymentFailure n = true)
    (hFailed : failed n t₁ t₂ = true)
    (hSolv : ch.answersSolvency n = false) :
    (repaymentAndAdjustmentFrom ch failed solvent reduced).answer n t₁ t₂
      = .failure (.undetermined .noMeasurementSource) := by
  -- 세 분기를 세 가정으로 차례로 닫는다. `simp only` 로 조립의 정의만 펼친다.
  simp only [repaymentAndAdjustmentFrom]
  rw [hFail, hFailed, hSolv]
  rfl

/--
실패하지 않은 쪽에서 경로가 자산 감소를 답하지 못하면 그 칸이 접힌다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 경로가 상환 실패를 답하고 실패가 서지 않았는데
자산 감소 판정의 입력을 내지 못하면서 그 칸이 성립이나 불성립을 드는 것이 관측되어야 한다.

**가정과 그 배제 사례(T-4·T-5):** 가정이 셋이고 전부 진술에 명시한다. 경로가 상환 실패를 답한다는
것과 그 구간에 실패가 서지 않았다는 것과 경로가 자산 감소를 답하지 못한다는 것이다. 셋째 가정이
배제하는 자리는 두 총액과 자산이 줄어든 까닭을 가르고 액수를 통화별로 가르는 경로이며, 그 축이 이
회차에 회계층에 섰으므로 그 칸이 값을 받는 길이 열렸다. **그 축이 서지 않았던 동안은 이 칸이 구조적으로 접혔고 그것이 이 CQ 의
조정 칸을 정의 공백에 둔 사유였다.**
-/
-- DD:CF-2010
theorem repaymentAndAdjustmentFrom_noFailure_undetermined_of_no_reduction_source
    {Time Entity : Type} (ch : RepaymentChannel Entity)
    (failed solvent reduced : Entity → Time → Time → Bool)
    (n : Entity) (t₁ t₂ : Time)
    (hFail : ch.answersRepaymentFailure n = true)
    (hNotFailed : failed n t₁ t₂ = false)
    (hRed : ch.answersReduction n = false) :
    (repaymentAndAdjustmentFrom ch failed solvent reduced).answer n t₁ t₂
      = .noFailure (.undetermined .noMeasurementSource) := by
  -- 앞 정리와 같은 꼴이며 둘째 분기의 방향만 바뀐다.
  simp only [repaymentAndAdjustmentFrom]
  rw [hFail, hNotFailed, hRed]
  rfl

/--
실패하지 않은 구간에서는 답이 지급능력 판정의 사상에 매이지 않는다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 그 구간에 상환 실패가 서지 않았는데 지급능력
판정의 사상만 다른 두 입력이 서로 다른 답을 내는 것이 관측되어야 한다. 그러면 실패하지 않은 쪽의
답이 지급능력을 읽는 것이고, 요구가 없던 구간의 지급능력을 재는 수단이 그 답에 필요해진다.

**가정과 그 배제 사례(T-4·T-5):** 가정이 하나이고 진술에 명시한다. 그 구간에 상환 실패가 서지
않았다는 것이다. 그 가정이 배제하는 자리는 실패한 구간이며, 거기서는 경로가 지급능력을 답하면 그
칸이 지급능력의 사상을 읽는다. 경로가 상환 실패를 답하는지는 가정하지 않으므로, 답하지 못해
전량 소스 없음으로 접히는 자리도 이 진술이 함께 덮는다.

**T-3 분류:** 기여다. 상환의 결과를 묻는 항의 답이 실패하지 않은 쪽에서 지급능력을 읽지 않는다는
것을 구조 안의 명제로 드는 유일한 자리이며, 요구가 있었는데 맞춘 구간과 요구가 없던 구간을 그 답이
가르지 않아도 된다는 것이 이 진술에서 선다. 전개로 닫히는 증명이어도 그 몫이 있다.
-/
-- DD:CF-4892
theorem repaymentAndAdjustmentFrom_answer_eq_of_not_failed
    {Time Entity : Type} (ch : RepaymentChannel Entity)
    (failed solvent solvent' reduced : Entity → Time → Time → Bool)
    (n : Entity) (t₁ t₂ : Time)
    (hNotFailed : failed n t₁ t₂ = false) :
    (repaymentAndAdjustmentFrom ch failed solvent reduced).answer n t₁ t₂
      = (repaymentAndAdjustmentFrom ch failed solvent' reduced).answer n t₁ t₂ := by
  -- 조립의 정의를 펼치고 실패의 가정으로 고쳐 쓰면 두 변의 지급능력 분기가 죽은 분기가 되어 남은
  -- 항이 같다. 접힘 정리들과 같은 꼴이며 전면 `simp` 를 쓰지 않는다.
  simp only [repaymentAndAdjustmentFrom]
  rw [hNotFailed]
  rfl

end CrisisFramework.Observation
