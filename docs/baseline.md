# baseline.md

이 파일은 **값의 정본**이다. 층별 공리 기준선(A-6)과 툴체인 핀과 오염 어간 목록과 층별 금지 표가 여기에 산다.

절차를 정하는 문면은 리포 밖의 부록이 들고, 판단을 정하는 문면은 리포 밖의 세션 지시가 든다. 이
파일은 그 둘이 지목하는 값만 담으며 규율을 새로 세우지 않는다.

**검증 설비와 CI는 이 파일의 §5 기계 판독 블록을 읽는다.** 값을 스크립트에 전사하지
않는 이유는 전사가 이루어지면 문서를 고쳐도 검사가 낡은 값으로 돌기 때문이다. 값을 고칠 때는
이 파일만 고친다.

---

## 1. 툴체인 핀

| 항목 | 값 |
|---|---|
| Mathlib 태그 | `v4.32.2` |
| Mathlib 커밋 | `905b95818eb32af7874a58b427f50c1711a5e96c` |
| `lean-toolchain` | `leanprover/lean4:v4.32.2` |

**이 표는 전사이며 원 정본은 `lean-toolchain`과 `lake-manifest.json`이다.** 표를 두는 이유는
§2의 기준선이 이 핀에서만 유효하기 때문이며, 기준선과 핀을 갈라 두면 둘 중 하나가 낡았을 때
그 사실이 문면에 드러나지 않는다.

핀을 바꾸는 것은 사람의 결정이다. 근거와 갱신 절차는 세션 지시 §5.2가 든다.

---

## 2. 층별 공리 기준선 (A-6)

기준선은 핀된 커밋에서 **그 층이 쓰는 최소 수 체계만 언급하는 자명한 정의의 출력**이며,
`Finset` 합을 포함한 것이 실효 기준선이다.

| 층 | 수 체계 | 기준선 | 측정 시점 |
|---|---|---|---|
| 회계층 | `ℤ` | `[propext, Quot.sound]` | `contingency-3` (2026-12-03, `4fb2470`) |
| 회계층 | `ℚ` | `[propext, Classical.choice, Quot.sound]` | `grounding1-3` (2026-12-03, `eeca3e5`) |
| 정의층 | 무차원 + `ℕ` | `[propext, Quot.sound]` | `contingency-2` (2026-12-03, `40a1d45`) |
| 관측층 | 무차원 | `[]` | `contingency-3` (2026-12-03, `4fb2470`) |
| 용어집 | 없음 | `[]` | `structure1-9` (2026-12-02, `0e7203c`) |
| 동학층 | `ℝ` | **미측정** | |

**미측정 칸에 값을 채우지 않는다.** 재지 않았음을 적는 것과 재지 않은 값을 적는 것은 다른
사실인데, 뒤는 문면상 앞과 구별되지 않는다.

회계층 `ℚ`의 행을 남겨 두는 이유는 L-15가 `ℚ`를 강제되는 경우에만 허용하기 때문이다. `ℚ`
파일이 생기면 그 디렉터리의 기준선이 이 행이 된다.

**측정 시점 칸은 그 층의 선언이 마지막으로 감사된 회차를 든다.** 기준선 값이 바뀐 회차가
아니다. 공리 감사가 매 실행마다 선언 전량을 훑으므로(§2-1) 그 층의 감사 대상이 달라지면 값이
그대로라는 것도 그때 새로 잰 결과가 된다. 그러므로 어느 회차가 그 층의 감사 대상을 바꾸었으면
값이 움직이지 않아도 이 칸이 움직이며, 괄호 안은 그 변경을 담은 커밋을 든다. 핀을 갱신해 값이
달라진 경우도 같은 칸이 받으므로 둘을 가르는 열을 따로 두지 않는다.

**축은 선언의 수가 아니라 공리 의존을 바꿀 수 있는 변경이다.** 선언이 하나도 늘지 않아도 그
층의 공리 의존이 달라질 수 있으면 이 칸이 움직인다. 열거를 더하거나 목록에 항을 더하는 것이 그
형이며, 열거의 생성자가 늘면 그것을 받는 선언의 공리 의존이 달라질 수 있기 때문이다. **반면
docstring 만 바뀐 회차는 이 칸을 움직이지 않는다.** 그 문면이 공리 의존에 닿지 않으므로 감사
대상이 달라지지 않으며, 그 자리에서 이 칸을 움직이면 값이 어느 변경에서 나온 것인지가 흐려진다.
**앞 판의 문면이 「선언을 더했으면」으로 적혀 있어 그 경우를 받지 못했다.** 용어집 행이 선언을
더하지 않은 회차에 움직인 것이 실측이며, 그때 그 축을 드는 문면이 지시서의 지시문에만 있었다.

**한 회차가 그 층의 감사 대상을 여러 커밋에서 바꾸었으면 괄호는 마지막 것을 든다.** 이 칸이
드는 것이 마지막 감사이므로 괄호도 그 감사가 딛는 자리를 든다. 앞선 커밋에서 잰 값은 그때의 더
작은 집합을 상대로 선 것이고, 적힌 값이 참인 범위는 마지막 변경 뒤의 집합이다. **그 회차가 그
층을 몇 번 바꾸었는지는 `BUILD_LOG.md` 의 회차 절이 구간마다 든다.** 그러므로 괄호가 하나만
들어도 따라갈 것이 줄지 않으며, 여러 커밋으로 늘리면 이 열의 길이가 회차마다 달라진다.

**각 행은 회차와 커밋만 든다.** 어느 층이 선언의 수 없이 내용만으로 움직였다는 사실은 위 문단이
축으로 들므로 행마다 다시 적지 않는다. 한 행만 메모를 달면 다른 행의 칸이 다른 것을 뜻하는
것처럼 읽히고, 같은 사실이 문단과 칸의 두 자리에 살게 된다. **그 회차의 관측은 `BUILD_LOG.md`
의 기준선 감사 절이 받는다.**

### 2-1. 측정 프로브

기준선은 프로브 정의의 `#print axioms` 출력으로 잰다. 프로브는 `Scratch/VerifyBuilt.lean`에
있으며 차분의 자리마다 둘씩이다. 회계층이 수 체계 둘을 쓰므로 그 자리가 다섯이다. 뒤가 그 층이 실제로 쓰는 용기를 포함하는 실효 기준선을 낸다.

| 층 | 최소 | 실효 |
|---|---|---|
| 회계층 | `baselineProbe` | `baselineProbeSum` (`Finset` 합) |
| 회계층 (`ℚ`) | `ratProbe` | `ratProbeSum` (`Finset` 합) |
| 용어집 | `glossaryProbe` | `glossaryProbeList` (`List`) |
| 정의층 | `definitionProbe` | `definitionProbeFamily` (`ℕ → Finset`) |
| 관측층 | `observationProbe` | `observationProbeProd` (`Prod`) |

**용어집에서는 두 프로브가 같은 값을 낸다.** `List` 가 공리를 하나도 더하지 않기 때문이며 실효
기준선이라는 지위는 그대로다. 최소와 실효의 구별이 값으로 드러나는 것은 그 층의 용기가 공리를
더할 때뿐이고 정의층의 `Finset` 이 그 경우다.

**공리 감사의 대상은 `CrisisFramework` 아래 최상위 선언 전량이다.** 목록을 이 파일에도
검증 설비에도 박지 않고 매 실행마다 훑어 잡으며, 각 층의 선언을 그 층의 실효 기준선과
차분한다. 계수와 층별 내역은 `scripts/vrun.py` 의 그 단계가 내는 보고 줄이 낸다. 박아 두면 새 선언이 그물 밖에 남고,
`lakefile.toml` 의 glob 이 빌드는 하므로 그 사실이 빌드로 드러나지 않는다. 그 전에는 회계층
다섯만 재고 나머지 열은 그물 밖에 있었으며, 그 사실이 이 표의 「미측정」 칸으로만 서 있었다.
동학층은 파일이 아직 없다.

### 2-2. 기준선을 초과했을 때

초과분은 **유입원을 추적해 기록한다.** 추적 없이 통과시키지 않는다. 유입원의 분류는
C-8이 정하며 세 가지다. 분류의 판정은 결정 세션이 하고 Claude Code는 관측값만 보고한다.

**두 번째 종류(전술·인스턴스 해결의 의존)는 보조정리를 하나씩 감사해서는 찾지 못할 수 있다.**
실측 사례에서 `mul_eq_zero` 자체는 무의존이었고 오염은 그것이 요구하는 `NoZeroDivisors ℤ`
인스턴스에 있었다. 기준선 차분으로만 드러난다.

**기준선을 넘기는 것이 확인된 Mathlib 보조정리와 전술.** 핀된 커밋에서 실측한 값이며, 핀을
갱신하면 §2-3 에 따라 다시 잰다. **전술을 함께 드는 까닭은 그 의존이 보조정리에만 있지 않다는
것이다.** 판정을 계산으로 닫는 전술이 그 계산의 정당성을 명제 외연성에 기대므로 보조정리를 하나씩
감사해도 그 자리가 보이지 않는다.

| 보조정리와 전술 | 실측 | 잰 회차 |
|---|---|---|
| `Finset.sum_le_sum` | `[propext, Classical.choice, Quot.sound]` | `collateral-4` |
| `Finset.sum_nonneg` | `[propext, Classical.choice, Quot.sound]` | `collateral-4` |
| `Finset.sum_le_sum_of_subset_of_nonneg` | `[propext, Classical.choice, Quot.sound]` | `collateral-4` |
| `Finset.card_pair` | `[propext, Classical.choice, Quot.sound]` | `network-15` |
| `Finset.card_insert_of_notMem` | `[propext, Classical.choice, Quot.sound]` | `network-15` |
| `mul_ne_zero` (`ℤ` 에 적용) | `[propext, Classical.choice, Quot.sound]` | `network-16` |
| `decide` (열의 멤버십) | `[propext]` | `network-16` |

**마지막 행의 회피가 전술 교체가 아니라 증거의 꼴을 바꾸는 것이다.** 그 멤버십을 목록의 생성자로
직접 들면 공리 의존이 사라지며, 관측층의 기준선이 공리 없음이므로 그 층에서는 그 꼴만 선다.

**분류는 둘째 종류다.** 수학적 내용이 요구하지 않는다는 것이 실측으로 섰다. 같은 부분합 부등식을
`Finset.cons_induction` 으로 세우니 쓰는 부품 다섯이 전부 기준선 이하였고, 그 길에서 쓴 것이
`Finset.sum_empty` 와 `Finset.sum_cons` 와 `Finset.cons_induction` 과 `Finset.mem_cons_self` 와
`Finset.mem_cons_of_mem` 과 무의존인 `add_le_add` 다.

**이 목록은 완전하지 않다.** 넘기는 것이 확인된 것만 들며, 들지 않은 보조정리가 깨끗하다는 뜻이
아니다. 완전한 탐지는 `step4-baseline` 의 차분이고 이 목록은 그 앞에 서는 사람의 참고다.

### 2-3. 핀을 갱신했을 때

기준선을 재측정하고, 변화가 있으면 **전 정리를 재감사한다.** 이것이 갱신의 실제 비용이며,
비용을 명시하는 이유는 불필요한 갱신을 억제하기 위해서다.

---

## 3. 오염 어간 목록 (D-5)

아래 어간을 포함하는 식별자는 반드시 한정어를 동반한다. **어간 단독 사용을 금지한다.**
`liquidity`는 금지이고 `liquidityBalanceSheetCapacity`는 허용이다.

| 어간 | 확인된 분기 수 | 출처 |
|---|---|---|
| `liquidity` | 3 | 대차대조표 여력 / 수단별 조달 접근성 / 위험선호 |
| `leverage` | 4 | 장부 / 기업가치 / 합성 / 위험가중 |
| `capital` | 5 | 장부자본 / 시가총액 / 시가평가 장부자본 / 규제자본 / 경제적 자본 |
| `risk` | 2+ | 자사 측정 / 시장 측정 / (실제 위험은 미해결) |
| `collateral` | 3 | 원천 / 재담보된 / 재담보 가능 |
| `margin` | 3 | 레포 헤어컷 / 개시증거금 / 변동증거금 |
| `money` | 4+2 | 공적 / 부보 / 공적 그림자 / 사적 그림자 + 거래용 / 유동성관리용 |
| `funding` | 3 | 핵심(최종 채권자) / 중간(최종성 미판정) / 비핵심(비최종 채권자) |
| `intermediation` | 2 | 공적 보증 강도 기준 / 만기 불일치 기준 |
| `discount` | 3 | 차선 소유자 할인 / 헤어컷 / 할인율 |
| `impairment` | 2 | 손상 기울기 / 회계상 손상차손 |
| `core` | 3 | 핵심(최종 채권자) / 중간(최종성 미판정) / 비핵심(비최종 채권자) |

끝의 두 어간은 v5에서 추가됐다. Plantin·Sapra·Shin과 Morris·Shin이 같은 기호 `δ`로 서로 다른
대상을 가리키는 것이 확인됐기 때문이다.

**금지가 걸리는 식별자의 범위.** 형식층 파일에서 주석과 문서화 문면과 문자열을 걷어낸 변의 식별자
토큰 전량이 대상이고, 선언의 이름과 생성자와 필드와 함수 인자와 전칭 변수와 존재 변수와 쓰는 자리가
함께 든다. 식별자를 점으로 가른 마지막 마디에서 끝의 아래 첨자와 숫자와 프라임과 느낌표와 물음표를 떼고
어간과 대소문자 없이 맞대며, 같으면 단독 사용이다. 밑줄로 이은 정리 이름의 마디는 마디 전체가 어간과
같지 않으므로 걸리지 않는다. import 줄의 모듈 이름은 그 밖이다(CF-746). 원장 검증기의 검사 73 이 §5 의
`STEMS` 블록을 읽어 이 범위를 잰다.

---

## 4. 이 파일을 고칠 때

- 값을 고치면 §5의 기계 판독 블록을 함께 고친다. 표와 블록이 갈리면 검사가 블록을 읽으므로
  표만 고친 것은 반영되지 않는다.
- 기준선을 고칠 때는 측정 시점을 함께 적는다. 값만 바꾸면 그 값이 어느 핀에서 나온 것인지
  갈리지 않는다.
- 어간을 추가할 때는 분기 수와 출처를 함께 적는다. 근거 없는 어간은 다음 회차가 지울지 남길지
  판정할 수 없다.

---

## 5. 기계 판독 블록

아래의 블록은 검증 설비와 CI가 읽는다. **형식을 바꾸지 않는다.** 주석 표지와
`KEY=VALUE` 형태를 유지하며, 한 줄에 하나씩 적는다.

<!-- BASELINE:BEGIN -->
MATHLIB_TAG=v4.32.2
MATHLIB_SHA=905b95818eb32af7874a58b427f50c1711a5e96c
TOOLCHAIN=leanprover/lean4:v4.32.2
ACCOUNTING_INT=[propext, Quot.sound]
ACCOUNTING_RAT=[propext, Classical.choice, Quot.sound]
GLOSSARY=[]
DEFINITION=[propext, Quot.sound]
OBSERVATION=[]
<!-- BASELINE:END -->

미측정 층은 위 블록에 키를 두지 않는다. 키가 없는 것과 값이 빈 것은 다른 사실이며, 빈 값을
두면 검사가 그것을 기준선으로 읽는다.

<!-- STEMS:BEGIN -->
liquidity
leverage
capital
risk
collateral
margin
money
funding
intermediation
discount
impairment
core
<!-- STEMS:END -->

<!-- CQFIN:BEGIN -->
CQFIN=1|TradePaymentComposition|Country → Country → Commodity → Time → Time → PaymentMethodShareChange TradePaymentMethod|60e31a0b1efc
CQFIN=2|TradeFinanceCurrency|Country → Country → Commodity → Currency → Time → ObservedValue Amount|d4f8833587eb
CQFIN=3|SanctionTextCut|Entity → (t : Time) → NetworkKind t → ObservedTruth|1a127b9fc7e7
CQFIN=4|DebtCapacityCollateralDependence|Entity → Commodity → Time → ObservedTruth|1e6be6292736
CQFIN=5|ClaimsByHolderConstraintKind|Country → HolderConstraintKind → Currency → Time → ObservedValue Amount|2ee0dc125a36
CQFIN=6|SwapLineReach|Entity → CentralBankSwapLine → Time → ObservedTruth|229bc5c1aa41
CQFIN=7|ClaimsByDecisionUnit|Country → Node → Currency → Time → ObservedValue Amount|b332bdcb6eb9
CQFIN=8|MonetaryHierarchyOrder|Entity → Entity → Time → ObservedTruth|e3e114f404c3
CQFIN=9|RepaymentAndAdjustment|Entity → Time → Time → RepaymentOutcome|fb94926a3bbc
CQFIN=10|PledgedClaimsAndStock|Commodity → Currency → Time → ObservedValue Amount × ObservedValue Amount|ccf0c693f75e
CQFIN=11|ClaimsOnMismatchedDebtors|Entity → Currency → Currency → Time → ObservedValue Amount|5a4185e7b233
CQFIN=12|ClaimPledgeMultiple|Claim → Currency → Time → ObservedValue Amount × ObservedValue Amount|39a1bec9d4e8
CQFIN=13|DebtAssetCurrencyPairing|Entity → Currency → Currency → Time → ObservedValue Amount × ObservedValue Amount|a4c6db67ee92
<!-- CQFIN:END -->

<!-- HEADING:BEGIN -->
HEADING_SINCE=957
HEADING=대응 비형식 개념|D-2|대응 비형식 개념:
HEADING=배제하는 사례|D-2|이 정의가 배제하는 사례:
HEADING=기각한 대체 정의|D-2|기각한 대체 정의:
HEADING=거짓이려면|T-2|이 명제가 거짓이려면 무엇이 관측되어야 하는가:
HEADING=가정|T-4|가정과 그 배제 사례(T-4·T-5):
HEADING=가정|T-4|가정을 두지 않는다.
HEADING=존재 형태|T-6|존재 형태로 진술하는 까닭(T-6):
HEADING=T-3 분류|T-3|T-3 분류:
HEADING=V-4 사례|V-4|* 분할의 V-4 사례.
HEADING=완전성|V-7|분할의 완전성은 *의 귀결이다(V-7).
HEADING=완전성|V-7|분할의 완전성을 주장하지 않는다(V-7).
HEADING=증거|D-8·A-8|무엇을 증거하는가.
HEADING=인덱스|L-13|인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다.
HEADING=수 체계|L-10|수 체계를 매개변수로 받는다.
HEADING=수 체계|L-10|수 체계를 받지 않는다.
HEADING=값을 담지 않는다|L-14|값을 담지 않는다.
HEADING=배타적|V-8|* 분할의 모든 쌍이 배타적이다.
HEADING=배타적|V-8|* 분할에 배타적이지 않은 쌍이 있다.
HEADING=겹치되|V-9|* 쌍이 겹치되 어느 쪽도 다른 쪽을 포함하지 않는다.
HEADING=보조 논증|T-7|보조 논증 판정:
HEADING=선행 등록을 받|D-7|용어집의 선행 등록을 받는다.
HEADING=선행 등록을 받|D-7|용어집의 선행 등록을 받지 않는다.
<!-- HEADING:END -->

<!-- DOCFORM:BEGIN -->
DOCFORM=.|name|arcs.json
DOCFORM=.|name|baseline.md
DOCFORM=.|name|bundle-inventory-v0.md
DOCFORM=.|name|reading-queue-v0.md
DOCFORM=decisions|name|SPEC.md
DOCFORM=decisions|name|decisions.json
DOCFORM=decisions|name|deferred.json
DOCFORM=decisions|name|rejected.json
DOCFORM=decisions|name|retirements.json
DOCFORM=extractions|pattern|extraction-(?P<docnum>[0-9]{2,3})-[a-z0-9-]+\.md
DOCFORM=phases|pattern|<ARC>-[1-9][0-9]*-closure\.md
<!-- DOCFORM:END -->

<!-- R11:BEGIN -->
R11_DIST=30
R11_EXEMPT=CF-252
R11_EXEMPT=CF-601
R11_EXEMPT=CF-602
R11_EXEMPT=CF-613
R11_EXEMPT=CF-653
R11_EXEMPT=CF-678
R11_EXEMPT=CF-715
R11_EXEMPT=CF-720
R11_EXEMPT=CF-907
R11_EXEMPT=CF-935
R11_EXEMPT=CF-993
R11_EXEMPT=CF-1054
R11_EXEMPT=CF-1055
R11_EXEMPT=CF-1095
R11_EXEMPT=CF-1163
R11_EXEMPT=CF-1166
R11_EXEMPT=CF-1193
R11_EXEMPT=CF-1202
<!-- R11:END -->

<!-- FIRED:BEGIN -->
FIRED_FIRSTLOAD_EXEMPT=0
<!-- FIRED:END -->

`R11` 블록은 원장의 산문 필드가 조항에 붙은 특정 주석을 지목하는 것을 보는 검사가 읽는다.
`R11_DIST` 는 규율 ID 토큰과 「주석」 사이에 허용하는 거리이고 `R11_EXEMPT` 는 면제하는 항목의
ID 다. 면제를 두는 까닭은 원장이 수정 불가여서 이미 실린 위반을 고칠 수단이 폐기 레코드뿐인
것이며, 갈래와 그 사유는 원장이 든다. **목록에 항을 더하는 것은 결정 세션의 조작이고 집행이
그것을 고쳐 통과시키지 않는다.**

`FIRED` 블록은 발화한 이연 항목이 어느 아크에도 배정되지 않은 것을 보는 검사가 읽는다. 첫 적재의
항은 그 검사가 면제하는데 그 면제가 영구적이므로, 면제되는 항의 수를 값으로 고정해 새로 발화하는
항이 그 안에 조용히 들어오는 자리를 막는다. **그 값은 줄어들 수 있고 늘어날 수 없다.** 줄어드는
것은 그 항이 처분되거나 아크의 구멍 배열에 걸린 것이고 늘어나는 것은 면제가 자란 것이다.

<!-- POINTER:BEGIN -->
POINTER_COMMENT=34
POINTER_EPHEMERAL=57
POINTER_SECTION=331
<!-- POINTER:END -->

`POINTER` 블록은 리포의 영구 문면이 리포 밖에서만 뜻을 갖는 식별자를 지목하는지 보는 검사가
읽는다. 금지 갈래가 셋이고 키마다 그 갈래의 적발 계수를 든다. 그 조항이 소급하지 않으므로 이미
쓰인 문면이 전량 적발로 나오며, **그 계수를 값으로 고정해 앞으로 쓰는 문면이 그 수를 늘리는
자리를 막는다.** 그 값은 탐지의 꼴이 그대로인 동안 줄어들 수 있고 늘어날 수 없다. 줄어드는 것은 그
자리가 정리된 것이고 늘어나는 것은 금지된 지목이 새로 선 것이다. **탐지의 꼴이 바뀌어 이미 쓰인
문면의 적발이 움직이면 그 꼴을 바꾸는 회차가 새 꼴의 값을 다시 심고 그 증감을 그 회차의 원장
항목이 든다.** **갈래마다 계수를 가르는 근거는 한 갈래를 고치고
다른 갈래를 더하면 합이 같아 통과한다는 것이다.** 유니버스와 갈래별 판별은 `SPEC.md` §2.1 이
든다. 그 값은 이 검사가 처음 설 때 이 검사 자신이 낸 것이다.

<!-- SOURCING:BEGIN -->
SOURCING_SINCE=1712
SOURCING_MINLEN=16
<!-- SOURCING:END -->

`SOURCING` 블록은 배제 사례 문단의 조달처 지목을 보는 검사가 읽는다. `SOURCING_SINCE` 는 그
요구가 걸리기 시작하는 경계이며 원장 ID 의 숫자 부분을 든다. docstring 이 영구 문면이고 소급하지
않는 요구가 걸리므로 경계 이전의 문면을 고치지 않으며, **경계 이후의 선언이 경계 이전의 문면을
복제하면 걸리므로 그 복제 경로가 막힌다.**

**그 경계가 조달처 줄의 요구에만 걸린다.** 그 검사가 두 가지를 재는데, 추출 기록 지목이 실재하는
절에 닿는가는 형식층 docstring 전량을 유니버스로 받고 경계를 걸지 않으며, 배제 사례 문단이 조달처
줄을 드는가만 이 경계 안의 선언을 유니버스로 받는다. **「그 값보다 작은 표지를 가진 선언은
유니버스 밖이다」로 적으면 두 유니버스가 같은 경계를 받는 읽기가 함께 서고**, 그 읽기로는 경계
이전 선언의 지목이 실재하지 않는 절에 닿아도 걸리지 않게 된다. 지목의 착지는 그 docstring 의 뜻이
서는가의 문제여서 소급의 경계와 축이 다르다.

`SOURCING_MINLEN` 은 낫표로 감싼 구절의 최소 길이이며 공백을 접은 뒤의 글자 수를 든다. 구절이
짧으면 그 기록의 다른 절에도 우연히 서서 지목이 느슨해지고, 길면 지목이 깨지기 쉬우나 **추출
기록이 덧붙이기만 허용하여 앞 문면이 고쳐지지 않으므로 길어도 안전하다.** 그래서 이 블록이 하한만
들고 상한을 두지 않는다.

**두 값을 고쳐 통과시키지 않는다.** 경계를 올리면 그 사이의 선언이 조용히 유니버스에서 빠지고,
최소 길이를 내리면 그 지목이 느슨해진다. 유니버스와 판정 셋은 `SPEC.md` §2.1 이 든다.

<!-- MIRROR:BEGIN -->
MIRROR_GHOST=2
<!-- MIRROR:END -->

`MIRROR` 블록은 뭉치 인벤토리의 구성원 행과 추출 기록을 양방향으로 보는 검사가 읽는다. 좌에서
우로 가는 미포착은 영을 요구하고, 우에서 좌로 가는 유령은 영을 요구하지 않고 이 값과 맞댄다.
추출 기록이 인벤토리보다 넓어 여러 출처를 한 기록에 묶은 자리가 있고 그 기록에 대응하는 단일
구성원이 서지 않기 때문이다. **그 값은 줄어들 수 있고 늘어날 수 없다.** 줄어드는 것은 그 기록이
구성원 행을 얻은 것이고 늘어나는 것은 인벤토리의 행을 얻지 못한 기록이 새로 선 것이다. **그 값을
고쳐 통과시키지 않는다.** 그 값은 이 검사가 처음 설 때 이 검사 자신이 낸 것이다.

<!-- CLAUSEMUT:BEGIN -->
CLAUSEMUT_UNCOVERED=0
<!-- CLAUSEMUT:END -->

`CLAUSEMUT` 블록은 정의층과 회계층과 관측층의 판정 반환 함수 본문에서 논리 결합을 하나씩 뒤집은
사본의 빌드가 성공하는 자리를 세는 검사가 읽는다. 그 성공은 그 결합을 가리는 증거가 없다는 뜻이며,
결론을 부정한 사본이 컴파일에 실패할 것을 요구하는 검사가 그 사본이 어느 증거 위에서 재어지는지를
들지 않아 두 인자가 함께 참인 자리와 함께 거짓인 자리만 증거로 둔 함수에서 곱과 합의 변이가 함께
통과하기 때문이다. **그 값은 줄어들 수 있고 늘어날 수 없다.** 줄어드는 것은 그 결합을 가리는
증거가 선 것이고 늘어나는 것은 그 증거 없이 결합이 새로 선 것이다. **그 값을 고쳐 통과시키지
않는다.** 그 값은 이 단계가 처음 설 때 이 단계 자신이 낸 것이다.

---

## 6. CQ 고정 절 (CF-571)

이 절이 잠그는 것은 `CQ-fin` 각 항의 **서명과 docstring** 이며, 그 선언의 거처는
`CrisisFramework/Observation/CompetencyQuestion.lean` 이다. 고정 절의 값은 §5 의 `CQFIN` 블록이
든다.

한 줄의 형식은 `CQFIN=<번호>|<구조물 이름>|<답 함수의 타입>|<docstring 다이제스트>` 다.

**서명은 값으로 싣고 docstring 은 다이제스트로만 싣는다.** 산문을 두 벌 두면 전사가 되어 한쪽을
고칠 때 나머지가 낡는다. 다이제스트를 실으면 문면이 바뀌는 순간 그 자리에서 대조가 어긋남을
잡는다.

고정한 뒤의 개변은 세 자리에서만 들어간다. 새 CQ 를 더하는 것과, 답이 함수로 받는 열거에 원소를
더하는 것과, 판정 불가의 까닭을 세분하는 것이다.

대조는 `scripts/vrun.py` 의 `step7-cqfin` 단계가 수행한다.

---

## 7. docstring 문단 머리말의 예약 낱말 (D-2 · T 계열 · V 계열 · L 계열)

Lean docstring 의 문단 머리말 가운데 **예약 낱말**을 든 것은 아래 표의 형을 맞춘다. 예약
낱말을 하나도 들지 않는 머리말은 그 선언에 고유한 사유를 드는 자리이므로 자유이며, 실측하면
자유 머리말이 92 형이고 예약 낱말과 하나도 겹치지 않는다. 값의 정본은 §5 의 `HEADING` 블록이
들고 이 표는 사람이 읽는 자리다.

| 상황 | 예약 낱말 | 형 | 조항 |
|---|---|---|---|
| 대응하는 비형식 개념 | `대응 비형식 개념` | `대응 비형식 개념:` | D-2 1항 |
| 배제하는 구체 사례 | `배제하는 사례` | `이 정의가 배제하는 사례:` | D-2 2항 |
| 기각한 대체 정의 | `기각한 대체 정의` | `기각한 대체 정의:` | D-2 3항 |
| 반증 조건 | `거짓이려면` | `이 명제가 거짓이려면 무엇이 관측되어야 하는가:` | T-2 |
| 가정이 있을 때 | `가정` | `가정과 그 배제 사례(T-4·T-5):` | T-4 · T-5 |
| 가정이 없을 때 | `가정` | `가정을 두지 않는다.` | T-4 |
| 존재 형태로 진술한 까닭 | `존재 형태` | `존재 형태로 진술하는 까닭(T-6):` | T-6 |
| 보조 보정 분류 | `T-3 분류` | `T-3 분류:` | T-3 |
| 분할의 배제 사례 | `V-4 사례` | `<무엇> 분할의 V-4 사례.` | V-4 |
| 완전성이 따라 나올 때 | `완전성` | `분할의 완전성은 <귀결>의 귀결이다(V-7).` | V-7 |
| 완전성을 주장하지 않을 때 | `완전성` | `분할의 완전성을 주장하지 않는다(V-7).` | V-7 |
| witness 의 증거 대상 | `증거` | `무엇을 증거하는가.` | A-3 · D-8 · A-8 |
| 시점 인덱스의 예외 | `인덱스` | `인덱스가 ℕ 인 것은 L-13 의 명시적 예외다.` | L-13 |
| 수 체계를 받을 때 | `수 체계` | `수 체계를 매개변수로 받는다.` | L-10 |
| 수 체계를 받지 않을 때 | `수 체계` | `수 체계를 받지 않는다.` | L-10 |
| 관측층의 값 금지 | `값을 담지 않는다` | `값을 담지 않는다.` | L-14 |
| 분할의 모든 쌍이 배타적일 때 | `배타적` | `<무엇> 분할의 모든 쌍이 배타적이다.` | V-8 |
| 배타적이지 않은 쌍이 있을 때 | `배타적` | `<무엇> 분할에 배타적이지 않은 쌍이 있다.` | V-8 |
| 보조 논증의 판정 | `보조 논증` | `보조 논증 판정:` | T-7 |
| 용어집의 선행 등록을 받을 때 | `선행 등록을 받` | `용어집의 선행 등록을 받는다.` | D-7 |
| 용어집의 선행 등록을 받지 않을 때 | `선행 등록을 받` | `용어집의 선행 등록을 받지 않는다.` | D-7 |

**배타성 문단의 둘째 형은 쌍을 들지 않는다.** 어느 쌍이 배타적이지 않은지는 그 문단의 본문이
들고 머리말은 두 꼴 가운데 어느 것인지만 가른다. 가변 구간을 하나로 두는 것이 위 표의 다른 행과
같은 제한이며, 쌍의 판정은 배타 관계의 실물이 낸다(V-8).

**첫 문단은 머리말을 두지 않는다.** 그 자리는 선언의 한 줄 서술이며 실측하면 178 선언 전량이
그 형이다.

### 7-1. 축 셋

**조항 ID 는 조건부로 서는 항목만 든다.** 모든 선언에 서는 D-2 세 항목은 ID 를 들지 않고,
조건부로 서는 T 계열과 V 계열은 든다. 앞에 ID 를 넣으면 검사 24 의 토큰이 선언마다 셋씩 늘어
계수가 부풀고, 그 자리가 어느 조항 때문에 섰는지는 머리말이 이미 말해 준다.

**뒤에 내용이 따르는 항목 머리말은 쌍점으로 닫고 그 자체가 단정인 머리말은 마침표로 닫는다.**
종결어미로 끝내고 마침표를 빼지 않는다. 같은 뜻의 머리말이 마침표 유무로 둘이 된 자리가 V-7
에서 실제로 났다.

**같은 항목의 문단을 한 선언 안에서 쪼개지 않는다.** 후보가 여럿이면 한 문단 안에서 열거한다.
쪼개면 선언과 머리말의 쌍이 머리말로 갈리는데 기각 레지스터는 후보 단위로 이미 여럿이라 입도가
양쪽에서 또 갈린다.

### 7-2. 경계

**이 표는 `DD:` 표지가 `CF-957` 이상을 가리키는 선언에만 걸린다.** 그 앞의 머리말은 그대로
두고 다른 사유로 그 자리를 편집할 때 함께 정리한다. 경계를 번호로 가르는 것은 선언 단위로는
서지 않기 때문이다. 옛 선언에 새 문단이 더해진 자리와 옛 문단에 표지가 다시 가리켜진 자리가
반례로 양쪽에 선다.

### 7-2-1. V-8 이 걸리는 분할

**V-8 은 아래 블록이 든 분할에만 걸린다.** 등록 관계를 드는 선언이 하나라 표지가 하나이고 그
번호가 §7-2 의 경계보다 앞서므로, 머리말의 번호 경계로는 이 요구의 자리를 가를 수 없다. 그래서
분할의 이름을 레지스터로 닫는다. 블록에 들지 않는 분할은 소급되지 않고 미정리분의 크기만
보고된다.

<!-- EXCL:BEGIN -->
EXCL=moneyness
EXCL=pledge
EXCL=assetPartitionRegime
EXCL=lossBearer
EXCL=fundingFailure
EXCL=pipelineFailure
EXCL=rolloverFailure
EXCL=shiftedRolloverFailure
<!-- EXCL:END -->

**겹치는 정제 쌍.** 검사 62 가 읽는다. 상위 개념의 정제로 둘 다 등록된 쌍 가운데 어느 쪽도 다른 쪽을 포함하지 않으면서 겹치는 것을 든다. 블록에 들지 않은 쌍은 소급되지 않고 미정리분의 크기만 보고된다.

<!-- OVERLAP:BEGIN -->
OVERLAP=ultimateCreditorClaim|retailOutflowEquivalentClaim
OVERLAP=currencyPositionMismatch|currencyFundingLinkMismatch
OVERLAP=selfCollateralization|rehypothecation
OVERLAP=ownershipReach|conductReach
<!-- OVERLAP:END -->

블록에 분할을 더하면 그 분할의 배타성 문단을 함께 세운다. 문단만 쓰고 블록에 더하지 않으면 검사가
그것을 보지 않으며, 블록에 더하고 문단을 쓰지 않으면 검사가 실패시킨다.

### 7-3. 이 절을 고칠 때

- 표를 고치면 §5 의 `HEADING` 블록을 함께 고친다. 검사가 블록을 읽으므로 표만 고친 것은
  반영되지 않는다.
- 예약 낱말을 더할 때는 그 낱말이 자유 머리말과 겹치지 않는지 먼저 센다. 겹치면 그 낱말이
  오탐을 낳는다.

<!-- SESSIONCLAUSE:BEGIN -->
SESSIONCLAUSE_SERIES=A B C D F G J L N O P Q R S T V W
SESSIONCLAUSE=A-1
SESSIONCLAUSE=A-2
SESSIONCLAUSE=A-3
SESSIONCLAUSE=A-5
SESSIONCLAUSE=A-6
SESSIONCLAUSE=A-8
SESSIONCLAUSE=B-3
SESSIONCLAUSE=B-5
SESSIONCLAUSE=B-6
SESSIONCLAUSE=B-7
SESSIONCLAUSE=C-1
SESSIONCLAUSE=C-2
SESSIONCLAUSE=C-3
SESSIONCLAUSE=C-5
SESSIONCLAUSE=C-6
SESSIONCLAUSE=C-8
SESSIONCLAUSE=C-9
SESSIONCLAUSE=C-10
SESSIONCLAUSE=D-1
SESSIONCLAUSE=D-2
SESSIONCLAUSE=D-3
SESSIONCLAUSE=D-4
SESSIONCLAUSE=D-5
SESSIONCLAUSE=D-7
SESSIONCLAUSE=D-8
SESSIONCLAUSE=F-1
SESSIONCLAUSE=F-2
SESSIONCLAUSE=F-5
SESSIONCLAUSE=F-6
SESSIONCLAUSE=G-1
SESSIONCLAUSE=G-2
SESSIONCLAUSE=G-3
SESSIONCLAUSE=G-4
SESSIONCLAUSE=G-5
SESSIONCLAUSE=J-1
SESSIONCLAUSE=J-2
SESSIONCLAUSE=J-3
SESSIONCLAUSE=J-4
SESSIONCLAUSE=J-5
SESSIONCLAUSE=J-6
SESSIONCLAUSE=J-7
SESSIONCLAUSE=J-8
SESSIONCLAUSE=J-9
SESSIONCLAUSE=J-10
SESSIONCLAUSE=J-12
SESSIONCLAUSE=J-13
SESSIONCLAUSE=J-14
SESSIONCLAUSE=J-15
SESSIONCLAUSE=J-16
SESSIONCLAUSE=J-18
SESSIONCLAUSE=J-20
SESSIONCLAUSE=J-21
SESSIONCLAUSE=J-22
SESSIONCLAUSE=J-24
SESSIONCLAUSE=J-28
SESSIONCLAUSE=J-29
SESSIONCLAUSE=J-30
SESSIONCLAUSE=J-31
SESSIONCLAUSE=J-32
SESSIONCLAUSE=J-33
SESSIONCLAUSE=J-34
SESSIONCLAUSE=J-36
SESSIONCLAUSE=J-37
SESSIONCLAUSE=J-38
SESSIONCLAUSE=L-4
SESSIONCLAUSE=L-5
SESSIONCLAUSE=L-8
SESSIONCLAUSE=L-9
SESSIONCLAUSE=L-10
SESSIONCLAUSE=L-11
SESSIONCLAUSE=L-12
SESSIONCLAUSE=L-13
SESSIONCLAUSE=L-14
SESSIONCLAUSE=L-15
SESSIONCLAUSE=N-1
SESSIONCLAUSE=N-2
SESSIONCLAUSE=N-3
SESSIONCLAUSE=N-4
SESSIONCLAUSE=N-5
SESSIONCLAUSE=O-1
SESSIONCLAUSE=O-2
SESSIONCLAUSE=O-3
SESSIONCLAUSE=P-1
SESSIONCLAUSE=P-2
SESSIONCLAUSE=P-3
SESSIONCLAUSE=P-4
SESSIONCLAUSE=P-5
SESSIONCLAUSE=Q-1
SESSIONCLAUSE=Q-2
SESSIONCLAUSE=Q-3
SESSIONCLAUSE=Q-4
SESSIONCLAUSE=R-4
SESSIONCLAUSE=R-5
SESSIONCLAUSE=R-6
SESSIONCLAUSE=R-7
SESSIONCLAUSE=R-8
SESSIONCLAUSE=R-9
SESSIONCLAUSE=R-10
SESSIONCLAUSE=R-11
SESSIONCLAUSE=R-12
SESSIONCLAUSE=S-2
SESSIONCLAUSE=S-4
SESSIONCLAUSE=S-6
SESSIONCLAUSE=S-7
SESSIONCLAUSE=T-1
SESSIONCLAUSE=T-2
SESSIONCLAUSE=T-3
SESSIONCLAUSE=T-4
SESSIONCLAUSE=T-5
SESSIONCLAUSE=T-6
SESSIONCLAUSE=T-7
SESSIONCLAUSE=V-1
SESSIONCLAUSE=V-2
SESSIONCLAUSE=V-4
SESSIONCLAUSE=V-5
SESSIONCLAUSE=V-6
SESSIONCLAUSE=V-7
SESSIONCLAUSE=V-8
SESSIONCLAUSE=V-9
SESSIONCLAUSE=W-3
SESSIONCLAUSE=W-5
SESSIONCLAUSE=W-6
SESSIONCLAUSE=W-8
SESSIONCLAUSE=W-11
SESSIONCLAUSE=W-12
SESSIONCLAUSE=W-13
<!-- SESSIONCLAUSE:END -->

`SESSIONCLAUSE` 블록은 세션 지시가 드는 규율 조항의 목록을 값으로 고정하고, 그 목록이 원장에서
유도되는 살아 있는 조항과 양방향으로 맞는지 보는 검사가 읽는다. `SESSIONCLAUSE_SERIES` 는
유니버스에 드는 계열이며, 구멍과 미결의 ID 가 같은 꼴을 쓰므로 그 둘을 빼는 자리가 그것이다.
세션 지시는 리포에 없어 검사의 대상이 아니고, 이 블록이 그 문서의 거울이 되는 것은 사람이 지킨다.
**전문을 고치는 회차의 커밋이 이 블록과 그 이름을 드는 원장 항목을 함께 고치므로 둘이 따로 서지 않는다.**

**이 블록이 §5 가 아니라 파일 말미에 서는 것은 블록을 말미에 덧붙이는 관례의 결과다.** §7 의
예약 낱말과 무관하며 `EXCL` 블록이 §7-2-1 에 서는 것과 같은 형이다. §5 머리말이 드는 것은
그 절 안의 블록이므로 이 블록과 `EXCL` 은 거기에 들지 않는다.

<!-- INVENTORYMARK:BEGIN -->
INVENTORYMARK_AGGREGATE=<!-- INVENTORY-AGGREGATE -->
INVENTORYMARK_CITED=지목 참조
INVENTORYMARK_UNREAD=미추출
<!-- INVENTORYMARK:END -->

**`INVENTORYMARK` 블록은 검사 53 과 54 와 61 이 읽는다.** 첫 줄이 집계 절의 계수 표를 구성원 행의
유니버스에서 빼는 마커이고, 뒤의 두 줄이 비고 칸에 드는 표지의 낱말이다. **블록이 비어 있으면 그
검사가 통과시키지 않는다.** 표지의 낱말을 바꾸는 회차가 이 블록과 인벤토리의 실물을 함께 고친다.

**번호는 이 블록이 들지 않는다.** 그 꼴의 정본이 검증 스크립트의 함수에 있고 그 함수를 두 검사가
공유하므로, 블록이 그 꼴을 전사하면 한쪽을 고칠 때 다른 쪽이 조용히 낡는다.


**`QUEUEMARK` 블록은 검사 58 이 읽는다.** 첫 줄이 지목 참조 대기 표의 절 제목이고 뒤의 두 줄이
그 표의 비고 칸에 드는 표지의 낱말이다. **블록이 비어 있으면 그 검사가 통과시키지 않는다.**
표지의 낱말을 바꾸는 회차가 이 블록과 그 표의 실물을 함께 고친다.

<!-- QUEUEMARK:BEGIN -->
QUEUEMARK_SECTION=## 1. 지목 참조 대기 (S-7)
QUEUEMARK_WAITING=대기
QUEUEMARK_SOURCED=조달
QUEUEMARK_SPENT=소진
<!-- QUEUEMARK:END -->

**대기 표지를 든 행의 계수는 이 블록이 들지 않고 집행이 심는다.** 그 값은 그 검사가 처음 설 때
그 검사 자신이 낸 것이어야 하며, 결정 세션이 그것을 미리 적으면 블록과 탐지기가 다른 코드에서
나와 둘이 갈릴 수 있다. **이 블록이 파일 말미에 서는 것은 블록을 말미에 덧붙이는 관례의
결과다.**

## 8. 규율 문서의 팽창 지표

**세션 지시와 그 부록이 요구 단위의 상한을 넘는 바이트와 팽창의 갈래별 바이트를 아래 블록이
든다.** 상한은 한 요구를 다루는 문단이 셋을 넘거나 그 바이트가 삼천을 넘는 것이고, 갈래는 재는
꼴을 드는 구현 몫과 사유를 드는 몫과 앞 조항의 적용 범위를 고치는 보강 몫이다. **적발을 영으로
요구하지 않고 줄어드는 방향으로만 움직일 것을 요구하며, 지표는 요구 단위의 계수가 아니라 그
바이트다.** 요구의 단위를 세우는 조작이 단위의 수를 늘리므로 계수로 재면 그 조작이 적발된다.

**그 유니버스가 리포 밖에 있으므로 검증 설비가 이 값을 쓰지 않는다.** 세션 지시와 부록이 프로젝트
디렉터리에 살고 리포에 들어가지 않으므로 그 대조는 결정 세션이 `scripts/ruledoc.py` 로 돌리고 그
결과를 그 회차의 종료 문서가 적는다. **이 블록은 그 대조의 좌변을 리포 안에 남기는 자리이고 검사의
입력이 아니다.**

**요구 단위의 상한을 재는 탐지의 유니버스에서 열거를 드는 절을 뺀다.** 판별선은 그 절이 요구를
드는가 열거를 드는가이며, 그 가름을 그 절의 항이 식별자를 머리로 두는지로 유도한다. 확정 결정과
술어 규약과 문서의 성격과 미결을 드는 절이 그 부류이고 한 항이 한 결정이거나 한 술어여서 합칠
상대가 없다. **항을 목록의 꼴로만 받지 않고 표의 행도 받는다.** 한 행이 한 조항의 탐지를 드는
위반 탐지 표가 그래서 그 부류에 들며, 받지 않으면 그 절 전량이 한 단위로 서서 상한을 넘고 행을
더하는 조작이 처방 없이 적발된다.

<!-- RULEDOC:BEGIN -->
RULEDOC_OVER_BYTES_SI=3436
RULEDOC_OVER_BYTES_APPENDIX=0
RULEDOC_IMPL_BYTES_SI=0
RULEDOC_REASON_BYTES_SI=0
RULEDOC_REINFORCE_BYTES_SI=0
RULEDOC_IMPL_BYTES_APPENDIX=0
RULEDOC_REASON_BYTES_APPENDIX=0
RULEDOC_REINFORCE_BYTES_APPENDIX=0
<!-- RULEDOC:END -->

**이 절을 고칠 때.** 그 값을 손으로 적지 않고 그 탐지를 돌려 받으며, 탐지의 꼴을 바꾸는 회차가 이
블록을 함께 고쳐 그 변경이 의식적 결정으로 서게 한다. **값이 늘면 그 회차가 그 사유를 종료 문서에
적는다.** **규율 문서의 전문을 고치는 회차의 커밋이 이 블록을 그 측정기가 낸 값으로 고친다.**
움직이지 않는 칸도 그 출력에서 함께 옮겨 움직인 칸과 움직이지 않은 칸이 그 자리에서 갈린다.

**그 측정기의 소스가 `scripts/ruledoc.py` 에 서고 결정 세션이 그것을 불러 돌린다.** 꼴을 규율 문서의
산문으로 적어 두는 길을 먼저 썼으나 **그 산문만으로 세운 측정기가 이 블록의 값과 세 회차에 걸쳐
갈렸으므로** 그 길이 다음 회차가 같은 것을 재게 하지 못한다는 것이 실측으로 섰다. 회차를 건너 쓰는
결정 세션의 설비를 리포의 `scripts/` 에 두는 길의 선례가 이 측정기이며, 회의록을 읽는 설비와 작업
파일을 고치는 설비와 전사의 대조가 그 뒤에 같은 자리에 섰다.

**그 모듈을 검증 설비가 부르지 않는다.** 유니버스가 리포 밖에 있어 선언된 단계로 세울 수 없으므로
결정 세션이 그 두 문서의 경로를 인자로 주어 직접 부르며, 첫 인자가 세션 지시의 경로이고 둘째
인자가 부록의 경로다.

## 9. 모듈 탐색 환경의 변수 이름

**빌드 도구가 더하거나 바꾸는 환경 변수의 이름을 아래 블록이 든다.** `scripts/vrun.py` 의
`step11-leanenv` 가 그 환경을 한 번 들여 뒤의 단계가 Lean 을 직접 부르게 하고, 그 이름의
집합을 이 블록과 맞대어 늘거나 줄면 보고로 낸다. **실패시키지 않는다.** 그 집합이 빌드 도구의
판과 의존 묶음이 정하는 것이어서 환경마다 갈릴 수 있기 때문이다. 들인 환경이 빌드 도구가
세우던 것과 같은지는 그 단계의 둘째 축이 같은 파일을 두 길로 돌려 출력을 바이트로 맞대어
재고 갈리면 실패시킨다. **블록을 읽지 못한 것만 그 단계가 실패로 센다.**

**이 값은 그 검사가 처음 설 때 그 검사 자신이 낸 것으로 심는다.** 결정 세션의 환경에서 잰 값이
집행의 환경과 갈릴 수 있으므로 결정 세션이 그 값을 미리 적지 않는다. **셸이 마지막 인자를 담는
자리는 그 집합에서 뺀다.** 호출마다 달라져 그 집합의 안정을 깨뜨린다.

<!-- LEANENV:BEGIN -->
LEANENV_VAR=ELAN
LEANENV_VAR=ELAN_HOME
LEANENV_VAR=ELAN_TOOLCHAIN
LEANENV_VAR=LAKE
LEANENV_VAR=LAKE_ARTIFACT_CACHE
LEANENV_VAR=LAKE_CACHE_DIR
LEANENV_VAR=LAKE_CONFIG
LEANENV_VAR=LAKE_HOME
LEANENV_VAR=LAKE_NO_CACHE
LEANENV_VAR=LAKE_PKG_URL_MAP
LEANENV_VAR=LAKE_RESTORE_ARTIFACTS
LEANENV_VAR=LD_LIBRARY_PATH
LEANENV_VAR=LEAN
LEANENV_VAR=LEAN_AR
LEANENV_VAR=LEAN_GITHASH
LEANENV_VAR=LEAN_PATH
LEANENV_VAR=LEAN_RECURSION_COUNT
LEANENV_VAR=LEAN_SRC_PATH
LEANENV_VAR=LEAN_SYSROOT
LEANENV_VAR=PATH
<!-- LEANENV:END -->

블록에 이름을 더하거나 뺄 때는 그 변수가 Lean 의 동작에 걸리는지를 함께 본다.

## 10. 층별 금지

**층별 금지 표의 정본이 이 절이다.** `scripts/vrun.py` 의 `step8-layertype` 과 `step3-forbidden` 이
이 표를 집행하며 디렉터리가 층을 결정한다.

| 층 | 금지 |
|---|---|
| `Glossary/` | 성질을 갖는 정의, 수치 타입 |
| `Definition/` | `ℚ` `ℤ` `ℝ` 등 구체 수 타입 (`ℕ` 시점 인덱스만 예외) |
| `Accounting/` | `ℝ`. `ℚ` 는 사유를 docstring 에 적지 않고 도입 금지 |
| `Observation/` | 수치 리터럴, 수 타입 |

정의층의 `ℕ` 은 L-13 의 명시적 예외이므로 잡지 않고, 회계층의 `ℚ` 는 L-15 의 판정이 docstring 의
사유를 읽어야 서므로 실패가 아니라 보고로 낸다. `ℝ` 기호는 `step3-forbidden` 이 동학층 밖의 네 자리
전부에서 보고 영문명 `Real` 은 `step8-layertype` 이 잡는다. 회계층 아래의 `Accounting/Rat/` 는 `ℚ` 를
쓰는 파일의 자리이며 그 공리 기준선을 정수 기준선과 차분하지 않는다. 동학층은 이 표에 들지 않는다.

## 11. 검증 경과의 기준점

**변이 검사와 논리 결합 변이의 경과를 맞대는 기준점의 정본이 이 절이다.** 커밋 `abe8290` 에서 지속적
통합이 낸 단계별 경과를 기준점으로 둔다. 결정 세션은 페이즈를 닫는 자리에서 앞 페이즈의 마지막 커밋의
CI 경과를 이 값과 맞대며, 두 단계의 경과 합이 이 절의 합의 두 배를 넘으면 그 원인을 잰다. 결정 세션의
환경에서 잰 경과는 환경이 달라 이 값과 맞대지 않는다. 검증 스크립트는 이 절을 읽지 않으므로 기계 판독
블록을 두지 않는다.

| 단계 | 경과 |
|---|---|
| `step5-mutation` | 74.9초 |
| `step10-clausemut` | 52.3초 |
| 두 단계의 합 | 127.2초 |

값은 CI 실행 46829108647 의 작업 로그에서 `[elapsed:<단계 id>]` 줄을 뽑은 것이다. 그 러너의 이미지는
ubuntu-26.04 의 20261122.9.1 판이고, 같은 로그에서 전량 재빌드 `step2-build` 는 56.5초였다.

**기준점을 옮긴 사유.** 앞 기준점은 두 단계의 사본을 수입이 같은 원본끼리 묶어 재는 일괄 처리기를 세운
커밋 `192e9a9` 에서 CI 실행 45715828327 이 낸 38.7초와 23.2초와 그 합 61.9초였다. 그 러너의 이미지는
ubuntu-26.04 의 20261116.202.1 판이고 전량 재빌드는 38.0초였으며, 그 커밋 앞의 커밋 `4cb3b4f` 를 잰 CI
실행 45632898757 에서는 같은 두 단계가 175.5초와 75.6초였다. `abe8290` 의 합이 그 두 배를 넘어 원인을
재니, 변이 검사의 대상이 432 에서 532 로, 논리 결합 변이의 대상이 192 에서 228 로 늘고 대상마다 딛는
파일이 길어진 몫과 러너의 차이로 섰으며 일괄 처리기의 퇴행은 아니었다. 기준점을 그대로 두면 페이즈마다
같은 원인을 다시 재게 되어 이 절이 일괄 처리기의 퇴행을 가려 내는 자리로 쓰이지 못하므로, 원인을 잰 판인
`abe8290` 의 실행으로 옮긴다. 그 실행의 전량 재빌드가 `structure1-9` 의 세 실행이 낸 52.9초부터
56.5초까지의 범위 안에 있어 지금의 러너를 대표한다.

## 12. 원장 고정점

**원장 네 레지스터의 지난 항목이 그대로인지를 재는 고정점의 정본이 이 절의 블록이다.** 한 줄이 레지스터
하나의 이름과 항목의 수와 마지막 항목의 닫는 괄호까지인 접두의 바이트 길이와 그 접두의 sha256 앞 열두
자를 세로 막대로 갈라 든다. 원장 검증기의 검사 64 가 지금 파일의 같은 접두를 해시해 이 값과 맞대고,
그 해시가 다르거나 접두의 마지막 바이트가 닫는 괄호가 아니거나 항목이 그 수보다 적으면 실패시킨다.
접두 뒤에 덧붙은 항목은 재지 않으므로 덧붙임은 실패로 서지 않는다.

**이 블록을 고치는 자리는 `scripts/ledger_append.py` 하나다.** 그 설비는 옛 고정점이 서는지와 대상
레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에만 항목을 덧붙이고 그 레지스터의 줄을 다시
심는다. 손으로 고치면 검사의 입력 블록을 고치는 결정이 되며 그 값이 앞 항목의 변경을 덮을 수 있다.
설비를 거치지 않은 덧붙임을 받아들일 때는 그 설비의 다시 심기 모드가 접두가 그대로임을 단언한 뒤에
수를 옮긴다. 처음 값은 이 블록이 설 때 그 설비의 처음 심기 모드가 그때의 네 파일에서 심었다.

<!-- LEDGERFIX:BEGIN -->
LEDGERFIX=decisions|3754|4461638|be1ca1ea8c45
LEDGERFIX=deferred|292|391433|0ef239568e01
LEDGERFIX=retirements|405|622467|19cfe8561ecc
LEDGERFIX=rejected|961|1154978|d33aaac6e3e6
<!-- LEDGERFIX:END -->

## 13. 면제의 등록

**검증 설비가 검사의 대상에서 정해진 사유로 빼는 자리의 정본이 이 절의 블록이다.** `EXEMPT_REASON` 줄이
사유의 어휘를 들고, `EXEMPT` 줄이 면제 하나의 이름과 그 면제가 서는 검사의 번호와 사유를 세로 막대로
갈라 든다. 검사의 번호가 여럿이면 가운뎃점으로 잇는다. 원장 검증기의 코드는 공용 설비의 `exempt` 에
등록된 이름을 주어서만 면제하며, 등록되지 않은 이름을 주면 그 자리에서 터진다. 검사 65 가 코드가 쓰는
이름과 이 블록의 이름을 양방향으로 맞대고, 이름마다 경계 안쪽에서 잡히지 않는 음성 대조 항과 바깥쪽에서
잡히는 항이 그 이름의 검사를 겨누는지를 잰다.

**면제를 더하거나 고치는 것은 결정이다.** 블록을 고치지 않고는 면제를 늘릴 수 없게 두어 면제가 조용히
넓어지지 못하게 한다. 환경 변수 `VERIFY_EXEMPT_OFF` 가 이름을 들면 그 면제가 서지 않으며, 음성 대조의
하네스가 그 변수로 면제를 하나씩 끈 사본의 적발 증가를 낸다. 그 변수는 끄는 쪽으로만 움직이므로 검사를
느슨하게 만들 수 없다.

<!-- EXEMPT:BEGIN -->
EXEMPT_REASON=소급하지 않음
EXEMPT_REASON=구조상 요구를 채울 수 없음
EXEMPT_REASON=명시한 목록이나 선언
EXEMPT_REASON=리포 안에서 열림을 보이는 문면의 표지
EXEMPT_REASON=허용 오차
EXEMPT=날짜|23|소급하지 않음
EXEMPT=첫 적재 related|23|구조상 요구를 채울 수 없음
EXEMPT=첫 적재 발화|31|구조상 요구를 채울 수 없음
EXEMPT=폐기 레코드|10·23|구조상 요구를 채울 수 없음
EXEMPT=폐기된 이연|16·17·18·31·52|구조상 요구를 채울 수 없음
EXEMPT=폐기 지목 선언|24|명시한 목록이나 선언
EXEMPT=R-11 면제 목록|41|명시한 목록이나 선언
EXEMPT=출처 표지|41|명시한 목록이나 선언
EXEMPT=리포 안 문서 이름|41|리포 안에서 열림을 보이는 문면의 표지
EXEMPT=추출 기록 번호|41|리포 안에서 열림을 보이는 문면의 표지
EXEMPT=추출 기록 파일 이름|41|리포 안에서 열림을 보이는 문면의 표지
EXEMPT=자기 절 제목|41|리포 안에서 열림을 보이는 문면의 표지
EXEMPT=원장 네 파일|41|구조상 요구를 채울 수 없음
EXEMPT=역사 기록|10|소급하지 않음
EXEMPT=메타 층 표지|14|구조상 요구를 채울 수 없음
EXEMPT=폐기된 항목 자신의 지목|10|구조상 요구를 채울 수 없음
EXEMPT=폐기 전 지목|10|소급하지 않음
EXEMPT=점 꼴 지목|48·49|구조상 요구를 채울 수 없음
EXEMPT=조달처 경계|48|소급하지 않음
EXEMPT=머리말 경계|33·34·75·76|소급하지 않음
EXEMPT=닫힌 아크|45|소급하지 않음
EXEMPT=제목 유사도 문턱|50|허용 오차
EXEMPT=D-2 소급 목록|75|소급하지 않음
EXEMPT=선행 등록 경계|77|소급하지 않음
EXEMPT=V-4 소급 목록|78|소급하지 않음
EXEMPT=지목 없는 기록 목록|49|명시한 목록이나 선언
<!-- EXEMPT:END -->

---

## 14. 구멍 등재 구절의 계수 (R-7)

<!-- HOLECLAIM:BEGIN -->
HOLECLAIM_UNCITED=0
<!-- HOLECLAIM:END -->

`HOLECLAIM` 블록은 형식층 파일의 주석 블록에서 결손이 구멍으로 등재되었거나 남아 있다고 적는 구절이 선 문단 가운데
살아 있는 이연 항목의 번호를 들지 않은 문단의 수를 상한으로 든다. 그 구절이 번호를 들지 않으면 구멍이
폐기되어도 폐기된 번호를 산 것처럼 드는 자리를 재는 검사가 그 문면을 보지 못하고, 그 문면이 구조의 지금
상태와 어긋난 채 남는다. **그 값은 줄어들 수 있고 늘어날 수 없다.** 줄어드는 것은 그 문단이 번호를 들거나
지금의 상태로 고쳐진 것이고, 늘어나는 것은 번호 없는 구절이 새로 선 것이다. **그 값을 고쳐 통과시키지
않는다.** 그 값은 이 블록을 읽는 검사가 처음 설 때 그 검사 자신이 낸 것이다. 폐기된 번호를 든 문단은
계수와 별개로 실패다.

---

## 15. 기본 simp 집합에 닿는 전술 (C-9)

`DEFAULTSIMP` 블록은 핀된 판에서 기본 simp 집합에 닿는 전술의 이름과 그 집합을 피하는 꼴을 든다.
원장 검증기의 검사 72 가 읽고, 정의층과 회계층과 관측층에서 그 이름에 물음표와 느낌표와 퍼센트가 붙은
꼴을 함께 찾으며 example 도 대상이다. 피하는 꼴은 넷이다. `only` 는 이름 뒤의 설정 괄호와 더하기와
빼기의 설정을 지나 only 가 서는 것이고, `disch` 는 방출기를 따로 주는 괄호가 서는 것이며, `nosimp` 는
설정이 simp 를 끄는 것이고, `none` 은 피하는 꼴이 없는 것이다.

**목록은 핀된 소스에서 잰 값이다.** 기본 집합을 문맥에 넣는 함수와 그 함수를 부르는 문맥 구성 함수의
호출부를 찾고, 그 호출부를 정교화로 쓰는 전술 구문과 그 구문을 전술 인용으로 펼치는 전술을 한 단계 더
따라가 모았다. 그래서 그보다 깊은 사슬로 닿는 전술과 종료 증명처럼 소스에 이름이 서지 않는 전술은 이
목록 밖에 남을 수 있다. 핀을 갱신하면 새 핀의 소스에서 다시 잰다.

**이름이 형식층의 식별자와 같은 전술은 블록에 두지 않는다.** 검사가 낱말로 재므로 그 식별자가 거짓
양성으로 서기 때문이다. `bound` 가 그 자리이며, 그 규칙 집합의 norm_num 규칙이 기본 집합에 닿으나
정의층의 한 생성자와 이름이 같다.

<!-- DEFAULTSIMP:BEGIN -->
DEFAULTSIMP=simp|only
DEFAULTSIMP=simp_all|only
DEFAULTSIMP=dsimp|only
DEFAULTSIMP=simpa|only
DEFAULTSIMP=simp_arith|only
DEFAULTSIMP=simp_all_arith|only
DEFAULTSIMP=norm_num|only
DEFAULTSIMP=simp_intro|only
DEFAULTSIMP=bdsimp|only
DEFAULTSIMP=field_simp|disch
DEFAULTSIMP=field|disch
DEFAULTSIMP=aesop|nosimp
DEFAULTSIMP=linarith|none
DEFAULTSIMP=nlinarith|none
DEFAULTSIMP=cancel_denoms|none
DEFAULTSIMP=nontriviality|none
DEFAULTSIMP=compute_degree|none
DEFAULTSIMP=continuity|none
DEFAULTSIMP=measurability|none
DEFAULTSIMP=cfc_tac|none
DEFAULTSIMP=cfc_cont_tac|none
DEFAULTSIMP=cfc_zero_tac|none
<!-- DEFAULTSIMP:END -->

---

## 16. 용어집의 관계 (V-2)

`RELATIONS` 블록은 용어집의 관계 타입의 이름과 V-2 가 허용하는 관계 넷의 생성자 이름을 든다. 원장
검증기의 검사 71 이 읽고, 그 타입의 생성자 집합을 이 블록과 양방향으로 맞대며 그 밖의 귀납 타입이 인자를
받는 생성자를 들면 실패시킨다. 관계의 이름은 V-2 가 고정한 값이고, 관계 타입의 이름은 용어집 파일의
선언이 정한다.

<!-- RELATIONS:BEGIN -->
RELATION_TYPE=ConceptRel
RELATION=refines
RELATION=excludes
RELATION=partitions
RELATION=measuredBy
<!-- RELATIONS:END -->

---

## 17. 시점에 따라 변하지 않는 정의층 구조체 (L-13)

`TIMELESS` 블록은 시점에 놓이지 않아도 되는 정의층 구조체의 전체 이름과 그 사유를 든다. 검증 스크립트의
`step12-declshape` 단계가 읽는다. 그 단계는 정의층 구조체마다 족의 공역과 그 성분과 자연수 필드와 시점 함수와
묶음과 유도 가운데 어느 꼴로 시점에 놓였는지를 재고, 어느 꼴로도 놓이지 않은 구조체가 이 블록에 없으면
실패시킨다. 블록이 든 이름이 정의층 구조체가 아니거나 이미 시점에 놓였어도 실패시킨다. 이 블록의 선언은 L-13
의 요구가 드는 판정 조건이며 면제가 아니다.

사유는 그 대상이 시점에 매이지 않는 까닭을 한 구절로 든다. 한 건의 문면이나 한 건의 대응을 드는 구조는 그
건의 시점이 그 건에 붙으므로 이 블록에 들고, 시점에 따라 바뀌는 것은 그 건을 담는 족이나 그 건의 가치가 든다.

<!-- TIMELESS:BEGIN -->
TIMELESS=CrisisFramework.Definition.DecisionUnit|노드의 정체이며 그 구성원이 시점에 따라 바뀌는 것은 노드 족이 든다
TIMELESS=CrisisFramework.Definition.NondocumentaryCondition|신용장 한 건의 조건이어서 그 건의 시점이 그 건에 붙는다
TIMELESS=CrisisFramework.Definition.Presentation|서류의 제시 한 건이어서 그 건의 시점이 그 건에 붙는다
TIMELESS=CrisisFramework.Definition.ShareArith|몫의 판정에 쓰는 산술의 해석이어서 수 체계의 뜻이 시점에 매이지 않는다
TIMELESS=CrisisFramework.Definition.TradeFinanceLink|청구권과 교역 한 건씩의 대응이어서 그 건의 시점이 그 건에 붙는다
TIMELESS=CrisisFramework.Definition.TradeTerms|교역 한 건의 결제 조건이며 송장 통화를 시점 족으로 여는 안을 그 문서화 문면이 기각했다
<!-- TIMELESS:END -->

## 18. 문서화 문면의 요구에서 소급하지 않는 목록과 선행 등록의 경계 (D-2 · D-7 · V-4)

`D2LEGACY` 블록은 머리말의 경계 안에서 정리가 아니고 witness 도 상수 족 함수도 아닌 선언 가운데 D-2 의 세 항목을
다 들지 않는 받은 판의 선언을 전체 이름과 사유로 든다. 원장 검증기의 검사 75 가 읽고 그 이름을 소급하지 않음의
면제로 빼며, 블록이 든 선언이 세 항목을 다 들게 되면 그 줄을 걷으라고 실패시킨다. **이 블록의 줄은 줄어들 수만
있다.** 이름은 형식층의 최상위 이름공간을 뗀 꼴이다.

`PREREG` 블록은 D-7 의 선행 등록 판정 문단을 요구하는 경계를 든다. 검사 77 이 읽고, 그 번호 이상의 `DD:` 표지를
가진 형식층의 구조체와 귀납 타입마다 판정 문단 하나를 요구한다. 경계는 그 요구를 세운 결정의 번호다.

`V4LEGACY` 블록은 조달처 줄을 들지 않는 V-4 사례 문단을 가진 받은 판의 분할을 생성자 이름으로 든다. 검사 78 이
읽고 그 분할을 소급하지 않음의 면제로 빼며, 블록이 든 분할의 사례 문단이 조달처 줄을 들게 되면 그 줄을 걷으라고
실패시킨다. **이 블록의 줄도 줄어들 수만 있다.**

<!-- D2LEGACY:BEGIN -->
D2LEGACY=Definition.ExtCheck.ext|외생 확인의 두 생성자에서 신호의 색인을 꺼내는 보조 함수이며 witness 도 상수 족 함수도 아니다
D2LEGACY=Observation.transparentChannels|판정 정리가 입력으로 쓰는 증거 배치이나 witness 의 표지를 들지 않는다
D2LEGACY=Observation.opaqueChannels|판정 정리가 입력으로 쓰는 증거 배치이나 witness 의 표지를 들지 않는다
D2LEGACY=Observation.onlyPairChannels|판정 정리가 입력으로 쓰는 증거 배치이나 witness 의 표지를 들지 않는다
D2LEGACY=Observation.onlyOnlendingChannels|판정 정리가 입력으로 쓰는 증거 배치이나 witness 의 표지를 들지 않는다
D2LEGACY=Observation.sampleLine|판정 정리가 입력으로 쓰는 증거 배치이나 witness 의 표지를 들지 않는다
D2LEGACY=Observation.noOnlending|판정 정리가 입력으로 쓰는 증거 배치이나 witness 의 표지를 들지 않는다
<!-- D2LEGACY:END -->

<!-- PREREG:BEGIN -->
PREREG_SINCE=5237
<!-- PREREG:END -->

<!-- V4LEGACY:BEGIN -->
V4LEGACY=signal
V4LEGACY=tradePaymentMethod
V4LEGACY=pledgeableAsset
V4LEGACY=moneyness
V4LEGACY=pledge
V4LEGACY=assetPartitionRegime
<!-- V4LEGACY:END -->

## 19. 지목할 선언이 없는 추출 기록 (N-1)

`UNPOINTED` 블록은 어느 형식층 문서화 문면도 지목하지 않는 추출 기록을 번호와 지목할 선언이 없는 사유로 든다.
줄의 꼴은 `UNPOINTED=E-<번호>|<사유>` 이며 한 줄이 기록 하나를 든다. 원장 검증기의 검사 49 가 읽고, 추출 기록마다
형식층 문서화 문면의 지목이 서거나 이 블록의 줄이 서야 통과시킨다. 블록이 든 기록이 지목을 받으면 그 줄을 걷으라고
실패시키고, 블록이 든 번호의 기록이 없어도 실패시킨다. 블록이 든 기록을 빼는 자리는 명시한 목록의 면제이며 면제의
등록 절이 그 이름을 든다.

**지목은 그 문면이 그 기록의 절에 그대로 서는 자리에만 세운다.** 검사를 통과시키려고 지목을 세우지 않으며, 형식층이
그 기록의 구조를 담지 않았으면 그 사유를 이 블록에 적는다. 그래서 이 블록의 줄은 늘 수도 줄 수도 있고 비어 있는
블록도 받는다. 소급하지 않는 목록과 달리 새 기록이 형식화되지 않은 채 들어오는 것이 정상이기 때문이다.

<!-- UNPOINTED:BEGIN -->
UNPOINTED=E-135|형식층의 어느 선언도 이 기록의 구조를 딛지 않는다. 담보 과제의 노트북이 넓힘의 날짜와 범주를 이 기록에서 받고, 관측층의 적격담보 공시 경로는 이 기록으로 칸이 바뀌지 않는다
<!-- UNPOINTED:END -->

## 20. 공유 작성 블록과 작성 규칙의 값

**세션 지시의 공유 작성 블록을 `CLAUDE.md` 가 같은 바이트로 들고 이 절의 `WRITINGHASH` 블록이 그 sha256 을 든다.**
블록은 시작 표지 줄의 다음 줄부터 끝 표지 줄의 앞 개행까지의 바이트이며, 원장 검증기의 검사 79 가 `CLAUDE.md` 의
블록을 이 값과 맞댄다. 블록의 정본이 리포 밖의 세션 지시이므로 이 값을 손으로 적지 않고 결정 세션의 설비
`scripts/writingblock.py` 가 블록을 옮기면서 함께 심는다.

<!-- WRITINGHASH:BEGIN -->
WRITINGHASH_SHA256=61c4eb70b49e387d2890d278b835fb23b9c41ea10dc652dbe3a5474b0fd672eb
<!-- WRITINGHASH:END -->

**아래 네 블록은 공유 작성 블록이 지목하는 작성 규칙의 값이다.** 통제 어휘와 감시 목록과 철자의 쌍과 고정 꼴의 표를
들며, 영어 문면을 재는 린트가 서기 전까지는 결정 세션과 에이전트가 읽는 값이고 검사의 입력이 아니다. 린트가 서면 그
린트가 이 블록을 읽고, 그 린트는 기존 문면 전량에서 꼴에 맞는 문면을 하나도 적발하지 않음을 보인 뒤에만 실패를 건다.
**블록의 문면은 영어이고 이 절의 산문은 한국어다.** 값 정본의 산문이 한국어인 관례를 따른다.

<!-- VOCAB:BEGIN -->
| Korean | English | Part of speech | Definition | Not used for it | Origin of the English term |
|---|---|---|---|---|---|
| 원장 | ledger | n. | the append-only record in docs/decisions/ that holds decisions, deferred items, rejected candidates and retirements | log, registry | new; 장부 takes "book", so "ledger" names only this record |
| 장부 | book | n. | an accounting record of one kind of claim, as in ownership book and collateral book | ledger | new |
| 레지스터 | register | n. | one of the four ledger files | | the file names decisions, deferred, rejected and retirements |
| 갈래 | target register | n. | the register in which the entry of a ruling is written, or none | kind, category | new; scripts/minutes.py calls the list KINDS, and "kind" is the origin.kind field of a ledger entry |
| 거처 | locus (plural loci) | n. | the document or file where a rule or a ruling takes effect | home, location | new; scripts/minutes.py calls the list HOMES, and "home" has senses in finance |
| 낙착 | ruling | n. | a settled point in the minutes, written as 낙착-N-(n) | decision, resolution | new; "decision" names a register and "resolution" names 해소; a court's decision is a judgment, and the phrasal verb "rule out" is written as "exclude" |
| 화두 | topic | n. | a question raised in the minutes, written as 화두-N | issue | new; "issue" suggests a GitHub issue |
| 미전사분 | untranscribed ruling | n. | a ruling whose register entry is not yet in the ledger | | new |
| 전사 (원장) | transcribe | v. | to carry a ruling into a ledger entry | copy | new |
| 전사 (값) | copy by hand | v. | to write a value by hand instead of deriving it from its source | transcribe | new |
| 실측 (명령) | command output | n. | a value obtained by actually running a command, recorded with the command, the tool version, the scope and the fingerprint of the environment; running a notebook counts as running a command | measurement, observation | new; "measurement" names the grades of T-7, and an "observation" is a row of data in statistics |
| 유니버스 | scope | n. | the set of items that a count, a check or a cross-check ranges over | universe, population | new; "universe" is a Lean term |
| 폐기 (원장) | retirement | n. | a ledger record that withdraws an entry without changing it | deletion, removal | retirements.json |
| 폐기 (작업) | discard | v. | to drop uncommitted changes or unsent drafts | retire | new |
| 아크 / 페이즈 / 패치 | arc / phase / patch | n. | the work units and the plan changes in docs/arcs.json | | the keys arcs, phases and patches of docs/arcs.json |
| 판별선 | discriminator | n. | the single question that bounds an arc | criterion | the field discriminator of docs/arcs.json |
| 회차 | round | n. | the work of one decision session within a phase | iteration | new |
| 구멍 | hole | n. | a point where formalization stops because a needed definition does not exist; written "definitional hole" at its first use in modes P and B | gap, lacuna | the field holes of docs/arcs.json |
| 빈틈 | coverage gap | n. | a case that a check does not cover | hole | new |
| 누락 | omission | n. | something missing from a document | hole, gap | new |
| 정의 공백 | definition gap | n. | the state of a CQ whose measurand is not yet defined | | new |
| 해소 | resolve / resolution | v. / n. | the end of a hole through a decision | close | the field resolves of a decision entry |
| 처분 | disposition | n. | what happens to a hole or a CQ at a gate | | the field cq_disposition of a decision entry |
| 재개 트리거 | reopen trigger | n. | the condition under which a deferred item is taken up again | | the field reopen_when of a deferred entry |
| 지목 | pointer / point to | n. / v. | a reference from one text to a place in another | link | the block POINTER |
| 영구 문면 | permanent text | n. | text that stays in the repository and is not rewritten, such as commit messages, ledger entries, phase closures and docstrings | | new |
| 소진 문서 | ephemeral document | n. | a document outside the repository that is archived when its phase ends | temporary file | the block POINTER |
| 미포착 / 유령 | miss / ghost | n. | in a cross-check, a left item with no match on the right / a right item with no match on the left | | the block MIRROR; "miss" is new |
| 배제 사례 | excluded case | n. | a real historical case that a definition excludes (D-3) | counterexample | the block EXCL |
| 조달처 | provenance line | n. | the line that names the extraction record behind an excluded case | source line | new; "source" is reserved for data sources |
| 정본 | canonical copy / canonical | n. / adj. | the one place whose content wins when copies diverge | source of truth | new |
| 문면 | wording | n. | the literal text of a clause, an entry or a docstring | phrasing | new |
| 어긋남 | divergence | n. | a difference between two things that are meant to agree | mismatch, discrepancy, inconsistency | new; "mismatch" is reserved for currency and maturity mismatch, and "inconsistency" for logic |
| 대조 | cross-check | n. / v. | a comparison of two lists or values that reports each difference | reconciliation | new; "reconciliation" is an accounting term |
| 기준선 | axiom baseline | n. | the #print axioms output that A-6 compares a layer against | baseline (alone) | A-6; the file docs/baseline.md is named by its path |
| 보조 논증 | auxiliary claim | n. | a claim in a declaration or a docstring whose truth depends on the state of the world (T-7) | auxiliary argument | new; "argument" is an evidence class in 1.6 (1) |
| 보조 보정 | auxiliary lemma | n. | a theorem that follows by unfolding definitions (T-3) | helper | new |
| 공표 실측 / 제한 실측 / 대리 추정 / 측정 불가 | published measurement / restricted measurement / proxy estimate / unmeasurable | n. / adj. | the four grades of T-7 | | new |
| 결정 세션 | decision session | n. | the chat session that decides rulings and commits to main | | new |
| 에이전트 | agent | n. | a sub-agent or a Claude Code agent that works on a task under instructions | | new |
| 지시서 | instructions | n. | the self-contained text that hands a task to an agent (mode D) | prompt | new |
| 통제 어휘 | controlled vocabulary | n. | the VOCAB block | glossary | new; "glossary" names the glossary layer |
| 용어집 | glossary layer | n. | the Lean files under CrisisFramework/Glossary/ that hold concepts and their relations (V-1) | vocabulary | new |
| 자료 목록 | data manifest | n. | the tracked list of raw data files, with issuer, series, vintage, file name, sha256 and permission to redistribute | | new |
| 논문 공개 | release | n. / v. | the deposit of a version of a paper on Zenodo, together with the commit from which it is built | publication | new |
| 뭉치 | bundle | n. | the works listed in the bundle inventory | corpus | docs/bundle-inventory-v0.md |
| 추출 기록 | extraction record | n. | the record of what was extracted from one work | | docs/extractions/ |
| 읽기 대기열 | reading queue | n. | the list of works to open and the time to open each | | docs/reading-queue-v0.md |
| 판정 문단 | judgment paragraph | n. | the paragraph of a Lean docstring, headed 보조 논증 판정, that grades each factor of an auxiliary claim under T-7 and names the ledger entry that receives the judgment | verdict | new; the notebook of t02 used it first |
| 배치 분기 | configuration quarter | n. | in the notebook of t01, a quarter in which the proxy of failure of the lower position holds and the Z.1 sector of the upper position reduced its total financial assets | | new; 배치 is the word of the docstring of exists_upperAdjustsLowerFails |
| 압박의 달 / 압박의 창 / 압박의 분기 | stress month / stress window / stress quarter | n. | in the notebook of t03, a month in which the spread of a currency lies above the quantile STRESS_QUANTILE of its own distribution / a run of consecutive stress months of one currency / a calendar quarter that contains at least one stress month of a currency | crisis period, episode | new; the notebook of t03 defines each term |
| 달러 가산 / 유로 가산 | dollar spread / euro spread | n. | in the notebook of t03, the monthly mean of the 90-day AA financial commercial paper rate minus the 3-month Treasury bill rate / the monthly average of the 3-month Euribor minus the monthly mean of the 3-month AAA spot rate | | new; the notebook of t03 defines each term |
| 외국 은행 계열의 기업어음 | foreign bank commercial paper | n. | in the notebook of t03, the commercial paper outstanding of financial issuers whose parent is a foreign bank plus that of foreign banks and bank holding companies | | new; the notebook of t03 defines it |
| 재대출 | onlending | n. | the lending of a currency by a central bank that receives the currency through a central bank swap line to institutions in its jurisdiction | relending | the structure OnlendingEligibility in CrisisFramework/Definition/CentralBankSwapLine.lean, whose docstring calls it 재대출 적격성 |
| 긴급 조달 단계 | emergency funding tier | n. | the tier of an entity in the hierarchy of liquidity puts, from money funds through dealers and banks to the sovereign | level | the inductive type EmergencyFundingTier in CrisisFramework/Definition/EmergencyFunding.lean |
| 달러·일 | dollar-days | n. | in the notebook of t04, the amount of each swap times the days for which it is outstanding, added over swaps | | new |
| 소속 장 | assigned chapter | n. | the one chapter or appendix of the paper whose file names a formal-layer file, a notebook task directory or the data manifest in an assignment line, and which explains it | home chapter | new; "home" is reserved for its senses in finance |
| 배정 줄 | assignment line | n. | a comment line of the form `% assigned: <path>` at the head of a chapter file of the paper | | new |
| 역량 질문 | competency question | n. | a question about the world that the observation layer states as a declaration, whose answer is a value or a truth that data give; CQ-fin is the fixed list of them | | the file CrisisFramework/Observation/CompetencyQuestion.lean |
| 초석 명제 | foundational thesis | n. | the thesis in Korean from which the formalization starts, which papers/README.md quotes | cornerstone proposition | new |
| 기여 | contribution | n. | a theorem that the T-3 classification of its docstring keeps on the list of contributions, because it does not follow by unfolding definitions | | new; T-3 names the list 기여 목록 |
| 기각한 대체 정의 | rejected alternative definition | n. | a definition that a docstring names under the heading 기각한 대체 정의 as considered and not adopted (D-2) | rejected candidate | the HEADING block; "rejected candidate" names an entry of the register rejected |
| 정의층 / 회계층 / 관측층 | definition layer / accounting layer / observation layer | n. | the Lean files under CrisisFramework/Definition/ / under CrisisFramework/Accounting/ / under CrisisFramework/Observation/ | | the directories of CrisisFramework/ |
| 에이전트 팀 | agent team | n. | a set of Claude Code sessions in which a lead assigns tasks to teammates through a shared task list and the sessions exchange messages | | the term of Claude Code |
| 리더 | lead | n. | the session of an agent team that creates the team, assigns its tasks and reviews what the teammates return | manager | the term of Claude Code |
| 팀원 | teammate | n. | a session of an agent team that carries out the task that the lead assigns to it | member, worker | the term of Claude Code |
| 공유 작업 목록 | shared task list | n. | the list of the tasks of an agent team, which the lead and the teammates read and update | | the term of Claude Code |
| 에이전트 정의 | agent definition | n. | a file in .claude/agents/ whose head names the model, the effort level and the tools of an agent and whose body holds its standing instructions | | new; the files of .claude/agents/ |
| 실행 줄 | launch line | n. | the sentence that the user types into a new Claude Code session to start a task, naming its instructions and the commit at which they stand | | new |
| 이연 항목 | deferred item | n. | an entry of the register deferred of the ledger |  | the register deferred of docs/decisions/ |
| 살아 있는 (원장 항목) | live | adj. | describes a ledger entry that no retirement names as its target | active, open | new; docs/decisions/SPEC.md calls such an entry 살아 있는 항목 |
| 이월 / 이관 | carry over | v. | said of a hole whose reopen trigger is of the kind arc_phase or blocking and names an arc other than the one that is closing |  | new |
| 대체의 사슬 | replacement chain | n. | a sequence of deferred items in which the retirement of each item names the next item in its field replaced_by |  | new; the field replaced_by of a retirement |
| 절반 해소 | partly resolved | adj. | describes a hole whose retirement resolves part of what the hole asked and leaves the rest to the deferred item that replaces it | half resolved, resolved in part | new; retirement entries of the ledger write 절반 해소, and CF-2314 writes 부분으로 해소 |
| 원장 표지 | ledger marker | n. | the comment `-- DD:CF-<n>` before a declaration, which names the ledger entry that produced the declaration (R-6) |  | new |
| 동학층 | dynamics layer | n. | the layer that the value dynamics of the field layer of a ledger entry names, which would hold the determination of prices and of other values; the repository holds no file of it |  | the value dynamics of the field layer of a ledger entry |
| 증거 인스턴스 | witness | n. | a declaration that constructs a value of a structure or of an inductive type and so shows that the type is inhabited (A-3, D-8) | example | the docstrings of witness instances, which open with witness (A-3); "example" is a keyword of Lean |
| 대응 비형식 개념 | corresponding informal concept | n. | the concept of economics, law or accounting that a declaration models, as the paragraph of its docstring under that heading states it (D-2) |  | the HEADING block |
| 반증 조건 | falsification condition | n. | the paragraph of the docstring of a theorem that states what must be observed for the proposition to be false (T-2) |  | new; the HEADING block gives the heading of that paragraph |
| V-4 사례 | V-4 case | n. | the real historical case that V-4 requires for each partition of the glossary layer |  | the HEADING block |
| 공시 경로 | disclosure channel; channel | n. | a structure of the observation layer whose Boolean fields record what one disclosure norm or one system of publication gives for a concept, or a value of such a structure | route, path | the structures of the observation layer whose names end in Channel |
| 답 조립 | answer assembly | n. | a declaration of the observation layer that builds a value of the structure of an item of CQ-fin |  | new; the docstrings call it 답 조립 |
| 데이터 공백 | data gap | n. | the state in which what must be measured is defined and no disclosure gives it | hole | new; the docstrings call it 데이터 공백 |
| 평가 환경 | evaluation environment | n. | the structure Env of the definition layer, which pairs an interpretation of the number system with a reading of signals at one time | environment (alone) | new; the docstring of Env calls it 조항을 평가하는 환경 |
| 기여 (순포지션) / 센 기여 | net-position term / counted net-position term | n. | the amount that one claim adds to the net position of a party in a currency (claimContribution) / that amount counted only when a judgment is true (dueContribution) | contribution | new; "contribution" names the class of T-3 |
| 보유 유도 순서 | holding order | n. | the order of entities that MoneyAsset.aboveOrEqual defines |  | new; the docstrings call it 보유 유도 순서 |
| 조달을 구한 노드 / 약정한 노드 / 채워지지 않은 몫 | seeker / bearer / unfilled amount | n. | the node that sought the funding / the node that committed to take on the shortfall / the claims of the planned set that a funding failure leaves unfilled |  | new |
| 걸림 | limit attachment | n. | a value of PortfolioLimitBinding, the pair of a direction and a target that a limit applies to | binding | new; "binds" keeps its sense in finance |
| 판정 기관 | adjudicating body | n. | the party that gives an adjudicated condition, such as the examining bank or a court |  | new; the docstrings call it 판정 기관 |
| 판정자 | examining bank | n. | the bank that examines a presentation under a letter of credit and decides whether to refuse it (ExaminerConduct) | examiner | new |
| 실권 | preclusion | n. | the state in which the examining bank can no longer claim that a presentation does not comply, because it missed the deadline for notice or did not state all the defects (ExaminerConduct.precluded) |  | the field precluded; 1.10 (2) (f) fixes the Korean term |
| 준거 층 | governing layer | n. | one of the three sources on which the examination of documents under a credit rests, which are the credit terms, the incorporated rules and international standard banking practice (CreditAuthority) | layer (alone) | new; "layer" alone names a formal layer |
| 분쟁의 판정 기록 | dispute judgment record | n. | the written form of the judgments that a court or an arbitral tribunal gives when a dispute arises (arbitralAwardRecord) | dispute ruling record | new; "ruling" names a ruling of the minutes |
| 허가 | relief | n. | the individual license that releases dealings with a listed entity |  | new |
| 도출 / 증서 | derivation / certificate | n. | a list of pairs of an entity and a list of edges, valid when each entity is supported above the threshold by edges whose holders are listed or appear earlier in the list / a triple of a listed person, chains of majority stakes and supporting edges | proof | new |
| 금지 읽기 | prohibition reading | n. | a value of ProhibitionTiming, the reading of a sanction text at one time that gives each sanction measure its period and its target set |  | new |
| 대상 집합 | target set | n. | a value of CutScope | scope | new; "scope" names the range of a count or a check |
| 아래 경계의 망 | lower-bound network | n. | a stake network with the same index, holders and issuers as the true network and with shares that are smaller or equal |  | new |
| 제재 조치 | sanction measure | n. | the parameter Measure of the files on sanctions, one measure of a sanction text | measure (alone), measurement | new; "measurement" names the grades of T-7 |
| 자리 (보조 논증) | site | n. | the place where an auxiliary claim stands, which is a junction, an extension, a justification or a behavioral premise |  | new; the judgment paragraphs call it 자리 |
| 이음 | junction | n. | a site that joins the structures of different works into one chain | link | new; "link" keeps its ordinary sense, as for the value of NetworkMembership.linked |
| 넓힘 | extension | n. | a site that carries the structure of one work to entities, markets or periods that the work does not treat |  | new |
| 정당화 | justification | n. | a site that supports the form of a definition by an actual practice |  | new |
| 행태 전제 | behavioral premise | n. | an assumption of a theorem, or a propositional field of a structure, that presupposes actual behavior or market outcomes |  | new; scripts/aux_candidates.py calls it 행태 전제 |
| 인자 / 결합 | factor / combination | n. | one of the parts on which the truth of an auxiliary claim rests / the lowest grade among the factors |  | new; a judgment paragraph grades each factor under T-7 |
| 우회 | bypass | n. | an argument, in one of the six forms of the ledger entry CF-4873, that removes an unmeasurable factor; the combination after the bypass is the lowest grade among the remaining factors |  | the arc bypass2 |
| 특징짓기 / 물음 밖 / 외생 입력 / 기존 규율의 흡수 / 범위 밖 / 쓰는 자리의 단언 | characterization / outside the question / exogenous input / absorption by an existing rule / out of scope / assertion at the place of use | n. | the six forms of a bypass, each as CF-4873 defines it |  | new |
| (노트북이 보조 논증을) 검정하다 | test (an auxiliary claim) | v. | said of a notebook whose first Markdown cell names the declaration whose judgment paragraph states the claim |  | new |
| 미국 밖 은행의 달러 부채 / 유로 지역 은행의 유로 부채 | dollar liabilities of banks outside the United States / euro liabilities of banks in the euro area | n. | the two amounts of the BIS statistics that the notebook of t03 defines |  | new; the notebook of t03 defines them |
| (domain concepts) | the words of each constructor, such as decision unit, liquidity put, par promise strength, rehypothecation and moneyness | n. | the concept as the glossary layer defines it | | Concept in CrisisFramework/Glossary/Core.lean |
| (declarations) | the words of the identifier of a Lean declaration, such as jurisdiction basis for JurisdictionBasis and cover candidate for CurrencyStanding.coverCandidate | n. | the declaration as its Lean statement defines it |  | the identifier of the declaration |

| Word | Reserved for | Written otherwise as |
|---|---|---|
| mismatch | currency mismatch and maturity mismatch | divergence |
| significant | statistical significance | large, material |
| reconciliation | the accounting operation | cross-check |
| measurement | the grades of T-7 and economic measurement | command output |
| observation | a row of data in statistics | command output; finding |
| universe | Lean universes | scope |
| home | its senses in finance, such as home country and home currency | locus |
| kernel | always qualified | the Lean kernel; the Jupyter kernel |
| environment | always qualified | the computing environment; a LaTeX environment; the evaluation environment of the definition layer |
| origin | always qualified | the git remote origin; the origin field of a ledger entry |
| record | always qualified | historical record; extraction record; Zenodo record |
| channel | the disclosure channel of the observation layer | transmission mechanism, for its sense in finance |
<!-- VOCAB:END -->

<!-- WATCHLIST:BEGIN -->
promotion: crucial, pivotal, vital, essential (as praise), key (as an adjective of importance), seamless, comprehensive, holistic, groundbreaking, cutting-edge, powerful, rich, nuanced, intricate, multifaceted, novel (when the novelty is not stated), robust (outside statistics), significant (outside statistics)
verbs: delve, underscore, highlight (as praise), showcase, leverage (meaning use), harness, foster, navigate (figurative), unlock, empower, streamline, bolster, elevate, shed light on, pave the way
nouns: landscape, tapestry, realm, journey, testament, interplay
openers and closers: It is worth noting that, It is important to note that, Notably, Importantly, Interestingly, Overall or In summary at the end of a paragraph, Let us, In conclusion outside a conclusion section
structures: not just X but Y when nobody claimed X; three parallel adjectives; a rhetorical question; stacked hedges such as may potentially; serves as, stands as or acts as where is fits; plays a crucial role
agency: the data tell, the results speak, the model wants, the ledger knows
formatting: bold for emphasis, an em dash in prose, emoji
chat artifacts: Here is, Certainly, I hope this helps, As an AI, Would you like, Let me know
<!-- WATCHLIST:END -->

<!-- SPELLING:BEGIN -->
analyse=analyze
analysed=analyzed
analysing=analyzing
behaviour=behavior
centre=center
colour=color
defence=defense
favour=favor
favourable=favorable
honour=honor
labour=labor
licence=license
modelling=modeling
modelled=modeled
organisation=organization
organise=organize
programme=program
catalogue=catalog
travelled=traveled
judgement=judgment
ageing=aging
cheque=check
realise=realize
recognise=recognize
summarise=summarize
normalise=normalize
standardise=standardize
securitisation=securitization
collateralise=collateralize
collateralised=collateralized
liberalisation=liberalization
harmonise=harmonize
utilise=utilize
fulfil=fulfill
enrol=enroll
grey=gray
sceptical=skeptical
offence=offense
per cent=percent
whilst=while
amongst=among
<!-- SPELLING:END -->

<!-- FIXEDFORM:BEGIN -->
| Purpose | Form | Read by |
|---|---|---|
| clause ID at the head of a list item | `- **A-1**` | scripts/ruledoc.py |
| head of a requirement unit | `(n)` or a clause ID | scripts/ruledoc.py |
| pointer from a clause to the appendix | `The appendix section "<name>" holds the enforcement form.` | scripts/ruledoc.py |
| clauses outside detection | `The clauses outside detection are <IDs>.` | scripts/ruledoc.py |
| headers of the detection tables | `\| Clause \| Detection \|` and `\| Clause \| Reason for no row \|` | scripts/ruledoc.py |
| test, exception and example lines | `Test: <condition>.`, `Exception: <sentence>.`, `Bad: "<text>"`, `Good: "<text>"` | review |
| minutes | 화두-N, 낙착-N-(n), the forms of target registers and loci, and the declaration forms, in Korean | scripts/minutes.py |
| ledger marker in Lean | `-- DD:CF-<n>` | the ledger verifier (R-6) |
| docstring paragraph heads | the forms of the HEADING block | the ledger verifier |
| placeholder for a number not yet computed | `[N = ?]` | the release check, planned |
| markers of the shared writing block | `<!-- BEGIN WRITINGRULES -->` and `<!-- END WRITINGRULES -->` | check 79 and scripts/writingblock.py |
| assignment line at the head of a chapter file of papers/chapters/ | `% assigned: <path>` | scripts/chapters.py |
| inclusion of a chapter file in papers/main.tex | `\include{chapters/<name>}` | scripts/chapters.py |
<!-- FIXEDFORM:END -->
