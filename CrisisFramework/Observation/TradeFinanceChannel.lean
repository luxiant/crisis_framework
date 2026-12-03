/-
관측층 — 교역 금융의 공시 경로

규율: L-14(관측층은 값을 담지 않고 사상의 명세만 담는다), L-10(관측층은 수를 쓰지 않는다),
      A-3(witness 의무), A-8(논리 결합마다 홀로 값을 가르는 자리의 증거),
      D-1·D-2(docstring 3항목).

**명세를 소스로 색인하지 않고 소스와 축의 짝으로 색인한다.** 한 소스 안에서 축마다 관측 가능성이
갈리기 때문이다. SWIFT MT 700 은 통화와 금액과 시점을 필수 칸으로 담으면서 품목을 선택이고 자유
서술인 칸으로 담는다.

색인이 둘이다. 청구권과 교역을 잇는 **대응의 입도**가 하나이고, CQ 의 축 가운데 **무엇을 가르는가**가
다른 하나다. 둘은 독립이며 입도는 천장이고 해상도는 그 아래에서 그 경로가 실제로 하는 일이다. 신용장은
대응이 거래 단위인데도 품목을 가르지 못한다.

금액과 시점과 영역의 타입은 전부 매개변수로 받는다. 금액의 수 체계는 회계층이 정한다.

원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.
-/
import CrisisFramework.Definition.TradeFinance
import CrisisFramework.Observation.CompetencyQuestion

open CrisisFramework.Definition

namespace CrisisFramework.Observation

/--
청구권과 교역을 잇는 대응의 입도.

**대응 비형식 개념:** 밖의 관측자가 「이 청구권이 이 교역을 금융했다」를 무엇으로 세우는가. 신용장은
발행된 그 거래의 대금에만 쓰여 비대체적이므로 대응이 거래 하나에 붙는다(Ahn · Sarmiento 2019). 신용장에는
비례 수수료와 함께 고정 수수료가 붙어 큰 선적이 신용장을 쓰므로, 대응이 거래 단위로 관측되는 칸이 교역의
무작위 표본이 아니다(E-39 §2-3 · E-39 §3-3). 그 밖의 대출은 돈이 대체 가능해서 차입자 식별자로만
붙는다(Casas · Meleshchuk · Timmer 2022). 나라 전체의 대외차입 통화 구성만 있는 자리에서는 교역과의
대응이 아예 없다(Bénétrix 외 2019).

**이 정의가 배제하는 사례:**
콜롬비아에서 세관의 신용장 거래 자료와 신용등록부를 은행명과 수입자 번호로 이은 병합
(Ahn · Sarmiento 2019). 거래 쪽은 거래 단위이고 대출 쪽은 차입자 단위라 입도가 둘인데, 이 열거는
경로마다 하나만 든다. 그런 병합은 경로 하나가 아니므로 이 명세가 담지 않는다.

**기각한 대체 정의:**
입도를 축의 해상도로 대신하는 안. 신용장은 대응이 거래 단위인데도 품목을 가르지 못하므로(MT 700 의
45A 가 선택이고 자유 서술이다) 둘이 독립이다.
입도에 「대응 없음」 칸을 더하는 안. 대응이 아예 없는 경로는 그 교역을 보지 않는 것과 같고, 그것은
`covers` 가 이미 가른다.
-/
-- DD:CF-694
inductive FinanceLinkage where
  /-- 거래 단위. 청구권 하나가 선적 하나에 붙는다. 비대체성이 조건이다. -/
  | transaction
  /-- 차입자 단위. 차입자 식별자로만 붙으며 선적으로 내려가지 않는다. -/
  | borrower
  /-- 나라 총계. 교역과의 대응이 서지 않는다. -/
  | aggregate
  deriving DecidableEq, Repr

/--
교역 금융의 공시 경로.

**대응 비형식 개념:** 밖의 관측자가 교역을 금융한 청구권을 보는 자리. 경로는 어느 교역을 보는지와,
청구권을 교역에 무엇으로 잇는지와, CQ-fin-2 의 축 가운데 무엇을 따로 가르는지를 선언한다. 교역을 보는
칸은 그 교역을 금융한 청구권 **전부**를 보는가를 묻는다(`CF-5164`). 그 항의 답이 한 거래에 붙은 금융
청구권을 모두 세므로(E-24 §3-2), 일부 청구권만 보는 경로는 그 칸이 거짓이다. 알려진 경로가 드는 칸은
다음과 같다.

| 경로 | 대응의 입도 | 통화 | 품목 | 나라 쌍 |
|---|---|---|---|---|
| SWIFT MT 700 | 거래 | ISO 4217 전부. 32B 가 필수다 | 아니오. 45A 가 선택이고 자유 서술이다 | 아니오. 당사자가 이름과 주소의 자유 텍스트다 |
| 콜롬비아 세관 신고 | 거래 | **확인되지 않았다.** 품목과 상대국과 결제 방식은 든다 | 10자리 품목 코드 | 수출국 |
| 튀르키예 세관 신고 | 거래 | 송장 통화. 22번 칸이 든다. 28번 칸의 결제 방식이 신용장일 때 신용장에서 생긴 청구권의 통화와 같다. 그 신고가 보는 것은 신용장에서 생긴 청구권뿐이어서 그 교역을 금융한 청구권 전부를 보지 않는다 | 12자리 품목 코드 | 목적국과 발송국 |
| 콜롬비아 신용등록부 | 차입자 | 외화와 자국통화 둘 | 아니오 | 아니오 |
| 국제투자대조표 | 나라 총계 | SDR 다섯과 자국통화와 기타 묶음 | 아니오 | 아니오 |

**이 정의가 배제하는 사례:**
국제투자대조표의 통화 구성은 당국이 보고한 실측과 합성 가중치로 메운 값이 한 계열에 이어 붙은
것이고, 신흥국의 자국통화 발행 비중이 과소추정된다(Bénétrix 외 2019). 이 구조는 경로가 축을
가르는지만 선언하므로 **가른 값이 실측인지 추정인지를 담지 못한다.**

**기각한 대체 정의:**
경로를 소스로만 색인하는 안. 한 소스 안에서 축마다 관측 가능성이 갈리므로 소스 하나에 참과 거짓을
하나만 붙이면 그 갈림이 사라진다.
입도를 빼고 해상도만 두는 안. 차입자 단위 경로가 통화를 가르더라도 그 금액을 특정 교역에 귀속시킬 수
없는데, 해상도만으로는 그 사실이 서지 않는다.
경로마다 값을 담는 안. 관측층은 값을 담지 않는다(L-14).
-/
-- DD:CF-694
structure TradeFinanceChannel (Country Commodity Currency : Type) where
  /-- 보내는 나라와 받는 나라와 품목의 교역을 금융한 청구권 전부를 이 경로가 보는가. 일부 청구권만
      보는 경로는 이 칸이 거짓이다. -/
  covers : Country → Country → Commodity → Bool
  /-- 이 경로가 청구권을 교역에 잇는 입도. -/
  linkage : FinanceLinkage
  /-- 이 경로가 그 표시 통화를 따로 가르는가. -/
  resolvesCurrency : Currency → Bool
  /-- 이 경로가 품목을 가르는가. -/
  resolvesCommodity : Bool
  /-- 이 경로가 보내는 나라와 받는 나라의 쌍을 가르는가. -/
  resolvesCountryPair : Bool

/--
아무 교역도 보지 않는 경로. witness 이며 소스 없음의 기본값이다(A-3, L-14).

**대응 비형식 개념:** 교역을 금융한 청구권을 공시하는 자리가 없는 교역. 대부분의 나라 쌍이 그렇다.

**이 정의가 배제하는 사례:**
신용장으로 치러진 교역에는 SWIFT 메시지가 통화와 금액을 필수 칸으로 담는다. 그 교역에 이 기본값을
쓰면 있는 소스를 없다고 적게 된다.

**기각한 대체 정의:**
입도를 `transaction` 으로 두고 `covers` 만 거짓으로 두는 안. 보지 않는 경로의 입도를 가장 고운 칸으로
적으면 그 값이 거짓말을 한다.
-/
-- DD:CF-694
def TradeFinanceChannel.noSource {Country Commodity Currency : Type} :
    TradeFinanceChannel Country Commodity Currency where
  covers := fun _ _ _ => false
  linkage := .aggregate
  resolvesCurrency := fun _ => false
  resolvesCommodity := false
  resolvesCountryPair := false

/--
이 경로가 그 자리에서 답을 낼 수 있는가.

**대응 비형식 개념:** CQ-fin-2 는 나라 쌍과 품목과 통화와 시점을 모두 받아 금액 하나를 낸다. 그러므로
경로가 그 축을 **전부** 가르고 대응이 거래 단위로 서야 답이 선다. 하나라도 비면 그 경로가 내는 수는
묻지 않은 자리를 함께 더한 값이므로 답이 아니다.

**이 정의가 배제하는 사례:**
콜롬비아 신용등록부는 대출마다 통화를 가르고 차입자를 이름으로 든다. 그러나 대응이 차입자 단위라
그 기업이 여러 나라로 보낸 선적 가운데 어느 몫이 그 대출에 걸리는지가 서지 않는다. 통화를 가르는데도
답이 서지 않는 경로이며, 이 판정은 그 경우를 거짓으로 보낸다.

**기각한 대체 정의:**
가르는 축만 값으로 내고 나머지를 합산으로 메우는 안. 묻지 않은 자리를 더한 값을 답으로 적게 된다.
입도를 묻지 않고 해상도만 보는 안. 위 배제 사례가 통과해 버린다.
-/
-- DD:CF-694
def TradeFinanceChannel.answers {Country Commodity Currency : Type}
    (ch : TradeFinanceChannel Country Commodity Currency)
    (x y : Country) (k : Commodity) (c : Currency) : Bool :=
  ch.covers x y k && (ch.linkage == FinanceLinkage.transaction)
    && ch.resolvesCountryPair && ch.resolvesCommodity && ch.resolvesCurrency c

/--
공시 경로의 판독으로 교역 금융의 통화별 금액을 낸다.

**대응 비형식 개념:** 경로가 그 자리에서 답을 낼 수 있으면 금액을 내고, 그렇지 않으면 판정 불가로
접는다. 경로가 그 교역을 금융한 청구권 전부를 보되 대응이 거래 단위가 아니면 귀속이 유일하지 않음을
낸다. 대응이 차입자 단위이거나 나라 총계인 경로에서는 돈이 대체 가능해 어느 대출이 어느 선적을
금융했는지가 끊기므로(E-40 §2-3 · E-40 §3-1), 자료가 있어도 그 값이 하나로 정해지지 않고 조달로 풀리지
않는다. 그래서 그 경로가 축을 가르지 못해도 그 까닭을 낸다. 그 밖에서 답이 서지 않는 자리는 측정 소스
없음으로 접는다(`CF-5165`). 금액을 읽는 함수는 매개변수로 받으며 관측층이 그 값을 담지 않는다(L-14).

결정을 돕는 대응은 다음과 같다. 각 대응은 그 문헌의 표본이나 모형에서 선 방향이며, 이 조립이 보는
교역에서 같은 대응이 서는지를 이 프레임워크가 주장하지 않는다. 저자들은 교역을 대부분 수출자가
금융한다는 것을 추정 결과가 아니라 전제로 써서 금융 경로를 수출국의 대외차입 통화 구성에 걸고 표시
통화 경로를 수입국에 걸며, 그래서 두 경로가 서로 다른 나라에 붙는다(Ma · Schmidt-Eisenlohr 2023,
E-31 §8-4). 수입 쪽에서는 콜롬비아 기업 가운데 외화부채의 재평가에 더 노출된 기업이 수입을 줄이되
수출은 줄이지 않았다(Casas · Meleshchuk · Timmer 2022, E-40 §2-6).

**이 정의가 배제하는 사례:**
튀르키예의 세관 신고로 그 교역의 금융 통화를 읽는 자리. 그 신고가 22번 칸에 송장의 통화를 담고 28번 칸에
결제 방식을 담아 신용장에서 생긴 청구권의 통화가 품목과 상대국과 함께 서나, 그 신고의 칸이 그 교역을
금융한 대출을 들지 않으므로 그 경로는 그 교역을 금융한 청구권 전부를 보지 않는다. 그래서 그 경로에서
답이 서지 않고 측정 소스 없음으로 접히며, 그 까닭이 남은 청구권을 내는 자리가 없다는 것이어서 그 까닭의
뜻과 맞는다.
조달처: E-74 §1 「결제 방식과 송장 통화와 품목과 나라 쌍과 시점이 한 신고서에 칸으로 선다」

**신용장 칸의 다리는 경로 선언이 든다.** 신용장 칸에서는 신용장에서 생긴 청구권의 통화가 송장 통화와
같으므로(UCP 600 제18조 a) 세관 경로가 송장 통화와 결제 방식을 담으면 그 청구권의 통화가 품목과 상대국과
함께 선다(E-74 §2-1 · E-74 §2-2). 이 조립은 경로가 든 칸만 보고 그 다리를 스스로 놓지 않는다. 그 다리가
닿는 것은 신용장에서 생긴 청구권까지이고(E-74 §1), 이 조립이 채우는 답은 한 거래에 붙은 금융 청구권을
모두 센다(E-24 §3-2). 유럽연합의 단일 행정 문서는 송장의 통화를 담되 결제 방식의 칸을 연합 차원에서 두지
않아 그 다리가 놓이지 않는다(E-75 §2-2).

신용장 발행 메시지가 신용장 금액에 더해 보장하는 추가 금액. 미국의 감독 보고가 상업 신용장을 미결제이자
미사용인 금액과 그 액면으로 받으므로 신용장 경로의 판독이 내는 수가 액면이고, 허용 편차는 제시가
일치하는가를 재는 부등식이 받으며 추가 금액은 그 수에서 빠진다.
조달처: E-77 §2-4 「감독 보고가 신용장의 금액을 액면 하나로 받는다」

**기각한 대체 정의:**
여러 경로를 받아 합치는 안. 경로마다 칸이 달라 합치는 규칙이 판정을 요구한다. 결제 방식의 조립에서
같은 이유로 미뤘고 여기서도 미룬다.
통화 일치를 조립 안에 박아 세관 경로의 송장 통화를 청구권 통화로 읽는 안. 그러면 확인되지 않은 칸을
있는 것으로 적게 된다. 대응이 거래 단위가 아닌 경로에서 답이 서지 않는 자리를 측정 소스 없음으로 접는
안도 기각했다. 자료가 있어도 값이 하나로 정해지지 않는 자리를 조달로 풀리는 자리로 적게 된다.
-/
-- DD:CF-5165
def tradeFinanceAmountFrom {Time Country Commodity Currency Amount : Type}
    (ch : TradeFinanceChannel Country Commodity Currency)
    (amount : Country → Country → Commodity → Currency → Time → Amount) :
    Country → Country → Commodity → Currency → Time → ObservedValue Amount :=
  fun x y k c t =>
    if ch.answers x y k c then .value (amount x y k c t)
    else if ch.covers x y k && !(ch.linkage == FinanceLinkage.transaction) then
      .undetermined .attributionNotUnique
    else .undetermined .noMeasurementSource

/--
`CQ-fin-2` 의 답 자리를 공시 경로 하나의 판독으로 채운다.

**대응 비형식 개념:** 고정된 `CQ-fin-2` 구조물의 답 함수를 위의 조립으로 채운 것.

**이 정의가 배제하는 사례:**
알려진 경로 가운데 네 축을 모두 가르는 것은 튀르키예의 세관 신고가 튀르키예가 한쪽인 교역의 신용장
신고에서 드는 것뿐이나, 그 경로도 그 교역을 금융한 청구권 전부를 보지 않아 보는 칸이 거짓이고(`CF-5164`)
그 경로를 이 조립에 넣어도 답이 측정 소스 없음으로 접힌다. 대응이 거래 단위가 아닌 경로가 그 교역을 금융한
청구권 전부를 보면 답이 귀속이 유일하지 않음으로 접힌다(`CF-5165`). 접히는 자리가 어디인지는 경로 선언이
칸으로 들고 있으므로, 접힘이 공백이 아니라 **어느 칸이 비어 접혔는지의 기록**이 된다.

**기각한 대체 정의:**
답 함수의 본문을 고정 선언의 파일에 두는 안. 그 파일은 서명을 고정하는 자리이고 아무것도 import 하지
않는다. 채우는 자리를 따로 두어야 고정이 유지된다.
-/
-- DD:CF-694
def tradeFinanceCurrencyFrom {Time Country Commodity Currency Amount : Type}
    (ch : TradeFinanceChannel Country Commodity Currency)
    (amount : Country → Country → Commodity → Currency → Time → Amount) :
    CQ.TradeFinanceCurrency Time Country Commodity Currency Amount where
  answer := tradeFinanceAmountFrom ch amount

/--
답 조립의 귀속 갈래가 교역을 보는 칸과 대응의 입도에서 각각 홀로 갈린다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:** 그 교역을 금융한 청구권 전부를 보고 대응이 차입자
단위인 경로에서 귀속이 유일하지 않음이 아닌 답이 나오거나, 그 교역을 보지 않는 경로나 대응이 거래
단위인데 축을 가르지 못하는 경로에서 측정 소스 없음이 아닌 답이 나오거나, 네 축을 다 가르는 거래 단위
경로에서 값이 아닌 답이 나오는 것. 네 경로가 그 조합을 자기 값으로 들므로 그런 배치가 설 수 없고, 반증은
조건의 곱과 합이 뒤바뀐 구현에서만 온다.

**가정을 두지 않는다.** 경로가 다 자기 값을 들고 다섯 타입이 `Unit` 이어서 가정이 서지 않는다.

**T-3 분류:** 보조 보정이 아니다. 판정을 내는 조립의 논리 결합마다 각 인자가 홀로 값을 가르는 자리를
증거로 들라는 요구가 이 자리에 걸리고, 그 증거가 없으면 그 결합을 뒤집은 구현이 드러나지 않는다.
-/
-- DD:CF-5165
theorem tradeFinanceAmountFrom_pins_attribution_branch :
    tradeFinanceAmountFrom (Time := Unit)
        ({ (TradeFinanceChannel.noSource : TradeFinanceChannel Unit Unit Unit) with
            covers := fun _ _ _ => true, linkage := .borrower } :
          TradeFinanceChannel Unit Unit Unit)
        (fun _ _ _ _ _ => ()) () () () () ()
        = .undetermined .attributionNotUnique ∧
      tradeFinanceAmountFrom (Time := Unit)
        ({ (TradeFinanceChannel.noSource : TradeFinanceChannel Unit Unit Unit) with
            linkage := .borrower } : TradeFinanceChannel Unit Unit Unit)
        (fun _ _ _ _ _ => ()) () () () () ()
        = .undetermined .noMeasurementSource ∧
      tradeFinanceAmountFrom (Time := Unit)
        ({ (TradeFinanceChannel.noSource : TradeFinanceChannel Unit Unit Unit) with
            covers := fun _ _ _ => true, linkage := .transaction } :
          TradeFinanceChannel Unit Unit Unit)
        (fun _ _ _ _ _ => ()) () () () () ()
        = .undetermined .noMeasurementSource ∧
      tradeFinanceAmountFrom (Time := Unit)
        ({ covers := fun _ _ _ => true, linkage := .transaction,
            resolvesCurrency := fun _ => true, resolvesCommodity := true,
            resolvesCountryPair := true } : TradeFinanceChannel Unit Unit Unit)
        (fun _ _ _ _ _ => ()) () () () () ()
        = .value () := by
  -- 네 경로가 다 고정값을 들고 금액이 상수이므로 두 조건이 계산되어 답이 생성자로 서고, 각 항이 정의적
  -- 동등으로 닫힌다.
  exact ⟨rfl, rfl, rfl, rfl⟩

/--
무역금융 경로의 판정이 각 인자에서 홀로 값을 가른다.

**이 명제가 거짓이려면 무엇이 관측되어야 하는가:**
그 판정이 어느 인자 하나만 거짓인 경로에서 참을 내야 한다. 그 관측은 그 판정이 덮음과 거래 단위의
연결과 국가 쌍과 품목과 통화의 분해의 논리곱이 아니라는 뜻이며, 그러면 차입자 단위로 잇는 경로나
한 축을 가르지 않는 경로가 답을 내는 경로로 세어진다.

**존재 형태로 진술하는 까닭(T-6):**
인자마다 그 인자만 거짓인 경로를 들어야 보인다. 임의의 경로에서 각 인자가 홀로 가르는 것이 아니라
나머지가 참인 자리에서만 그 가름이 보이므로, 출처가 없는 경로에서 모든 인자를 참으로 바꾸고 연결
단위를 거래로 둔 경로를 들어 그 자리들을 함께 든다.

**가정을 두지 않는다.**

**T-3 분류:** 보조 보정이다. 진술이 드는 것이 증거 위에서 판정을 펼친 값뿐이어서 정의의 전개를 넘어
드는 몫이 없으므로 기여 목록에 들지 않는다. 결론을 부정한 사본이 컴파일에 실패하는 것만으로는 그
사본이 어느 증거 위에서 재어졌는지가 서지 않으므로, 인자마다 그 인자만 거짓인 자리를 이 정리가 든다.
-/
-- DD:CF-5356
theorem TradeFinanceChannel.answers_pins_each_conjunct :
    ∃ ch : TradeFinanceChannel Unit Unit Unit,
      ch.answers () () () () = true
        ∧ ({ ch with covers := fun _ _ _ => false }).answers () () () () = false
        ∧ ({ ch with linkage := .borrower }).answers () () () () = false
        ∧ ({ ch with resolvesCountryPair := false }).answers () () () () = false
        ∧ ({ ch with resolvesCommodity := false }).answers () () () () = false
        ∧ ({ ch with resolvesCurrency := fun _ => false }).answers () () () () = false := by
  -- 출처가 없는 경로에서 모든 인자를 참으로 바꾸고 연결 단위를 거래로 둔 경로를 든다. 연결 단위의
  -- 인자는 같음 비교이므로 차입자 연결로 바꾼 갱신이 그 인자만 거짓으로 만든다. 칸마다 계산하면 값이
  -- 나오므로 `rfl` 로 닫힌다.
  exact ⟨({ (TradeFinanceChannel.noSource : TradeFinanceChannel Unit Unit Unit) with
      covers := fun _ _ _ => true, linkage := .transaction, resolvesCurrency := fun _ => true,
      resolvesCommodity := true, resolvesCountryPair := true } :
      TradeFinanceChannel Unit Unit Unit), rfl, rfl, rfl, rfl, rfl, rfl⟩

end CrisisFramework.Observation
