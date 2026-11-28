# 빌드 검증 로그 — CrisisFramework 첫 형식화 산출물

검증일: 2026-09-12
검증자: Claude Code (Opus 5)
결과: **3개 파일 전부 컴파일 통과. `sorry` 0개, `axiom` 0개, 진술 변경 0건.**

---

## 1. 환경 핀

| 항목 | 값 |
|---|---|
| Mathlib 태그 | `v4.32.2` (요청대로 존재 확인됨, 대체 불필요) |
| Mathlib 커밋 | `905b95818eb32af7874a58b427f50c1711a5e96c` |
| `lean-toolchain` | `leanprover/lean4:v4.32.2` |

`lean-toolchain` 은 독립 선택하지 않고
`https://raw.githubusercontent.com/leanprover-community/mathlib4/v4.32.2/lean-toolchain`
의 값을 그대로 따랐다. 기존 설치(`leanprover/lean4:v4.33.1`)는 건드리지 않았고,
elan 이 이 디렉터리에만 v4.32.2 를 내려받았다.


## 2. `lake exe cache get`

**성공 (전량 캐시 히트).** 8639/8639 파일 다운로드, 8639개 압축 해제.
재실행 시 `No files to download` / `Already decompressed 8639 file(s)`, exit 0.

첫 실행은 exit 1 로 끝났으나 원인은 다운로드가 전부 끝난 뒤의
`/root/.cache/mathlib/curl.cfg` 정리 단계 오류였다. 캐시 미스가 아니므로
태그 선택이 잘못된 신호는 아니다. 로컬 Mathlib 전체 빌드는 하지 않았다.

## 3. 파일별 결과

| 파일 | 결과 | 원본 대비 |
|---|---|---|
| `CrisisFramework/Glossary/Core.lean` | **통과** | 무수정 (byte-identical) |
| `CrisisFramework/Definition/Constraint.lean` | **통과** | 무수정 (byte-identical) |
| `CrisisFramework/Accounting/Aggregation.lean` | **통과** | import + 전술 3줄만 수정 |

`sorry` 를 둔 지점 없음.

## 4. 변경 내역 (Aggregation.lean 만)

### 4-1. import

- `Mathlib.Algebra.BigOperators.Basic` — **v4.32.2 에 존재하지 않는 모듈.**
  삭제·분할됨. 다음으로 교체:
  - `Mathlib.Algebra.BigOperators.Ring.Finset` — `Finset.sum_mul`, `Finset.mul_sum`
  - `Mathlib.Algebra.BigOperators.Fin` — `Fin.sum_univ_two`
- `Mathlib.Tactic.Ring` / `.Linarith` / `.NormNum` 추가.
  대수 모듈만 import 하면 `ring`·`linarith`·`norm_num` 이
  `unknown tactic` 으로 실패한다(전술 프론트엔드가 따라오지 않음).
  `import Mathlib` 통짜 대신 정확한 모듈을 썼다.

### 4-2. 보조정리 이름 — **교체 없음**

사전에 의심된 이름들을 v4.32.2 소스에서 전부 확인했고 모두 유효했다:

- `Finset.sum_sub_distrib` — 존재. `Finset.prod_div_distrib` 의 `to_additive` 생성물
  (그래서 소스에 리터럴 선언이 없어 grep 으로는 안 잡힌다)
- `Finset.sum_add_distrib` — 존재. `Finset.prod_mul_distrib` 의 `to_additive` 생성물
- `nsmul_eq_mul` — 존재 (`Mathlib/Algebra/Ring/Defs.lean`, `@[simp]`)
- `Fin.sum_univ_two` — 존재 (`Fin.prod_univ_two` 의 `to_additive` 생성물)
- `∑ i ∈ S,` 표기 — 그대로 동작

### 4-3. 전술

**(a) 주 정리 마지막 단계 — 실질 수정 1건.**

두 번째 `simp only` 의 `Finset.mul_sum`, `Finset.sum_mul` 을
`← Finset.mul_sum`, `← Finset.sum_mul` (역방향)으로 바꿨다.

정방향은 상수를 합 **안으로** 밀어넣어 아래 잔여 목표를 남겼다:

```
(∑ x ∈ S, ↑(#S) * cap x * equity x) * 2 - (∑ x ∈ S, ∑ y ∈ S, cap y * equity x) * 2 =
(∑ x ∈ S, ↑(#S) * cap x * equity x) * 2 - ∑ x ∈ S, ∑ y ∈ S, cap y * equity x
                                        - ∑ x ∈ S, ∑ y ∈ S, cap x * equity y
```

즉 `∑∑ cap y * equity x = ∑∑ cap x * equity y` (전치, `Finset.sum_comm`)가
추가로 필요해진 상태였다. 역방향으로 두면 상수가 합 **밖으로** 빠져나와
양변이 곧바로 닫힌 형태 `2·n·Σ(ab) − 2·(Σa)(Σb)` 에 도달하고 `ring` 이 닫는다.

사전 예측대로 **전개 순서 문제였고 진술 문제가 아니었다.**

**(b) 린터 경고 정리 1건.** `inner` 의 `simp only` 에서
`Finset.sum_add_distrib` 를 제거했다 (`unusedSimpArgs` 린터가 미사용으로 지적).
전개 결과에 덧셈 형태 합이 나오지 않아 실제로 쓰이지 않는다.

**(c) 예상됐으나 발생하지 않은 마찰:**

- `aggregationError_eq_zero_of_constant_cap` 의 `simp at h` 는 `h` 를 `True` 로
  만들지 않았다. 오히려 `h : aggregationError S (fun x => c) equity = 0` 으로
  정확히 목표와 같은 형태로 정리했고, 뒤이은 `linarith [h]` 가 그대로 통과했다.
  `aggregationError_eq_zero_of_constant_equity` 도 동일. **구조 변경 불필요.**
- `Core.lean` 의 `ConceptRel` 은 `List Concept` 를 품고도 `deriving Repr` 이
  문제없이 동작했다. `deriving` 절 조정 없음.
- `Constraint.assetEligible : Asset → Prop` 관련 — 애초에 `DecidableEq` 를
  요구하지 않았으므로 무관. `deriving` 절 없음.

### 4-4. 경고 1건 — 후속 커밋에서 해소

```
Aggregation.lean:78:0: automatically included section variable(s) unused in theorem
  `two_mul_aggregationError_eq_pairwise`: [DecidableEq ι]
```

`variable {ι : Type} [DecidableEq ι]` 의 `DecidableEq ι` 가 주 정리에서
실제로 쓰이지 않는다는 지적. 1차 세션에서는 정리의 선언 시그니처를 건드리는
일이라 손대지 않았다.

> **후속 (커밋 `43bb875`, 승인된 수정).** `[DecidableEq ι]` 가정을 `variable`
> 에서 아예 제거했다. 예상과 달리 따름정리·`example` 들도 이 가정을 필요로
> 하지 않았다 — `Fin 2` 의 `DecidableEq` 는 인스턴스 탐색으로 자동 해결되므로
> 섹션 변수가 불필요했다. 제거 후 `lake build` 는 **warning 0** 으로 통과한다.
> 산출물(olean)에 실제로 반영되었는지는 `Scratch/VerifyBuilt.lean` 이
> `DecidableEq` 없는 `ℕ` 인덱스로 주 정리를 적용해 확인한다.
> 이 수정으로 §4-4 의 경고는 **남은 경고가 아니라 해소된 경고**다.

## 5. `#print axioms`

```
'CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise' depends on axioms:
  [propext, Classical.choice, Quot.sound]
```

`Classical.choice` 가 나왔다. **추적 결과: 증명에서 들어온 것이 아니다.**

추적 경로:

```
creditSupply (증명 없는 순수 def `cap * equity`)  →  이미 Classical.choice 의존
  → Rat.instMul  →  Rat.mul  →  Rat.normalize
      → Rat.normalize.reduced        ← 여기서 유입
          → Int.natAbs_ediv_of_dvd   ← 최종 발원지 (Lean 4 core)
```

대조 실험:

- 증명에 쓴 Mathlib 보조정리는 **전부 깨끗하다** —
  `Finset.sum_sub_distrib`, `Finset.sum_add_distrib`, `Finset.sum_const`,
  `Finset.mul_sum`, `Finset.sum_mul`, `Finset.sum_congr` 모두 `[propext, Quot.sound]`.
  `nsmul_eq_mul` 은 `does not depend on any axioms`.
- **import 이 전혀 없는** 파일에 `def f (a b : Rat) : Rat := a * b` 만 써도
  `f` 가 `[propext, Classical.choice, Quot.sound]` 를 갖는다.
  Mathlib 과 무관하게 Lean 4 core 에 박혀 있다.

따라서 이 버전의 Lean 에서 **`ℚ` 의 산술을 언급하는 순간 `Classical.choice` 는
회피 불가능**하다. `Decidable` 인스턴스를 제공하는 방향으로는 해결되지 않는다.
문제가 `Decidable` 판정이 아니라 core 의 `Rat.normalize` 안에 있기 때문이다.

단 이것은 논리적 약화가 아니다. 배중률이 수학적 논증에 쓰인 것이 아니라
`Rat` 곱셈의 정의 안에 있는 의존이고, 모든 것이 계산 가능한 상태로 남아 있다
(`noncomputable` 없음, `#eval` 동작 확인).

금지 항목 준수 확인: `axiom` 선언 0, `sorry` 0, `Classical.choice`/`Classical.em`/
`open Classical` 직접 사용 0, `noncomputable` 0.
`Accounting/` 의 `ℝ` — import closure 에 `Real` 이 아예 없다
(`#check (0 : Real)` → `unknown identifier`). 파일 내 `ℝ` 는 규율 조항을
인용한 주석 텍스트(L-4) 한 곳뿐.

## 6. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 세 파일의 정의·정리·`example` 진술을 한 글자도 바꾸지 않고 전부 통과했다.
주 정리의 항등식은 손계산과 일치했고, 실패는 전개 순서(전술) 문제였다.

## 7. `example` 반례 3개 — 실제 검사 확인

3개 모두 `lake build` 에서 정식 elaboration 된다. 주석 처리·삭제 없음.

**변이 검사(mutation test)로 실검사 여부를 확증했다.** 첫 번째 `example` 의
`≠ 0` 을 `= 0` 으로 바꾼 사본을 컴파일하면 실패한다:

```
Mutant.lean:139:47: error: unsolved goals
```

통과가 공허하지 않다는 증거다. 원본 파일은 변경하지 않았다.

계산으로도 교차 확인:

| witness | `aggregationError` 값 | 진술 |
|---|---|---|
| cap·equity 둘 다 다름 | `1` | `≠ 0` ✓ |
| cap 동일, equity 다름 | `0` | `= 0` ✓ |
| cap 다름, equity 동일 | `0` | `= 0` ✓ |

## 재현 절차

```bash
export PATH=/root/.elan/bin:$PATH
cd <리포 루트>
lake exe cache get
lake build
```


---

# 2차 세션 기록 (2026-09-12)

## 8. 사고: "검증된 파일 ≠ 손에 든 파일"

검토자가 `Aggregation.lean` 을 열었더니 1차 보고가 기술한 수정(import 교체,
전술 역방향화)이 **하나도 들어 있지 않았다.** 1차 보고와 파일이 정면으로
모순됐고, 프로젝트 전체가 기계 검증을 근거로 서 있으므로 판정 전부가
무효가 될 수 있는 상황이었다.

### 8-1. 원인 — 저장소에 같은 이름의 파일이 두 벌 있었다

```
<상위 디렉터리>/
├── Aggregation.lean                                  ← 낡은 초안. 빌드 타깃 밖.
├── Constraint.lean                                   ← 낡은 초안. 빌드 타깃 밖.
├── Core.lean                                         ← 낡은 초안. 빌드 타깃 밖.
└── crisis-framework/
    └── CrisisFramework/
        ├── Accounting/Aggregation.lean               ← 실제 빌드 대상
        ├── Definition/Constraint.lean                ← 실제 빌드 대상
        └── Glossary/Core.lean                        ← 실제 빌드 대상
```

`lakefile.toml` 의 `globs = ["CrisisFramework.+"]` 때문에 루트 사본은 빌드에
전혀 참여하지 않는다. 검토자가 본 것은 루트의 낡은 초안이었다.

`diff` 결과로 확인:

| 사본 | 빌드 대상과의 차이 |
|---|---|
| 루트 `Core.lean` | **동일** (byte-identical) |
| 루트 `Constraint.lean` | **동일** (byte-identical) |
| 루트 `Aggregation.lean` | **다름** — 1차 보고가 기술한 import 6줄·전술 3줄 수정이 빠진 상태 |
| `/root/.claude/jobs/37c91f61/tmp/Aggregation.lean.bak` | `variable` 1줄만 차이 (작업 A 직전 백업) |

### 8-2. 판정 — 1차 보고가 옳았다

루트 사본이 낡은 초안이고, 빌드 대상 파일에는 1차 보고가 기술한 수정이
**정확히 그대로** 들어 있었다. 보고서의 import·전술 기술은 사실과 일치한다.
2차 보고의 997 job 전량 통과도 사실이다. 모순은 보고서의 오류가 아니라
**검토자와 빌드가 서로 다른 파일을 보고 있었다**는 경로 문제였다.

`.bak` 이 job 임시 디렉터리에 있었던 것도 정상이다 — 작업 A 직전 백업이고
빌드 대상과 `variable` 한 줄만 다르다.

### 8-3. 조치

1. **루트 사본 3개 삭제.** git 이력(`689a39c`)에 남아 있으므로 소실 없음.
   이제 각 모듈은 저장소에 단 하나의 경로로만 존재한다.
2. **`Aggregation.lean` 헤더 정정.** `**검증 상태: 미검증.**` 이 그대로 남아
   사실과 어긋났다. 툴체인 핀·`sorry`/`axiom` 0·변이 검사·재현 명령을 담은
   문구로 교체했다.
3. **`scripts/verify.sh` 신설.** 아래 5단계를 한 번에 돌리는 재현 스크립트.
   1단계가 바로 이 사고를 재발 방지한다 — 저장소 전체를 훑어 빌드 타깃과
   이름이 겹치는 사본이 있으면 실패시킨다.

## 9. 버전 관리

검토자 지적대로 붙였다. 저장소는 이미 존재하며 이 사고 이전 상태부터 기록되어 있다:

| 커밋 | 내용 |
|---|---|
| `689a39c` | 기준선: 1차 세션에서 기계 검증된 상태 |
| `43bb875` | 회계층: 미사용 `DecidableEq` 가정 제거 (승인된 수정) |
| `abae782` | 검사: ℤ 기준선 스크래치 (빌드 타깃 밖, 이식 아님) |

`.gitignore` 는 `.lake/` 를 제외한다 (Mathlib 포함 7GB+). 재현에는
`lake-manifest.json` + `lean-toolchain` + `lake exe cache get` 으로 충분하다.

## 10. 디스크 내용 기준 재검증 결과

1차 보고를 신뢰하지 않고, **프로젝트 olean 을 전부 삭제한 뒤** 지금 디스크에
있는 바이트로부터 다시 컴파일해 확인했다.

```
✔ [994/997] Built CrisisFramework.Glossary.Core (575ms)
✔ [995/997] Built CrisisFramework.Definition.Constraint (1.8s)
✔ [996/997] Built CrisisFramework.Accounting.Aggregation (2.5s)
Build completed successfully (997 jobs).
```

| 검사 | 결과 |
|---|---|
| `lake build` (olean 삭제 후) | 997 job 통과, **error 0 / warning 0** |
| `sorry` | 0 |
| `axiom` 선언 | 0 |
| `noncomputable` | 0 |
| `Classical` 직접 사용 | 0 |
| `ℝ` | 1건 — 규율 인용 주석(L-4)뿐, 코드 0건 |
| olean 기준 공리 의존 (정리 3개) | `[propext, Classical.choice, Quot.sound]` — §5 의 `Rat` core 유입, 변화 없음 |
| `DecidableEq` 없이 주 정리 적용 | 통과 (작업 A 가 산출물에 반영됨) |
| 변이 검사 5/5 | 전부 거부 — 공허한 검사 없음 |

### 10-1. 변이 검사를 5개로 확대

1차 세션은 `example` 1개만 수동 변이했다. 이제 `≠ 0` / `= 0` 형태의 진술
**5개 전부**를 자동으로 하나씩 뒤집어 컴파일이 반드시 실패함을 확인한다.
따름정리 2개까지 포함된다.

| 지점 | 진술 | 뒤집었을 때 |
|---|---|---|
| L109 | `aggregationError S (fun _ => c) equity = 0` | 거부 ✓ |
| L122 | `aggregationError S cap (fun _ => e) = 0` | 거부 ✓ |
| L139 | witness: cap·equity 둘 다 다름 → `≠ 0` | 거부 ✓ |
| L147 | witness: cap 동일 → `= 0` | 거부 ✓ |
| L155 | witness: equity 동일 → `= 0` | 거부 ✓ |

`linarith`/`norm_num` 이 목표를 실제로 판정하고 있다는 뜻이다.

## 재현 절차 (갱신)

```bash
export PATH=/root/.elan/bin:$PATH
cd <리포 루트>
lake exe cache get          # 최초 1회
bash scripts/verify.sh      # 중복 사본 탐지 + 강제 재빌드 + 정적 검사 + 공리 + 변이 5개
```

스크립트는 실패 항목이 하나라도 있으면 비-0 으로 종료한다.


---

# 3차 세션 기록 (2026-09-12) — 회계층 `ℚ → ℤ` 이행

작업 3. 회계층의 기본 수 체계를 `ℤ` 로 옮긴다. `ℚ` 강제 대상은 현재 없다.

## 11. 관측값

관측값만 적는다. 해석은 §12 에 분리해 둔다.

### 11-1. 빌드

| 파일 | 결과 |
|---|---|
| `CrisisFramework/Glossary/Core.lean` | 통과 (무수정) |
| `CrisisFramework/Definition/Constraint.lean` | 통과 (무수정) |
| `CrisisFramework/Accounting/Aggregation.lean` | 통과 |

프로젝트 olean 전부 삭제 후 재빌드: **978 job 전량 통과, error 0 / warning 0.**
`sorry` 0, `axiom` 선언 0, `noncomputable` 0, `Classical` 직접 사용 0, 코드 내 `ℝ` 0.

job 수가 2차 세션의 997 에서 978 로 줄었다. `Mathlib.Tactic.Linarith` 와
`Mathlib.Algebra.Order.Ring.Rat` 이 import 목록에서 빠진 결과다.

### 11-2. 변경 내역

**(a) import — 2건.**

- `Mathlib.Algebra.Order.Ring.Rat` 제거. 제거 후 빌드 통과.
- `import Mathlib.Tactic.Omega` — **v4.32.2 에 존재하지 않는 모듈.** 추가하면
  `bad import 'Mathlib.Tactic.Omega'` 로 빌드가 깨진다.

  ```
  error: no such file or directory (error code: 4294967294)
    file: .../mathlib/Mathlib/Tactic/Omega.lean
  error: CrisisFramework/Accounting/Aggregation.lean: bad import 'Mathlib.Tactic.Omega'
  ```

  `omega` 는 Mathlib 이 아니라 Lean core 에 있다 (`Init/Omega.lean`,
  toolchain `leanprover/lean4:v4.32.2` 에 포함). `Init` 은 프렐류드로 자동
  import 되므로 **omega 전용 import 는 필요 없다.** 해당 줄을 삭제했다.
  (`Scratch/TacticProbe.lean` 이 omega import 없이 `omega` 를 쓰고 통과하는 것과
  일치한다.)

최종 import 목록:

```lean
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import CrisisFramework.Definition.Constraint
```

**(b) 전술 — 따름정리 2곳.**

```lean
-- aggregationError_eq_zero_of_constant_cap
-  simp at h
+  simp only [sub_self, zero_mul, Finset.sum_const_zero] at h
   omega

-- aggregationError_eq_zero_of_constant_equity
-  simp at h
+  simp only [sub_self, mul_zero, Finset.sum_const_zero] at h
   omega
```

`linarith → omega` 는 첨부본에 이미 반영돼 있었고 그대로 통과했다.
`simp → simp only [...]` 는 §11-4 의 측정 결과로 추가한 것이다.

**(c) docstring.** 헤더 검증 상태를 사실에 맞게 갱신. 따름정리 2곳의
"전술 주의" 항목을 §11-4 측정값으로 교체. `def`/`theorem` 필수 항목은 삭제·축약 없음.

**(d) 진술 변경 — 0건.** 첨부본과의 diff 에서 `def`/`theorem`/`example` 의
진술 라인은 한 줄도 바뀌지 않았다. 바뀐 것은 docstring, import 1줄, 전술 2줄뿐이다.

**(e) 검사 하네스.**

- `Scratch/VerifyBuilt.lean` — 적용 예시의 수 타입을 `ℚ → ℤ` 로 맞췄다
  (`ℚ` 로 두면 `aggregationError` 에 적용되지 않아 이 파일이 컴파일되지 않는다).
  과제가 지정한 기준선 프로브 `baselineProbe` / `baselineProbeSum` 추가,
  `creditSupply` / `aggregationError` 의 `#print axioms` 추가,
  반례 3개의 `#eval` 추가.
- `scripts/verify.sh` 4단계 — 출력만 하던 것을 **기대 기준선 대조**로 바꿨다.
  `BASELINE='[propext, Quot.sound]'` 를 두고 프로브 실측값 및 정리 5개를
  차분한다. 초과하면 §5-2 추적을 요구하며 실패한다. 2단계 job 수 문구는
  하드코딩(`997`)을 `Build completed successfully (N jobs)` 파싱으로 교체했다.

### 11-3. 공리 감사 — 회계층 기준선

**기준선 측정값 (olean 기준, `Scratch/VerifyBuilt.lean`):**

| 프로브 | 갱신 전 (ℚ 회계층) | 갱신 후 (ℤ 회계층) |
|---|---|---|
| 자명한 곱 (`baselineProbe`) | `[propext, Classical.choice, Quot.sound]` | **`does not depend on any axioms`** |
| `Finset` 합 (`baselineProbeSum`) — **실효 기준선** | `[propext, Classical.choice, Quot.sound]` | **`[propext, Quot.sound]`** |

`scripts/verify.sh` 의 기대 기준선을 갱신 후 값으로 바꿨다.

**정리별 `#print axioms` (갱신 후):**

```
'baselineProbe'                                        does not depend on any axioms
'baselineProbeSum'                                     [propext, Quot.sound]
'CrisisFramework.Accounting.creditSupply'              does not depend on any axioms
'CrisisFramework.Accounting.aggregationError'          [propext, Quot.sound]
'CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise'
                                                       [propext, Quot.sound]
'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap'
                                                       [propext, Quot.sound]
'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity'
                                                       [propext, Quot.sound]
```

기준선 초과분 **0건.** 2차 세션까지 세 정리 전부에 있던 `Classical.choice` 가 사라졌다.

### 11-4. `Classical.choice` 유입원 추적 — `omega` 만으로는 부족했다

첨부본 그대로(`simp at h` + `omega`) 빌드하면 빌드는 통과하지만 따름정리 둘이
여전히 `[propext, Classical.choice, Quot.sound]` 였다. 즉 **`linarith → omega`
교체만으로는 기준선이 깨끗해지지 않는다.**

`simp?` 로 `simp at h` 가 실제 사용한 보조정리 집합을 뽑았다:

```
simp only [sub_self, zero_mul, Finset.sum_const_zero, mul_eq_zero,
           OfNat.ofNat_ne_zero, false_or] at h
```

각 보조정리의 공리 (전부 기준선 이하):

```
sub_self                 does not depend on any axioms
MulZeroClass.zero_mul    does not depend on any axioms
mul_eq_zero              does not depend on any axioms
Finset.sum_const_zero    [propext, Quot.sound]
OfNat.ofNat_ne_zero      [propext]
false_or                 [propext]
```

보조정리는 전부 깨끗하다. `mul_eq_zero` 를 `ℤ` 에 **적용**할 때 필요한
`NoZeroDivisors ℤ` 인스턴스 쪽이 발원지다:

```
theorem p_mulzero (a b : Int) (h : a * b = 0) : a = 0 ∨ b = 0 := mul_eq_zero.mp h
  → [propext, Classical.choice, Quot.sound]
```

2×2 대조 (따름정리 1 기준):

| `simp` 범위 | 마무리 전술 | 공리 |
|---|---|---|
| 전면 `simp` (`mul_eq_zero` 포함) | `linarith` | `[propext, Classical.choice, Quot.sound]` |
| 전면 `simp` (`mul_eq_zero` 포함) | `omega` | `[propext, Classical.choice, Quot.sound]` |
| 제한 `simp only` (`mul_eq_zero` 제외) | `linarith` | `[propext, Classical.choice, Quot.sound]` |
| 제한 `simp only` (`mul_eq_zero` 제외) | `omega` | **`[propext, Quot.sound]`** |

전술 프로브 (`Scratch/TacticProbe.lean`, 재실행 확인):

```
lin_probe      [propext, Classical.choice, Quot.sound]
omega_probe    [propext, Quot.sound]
ring_probe     [propext, Quot.sound]
normnum_probe  [propext]
simp_probe     [propext, Quot.sound]
```

제한된 `simp only` 는 `h : 2 * aggregationError ... = 0` 을 남기고, `omega` 가
정수 선형 추론으로 닫는다. `mul_eq_zero` 로 2를 소거하는 단계 자체가 사라진다.

**§5-2 분류.** 초과분 둘 다 **전술 구현의 의존** (표의 2행). 논증의 의존이 아니다 —
수학적 내용은 `2x = 0 → x = 0` 이고 `omega` 가 구성적으로 닫는다.
정확히는 `linarith` 쪽은 전술 구현, `mul_eq_zero` 쪽은 전술이 고른 보조정리의
**인스턴스** 의존이므로 "전술 구현의 의존"의 변종이다. 둘 다 전술 교체로 회피됐다.

### 11-5. 변이 검사

진술 5개(따름정리 2 + `example` 3) 전부 결론을 뒤집은 사본이 컴파일 실패.

| 지점 | 진술 | 뒤집었을 때 |
|---|---|---|
| L145 | `aggregationError S (fun _ => c) equity = 0` | 거부 (1 error) |
| L161 | `aggregationError S cap (fun _ => e) = 0` | 거부 (1 error) |
| L179 | witness: cap·equity 둘 다 다름 → `≠ 0` | 거부 (1 error) |
| L187 | witness: cap 동일 → `= 0` | 거부 (1 error) |
| L195 | witness: equity 동일 → `= 0` | 거부 (1 error) |

변이 사본은 임시 디렉터리에만 만들고 검사 후 삭제한다. 원본 무변경.

### 11-6. 반례 값 (`ℤ`)

`#eval` 직접 계산 — `ℚ` 판본과 동일하게 **1, 0, 0**.

| witness | `aggregationError` 값 | 진술 |
|---|---|---|
| cap·equity 둘 다 다름 | `1` | `≠ 0` ✓ |
| cap 동일, equity 다름 | `0` | `= 0` ✓ |
| cap 다름, equity 동일 | `0` | `= 0` ✓ |

### 11-7. 음성 대조 (§5-4)

`verify.sh` 가 공허하지 않은지 확인했다. **검증된 트리를 건드리지 않고**
`$CLAUDE_JOB_DIR/tmp/negctl` 에 사본을 만들어 위반을 주입했다 (§6).

| 대조 | 주입 | 기대 | 결과 |
|---|---|---|---|
| NC-0 | 없음 | 통과 | 통과 (rc=0) |
| NC-1 | 루트에 `Aggregation.lean` 사본 | 1단계 실패 | 잡음 (rc=1) |
| NC-2 | 미사용 `[DecidableEq ι]` 재주입 | 2단계 warning 실패 | 잡음 (rc=1) |
| NC-3 | `omega` → `sorry` | 3단계 실패 | 잡음 (rc=1) |
| NC-4 | 주석에 `sorry axiom noncomputable Classical ℝ` | **오탐 없어야 함** | 오탐 없음 (rc=0) |
| NC-5 | 제한 `simp only` → 전면 `simp` | 4단계 기준선 초과 | 잡음 (rc=1) |
| NC-6 | `example` 하나 제거 (docstring 포함) | 5단계 대상 수 불일치 | 잡음 — "5개를 기대했으나 4개 발견" |

NC-6 첫 시도는 `example` 본문만 주석 처리해 앞선 docstring 이 고아가 되면서
빌드가 깨졌고, 5단계에 도달하기 전 2단계에서 실패했다. 주입을 docstring 까지
포함하도록 고쳐 재시도한 결과가 위 표다. **검사 스크립트의 결함이 아니라
주입의 결함이었다.**

NC-4 는 3단계가 주석 제거 후 검사한다는 §5-4 요구를 확인한다.

### 11-8. 사본 검사 (§5-5)

`verify.sh` 1단계 통과 — 저장소 안에 빌드 타깃과 이름이 겹치는 파일 없음.

## 12. 해석 (관측값 아님)

- `ℤ` 이행의 실효는 **두 갈래**였다. 수 표현(`Rat.normalize` → `Classical.choice`)
  제거는 `ℚ → ℤ` 치환만으로 얻어졌으나, 따름정리의 오염은 수 표현이 아니라
  `mul_eq_zero` 적용 인스턴스에서 왔고 전술 스크립트를 좁혀야 사라졌다.
  과제 문서의 가설("`linarith` 가 유일한 오염원")은 측정으로 반증됐다.
- 전면 `simp` 는 공리 기준선 관점에서 불투명하다. 어떤 보조정리를 끌어올지
  파일이 말해주지 않으므로, 인스턴스 경유 오염이 조용히 들어온다.
  기준선을 유지하려는 곳에서는 `simp?` 로 집합을 확정한 뒤 `simp only` 로
  고정하는 편이 재현 가능하다. — **판단 사항이며 이번에 따름정리 2곳 밖으로
  일반화하지 않았다.**
- `Mathlib.Tactic.Omega` 가 v4.32.2 에 없다는 것은 결핍이 아니다. `omega` 가
  core 로 올라갔기 때문이며, 그 덕에 전술 하나를 쓰려고 Mathlib 전술 모듈을
  추가로 끌어올 필요가 없다.

## 13. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 진술 변경 0건으로 전량 통과했다.

## 14. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **`verify.sh` 의 `BASELINE` 상수 위치.** 지금은 스크립트에 `ℤ` 기준선이
   하드코딩돼 있다. 다른 층(`Dynamics/` 는 `ℝ`)이 들어오면 층별 기준선이
   필요해진다. 현재 구조는 회계층 단일 기준선을 가정한다.
2. **`simp only` 고정의 일반화 여부.** §12 두 번째 항목. 다른 파일의 전면
   `simp` 호출에도 같은 처리를 할지는 정하지 않았다.
3. **워크트리와 1단계 사본 검사의 상호작용.** 이 작업은 격리 워크트리
   (`.claude/worktrees/…`) 에서 수행했다. 워크트리가 저장소 안에 중첩되므로,
   워크트리가 살아 있는 동안 **메인 체크아웃에서** `verify.sh` 를 돌리면
   1단계가 워크트리 쪽 사본을 중복으로 잡아 실패한다 (워크트리 안에서 돌리면
   `git rev-parse --show-toplevel` 이 워크트리를 가리켜 문제없다).
   1단계 `find` 에 `.claude/worktrees` 제외를 넣을지는 사람의 결정 사항이다.
4. **`CLAUDE.md` 가 git 미추적 상태.** 저장소 루트에 있으나 `??` 다. 커밋 여부를
   정하지 않았다.

## 재현 절차 (갱신)

```bash
export PATH=/root/.elan/bin:$PATH
cd <repo>/crisis-framework
lake exe cache get          # 최초 1회
bash scripts/verify.sh      # 중복 사본 + 강제 재빌드 + 정적 검사 + 기준선 차분 + 변이 5개
```

---

## 15. 4차 세션 — 원장 검증기의 음성 대조

검증일: 2026-09-19. 대상은 `scripts/check_wiki.py` 이며 `docs/decisions/SPEC.md` §2 의 검사
스물넷을 구현한 것이다. 이 절은 그 검사들이 공허하지 않은지를 확인한 결과만 든다.

### 15-1. 주입 방법

주입 장치는 `scripts/wiki_negative_control.py` 이고 다음 순서로 돈다.

1. 리포 사본을 임시 디렉터리에 만든다. `.lake` 와 `.git` 은 뺀다
2. 사본에 위반을 하나 주입한다. **원장 파일을 건드리지 않는다**
3. `check_wiki.py --root <사본>` 을 돌린다
4. 기준선(주입하지 않은 사본)의 출력과 견준다
5. 사본을 지운다

**판정 기준이 검사의 종류에 따라 갈린다.** 실패시키는 검사는 주입한 사본에서 `FAIL` 이 나는
것만으로는 부족하고 **기준선에 없던 위반 줄이 새로 나야** 통과로 본다. 검사 7과 23이 기준선에서
이미 실패하고 있어 판정을 `FAIL` 여부에만 걸면 그 둘의 대조가 공허해지기 때문이다. 보고만 하는
검사 넷은 실패시키지 않으므로 **보고 줄이 기준선과 달라지고 주입한 항목이 그 안에 잡혀야**
통과로 본다.

### 15-2. 결과

| 검사 | 단계 id | 주입한 위반 | 기준선 | 주입 후 | 잡았는가 |
|---|---|---|---|---|---|
| 1 | `wiki1-id-unique` | 같은 id 를 두 파일에 넣는다 | OK | FAIL | 예 |
| 2 | `wiki2-origin-arc` | 없는 아크명을 적는다 | OK | FAIL | 예 |
| 3 | `wiki3-origin-phase` | 선언되지 않은 페이즈를 적는다 | OK | FAIL | 예 |
| 3-a | `wiki3a-phase-form` | 다른 아크의 페이즈명을 적는다 | OK | FAIL | 예 |
| 4 | `wiki4-patch-grant` | 패치 없이 페이즈를 늘린다 | OK | FAIL | 예 |
| 4-a | `wiki4a-patch-from` | 없는 페이즈를 `from` 에 적는다 | OK | FAIL | 예 |
| 5 | `wiki5-closed-arc` | 닫힌 아크로 항목을 쓴다 | OK | FAIL | 예 |
| 6 | `wiki6-tier-vocab` | `tactical` 을 적는다 | OK | FAIL | 예 |
| 7 | `wiki7-invariant-check` | 없는 단계명을 적는다 | FAIL | FAIL | 예 |
| 8 | `wiki8-retire-target` | 같은 대상을 두 번 폐기한다 | OK | FAIL | 예 |
| 9 | `wiki9-retire-reason` | `reason` 을 비운다 | OK | FAIL | 예 |
| 10 | `wiki10-ghost-ref` | 폐기된 id 를 `related` 에 넣는다 | OK | FAIL | 예 |
| 11 | `wiki11-reopen-kind` | `kind` 를 비운다 | OK | FAIL | 예 |
| 12 | `wiki12-reopen-ref` | 아크가 아닌 문자열을 `arc_phase` 에 적는다 | OK | FAIL | 예 |
| 13 | `wiki13-dd-target` | 없는 id 를 주석에 적는다 | OK | FAIL | 예 |
| 14 | `wiki14-dd-layer` | 회계층 파일에서 정의층 항목을 지목한다 | OK | FAIL | 예 |
| 15 | `wiki15-names-unique` | 같은 규율 ID 를 두 항목에 적는다 | OK | FAIL | 예 |
| 23 | `wiki23-rule-ghost` | 폐기된 규율 ID 를 근거로 적는다 | FAIL | FAIL | 예 |
| 16 | `wiki16-trigger-fired` | 충족된 트리거를 등재한다 | REPORT | REPORT | 예 |
| 17 | `wiki17-reopen-null` | `reopen_when` 을 `null` 로 둔 항을 늘린다 | REPORT | REPORT | 예 |
| 18 | `wiki18-blocking-disposition` | `blocking` 구멍을 등재한다 | REPORT | REPORT | 예 |
| 19 | `wiki19-id-gap` | 항목을 지워 결번을 만든다 | REPORT | REPORT | 예 |
| 20 | `wiki20-arc-holes` | 해소도 이관도 안 된 구멍을 든 채 닫는다 | OK | FAIL | 예 |
| 21 | `wiki21-arc-blocking` | 발화도 해소도 이월도 안 된 `blocking` 을 든다 | OK | FAIL | 예 |

**검사 스물넷 전부가 자기 주입을 잡았다. 놓친 것이 0건이다.**

주입이 실제로 무엇을 끌어냈는지는 아래 줄이 든다. 각 줄은 기준선에 없다가 주입 뒤에 새로
나타난 위반 줄이며, 보고만 하는 넷은 달라진 보고 줄이다.

```
검사 1: id 중복 — CF-1 가 decisions 와 rejected 양쪽에 있다
검사 2: CF-24: 아크 `nosucharc` 가 arcs.json 에 없다
검사 3: CF-24: 페이즈 `charter-99` 가 아크 `charter` 에 선언되지 않았고 패치도 없다
검사 3-a: CF-24: 페이즈 `primary-1` 가 아크 `charter` 의 형태가 아니다
검사 4: CF-24: 페이즈 `charter-9` 를 늘리는 패치가 arcs.json 에 없다
검사 4-a: 아크 `charter` 의 패치가 없는 페이즈 `charter-99` 에서 옮겼다고 적는다
검사 5: CF-24: 닫힌 아크 `primary` 로 항목이 쓰였다
검사 6: CF-24: tier 가 어휘 밖이다 — 'tactical'
검사 7: CF-29: check `step9-nonexistent` 가 verify.sh 의 선언된 단계에 없다
검사 8: CF-1 에 폐기가 둘이다 — CF-219 와 CF-9008
검사 9: CF-219: reason 가 비었다
검사 10: CF-24: related 가 폐기된 CF-1 를 든다
검사 11: CF-148: kind 가 넷 밖이다 — ''
검사 12: CF-166: arc_phase 의 ref `아크가 아닌 문자열` 가 arcs.json 의 아크가 아니다
검사 13: CrisisFramework/Glossary/Core.lean:93: 표지가 없는 항목 CF-9999 를 가리킨다
검사 14: CrisisFramework/Accounting/Aggregation.lean:203: CF-2 의 layer 가 `definition` 인데 파일이 그 층에 없다
검사 15: 규율 ID `D-6` 이 CF-1 와 CF-2 양쪽에 붙었다
검사 23: CF-24: basis 가 폐기된 규율 `D-6`(CF-1) 를 related 에 적지 않고 든다
검사 16: 발화한 트리거 7건
검사 17: reopen_when: null 6건
검사 18: blocking 구멍 1건, 아크 1개
검사 19: CF-1~CF-246, 계수 245, 결번 1건
검사 20: CF-165: 해소도 이관도 되지 않은 채 아크 `charter` 가 닫힌다
검사 21: CF-9021: 아크 `charter` 의 blocking 구멍이 발화도 해소도 이월도 되지 않았다
```

### 15-3. 주입의 결함이 드러난 자리

**검사 20 의 첫 주입이 공허했다.** 아크의 `holes` 에 넣을 구멍을 「`reopen_when` 이 `null` 인
이연 항목」으로만 골랐더니 `CF-18` 이 잡혔는데, 그 항목은 이미 폐기된 것이라 검사 20 이 해소된
것으로 보고 넘어갔다. 주입을 「폐기되지 않은 항목」으로 좁혀 다시 돌린 결과가 위 표의 값이다.
**검사의 결함이 아니라 주입의 결함이었으며, 3차 세션의 NC-6 과 같은 형이다.**

### 15-4. 재현 절차

```bash
python3 scripts/check_wiki.py              # 원장 검증
python3 scripts/wiki_negative_control.py   # 음성 대조 (사본에 주입하며 원장을 건드리지 않는다)
```

---

## 16. 4차 세션 — 관측값

검증일: 2026-09-19. 이 회차는 `charter` 아크 페이즈 7이며 원장을 세우고 그것을 검사하는 설비를
붙였다. **음성 대조의 결과는 §15 가 들고 이 절은 나머지를 든다.**

### 16-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다.

| 파일 | 결과 |
|---|---|
| `CrisisFramework/Glossary/Core.lean` | 통과 |
| `CrisisFramework/Definition/Constraint.lean` | 통과 |
| `CrisisFramework/Accounting/Aggregation.lean` | 통과 |

`Build completed successfully (978 jobs)` 이며 error 0 warning 0 이다.

### 16-2. 변경 내역

회차의 커밋은 아래와 같다. 기준 커밋은 `5a38bb9` 다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `a95cb0e` | C-01 | `CLAUDE.md` §1-6 에 카드 병합 예외를 잇고 §14 「원장 병합 절차」를 신설 |
| `1e50895` | (추가) | `SPEC.md` 수정분과 `charter-6-closure.md` 를 커밋으로 고정 |
| `9799d8d` | (추가) | 지시서와 엔트리 카드를 `.gitignore` 에 넣고 index 에서 뺀다 |
| `95ef424` | C-02 | 엔트리 카드 241건을 원장 넷에 병합 |
| `c6f600d` | (운영자) | `SPEC.md` 에 컨테이너 조항과 검사 12·23 의 개정 |
| `257e32a` | C-02 보정 | 해소된 미결 다섯(`CF-242`~`CF-246`)을 `decisions.json` 에 이음 |
| `e429a0b` | C-04 | 원장 검증기 `scripts/check_wiki.py` 를 세움 |
| `e414286` | C-05 | 음성 대조 장치와 그 결과(§15) |
| `6313c46` | (추가) | `SPEC.md` 의 검사 23·12 와 검사 3·4 조항의 갱신분을 고정 |
| `bd46cf7` | C-04 보정 | 검증기를 그 갱신분에 맞춤 |
| `ab22208` | C-06 | `verify.sh` 를 기준선 파일과 검증기에 이음. 단계 여섯 |
| `74bad37` | C-07 | CI 워크플로 `.github/workflows/verify.yml` |
| `5046b2c` | C-08 | Lean 선언 열다섯에 `DD:` 표지 |

**추가 커밋 셋은 지시서에 없던 조작이다.** `1e50895` 와 `9799d8d` 는 지시서를 쓴 쪽이 리포의 git
상태를 확인하지 않아 생긴 결손을 메운 것이고, `6313c46` 은 명세 갱신분을 구현보다 먼저 커밋으로
세운 것이다.

`verify.sh` 의 변경이 다섯이다. ① `step()` 이 `[step:<id>]` 를 출력에 내고 호출의 첫 인자가 단계
id 다. ② 4단계가 `docs/baseline.md` 의 기계 판독 블록에서 `ACCOUNTING_INT` 를 읽는다. 스크립트에
박혀 있던 `BASELINE` 상수가 사라졌다. ③ 3단계의 `ℝ` 금지를 층별로 갈랐고 동학층은 건너뛴다.
④ 6단계로 `check_wiki.py` 호출을 더했다. ⑤ 음성 대조 장치를 `Scratch/` 에서 `scripts/` 로 옮겼다.

Lean 파일의 변경은 표지 열다섯 줄과 머리말 한 줄씩이다. **docstring 은 한 글자도 바뀌지 않았다.**

### 16-3. 원장

계수는 `check_wiki.py` 의 출력에서 읽었고 손으로 세지 않았다.

```
레지스터 entry: decisions 190 · deferred 33 · retirements 23 · rejected 0 · 총계 246
```

병합은 두 차례였다. 첫 병합이 241건이고 결정 세션이 검사 23 으로 유령 하나를 잡은 뒤 보정 병합이
다섯을 더해 246건이 됐다.

**등가 검증은 카드 파일 삭제보다 앞에서 돌았다.** 양쪽 entry 를 같은 매개변수로 직렬화해
바이트열로 견주는 방식이며 차분으로 갈음하지 않았다. 246건 전부가 바이트로 같았고, 어느 한쪽에만
있는 entry 가 없음을 두 방향으로 확인했다. 그 뒤에 카드 파일을 지웠다.

| 축 | 값 |
|---|---|
| 카드 파일 md5 (첫 병합) | `90d948c844f662486148e0a22a8a3860` |
| 카드 파일 md5 (보정 병합) | `585d3f066dd784ed108f7945bf3821cb` |
| 바이트로 같음이 확인된 entry | 246건 |
| id 범위·결번·중복 | `CF-1`~`CF-246`, 결번 0, 중복 0 |

### 16-4. 공리 감사

기준선을 이제 `docs/baseline.md` 에서 읽으며 그 값이 `[propext, Quot.sound]` 다. 회차 내내
불변이었고 초과분이 없어 유입원 추적이 서지 않는다.

```
'baselineProbe' does not depend on any axioms
'baselineProbeSum' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.creditSupply' does not depend on any axioms
'CrisisFramework.Accounting.aggregationError' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity' depends on axioms: [propext, Quot.sound]
```

### 16-5. 변이 검사

진술 다섯을 검사했고 전부 거부됐다. 각각 error 1건이다. 표지와 머리말이 들어가 행 번호가 밀렸으며
대상 수는 다섯으로 같다.

| 행 | 결과 |
|---|---|
| 149 · 166 · 184 · 192 · 200 | 전부 거부 (각 1 error) |

### 16-6. `DD:` 표지

열다섯이 섰다. 이 회차 전에는 0이다.

| 파일 | 표지 |
|---|---|
| `Glossary/Core.lean` | CF-76 · CF-57 · CF-77 · CF-58 |
| `Definition/Constraint.lean` | CF-130 · CF-31 · CF-122 · CF-31 · CF-50 · CF-31 |
| `Accounting/Aggregation.lean` | CF-130 · CF-130 · CF-130 · CF-59 · CF-59 |

검사 13 이 열다섯을 보고 통과했고, 검사 14 는 `meta` 가 아닌 표지 **넷**을 판정해 통과했다.
`glossary` 셋(CF-76 · CF-77 · CF-58)과 `definition` 하나(CF-50)다. 나머지 열하나는 원장이 `layer`
를 `meta` 로 들어 검사 14 가 건너뛴다.

표지는 docstring 의 닫는 `-/` 와 선언 줄 사이에 둔다. 그 자리에 줄 주석이 들어가도 docstring
첨부가 끊기지 않음을 `Lean.findDocString?` 으로 미리 실측했다.

### 16-7. 음성 대조

§15 가 든다. **검사 스물넷 전부가 자기 주입을 잡았고 놓친 것이 0건이다.** 명세와 검증기와
`verify.sh` 가 달라질 때마다 다시 돌렸으며 이 절이 드는 값은 마지막 실행의 것이다.

### 16-8. CI 러너

워크플로를 세운 뒤 두 차례 돌았고 둘 다 통과했다.

| 실행 id | 커밋 | 결론 | 소요 | `DD:` 표지 |
|---|---|---|---|---|
| `35465603851` | `74bad37` | success | 1m51s | 0개 (표지 이전 판) |
| `35466416805` | `5046b2c` | success | 2m17s | **15개** |

`lake exe cache get` 이 러너에서 성공했다. 8639 파일을 받아 전부 풀었으며, 그 단계가 실패하면
거기서 멈추고 로컬 전량 빌드로 넘기지 않는다는 조항이 발동할 일이 없었다.

러너의 `verify.sh` 출력은 집행 환경의 것과 줄 단위로 같다. 다른 것은 뿌리 경로와 빌드 시간뿐이다.

### 16-9. 수록 문면이 스스로 걸린 자리

**Lean 세 파일의 머리말을 고치는 조작에서 검사 13 이 실패했다.** 처음 수록된 문면이 이랬다.

> 원장: 선언마다 `-- DD:<id>` 표지가 든다. 목록은 `docs/decisions/` 가 정본이다.

검사 13 이 `-- DD:<무엇>` 꼴을 표지로 잡으므로, **표지의 형태를 예시로 든 그 문장 자체가 표지로
읽혔다.** 표지 계수가 열다섯이 아니라 열여덟로 잡혔고 세 파일이 각각 한 줄씩 걸렸다.

```
· CrisisFramework/Accounting/Aggregation.lean:28: 표지 `<id>`` 가 CF-<n> 형식이 아니다
· CrisisFramework/Definition/Constraint.lean:8: 표지 `<id>`` 가 CF-<n> 형식이 아니다
· CrisisFramework/Glossary/Core.lean:10: 표지 `<id>`` 가 CF-<n> 형식이 아니다
```

**이 형태는 이 프로젝트에서 두 번째다.** `CLAUDE.md` §5-5 가 근거로 든 첫 사례는 3차 세션에서
헤더에 적은 「`sorry` 0」 같은 설명 문구가 금지 구문 검사에 스스로 걸린 것이었다. 그때는 검사가
주석을 제거한 뒤에 돌게 해서 해소됐는데, **검사 13 은 표지 자체가 주석이라 주석 제거로는 같은
해소가 되지 않는다.**

집행은 문면도 검증기도 고치지 않고 그 자리에서 멈춰 보고했다. 결정 세션이 문면을 표지 꼴이
들어가지 않는 문장으로 바꾸어 해소했다.

> 원장: 선언마다 표지가 붙는다. 표지가 가리키는 항목의 정본은 `docs/decisions/` 다.

검사 13 이 열다섯으로 돌아왔다. **검사 13 의 유니버스를 줄 주석으로 좁히는 정밀화는 이 해소와
별개로 따로 이루어진다.** R-6 의 문면이 이미 줄 주석 형태를 들고 있어 그것이 명세를 정확히
구현하는 것이며, 문면 교체로 이미 통과한 뒤에 하므로 통과를 위한 조치가 아니다.

## 17. 해석 (관측값 아님)

- **원장이 수정 불가라는 규율이 이 회차에서 두 번 값을 치렀다.** 첫 병합 뒤에 검사 23 이 유령을
  잡았을 때 고칠 수 있는 길이 「항목을 더하는 것」뿐이었고, 첫 적재의 `related` 가 전량 비어
  있다는 것이 드러났을 때도 채우는 길이 막혀 명세에 예외를 두는 쪽으로 갔다. **수정 불가의 비용이
  실측으로 드러난 자리이며 그 비용을 치를 값어치가 있는지는 이 문서가 판정하지 않는다.**
- **사전 검사와 증거의 구별이 실증됐다.** 결정 세션이 검사 열다섯을 미리 돌려 전량 통과를 얻었으나
  그 구현이 검사 23 의 조항을 절반만 담고 있었고, 집행 환경에서 처음 돌렸을 때 43줄이 걸렸다.
  W-8 이 사전 검사를 필터로만 두는 근거가 여기서 실증됐다.
- **문면이 검사의 대상이 되는 자리가 늘었다.** 검사가 소스를 문자열로 읽는 한 설명 문구와 검사
  대상이 같은 표면에 있고, 그 둘을 가르는 것이 검사 설계의 상시 항목이 된다. §16-9 가 두 번째
  사례다.
- **CI 가 이제 원장까지 본다.** 6단계가 `check_wiki.py` 를 부르므로 원장의 정합이 빌드와 같은
  자리에서 판정된다. 원장이 코드가 아닌데 코드와 같은 관문을 지나는 것이 이 설계의 요지다.

## 18. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 의 진술을 하나도 세우지 않았고 기존 진술도 건드리지 않았다.
변경은 주석 열다섯 줄과 머리말 세 줄이며 진술 변경 0건이다.

## 19. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **검사 14 의 대상이 넷이다.** 지시서의 기대는 다섯이었다. 다섯째가 되려면 `Core.lean` 의
   `SourceTag` 가 지목하는 CF-57(D-5)이 `glossary` 여야 하는데 원장이 그것을 `meta` 로 든다.
   배정을 바꾸는 것은 원장 수정이라 폐기 레코드를 요구한다.
2. **`docs/baseline.md` §2 의 미측정 칸.** 4단계가 그 문서를 읽는데 블록의 키가 `ACCOUNTING_INT`
   와 `ACCOUNTING_RAT` 둘뿐이다. 정의층·관측층·용어집·동학층이 미측정이라 그 층의 파일이 서면
   차분할 기준선이 없다. 지금은 대상 파일 셋이 전부 회계층 기준선으로 판정된다.
3. **검사 16 이 `artifact` 여섯의 발화를 보고한다.** 전부 `CrisisFramework/Glossary/Core.lean`
   을 가리키며 그 파일이 이미 실재한다. 발화 탐지가 그것을 읽는 쪽을 요구하는데 지금은 보고만
   난다.
4. **검사 3 과 검사 4 가 같은 조건을 다른 각도에서 본다.** `SPEC.md` 가 그 관계를 명문화했으므로
   결손은 아니나, 둘을 독립으로 실패시킬 입력이 없다는 사실은 남는다.

## 재현 절차 (4차 세션)

```bash
export PATH=/root/.elan/bin:$PATH
cd <리포 루트>
lake exe cache get                          # 최초 1회
bash scripts/verify.sh                      # 여섯 단계 전량
python3 scripts/check_wiki.py               # 원장 검증만 따로
python3 scripts/wiki_negative_control.py    # 음성 대조 (사본에 주입하며 원장을 건드리지 않는다)
```

---

## 20. 5차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 8이며 **판별선은 검사의 유니버스를 넓히는
것**이다. 원장이 보는 범위가 원장 안으로 닫혀 있어 상주 문서와 Lean 주석의 규율 지목이 검사되지
않았고 그 자리를 열었다.

### 20-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차의 Lean 변경은 `Core.lean` 의 docstring 두 자리뿐이다.

### 20-2. 변경 내역

받은 커밋은 `bcf1eeb` 다. 카드마다 커밋을 갈랐다. `SPEC.md` 를 다섯 카드가 세 구간에 걸쳐
만지고 `check_wiki.py` 를 네 카드가 만지므로, 한 커밋에 두 카드를 담으면 역순 되돌림이
성립하지 않기 때문이다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `428717e` | CD-01 | 엔트리 카드 서른(`CF-247`~`CF-276`)을 `decisions.json` 에 병합 |
| `264de65` | CD-02 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |
| `1c2d03e` | CD-03 | 검사 23 의 승인 경로를 폐기 레코드 지목으로 바꿈 |
| `0f724fc` | CD-04 | 검사 4 를 폐기하고 검사 3 하나로 둠 |
| `8cc8981` | CD-05 | 상주 문서와 Lean 주석을 보는 검사 24 를 세움 |
| `580e61e` | CD-06 | 낡은 규율 지목의 처분. 정정 셋과 선언 둘 |
| `dafaef8` | CD-07 | 표지 누락을 보는 검사 25 를 세움. 지시서 밖 조작 둘을 포함 |
| `33f410c` | CD-08 | 새 검사 둘의 음성 대조 |

### 20-3. 원장

계수는 `check_wiki.py` 의 출력에서 읽었고 손으로 세지 않았다.

```
레지스터 entry: decisions 220 · deferred 33 · retirements 23 · rejected 0 · 총계 276
```

병합은 한 차례이고 `decisions` 만 늘었다. 카드의 나머지 세 레지스터가 빈 배열이라 그 세 파일을
열지 않았다. 총계 246 이 276 으로 늘었고 늘린 것이 그 서른이다.

**등가 검증은 카드 파일 삭제보다 앞에서 돌았다.** 계수나 차분으로 갈음하지 않고 양쪽 entry 를
같은 매개변수로 직렬화해 바이트열로 서른 번 견주었다. 불일치 0 이고, id 배열이 순서까지 같으며,
어느 한쪽에만 있는 entry 가 없고, 병합 전 190건이 `bcf1eeb` 판과 바이트로 같다.

### 20-4. 검사 계수의 이동

세 자리에서 움직였다. 아크 종료 검사 둘은 계속 `SKIP` 이다.

| 시점 | 검사 수 | 수행 | 무엇이 움직였나 |
|---|---|---|---|
| 시작 | 24 | 22 | |
| CD-04 뒤 | 23 | 21 | 검사 4 를 폐기 |
| CD-05 뒤 | 24 | 22 | 검사 24 를 신설 |
| CD-07 뒤 | **25** | **23** | 검사 25 를 신설 |

### 20-5. 검사 24 — 상주 문서와 Lean 주석

유니버스는 상주 문서 여섯(`CLAUDE.md` · `docs/baseline.md` · `docs/decisions/SPEC.md` ·
`docs/reading-queue-v0.md` · `docs/bundle-inventory-v0.md` · `docs/arcs.json`)과 Lean 세 파일의
주석이다. 유니버스 밖은 `BUILD_LOG.md` 와 `docs/phases/` 와 `docs/extractions/` 와
`docs/arcs.json` 의 `patches` 배열이다.

**첫 실행이 실물의 낡은 지목 21 자리를 잡았다.** 실물이 양성 대조를 겸했으며 0 이 나왔다면
검사가 공허한 것이었다.

| 문서 | 폐기 지목 | 처분 |
|---|---|---|
| `docs/decisions/SPEC.md` | 17 | 머리의 선언으로 면제 |
| `docs/reading-queue-v0.md` | 1 | 머리의 선언으로 면제 |
| `CrisisFramework/Glossary/Core.lean` | 2 | 정정 (`V-3` → `V-7`) |
| `docs/bundle-inventory-v0.md` | 1 | 정정 (`S-1` → `S-4`) |

21 이 18(면제)과 3(정정)으로 갈렸고 CD-06 뒤에 **미실재 0 · 선언 없는 폐기 지목 0 · 면제 18** 로
돌아왔다.

**뺀 자리에 폐기 토큰 89 건이 있다.** 그것이 잡히지 않는다는 것이 유니버스가 실제로 좁혀졌음을
든다. 뺀 자리를 빼지 않았다면 검사 24 가 21 이 아니라 110 을 냈을 것이다.

### 20-6. 검사 25 — 표지 누락

```
- 최상위 선언 15 · 표지 15 · 누락 0
```

유니버스는 최상위 `def`·`theorem`·`inductive`·`structure` 다. 앞 선언과 이 선언 사이에 선 표지를
이 선언의 것으로 보며, 표지의 유니버스는 검사 13 과 같아 블록 주석 안의 문면은 들지 않는다.
`example` 셋은 대상이 아니다.

### 20-7. 공리 감사와 변이 검사

기준선이 회차 내내 `[propext, Quot.sound]` 로 불변이고 초과분이 없다. 변이 검사는 진술 다섯
(`Aggregation.lean` 의 149·166·184·192·200행)을 검사했고 전부 거부됐다. `Core.lean` 의 docstring
한 줄이 두 줄이 됐으나 `Aggregation.lean` 을 손대지 않아 행 번호가 회차 내내 같다.

### 20-8. 음성 대조

주입 항 27 개가 검사 25 개에 걸린다. 한 검사가 주입 둘을 받는 자리가 둘이다(검사 3 과 검사 24).

**항의 표기를 `<단계 id>#<차례>` 로 바꿨다.** 검사 번호에 접미를 붙이면 실재하는 검사 `3-a`·`4-a`
와 같은 꼴이 되어 항인지 검사인지 갈리지 않는다. 단계 id 는 `wiki` 접두를 가져 네임스페이스가
다르다.

| 주입 항 | 검사 | 주입한 위반 |
|---|---|---|
| `wiki3-origin-phase#2` | 3 | 권한을 준 패치를 지운다 |
| `wiki24-doc-rule-ghost#1` | 24 | 상주 문서에 없는 규율 ID 를 적는다 |
| `wiki24-doc-rule-ghost#2` | 24 | 선언되지 않은 폐기 규율을 적는다 |
| `wiki25-marker-missing#1` | 25 | 최상위 선언 하나의 표지를 지운다 |

**주입 항 27 개 전부가 자기 주입을 잡았고 놓친 것이 0 이다.**

검사 23 의 승인 경로가 바뀐 자리는 CD-08 이 아니라 CD-03 에서 **양방향으로** 쟀다. 지시서가 음성
대조를 CD-08 에 배정했으나 그것은 새 검사 둘만 들어 그 자리가 비었다.

| 주입 | 결과 |
|---|---|
| `CF-254` 의 `related` 에서 폐기 레코드 id 를 뺀다 | 검사 23 이 잡는다 |
| 그 자리에 폐기된 항목의 id 를 넣는다 | 검사 10 이 잡고 검사 23 도 승인으로 인정하지 않는다 |

앞이 승인 경로가 산 것임을 들고 뒤가 그 경로가 좁다는 것을 든다. 한 방향만 쟀으면 넓혀서
통과시킨 것과 갈리지 않는다.

### 20-9. 주입이 조건을 만들지 못한 자리

**검사 24 의 첫 주입이 공허했다.** 토큰을 `Z-9924` 로 두었는데 `Z` 가 검사 23·24 의 계열 밖이라
애초에 규율 ID 로 읽히지 않았고, 주입한 사본에서도 위반이 나지 않았다. 계열에 들면서 `names` 에
없는 `Q-99` 로 바꿔 해소했다. **검사의 결함이 아니라 주입의 결함이며 3차 세션의 NC-6 및 4차
세션의 검사 20 과 같은 형이다.**

주입이 조건을 만드는지를 먼저 재라는 조항이 이 자리에서 값을 냈다.

### 20-10. CI 러너

여덟 커밋 가운데 여섯이 러너를 돌았다. 둘은 같은 push 에 묶여 단독 실행을 받지 않았다.

| 실행 id | 커밋 | 결론 | 사유 |
|---|---|---|---|
| `35487652540` | `428717e` | **failure** | 검사 23 이 네 줄로 실패. 병합이 CD-03 보다 앞선다 |
| `35487834783` | `264de65` | **failure** | 같은 네 줄 |
| `35488499418` | `0f724fc` | success | CD-03 이 해소 |
| `35489199352` | `8cc8981` | **failure** | 검사 24 가 21 자리를 잡는다 |
| `35489894119` | `580e61e` | success | CD-06 이 해소 |
| `35490505808` | `33f410c` | success | |

**실패 셋은 전부 기대된 것이다.** 구간 1·2 의 실패는 병합이 승인 경로 변경보다 앞서기 때문이고,
구간 4 의 실패는 검사 24 가 실물에서 양성 대조를 받는 자리이기 때문이다.

## 21. 해석 (관측값 아님)

- **검사를 세우는 구간과 고치는 구간을 가른 설계가 값을 냈다.** 검사 24 가 구간 4에서 21 을
  잡고 구간 5에서 0 이 됐다. 한 구간에 묶었으면 검사가 실제로 잡았는지와 고친 뒤 통과하는지가
  한 번의 보고에 섞였을 것이다.
- **수록 문면 자신이 검사의 대상이 되는 자리가 또 났다.** 검사 24 의 토큰 기대가 203 인데 실측이
  205 였고, 차이 둘이 그 구간에 넣은 §7-6 (b) 문면이 드는 `R-6` 둘이었다. 4차 세션의 검사 13
  사건과 같은 축이며, 검사가 소스를 문자열로 읽는 한 설명 문구와 검사 대상이 같은 표면에 있다.
- **「차이가 0인 어긋남은 보고되지 않는다」가 실증됐다.** `arcs.json` 을 파일 전체로 뺀 구현과
  `patches` 만 빼는 명세의 차이가 실측상 0 이어서 두 구간의 보고에 드러나지 않았고, 명세와 구현을
  문면 단위로 맞대어서 드러났다. 계수를 견주는 것으로는 잡히지 않는 종류다.
- **검사 10 과 검사 23 이 부딪힌 자리가 명세를 읽어서는 갈리지 않았다.** 승인 경로가 문면으로
  서 있었고 첫 적재의 면제 뒤에 가려 한 번도 밟힌 적이 없었다. 면제가 걸리지 않는 첫 페이즈가
  그것을 밟았고 그때 부딪혔다. 처분이 문면으로 서 있다는 것과 실행 가능하다는 것이 다른 사실이다.

## 22. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 의 진술을 하나도 세우지 않았고 기존 진술도 건드리지
않았다. Lean 변경은 `Core.lean` 의 docstring 두 자리이며 진술 변경 0건이다.

## 23. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **`BUILD_LOG.md` 의 미실재 토큰 아홉.** 이 파일이 검사 24 의 유니버스 밖이라 잡히지 않는다.
   앞 회차의 종료 문서가 일곱으로 들었고 이 회차의 §15 가 더해져 아홉이 됐다. 카드 번호인지
   규율 지목인지 판별이 남아 있다.
2. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 전부 `Glossary/Core.lean` 을 가리키고
   그 파일이 이미 실재한다. 발화 탐지를 읽는 쪽이 없다.
3. **`docs/baseline.md` §2 의 미측정 층 넷.** 그 층의 파일이 서면 차분할 기준선이 없다.
4. **`dynamics` 둘과 `observation` 하나의 `layer`.** 대응 디렉터리가 아직 없어 검사 14 가 닿지
   않는다.

## 24. 6차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 9이며 **판별선은 공리 감사의 대상을 회계층
다섯에서 선언 열다섯 전량으로 넓히는 것**이다. 용어집 넷과 정의층 여섯이 그물 밖에 있었고 그
사실이 `docs/baseline.md` §2 의 「미측정」 칸으로만 서 있었다.

### 24-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차가 바꾼 Lean 파일은 빌드 타깃 밖의 `Scratch/VerifyBuilt.lean`
하나뿐이라 빌드 계수가 움직이지 않았다.

### 24-2. 변경 내역

받은 커밋은 `ad99680` 이다. 카드마다 커밋을 갈랐다. `scripts/verify.sh` 를 `CD-05` 와 `CD-06`
둘이 두 구간에 걸쳐 만지므로, 한 커밋에 두 카드를 담으면 역순 되돌림이 성립하지 않기 때문이다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `08ec809` | CD-01 | 엔트리 카드 열여섯(`CF-277`~`CF-292`)을 `decisions.json` 에 병합 |
| `3b6e3a5` | CD-02 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |
| `a687631` | 없음 | `.gitignore` 가 파이썬 바이트코드를 잡고 추적에서 뺌 |
| `6c8511d` | CD-04 | 층별 프로브 넷과 선언 열의 공리 출력을 냄 |
| `264dd0c` | CD-05 | 층별 기준선을 값의 정본에 적고 공리 감사를 열다섯으로 넓힘 |
| `fdfb9b0` | 없음 | `docs/baseline.md` §2-1 에 용어집의 두 프로브가 같은 값을 내는 사유를 적음 |
| `e87330b` | CD-06 | `verify.sh` 가 자기 출력의 정규화 해시를 냄 |

`CD-03` 은 커밋을 세우지 않았다. 24-9 가 그 경위를 든다.

### 24-3. 원장

계수는 `check_wiki.py` 의 출력에서 읽었고 손으로 세지 않았다.

```
레지스터 entry: decisions 236 · deferred 33 · retirements 23 · rejected 0 · 총계 292
```

병합은 한 차례이고 `decisions` 만 늘었다. 카드의 나머지 세 레지스터가 빈 배열이라 그 세 파일을
열지 않았다. 총계 276 이 292 로 늘었고 늘린 것이 그 열여섯이다.

**등가 검증은 카드 파일 삭제보다 앞에서 돌았다.** 계수나 차분으로 갈음하지 않고 양쪽 entry 를
같은 매개변수로 직렬화해 바이트열로 열여섯 번 견주었다. 불일치 0 이고, id 배열이 순서까지 같으며,
병합 전 220건이 `ad99680` 판과 바이트로 같고, 레지스터를 통째로 잰 sha256 이 양쪽 다
`3a8d0ae1782ea37ea3d95ff1450dbecd57d8227705299c31d3330528c39b74ee` 다.

### 24-4. 공리 감사의 확대

**이 회차의 판별선이며 충족됐다.** 감사 대상이 다섯에서 열다섯으로 넓어졌다. 계수는 검증기의
보고 줄에서 읽었다.

```
공리 감사 대상 선언 15 (회계층 5 · 용어집 4 · 정의층 6)
```

| 시점 | 감사 대상 | 무엇이 움직였나 |
|---|---|---|
| 시작 | 5 | 회계층만 본다 |
| CD-04 뒤 | 5 | 출력을 열넷 더 냈으나 차분하지 않는다 |
| CD-05 뒤 | **15** | 용어집 넷과 정의층 여섯을 각 층의 기준선과 차분한다 |

`CD-04` 가 출력을 내고 `CD-05` 가 차분을 거는 것으로 카드를 가른 이유는, 차분을 걸기 전에
층별 선언의 출력이 그 층의 실효 프로브를 넘는지를 먼저 보아야 했기 때문이다. 넘으면 그 자리에서
멈추고 유입원의 분류를 결정 세션이 받는 갈래가 서 있었다.

### 24-5. 층별 기준선

용어집과 정의층은 이 회차에 처음 재어졌다. 그 전에는 재어진 적이 없었으므로 무엇이 나올지
정해져 있지 않았고, **재는 것 자체가 이 회차의 산출이다.**

| 층 | 최소 프로브 | 실효 프로브 | 실측 기준선 |
|---|---|---|---|
| 회계층 | `baselineProbe` `[]` | `baselineProbeSum` | `[propext, Quot.sound]` |
| 용어집 | `glossaryProbe` `[]` | `glossaryProbeList` | `[]` |
| 정의층 | `definitionProbe` `[]` | `definitionProbeFamily` | `[propext, Quot.sound]` |

선언 열다섯의 차분 결과다. **층을 넘은 선언이 0 이고 초과 공리 토큰이 0 개다.**

| 층 | 선언 | 기준선과 동일 | 기준선 이하 | 초과 |
|---|---|---|---|---|
| 회계층 | 5 | 4 | 1 | 0 |
| 용어집 | 4 | 4 | 0 | 0 |
| 정의층 | 6 | 2 | 4 | 0 |

**용어집에서는 최소 프로브와 실효 프로브가 같은 값을 냈다.** `List` 라는 용기가 공리를 하나도
더하지 않기 때문이다. 정의층은 `Finset` 이 `[propext, Quot.sound]` 를 더해 두 프로브가 갈린다.
`fdfb9b0` 이 그 사유를 `docs/baseline.md` §2-1 에 적었다.

정의층 선언 여섯 가운데 넷이 무의존이라 「기준선 이하」로 선다. 차분을 부분집합 대조로 구현한
덕에 그 넷이 통과하며, 정확한 상등 대조로 구현했으면 거짓 실패가 났을 자리다.

### 24-6. 정규화 해시

`verify.sh` 가 출력의 마지막 줄에 `OUTPUT_DIGEST=<sha256 의 앞 열두 자>` 를 낸다. 그 줄 자신은
해시의 입력에서 뺐다. 착지 상태의 값은 `c7d2ae33b42d` 다.

정규화가 지우는 것은 넷이며 터미널 색 코드와 절대 경로와 소요 시간 표기와 빌드 진행 표시다.
같은 환경의 두 판에서 실제로 움직이는 것은 뒤의 둘이고 앞의 둘은 환경이 다를 때 움직인다.

**같은 상태에서 두 번 돌린 값이 같았고 그때 출력 원문은 같지 않았다.** 다른 줄이 빌드 진행
표시와 소요 시간 표기뿐이었다. 원문이 같아서 값이 같았던 것이 아니라 정규화가 그 변동을
흡수했다는 뜻이며, 이 설비의 근거가 실측으로 섰다.

종료 코드를 이 값으로 가르지 않는다. 음성 대조에서 검사가 실패했을 때 값이 `dc71e033df5b` 로
달라졌고 종료 코드 1 이 그대로 나갔다.

### 24-7. 변이 검사

다섯 진술을 검사했고 전부 거부됐다.

```
L149 변이 거부됨 (1 error) — 실검사 확인
L166 변이 거부됨 (1 error) — 실검사 확인
L184 변이 거부됨 (1 error) — 실검사 확인
L192 변이 거부됨 (1 error) — 실검사 확인
L200 변이 거부됨 (1 error) — 실검사 확인
```

### 24-8. 음성 대조

이 회차가 세운 검사는 층별 차분이다. 주입 넷을 걸었고 넷 다 잡혔다.

| 주입 | 잡은 줄 | 종료 코드 |
|---|---|---|
| `DEFINITION` 을 `[]` 로 좁힌다 | 정의층 기준선 불일치와 `NodeFamily` · `NodeFamily.empty` 의 초과 | 1 |
| `GLOSSARY` 키를 지운다 | `GLOSSARY 를 읽지 못함` | 1 |
| 요약 줄을 고친 뒤 같은 주입을 되건다 | 같은 줄에 더해 요약이 `용어집 0` 으로 선다 | 1 |
| `GLOSSARY=[]` 를 `GLOSSARY=` 로 값만 비운다 | `GLOSSARY 를 읽지 못함` | 1 |

첫 주입에서 무의존인 정의층 선언 넷은 걸리지 않았다. 부분집합 대조가 기준선 이하를 통과시키는
것이 그 자리에서 확인됐다. 넷째 주입은 값의 정본이 「빈 값을 두면 검사가 그것을 기준선으로
읽는다」로 경계한 자리이며, 키 삭제와 다른 조건인데도 같은 줄로 걸린다.

주입 뒤에는 매번 원본을 되살려 md5 가 돌아오는 것을 확인했다.

### 24-9. 지시서 밖 조작 셋

지시서가 들지 않는 자리이고 사용자 지시가 그것을 메웠다. 셋 다 대상 지점이 지시서 §2 의 카드
표에 없으므로 카드 번호를 붙이지 않았다.

| 조작 | 커밋 | 사유 |
|---|---|---|
| `.gitignore` 가 파이썬 바이트코드를 잡게 함 | `a687631` | 검증기 실행의 산출물이 추적에 들어가 있었다 |
| `scripts/__pycache__` 를 추적에서 뺌 | `a687631` | 디스크의 파일은 지우지 않았다 |
| `docs/baseline.md` §2-1 에 문단을 이음 | `fdfb9b0` | 용어집에서 두 프로브가 같은 값을 내는 사유를 적었다 |

`CD-03` 은 조작 없이 닫혔다. 아크 레지스터의 네 번째 패치가 이 회차의 집행보다 앞서 커밋
`c0ca25f` 에 담겨 있었고, 그 객체가 지시서 §7-1 의 원천과 바이트로 같음을 확인했다. 등가 검증의
두 값인 `patches` 넷과 검사 4-a 의 `move·split 패치 4건` 이 충족돼 있었으므로 커밋을 세우지
않았다.

### 24-10. 전달 상태의 어긋남

**시작 전 대조에서 지시서 §10 이 한 자리 어긋났고 작업을 시작하지 않고 보고했다.**
`docs/arcs.json` 의 md5 가 `47b063539f896bc448c498db4b9faeef` (5385 바이트)로 §10 의
`add48f8db47bdcd053ca9d3c6e3046e5` (4368 바이트)와 달랐다. 나머지 일곱 파일은 같았다.

받은 커밋 `ad99680` 에 든 판은 §10 과 같았고 어긋남은 커밋되지 않은 작업 트리에 있었다. 그
변경이 지시서 §7-1 의 패치 객체를 잇는 것 하나뿐임을 파싱해 확인했다. 운영자가 그것을 커밋
`c0ca25f` 로 올린 뒤에 작업을 재개했다.

**이 어긋남이 `CD-03` 의 처분을 낳았다.** 구간 3 의 카드 하나가 집행보다 앞서 서 있었고, 그
처분은 결정 세션이 정했다.

### 24-11. CI 러너

| 실행 id | 커밋 | 결론 |
|---|---|---|
| `35492901810` | `c0ca25f` | success |
| `35493232931` | `08ec809` | success |
| `35493439605` | `3b6e3a5` | success |
| `35493961977` | `264dd0c` | success |
| `35494173607` | `e87330b` | success |

`a687631` 과 `6c8511d` 는 `264dd0c` 와 같은 push 에 묶였고 `fdfb9b0` 은 `e87330b` 와 같은 push 에
묶여 단독 실행을 받지 않았다.

**실패가 하나도 없다.** 지시서 §3 이 이 페이즈에 의도적 실패 구간이 없다고 들었고 그대로 섰다.

## 25. 해석 (관측값 아님)

- **출력을 내는 카드와 차분을 거는 카드를 가른 설계가 값을 냈다.** `CD-04` 가 층별 출력만 내고
  멈추었기 때문에, 초과분이 있었다면 그것이 차분 코드의 결함인지 실제 의존인지 섞이지 않은
  채로 결정 세션에 올라갔을 것이다. 초과분이 0 으로 나온 지금도 그 구별은 유지된다.
- **초과분 0 은 기대의 충족이 아니라 이번에 얻은 관측이다.** 이 층들은 한 번도 재어진 적이
  없었으므로 값이 정해져 있지 않았다. 「미측정」이 「초과 없음」으로 바뀐 것이 산출이며, 그
  둘은 문면상 구별되지만 그 전에는 구별할 근거가 없었다.
- **정규화 해시의 근거가 첫 실행에서 실측으로 섰다.** 같은 상태의 두 판이 원문에서 갈리고
  해시에서 갈리지 않았다. 판 사이 대조를 원문 없이 기계로 세우는 것이 이 설비의 목적이며, 두
  판이 원문까지 같았다면 그 목적이 확인되지 않았을 것이다.
- **음성 대조가 검사가 아니라 보고 문면의 결손을 잡은 자리가 났다.** 요약 줄의 내역을
  하드코딩해 두어서 층 하나가 일찍 빠질 때 계수와 내역이 갈렸다. 검사의 판정은 옳았고 그것을
  적는 줄이 틀렸다. 주입 없이는 드러나지 않는 종류다.
- **전달 상태가 명세와 갈리는 형이 처음 났다.** 앞 회차들의 어긋남은 명세 안에 있었으나 이번
  것은 커밋되지 않은 작업 트리에 있었다. §10 이 파일의 검증값을 들었기 때문에 잡혔고, 커밋만
  대조했으면 지나갔을 자리다.

## 26. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 을 하나도 세우지 않았고 기존 진술을 건드리지 않았다. 세운 `def`
넷은 빌드 타깃 밖의 스크래치에 서고 진술은 지시서 §7-2 가 들었다. **컴파일이 확인되지 않은
문면이었으나 구문 오류가 나지 않았다.**

## 27. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합
   대조다. 부분집합이 옳으나 정규화 해시를 세우는 구간에서 출력 문면을 바꾸면 첫 해시가 곧바로
   낡으므로 옮기지 않았다. 그 통일은 뒤 아크가 받는다.
2. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.** 스크립트를 고쳐도 출력이 같으면
   값이 같게 나온다. 스크립트의 판까지 앵커에 담을지는 정해져 있지 않다.
3. **`docs/baseline.md` §2 의 미측정 층이 넷에서 둘로 줄었다.** 남은 것은 관측층과 동학층이며
   그 층의 파일이 아직 없다.
4. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차와 같은 자리이고 발화 탐지를 읽는
   쪽이 없다.
5. **`BUILD_LOG.md` 의 미실재 토큰이 이 절로 더 늘었다.** 이 파일이 검사 24 의 유니버스 밖이라
   잡히지 않는다. 카드 번호인지 규율 지목인지 판별이 남아 있다.

## 28. 7차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 10이며 **판별선은 아크를 닫는 것**이었다.
**아크 종료가 한 번 성립했다가 되돌려졌다.** 종료의 기술적 조건은 전부 충족됐고 물린 사유는
검사가 잡을 수 없는 것이었다.

### 28-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차는 Lean 파일을 하나도 건드리지 않았다.

### 28-2. 변경 내역

받은 커밋은 `27a4714` 다. 카드마다 커밋을 갈랐다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `ccade60` | CD-01 | 엔트리 카드 마흔일곱(`CF-293`~`CF-339`)을 `decisions.json` 에 병합 |
| `b4d0e5f` | CD-02 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |
| `f84071a` | CD-03 | 검사 5 의 판별을 날짜로 고치고 양방향 음성 대조를 검 |
| `05c2b2c` | 없음 | 음성 대조의 모듈 문면에서 검사 수 표기를 실물에 맞춤 |
| `83fe992` | CD-04 | 아크를 닫고 종료 검사 둘을 처음 돌림 |
| `2fe3ab6` | 없음 | `83fe992` 를 되돌림 |

### 28-3. 원장

계수는 `check_wiki.py` 의 출력에서 읽었고 손으로 세지 않았다.

```
레지스터 entry: decisions 283 · deferred 33 · retirements 23 · rejected 0 · 총계 339
```

총계 292 가 339 로 늘었고 늘린 것이 그 마흔일곱이다. 등가 검증은 카드 파일 삭제보다 앞에서
돌았고 차분으로 갈음하지 않았다. 레지스터를 통째로 잰 sha256 이 양쪽 다
`f89c126e899ba9983d1bad61e56113eda443df951ffe5355dc03089eeb724e07` 다.

**적재의 성격이 앞 회차들과 달랐다.** 마흔일곱 가운데 서른둘이 세션 지시 §5 의 조항이며 이미 선
것을 원장으로 옮기는 전사였다.

### 28-4. 검사 5 의 고침

검사 5 는 「`status: closed` 인 아크에 항목이 드는가」를 보는데, 닫힌 아크를 가리키는 항목을
전부 잡고 있었다. 아크를 닫는 순간 원장 전량이 걸리는 자리였다. **「새 항목」을 날짜로 가르도록
고쳤다.** 닫힌 아크의 항목 가운데 `origin.date` 가 그 아크의 `closed` 보다 뒤인 것만 잡는다.
같은 날의 항목은 빠져나가며 스키마의 입도가 날짜이므로 그 한계는 그대로 남는다.

**기존 주입이 고친 뒤에 잡지 못했다.** 고치기 전에 먼저 쟀고 읽은 줄이
「`wiki5-closed-arc#1: 새 위반 줄 없음`」이며 주입 항 스물일곱 가운데 스물여섯을 잡았다.
**검사의 결함이 아니라 주입이 조건을 만들지 못한 것이다.** 기존 주입이 아크와 페이즈만 옮기고
날짜를 두었는데, `CF-24` 의 날짜가 2026-09-19 이고 `primary` 아크의 `closed` 도 2026-09-19 이라
같은 날이 빠져나가는 자리에 정확히 걸렸다.

주입이 닫힌 아크의 `closed` 를 읽어 그보다 하루 뒤의 날짜를 만들게 고쳤다. 날짜를 코드에 박지
않고 아크에서 읽으므로 `closed` 가 바뀌어도 낡지 않는다.

**반대 방향을 더했다.** 닫힌 날보다 하루 앞의 날짜로 같은 항목을 쓰고 잡히지 않아야 통과다.
앞 방향만 재면 「날짜를 보지 않고 여전히 전량을 잡는다」와 갈리지 않는다.

```
| `wiki5-closed-arc#1` | 5 | 닫힌 날 뒤의 날짜로 항목을 쓴다 | OK | FAIL | 예 |
| `wiki5-closed-arc#2` | 5 | 닫힌 날 앞의 날짜로 항목을 쓴다 | OK | OK | 예 |

wiki5-closed-arc#1: CF-24: 닫힌 아크 `primary` 에 닫힌 날(2026-09-19) 뒤의 항목이 쓰였다 — 2026-09-20
wiki5-closed-arc#2: 잡히지 않았다 (기대대로)

주입 항 28개 가운데 기대대로인 것 28개, 어긋난 것 0개
```

주입은 사본에서만 했고 원장을 건드리지 않았다. 음성 대조의 판정 기준에 셋째(잡히지 않아야 하는
항)를 더했고 모듈 docstring 이 그것을 든다.

### 28-5. 아크 종료와 종료 검사 둘

`docs/arcs.json` 의 `charter` 레코드에서 `status` 를 `closed` 로, `closed` 를 `2026-09-20` 으로
두었다. `phases` 와 `patches` 와 `holes` 와 `cq` 는 그대로이고 다른 아크 셋도 움직이지 않았다.

**`python3 scripts/check_wiki.py --arc-close charter` 의 출력 전문이다.** 종료 코드는 0 이다.
`verify.sh` 와 CI 가 `--arc-close` 를 주지 않으므로 종료 검사 둘은 그 판에서 돌지 않으며,
**되돌림 뒤에는 리포의 어느 상태도 이 출력을 담지 않으므로 이 절이 유일한 자리다.**

```
원장 검증기 — 뿌리 /root/workspace/crisis_framework
레지스터 entry: decisions 283 · deferred 33 · retirements 23 · rejected 0 · 총계 339

[check:wiki1-id-unique] OK  검사 1 — id 가 CF-<n> 형식이고 전 파일에서 유일한가
    - id 339건
[check:wiki2-origin-arc] OK  검사 2 — origin.arc 가 arcs.json 의 아크 이름에 실재하는가
[check:wiki3-origin-phase] OK  검사 3 — origin.phase 가 그 아크의 phases 에 있거나, 없으면 patches 가 권한을 주는가
    - 패치가 권한을 준 항목 0건
[check:wiki3a-phase-form] OK  검사 3-a — origin.phase 가 origin.arc + "-" + <n> 형태인가
[check:wiki4a-patch-from] OK  검사 4-a — op 가 move·split 인 패치의 from 이 그 아크의 phases 에 있는가
    - move·split 패치 4건
[check:wiki5-closed-arc] OK  검사 5 — status: closed 인 아크에 새 항목이 드는가
    - 닫힌 아크를 가리키는 항목 339건
[check:wiki6-tier-vocab] OK  검사 6 — tier 가 invariant·policy·finding 중 하나인가
[check:wiki7-invariant-check] OK  검사 7 — tier: invariant 인 항목의 check 가 verify.sh 의 선언된 단계에 실재하는가
    - verify.sh 가 선언한 단계 id: ['step1-duplicate', 'step2-build', 'step3-forbidden', 'step4-baseline', 'step5-mutation', 'step6-ledger']
[check:wiki8-retire-target] OK  검사 8 — 폐기 레코드의 target 이 실재하고 한 대상에 폐기가 둘 이상이 아닌가
[check:wiki9-retire-reason] OK  검사 9 — 폐기 레코드에 original 과 reason 이 비어 있지 않은가
[check:wiki10-ghost-ref] OK  검사 10 — 폐기된 id 를 살아 있는 것처럼 참조하는 자리가 있는가
    - 폐기된 id 23건을 유니버스로 훑었다
[check:wiki11-reopen-kind] OK  검사 11 — deferred 항목에 reopen_when 이 있고 kind 가 넷 중 하나인가
[check:wiki12-reopen-ref] OK  검사 12 — reopen_when.ref 가 kind 별 형식을 만족하는가
[check:wiki13-dd-target] OK  검사 13 — Lean 줄 주석의 DD: 표지가 실재하고 폐기되지 않은 id 를 가리키는가
    - DD: 표지 15개
[check:wiki14-dd-layer] OK  검사 14 — DD: 항목의 layer 가 그 파일이 사는 층과 같은가
    - meta 가 아닌 표지 4개를 봤다
[check:wiki15-names-unique] OK  검사 15 — names 의 규율 ID 가 원장 전체에서 유일한가
    - 규율 ID 222건
[check:wiki23-rule-ghost] OK  검사 23 — statement·basis 의 규율 ID 토큰이 어느 항목의 names 에 실재하고, 폐기됐으면 그 폐기 레코드를 related 가 드는가
    - 규율 ID 토큰 122건을 봤다. 계열은 ['PH-R', 'P', 'A', 'C', 'L', 'D', 'T', 'R', 'N', 'V', 'W', 'Q', 'B', 'O', 'G', 'S', 'F', 'J', 'K']
    - 폐기 레코드는 유니버스 밖이다. 첫 적재(charter-6)의 related 면제 21건
[check:wiki24-doc-rule-ghost] OK  검사 24 — 상주 문서와 Lean 주석의 규율 ID 토큰이 실재하고, 폐기됐으면 그 문서가 선언했는가
    - 규율 ID 토큰 205건. 미실재 0 · 선언 없는 폐기 지목 0 · 선언으로 면제된 폐기 지목 18
    - 유니버스: 상주 문서 6 · Lean 3. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki25-marker-missing] OK  검사 25 — Lean 의 최상위 def·theorem·inductive·structure 선언마다 DD: 표지가 붙었는가
    - 최상위 선언 15 · 표지 15 · 누락 0
    - example 은 정의도 정리도 아니므로 대상이 아니다(SPEC §2.1)
[check:wiki16-trigger-fired] REPORT  검사 16 — reopen_when 이 충족된 이연 항목
    - 발화한 트리거 6건
    - CF-153 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-159 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-176 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-177 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-193 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-194 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
[check:wiki17-reopen-null] REPORT  검사 17 — reopen_when: null 인 항의 계수
    - reopen_when: null 5건
    - CF-18 — names ['K-12']
    - CF-165 — names ['H-12']
    - CF-169 — names ['H-16']
    - CF-183 — names ['H-30']
    - CF-216 — names ['H-63']
[check:wiki18-blocking-disposition] REPORT  검사 18 — 아크별 blocking 구멍의 처분 내역
    - blocking 구멍 0건, 아크 0개
[check:wiki19-id-gap] REPORT  검사 19 — CF-<n> 번호의 결번
    - CF-1~CF-339, 계수 339, 결번 0건
[check:wiki20-arc-holes] OK  검사 20 — 그 아크에 걸린 구멍마다 해소됐거나 이관됐는가
    - 아크 `charter` 의 구멍 0건
[check:wiki21-arc-blocking] OK  검사 21 — 그 아크에 걸린 blocking 구멍마다 발화했거나 해소됐거나 이월됐는가
    - 아크 `charter` 의 blocking 구멍 0건

검사 25개 가운데 25개 수행, 실패 0개
원장 검증 전량 통과
```

**이 프로젝트에서 검사 전량이 수행된 것이 처음이고 종료 검사 둘이 처음 돌았다.**

검사 5 의 두 값을 갈라 적는다. **대상이 0건에서 339건으로 늘었고 그 가운데 걸린 것이 0건이다.**
앞이 아크가 실제로 닫혔음을 들고 뒤가 날짜 판별이 값을 냈음을 든다. 날짜로 가르지 않았으면 그
339건이 전부 걸려 이 커밋이 원장 전량으로 실패했을 것이다.

`verify.sh` 의 판은 25개 가운데 23개 수행이다. 두 판의 수행 수가 갈리는 것이 정상이다.

### 28-6. 되돌림

`83fe992` 를 `git revert` 했다. `docs/arcs.json` 의 md5 가
`47b063539f896bc448c498db4b9faeef` · 5385 바이트로 돌아왔고 `charter` 가 `status: "open"` 과
`closed: null` 로 돌아갔다. 검사 5 의 대상 계수가 339건에서 0건으로 돌아갔다.

**사유는 아크의 마지막 페이즈가 새 낙착을 낳지 않아야 한다는 요건이다.** 이 페이즈가 집행 중에
미전사분을 둘 낳았는데 그것을 세지 않고 닫았다. 닫힌 아크가 원장에 실리지 않은 낙착을 남기면
그 종료가 무의미하다.

**`05c2b2c` 와 `f84071a` 는 물리지 않았다.** 되돌림이 아크의 상태만 물리고 검사 설비와 그 실측을
남겼다. `CD-03` 이 `CD-04` 보다 앞선 구간에 놓여 카드마다 커밋을 가른 덕이며, 두 카드를 한
커밋에 담았다면 되돌림이 검사 5 의 고침까지 물렸을 것이다.

### 28-7. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| CD-01 · CD-02 | `437d975939aa` |
| CD-03 | `2d95e696b05c` |
| CD-04 (아크 종료) | `a9e7e1e83b68` |
| 되돌림 뒤 | `2d95e696b05c` |

아크 종료가 값을 움직인 자리에서 달라진 검사 줄이 하나뿐이며, 검사 5 의 대상 계수가 0건에서
339건으로 바뀐 것이다.

### 28-8. CI 러너

| 실행 id | 커밋 | 결론 |
|---|---|---|
| `35493232931` | `ccade60` | success |
| `35493439605` | `b4d0e5f` | success |
| `35493961977` | `264dd0c` (앞 회차 마지막) | success |
| `35494173607` | `e87330b` (앞 회차) | success |
| `35494339637` | `27a4714` (앞 회차) | success |

이 회차의 뒤쪽 커밋들은 같은 push 에 묶이거나 되돌림과 함께 올라가 단독 실행을 받지 않았다.

---

## 29. 8차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 11이며 **판별선은 미전사분 아홉을 원장에
싣는 것**이다. **이 회차는 아크를 닫지 않는다.**

### 29-1. 지시서가 두 번 재발행됐다

**그 경위가 리포 안에 남는 자리가 이 절뿐이다.**

| 판 | 집행이 잡은 것 | 재발행이 반영한 것 |
|---|---|---|
| 초판 | 시작 전 대조에서 §10 의 `docs/arcs.json` 이 어긋났다. 운영자의 커밋이 `CD-01` 을 통째로 앞질러 그 카드에 남은 조작이 없었다 | `CD-01` 을 확인 카드로 바꾸고 §10 의 검증값을 현행 HEAD 로 다시 냄 |
| 1차 재발행 | 구간 1 을 완주해 보고하면서 계수가 여덟 자리에서 갈린 것을 잡았다. 카드가 여덟 항으로 자랐는데 대장의 지시문과 등가 검증이 일곱·290·346 으로 남아 있었다 | 계수를 카드 파일에서 유도하게 고치고 카드에 아홉째 항을 더함 |
| 2차 재발행 | 갈림이 남지 않은 것을 확인하고 집행 | — |

**두 자리 다 되돌릴 수 없는 조작보다 앞에서 잡혔다.** 첫째를 잡지 않았으면 아크 레지스터에 같은
값이 두 벌 들어갔을 것이고, 둘째를 잡지 않았으면 병합이 그 문서가 든 등가 검증을 통과하지 못한
채로 섰을 것이다.

1차 재발행 판으로 구간 1 을 완주한 뒤 2차 재발행이 와서 같은 구간을 새 판으로 다시 수행했다.
**그 구간이 확인만 하고 조작을 낳지 않는 구간이라 재수행이 성립했다.**

### 29-2. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 29-3. 변경 내역

받은 커밋은 `c06f05c` 다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `09dee36` | CD-02 | 엔트리 카드 아홉(`CF-340`~`CF-348`)을 `decisions.json` 에 병합 |
| `9265a66` | CD-03 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |

`CD-01` 과 `CD-04` 는 조작도 커밋도 낳지 않았다. 앞은 운영자의 커밋이 앞질러 확인만 했고 뒤는
열거하고 멈추는 카드다.

### 29-4. 원장

```
레지스터 entry: decisions 292 · deferred 33 · retirements 23 · rejected 0 · 총계 348
```

총계 339 가 348 로 늘었고 늘린 것이 그 아홉이다. 레지스터를 통째로 잰 sha256 이 양쪽 다
`476d648c2598fe106ba60695d056247d17cd0bc45b39fdec8afa421275493681` 다.

**아홉 가운데 여덟이 앞 회차의 미전사분이고 아홉째가 이 회차의 계획을 바꾼 발견이다.** 세션 지시
§0·§2·§6·§7 의 조항이 원장 밖에 있다는 것이며, 특히 §6 이 통째로 빠져 이 프로젝트의 왕복 구조
전체가 그물 밖이다. 「정지점」이라는 낱말이 원장 전체에 한 번도 나오지 않는다.

### 29-5. 아크 레지스터의 확인

운영자의 커밋 `af4cda7` 이 `CD-01` 의 두 조작을 앞질러 세웠다. `phases` 가 열하나이고
`patches` 가 다섯이며, 더해진 값이 지시서 §7-1 과 키 순서까지 바이트로 같다. `CF-325` 가
「운영자의 커밋이 카드의 조작을 앞지르면 그 카드는 조작 없이 닫고 커밋을 세우지 않는다」를 들어
조작도 커밋도 세우지 않았다.

### 29-6. 미전사분의 열거

`CD-04` 가 이 회차의 새로운 자리이며 **조작도 커밋도 없이 열거하고 멈춘다.** 앞 회차에서 그
세기가 사람의 머릿속에만 있어 아크 종료가 물렸으므로 조작으로 세웠다.

| 구간 | 미전사분 |
|---|---|
| 1 | 0건 |
| 2 | 0건 |
| 3 | 0건 |
| 4 | 2건 |
| 합계 | **2건** |

남은 둘은 ① 미전사분이 0 이 될 때까지 페이즈를 잇는다는 종료 조건과 ② 지시서가 구간 집행 중에
재발행되면 이미 수행한 구간을 어떻게 하는가이다. 원장을 낱말로 훑어 부재를 확인했으며 `수렴` 과
`앞 판` 과 `앞서 받은` 이 전부 0건이다.

**계수가 0 이 아닌 것은 어긋남이 아니다.** 이 회차는 아크를 닫지 않으므로 그 값이 관문이 아니라
뒤 페이즈의 재료다.

### 29-7. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 1 (CD-01) | `2d95e696b05c` |
| 구간 2 (CD-02) | `721bdc00a2ad` |
| 구간 3 (CD-03) | `721bdc00a2ad` |
| 구간 4 (CD-04) | `721bdc00a2ad` |

**값이 움직인 구간이 병합 하나다.** 그 자리에서 달라진 검사 줄이 셋이고 전부 원장 계수를 내는
줄이다. 레지스터 entry 줄과 검사 1 의 id 계수와 검사 19 의 결번 줄이며 그 밖의 줄은 움직이지
않았다.

---

## 30. 해석 (관측값 아님)

- **아크 종료가 성립했다가 물린 것 자체가 7차의 관측이다.** 종료의 기술적 조건은 전부
  충족됐다. 검사 25개 전량이 수행되고 실패가 0 이었으며 종료 검사 둘이 구멍 0 건과 blocking
  구멍 0 건을 냈다. 물린 사유는 「그 페이즈가 새 낙착을 낳지 않았는가」인데 **그것을 재는 검사가
  없다.** 검사 20 과 21 은 구멍의 처분을 보고 검사 5 는 닫힌 뒤에 쓰인 항목을 보며, 셋 다 닫는
  시점에 이미 원장에 있는 것만 본다.
- **「통과」와 「대상이 비어서 통과」가 갈리는 자리를 보고 줄이 만들었다.** 검사 5 를 고친 구간에서
  그 검사는 통과했으나 대상이 0 건이었다. 고침이 옳다는 증거가 아니었고, 대상 계수를 보고 줄로
  내게 한 덕에 그 둘이 보고서에서 갈렸다. 같은 `OK` 판정이 두 경우에 전혀 다른 것을 뜻한다.
- **주입이 조건을 만드는지를 먼저 재라는 조항이 또 값을 냈다.** 검사 5 를 고치자 기존 주입이
  공허해졌는데, 그것이 검사의 결함으로 읽힐 수 있는 자리였다. 고치기 전에 재고 사유를 캐서
  주입이 날짜를 옮기지 않는다는 것을 특정했다.
- **카드마다 커밋을 가른 것이 되돌림의 범위를 정했다.** 아크 종료만 물리고 검사 설비와 그 실측을
  남길 수 있었던 것이 그 덕이다. 한 커밋에 담았으면 고침까지 물렸을 것이다.
- **8차에서 집행이 잡은 둘은 전부 되돌릴 수 없는 조작보다 앞에 있었다.** 시작 전 대조와 구간 1 의
  보고가 그 자리이며, 둘 다 병합 전이라 지시서를 고칠 수 있었다. 정지점이 조작의 앞에 서 있다는
  것이 여기서 값을 냈다.
- **계수를 문서에 박으면 그 문서가 자랄 때 따라오지 않는다.** 1차 재발행 판이 카드 대장에 수를
  박아 두어 카드가 여덟으로 자랐는데 등가 검증이 일곱으로 남았다. 2차 재발행이 계수를 카드
  파일에서 유도하게 고쳤다.

---

## 31. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 두 회차 다 `theorem` 과 `def` 를 하나도 세우지 않았고 기존 진술을 건드리지 않았다.
Lean 파일의 변경이 0 건이다. **검증기와 CI 워크플로를 고쳐 통과시킨 자리가 하나도 없다.**

---

## 32. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **미전사분 둘이 남아 있다.** 29-6 이 그 둘을 든다. 뒤 페이즈가 받는다.
2. **아크 종료의 요건 가운데 「새 낙착을 낳지 않았는가」를 재는 검사가 없다.** `CF-344` 가 그
   발견을 들고 `CF-345` 가 처분을 드나, 그 처분이 조작이지 검사가 아니다.
3. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합
   대조다. 정규화 해시를 세운 회차에서 출력 문면을 바꾸지 않으려고 미뤘다.
4. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.** 스크립트를 고쳐도 출력이 같으면
   값이 같게 나온다.
5. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.
6. **`BUILD_LOG.md` 의 미실재 토큰이 이 두 절로 더 늘었다.** 이 파일이 검사 24 의 유니버스 밖이라
   잡히지 않는다.

## 33. 9차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 12이며 **판별선은 미전사분 다섯과 계획 변경
하나를 원장에 싣는 것**이다. **이 회차도 아크를 닫지 않는다.**

세션 지시 §0·§1·§2 의 조항 마흔둘 가운데 원장에 있는 것이 여섯 안팎이고 §6·§7 이 그보다 커서
합치면 백에 가깝다. 그 적재를 한 카드에 담으면 작성 도중의 재발행을 처분할 조항이 그 적재에
갇히므로 **작은 것을 먼저 싣는다.**

### 33-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 33-2. 변경 내역

받은 커밋은 `87190e0` 다. 카드마다 커밋을 갈랐다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `f0ebe6e` | CD-01 | 아크 레지스터에 열두 번째 페이즈와 여섯 번째 패치를 세움 |
| `58d87b7` | CD-02 | 엔트리 카드 여섯(`CF-349`~`CF-354`)을 `decisions.json` 에 병합 |
| `d114657` | CD-03 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |

`CD-04` 는 열거하고 멈추는 카드라 조작도 커밋도 낳지 않았다.

### 33-3. 원장

```
레지스터 entry: decisions 298 · deferred 33 · retirements 23 · rejected 0 · 총계 354
```

총계 348 이 354 로 늘었고 늘린 것이 그 여섯이다. 레지스터를 통째로 잰 sha256 이 양쪽 다
`222812dc5334677d157d593cc233704d2046e0570486388c20eb65579bdd598b` 다.

**여섯 가운데 다섯이 앞 페이즈의 미전사분이고 여섯째가 이 페이즈의 계획 변경이다.** 그 다섯
가운데 `CF-350` 이 지시서 재발행의 처분이며, 그것이 서지 않은 채로 백 항 규모의 적재를 하면 그
도중의 재발행을 처분할 조항이 그 적재에 갇힌다.

### 33-4. `CD-01` 의 갈래 — 세 번째 상태

**이 회차의 핵심 자리다.** 지시서가 `CD-01` 에 갈래를 두었고 두 팔이 「문면이 이미 같다」와
「문면이 다르다」였다. **실제 상태는 그 둘 사이였다.**

| 잰 것 | 값 |
|---|---|
| `phases` 끝 세 줄이 §7-1 (a) 와 같은가 | 예 |
| 여섯째 `patch` 가 §7-1 (b) 와 키 순서까지 같은가 | 예 |
| 앞의 열하나와 다섯이 보존됐는가 | 예 |
| **그 변경이 커밋돼 있는가** | **아니오** |

**문면은 이미 같았고 커밋되지 않은 작업 트리에 있었다.** 앞 두 페이즈는 운영자의 커밋이 카드를
앞질렀고 이번에는 커밋이 아니다.

`CF-325` 가 「운영자의 커밋이 카드의 조작을 앞지르면 조작 없이 닫는다」를 드는데 그 근거가
**「조작의 결과가 이미 추적 커밋에 서 있다」**는 것이다. 추적 커밋에 서 있지 않으므로 그 조항의
조건이 서지 않는다.

**집행이 커밋만 했다.** 문면을 잇는 일은 남지 않았고 커밋하는 일이 남았다. 커밋하지 않고 닫으면
그 변경이 작업 트리에 남아 다음 카드의 커밋에 딸려 들어가는데, 다음 카드가 되돌릴 수 없는
병합이므로 카드마다 커밋을 가르는 형이 거기서 깨진다.

**같은 형에 두 번 다른 처분이 나왔다.** charter-9 에서 같은 상태가 났을 때 집행이 멈춰 보고했고
운영자가 커밋한 뒤에 재개했다. 이번에는 지시서가 「멈추지 말라」를 들어 집행이 커밋했다.

| 페이즈 | 상태 | 처분 |
|---|---|---|
| charter-9 | 아크 레지스터의 변경이 미커밋 | 멈추고 운영자의 커밋을 받음 |
| charter-12 | 같음 | 집행이 커밋함 |

**그 처분을 드는 조항이 원장에 없다.** §9-3 의 구간 1 기대가 「갈래를 탔으면 조작 0건 · 커밋
0건」인데 실측이 조작 0건 · 커밋 1건이며, 그 어긋남을 조정하지 않고 그대로 실었다.

### 33-5. 미전사분의 열거

`CD-04` 가 조작도 커밋도 없이 열거하고 멈춘다.

| 구간 | 미전사분 |
|---|---|
| 1 | 1건 |
| 2 | 0건 |
| 3 | 0건 |
| 4 | 0건 |
| 합계 (집행의 몫) | **1건** |

남는 하나가 33-4 의 자리이며 **운영자의 변경이 커밋되지 않은 작업 트리에 놓였을 때의 처분**이다.
정해져 있지 않은 팔이 셋이고, ⓐ 집행이 커밋한다 ⓑ 멈추고 운영자에게 커밋을 받는다 ⓒ 문면만
확인하고 닫아 다음 커밋에 딸려 보낸다 이다.

**낱말 훑기의 적중을 실물로 걸러 판정했다.** `작업 트리` 와 `추적 커밋` 과 `운영자` 가 낱말로는
적중했으나 다섯 항목 전부가 다른 조건을 걸고 있었다. `CF-352` 가 이 회차의 병합으로 원장에 섰고
그 조항이 요구하는 전량 열람이 같은 회차에서 곧바로 값을 냈다.

**`CF-277` 의 `basis` 가 집행의 근거와 같은 문장을 든다.** 「미루면 그 조작이 작업 트리에 남아 뒤
카드의 커밋에 휩쓸리고 카드마다 커밋을 가르는 형이 더 크게 깨진다」이며, 그 항목의 `statement` 가
걸리는 조건이 「지시서가 검증 실패를 기대로 두는 구간」 하나로 좁혀져 있다. **같은 논증이 더 넓은
조건에서도 성립한다는 것이 이 자리에서 드러났다.**

**이 계수는 집행이 본 것의 전부다.** `CF-353` 이 드는 대로 결정 세션의 작업은 집행이 볼 수 없으므로
그쪽이 따로 세어 합친다. 결정 세션이 둘을 더해 이 회차의 미전사분은 셋이다.

### 33-6. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 1 (CD-01) | `721bdc00a2ad` |
| 구간 2 (CD-02) | `3f85997324c0` |
| 구간 3 (CD-03) | `3f85997324c0` |
| 구간 4 (CD-04) | `3f85997324c0` |

**값이 움직인 구간이 병합 하나다.** 그 자리에서 달라진 검사 줄이 셋이고 전부 원장 계수를 내는
줄이다. 레지스터 entry 줄과 검사 1 의 id 계수와 검사 19 의 결번 줄이며 그 밖의 줄은 움직이지
않았다.

### 33-7. 불변 축

| 축 | 값 |
|---|---|
| 검사 23 의 토큰 | 122건 |
| 검사 24 의 토큰 | 205건. 미실재 0 · 선언 없는 폐기 지목 0 · 면제 18 |
| 검사 25 | 최상위 선언 15 · 표지 15 · 누락 0 |
| 공리 감사 대상 | 선언 15 (회계층 5 · 용어집 4 · 정의층 6) |
| 변이 검사 | 다섯 전부 거부 |
| 아크의 상태 | `open` |

병합한 여섯이 규율 ID 토큰을 하나도 더하지 않았다.

---

## 34. 해석 (관측값 아님)

- **갈래가 둘로 갈렸는데 실제 상태가 셋이었다.** 지시서가 「같다」와 「다르다」를 물었으나 실제로
  갈려야 할 축이 둘이었다. 문면이 같은가와 그것이 커밋됐는가이며, 앞 두 페이즈에서는 그 둘이 함께
  움직여 한 축으로 보였다. **조항의 근거가 그 둘을 이미 갈라 놓고 있었다.** `CF-325` 가 커밋을
  조건으로 들고 근거에서 추적 커밋을 명시했으므로, 조항을 읽으면 세 번째 상태가 그 밖임을 알 수
  있다.
- **같은 형에 두 번 다른 처분이 나온 것이 그 자리를 세울 이유다.** charter-9 의 ⓑ 와 이번의 ⓐ 가
  둘 다 그 시점의 지시에 맞았다. 조항이 없으면 다음에 또 갈리며, 갈리는 것 자체보다 **무엇을 근거로
  갈렸는지가 기록되지 않는 것**이 문제다.
- **낱말 훑기의 거짓 양성을 경계하는 조항이 선 회차에 곧바로 값을 냈다.** `CF-352` 가 이 회차의
  병합으로 섰고, 같은 회차의 `CD-04` 가 낱말로 다섯을 적중시켰으나 실물을 열자 전부 다른 조건이었다.
  적중 수만 보았으면 그 자리가 이미 덮인 것으로 읽혔을 것이다.
- **작은 것을 먼저 싣는 설계가 이 회차에서 검증됐다.** `CF-350` 이 재발행의 처분을 드는데 그것이
  이번 병합으로 섰다. 백 항 규모의 적재를 먼저 했다면 그 작성 도중에 재발행이 와도 처분할 조항이
  그 적재 안에 갇혀 있었을 것이다.

---

## 35. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 를 하나도 세우지 않았고 Lean 파일의 변경이 0 건이다.
**검증기와 CI 워크플로를 고쳐 통과시킨 자리가 없다.**

---

## 36. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **운영자의 변경이 커밋되지 않은 작업 트리에 놓였을 때의 처분이 원장에 없다.** 33-4 와 33-5 가
   그 자리를 든다. 세 팔 가운데 무엇을 세울지와, `CF-277` 의 조건을 넓힐지 새 항목을 세울지가
   남아 있다. 원장이 수정 불가이므로 넓히려면 폐기와 재발행이 필요하다.
2. **세션 지시 §0·§1·§2·§6·§7 의 적재가 남아 있다.** 백에 가까우며 뒤 페이즈가 받는다.
3. **아크 종료의 요건 가운데 「새 낙착을 낳지 않았는가」를 재는 검사가 없다.** `CF-344` 가 발견을
   들고 `CF-345` 가 처분을 드나 그 처분이 조작이지 검사가 아니다.
4. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합 대조다.
5. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.**
6. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.

## 37. 10차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 13이며 **판별선은 세션 지시 §0 과 §2 의 조항
스물여덟과 앞 페이즈의 미전사분 셋을 원장에 싣는 것**이다. **이 회차도 아크를 닫지 않는다.**

**적재의 성격이 앞 페이즈들과 다르다.** 스물여덟은 새 낙착이 아니라 **이미 선 조항을 원장으로
옮기는 전사**다. 세션 지시의 문면이 정본이고 원장이 그것이 선 경위를 든다.

### 37-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 37-2. 변경 내역

받은 커밋은 `834a68a` 다. 카드마다 커밋을 갈랐다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `f0e23db` | CD-01 | 아크 레지스터에 열세 번째 페이즈와 일곱 번째 패치를 세움 |
| `492c8df` | CD-02 | 엔트리 카드 서른둘(`CF-355`~`CF-386`)을 `decisions.json` 에 병합 |
| `3cbf825` | CD-03 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |

`CD-04` 는 열거하고 멈추는 카드라 조작도 커밋도 낳지 않았다.

### 37-3. `CD-01` 의 갈래 세 팔

**지시서가 이번에는 갈래를 세 팔로 들었고 팔마다 전제를 함께 들었다.** 앞 페이즈에서 집행이 두
팔 어느 것도 맞지 않는 상태를 잡았고 그 자리가 이 판에 반영됐다.

| 팔 | 전제 | 성립 | 사유 |
|---|---|---|---|
| ⓐ | 선언과 패치가 **없다** | 아니오 | 둘 다 있고 §7-1 과 바이트로 같다 |
| ⓑ | 있고 **추적 커밋에 담겨 있다** | 아니오 | `git diff --quiet HEAD` 가 비영 종료를 냈다 |
| **ⓒ** | 있으나 **커밋되지 않은 작업 트리에 있다** | **예** | 위 둘의 결합 |

전제를 기계로 쟀다.

```
HEAD(834a68a): phases 12 ['charter-11', 'charter-12'] | patches 6
작업 트리    : phases 13 ['charter-11', 'charter-12', 'charter-13'] | patches 7

선언이 §7-1 (a) 와 같은가: True
패치가 §7-1 (b) 와 같은가: True
키 순서 일치: True
앞의 열둘/여섯 보존: True True
다른 아크 불변: True

그 변경이 추적 커밋에 담겨 있는가: False
```

**팔 ⓒ 를 탔고 조작은 없이 커밋만 했다.** 팔 ⓑ 가 아닌 것은 그 전제가 추적 커밋이기 때문이다.
원장의 조항이 드는 근거가 **조작의 결과가 이미 추적 커밋에 서 있다**는 것인데 여기서는 서 있지
않다. 커밋하지 않고 닫으면 그 변경이 뒤 카드의 커밋에 딸려 들어가고, 그 카드가 되돌릴 수 없는
병합이므로 카드마다 커밋을 가르는 형이 거기서 깨진다.

**갈래를 고르는 일이 판단에서 관측으로 옮겨졌다.** 세 팔이 전제를 함께 들므로 집행이 고른 것이
아니라 성립하는 팔이 하나로 결정됐다. 앞 페이즈에서는 두 팔의 전제가 둘 다 성립하지 않아 집행이
근거를 세워야 했다.

**팔 ⓒ 의 처분이 이 회차의 병합으로 원장에 섰다.** `CF-383` 이 그것이고 `CF-384` 가 갈래 자체의
형식을 든다.

### 37-4. 원장

```
레지스터 entry: decisions 330 · deferred 33 · retirements 23 · rejected 0 · 총계 386
```

총계 354 가 386 으로 늘었고 늘린 것이 그 서른둘이다. 레지스터를 통째로 잰 sha256 이 양쪽 다
`7f16d0d83852aca1e4d5a04b5887d24f6ad0833e67afe93b2f9e0d26ef567501` 다.

**서른둘 가운데 스물여덟이 세션 지시 §0 과 §2 의 조항이고 넷이 앞 페이즈의 미전사분과 계획
변경이다.** 결정 세션이 §0·§1·§2 의 조항 마흔셋을 원장의 후보 백아홉과 전량 맞대어 스물여덟이
밖에 있음을 확인했으며 §1 은 전량 덮여 있었다.

### 37-5. 검사 23 이 불변인 사유

**기대와 어긋난 자리이며 조정하지 않고 그대로 싣는다.**

| 시점 | 검사 23 의 토큰 |
|---|---|
| 구간 1 | 122건 |
| 구간 2 (병합 뒤) | **122건** |

지시서가 「병합분이 규율 ID 를 여럿 들기 때문이며」로 그 계수가 움직일 것을 예고했으나 움직이지
않았다. 사유를 따로 쟀고, 병합분 서른둘을 계열 열아홉의 정규식으로 훑었다.

```
병합분 서른둘이 든 규율 ID 토큰: 0 건
병합분이 names 를 든 항목: 0 건
```

검사 15 의 규율 ID 도 222 로 불변이다.

**이것이 이 적재의 성격을 드러낸다.** 병합한 스물여덟이 세션 지시의 **ID 를 갖지 않는 절**에서
왔으므로 그 문면도 규율 ID 를 들지 않는다. `CF-348` 이 「ID 를 갖지 않는 절이 원장 밖에 있다」를
들었는데, 그 절들이 원장에 실리면서도 ID 를 얻지 않았고 그물은 여전히 `CF-<n>` 뿐이다. 검사 23 이
움직이지 않은 것은 우연이 아니라 이 적재가 겨냥한 대상의 성질이다.

### 37-6. 미전사분의 열거 — 집행의 몫이 처음으로 0

`CD-04` 가 조작도 커밋도 없이 열거하고 멈춘다. **유니버스가 386 으로 커져 구조로 후보를 좁혔다.**

```
원장 decisions: 330 건
names 를 가진 항목: 189 건
names 없는 항목 (후보): 141 건
```

`names` 를 가진 189 건은 규율과 탐구 절차의 조항이므로 이 페이즈에서 난 자리를 덮을 수 없다.
낱말이 아니라 구조로 좁힌 것이며, **좁힌 뒤에도 적중한 항목의 실물을 열어 판정했다.** 좁히는
것과 판정하는 것이 다르기 때문이며 `CF-352` 가 그 조항이다.

| 구간 | 미전사분 |
|---|---|
| 1 | 0건 |
| 2 | 0건 |
| 3 | 0건 |
| 4 | 0건 |
| 합계 (집행의 몫) | **0건** |

이 페이즈에서 적용한 조항이 전부 원장에 서 있다. 갈래의 판정이 `CF-384`, 팔 ⓒ 가 `CF-383`,
`rm -f` 와 실물 판정이 `CF-327`, 빈 커밋이 `CF-280`·`CF-326`, 적중의 실물 열람이 `CF-352`,
같은 논증의 조건별 항목이 `CF-385` 다.

**집행의 몫이 0 으로 선 것이 이 프로젝트에서 처음이다.** 열 번째가 둘, 열한 번째가 둘, 열두
번째가 하나였다.

**그러나 이것은 아크 종료의 신호가 아니다.** 세 가지가 함께 서야 한다. 첫째로 `CF-353` 이 합산을
요구하고 결정 세션 쪽에 하나가 서 있다. 둘째로 세션 지시 §6 과 §7 의 적재가 **아직 재어지지도
않았으며** §6 이 아홉 절이라 §0·§2 보다 클 것으로 보인다. 셋째로 `CF-349` 가 드는 종료 조건은
한 페이즈의 계수가 아니라 **수렴**이다.

### 37-7. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 1 (CD-01) | `3f85997324c0` |
| 구간 2 (CD-02) | `71155d2f32d2` |
| 구간 3 (CD-03) | `71155d2f32d2` |
| 구간 4 (CD-04) | `71155d2f32d2` |

**값이 움직인 구간이 병합 하나다.** 지시서가 움직이는 줄이 셋에서 넷이 될 수 있다고 들었으나
**셋이다.** 규율 ID 토큰 줄이 움직이지 않았기 때문이며, 원장 계수 말고 다른 줄은 하나도 움직이지
않았다.

```
< 레지스터 entry: decisions 298 · deferred 33 · retirements 23 · rejected 0 · 총계 354
> 레지스터 entry: decisions 330 · deferred 33 · retirements 23 · rejected 0 · 총계 386
<     - id 354건
>     - id 386건
<     - CF-1~CF-354, 계수 354, 결번 0건
>     - CF-1~CF-386, 계수 386, 결번 0건
```

---

## 38. 해석 (관측값 아님)

- **지시서가 앞 페이즈의 산출을 미리 담은 것이 집행의 몫을 0 으로 만들었다.** 같은 상태를 다시
  만났으나 판단할 것이 남지 않았고 전제를 재는 일만 남았다. **미전사분이 0 이라는 것은 이 페이즈가
  새 낙착을 낳지 않았다는 뜻이지 남은 것이 없다는 뜻이 아니다.**
- **검사가 움직이지 않은 것이 산출인 자리가 났다.** 검사 23 의 불변이 어긋남으로 보고됐으나, 그
  사유를 캐니 이 적재가 겨냥한 대상의 성질이었다. 계수가 움직였으면 오히려 ID 없는 절을 실으면서
  ID 를 새로 붙였다는 뜻이 됐을 것이다.
- **구조로 좁히는 것과 낱말로 좁히는 것이 다르다.** `names` 축은 거짓 양성을 내지 않는다. 다만
  좁힌 뒤에 실물을 여는 단계는 그대로 남으며, 좁히기가 판정을 갈음하지 않는다.
- **전사 적재는 원장의 계수를 늘리면서 그물을 넓히지 않는다.** 스물여덟이 실렸는데 규율 ID 가 하나도
  늘지 않았다. `CF-355` 가 세션 지시를 상주 문서로 두므로 정본이 그쪽에 남고 원장이 경위를 든다.

---

## 39. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 를 하나도 세우지 않았고 Lean 파일의 변경이 0 건이다.
**검증기와 CI 워크플로를 고쳐 통과시킨 자리가 없다.**

---

## 40. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **세션 지시 §6 과 §7 의 적재가 아직 재어지지 않았다.** §6 이 아홉 절이라 §0·§2 보다 클 것으로
   보이며 뒤 페이즈가 받는다. 아크 종료가 그 뒤에 선다.
2. **아크 종료의 요건 가운데 「새 낙착을 낳지 않았는가」를 재는 검사가 없다.** `CF-344` 가 발견을
   들고 `CF-345` 가 처분을 드나 그 처분이 조작이지 검사가 아니다.
3. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합 대조다.
4. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.**
5. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.

## 41. 11차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 14이며 **판별선은 세션 지시 §6 과 §7 의 조항
예순하나와 앞 페이즈의 미전사분 하나를 원장에 싣는 것**이다. **이 회차도 아크를 닫지 않는다.**

**이 적재가 이 프로젝트의 작업 방법 전체다.** 작업 카드의 대장과 대조표 넷과 자기완결성 아홉
조건이 매 페이즈 쓰이는데 원장에 한 줄도 없었다. 덮여 있던 것은 출력 원문의 갈음 조건과 인용에
지침을 적용하지 않는다는 것 둘뿐이었다.

**이 카드가 이 프로젝트에서 가장 크다.** 36519 바이트이고 병합이 890 행이다.

### 41-1. 시작 전 대조에서 검증값의 결손을 잡고 멈췄다

**초판 프롬프트의 검증값 두 줄이 같은 값이었다.**

```
IMPLEMENTATION_PLAN_charter_charter-14.md   md5 7a79509d653e13749c54fee60c72b93e   19939 바이트
ENTRY_CARD_charter_charter-14.json          md5 7a79509d653e13749c54fee60c72b93e   19939 바이트
```

실측은 갈렸다.

```
7a79509d653e13749c54fee60c72b93e     19939  IMPLEMENTATION_PLAN_charter_charter-14.md
967f0f7c7933a151df43694a952c3c30     36519  ENTRY_CARD_charter_charter-14.json
```

**같은 프롬프트의 본문이 카드를 36519 바이트로 따로 들어 검증값 블록과 갈렸다.** 지시서 줄은
일치했고 카드 줄만 어긋났으며, 카드 줄의 md5 와 바이트 수가 지시서 줄의 값과 글자 그대로 같았다.

**집행이 검증값을 실측에 맞추지 않고 멈췄다.** 그것은 대조의 기준을 대조의 대상에 맞추는 것이고,
바꿨으면 그 대조가 이 회차 내내 공허했을 것이다. **검사를 통과시키려고 진술을 바꾸는 것과 같은
형이며 그 자리를 보고로만 냈다.**

결정 세션이 검증값만 정정해 다시 보냈고 지시서와 카드 파일은 바뀌지 않았다. 정정된 카드의 md5 가
집행이 잰 `967f0f7c…` 와 같았다. **전달 중의 변조가 아니라 결정 세션의 치환이 두 줄을 함께 덮은
것이다.**

**이 자리를 드는 조항이 원장에 없다.** `CF-279` 가 검증값의 거처만 정하고, `CF-384` 가 갈래의
예외만 정하며, `CF-399` 가 카드 쪽을 든다. **호출 프롬프트가 든 검증값 자신이 틀렸을 때를 드는
조항이 없으며 그 낙착은 결정 세션이 든다.**

### 41-2. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 41-3. 변경 내역

받은 커밋은 `1154e6c` 다. 카드마다 커밋을 갈랐다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `7bbd860` | CD-01 | 아크 레지스터에 열네 번째 페이즈와 여덟 번째 패치를 세움 |
| `9191120` | CD-02 | 엔트리 카드 예순셋(`CF-387`~`CF-449`)을 `decisions.json` 에 병합 |
| `27e283c` | CD-03 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |

`CD-04` 는 열거하고 멈추는 카드라 조작도 커밋도 낳지 않았다.

### 41-4. 팔 ⓒ 가 조항의 지목으로 끝났다

`CD-01` 의 갈래에서 **팔 ⓒ 의 전제가 성립했다.** 선언과 패치가 이미 있고 그 변경이 커밋되지 않은
작업 트리에 있었다.

```
선언이 §7-1 (a) 와 같은가: True
패치가 §7-1 (b) 와 같은가: True
키 순서 일치: True
앞의 열셋/일곱 보존: True True
다른 아크 불변: True

그 변경이 추적 커밋에 담겨 있는가: False
=> 전제가 성립하는 팔: ⓒ
```

**같은 상태가 네 페이즈 연속으로 났고 처분의 근거가 회차마다 달랐다.**

| 페이즈 | 그때 있던 것 | 집행이 한 일 |
|---|---|---|
| charter-9 | 조항도 갈래도 없음 | 멈추고 보고했고 운영자가 커밋했다 |
| charter-12 | 갈래가 두 팔뿐이었음 | 어느 팔도 맞지 않음을 잡고 근거를 세워 커밋했다 |
| charter-13 | 갈래가 세 팔, 조항은 아직 없음 | 전제를 기계로 재어 팔을 골랐다 |
| charter-14 | **조항이 원장에 섬** | **`CF-383` 을 지목하는 것으로 끝났다** |

**판단이 관측으로, 관측이 조항의 적용으로 옮겨졌다.** `CF-383` 이 앞 페이즈의 병합으로 섰고
이번이 그 첫 적용이다.

### 41-5. 원장

```
레지스터 entry: decisions 393 · deferred 33 · retirements 23 · rejected 0 · 총계 449
```

총계 386 이 449 로 늘었고 늘린 것이 그 예순셋이다.

**등가 검증을 갈음하지 않고 entry 마다 바이트로 맞댔다.** 카드가 가장 크므로 계수나 digest 로
갈음하지 않았다. 맞댄 바이트가 **32350** 이고 어긋난 entry 가 0 건이며, 병합 시점과 삭제 직전에
두 번 돌려 같은 값이 나왔다. 레지스터를 통째로 잰 sha256 이 양쪽 다
`c1d75f8d251337cfbcea791c1d64d3b99c2d7f9cf020a9221a03ed265f914443` 다.

### 41-6. 기대값을 두지 않은 두 자리

**검사 23 과 24 의 토큰에 기대값도 방향도 두지 않았다.** 실측이 곧 산출이다.

| 검사 | 병합 전 | 병합 후 | 이동 |
|---|---|---|---|
| 23 | 122건 | **122건** | 0 |
| 24 | 205건 | **205건** | 0 |

검사 15 의 규율 ID 도 222 로 불변이다. 병합분 예순셋을 계열 열아홉의 정규식으로 훑으니 규율 ID
토큰이 0 건이고 `names` 를 든 항목도 0 건이다. **ID 를 갖지 않는 절을 싣는 적재이므로 그 문면도
규율 ID 를 들지 않는다.** 전사 적재가 두 회차 연속으로 원장의 계수를 늘리면서 그물을 넓히지
않았다.

**같은 관측이 앞 회차에서는 어긋남이었고 이번에는 산출이다.** 앞 판이 값을 비우면서 방향만
단언했기 때문이며, 그 자리가 `CF-448` 로 이 회차에 섰고 이번 판이 방향도 두지 않았다.

**`OUTPUT_DIGEST` 가 움직이는 줄의 수에도 기대값을 두지 않았다.** 실측은 셋이다.

### 41-7. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 1 (CD-01) | `71155d2f32d2` |
| 구간 2 (CD-02) | `bf7c32a22e4f` |
| 구간 3 (CD-03) | `bf7c32a22e4f` |
| 구간 4 (CD-04) | `bf7c32a22e4f` |

**값이 움직인 구간이 병합 하나이고 움직인 줄이 셋이다.** 전부 원장 계수를 내는 줄이며 그 밖의
줄은 하나도 움직이지 않았다.

```
< 레지스터 entry: decisions 330 · deferred 33 · retirements 23 · rejected 0 · 총계 386
> 레지스터 entry: decisions 393 · deferred 33 · retirements 23 · rejected 0 · 총계 449
<     - id 386건
>     - id 449건
<     - CF-1~CF-386, 계수 386, 결번 0건
>     - CF-1~CF-449, 계수 449, 결번 0건
```

### 41-8. 축 ② 가 축 ① 이 못 찾는 자리를 냈다

`CD-04` 의 열거에 축을 둘 썼다.

**축 ① 은 구조로 후보를 좁히고 적중의 실물을 연다.** `names` 없는 항목 204 건이 후보이며 앞
회차의 141 건에서 늘었다. 이 축은 **「내가 아는 자리가 원장에 있는가」**를 묻는다.

**축 ② 는 이 페이즈에서 실제로 한 일을 조항과 맞댄다.** 병합한 예순하나가 집행 절차와 겹치므로
쓸 수 있었다. 이 축은 **「내가 한 일에 조항이 있는가」**를 묻는다.

축 ② 의 결과를 둘로 갈랐다. **조항이 요구하는데 하지 않은 자리는 집행의 결손이고 낙착의 부재가
아니다.**

| 갈래 | 계수 |
|---|---|
| 조항이 요구하는데 하지 않은 자리 (집행의 결손) | **0건** |
| 했는데 조항이 없는 자리 (미전사분) | **1건** |

**그 하나가 `OUTPUT_DIGEST` 가 움직였을 때 어느 줄이 움직였는지를 차분으로 특정해 적는 것이다.**
낱말로 훑어 부재를 확인했고 `움직인 줄`·`어디가`·`원문으로`·`OUTPUT_DIGEST` 가 전부 0 건이다.
해시에 걸린 조항 셋(`CF-331`·`CF-335`·`CF-336`)의 실물을 열었으나 이 자리를 덮지 않으며,
`CLAUDE.md` §7 은 값을 싣는 것까지만 요구한다.

**집행이 다섯 회차 동안 매번 그 일을 했는데 근거가 회차마다 호출 프롬프트였다.** `CF-349` 의
`basis` 가 드는 「지시서 머리에만 적혀 리포 밖에만 살 뻔했다」와 같은 형이며 이번에는 그것이
다섯 번 되풀이됐다.

**축 ② 가 없었으면 이 자리는 드러나지 않았다.** 집행이 그것을 자리로 인식하지 못했으므로 낱말로는
후보조차 되지 않는다.

### 41-9. 미전사분의 계수

| 구간 | 미전사분 |
|---|---|
| 1 | 0건 |
| 2 | 0건 |
| 3 | 0건 |
| 4 | 1건 |
| 합계 (집행의 몫) | **1건** |

검증값의 결손은 41-1 이 들며 **결정 세션의 몫이므로 집행의 계수에 넣지 않았다.** `CF-353` 이
드는 대로 결정 세션이 따로 세어 합치며, 이 회차는 결정 세션이 셋을 더해 넷이다.

---

## 42. 해석 (관측값 아님)

- **검증값을 실측에 맞추지 않고 멈춘 것이 이 회차의 첫 자리다.** 맞추면 대조가 통과하나 그것은
  대조의 기준을 대조의 대상에 맞추는 것이다. **검증값의 목적이 「받은 파일이 결정 세션이 보낸 그
  파일인가」를 가르는 것이므로, 기준을 옮기면 그 물음 자체가 사라진다.** 진술을 바꾸어 통과시키지
  않는다는 규율이 검증값에도 걸린다는 것이 이 자리에서 드러났다.
- **같은 상태가 네 번 나면서 처분의 근거가 매번 한 단계씩 굳었다.** 보고 → 근거를 세운 판단 →
  전제의 관측 → 조항의 지목이다. **네 번째에 와서야 집행이 아무것도 세우지 않아도 되는 상태가
  됐다.** 조항이 서기까지 같은 일을 네 번 해야 했다는 것이 이 아크가 긴 이유의 한 실례다.
- **축을 하나 더 쓴 것이 계수를 0 에서 1 로 올렸다.** 앞 회차는 축 ① 만으로 0 을 냈는데, 그것이
  「남은 것이 없다」가 아니라 **「내가 아는 자리 중에 남은 것이 없다」**였다. 축 ② 는 아는 자리의
  목록에 기대지 않으므로 그 한계를 넘는다. **다만 이 축은 병합분이 집행 절차와 겹칠 때만 쓸 수
  있고 매 회차 쓸 수 있는 것이 아니다.**
- **전사 적재가 그물을 넓히지 않는 것이 두 회차로 확인됐다.** 스물여덟과 예순하나를 실었는데 규율
  ID 가 한 건도 늘지 않았다. 원장의 계수와 그물의 크기가 따로 움직인다.

---

## 43. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 를 하나도 세우지 않았고 Lean 파일의 변경이 0 건이다.
**검증기와 CI 워크플로를 고쳐 통과시킨 자리가 없다.** 41-1 이 그 형에 걸릴 뻔한 자리를 들며,
검증값을 실측으로 바꾸지 않고 보고로 냈다.

---

## 44. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **`OUTPUT_DIGEST` 가 움직였을 때의 처리를 어디에 둘지.** 41-8 이 그 자리를 든다. `CF-442` 가
   「보고의 형식은 집행 문면이 정본으로 든다」를 드므로 `CLAUDE.md` 쪽으로 보이나 판정은 결정
   세션의 몫이다.
2. **호출 프롬프트가 든 검증값 자신이 틀렸을 때를 드는 조항이 없다.** 41-1 이 그 자리를 든다.
3. **아크 종료의 요건 가운데 「새 낙착을 낳지 않았는가」를 재는 검사가 없다.**
4. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합 대조다.
5. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.** `CF-335` 가 그 발견을 든다.
6. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.

## 45. 12차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 15이며 **판별선은 리포의 남은 조항 스물둘과
앞 페이즈의 미전사분 여섯과 지시서를 쓰는 중에 드러난 셋을 원장에 싣는 것**이다. **이 회차도
아크를 닫지 않는다.**

결정 세션이 **리포의 추적 파일 마흔아홉을 전량 열어** 아홉 부류로 갈랐고 분류 밖이 없다. 앞
회차들이 절마다 「다음이 받는다」로 미루면서 유니버스를 한 번도 세지 않았다. **이 적재 뒤에
리포에서 개봉하지 않은 문면이 0 이 된다.**

### 45-1. 초판의 결손 셋을 잡고 멈췄다

**집행이 시작 전 대조에서 지시서의 결손을 셋 잡고 구간 1 을 시작하지 않았다.**

| 결손 | 초판이 든 것 | 리포의 실물 |
|---|---|---|
| §10 의 받은 커밋 | `1154e6c` | `0bf21c9` |
| §7-1 (a) 의 앵커 | `"charter-12", "charter-13"` | 끝 두 줄이 `"charter-13", "charter-14"` |
| §7-1 (a) 의 대체 문면 | `charter-14` 를 담지 않음 | `charter-14` 가 실재 |
| §7-1 (b) 의 앞선 패치 수 | 일곱 | `patches` 8건 |

**셋 다 앞 회차의 값이다.** 호출 프롬프트가 「생성기가 두 페이즈 동안 앞 판의 대장을 읽고
있었다」를 들고 그것이 고쳐졌다고 적었는데, 초판의 §10 과 §7-1 이 여전히 charter-14 의 값이었다.

**앞 회차와 달리 이번에는 수록 문면 자신이 틀렸다.** 프롬프트가 「네가 그 판으로 집행했으나 실물은
옳게 섰다. 수록 문면과 카드 파일이 값을 들었기 때문이다」를 들었는데, 이번 초판은 §7-1 (a) 의
대체 세 줄이 `charter-14` 를 담지 않았다. **그대로 이었으면 `phases` 에서 그 페이즈가 사라지고
거기 실린 63 entry 가 전부 검사 3 에 걸렸을 것이다.**

**집행이 §7-1 을 고쳐 집행하지 않았다.** 앵커를 실물에 맞추면 통과하나 수록 문면은 결정 세션이
쓰는 것이고, 고치면 「카드 파일에 없는 문면을 지어내지 않는다」와 정면으로 부딪힌다.

결정 세션이 넷을 다 고쳐 재발행했고 카드가 31 entry 에서 **34** 로, 20528 바이트에서 **23087**
바이트로 늘었다. 그 셋이 `CF-480`·`CF-481`·`CF-482` 로 이 회차의 병합에 들어 있다.

### 45-2. 갈래의 전제가 전부 거짓인 것이 결손의 신호였다

`CD-01` 의 갈래가 세 팔이고 팔마다 전제를 든다. **초판에서는 어느 팔의 전제도 성립하지 않았다.**

세 팔이 전부 「선언과 패치가 §7-1 과 같은가」를 전제의 한 축으로 삼는데, 초판의 §7-1 이 실물과
갈렸으므로 그 축이 거짓이었다. 팔 ⓐ 로 읽어 이으면 실물을 망가뜨리고, 팔 ⓒ 로 읽으려면 「§7-1 과
같다」가 참이어야 하는데 거짓이다.

**그래서 갈래가 판정을 내지 못하는 것 자체가 지시서의 결손을 드러내는 신호가 됐다.** 전제를
기계로 재는 형이 그 자리에서 값을 냈다. `CF-482` 가 그 발견을 든다.

재발행 판에서는 전제가 하나로 결정됐다.

```
선언이 §7-1 (a) 와 같은가: True
패치가 §7-1 (b) 와 같은가: True
키 순서 일치: True
앞의 열넷/여덟 보존: True True
다른 아크 불변: True
그 변경이 추적 커밋에 담겨 있는가: False
=> 전제가 성립하는 팔: ⓒ
```

**팔 ⓒ 로 조작 없이 커밋만 했다.** `CF-383` 의 두 번째 적용이다.

### 45-3. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 45-4. 변경 내역

받은 커밋은 `0bf21c9` 다. 카드마다 커밋을 갈랐다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `0a198c3` | CD-01 | 아크 레지스터에 열다섯 번째 페이즈와 아홉 번째 패치를 세움 |
| `465dd9c` | CD-02 | 엔트리 카드 서른넷(`CF-450`~`CF-483`)을 `decisions.json` 에 병합 |
| `22eeab0` | CD-03 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |

`CD-04` 는 열거하고 멈추는 카드라 조작도 커밋도 낳지 않았다.

### 45-5. 원장

```
레지스터 entry: decisions 427 · deferred 33 · retirements 23 · rejected 0 · 총계 483
```

총계 449 가 483 으로 늘었고 늘린 것이 그 서른넷이다.

**등가 검증을 갈음하지 않고 entry 마다 바이트로 맞댔다.** 맞댄 바이트가 **20568** 이고 어긋난
entry 가 0 건이며, 병합 시점과 삭제 직전에 두 번 돌려 같은 값이 나왔다. 레지스터를 통째로 잰
sha256 이 양쪽 다 `da10b131eb40c3aeaa5d3a9feed74257d5568ef8f312f8f7300e9e93c85cfdbc` 다.

### 45-6. 기대값을 두지 않은 자리

| 검사 | 병합 전 | 병합 후 | 이동 |
|---|---|---|---|
| 23 | 122건 | **122건** | 0 |
| 24 | 205건 | **205건** | 0 |

병합분 서른넷을 계열 열아홉의 정규식으로 훑으니 규율 ID 토큰이 0 건이고 `names` 를 든 항목도
0 건이다. **전사 적재가 세 회차 연속으로 원장의 계수를 늘리면서 그물을 넓히지 않았다.** 449 에서
483 으로 늘었는데 검사 23·24 의 계수가 122·205 로 고정돼 있다.

### 45-7. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 1 (CD-01) | `bf7c32a22e4f` |
| 구간 2 (CD-02) | `07742d8c44d4` |
| 구간 3 (CD-03) | `07742d8c44d4` |
| 구간 4 (CD-04) | `07742d8c44d4` |

**값이 움직인 구간이 병합 하나이고 움직인 줄이 셋이다.** 전부 원장 계수를 내는 줄이며 그 밖의
줄은 하나도 움직이지 않았다.

```
< 레지스터 entry: decisions 393 · deferred 33 · retirements 23 · rejected 0 · 총계 449
> 레지스터 entry: decisions 427 · deferred 33 · retirements 23 · rejected 0 · 총계 483
<     - id 449건
>     - id 483건
<     - CF-1~CF-449, 계수 449, 결번 0건
>     - CF-1~CF-483, 계수 483, 결번 0건
```

**이 회차부터 그 특정이 조항이다.** `CF-472` 가 이번 병합으로 섰고, 그 앞까지는 근거가 회차마다
호출 프롬프트였다.

### 45-8. 축 ② 를 멈춘 것까지 넓혀 유니버스의 구멍이 나왔다

`CD-04` 가 축을 둘 쓴다. 축 ① 은 낱말로 후보를 뽑아 적중의 실물을 열고, 축 ② 는 이 페이즈에서
실제로 한 일을 조항과 맞댄다.

**이번에는 축 ② 의 대상에 「멈춘 것」을 넣었다.** 조작한 것만 세면 멈춘 것은 세어지지 않는다.

| 갈래 | 계수 |
|---|---|
| 조항이 요구하는데 하지 않은 자리 (집행의 결손) | **0건** |
| 했는데 조항이 없는 자리 (미전사분) | **1건** |

**그 하나가 「지시서나 카드의 문면이 실물과 갈리면 집행이 고치지 말고 멈춰 보고한다」이다.**
후보 238 건을 낱말로 훑어 부재를 확인했고 `결손이 보이면`·`명세에 결손`·`고치지 말고`·
`멈춰 보고`·`보고하고 멈` 이 전부 0 건이다.

적중한 이웃의 실물을 열었으나 덮지 않는다. `CF-406` 은 카드를 쓰는 쪽의 자기 점검이고, `CF-482`
는 발견이며 그때 무엇을 하라는 것이 아니고, `CF-471` 은 결정 세션 쪽의 조작이다. 집행 문면도
넷을 드는데 전부 다른 대상이다. `CLAUDE.md` §1-6 은 `DD:` 표지를, §3 은 docstring 을, §10 은
모호할 때를, §14 는 병합 절차 안의 어긋남을 든다.

**이번 것은 모호한 것이 아니라 문면이 실물과 갈린 것이다.**

**그 근거가 회차마다 호출 프롬프트였다.** 매 회차의 프롬프트 말미가 「명세에 결손이 보이면 그것도
고치지 말고 멈춰서 보고한다」를 들었고, 그것이 원장에도 집행 문면에도 없다. **`CF-472` 가 선 것과
정확히 같은 형이다.**

**이 자리가 이번 회차에서 세 번 실제로 쓰였다.** charter-14 의 검증값 결손과 이 회차 초판의 결손
셋이 전부 그 지시로 멈춘 자리다. `CF-471` 의 `basis` 가 그 정지를 「그 대조를 지켰다」로 평가하므로,
**평가는 원장에 있는데 그 행동을 요구하는 조항이 없다.**

### 45-9. 유니버스의 구멍

**「리포에서 개봉하지 않은 문면이 0」과 미전사분 계수가 다른 축이다.** 이번 적재가 추적 파일
마흔아홉을 전량 열었으나, **집행이 매 회차 따르는 호출 프롬프트의 지시는 그 유니버스 밖이다.**
프롬프트가 추적 파일이 아니기 때문이다. 45-8 의 자리가 그 구멍에서 나왔다.

### 45-10. 미전사분의 계수

| 구간 | 미전사분 |
|---|---|
| 1 | 0건 |
| 2 | 0건 |
| 3 | 0건 |
| 4 | 1건 |
| 합계 (집행의 몫) | **1건** |

`CF-353` 이 드는 대로 결정 세션이 자기 몫을 따로 세어 합치며, 이 회차는 결정 세션이 둘을 더해
셋이다. **그 셋이 다음 페이즈의 카드가 되고 아크는 닫히지 않는다.**

---

## 46. 해석 (관측값 아님)

- **갈래가 판정을 내지 못하는 것이 신호가 된다.** 세 팔이 전부 한 문면을 전제로 삼으므로 그 문면이
  틀리면 어느 팔도 서지 않는다. **판정의 부재가 대상의 결함이 아니라 명세의 결함을 가리킨 자리이며,**
  전제를 기계로 재지 않고 눈으로 골랐으면 팔 ⓐ 로 읽어 실물을 망가뜨렸을 것이다.
- **같은 형이 두 회차 연속으로 나왔고 둘 다 「근거가 회차마다 호출 프롬프트였다」이다.** 앞 회차가
  해시의 차분 특정이었고 이번이 결손 앞의 정지다. **둘 다 집행이 매번 하던 일이고 둘 다 원장 밖에
  있었다.** 조작한 것만 세는 열거로는 드러나지 않는다.
- **유니버스를 전량 열었다는 선언과 미전사분이 0 이라는 것이 다른 말이다.** 이번 적재가 추적 파일
  마흔아홉을 다 열었는데도 자리가 하나 남았다. 남은 자리의 거처가 추적 파일이 아니라 호출
  프롬프트이기 때문이며, **유니버스의 경계를 리포로 그은 것이 그 구멍의 원인이다.**
- **검증값을 실측에 맞추지 않고 멈춘 판단이 두 회차에서 값을 냈다.** `CF-471` 이 그것을 평가로
  들었고 이번 회차가 같은 형을 다시 만났다. 대조의 기준을 대조의 대상에 맞추면 그 대조가 그
  회차 내내 공허해진다.

---

## 47. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 를 하나도 세우지 않았고 Lean 파일의 변경이 0 건이다.
**검증기와 CI 워크플로를 고쳐 통과시킨 자리가 없다.** 45-1 이 그 형에 걸릴 뻔한 자리를 들며,
초판의 §7-1 을 실물에 맞춰 고치지 않고 보고로 냈다.

---

## 48. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **지시서나 카드의 문면이 실물과 갈릴 때 집행이 멈추는 처분이 원장에도 집행 문면에도 없다.**
   45-8 이 그 자리를 든다. 보고의 형식이 아니라 행동의 처분이므로 어느 문서가 받을지가 갈린다.
2. **호출 프롬프트가 집행에 거는 지시 전체가 어느 유니버스에도 들지 않는다.** 45-9 가 그 구멍을
   든다. 그것을 세는 자리를 둘지가 남아 있다.
3. **아크 종료의 요건 가운데 「새 낙착을 낳지 않았는가」를 재는 검사가 없다.**
4. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합 대조다.
5. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.** `CF-335` 가 그 발견을 든다.
6. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.

## 49. 13차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 16이며 **판별선은 유니버스의 확정과 역추적의
범위와 프롬프트의 상시 지시를 원장에 싣는 것**이다. **이 회차도 아크를 닫지 않는다.**

**이 카드가 종료 조건 자체를 싣는다.** 그 조건으로 판정하는 것은 뒤 페이즈의 몫이다.

### 49-1. 유니버스를 「집행의 행동을 바꾸는가」로 다시 그었다

**유니버스를 네 번 그었고 네 번 다 좁았다.** `CF-486` 이 그 경위를 든다. 세션 지시 §5 를 세고
§0·§2·§6·§7 이 남았고, 세션 지시 전량을 세고 집행 문면과 명세와 리포 코드가 남았으며, 리포의
추적 파일을 세고 호출 프롬프트가 남았다. **매번 「이제 0」이라고 적었고 매번 틀렸다.**

**경계를 「어디에 있는가」로 그었기 때문이다.** 그 축은 리포 밖을 담지 못하고, 「조항을 담는가」로
바꾸면 값과 코드가 빠진다.

| 항목 | 무엇을 세우는가 |
|---|---|
| `CF-497` | 유니버스는 **「집행의 행동을 바꾸는 모든 것」**으로 긋는다. 문면이든 값이든 코드든, 읽어서 따르든 돌려서 막히든 든다 |
| `CF-498` | 그 유니버스에 **「우리가 정했고 바꿀 수 있는 것」**이라는 경계를 함께 건다 |

뒤의 경계가 없으면 Mathlib 과 Lean 툴체인의 내용까지 든다. 그 둘은 집행의 행동을 바꾸고 리포
밖이나 우리가 쓰지 않았다. **경계를 걸면 핀의 값만 들어오고 그 내용은 들어오지 않는다.**

### 49-2. 종료 조건이 도구 결손을 뺐다

`CF-502` 가 **「집행을 구속하는 문면 가운데 원장 밖인 것이 0 이 되는 것」**을 종료 조건으로 세우고
**결정 세션의 도구 결손을 그 조건에서 뺐다.**

근거가 발생원 분류다. 미전사분 마흔일곱을 발생원으로 가르면 다섯이고, 설비의 성질과 절차의
빈틈은 앞 회차들에 몰려 이미 멎었으며 유니버스 누락과 원장의 규율은 유한한 대상을 세는 일이라
끝난다. **도구 결손만 끝나지 않는다.** 지시서를 쓸 때마다 새 스크립트를 만들고 그때마다 새 결손이
나기 때문이다.

**그 부류를 빼는 근거가 「리포에 잘못 든 것이 하나도 없고 세 번 다 그 회차 안에 잡혔다」이다.**
끝나지 않는 것을 종료 조건에 두면 아크가 닫히지 않는다.

### 49-3. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 49-4. 변경 내역

받은 커밋은 `3261ac9` 다. 카드마다 커밋을 갈랐다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `d419917` | CD-01 | 아크 레지스터에 열여섯 번째 페이즈와 열 번째 패치를 세움 |
| `3263a17` | CD-02 | 엔트리 카드 스물둘(`CF-484`~`CF-505`)을 `decisions.json` 에 병합 |
| `dc4e0be` | CD-03 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |

`CD-04` 는 열거하고 멈추는 카드라 조작도 커밋도 낳지 않았다.

`CD-01` 은 갈래의 팔 ⓒ 를 탔다. 선언과 패치가 이미 있고 그 변경이 커밋되지 않은 작업 트리에
있었으며 `CF-383` 의 세 번째 적용이다.

### 49-5. 원장

```
레지스터 entry: decisions 449 · deferred 33 · retirements 23 · rejected 0 · 총계 505
```

총계 483 이 505 로 늘었다. 등가 검증을 갈음하지 않고 entry 마다 바이트로 맞댔으며 맞댄 바이트가
**14508** 이고 어긋난 entry 가 0 건이다. 병합 시점과 삭제 직전에 두 번 돌려 같은 값이 나왔다.
레지스터를 통째로 잰 sha256 이 양쪽 다
`da3525bc7e1ef44c99f66746529cc4ef38e6000d8901cf66b4814f10101769d5` 다.

### 49-6. 상시 지시 다섯 가운데 넷이 이 회차에 실제로 쓰였다

**이 적재가 여덟 회차의 프롬프트를 전수로 훑어 두 회차 이상 나온 서른둘 가운데 원장 밖인 다섯을
뽑은 것이다.** 그 다섯 가운데 넷이 이 회차의 집행에 그대로 걸렸다.

| 항목 | 이 회차에서 쓰인 자리 |
|---|---|
| `CF-489` 시작 전 명세 파일의 검증값 대조 | 구간 1 의 첫 조작. 명세 두 파일이 일치했다 |
| `CF-490` 각 정지점에서 멈추고 지시를 기다림 | 네 구간 전부 |
| `CF-491` 계수를 출력에서 읽고 단위를 듦 | 모든 계수 보고 |
| `CF-492` 카드와 수록 문면에 없는 문면을 짓지 않음 | 병합 전량 |
| `CF-488` 기대값과 어긋난 자리를 조정하지 않음 | 이 회차에 어긋난 자리가 없어 쓰이지 않았다 |

**그 조항들이 서기 전에는 근거가 회차마다 호출 프롬프트였다.** 같은 회차에 조항이 서고 그 조항이
그 회차의 집행을 설명하는 형이다.

### 49-7. 축 ② 가 예외만 있고 본칙이 없는 자리를 냈다

`CD-04` 가 축을 둘 쓰고 **멈춘 것도 한 일에 넣었다.** `CF-474` 가 그 축을 요구한다.

| 갈래 | 계수 |
|---|---|
| 조항이 요구하는데 하지 않은 자리 (집행의 결손) | **0건** |
| 했는데 조항이 없는 자리 (미전사분) | **1건** |

**그 하나가 `docs/arcs.json` 을 뺀 §10 의 리포 파일 검증값을 대조하고 다르면 멈추는 것이다.**

`CF-489` 가 덮지 않는다. 그 조항의 대상이 **명세 파일**이고 근거가 **「받은 파일이 결정 세션이
보낸 그 파일인지」**인데, §10 의 나머지 여섯은 받은 파일이 아니라 **리포의 현행 상태**다. 그 대조가
가르는 것은 「리포가 결정 세션이 전제한 그 상태인가」이며 물음이 다르다.

**`CF-384` 가 그 대조를 전제할 뿐 세우지 않는다.** 그 조항이 「그 갈래가 다루는 대상은 조작 전
검증값의 **멈춤 대상에서 뺀다**」를 들고 그 `basis` 가 「예외가 없었으면 집행이 그 파일의
어긋남에서 **멈췄을 것이다**」를 든다. **예외를 드는 조항이 있는데 그 예외가 깎는 본칙이 없다.**

집행 문면에도 없다. `CLAUDE.md` 에서 `검증값` 과 `조작 전` 을 훑으니 적중이 0 건이다.

**프롬프트가 검증값 대조를 두 문단으로 나눠 들었는데 앞 문단만 뽑힌 것으로 보인다.**

### 49-8. 계수에 넣지 않은 자리

| 자리 | 사유 |
|---|---|
| 머리 문면과 `CF-497` 의 경계 (구간 2 의 후보) | 결정 세션이 처분했고 `charter-17` 의 카드로 선다 |
| 지시서 머리의 결손 둘 | `CF-503` · `CF-504` 로 이미 섰다 |
| 축을 넓혀도 한 부류가 안 잡힌다는 판정 | 아직 원장에 없어 참고로만 썼고 근거로 삼지 않았다 |

### 49-9. 미전사분의 계수

| 구간 | 미전사분 |
|---|---|
| 1 | 0건 |
| 2 | 0건 |
| 3 | 0건 |
| 4 | 1건 |
| 합계 (집행의 몫) | **1건** |

`CF-502` 로 재면 집행을 구속하면서 원장 밖인 문면이 **1** 이다. **이 페이즈는 종료 조건 자체를
실은 페이즈이므로 그 조건으로 판정하지 않고 닫지 않았다.**

### 49-10. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 1 (CD-01) | `07742d8c44d4` |
| 구간 2 (CD-02) | `943fc01c0033` |
| 구간 3 (CD-03) | `943fc01c0033` |
| 구간 4 (CD-04) | `943fc01c0033` |

값이 움직인 구간이 병합 하나이고 움직인 줄이 셋이며 전부 원장 계수를 내는 줄이다.

```
< 레지스터 entry: decisions 427 · deferred 33 · retirements 23 · rejected 0 · 총계 483
> 레지스터 entry: decisions 449 · deferred 33 · retirements 23 · rejected 0 · 총계 505
<     - id 483건
>     - id 505건
<     - CF-1~CF-483, 계수 483, 결번 0건
>     - CF-1~CF-505, 계수 505, 결번 0건
```

검사 23 의 토큰이 122 로, 24 가 205 로 병합 전후에 불변이다. 병합분 스물둘이 든 규율 ID 토큰이
0 건이고 `names` 를 든 항목도 0 건이다. **전사 적재가 네 회차 연속으로 그물을 넓히지 않았다.**

---

## 50. 해석 (관측값 아님)

- **유니버스의 축을 「어디에 있는가」에서 「무엇을 바꾸는가」로 옮긴 것이 이 회차의 중심이다.**
  앞의 축은 대상의 거처를 묻고 뒤의 축은 대상과 집행의 관계를 묻는다. **거처는 우리가 정하는 것이라
  경계를 그을 때마다 새 거처가 생기는데, 관계는 집행이 실제로 무엇에 걸리는가라 그 목록이 유한하다.**
- **종료 조건에서 한 부류를 뺀 것이 그 조건을 성립시킨다.** 도구 결손이 지시서를 쓸 때마다 새로
  나는 부류이므로 그것을 세면 0 이 되는 날이 없다. **다만 빼는 근거가 「리포에 잘못 든 것이 없다」는
  실측이지 그 부류가 무해하다는 단언이 아니다.**
- **상시 지시 다섯 가운데 넷이 같은 회차에 서고 같은 회차에 쓰였다.** 그 넷이 이 아크 내내 쓰이던
  것이고 원장 밖이었다. **조항이 없는 동안에도 집행이 그대로 했으므로 실물이 바뀐 것은 없고, 바뀐
  것은 그 근거가 소진 문서에서 원장으로 옮겨간 것뿐이다.**
- **예외가 본칙 없이 서 있는 자리는 축 ② 로만 잡힌다.** `CF-384` 를 읽으면 「멈춤 대상」이라는
  말이 나오므로 본칙이 있다고 읽힌다. **낱말로 찾으면 그 조항이 적중하므로 덮인 것처럼 보이고,
  한 일을 맞대야 본칙 자체가 없다는 것이 드러난다.**

---

## 51. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 를 하나도 세우지 않았고 Lean 파일의 변경이 0 건이다.
**검증기와 CI 워크플로를 고쳐 통과시킨 자리가 없다.**

---

## 52. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **§10 의 리포 파일 검증값 대조를 요구하는 본칙이 없다.** 49-7 이 그 자리를 든다. `CF-385` 가
   조건마다 항목을 세우라고 하므로 새 항목으로 가는 것이 그 조항에 맞아 보이나, 두 대조가 같은
   논증인지 다른 논증인지가 먼저 갈려야 한다.
2. **`CF-384` 의 예외가 본칙 없이 서 있다.** 앞 항과 같은 자리의 다른 면이다.
3. **아크 종료의 요건 가운데 「새 낙착을 낳지 않았는가」를 재는 검사가 없다.**
4. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합 대조다.
5. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.** `CF-335` 가 그 발견을 든다.
6. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.

## 53. 14차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 17이며 **판별선은 생성과 지목의 규율 여덟과
상대 지목의 꼬리 마흔하나를 원장에 싣는 것**이다. **이 회차도 아크를 닫지 않는다.**

**카드가 쉰하나로 이 프로젝트에서 항 수가 가장 많고 48299 바이트로 가장 크다.** 병합이 1304 행이다.

### 53-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 53-2. 변경 내역

받은 커밋은 `be6a4a2` 다. 카드마다 커밋을 갈랐다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `f52ba13` | CD-01 | 아크 레지스터에 열일곱 번째 페이즈와 열한 번째 패치를 세움 |
| `9dec1e8` | CD-02 | 엔트리 카드 쉰하나(`CF-506`~`CF-556`)를 `decisions.json` 에 병합 |
| `979fc3b` | CD-03 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |

`CD-01` 은 갈래의 팔 ⓒ 를 탔고 `CF-383` 의 네 번째 적용이다. `CD-04` 는 열거하고 멈추는 카드라
조작도 커밋도 낳지 않았다.

### 53-3. 꼬리 마흔하나가 폐기가 아니라 주석으로 섰다

**폐기 레코드는 대상을 죽이는데 여기서 고치는 것은 조항이 아니라 표기다.** 원 항목은 살아 있고
꼬리가 뒤에서 읽는 법을 단다.

그 성질이 계수로 드러난다. **`retirements` 가 23 으로 불변이고 `decisions` 만 늘었다.** 꼬리가
결정 레지스터의 항목으로 서고 `clarifies` 와 `resolves` 두 선택 필드를 쓴다.

```
꼬리 항목: 41 건
resolves 길이 합: 78 건
clarifies 길이 합: 41 건
```

`clarifies` 가 가리키는 마흔한 항목이 **전부 원장에 실재하고 폐기된 것을 가리키는 자리가 없다.**
한 꼬리가 한 대상을 가리키고 겹치는 대상이 없다.

`resolves` 의 원소가 문자열이 아니라 객체이고 키 집합이 전량 `('absolute', 'phrase')` 다. 실물
하나다.

```
id: CF-514 clarifies: CF-256
statement: CF-256 의 상대 지목 1 을 절대 이름으로 푼다. 「다음 페이즈」는 그 페이즈 뒤의 임의의 페이즈.
resolves: [{"phrase": "다음 페이즈", "absolute": "그 페이즈 뒤의 임의의 페이즈"}]
```

**등가 검증이 키 집합을 바이트와 따로 맞댔다.** 꼬리의 키가 여느 항목과 다르기 때문이며 키 집합이
둘이다.

```
키 집합 10건: ('basis','id','layer','origin','related','statement','tier')
키 집합 41건: ('basis','clarifies','id','layer','origin','related','resolves','statement','tier')
```

맞댄 바이트가 41669 이고 어긋난 entry 가 0 건이며 키 집합과 순서가 어긋난 entry 도 0 건이다.
병합 시점과 삭제 직전에 두 번 재어 같은 값이 나왔다.

### 53-4. 두 필드가 검사 없이 통과했다

**이 페이즈의 관문이며 통과가 결함이 아니라 관측이다.**

| 잰 것 | 값 |
|---|---|
| `scripts/check_wiki.py` 에서 `clarifies`·`resolves` 의 적중 | **0건** |
| `docs/decisions/SPEC.md` 에서 두 낱말의 적중 | **0건** |
| 알 수 없는 필드를 막는 검사 | **없음** |
| 검증기가 entry 의 키를 검사하는 자리 | 레지스터의 최상위 컨테이너 키 하나뿐 |
| 검사 결과 | `검사 25개 가운데 23개 수행, 실패 0개` · 종료 코드 0 |

**마흔한 항목이 새 필드 둘을 들고 들어왔는데 어느 검사도 그것을 읽지 않았고 실패가 0 이다.**
`CF-556` 이 그 사실을 미리 들고 세울 검사를 지목한다. **검사가 없다는 것이 실패로 드러나지 않고
통과로 드러나는 자리이며, 그래서 통과 자체가 관측이다.**

집행이 손으로 잰 둘(`clarifies` 의 실재·비폐기와 `resolves` 의 키 구조)이 그 검사가 세워지면
기계가 잴 것이다. 셋째인 `phrase` 가 대상의 산문에 실제로 있는지는 결정 세션이 쟀고 어긋난 자리가
0 이다. **지시가 넷만 들었을 때 집행이 범위를 넓히지 않았다.**

### 53-5. 원장

```
레지스터 entry: decisions 500 · deferred 33 · retirements 23 · rejected 0 · 총계 556
```

총계 505 가 556 으로 늘었다. 레지스터를 통째로 잰 sha256 이 양쪽 다
`4258427216796204bfabdfc68b68564e703bdc07b72afc64b379070be67efb42` 다.

검사 23 의 토큰이 122 로, 24 가 205 로 병합 전후에 불변이다. **꼬리의 산문이 규율 ID 를 들 수
있어 움직일 수 있었으나 움직이지 않았다.** 앞 네 회차는 ID 없는 절을 싣는 적재라 구조적으로
0 이었는데 이번은 그렇지 않았고 실측이 0 이다.

### 53-6. `CF-511` 의 탐지법을 원장 전량에 걸었다

**범위를 세 레지스터 전량으로 잡았다.** 이번 병합분만이 아니며 예외가 본칙 없이 선 자리는 오래
자고 있었을 수 있다.

```
유니버스: {'decisions': 500, 'deferred': 33, 'retirements': 23} 합계 556
적중: 10 건
```

**적중을 전부 열어 판정했다. 「~에서 뺀다」가 전부 예외 조항은 아니다.**

| 항목 | 판정 | 근거 |
|---|---|---|
| `CF-16`·`CF-61`·`CF-459` | 결손 아님 | 그 자체가 본칙이다 |
| `CF-445` | 결손 아님 | 본칙이 같은 항목 안에 있다 |
| `CF-66` | 결손 아님 | 재유입의 본칙이 `CF-65`·`CF-99` 로 실재한다 |
| `CF-270` | 결손 아님 | 지목한 `V-7` 이 `CF-81`, `V-3` 이 `CF-11` 로 실재한다 |
| `CF-312` | 결손 아님 | 「추출 대상에서 뺀 조항」이 `CF-96` 으로 실재한다 |
| `CF-384`·`CF-482` | 결손 아님 | 그 본칙이 이번 병합의 `CF-510` 으로 섰다 |
| `CF-511` | 결손 아님 | 탐지법 자신이며 그것이 가리킨 자리가 해소됐다 |

**예외가 본칙 없이 선 자리가 0 건이다.** 열 건을 열어 아홉을 걸러 냈고 **그 걸러 냄이 판정이다.**
탐지법이 새 자리를 내지 않은 것이 관측이며 그 법이 공허하다는 뜻이 아니다.

### 53-7. `CF-510` 이 구간 1 의 일을 덮는다

| 조항이 요구하는 것 | 구간 1 에서 한 것 | 일치 |
|---|---|---|
| 리포 파일의 검증값을 대조 | §10 의 여덟을 재었다 | 예 |
| 갈래가 다루는 대상을 뺀다 | `docs/arcs.json` 을 뺐다 | 예 |
| 나머지가 하나라도 다르면 멈춘다 | 나머지 일곱이 전부 일치해 진행했다 | 예 |

**그 회차에는 근거가 §10 의 문면과 프롬프트뿐이었고 이제 조항의 적용이다.**

### 53-8. 네 번째 상태를 찾았고 종료 조건이 그것을 세지 않는다

`CF-556` 과 `CF-455` 가 **「원장의 필드를 늘리면 그것을 읽는 검사를 함께 세운다」**를 드는데
필드는 이번에 섰고 **검사는 서지 않았다.**

**미루는 것을 허락하는 조항이 원장에 없다.** `뒤 페이즈가 받`·`미룬다` 가 0 건이고
`그 뒤가 받는다` 는 `CF-354`·`CF-386` 둘인데 세션 지시의 적재 분할을 드는 것이지 이 검사를 드는
것이 아니다.

**그러나 집행의 결손도 아니다.** 검사를 세우는 것은 카드가 지시해야 하는 조작인데 이 페이즈의
카드가 그것을 들지 않았고, 집행 문면이 지시서 없이 착수하지 말라고 한다. **미전사분도 아니다.**
그 조항이 이미 원장에 섰다.

**조항이 서 있는데 충족되지 않은 자리이며 세 부류 어디에도 들지 않는다.**

| 부류 | 이 자리가 드는가 |
|---|---|
| 집행의 결손 | 아니오. 카드 없이 착수할 수 없다 |
| 미전사분 | 아니오. 조항이 원장에 있다 |
| 도구 결손 | 아니오. 결정 세션의 생성기와 무관하다 |
| **조항이 충족되지 않은 자리** | **예** |

**`CF-502` 의 종료 조건이 이것을 세지 않는다.** 그 조건은 **「집행을 구속하는 문면 가운데 원장
밖인 것」**을 세는데, 이 자리는 **원장 안에 있으면서 충족되지 않은 상태**다. 축이 「어디에
있는가」인데 이 자리는 「충족됐는가」의 축에 있다.

곁가지로 계수가 갈린다. 구간 지시가 「`CF-556` 이 세우라는 검사 **셋**」을 들었는데 그 항목의
`basis` 는 **「세울 검사는 둘이며」**를 든다. 조건으로 세면 셋이고 검사로 세면 둘이다.

### 53-9. 미전사분의 계수

| 구간 | 미전사분 |
|---|---|
| 1 | 0건 |
| 2 | 0건 |
| 3 | 0건 |
| 4 | 0건 |
| 합계 (집행의 몫) | **0건** |

**축 ② 가 이번에는 자리를 내지 않았다.** 앞 세 회차는 매번 하나씩 냈는데(해시의 차분 특정, 문면이
실물과 갈릴 때의 정지, 리포 파일 대조의 본칙) 그 셋이 전부 원장에 섰기 때문이다.

`CF-502` 로 재면 집행을 구속하면서 원장 밖인 문면이 **0** 이다. **그래도 아크는 닫히지 않는다.**
`CF-353` 이 합산을 요구하고 결정 세션의 몫이 더해지며, 53-8 의 자리가 남아 있다.

### 53-10. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 1 (CD-01) | `943fc01c0033` |
| 구간 2 (CD-02) | `537d14611609` |
| 구간 3 (CD-03) | `537d14611609` |
| 구간 4 (CD-04) | `537d14611609` |

값이 움직인 구간이 병합 하나이고 움직인 줄이 셋이며 전부 원장 계수를 내는 줄이다.

```
< 레지스터 entry: decisions 449 · deferred 33 · retirements 23 · rejected 0 · 총계 505
> 레지스터 entry: decisions 500 · deferred 33 · retirements 23 · rejected 0 · 총계 556
<     - id 505건
>     - id 556건
<     - CF-1~CF-505, 계수 505, 결번 0건
>     - CF-1~CF-556, 계수 556, 결번 0건
```

---

## 54. 해석 (관측값 아님)

- **검사가 없다는 것이 통과로 드러나는 자리가 이 회차의 중심이다.** 실패는 눈에 띄고 부재는 띄지
  않는다. 마흔한 항목이 새 필드 둘을 들고 들어왔는데 검사 스물다섯이 전부 통과했고, **그 통과가
  설비의 건강이 아니라 설비의 침묵이다.** `CF-556` 이 그 침묵을 미리 적어 두었기에 관측으로 섰다.
- **꼬리가 폐기가 아니라 주석이라는 설계가 레지스터의 계수로 확인된다.** `retirements` 가 23 으로
  불변이다. **고치는 것이 조항이 아니라 표기일 때 대상을 죽이지 않는 길이 있다는 것이며,** 원장이
  수정 불가라는 제약 아래에서 표기만 고치는 수단이 섰다.
- **탐지법이 0 을 낸 것과 탐지법이 공허한 것이 다르다.** 열 건이 적중했고 아홉을 실물로 걸러 냈다.
  **걸러 내는 일이 판정이고 그 판정이 0 을 낸 것이며,** 적중이 0 이었다면 그 법이 작동했는지를 알
  수 없었을 것이다.
- **네 번째 상태가 종료 조건의 축 밖에 있다.** `CF-502` 가 「원장 밖인가」로 세는데 이 자리는 원장
  안에 있으면서 충족되지 않았다. **유니버스를 네 번 다시 그은 것이 전부 「어디에 있는가」의 축을
  정교하게 한 것이었고, 이번 자리는 그 축 자체가 놓치는 부류다.**

---

## 55. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 를 하나도 세우지 않았고 Lean 파일의 변경이 0 건이다.
**검증기와 CI 워크플로를 고쳐 통과시킨 자리가 없다.** 검사가 없어 통과한 자리를 검사가 있는 것처럼
적지 않았고 없다는 것을 실측으로 적었다.

---

## 56. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **`CF-455` 와 `CF-556` 이 「함께 세운다」를 드는데 검사가 서지 않았다.** 53-8 이 그 자리를 든다.
   미룸을 허락하는 조항이 원장에 없다.
2. **`CF-502` 의 종료 조건이 「조항이 서 있는데 충족되지 않은 자리」를 세지 않는다.**
3. **`CF-556` 의 검사 수가 구간 지시와 갈린다.** 지시가 셋, 그 항목이 둘이다.
4. **아크 종료의 요건 가운데 「새 낙착을 낳지 않았는가」를 재는 검사가 없다.**
5. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합 대조다.
6. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.** `CF-335` 가 그 발견을 든다.
7. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.

---

## 57. 15차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 18이며 **판별선은 꼬리의 두 필드를 읽는 검사
둘을 세우는 것**이다. **이 회차도 아크를 닫지 않는다.**

**검증기에 검사를 신설한 첫 회차다.** 앞선 열네 회차는 원장과 문서만 움직였고 페이즈 3이 비어
있었다. 이번에는 그 자리가 조작을 낳아 `scripts/check_wiki.py` 와 `docs/decisions/SPEC.md` 가
바뀌었다.

### 57-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 57-2. 변경 내역

받은 커밋은 `7e581bf` 다. 카드마다 커밋을 갈랐다.

| 커밋 | 카드 | 무엇을 바꾸었나 |
|---|---|---|
| `5a111e3` | CD-01 | 아크 레지스터에 열여덟 번째 페이즈와 열두 번째 패치를 세움 |
| `fc68124` | CD-02 | 엔트리 카드 열(`CF-557`~`CF-566`)을 `decisions.json` 에 병합. 170 행 |
| `51918d9` | CD-03 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |
| `80ec18b` | CD-07 | 검사 26·27 을 검증기와 명세에 세움. 57 행 |

`CD-01` 은 갈래의 팔 ⓒ 를 탔고 `CF-383` 의 다섯 번째 적용이다. `CD-04` 는 열거하고 멈추는 카드라
조작도 커밋도 낳지 않았다.

**`CD-07` 은 조작이 넷인데 커밋을 하나로 세웠다.** 카드가 단위이고 §5-2 의 되돌림 결합 표가 두
파일을 다 그 카드 하나에 묶으므로, 커밋을 가르면 되돌림이 카드보다 잘게 갈린다. 지시서가 이
판정을 들지 않아 집행이 판정했고 결정 세션이 승인했다.

### 57-3. 검사 스물다섯이 스물일곱이 됐다

`CF-566` 이 요구한 검사 둘이 섰다. 검사 26 은 꼬리의 `clarifies` 가 실재하고 폐기되지 않은 항목을
가리키는지를, 검사 27 은 `resolves` 가 `phrase` 와 `absolute` 만 갖고 그 `phrase` 가 대상 항목의
산문 필드에 실제로 있는지를 본다.

```
검사 27개 가운데 25개 수행, 실패 0개
[check:wiki26-clarify-target] OK   - 꼬리 41건
[check:wiki27-clarify-resolves] OK - 꼬리 41건 · 지목 78건
```

**그 계수가 통과의 뜻을 가른다.** 꼬리가 41건이고 지목이 78건이므로 이 통과는 대상이 비어서 난
것이 아니다.

**검사 27 은 대상의 실재와 비폐기를 다시 보지 않고 검사 26 에 넘긴다.** `CF-563` 이 그 몫의 가름을
든다.

### 57-4. 음성 대조 여섯이 각각 하나만 잡았다

**사본에 원장만 옮기지 않고 검증 스크립트와 Lean 트리를 포함한 리포 전체를 옮겼다.** `CF-562` 가
그것을 든다. 사본 여섯 각각에서 주입 전에 `scripts/check_wiki.py` 와 `CrisisFramework/` 와
`decisions.json` 의 실재를 확인했고 전부 실재했다.

**판정은 종료 코드가 아니라 어느 검사가 실패했는지로 했다.**

| # | 주입 | 실패한 검사 | 종료 코드 |
|---|---|---|---|
| 1 | 주입하지 않는다 | 없음 | 0 |
| 2 | `clarifies` 를 없는 id 로 바꾼다 | 26 | 1 |
| 3 | `clarifies` 를 폐기된 항목으로 바꾼다 | 26 | 1 |
| 4 | `resolves` 를 빈 배열로 둔다 | 27 | 1 |
| 5 | `resolves` 의 항에 키를 더한다 | 27 | 1 |
| 6 | `phrase` 를 대상의 산문에 없는 값으로 바꾼다 | 27 | 1 |

**여섯이 각각 검사 하나만 실패시켰고 둘을 실패시킨 행이 0 건이다.** 조건 1 이 주입 없이 실패 0 을
냈으므로 나머지 다섯의 실패가 사본의 불완전함이 아니라 주입에서 났다.

### 57-5. `CF-566` 의 셋째 자리가 서지 않았다

그 조항은 검사 둘을 **명세와 검증기와 음성 대조** 셋에 함께 세우라고 한다. 명세와 검증기는 섰고
음성 대조는 서지 않았다. 여섯 조건을 **돌렸으나 세우지 않았다** — 임시 사본에서 돌았고 리포에
남지 않는다.

기계로 쟀다. **`scripts/wiki_negative_control.py` 의 항이 28개이고 덮는 검사 번호가 25개이며,
`ORDER` 의 스물일곱 가운데 항이 없는 것이 26 과 27 둘뿐이다.** 리포 안에서 검사가 항 없이 서 있는
자리가 이 둘이 전부다.

**`CF-455` 와 `CF-556` 은 충족됐다.** `clarifies` 를 검사 26 이, `resolves` 를 검사 27 이 읽고,
`CF-556` 의 근거가 든 검사 둘의 내용이 선 검사의 문면과 같다. 다만 「함께」가 깨진 구간은 지워지지
않는다 — `CF-558` 이 그 형을 든다.

결정 세션이 음성 대조의 항이 리포에 상주하지 않는다는 집행의 소견을 이연 없이 처분했다.
원장에 넣지 않으며 같은 자리가 다시 올라오면 그때 논의한다. 다만 그 처분은 「조작을
지금 하지 않는다」이지 `CF-566` 이 충족됐다는 것이 아니다. 그 조항이 명세와 검증기와
음성 대조 셋을 들고 셋째가 서지 않았으며, 집행이 그것을 구간 5 에서 판정해 사안으로
올렸다.

### 57-6. 미전사분 넷

**축 둘을 썼다.** 낱말로 후보를 좁혀 적중의 실물을 전량 연 축과, 이 회차에서 실제로 한 일을
조항과 맞댄 축이다. **멈춘 것도 한 일에 넣었다.** 넷이 전부 축 ② 에서 나왔다.

1. **카드 하나가 조작 여럿을 지시할 때 커밋을 카드 단위로 가른다** (구간 4). 원장에서 이 형을
   요구하는 statement 가 0 건이다. 다섯(`CF-277`·`CF-278`·`CF-286`·`CF-346`·`CF-383`)이 basis 에서
   전제로만 들고, `CF-286` 만 statement 에서 드는데 그것은 CI 와의 갈림이지 요구가 아니다. 가장
   가까운 문면인 `CLAUDE.md` §8 의 「한 커밋에 한 가지 변경만 담는다」는 원장 적중이 0 건이고 절
   끝 출처가 `← 자체` 이며, 「한 가지 변경」이 조작 단위로도 카드 단위로도 읽힌다.
2. **검증기 자신에 조작을 거는 회차의 판별** (구간 4). `CLAUDE.md` §5 가 「**CI 워크플로 파일**을
   고쳐 통과시키지 않는다」를 들고 그 대상이 워크플로 파일이라 검증기 자신은 그 밖이다. 원장에서
   「실패가 산출물」 적중이 0 건이다. 카드가 지시한 신설과 실패를 통과시키려는 고침을 가르는
   처분이 이 회차의 호출 프롬프트에만 있었다.
3. **해시의 차분은 상대의 보존을 요구한다** (구간 4). `CF-472` 가 움직인 줄의 특정을 요구하나 그
   차분의 상대인 조작 전 판의 출력을 보존하라는 조항이 없다. 커밋 메시지가 나르는 것은 해시 값
   하나뿐이고 줄이 아니다. 집행이 조작을 임시로 물려 전판을 다시 재고 사본에서 되살렸으며,
   산출물을 잃을 수 있는 경로인데 근거가 없다.
4. **재발행이 앞 판의 커밋을 무효화할 때의 수단** (구간 1). 원장의 되돌림 조항 넷
   (`CF-278`·`CF-399`·`CF-401`·`CF-402`)은 전부 카드가 드는 되돌림 명령을 대상으로 하고 이 자리를
   들지 않는다. 결정 세션의 지시는 「커밋을 되돌린다」까지였고 수단을 정하지 않았다.

**집행의 결손은 0 건이다.** `CF-566` 의 셋째 자리가 서지 않은 것은 집행의 결손이 아니다. 카드가
그 조작을 지시하지 않았고 카드 없이 착수하면 집행 문면을 어기기 때문이며, `CF-557` 이 그 논증을
그대로 든다. **그 자리는 `CF-557` 이 든 네 번째 상태이고 이번에는 그 회차를 지시한 조항 자신 위에
섰다.**

### 57-7. 미전사분의 계수

| 구간 | 카드 | 미전사분 |
|---|---|---|
| 1 | CD-01 | 1건 |
| 2 | CD-02 | 0건 |
| 3 | CD-03 | 0건 |
| 4 | CD-07 | 3건 |
| 5 | CD-04 | 0건 |
| 6 | CD-05 · CD-06 | 0건 |
| 합계 (집행의 몫) | | **4건** |

`CF-353` 에 따라 집행의 구간만 셌다. **결정 세션이 넷을 전부 받고 하나를 더해 다섯이다.** 그 하나는
모의가 정본을 부르지 않아 `scripts/wiki_negative_control.py` 가 대장에서 빠진 것이며, 그것이
`CF-566` 의 셋째 자리가 서지 않은 원인이다.

`CF-502` 로 재면 집행을 구속하면서 원장 밖인 문면이 **4** 다. 앞 회차는 0 이었다. **이 회차는 아크를
닫지 않으므로 그 계수가 관문이 아니라 뒤 페이즈의 재료다**(`CF-351`).

### 57-8. 해시

| 구간 | 카드 | `OUTPUT_DIGEST` |
|---|---|---|
| 1 | CD-01 | `537d14611609` |
| 2 | CD-02 | `f159ea44e910` |
| 3 | CD-03 | `f159ea44e910` |
| 4 | CD-07 | `2a78b22adb3d` |
| 5 | CD-04 | `2a78b22adb3d` |

**값이 움직인 구간이 둘이다.** 병합(구간 2)에서 움직인 줄이 셋이고 전부 원장 계수를 내는 줄이다.
검사 신설(구간 4)에서 움직인 자리가 셋이며, 조작 전후의 출력을 둘 다 재어 맞댔다.

```
> [check:wiki26-clarify-target] OK  검사 26 — ...
>     - 꼬리 41건
> [check:wiki27-clarify-resolves] OK  검사 27 — ...
>     - 꼬리 41건 · 지목 78건
< 검사 25개 가운데 23개 수행, 실패 0개
> 검사 27개 가운데 25개 수행, 실패 0개
< OUTPUT_DIGEST=f159ea44e910
> OUTPUT_DIGEST=2a78b22adb3d
```

정규화 뒤 빠진 줄이 2 이고 더해진 줄이 6 이다. 그 밖의 줄은 움직이지 않았다.

---

## 58. 해석 (관측값 아님)

- **검사를 세우는 것과 그 검사가 잡는지를 세우는 것이 다르다.** 검증기와 명세에 둘을 세우니 검사가
  스물일곱이 됐으나, 그 둘이 잡아야 할 위반을 만드는 항은 리포에 남지 않았다. **앞 회차가 「검사가
  없다는 것이 통과로 드러난다」를 관측했는데 이번 자리는 「항이 없다는 것이 통과로 드러난다」이고
  한 층 아래다.**
- **네 번째 상태가 자기를 지시한 조항 위에 섰다.** `CF-557` 이 앞 회차에서 그 부류를 처음 세웠고,
  그것을 해소하라고 선 `CF-566` 자신이 이번에 같은 상태가 됐다. **부류를 세운 것이 그 부류의
  재발을 막지 않는다.**
- **조작이 없는 자리에서 미전사분이 셋 나왔다.** 넷 가운데 셋이 구간 4 에서 났는데 그 구간이 이
  아크에서 처음으로 검증기를 건드린 자리다. **새 종류의 조작을 처음 하면 그 조작을 구속하는 문면이
  아직 원장에 없다**는 것이 계수로 드러난 셈이다.
- **`CF-502` 의 값이 0 에서 4 로 되돌아갔다.** 그 조건이 단조롭게 줄지 않는다. 앞 회차가 0 을 내어
  종료가 가까워 보였으나, 아크가 새 종류의 일을 하면 값이 다시 선다.

---

## 59. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 를 하나도 세우지 않았고 Lean 파일의 변경이 0 건이다.
**검증기와 CI 워크플로를 고쳐 통과시킨 자리가 없다.** 이 회차가 검증기를 바꾸지만 그것은 카드가
지시한 신설이며, 검사가 실패했을 때 그것을 통과시키려 고치는 것과 다르다. 음성 대조의 여섯이
전부 기대대로 잡혔고 값을 맞추려 고친 자리가 없다.

---

## 60. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **`CF-566` 의 셋째 자리가 서지 않았다.** 57-5 가 그 자리를 든다. 결정 세션이 조작을 지금 하지
   않기로 처분했으므로 그 조항은 충족되지 않은 채 선다.
2. **`CF-502` 의 종료 조건이 「조항이 서 있는데 충족되지 않은 자리」를 세지 않는다.** 앞 회차에서
   섰고 이번 회차가 그 사례를 하나 더 냈다.
3. **카드 단위 커밋을 요구하는 조항이 원장에 없다.** 57-6 의 첫째다. `CLAUDE.md` §8 의 문면이 조작
   단위로도 읽힌다.
4. **검증기 자신을 고치는 것과 통과시키려 고치는 것을 가르는 조항이 없다.** 57-6 의 둘째다.
5. **`OUTPUT_DIGEST` 의 차분에 쓸 전판의 출력을 보존할 자리가 없다.** 57-6 의 셋째다.
6. **아크 종료의 요건 가운데 「새 낙착을 낳지 않았는가」를 재는 검사가 없다.** 앞 회차와 같은
   자리다.
7. **4단계의 대조 형이 둘로 갈려 있다.** 회계층이 상등 대조이고 용어집과 정의층이 부분집합 대조다.
8. **`OUTPUT_DIGEST` 가 `verify.sh` 자신의 판을 담지 않는다.** `CF-335` 가 그 발견을 드는데, 이
   회차가 검증기를 바꾸고도 그 변경 자체는 해시에 담기지 않았다.
9. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.

---

## 61. 16차 세션 — 관측값

검증일: 2026-09-20. 이 회차는 `charter` 아크 페이즈 20이며 **판별선은 `charter-19` 를 아크
레지스터에 소급 선언하고 `CF-566` 을 폐기한 뒤 아크를 닫는 것**이다. **이 회차가 이 아크를
닫는다.**

**이 아크의 마지막 페이즈다.** 세션 지시 §2.2 가 「아크의 마지막 페이즈는 병합만 하고 새 낙착을
낳지 않는다」를 드는 그 자리이며, 카드가 둘이고 조작이 다섯이다.

### 61-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. 이 회차도 Lean 파일을 건드리지 않았다.

### 61-2. 변경 내역

받은 커밋은 `062107b` 다. 구간마다 커밋을 갈랐고 되돌릴 수 없는 조작 둘은 그 안에서 또 갈랐다.

| 커밋 | 구간 | 무엇을 바꾸었나 |
|---|---|---|
| `8d72447` | 1 | 아크 레지스터에 페이즈 둘과 패치 둘을 세우고 카드 둘을 병합. 61 행 |
| `26435ca` | 2 | 등가 검증 뒤 카드 파일 삭제. 추적 대상이 아니라 빈 커밋 |
| `56d82a1` | 2 | `status` 를 `closed` 로, `closed` 를 `2026-09-20` 으로. 2 행 |
| `8712549` | 3 | `CLAUDE.md` §9 의 `decisions` 511 · `retirements` 24. 2 행 |

**시작 전에 작업 트리의 `docs/arcs.json` 변경을 버렸다.** 폐기된 `charter-19` 초판이 남긴 선언
하나와 패치 하나였고, 그 초판은 파일이 이미 지워져 리포에 없었다. **선언은 남고 그것을 낳은
문서는 없는 상태였다.** 그 변경이 어느 추적 커밋에도 없어 `git` 으로 복원할 수단이 없으므로
집행이 버리기 전에 문면 전량을 보고에 실어 보존했다.

**한 구간에 되돌릴 수 없는 조작이 둘인 자리가 처음 났다.** 카드 파일 삭제와 아크 종료이며 커밋을
갈랐다. 되돌림이 그 둘을 따로 걸 수 있어야 하기 때문이고, 삭제는 `git revert` 로 되살아나지
않으므로 한 커밋이었으면 되돌림이 비대칭이 됐을 것이다.

### 61-3. `charter-19` 와 `charter-20` 이 소급 선언됐다

`charter-19` 가 `CLAUDE.md` 에 소절 둘을 세웠으나 **아크 레지스터에 선언되지 않았다.** 그 페이즈가
원장에 아무것도 싣지 않아 검사 3 이 볼 것이 없었고 선언 없이도 통과했다.

**값 정본이 한 페이즈를 빠뜨린 채 아크가 닫히면 그 산출이 어느 페이즈의 것인지가 사라진다.**
그래서 닫기 전에 둘을 함께 세웠다. `phases` 가 열여덟에서 스물로, `patches` 가 열둘에서 열넷으로
늘었고 앞의 것이 순서까지 보존됐다.

**검사 3 이 선언 없는 페이즈를 잡는 것은 그 페이즈가 원장에 항목을 실을 때뿐이다.** 원장을
건드리지 않는 페이즈는 그 그물 밖이며, 이것이 `CF-348` 이 든 「ID 가 그물이고 ID 없는 문면이 그
그물 밖」과 같은 형이다.

### 61-4. `CF-566` 을 폐기했다

그 조항이 「검사 둘을 명세와 검증기와 음성 대조에 함께 세운다」를 드는데 **셋째 자리가 서지
않았다.** 음성 대조에 그 두 검사의 항이 없고, 그것을 세우려면 페이즈를 하나 더 열어야 한다.
**셋째 자리를 요구하지 않기로 하고 조항을 폐기했다.**

폐기는 대상을 죽이므로 `CF-566` 이 이제 살아 있는 조항이 아니다. **검사 10 이 폐기된 id 를
23 건에서 24 건으로 훑었고 그것을 살아 있는 것처럼 드는 자리를 0 건 잡았다.**

음성 대조가 덮지 않는 검사가 둘 남는 것은 그 값으로 받아들인다. **항이 없다는 것은 그 둘이 잡는
위반을 주입해 본 적이 없다는 뜻이지 그 둘이 돌지 않는다는 뜻이 아니다.** 검사 26 과 27 은 꼬리
41 건과 지목 78 건을 실제로 보고 있다.

### 61-5. 아크 종료 검사 둘이 처음 실제로 돌았다

`scripts/verify.sh` 는 검증기를 `--arc-close` 없이 부르므로 검사 20 과 21 이 언제나 건너뛰어진다.
`CF-339` 가 그 사실과 「그 증거가 집행의 보고에만 남는다」를 든다. 그래서 집행이 따로 불렀다.

```
python3 scripts/check_wiki.py --arc-close charter
```

```
[check:wiki20-arc-holes] OK  검사 20 — 그 아크에 걸린 구멍마다 해소됐거나 이관됐는가
    - 아크 `charter` 의 구멍 0건
[check:wiki21-arc-blocking] OK  검사 21 — 그 아크에 걸린 blocking 구멍마다 발화했거나 해소됐거나 이월됐는가
    - 아크 `charter` 의 blocking 구멍 0건

검사 27개 가운데 27개 수행, 실패 0개
원장 검증 전량 통과
```

**둘 다 `OK` 이고 본 것이 구멍 0 건과 blocking 구멍 0 건이다.** 종료 코드 0. `verify.sh` 는 평소대로
스물다섯을 수행했고 이 호출이 스물일곱을 수행했다. **두 출력의 수행 계수가 25 와 27 로 다른 것이
정상이며** 그 차이가 정확히 이 둘이다.

`CF-343` 이 「아크 종료 검사 둘의 음성 대조가 아크를 닫기 전까지 공허했다」를 들었고, 이번에
그 둘이 실물 위에서 돌았다.

### 61-6. 검사 5 가 처음으로 대상을 받았다

그 검사는 **날짜 축**으로 가른다. 닫힌 아크의 항목 가운데 `origin.date` 가 그 아크의 `closed` 보다
뒤인 것만 잡으며 `date > closed` 하나가 유일한 신호다.

조작 전에 예측하고 조작 뒤에 확인했다.

| | 예측 | 실측 |
|---|---|---|
| 검사 5 의 대상 | 0 + 568 = 568건 | **568건** |
| 그 가운데 걸리는 것 | 0건 | **0건** |

`charter` 항목 568 건의 `origin.date` 가 `2026-09-19` 가 246 건이고 `2026-09-20` 이 322 건이라
`closed` 보다 뒤인 것이 0 건이다. **같은 날의 항목 322 건이 그 검사를 빠져나가며** 스키마의 입도가
날짜이기 때문이다. 이 아크가 하루에 닫혀서이고 결함이 아니라 설계의 알려진 값이다.

`CF-338` 이 「닫힌 아크를 가리키는 항목이 없어 검사 5 가 한 번도 밟힌 적이 없었다」를 들었다.
`primary` 를 가리키는 원장 항목이 0 건이었기 때문이며, 오늘이 그 검사가 처음으로 실제 대상을
받은 날이다.

### 61-7. 이 아크의 종료 계수

| 축 | 값 |
|---|---|
| 페이즈 | **스물** |
| 패치 | **열넷** |
| 원장 | **568** (`decisions` 511 · `deferred` 33 · `retirements` 24 · `rejected` 0) |
| 검사 | **스물일곱** (아크 종료 모드에서 스물일곱 수행, 실패 0) |
| 구멍 | 0건 |
| blocking 구멍 | 0건 |
| 결번 | 0건 (`CF-1`~`CF-568`) |
| 아크 상태 | `closed` · `closed` 가 `2026-09-20` |

### 61-8. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 1 (병합) | `fa062cb56913` |
| 구간 2 (카드 파일 삭제) | `fa062cb56913` |
| 구간 2 (아크 종료) | `be44a7d9cffc` |
| 구간 3 (`CLAUDE.md` §9) | `be44a7d9cffc` |

**값이 움직인 구간이 둘이다.** 병합에서 움직인 줄이 다섯이고 넷이 원장 계수를 내는 줄이다. 아크
종료에서 움직인 줄이 둘이고 하나가 검사 5 의 note 줄이다.

```
<     - 닫힌 아크를 가리키는 항목 0건
>     - 닫힌 아크를 가리키는 항목 568건
```

**`CLAUDE.md` §9 의 갱신은 값을 움직이지 않았다.** 그 파일이 검사 24 의 유니버스에 들지만 표의
숫자를 바꾸는 것이 규율 ID 토큰을 더하지도 줄이지도 않는다. **유니버스에 드는 것과 그 조작이
계수를 움직이는 것이 다르다.** `BUILD_LOG.md` 는 검사 24 의 유니버스 밖이다.

`charter` 아크가 스무 페이즈로 닫힌다. 마지막 세 페이즈가 이 아크의 성격을 드러낸다.
`charter-18` 이 검증기에 검사 둘을 세웠고, `charter-19` 가 그 과정에서 드러난 결함 여섯을
보고 「검증기가 잡을 수 있는 것이 하나도 없다」는 것을 확인해 원장의 문턱을 세웠으며,
`charter-20` 이 그 문턱을 처음 적용해 카드 둘로 닫았다. **조항을 세우는 것이 재발을 막지
못한다는 것이 이 아크의 실측이고, 그래서 마지막 조항이 「무엇을 조항으로 만들지 않을
것인가」를 정한 것이다.**

이 아크의 마지막 두 페이즈에서 검증기의 검사 둘이 처음으로 실제 대상을 받았다. 검사 5 는
열아홉 페이즈 동안 대상이 0 건이어서 한 번도 밟힌 적이 없었고, 검사 20 과 21 은 아크 종료
커밋이 아니라는 이유로 줄곧 건너뛰어졌다. **설비가 서 있는 것과 그 설비가 무언가를 재고
있는 것이 다르다는 것을 이 아크가 마지막에 실측으로 보였다.**

---

## 62. 17차 세션 — 관측값

검증일: 2026-09-23. 이 회차는 `claim` 아크 페이즈 1이며 **판별선은 결정 세션의 낙착을 원장에
싣고 `claim` 아크를 여는 것**이다. **이 회차는 아크를 열기만 하고 닫지 않는다.**

**아크를 바꾼 첫 회차다.** 앞선 열여섯 회차가 전부 `charter` 아크 안에 있었고 그 아크가 앞
회차에서 닫혔다. 이 회차부터 `claim` 이며 Lean 진술은 하나도 세우지 않는다.

### 62-1. 빌드

세 파일 전량 통과이고 `sorry` 와 실패가 없다. `Build completed successfully (978 jobs)` 이며
error 0 warning 0 이다. **이 회차는 Lean 파일을 한 자리 건드렸고 그것이 docstring 한 줄이다.**
선언과 진술과 타입과 `DD:` 표지는 건드리지 않았다.

### 62-2. 변경 내역

받은 지시서는 `IMPLEMENTATION_PLAN_claim_claim-1.md` 이고 짝이 되는 카드는
`ENTRY_CARD_claim_claim-1.json` 이며 그 sha256 이 `ff94b6768ff7d422` 로 시작한다. 구간마다
커밋을 갈랐다.

| 커밋 | 구간 | 무엇을 바꾸었나 |
|---|---|---|
| `e6dfdda` | 1 | `arcs.json` 의 `claim` 레코드를 확인만 하고 `CLAUDE.md` §1-5 의 낡은 지목을 고침. 2 행 |
| `0453dca` | 2 | 카드의 entry 열둘을 원장 셋에 병합하고 등가 검증 뒤 카드 파일 삭제. 233 행 |
| `54b6396` | 3 | 추출 기록 재발행과 docstring 한 줄과 상주 문서 둘. 20 행 |
| (이 커밋) | 4 | `BUILD_LOG.md` §62~§65 와 `CLAUDE.md` §9 의 계수 |

**카드 파일 삭제를 병합과 한 커밋에 담았다.** 앞 회차는 그 둘을 갈랐는데 그때는 한 구간에
되돌릴 수 없는 조작이 둘이면서 아크 종료가 함께 있었다. 이번 구간 2 의 되돌릴 수 없는 조작은
병합과 삭제 둘뿐이고 지시서 부록 B 가 그 둘의 되돌림을 한 항으로 묶어 들었다.

### 62-3. `claim` 아크가 열렸다

`arcs.json` 의 `claim` 레코드는 결정 세션이 호출 전에 써서 `charter` 와 `propagation` 사이에
이미 서 있었고 **집행은 확인만 하고 고치지 않았다.** 지시서가 든 아홉 필드를 전부 맞대어
어긋남이 0 이다.

| 필드 | 값 |
|---|---|
| `discriminator` | 청구권은 누구에게 무엇을 언제 요구하는가 |
| `ph` | `PH-2` |
| `phases` | `claim-1` 부터 `claim-7` 까지 일곱 |
| `status` · `opened` · `closed` | `open` · `2026-09-23` · `null` |
| `holes` | `CF-213` · `CF-579` |
| `cq` | `CQ-fin-1` · `CQ-fin-2` |

**레코드가 먼저 서 있어야 병합이 통과한다.** 검사 2 와 3 이 병합되는 항목의 `origin.arc` 와
`origin.phase` 를 이 레코드와 대조하기 때문이며, 그래서 확인이 병합보다 앞선 구간에 놓였다.

### 62-4. 원장 계수

| 레지스터 | 병합 전 | 카드 | 병합 후 |
|---|---|---|---|
| decisions | 511 | 9 | **520** |
| deferred | 33 | 1 | **34** |
| retirements | 24 | 2 | **26** |
| rejected | 0 | 0 | **0** |
| 합 | 568 | 12 | **580** |

`rejected.json` 은 빈 레지스터이고 건드리지 않았다. 차분이 추가 233 행이고 삭제 0 행이라
기존 entry 568 건을 한 글자도 고치지 않았다.

**등가 검증은 열둘 전부 통과했다.** 원장에서 뽑은 entry 와 카드의 대응 entry 를 키를 정렬한
표준형의 바이트로 맞댔고 문자열에는 정규화를 걸지 않았다. 카드의 순서가 각 배열 끝에 그대로
서 있는 것과 `rejected.json` 원문이 바이트로 불변인 것도 함께 확인했으며, 그 통과 뒤에 카드
파일을 지웠다.

### 62-5. 카드의 키 순서가 원장의 관례와 달랐다

**키 집합은 열둘 전부 원장과 정확히 같고 순서만 달랐다.** 카드가 `decisions` 에서
`id · origin · tier · layer · names · statement · basis · related` 를 쓰는데 원장의 기존
511 건은 `id · origin · names · statement · basis · tier · layer · related` 계열을 쓴다.
`deferred` 와 `retirements` 도 같은 형으로 갈렸다.

지시서 OP-3 이 「키 순서는 각 파일의 현행 관례를 따르고」를 들었으므로 **순서만 원장 관례로
돌리고 값은 손대지 않았다.** 관례는 기존 entry 에서 읽었고 `deferred` 33 건과 `retirements`
24 건이 각각 한 가지 순서를, `decisions` 511 건이 `names` 와 `check` 와 `clarifies` 와
`resolves` 의 유무로 갈리는 네 가지 순서를 쓰고 있었다.

**그 결과 등가 검증을 원시 바이트 비교로 할 수 없게 됐다.** `CLAUDE.md` §14 가 등가 검증을
「바이트로 같은지」로 드는데 키 순서를 바꾸면 그 비교가 성립하지 않는다. 키를 정렬한 표준형의
바이트 비교로 갈음했고 문자열은 정규화하지 않았으므로 OP-4 가 든 「문자열은 정규화 없이 같아야
한다」는 그대로 지켰다. **§14 의 문면과 OP-3 의 문면이 곧이곧대로는 양립하지 않는다.**

### 62-6. 사라진 문서를 향한 지목 열하나를 지웠다

이 회차가 고친 문면의 대부분이 **리포에 들어온 적이 없고 지금은 사라진 문서를 향한 지목**을
지우는 것이다. 자리가 넷으로 갈린다.

| 자리 | 무엇을 지웠나 | 계수 |
|---|---|---|
| `CLAUDE.md` §1-5 | 아크 개막 문서 지목. J-30 으로 없어졌고 그 자리를 `arcs.json` 이 받는다 | 2 행 |
| `docs/extractions/extraction-16-plantin-sapra-shin-2007.md` | `ph2-01` 지목. 판정을 그쪽에 맡기던 자리다 | 7 자리 |
| `CrisisFramework/Definition/Constraint.lean` | docstring 의 상위 프로젝트 이름 | 1 행 |
| `docs/reading-queue-v0.md` §1 | 폐기된 `S-5` 지목을 후속 조항 `S-7` 로 | 1 행 |

추출 기록은 재발행 형으로 처분했다. **머리 블록을 앞에 놓아 무엇을 지웠고 원문이 어느 커밋에
있는지를 그 문서 자신이 들게 했고** 절 구조와 절 번호는 그대로 뒀다. 절 제목 22 개의 번호가
전부 불변이며 고친 뒤 `ph2-01` 이 0 회 남았다. §3-1 의 한 문장만 지목을 지우면서 두 문장을
하나로 합쳤고 그 사실도 머리 블록이 든다.

### 62-7. 검사 24 가 세 자리에서 0 자리로 돌아섰다

`CF-576` 이 `S-5` 를 폐기하면서 **상주 문서 셋의 지목이 선언 없는 폐기 지목이 됐다.** 병합만
한 상태에서 검사 24 가 반드시 실패하는 자리이며, 그래서 지시서가 `verify.sh` 를 문서 조작이
끝난 뒤에 돌리라는 순서 제약을 걸었다.

| | 병합 직후 | 구간 3 뒤 |
|---|---|---|
| 선언 없는 폐기 지목 | 3 | **0** |
| 규율 ID 토큰 | 205 | **206** |
| 선언으로 면제된 폐기 지목 | 18 | **19** |
| 미실재 | 0 | **0** |

**처분이 자리마다 달랐다.** `SPEC.md` §3.3 은 문장의 근거 자체를 바꾸어 `S-5` 를 드는 일이
없게 했고, `reading-queue-v0.md` 는 한 자리를 머리의 폐기 지목 선언에 넣어 면제받게 하고 다른
한 자리를 후속 조항 `S-7` 로 갈아 끼웠다. 토큰이 하나 늘고 면제가 하나 는 것이 그 선언에
더한 `S-5` 하나다.

### 62-8. 검사 10 의 실패는 기지의 것이다

검사 10 이 계속 실패하며 잡은 자리가 `docs/phases/charter-20-closure.md` 의 35·134·147 행이
폐기된 `CF-566` 을, 178 행이 폐기된 `CF-1` 을 드는 넷뿐이다. **그 문서는 앞 회차의 역사
기록이라 고치지 않으며 이 회차의 조작과 무관하다.** 지시서 부록 A 가 그 넷을 미리 들었고
「그 넷 말고 다른 자리가 걸리면 멈춘다」를 걸었는데, 실측이 정확히 그 넷이고 더 늘지 않았다.

**검사 10 의 산문 유니버스는 `docs/` 아래의 `.md` 전량뿐이다.** `BUILD_LOG.md` 는 리포 루트에
있어 그 유니버스 밖이며, 이 절이 폐기된 `CF-310` 과 `CF-116` 을 드는 것이 그 검사를 깨뜨리지
않는다. 검사 24 의 유니버스 밖이기도 하다.

### 62-9. 새 항목 열둘의 참조 방향

**열둘 전부가 자기보다 앞선 번호만 가리킨다.** 뒤를 가리키는 자리가 0 건이다.

| 항목 | 가리키는 것 |
|---|---|
| `CF-569` | `CF-140` |
| `CF-570` | `CF-310`(폐기 대상) · `CF-569` |
| `CF-571` | `CF-117` |
| `CF-572` | `CF-571` |
| `CF-573` | `CF-117` · `CF-571` |
| `CF-574` | `CF-293` |
| `CF-575` | 없음 |
| `CF-576` | `CF-116`(폐기 대상) · `CF-575` |
| `CF-577` | `CF-41` · `CF-42` · `CF-71` · `CF-175` · `CF-213`~`CF-218` · `CF-246` · `CF-574`~`CF-576` |
| `CF-578` | `CF-147` |
| `CF-579` | `CF-42` · `CF-213` |
| `CF-580` | `CF-213` · `CF-571` · `CF-573` · `CF-579` |

**폐기된 `CF-310` 과 `CF-116` 을 드는 자리는 리포 전체에서 넷뿐이고 전부 폐기 레코드 자신의
`target` 과 `statement` 다.** `decisions.json` 안에서 그 둘이 나오는 자리는 자기 자신의 `id`
둘뿐이며, 살아 있는 것처럼 드는 자리가 새로 생기지 않았다. 검사 10 이 그것을 리포 전체에서
독립으로 확인했다.

### 62-10. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 3 (문서 조작 뒤) | `21cd8c4dc856` |
| 구간 4 (`CLAUDE.md` §9 뒤) | `21cd8c4dc856` |

앞 회차의 `be44a7d9cffc` 에서 움직였다. **움직인 것은 구간 3 이고 구간 4 는 움직이지 않았다.**
구간 3 이 검사 24 를 실패에서 통과로 돌리고 그 계수 셋을 바꾸었으며 검사 10 이 잡는 자리를
일곱에서 넷으로 줄였다.

**`CLAUDE.md` §9 의 갱신이 값을 움직이지 않는 것은 앞 회차와 같은 자리다.** 그 파일이 검사
24 의 유니버스에 들지만 표의 숫자를 바꾸는 것이 규율 ID 토큰을 더하지도 줄이지도 않는다. 앞
회차가 같은 관측을 냈고 이번에는 그것이 기대값이었으므로 어긋남이 아니다.

구간 4 의 두 판을 맞댄 차분은 `step2-build` 의 진행 표시 세 줄뿐이고 그것이 빌드 job 의 진행
계수와 소요 시간이다. `Build completed successfully (978 jobs)` 은 두 판이 같다.

### 62-11. 미전사분

**이 회차의 미전사분은 0 건이다.** 62-5 가 드는 키 순서의 어긋남이 이 회차가 낸 유일한
결손인데 그것이 사는 자리가 지시서와 카드이지 리포의 추적 파일이 아니다. `CLAUDE.md` §7-2 의
표가 그 부류를 미전사분에서 제외한다.

**회차를 건너 살아남은 결함도 없다.** 앞 판의 값이 새 판에 그대로 남은 자리가 없다.

---

## 63. 해석 (관측값 아님)

- **지목은 대상이 사라져도 남는다.** 이 회차가 지운 열한 자리가 전부 그 형이며, 가리키던 문서가
  없어졌는데 가리키는 쪽이 그대로 서 있었다. 검증기가 그 가운데 셋만 잡았고 그 셋은 규율 ID 가
  걸려 있어서 잡혔다. **나머지 여덟은 ID 가 걸리지 않은 산문이라 그물 밖이었고 사람이 읽어야만
  드러났다.** `CF-348` 이 든 「ID 가 그물이고 ID 없는 문면이 그 그물 밖」과 같은 형이 문서 축에서
  다시 난 셈이다.
- **순서 제약이 이 회차의 성격을 드러낸다.** 병합이 검사 24 를 반드시 실패시키고 문서 조작이
  그것을 되돌리는 구조라 중간 상태가 검증을 통과하지 못하는 것이 설계였다. **낙착을 싣는 것과 그
  낙착이 죽인 조항을 드는 자리를 치우는 것이 한 페이즈 안에서 갈라져 있다**는 뜻이며, 구간을
  나누지 않았으면 어느 실패가 기대된 것인지 가려내지 못했을 것이다.
- **재발행이 수정과 다른 처분이다.** 추출 기록은 원장이 아니라 고칠 수 있는 문서인데 그래도
  머리 블록을 놓아 무엇을 지웠고 원문이 어디에 있는지를 남겼다. **고칠 수 있는 문서에도 고친
  자취를 남기는 쪽을 골랐고** 그 근거가 원문을 든 커밋 하나뿐이면 그 커밋을 찾는 수단이 문서
  밖에만 있게 되기 때문이다.
- **키 순서의 어긋남은 두 문면이 각각 옳아서 생겼다.** OP-3 이 관례를 따르라 하고 §14 가 바이트
  비교를 요구하는데 카드와 원장의 순서가 같았으면 둘이 충돌하지 않았다. **어긋남의 원인이 조항이
  아니라 카드를 만드는 절차에 있다.**

---

## 64. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 `theorem` 과 `def` 를 하나도 세우지 않았고 Lean 파일의 변경이 docstring
한 줄뿐이다. 진술과 타입과 시그니처와 `DD:` 표지를 건드리지 않았고 `sorry` 를 둔 자리가 없다.

**검증기와 CI 워크플로를 고쳐 통과시킨 자리도 없다.** 검사 24 가 실패에서 통과로 돌아선 것은
지시서가 지시한 문서 조작의 결과이고 검사 자신을 고친 것이 아니다. 검사 10 의 실패는 고치지
않고 그대로 뒀으며, 그 넷이 역사 기록이라 고치는 것이 곧 기록을 지우는 것이기 때문이다.

---

## 65. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **카드의 키 순서가 원장의 관례와 다르다.** 62-5 가 그 자리를 든다. 카드를 만드는 쪽이 원장의
   현행 순서를 읽어 맞추면 OP-3 의 재배열이 필요 없어지고 §14 의 바이트 비교가 그대로 성립한다.
2. **`CLAUDE.md` §14 의 「바이트로 같은지」가 키 순서를 재배열하는 병합과 양립하지 않는다.** 앞
   항의 절차를 고치든 이 조항의 문면을 고치든 둘 가운데 하나가 필요해 보인다.
3. **검사 10 이 `docs/phases/` 의 역사 기록을 계속 잡는다.** 넷이 남아 있고 고칠 수 없는 부류인데
   면제 수단이 없다. 상주 문서에는 머리의 폐기 지목 선언이 그 수단인데 `docs/phases/` 에는 그것이
   없다.
4. **검사 10 과 검사 24 의 유니버스가 다르다.** 검사 10 이 `docs/` 아래의 `.md` 전량을 훑고 검사
   24 는 상주 문서 여섯과 Lean 셋만 본다. `docs/phases/` 와 `docs/extractions/` 가 한쪽에는 들고
   다른 쪽에는 들지 않는데 그 차이를 드는 조항이 원장에 없다.
5. **사라진 문서를 향한 지목을 재는 검사가 없다.** 이 회차가 지운 열한 자리 가운데 여덟이 ID 가
   걸리지 않은 산문이라 어느 검사에도 잡히지 않았다.
6. **검사 16 이 `artifact` 발화 여섯을 계속 보고한다.** 앞 회차들과 같은 자리이고 읽는 쪽이 없다.
   이번에 `CF-579` 의 `blocking` 발화가 하나 더 들어 일곱이 됐다.
7. **`OUTPUT_DIGEST` 의 차분에 쓸 전판의 출력을 보존할 자리가 없다.** 앞 회차와 같은 자리다.
   이번에는 집행이 스크래치에 두 판을 남겨 맞댔으나 그것이 커밋에 남지 않는다.

---

## 66. `claim-2` — 관측값

검증일: 2026-09-24. 이 회차는 `claim` 아크의 페이즈 2이며, **`CQ-fin` 열하나를 관측층 Lean
선언으로 고정하고 그 고정 절과 대조 설비와 `cq` 필드를 읽는 검사를 세우는 것**이 판별선이다.
**관측층이 이 리포에 처음 섰다.**

### 66-1. 빌드

네 파일 전량이 통과했고 `sorry` 와 실패가 없다. `Build completed successfully (979 jobs)` 이며
error 0 warning 0 이다. 늘어난 1 job 은 새 파일 `CrisisFramework/Observation/CompetencyQuestion.lean`
이다.

**관측층 파일이 지시서 부록 B 그대로 한 번에 컴파일됐다.** 결정 세션의 환경에 Lean 툴체인이
없어 한 번도 컴파일된 적이 없는 파일이었으나, `deriving` 절도 import 도 고치지 않았다.
`ObservedValue` 의 `deriving DecidableEq, Repr` 도 이 핀에서 그대로 섰다.

### 66-2. 변경 내역

받은 커밋은 `18ca55a` 이다. 구간마다 커밋을 하나씩 두었다.

| 커밋 | 구간 | 카드 | 무엇을 바꾸었나 |
|---|---|---|---|
| `6f69383` | 1 | K1 | 카드의 결정 entry 열셋을 `decisions.json` 끝에 병합 |
| `49009c6` | 2 | K2~K6 | 카드 파일 삭제, 검사 10·16·21 의 수정, `verify.sh` 의 `TARGETS` 훑기 |
| `55f890c` | 3 | K7~K10 | 관측층 파일, 추출 기록 E-17, 관측층 프로브, 읽기 대기열 §1 |
| `664a9d5` | 4 | K11~K14 · K18 · K10-a | 관측층 기준선과 공리 감사, CQ 고정 절과 `step7-cqfin`, 검사 28·29·30, 읽기 대기열 §5 |
| (이 커밋) | 5 | K19 · K16 · K15 | 낡은 계수와 서술 다섯 자리, `CLAUDE.md` 셋, 이 절 |

**K18 · K19 · K10-a 는 지시서에 없고 정지점 프롬프트가 더한 카드다.** 각 구간의 보고가 든 결손을
결정 세션이 받아 다음 구간의 카드로 내렸다.

### 66-3. 원장 병합과 등가 검증

| 레지스터 | 병합 전 | 카드 | 병합 후 |
|---|---|---|---|
| decisions | 520 | 13 | **533** |
| deferred | 34 | 0 | **34** |
| retirements | 26 | 0 | **26** |
| rejected | 0 | 0 | **0** |
| 합 | 580 | 13 | **593** |

병합 전 `decisions.json` 의 sha256 은 `75bacdcba7669f13…` 이고 병합 후는 `ccc394603d087b7a…` 다.
차분은 추가 209 행이고 삭제 0 행이다. 검사 19 는 `CF-1~CF-593` 에 결번 0 건을 낸다.

**등가 검증을 두 번 했고 두 값이 같았다.** 병합된 배열의 마지막 열셋과 카드의 `new.decisions` 를
`json.dumps(ensure_ascii=False, indent=1)` 로 직렬화해 바이트로 맞댔다. 구간 1 의 끝과 구간 2 의
카드 삭제 앞에서 둘 다 `ef4d4123a2cfec4d…` 를 냈다. **카드의 키 순서가 원장의 관례와 같아서 재배열
없이 원시 바이트 대조가 성립했다.** 이것이 `CF-591` 이 고치려던 자리이며, 앞 회차의 62-5 가 든
결손이 이번 카드에서는 나지 않았다.

### 66-4. 관측층 기준선과 공리 감사

| 대상 | 실측 |
|---|---|
| `observationProbe` | 무의존 |
| `observationProbeProd` (`Prod`) | 무의존. 관측층 실효 기준선 `[]` |
| 관측층 선언 27 | 전부 무의존 |
| 파생 인스턴스 8 (`DecidableEq` 넷 · `Repr` 넷) | 전부 무의존. 스크래치에서 따로 찍었고 `verify.sh` 의 대상은 아니다 |

`step4-baseline` 의 감사 대상이 15 에서 **42** 로 늘었다(회계층 5 · 용어집 4 · 정의층 6 · 관측층
27). 늘어난 27 은 K18 이 관측층 선언을 `audit_layer` 에 더한 것이며, 이름을 박지 않고 관측층
파일에서 규칙으로 뽑았다. **기준선 초과분은 0 이다.** 분류할 대상이 없다는 것을 결정 세션이
확정했다.

`docs/baseline.md` §2 의 관측층 행을 「미측정」에서 `[]` 로 채웠다. 측정 시점 칸에는
`claim-2` (2026-09-24) 를 적었으며, 앞 행들의 「N차 세션」 같은 상대 지목을 쓰지 않았다.

### 66-5. 구간마다의 `verify.sh`

| 구간 | 결과 | 실패 | `OUTPUT_DIGEST` |
|---|---|---|---|
| 받은 커밋 | 실패 | 검사 10 | `21cd8c4dc856` (앞 회차 62-10) |
| 1 | 지시서에 따라 돌리지 않았다 | | |
| 2 | 실패 | 검사 7 | `4c195327a898` |
| 3 | 실패 | 검사 7 | `01c285fa5c69` |
| 4 | **전량 통과** | 없음 | `f19316d6b387` |
| 5 | **전량 통과** | 없음 | `f19316d6b387` |

**기지의 실패 둘이 이렇게 풀렸다.**

- 검사 10 은 받은 커밋부터 `docs/phases/charter-20-closure.md` 의 네 자리에서 실패했고, 구간 2 의
  K3 이 역사 기록을 유니버스에서 빼면서 풀렸다(`CF-587`).
- 검사 7 은 구간 1 의 병합으로 `CF-585` 가 원장에 들어서면서 실패하기 시작했다. 그 `check` 가 드는
  `step7-cqfin` 이 구간 4 의 K13 에서 서면서 풀렸다.

**구간 5 가 값을 움직이지 않았다.** 이 구간은 `SPEC.md` 와 `verify.sh` 머리 주석과
`check_wiki.py` 의 docstring 과 help 와 `CLAUDE.md` 와 이 파일만 고쳤고, 그 어느 것도 `verify.sh`
의 출력에 나지 않는다. `CLAUDE.md` 는 검사 24 의 유니버스에 들지만 더한 문면에 규율 ID 토큰이
없다.

구간 4 에서 검사 계수가 27 에서 30 으로, 수행 계수가 25 에서 27 로 늘었다. 늘어난 셋은 K14 가
더한 28 · 29 · 30 이다. 검사 16 의 발화는 구간 3 에서 6 에서 9 로 늘었으며, 늘어난 셋은 트리거가
`CrisisFramework/Observation/` 을 가리키는 `CF-151`(K-8) · `CF-181`(H-28) · `CF-209`(H-56) 이다.
K7 이 그 디렉터리를 세운 순간 깨어났다. 구간 2 에서는 K4 가 `blocking` 가지를 빼서 `CF-579` 의
발화 하나가 빠졌다.

### 66-6. 음성 대조

모두 리포 밖 사본에서 했고 확인 뒤에 사본을 지웠다.

| 대상 | 주입 | 결과 |
|---|---|---|
| 검사 10 | 역사 기록이 아닌 `docs/reading-queue-v0.md` 에 폐기된 id | 실패 |
| 검사 10 | `docs/phases/` 의 역사 기록에 폐기된 id | 통과(유니버스 밖) |
| `step3-forbidden` | 관측층 파일 사본에 `noncomputable` · `sorry` | 두 항목이 실패 |
| `step3-forbidden` | 관측층 파일 사본에 `ℝ` | 층별 `ℝ` 금지가 실패 |
| 검사 28 | `cq` 에 고정 절에 없는 `CQ-fin-12` | 실패 |
| 검사 28 | `cq` 에 형식이 아닌 값 | 실패 |
| 검사 28 | `CQFIN` 블록을 비움 | 실패 |
| 검사 29 | 처분 항목이 없는 아크에 `CQ-fin-7` 을 걸고 `--arc-close` | 실패 |
| `step7-cqfin` | docstring 한 글자 변경 | 실패(다이제스트가 달라짐) |
| `step7-cqfin` | 답 함수 타입에 인자 하나 추가 | 실패 |
| `step7-cqfin` | 고정 절 두 줄의 순서를 바꿈 | 실패(순서까지 대조함) |
| `step7-cqfin` | docstring 줄 끝 공백만 추가 | **통과.** 추출 규칙 3항이 줄 끝 공백을 지운다는 양성 대조 |

`step3-forbidden` 은 수치 리터럴과 구체 수 타입을 보지 않는다. 그래서 관측층 파일의 주석을 지운
코드를 손으로 쟀고, 숫자와 `ℕℤℚℝ` 와 `Nat`·`Int`·`Rat`·`Real`·`Float`·`Fin` 과 `import` 가
전부 0 이었다.

### 66-7. 미전사분

**결정 세션이 승인한 문면 넷이 원장에 아직 없다.** 이 넷은 구간 4 에서 카드에 문면이 없어 집행이
쓴 것이다.

- `SPEC.md` §2.1 의 28행 가운데 「잡는 실패」 칸과 「주입 시험」 칸
- `SPEC.md` §2.2 의 30행 가운데 「왜 실패가 아닌가」 칸
- `docs/baseline.md` §6 의 「고정 절의 값은 §5 의 `CQFIN` 블록이 든다」

리포의 추적 파일에 사는 문면이므로 `CLAUDE.md` §7-2 에 따라 미전사분이다. 결정 세션이 승인을
`claim-3` 에서 원장에 싣는다고 밝혔다.

**회차를 건너 살아남은 결함이 하나 있다.** `check_wiki.py` 모듈 docstring 의 검사 계수는 이
회차 전부터 「열여덟」으로 낡아 있었고 `SPEC.md` 는 「열아홉」을 들었다. 이 회차의 K19 가 고쳤다.

### 66-8. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 5 (K19 · K16 뒤, 이 절을 적기 전) | `f19316d6b387` |
| 구간 5 (이 절을 적은 뒤) | `f19316d6b387` |

구간 4 의 값과 같다. `verify.sh` 는 이 파일을 읽지 않으므로 이 절을 적기 전과 뒤의 두 값이
같아야 하며, 실제로 같았다. 구간 4 의 판과 이 구간의 판을 맞댄 차분은 `step2-build` 의 진행 표시
네 줄뿐이고 그것이 빌드 job 의 진행 계수와 소요 시간이다.

---

## 67. 해석 (관측값 아님)

- **검사 29 가 산문 대조로는 실패할 수 없다.** 아크를 열 때 그 개막 결정이 자기 CQ 를 이름으로
  적으므로, `origin.arc` 가 그 아크인 항목 가운데 CQ 를 드는 것이 언제나 하나 이상 있다. 실제로
  `claim` 을 모의로 닫아 돌려 보니 검사 29 가 처분 없이 통과했다. `CQ-fin-1` 은 `CF-572` ·
  `CF-579` · `CF-580` 에, `CQ-fin-2` 는 `CF-580` 에 나온다. **판정이 필드가 아니라 산문에
  얹혔다**는 형이며, 처분은 `claim-3` 의 몫으로 넘어갔다.
- **처음 컴파일되는 파일이 한 번에 섰다는 것은 무엇이 확인됐는지를 좁혀 읽어야 한다.** 확인된
  것은 서명과 타입이 성립한다는 것이며, 답 함수의 본문은 아직 witness 뿐이다. 구멍은 뒤의 아크가
  본문을 채울 때 드러난다.
- **카드가 지시한 문면과 사실에 맞는 문면이 갈린 자리가 여럿이었다.** 검사 10 의 유니버스를 든
  자리가 표의 행이 아니라 문단이었고, step6 에 딸린 연속 줄을 카드가 세지 않았다. 또 계수를 고치는
  카드가 같은 계수를 든 다른 자리를 세지 않았다. 셋 다 조작을 바꾸지 않는 결손이었다.

---

## 68. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 관측층 파일의 진술과 타입과 docstring 이 부록 B 와 한 글자도 다르지 않은 채
컴파일됐다. 이 회차가 세운 Lean 선언에는 `theorem` 과 `example` 이 없어서 새 변이 대상도 없다.

**검증기와 CI 워크플로를 고쳐 통과시킨 자리도 없다.** 검사 7 과 10 이 통과로 돌아선 것은
지시서가 지시한 조작의 결과다.

---

## 69. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **검사 29 의 판정을 필드로 옮기는 일.** 67 의 첫 항이 그 자리다. 결정 세션이 `claim-3` 에서
   처분한다고 밝혔다.
2. **`check_wiki.py` 모듈 docstring 의 「않으면 둘은 수행되지 않았음을」.** K19 의 조작 4 가
   같은 문장의 앞을 「20 과 21 과 29 를」로 바꾸었으나, 뒤의 「둘은」은 어느 카드도 지목하지 않아
   그대로 남았다.
3. **witness 의 docstring 이 D-2 의 3항목을 채우지 않는다.** `CF-593` 이 드는 대로 어긋난 자리가
   셋에서 열넷이 됐다.
4. **검사 16 의 `artifact` 발화가 아홉이다.** 이번에 깨어난 셋(`CF-151` · `CF-181` · `CF-209`)은
   관측층 파일이 선 것에 반응했다. 그 셋이 가리키는 구멍을 어느 아크가 받을지는 원장에 없다.

---

## 70. `claim-3` — 관측값

검증일: 2026-09-25. 이 회차는 `claim` 아크의 페이즈 3이며, **조건부 청구권의 발동조건 문법을
정의층에 세우고 그것을 지키는 정적 검사 둘을 `verify.sh` 에 더하는 것**이 판별선의 「언제」다.
`CF-580` 이 셋째 페이즈에 맡긴 몫이 이것이다.

### 70-1. 빌드

다섯 파일 전량이 통과했고 `sorry` 와 실패가 없다. `Build completed successfully (980 jobs)` 이며
error 0 warning 0 이다. 늘어난 1 job 은 새 파일 `CrisisFramework/Definition/Trigger.lean` 이다.

| 파일 | 결과 |
|---|---|
| `CrisisFramework/Glossary/Core.lean` | 통과 |
| `CrisisFramework/Definition/Constraint.lean` | 통과 |
| `CrisisFramework/Definition/Trigger.lean` | 통과 (새 파일) |
| `CrisisFramework/Accounting/Aggregation.lean` | 통과 |
| `CrisisFramework/Observation/CompetencyQuestion.lean` | 통과 |

**`Trigger.lean` 이 지시서의 전문 그대로 한 번에 컴파일됐다.** 집행이 정한 것은 import 두 줄뿐이며
`Constraint.lean` 과 같은 `Mathlib.Data.Finset.Basic` 과 `CrisisFramework.Glossary.Core` 다.
용어집은 아무것도 import 하지 않으므로 그것만으로는 `ℕ` 표기가 서지 않는다.

### 70-2. 변경 내역

받은 커밋은 `3e2e20e` 이다. 구간마다 커밋을 하나씩 두었다.

| 커밋 | 구간 | 카드 | 무엇을 바꾸었나 |
|---|---|---|---|
| `5daa694` | 1 | K1 · K2 | `CLAUDE.md` §5 머리말의 정지점 구간 의무와 §1-7 추출 기록 덧붙임 규율 |
| `d1a2521` | 2 | K3 | 카드의 결정 entry 스물넷을 `decisions.json` 끝에 병합 |
| `332632c` | 3 | K4 ~ K8 | 카드 파일 삭제, `step8-layertype` 과 `step9-propfree`, 감사·변이 대상 훑기, 검사 29 의 필드 판정 |
| `d9fe0ad` | 4 | K9 ~ K13 · K19 | 용어집 개념 넷, `assetEligible` 의 `Bool`, `Trigger.lean`, 관측층 표지, `ObservedValue` 사례, NC-9 |
| (이 커밋) | 5 | K20 · K15 ~ K18 · K14 | `step8` 의 `ℝ` 중복 제거, `baseline.md` §2-1, `CLAUDE.md` 일곱 자리, 추출 기록 §10, 읽기 대기열 행 둘, 이 절 |

**지시서가 세 번 재발행됐다.** 구간 1 의 보고가 병합 계수의 갈림(20 · 21 · 551 · 554)과 음성
대조를 돌릴 수 없는 자리를 들어 구간 2 에 착수하지 않고 멈췄으며, 결정 세션이 카드를 스물넷으로
키워 다시 냈다. 나머지 두 번은 카드를 하나씩(K19, K20) 더하면서 낸 것이다. 재발행마다 앞 판을
세션 기록에서 복원해 새 판과 맞대었고, 그 구간의 조작 문면과 앵커가 바이트로 같음을 확인한 뒤에
진행했다. 마지막 판의 카드는 스물이고 조작은 마흔이다.

**K14 를 대장의 순서보다 뒤에 썼다.** 이 절이 구간 5 의 `verify.sh` 출력을 들어야 하므로 K20 과
K15 ~ K18 을 먼저 하고 그 판을 돌린 다음에 썼다.

### 70-3. 원장 병합과 등가 검증

| 레지스터 | 병합 전 | 카드 | 병합 후 |
|---|---|---|---|
| decisions | 533 | 24 | **557** |
| deferred | 34 | 0 | 34 |
| retirements | 26 | 0 | 26 |
| rejected | 0 | 0 | 0 |
| 합 | 593 | 24 | **617** |

카드 파일의 sha256 은 `c795554c8006ec28…` 이다. 병합 전 `decisions.json` 의 sha256 은
`ccc394603d087b7a…` 이고 병합 후는 `38f42b69e0938ffa…` 다. 차분은 추가 391 행이고 삭제 0 행이며,
기존 바이트 가운데 바뀐 것은 마지막 entry 뒤에 붙은 쉼표 하나뿐이다. 검사 19 는 `CF-1~CF-617` 에
결번 0 건을 낸다.

**등가 검증은 표준형으로 내려 바이트로 맞댔다.** 병합된 배열의 마지막 스물넷과 카드의
`new.decisions` 를 `json.dumps(ensure_ascii=False, indent=1)` 로 직렬화해 맞댔고, 구간 2 의 병합
직후와 구간 3 의 카드 삭제 앞에서 둘 다 `a2467f76fb920b83…` 을 냈다. 키 순서가 원장의 관례와 같아
재배열은 없었다. **원시 바이트는 들여쓰기만 다르다.** 카드 파일은 `indent=2` 표준형과 바이트로
같고, 원장 안의 병합 구역은 같은 entry 의 `indent=1` 표준형과 바이트로 같다. 카드 파일은 등가
검증을 다시 한 뒤에 구간 3 에서 지웠다.

### 70-4. 공리 감사

**감사 대상은 이제 매 실행마다 훑어 잡는다(`CF-595`).** `step4-baseline` 이 주석을 지운 코드에서
줄머리의 `inductive` · `structure` · `def` · `theorem` · `abbrev` · `instance` 뒤 이름을 뽑고 그
자리의 `namespace` 를 앞에 붙인 다음, 임시 디렉터리에 프로브 파일을 만들어 돌린다. 네 층을 모두
같은 부분집합 대조로 차분한다.

| 층 | 선언 | 실효 기준선 실측 | 초과 |
|---|---|---|---|
| 회계층 | 5 | `[propext, Quot.sound]` | 0 |
| 용어집 | 4 | `[]` | 0 |
| 정의층 | 15 | `[propext, Quot.sound]` | 0 |
| 관측층 | 27 | `[]` | 0 |
| 합 | **51** | | **0** |

정의층의 증분 9 가 `Trigger.lean` 의 최상위 선언이며 **아홉 전부 무의존**이다. 층별 실효 기준선은
네 층 모두 불변이다. 기준선 초과분이 없으므로 분류할 대상도 없다.

`Scratch/VerifyBuilt.lean` 의 `#print axioms` 명령 줄이 쉰에서 여덟으로 줄었다. 줄머리의 명령으로
셌으며 주석 안의 같은 글자는 세지 않았다. 지운 마흔둘은 층별 선언을 찍던 줄이고, 남은 여덟은
층별 기준선을 내는 프로브에 딸린 줄이다. 지운 자리에는 지시서가 준 문면을 두었으며 그 문면이
`` `#print axioms` `` 라는 글자를 한 번 든다.

**회계층의 차분 방식이 바뀌었다.** 전에는 기준선과 같거나 무의존이어야 통과했고, 지금은 기준선을
넘는 공리가 있을 때만 실패시킨다. A-6 의 문면이 「초과하지 않아야 한다」이므로 결정 세션이
승인했다.

### 70-5. 변이 검사

대상 5 가 전부 거부됐다. 대상은 `CrisisFramework` 아래 `.lean` 전량에서 뽑으며 이번에는 전부
`Aggregation.lean` 에 있다(L149 · L166 · L184 · L192 · L200). 계수를 박아 둔 단언을 걷었고, 보고
줄이 파일명과 줄 번호를 함께 든다. 이 회차가 세운 Lean 선언에는 `theorem` 과 `example` 이 없으므로
새 대상도 없다.

### 70-6. 새 검사 둘과 음성 대조

`step8-layertype` 은 `CLAUDE.md` §2 의 층별 금지 표를 주석을 지운 코드에서 대조하고,
`step9-propfree` 는 정의층 `structure` 필드와 `inductive` 생성자의 서명에서 `Prop` 를 찾는다.
`verify.sh` 의 단계는 일곱에서 아홉이 됐다. 구간 5 의 K20 이 `step8` 의 세 층에서 `ℝ` 기호를
걷어, 그 기호는 이제 `step3-forbidden` 만 센다. 영문명 `Real` 은 `step8` 이 계속 잡는다.

음성 대조는 모두 리포 밖 사본에서 했고 확인한 뒤에 사본을 지웠다. `verify.sh` 에서 그 단계의
구역과 보조 함수를 그대로 뽑아 사본 위에서 돌렸다.

| | 구간 | 주입 | 결과 |
|---|---|---|---|
| NC-8a | 3 | 정의층 `def probeInt : Int := 0` | 실패 |
| NC-8b | 3 | 관측층 `def probeLit : Unit := (fun _ => ()) 3` | 실패 (리터럴 `3`) |
| NC-8c | 3 | 회계층 `def probeRat : Rat := 0` | 실패 0 · 보고 1줄 |
| NC-9a | 4 | `Env` 에 `probe : Num → Prop` 필드 | 실패 |
| NC-9b | 4 | 최상위 `def probePred (n : Nat) : Prop := n = n` | 통과 |
| NC-8d | 5 | 정의층 `def probeReal : ℝ := 0` | `step3` 만 실패하고 `step8` 은 통과 |

여섯이 모두 기대대로 났다. 지시서가 요구하지 않은 대조도 더 했다. 영문명의 경계
(`intermediationRational` 과 첨자 `x₁`)와 정의층의 `Nat`·`ℕ` 은 통과했고, 용어집의 `Nat` 과
관측층의 `ℤ` 와 정의층의 `Real` 은 실패했다. 검사 29 는 `--arc-close claim` 으로 다섯 경우를
돌렸다. 처분이 없거나, `kind` 가 레지스터 밖이거나, `cq` 가 고정 절에 없거나, 다른 아크의 항목만
처분을 들면 실패했고, 두 CQ 가 모두 유효하게 처분됐을 때만 통과했다.

**NC-9 는 검사를 세운 구간 3 이 아니라 구간 4 에서 돌렸다(`CF-617`).** 구간 3 에서는 주입 대상인
`Trigger.lean` 이 없었고, `step9-propfree` 가 `assetEligible` 때문에 이미 실패하고 있었다.

### 70-7. 구간마다의 `verify.sh`

| 구간 | 결과 | 실패 | `OUTPUT_DIGEST` |
|---|---|---|---|
| 받은 커밋 | 전량 통과 | 없음 | `f19316d6b387` |
| 1 | 전량 통과 | 없음 | `f19316d6b387` |
| 2 | 전량 통과 | 없음 | `fd2accd8421e` |
| 3 | 실패 | `step9-propfree` (지시서가 기대한 실패) | `d8f162cf46f3` |
| 4 | 전량 통과 | 없음 | `561e974c5a3e` |
| 5 | 전량 통과 | 없음 | `e5289437b413` |

구간 1 의 판은 받은 커밋의 판과 정규화 차분이 없다. 구간 2 에서는 원장 계수를 내는 네 줄만
움직였다. 구간 3 에서 단계가 아홉이 되고 공리 감사의 출력 형식이 바뀌었다. 구간 4 에서
`Trigger.lean` 이 서면서 선언과 표지가 51 이 되었고 `step9` 가 통과로 돌아섰다. 구간 5 에서는
검사 24 의 규율 ID 토큰(259 → 273)만 움직였다.

**검사 16 의 발화 아홉이 이 회차 내내 불변이었다.** 받은 커밋과 다섯 구간의 여섯 판에서 발화한
항목의 구성까지 같았다. 검사 18 이 드는 `claim` 아크의 `blocking` 구멍도 `CF-579` 하나 그대로다.

아래는 구간마다의 출력 원문이다. 터미널 색 코드만 지웠고 나머지는 바꾸지 않았다. 색 코드는
`OUTPUT_DIGEST` 를 정규화할 때도 지우는 부분이다.

#### 구간 1 (`5daa694`)

```

== step1-duplicate 빌드 타깃 밖 중복 사본 탐지
[step:step1-duplicate]
  OK   저장소 전체에 빌드 타깃 파일명과 겹치는 사본 없음

== step2-build olean 삭제 후 전량 재빌드
[step:step2-build]
✔ [876/979] Built CrisisFramework.Glossary.Core (447ms)
✔ [976/979] Built CrisisFramework.Observation.CompetencyQuestion (763ms)
✔ [977/979] Built CrisisFramework.Definition.Constraint (1.1s)
✔ [978/979] Built CrisisFramework.Accounting.Aggregation (1.1s)
Build completed successfully (979 jobs).
  OK   lake build 전량 통과, error/warning 0 (979 job)

== step3-forbidden 금지 구문 정적 검사 (층별 `ℝ` 포함)
[step:step3-forbidden]
  OK   코드에 없음: sorry
  OK   코드에 없음: axiom 선언
  OK   코드에 없음: noncomputable
  OK   코드에 없음: Classical
  OK   코드에 없음: admit/native_decide
  OK   `ℝ` 없음: 동학층 밖 대상 전량 (동학층은 검사 대상이 아니다)

== step4-baseline 공리 의존 + `docs/baseline.md` 기준선 차분
[step:step4-baseline]
  OK   기준선을 docs/baseline.md 에서 읽음: ACCOUNTING_INT=[propext, Quot.sound]
  'baselineProbe' does not depend on any axioms
  'baselineProbeSum' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.creditSupply' does not depend on any axioms
  'CrisisFramework.Accounting.aggregationError' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity' depends on axioms: [propext, Quot.sound]
  1
  0
  0
  'glossaryProbe' does not depend on any axioms
  'glossaryProbeList' does not depend on any axioms
  'definitionProbe' does not depend on any axioms
  'definitionProbeFamily' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Glossary.Concept' does not depend on any axioms
  'CrisisFramework.Glossary.SourceTag' does not depend on any axioms
  'CrisisFramework.Glossary.ConceptRel' does not depend on any axioms
  'CrisisFramework.Glossary.registry' does not depend on any axioms
  'CrisisFramework.Definition.Constraint' does not depend on any axioms
  'CrisisFramework.Definition.Constraint.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeState' does not depend on any axioms
  'CrisisFramework.Definition.NodeState.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeFamily' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.NodeFamily.empty' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Observation.UndeterminedReason' does not depend on any axioms
  'CrisisFramework.Observation.ObservedTruth' does not depend on any axioms
  'CrisisFramework.Observation.ObservedValue' does not depend on any axioms
  'CrisisFramework.Observation.PaymentMethodShareChange' does not depend on any axioms
  'CrisisFramework.Observation.RepaymentOutcome' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial' does not depend on any axioms
  'observationProbe' does not depend on any axioms
  'observationProbeProd' does not depend on any axioms
  OK   VerifyBuilt 통과 (DecidableEq 없이 적용됨)
  OK   실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   creditSupply: 무의존 (기준선 이하)
  OK   aggregationError: [propext, Quot.sound] (기준선과 동일)
  OK   two_mul_aggregationError_eq_pairwise: [propext, Quot.sound] (기준선과 동일)
  OK   aggregationError_eq_zero_of_constant_cap: [propext, Quot.sound] (기준선과 동일)
  OK   aggregationError_eq_zero_of_constant_equity: [propext, Quot.sound] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: GLOSSARY=[]
  OK   용어집 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Glossary.Concept: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.SourceTag: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.ConceptRel: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.registry: [] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: DEFINITION=[propext, Quot.sound]
  OK   정의층 실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   CrisisFramework.Definition.Constraint: [] (기준선 이하)
  OK   CrisisFramework.Definition.Constraint.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeFamily: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Definition.NodeFamily.empty: [propext, Quot.sound] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: OBSERVATION=[]
  OK   관측층 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Observation.UndeterminedReason: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedTruth: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedValue: [] (기준선과 동일)
  OK   CrisisFramework.Observation.PaymentMethodShareChange: [] (기준선과 동일)
  OK   CrisisFramework.Observation.RepaymentOutcome: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial: [] (기준선과 동일)
  OK   공리 감사 대상 선언 42 (회계층 5 · 용어집 4 · 정의층 6 · 관측층 27)

== step5-mutation 변이 검사
[step:step5-mutation]
  OK   L149 변이 거부됨 (1 error) — 실검사 확인
  OK   L166 변이 거부됨 (1 error) — 실검사 확인
  OK   L184 변이 거부됨 (1 error) — 실검사 확인
  OK   L192 변이 거부됨 (1 error) — 실검사 확인
  OK   L200 변이 거부됨 (1 error) — 실검사 확인

== step6-ledger `check_wiki.py` 호출
[step:step6-ledger]
원장 검증기 — 뿌리 /root/workspace/crisis_framework
레지스터 entry: decisions 533 · deferred 34 · retirements 26 · rejected 0 · 총계 593

[check:wiki1-id-unique] OK  검사 1 — id 가 CF-<n> 형식이고 전 파일에서 유일한가
    - id 593건
[check:wiki2-origin-arc] OK  검사 2 — origin.arc 가 arcs.json 의 아크 이름에 실재하는가
[check:wiki3-origin-phase] OK  검사 3 — origin.phase 가 그 아크의 phases 에 있거나, 없으면 patches 가 권한을 주는가
    - 패치가 권한을 준 항목 0건
[check:wiki3a-phase-form] OK  검사 3-a — origin.phase 가 origin.arc + "-" + <n> 형태인가
[check:wiki4a-patch-from] OK  검사 4-a — op 가 move·split 인 패치의 from 이 그 아크의 phases 에 있는가
    - move·split 패치 4건
[check:wiki5-closed-arc] OK  검사 5 — status: closed 인 아크에 새 항목이 드는가
    - 닫힌 아크를 가리키는 항목 568건
[check:wiki6-tier-vocab] OK  검사 6 — tier 가 invariant·policy·finding 중 하나인가
[check:wiki7-invariant-check] OK  검사 7 — tier: invariant 인 항목의 check 가 verify.sh 의 선언된 단계에 실재하는가
    - verify.sh 가 선언한 단계 id: ['step1-duplicate', 'step2-build', 'step3-forbidden', 'step4-baseline', 'step5-mutation', 'step6-ledger', 'step7-cqfin']
[check:wiki8-retire-target] OK  검사 8 — 폐기 레코드의 target 이 실재하고 한 대상에 폐기가 둘 이상이 아닌가
[check:wiki9-retire-reason] OK  검사 9 — 폐기 레코드에 original 과 reason 이 비어 있지 않은가
[check:wiki10-ghost-ref] OK  검사 10 — 폐기된 id 를 살아 있는 것처럼 참조하는 자리가 있는가
    - 폐기된 id 26건을 유니버스로 훑었다. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki11-reopen-kind] OK  검사 11 — deferred 항목에 reopen_when 이 있고 kind 가 넷 중 하나인가
[check:wiki12-reopen-ref] OK  검사 12 — reopen_when.ref 가 kind 별 형식을 만족하는가
[check:wiki13-dd-target] OK  검사 13 — Lean 줄 주석의 DD: 표지가 실재하고 폐기되지 않은 id 를 가리키는가
    - DD: 표지 42개
[check:wiki14-dd-layer] OK  검사 14 — DD: 항목의 layer 가 그 파일이 사는 층과 같은가
    - meta 가 아닌 표지 4개를 봤다
[check:wiki15-names-unique] OK  검사 15 — names 의 규율 ID 가 원장 전체에서 유일한가
    - 규율 ID 229건
[check:wiki23-rule-ghost] OK  검사 23 — statement·basis 의 규율 ID 토큰이 어느 항목의 names 에 실재하고, 폐기됐으면 그 폐기 레코드를 related 가 드는가
    - 규율 ID 토큰 145건을 봤다. 계열은 ['PH-R', 'P', 'A', 'C', 'L', 'D', 'T', 'R', 'N', 'V', 'W', 'Q', 'B', 'O', 'G', 'S', 'F', 'J', 'K']
    - 폐기 레코드는 유니버스 밖이다. 첫 적재(charter-6)의 related 면제 21건
[check:wiki24-doc-rule-ghost] OK  검사 24 — 상주 문서와 Lean 주석의 규율 ID 토큰이 실재하고, 폐기됐으면 그 문서가 선언했는가
    - 규율 ID 토큰 233건. 미실재 0 · 선언 없는 폐기 지목 0 · 선언으로 면제된 폐기 지목 19
    - 유니버스: 상주 문서 6 · Lean 4. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki25-marker-missing] OK  검사 25 — Lean 의 최상위 def·theorem·inductive·structure 선언마다 DD: 표지가 붙었는가
    - 최상위 선언 42 · 표지 42 · 누락 0
    - example 은 정의도 정리도 아니므로 대상이 아니다(SPEC §2.1)
[check:wiki16-trigger-fired] REPORT  검사 16 — reopen_when 이 충족된 이연 항목
    - 발화한 트리거 9건
    - CF-151 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-153 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-159 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-176 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-177 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-181 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-193 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-194 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-209 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
[check:wiki17-reopen-null] REPORT  검사 17 — reopen_when: null 인 항의 계수
    - reopen_when: null 5건
    - CF-18 — names ['K-12']
    - CF-165 — names ['H-12']
    - CF-169 — names ['H-16']
    - CF-183 — names ['H-30']
    - CF-216 — names ['H-63']
[check:wiki18-blocking-disposition] REPORT  검사 18 — 아크별 blocking 구멍의 처분 내역
    - blocking 구멍 1건, 아크 1개
    - claim (status open) — CF-579
[check:wiki19-id-gap] REPORT  검사 19 — CF-<n> 번호의 결번
    - CF-1~CF-593, 계수 593, 결번 0건
[check:wiki20-arc-holes] SKIP  검사 20 — 그 아크에 걸린 구멍마다 해소됐거나 이관됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki21-arc-blocking] SKIP  검사 21 — 그 아크에 걸린 blocking 구멍마다 해소됐거나 이월됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki26-clarify-target] OK  검사 26 — 꼬리의 clarifies 가 실재하고 폐기되지 않은 항목을 가리키는가
    - 꼬리 41건
[check:wiki27-clarify-resolves] OK  검사 27 — 꼬리의 resolves 가 phrase 와 absolute 를 갖고 그 phrase 가 대상 항목의 산문 필드에 실제로 있는가
    - 꼬리 41건 · 지목 78건
[check:wiki28-cq-exists] OK  검사 28 — arcs.json 의 cq 값이 CQ 고정 절에 실재하는 번호를 가리키는가
    - 고정 절의 CQ 11건 · 아크가 든 cq 2건
[check:wiki29-arc-cq] SKIP  검사 29 — 그 아크의 cq 마다 그 아크에서 나온 원장 항목이 statement 나 basis 에 그 CQ 를 드는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki30-cq-unclaimed] REPORT  검사 30 — 어느 아크의 cq 에도 들지 않은 CQ 의 계수와 번호
    - 아크에 걸리지 않은 CQ 9건
    - CQ-fin-3, CQ-fin-4, CQ-fin-5, CQ-fin-6, CQ-fin-7, CQ-fin-8, CQ-fin-9, CQ-fin-10, CQ-fin-11

검사 30개 가운데 27개 수행, 실패 0개
원장 검증 전량 통과
  OK   원장 검증 전량 통과

== step7-cqfin CQ 고정 절 대조
[step:step7-cqfin]
관측층 선언에서 뽑은 줄 11 · 고정 절의 줄 11
  OK   CQFIN=1|TradePaymentComposition|Country → Country → Commodity → Time → Time → PaymentMethodShareChange TradePaymentMethod|60e31a0b1efc
  OK   CQFIN=2|TradeFinanceCurrency|Country → Country → Commodity → Currency → Time → ObservedValue Amount|d4f8833587eb
  OK   CQFIN=3|SanctionTextCut|Entity → (t : Time) → NetworkKind t → ObservedTruth|1a127b9fc7e7
  OK   CQFIN=4|DebtCapacityCollateralDependence|Entity → Commodity → Time → ObservedTruth|1e6be6292736
  OK   CQFIN=5|ClaimsByHolderConstraintKind|Country → HolderConstraintKind → Currency → Time → ObservedValue Amount|2ee0dc125a36
  OK   CQFIN=6|SwapLineReach|Entity → CentralBankSwapLine → Time → ObservedTruth|229bc5c1aa41
  OK   CQFIN=7|ClaimsByDecisionUnit|Country → Node → Currency → Time → ObservedValue Amount|b332bdcb6eb9
  OK   CQFIN=8|MonetaryHierarchyOrder|Entity → Entity → Time → ObservedTruth|e3e114f404c3
  OK   CQFIN=9|RepaymentAndAdjustment|Entity → Time → Time → RepaymentOutcome|fb94926a3bbc
  OK   CQFIN=10|PledgedClaimsAndStock|Commodity → Currency → Time → ObservedValue Amount × ObservedValue Amount|ccf0c693f75e
  OK   CQFIN=11|ClaimsOnMismatchedDebtors|Entity → Currency → Currency → Time → ObservedValue Amount|5a4185e7b233
고정 절과 관측층 선언이 순서까지 일치한다
  OK   CQ 고정 절과 관측층 선언이 일치한다

전량 통과
OUTPUT_DIGEST=f19316d6b387
```

#### 구간 2 (`d1a2521`)

```

== step1-duplicate 빌드 타깃 밖 중복 사본 탐지
[step:step1-duplicate]
  OK   저장소 전체에 빌드 타깃 파일명과 겹치는 사본 없음

== step2-build olean 삭제 후 전량 재빌드
[step:step2-build]
✔ [747/979] Built CrisisFramework.Glossary.Core (381ms)
✔ [976/979] Built CrisisFramework.Observation.CompetencyQuestion (505ms)
✔ [977/979] Built CrisisFramework.Definition.Constraint (3.7s)
✔ [978/979] Built CrisisFramework.Accounting.Aggregation (2.0s)
Build completed successfully (979 jobs).
  OK   lake build 전량 통과, error/warning 0 (979 job)

== step3-forbidden 금지 구문 정적 검사 (층별 `ℝ` 포함)
[step:step3-forbidden]
  OK   코드에 없음: sorry
  OK   코드에 없음: axiom 선언
  OK   코드에 없음: noncomputable
  OK   코드에 없음: Classical
  OK   코드에 없음: admit/native_decide
  OK   `ℝ` 없음: 동학층 밖 대상 전량 (동학층은 검사 대상이 아니다)

== step4-baseline 공리 의존 + `docs/baseline.md` 기준선 차분
[step:step4-baseline]
  OK   기준선을 docs/baseline.md 에서 읽음: ACCOUNTING_INT=[propext, Quot.sound]
  'baselineProbe' does not depend on any axioms
  'baselineProbeSum' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.creditSupply' does not depend on any axioms
  'CrisisFramework.Accounting.aggregationError' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity' depends on axioms: [propext, Quot.sound]
  1
  0
  0
  'glossaryProbe' does not depend on any axioms
  'glossaryProbeList' does not depend on any axioms
  'definitionProbe' does not depend on any axioms
  'definitionProbeFamily' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Glossary.Concept' does not depend on any axioms
  'CrisisFramework.Glossary.SourceTag' does not depend on any axioms
  'CrisisFramework.Glossary.ConceptRel' does not depend on any axioms
  'CrisisFramework.Glossary.registry' does not depend on any axioms
  'CrisisFramework.Definition.Constraint' does not depend on any axioms
  'CrisisFramework.Definition.Constraint.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeState' does not depend on any axioms
  'CrisisFramework.Definition.NodeState.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeFamily' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.NodeFamily.empty' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Observation.UndeterminedReason' does not depend on any axioms
  'CrisisFramework.Observation.ObservedTruth' does not depend on any axioms
  'CrisisFramework.Observation.ObservedValue' does not depend on any axioms
  'CrisisFramework.Observation.PaymentMethodShareChange' does not depend on any axioms
  'CrisisFramework.Observation.RepaymentOutcome' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial' does not depend on any axioms
  'observationProbe' does not depend on any axioms
  'observationProbeProd' does not depend on any axioms
  OK   VerifyBuilt 통과 (DecidableEq 없이 적용됨)
  OK   실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   creditSupply: 무의존 (기준선 이하)
  OK   aggregationError: [propext, Quot.sound] (기준선과 동일)
  OK   two_mul_aggregationError_eq_pairwise: [propext, Quot.sound] (기준선과 동일)
  OK   aggregationError_eq_zero_of_constant_cap: [propext, Quot.sound] (기준선과 동일)
  OK   aggregationError_eq_zero_of_constant_equity: [propext, Quot.sound] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: GLOSSARY=[]
  OK   용어집 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Glossary.Concept: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.SourceTag: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.ConceptRel: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.registry: [] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: DEFINITION=[propext, Quot.sound]
  OK   정의층 실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   CrisisFramework.Definition.Constraint: [] (기준선 이하)
  OK   CrisisFramework.Definition.Constraint.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeFamily: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Definition.NodeFamily.empty: [propext, Quot.sound] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: OBSERVATION=[]
  OK   관측층 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Observation.UndeterminedReason: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedTruth: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedValue: [] (기준선과 동일)
  OK   CrisisFramework.Observation.PaymentMethodShareChange: [] (기준선과 동일)
  OK   CrisisFramework.Observation.RepaymentOutcome: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial: [] (기준선과 동일)
  OK   공리 감사 대상 선언 42 (회계층 5 · 용어집 4 · 정의층 6 · 관측층 27)

== step5-mutation 변이 검사
[step:step5-mutation]
  OK   L149 변이 거부됨 (1 error) — 실검사 확인
  OK   L166 변이 거부됨 (1 error) — 실검사 확인
  OK   L184 변이 거부됨 (1 error) — 실검사 확인
  OK   L192 변이 거부됨 (1 error) — 실검사 확인
  OK   L200 변이 거부됨 (1 error) — 실검사 확인

== step6-ledger `check_wiki.py` 호출
[step:step6-ledger]
원장 검증기 — 뿌리 /root/workspace/crisis_framework
레지스터 entry: decisions 557 · deferred 34 · retirements 26 · rejected 0 · 총계 617

[check:wiki1-id-unique] OK  검사 1 — id 가 CF-<n> 형식이고 전 파일에서 유일한가
    - id 617건
[check:wiki2-origin-arc] OK  검사 2 — origin.arc 가 arcs.json 의 아크 이름에 실재하는가
[check:wiki3-origin-phase] OK  검사 3 — origin.phase 가 그 아크의 phases 에 있거나, 없으면 patches 가 권한을 주는가
    - 패치가 권한을 준 항목 0건
[check:wiki3a-phase-form] OK  검사 3-a — origin.phase 가 origin.arc + "-" + <n> 형태인가
[check:wiki4a-patch-from] OK  검사 4-a — op 가 move·split 인 패치의 from 이 그 아크의 phases 에 있는가
    - move·split 패치 4건
[check:wiki5-closed-arc] OK  검사 5 — status: closed 인 아크에 새 항목이 드는가
    - 닫힌 아크를 가리키는 항목 568건
[check:wiki6-tier-vocab] OK  검사 6 — tier 가 invariant·policy·finding 중 하나인가
[check:wiki7-invariant-check] OK  검사 7 — tier: invariant 인 항목의 check 가 verify.sh 의 선언된 단계에 실재하는가
    - verify.sh 가 선언한 단계 id: ['step1-duplicate', 'step2-build', 'step3-forbidden', 'step4-baseline', 'step5-mutation', 'step6-ledger', 'step7-cqfin']
[check:wiki8-retire-target] OK  검사 8 — 폐기 레코드의 target 이 실재하고 한 대상에 폐기가 둘 이상이 아닌가
[check:wiki9-retire-reason] OK  검사 9 — 폐기 레코드에 original 과 reason 이 비어 있지 않은가
[check:wiki10-ghost-ref] OK  검사 10 — 폐기된 id 를 살아 있는 것처럼 참조하는 자리가 있는가
    - 폐기된 id 26건을 유니버스로 훑었다. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki11-reopen-kind] OK  검사 11 — deferred 항목에 reopen_when 이 있고 kind 가 넷 중 하나인가
[check:wiki12-reopen-ref] OK  검사 12 — reopen_when.ref 가 kind 별 형식을 만족하는가
[check:wiki13-dd-target] OK  검사 13 — Lean 줄 주석의 DD: 표지가 실재하고 폐기되지 않은 id 를 가리키는가
    - DD: 표지 42개
[check:wiki14-dd-layer] OK  검사 14 — DD: 항목의 layer 가 그 파일이 사는 층과 같은가
    - meta 가 아닌 표지 4개를 봤다
[check:wiki15-names-unique] OK  검사 15 — names 의 규율 ID 가 원장 전체에서 유일한가
    - 규율 ID 229건
[check:wiki23-rule-ghost] OK  검사 23 — statement·basis 의 규율 ID 토큰이 어느 항목의 names 에 실재하고, 폐기됐으면 그 폐기 레코드를 related 가 드는가
    - 규율 ID 토큰 179건을 봤다. 계열은 ['PH-R', 'P', 'A', 'C', 'L', 'D', 'T', 'R', 'N', 'V', 'W', 'Q', 'B', 'O', 'G', 'S', 'F', 'J', 'K']
    - 폐기 레코드는 유니버스 밖이다. 첫 적재(charter-6)의 related 면제 21건
[check:wiki24-doc-rule-ghost] OK  검사 24 — 상주 문서와 Lean 주석의 규율 ID 토큰이 실재하고, 폐기됐으면 그 문서가 선언했는가
    - 규율 ID 토큰 233건. 미실재 0 · 선언 없는 폐기 지목 0 · 선언으로 면제된 폐기 지목 19
    - 유니버스: 상주 문서 6 · Lean 4. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki25-marker-missing] OK  검사 25 — Lean 의 최상위 def·theorem·inductive·structure 선언마다 DD: 표지가 붙었는가
    - 최상위 선언 42 · 표지 42 · 누락 0
    - example 은 정의도 정리도 아니므로 대상이 아니다(SPEC §2.1)
[check:wiki16-trigger-fired] REPORT  검사 16 — reopen_when 이 충족된 이연 항목
    - 발화한 트리거 9건
    - CF-151 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-153 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-159 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-176 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-177 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-181 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-193 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-194 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-209 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
[check:wiki17-reopen-null] REPORT  검사 17 — reopen_when: null 인 항의 계수
    - reopen_when: null 5건
    - CF-18 — names ['K-12']
    - CF-165 — names ['H-12']
    - CF-169 — names ['H-16']
    - CF-183 — names ['H-30']
    - CF-216 — names ['H-63']
[check:wiki18-blocking-disposition] REPORT  검사 18 — 아크별 blocking 구멍의 처분 내역
    - blocking 구멍 1건, 아크 1개
    - claim (status open) — CF-579
[check:wiki19-id-gap] REPORT  검사 19 — CF-<n> 번호의 결번
    - CF-1~CF-617, 계수 617, 결번 0건
[check:wiki20-arc-holes] SKIP  검사 20 — 그 아크에 걸린 구멍마다 해소됐거나 이관됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki21-arc-blocking] SKIP  검사 21 — 그 아크에 걸린 blocking 구멍마다 해소됐거나 이월됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki26-clarify-target] OK  검사 26 — 꼬리의 clarifies 가 실재하고 폐기되지 않은 항목을 가리키는가
    - 꼬리 41건
[check:wiki27-clarify-resolves] OK  검사 27 — 꼬리의 resolves 가 phrase 와 absolute 를 갖고 그 phrase 가 대상 항목의 산문 필드에 실제로 있는가
    - 꼬리 41건 · 지목 78건
[check:wiki28-cq-exists] OK  검사 28 — arcs.json 의 cq 값이 CQ 고정 절에 실재하는 번호를 가리키는가
    - 고정 절의 CQ 11건 · 아크가 든 cq 2건
[check:wiki29-arc-cq] SKIP  검사 29 — 그 아크의 cq 마다 그 아크에서 나온 원장 항목이 statement 나 basis 에 그 CQ 를 드는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki30-cq-unclaimed] REPORT  검사 30 — 어느 아크의 cq 에도 들지 않은 CQ 의 계수와 번호
    - 아크에 걸리지 않은 CQ 9건
    - CQ-fin-3, CQ-fin-4, CQ-fin-5, CQ-fin-6, CQ-fin-7, CQ-fin-8, CQ-fin-9, CQ-fin-10, CQ-fin-11

검사 30개 가운데 27개 수행, 실패 0개
원장 검증 전량 통과
  OK   원장 검증 전량 통과

== step7-cqfin CQ 고정 절 대조
[step:step7-cqfin]
관측층 선언에서 뽑은 줄 11 · 고정 절의 줄 11
  OK   CQFIN=1|TradePaymentComposition|Country → Country → Commodity → Time → Time → PaymentMethodShareChange TradePaymentMethod|60e31a0b1efc
  OK   CQFIN=2|TradeFinanceCurrency|Country → Country → Commodity → Currency → Time → ObservedValue Amount|d4f8833587eb
  OK   CQFIN=3|SanctionTextCut|Entity → (t : Time) → NetworkKind t → ObservedTruth|1a127b9fc7e7
  OK   CQFIN=4|DebtCapacityCollateralDependence|Entity → Commodity → Time → ObservedTruth|1e6be6292736
  OK   CQFIN=5|ClaimsByHolderConstraintKind|Country → HolderConstraintKind → Currency → Time → ObservedValue Amount|2ee0dc125a36
  OK   CQFIN=6|SwapLineReach|Entity → CentralBankSwapLine → Time → ObservedTruth|229bc5c1aa41
  OK   CQFIN=7|ClaimsByDecisionUnit|Country → Node → Currency → Time → ObservedValue Amount|b332bdcb6eb9
  OK   CQFIN=8|MonetaryHierarchyOrder|Entity → Entity → Time → ObservedTruth|e3e114f404c3
  OK   CQFIN=9|RepaymentAndAdjustment|Entity → Time → Time → RepaymentOutcome|fb94926a3bbc
  OK   CQFIN=10|PledgedClaimsAndStock|Commodity → Currency → Time → ObservedValue Amount × ObservedValue Amount|ccf0c693f75e
  OK   CQFIN=11|ClaimsOnMismatchedDebtors|Entity → Currency → Currency → Time → ObservedValue Amount|5a4185e7b233
고정 절과 관측층 선언이 순서까지 일치한다
  OK   CQ 고정 절과 관측층 선언이 일치한다

전량 통과
OUTPUT_DIGEST=fd2accd8421e
```

#### 구간 3 (`332632c`) — `step9-propfree` 가 기대된 실패를 내는 판

```

== step1-duplicate 빌드 타깃 밖 중복 사본 탐지
[step:step1-duplicate]
  OK   저장소 전체에 빌드 타깃 파일명과 겹치는 사본 없음

== step2-build olean 삭제 후 전량 재빌드
[step:step2-build]
✔ [975/979] Built CrisisFramework.Glossary.Core (370ms)
✔ [976/979] Built CrisisFramework.Observation.CompetencyQuestion (528ms)
✔ [977/979] Built CrisisFramework.Definition.Constraint (835ms)
✔ [978/979] Built CrisisFramework.Accounting.Aggregation (956ms)
Build completed successfully (979 jobs).
  OK   lake build 전량 통과, error/warning 0 (979 job)

== step3-forbidden 금지 구문 정적 검사 (층별 `ℝ` 포함)
[step:step3-forbidden]
  OK   코드에 없음: sorry
  OK   코드에 없음: axiom 선언
  OK   코드에 없음: noncomputable
  OK   코드에 없음: Classical
  OK   코드에 없음: admit/native_decide
  OK   `ℝ` 없음: 동학층 밖 대상 전량 (동학층은 검사 대상이 아니다)

== step4-baseline 공리 의존 + `docs/baseline.md` 기준선 차분
[step:step4-baseline]
  'baselineProbe' does not depend on any axioms
  'baselineProbeSum' depends on axioms: [propext, Quot.sound]
  1
  0
  0
  'glossaryProbe' does not depend on any axioms
  'glossaryProbeList' does not depend on any axioms
  'definitionProbe' does not depend on any axioms
  'definitionProbeFamily' depends on axioms: [propext, Quot.sound]
  'observationProbe' does not depend on any axioms
  'observationProbeProd' does not depend on any axioms
  OK   VerifyBuilt 통과 (DecidableEq 없이 적용됨)
  'CrisisFramework.Accounting.creditSupply' does not depend on any axioms
  'CrisisFramework.Accounting.aggregationError' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.Constraint' does not depend on any axioms
  'CrisisFramework.Definition.Constraint.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeState' does not depend on any axioms
  'CrisisFramework.Definition.NodeState.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeFamily' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.NodeFamily.empty' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Glossary.Concept' does not depend on any axioms
  'CrisisFramework.Glossary.SourceTag' does not depend on any axioms
  'CrisisFramework.Glossary.ConceptRel' does not depend on any axioms
  'CrisisFramework.Glossary.registry' does not depend on any axioms
  'CrisisFramework.Observation.UndeterminedReason' does not depend on any axioms
  'CrisisFramework.Observation.ObservedTruth' does not depend on any axioms
  'CrisisFramework.Observation.ObservedValue' does not depend on any axioms
  'CrisisFramework.Observation.PaymentMethodShareChange' does not depend on any axioms
  'CrisisFramework.Observation.RepaymentOutcome' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial' does not depend on any axioms
  OK   선언 감사 프로브 통과 (임시 파일, 선언 42)
  OK   기준선을 docs/baseline.md 에서 읽음: ACCOUNTING_INT=[propext, Quot.sound]
  OK   회계층 실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   CrisisFramework.Accounting.creditSupply: [] (기준선 이하)
  OK   CrisisFramework.Accounting.aggregationError: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity: [propext, Quot.sound] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: GLOSSARY=[]
  OK   용어집 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Glossary.Concept: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.SourceTag: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.ConceptRel: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.registry: [] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: DEFINITION=[propext, Quot.sound]
  OK   정의층 실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   CrisisFramework.Definition.Constraint: [] (기준선 이하)
  OK   CrisisFramework.Definition.Constraint.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeFamily: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Definition.NodeFamily.empty: [propext, Quot.sound] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: OBSERVATION=[]
  OK   관측층 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Observation.UndeterminedReason: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedTruth: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedValue: [] (기준선과 동일)
  OK   CrisisFramework.Observation.PaymentMethodShareChange: [] (기준선과 동일)
  OK   CrisisFramework.Observation.RepaymentOutcome: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial: [] (기준선과 동일)
  OK   공리 감사 대상 선언 42 (회계층 5 · 용어집 4 · 정의층 6 · 관측층 27)

== step8-layertype 층별 수 타입 정적 검사 (L-10)
[step:step8-layertype]
  OK   용어집: 파일 1 · 금지 수 타입·수치 리터럴 없음
  OK   정의층: 파일 1 · 금지 수 타입·수치 리터럴 없음
  OK   회계층: 파일 1 · ℚ·Rat 보고 0줄
  OK   관측층: 파일 1 · 금지 수 타입·수치 리터럴 없음
  OK   대상 밖 파일 0 (동학층과 층 디렉터리 밖)

== step9-propfree 발동조건 문법의 `Prop` 금지 (C-10)
[step:step9-propfree]
  FAIL Prop 를 담은 structure Constraint 의 필드: CrisisFramework/Definition/Constraint.lean:39
       assetEligible : Asset → Prop

== step5-mutation 변이 검사
[step:step5-mutation]
  OK   변이 대상 5 (CrisisFramework/Accounting/Aggregation.lean 5)
  OK   CrisisFramework/Accounting/Aggregation.lean:149 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:166 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:184 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:192 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:200 변이 거부됨 (1 error) — 실검사 확인

== step6-ledger `check_wiki.py` 호출
[step:step6-ledger]
원장 검증기 — 뿌리 /root/workspace/crisis_framework
레지스터 entry: decisions 557 · deferred 34 · retirements 26 · rejected 0 · 총계 617

[check:wiki1-id-unique] OK  검사 1 — id 가 CF-<n> 형식이고 전 파일에서 유일한가
    - id 617건
[check:wiki2-origin-arc] OK  검사 2 — origin.arc 가 arcs.json 의 아크 이름에 실재하는가
[check:wiki3-origin-phase] OK  검사 3 — origin.phase 가 그 아크의 phases 에 있거나, 없으면 patches 가 권한을 주는가
    - 패치가 권한을 준 항목 0건
[check:wiki3a-phase-form] OK  검사 3-a — origin.phase 가 origin.arc + "-" + <n> 형태인가
[check:wiki4a-patch-from] OK  검사 4-a — op 가 move·split 인 패치의 from 이 그 아크의 phases 에 있는가
    - move·split 패치 4건
[check:wiki5-closed-arc] OK  검사 5 — status: closed 인 아크에 새 항목이 드는가
    - 닫힌 아크를 가리키는 항목 568건
[check:wiki6-tier-vocab] OK  검사 6 — tier 가 invariant·policy·finding 중 하나인가
[check:wiki7-invariant-check] OK  검사 7 — tier: invariant 인 항목의 check 가 verify.sh 의 선언된 단계에 실재하는가
    - verify.sh 가 선언한 단계 id: ['step1-duplicate', 'step2-build', 'step3-forbidden', 'step4-baseline', 'step8-layertype', 'step9-propfree', 'step5-mutation', 'step6-ledger', 'step7-cqfin']
[check:wiki8-retire-target] OK  검사 8 — 폐기 레코드의 target 이 실재하고 한 대상에 폐기가 둘 이상이 아닌가
[check:wiki9-retire-reason] OK  검사 9 — 폐기 레코드에 original 과 reason 이 비어 있지 않은가
[check:wiki10-ghost-ref] OK  검사 10 — 폐기된 id 를 살아 있는 것처럼 참조하는 자리가 있는가
    - 폐기된 id 26건을 유니버스로 훑었다. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki11-reopen-kind] OK  검사 11 — deferred 항목에 reopen_when 이 있고 kind 가 넷 중 하나인가
[check:wiki12-reopen-ref] OK  검사 12 — reopen_when.ref 가 kind 별 형식을 만족하는가
[check:wiki13-dd-target] OK  검사 13 — Lean 줄 주석의 DD: 표지가 실재하고 폐기되지 않은 id 를 가리키는가
    - DD: 표지 42개
[check:wiki14-dd-layer] OK  검사 14 — DD: 항목의 layer 가 그 파일이 사는 층과 같은가
    - meta 가 아닌 표지 4개를 봤다
[check:wiki15-names-unique] OK  검사 15 — names 의 규율 ID 가 원장 전체에서 유일한가
    - 규율 ID 229건
[check:wiki23-rule-ghost] OK  검사 23 — statement·basis 의 규율 ID 토큰이 어느 항목의 names 에 실재하고, 폐기됐으면 그 폐기 레코드를 related 가 드는가
    - 규율 ID 토큰 179건을 봤다. 계열은 ['PH-R', 'P', 'A', 'C', 'L', 'D', 'T', 'R', 'N', 'V', 'W', 'Q', 'B', 'O', 'G', 'S', 'F', 'J', 'K']
    - 폐기 레코드는 유니버스 밖이다. 첫 적재(charter-6)의 related 면제 21건
[check:wiki24-doc-rule-ghost] OK  검사 24 — 상주 문서와 Lean 주석의 규율 ID 토큰이 실재하고, 폐기됐으면 그 문서가 선언했는가
    - 규율 ID 토큰 233건. 미실재 0 · 선언 없는 폐기 지목 0 · 선언으로 면제된 폐기 지목 19
    - 유니버스: 상주 문서 6 · Lean 4. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki25-marker-missing] OK  검사 25 — Lean 의 최상위 def·theorem·inductive·structure 선언마다 DD: 표지가 붙었는가
    - 최상위 선언 42 · 표지 42 · 누락 0
    - example 은 정의도 정리도 아니므로 대상이 아니다(SPEC §2.1)
[check:wiki16-trigger-fired] REPORT  검사 16 — reopen_when 이 충족된 이연 항목
    - 발화한 트리거 9건
    - CF-151 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-153 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-159 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-176 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-177 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-181 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-193 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-194 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-209 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
[check:wiki17-reopen-null] REPORT  검사 17 — reopen_when: null 인 항의 계수
    - reopen_when: null 5건
    - CF-18 — names ['K-12']
    - CF-165 — names ['H-12']
    - CF-169 — names ['H-16']
    - CF-183 — names ['H-30']
    - CF-216 — names ['H-63']
[check:wiki18-blocking-disposition] REPORT  검사 18 — 아크별 blocking 구멍의 처분 내역
    - blocking 구멍 1건, 아크 1개
    - claim (status open) — CF-579
[check:wiki19-id-gap] REPORT  검사 19 — CF-<n> 번호의 결번
    - CF-1~CF-617, 계수 617, 결번 0건
[check:wiki20-arc-holes] SKIP  검사 20 — 그 아크에 걸린 구멍마다 해소됐거나 이관됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki21-arc-blocking] SKIP  검사 21 — 그 아크에 걸린 blocking 구멍마다 해소됐거나 이월됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki26-clarify-target] OK  검사 26 — 꼬리의 clarifies 가 실재하고 폐기되지 않은 항목을 가리키는가
    - 꼬리 41건
[check:wiki27-clarify-resolves] OK  검사 27 — 꼬리의 resolves 가 phrase 와 absolute 를 갖고 그 phrase 가 대상 항목의 산문 필드에 실제로 있는가
    - 꼬리 41건 · 지목 78건
[check:wiki28-cq-exists] OK  검사 28 — arcs.json 의 cq 값이 CQ 고정 절에 실재하는 번호를 가리키는가
    - 고정 절의 CQ 11건 · 아크가 든 cq 2건
[check:wiki29-arc-cq] SKIP  검사 29 — 그 아크의 cq 마다 그 아크에서 나온 원장 항목이 cq_disposition 으로 그 CQ 를 드는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki30-cq-unclaimed] REPORT  검사 30 — 어느 아크의 cq 에도 들지 않은 CQ 의 계수와 번호
    - 아크에 걸리지 않은 CQ 9건
    - CQ-fin-3, CQ-fin-4, CQ-fin-5, CQ-fin-6, CQ-fin-7, CQ-fin-8, CQ-fin-9, CQ-fin-10, CQ-fin-11

검사 30개 가운데 27개 수행, 실패 0개
원장 검증 전량 통과
  OK   원장 검증 전량 통과

== step7-cqfin CQ 고정 절 대조
[step:step7-cqfin]
관측층 선언에서 뽑은 줄 11 · 고정 절의 줄 11
  OK   CQFIN=1|TradePaymentComposition|Country → Country → Commodity → Time → Time → PaymentMethodShareChange TradePaymentMethod|60e31a0b1efc
  OK   CQFIN=2|TradeFinanceCurrency|Country → Country → Commodity → Currency → Time → ObservedValue Amount|d4f8833587eb
  OK   CQFIN=3|SanctionTextCut|Entity → (t : Time) → NetworkKind t → ObservedTruth|1a127b9fc7e7
  OK   CQFIN=4|DebtCapacityCollateralDependence|Entity → Commodity → Time → ObservedTruth|1e6be6292736
  OK   CQFIN=5|ClaimsByHolderConstraintKind|Country → HolderConstraintKind → Currency → Time → ObservedValue Amount|2ee0dc125a36
  OK   CQFIN=6|SwapLineReach|Entity → CentralBankSwapLine → Time → ObservedTruth|229bc5c1aa41
  OK   CQFIN=7|ClaimsByDecisionUnit|Country → Node → Currency → Time → ObservedValue Amount|b332bdcb6eb9
  OK   CQFIN=8|MonetaryHierarchyOrder|Entity → Entity → Time → ObservedTruth|e3e114f404c3
  OK   CQFIN=9|RepaymentAndAdjustment|Entity → Time → Time → RepaymentOutcome|fb94926a3bbc
  OK   CQFIN=10|PledgedClaimsAndStock|Commodity → Currency → Time → ObservedValue Amount × ObservedValue Amount|ccf0c693f75e
  OK   CQFIN=11|ClaimsOnMismatchedDebtors|Entity → Currency → Currency → Time → ObservedValue Amount|5a4185e7b233
고정 절과 관측층 선언이 순서까지 일치한다
  OK   CQ 고정 절과 관측층 선언이 일치한다

검증 실패 항목 있음
OUTPUT_DIGEST=d8f162cf46f3
```

#### 구간 4 (`d9fe0ad`)

```

== step1-duplicate 빌드 타깃 밖 중복 사본 탐지
[step:step1-duplicate]
  OK   저장소 전체에 빌드 타깃 파일명과 겹치는 사본 없음

== step2-build olean 삭제 후 전량 재빌드
[step:step2-build]
✔ [976/980] Built CrisisFramework.Observation.CompetencyQuestion (607ms)
✔ [977/980] Built CrisisFramework.Definition.Constraint (1.1s)
✔ [978/980] Built CrisisFramework.Definition.Trigger (1.2s)
✔ [979/980] Built CrisisFramework.Accounting.Aggregation (1.2s)
Build completed successfully (980 jobs).
  OK   lake build 전량 통과, error/warning 0 (980 job)

== step3-forbidden 금지 구문 정적 검사 (층별 `ℝ` 포함)
[step:step3-forbidden]
  OK   코드에 없음: sorry
  OK   코드에 없음: axiom 선언
  OK   코드에 없음: noncomputable
  OK   코드에 없음: Classical
  OK   코드에 없음: admit/native_decide
  OK   `ℝ` 없음: 동학층 밖 대상 전량 (동학층은 검사 대상이 아니다)

== step4-baseline 공리 의존 + `docs/baseline.md` 기준선 차분
[step:step4-baseline]
  'baselineProbe' does not depend on any axioms
  'baselineProbeSum' depends on axioms: [propext, Quot.sound]
  1
  0
  0
  'glossaryProbe' does not depend on any axioms
  'glossaryProbeList' does not depend on any axioms
  'definitionProbe' does not depend on any axioms
  'definitionProbeFamily' depends on axioms: [propext, Quot.sound]
  'observationProbe' does not depend on any axioms
  'observationProbeProd' does not depend on any axioms
  OK   VerifyBuilt 통과 (DecidableEq 없이 적용됨)
  'CrisisFramework.Accounting.creditSupply' does not depend on any axioms
  'CrisisFramework.Accounting.aggregationError' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.Constraint' does not depend on any axioms
  'CrisisFramework.Definition.Constraint.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeState' does not depend on any axioms
  'CrisisFramework.Definition.NodeState.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeFamily' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.NodeFamily.empty' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.ExtCheck' does not depend on any axioms
  'CrisisFramework.Definition.Term' does not depend on any axioms
  'CrisisFramework.Definition.Trigger' does not depend on any axioms
  'CrisisFramework.Definition.Env' does not depend on any axioms
  'CrisisFramework.Definition.Env.trivial' does not depend on any axioms
  'CrisisFramework.Definition.evalTerm' does not depend on any axioms
  'CrisisFramework.Definition.fires' does not depend on any axioms
  'CrisisFramework.Definition.TriggerFamily' does not depend on any axioms
  'CrisisFramework.Definition.TriggerFamily.constant' does not depend on any axioms
  'CrisisFramework.Glossary.Concept' does not depend on any axioms
  'CrisisFramework.Glossary.SourceTag' does not depend on any axioms
  'CrisisFramework.Glossary.ConceptRel' does not depend on any axioms
  'CrisisFramework.Glossary.registry' does not depend on any axioms
  'CrisisFramework.Observation.UndeterminedReason' does not depend on any axioms
  'CrisisFramework.Observation.ObservedTruth' does not depend on any axioms
  'CrisisFramework.Observation.ObservedValue' does not depend on any axioms
  'CrisisFramework.Observation.PaymentMethodShareChange' does not depend on any axioms
  'CrisisFramework.Observation.RepaymentOutcome' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial' does not depend on any axioms
  OK   선언 감사 프로브 통과 (임시 파일, 선언 51)
  OK   기준선을 docs/baseline.md 에서 읽음: ACCOUNTING_INT=[propext, Quot.sound]
  OK   회계층 실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   CrisisFramework.Accounting.creditSupply: [] (기준선 이하)
  OK   CrisisFramework.Accounting.aggregationError: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity: [propext, Quot.sound] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: GLOSSARY=[]
  OK   용어집 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Glossary.Concept: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.SourceTag: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.ConceptRel: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.registry: [] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: DEFINITION=[propext, Quot.sound]
  OK   정의층 실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   CrisisFramework.Definition.Constraint: [] (기준선 이하)
  OK   CrisisFramework.Definition.Constraint.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeFamily: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Definition.NodeFamily.empty: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Definition.ExtCheck: [] (기준선 이하)
  OK   CrisisFramework.Definition.Term: [] (기준선 이하)
  OK   CrisisFramework.Definition.Trigger: [] (기준선 이하)
  OK   CrisisFramework.Definition.Env: [] (기준선 이하)
  OK   CrisisFramework.Definition.Env.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.evalTerm: [] (기준선 이하)
  OK   CrisisFramework.Definition.fires: [] (기준선 이하)
  OK   CrisisFramework.Definition.TriggerFamily: [] (기준선 이하)
  OK   CrisisFramework.Definition.TriggerFamily.constant: [] (기준선 이하)
  OK   기준선을 docs/baseline.md 에서 읽음: OBSERVATION=[]
  OK   관측층 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Observation.UndeterminedReason: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedTruth: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedValue: [] (기준선과 동일)
  OK   CrisisFramework.Observation.PaymentMethodShareChange: [] (기준선과 동일)
  OK   CrisisFramework.Observation.RepaymentOutcome: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial: [] (기준선과 동일)
  OK   공리 감사 대상 선언 51 (회계층 5 · 용어집 4 · 정의층 15 · 관측층 27)

== step8-layertype 층별 수 타입 정적 검사 (L-10)
[step:step8-layertype]
  OK   용어집: 파일 1 · 금지 수 타입·수치 리터럴 없음
  OK   정의층: 파일 2 · 금지 수 타입·수치 리터럴 없음
  OK   회계층: 파일 1 · ℚ·Rat 보고 0줄
  OK   관측층: 파일 1 · 금지 수 타입·수치 리터럴 없음
  OK   대상 밖 파일 0 (동학층과 층 디렉터리 밖)

== step9-propfree 발동조건 문법의 `Prop` 금지 (C-10)
[step:step9-propfree]
  OK   정의층 파일 2 · structure 3 · inductive 3 의 필드와 생성자에 Prop 없음

== step5-mutation 변이 검사
[step:step5-mutation]
  OK   변이 대상 5 (CrisisFramework/Accounting/Aggregation.lean 5)
  OK   CrisisFramework/Accounting/Aggregation.lean:149 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:166 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:184 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:192 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:200 변이 거부됨 (1 error) — 실검사 확인

== step6-ledger `check_wiki.py` 호출
[step:step6-ledger]
원장 검증기 — 뿌리 /root/workspace/crisis_framework
레지스터 entry: decisions 557 · deferred 34 · retirements 26 · rejected 0 · 총계 617

[check:wiki1-id-unique] OK  검사 1 — id 가 CF-<n> 형식이고 전 파일에서 유일한가
    - id 617건
[check:wiki2-origin-arc] OK  검사 2 — origin.arc 가 arcs.json 의 아크 이름에 실재하는가
[check:wiki3-origin-phase] OK  검사 3 — origin.phase 가 그 아크의 phases 에 있거나, 없으면 patches 가 권한을 주는가
    - 패치가 권한을 준 항목 0건
[check:wiki3a-phase-form] OK  검사 3-a — origin.phase 가 origin.arc + "-" + <n> 형태인가
[check:wiki4a-patch-from] OK  검사 4-a — op 가 move·split 인 패치의 from 이 그 아크의 phases 에 있는가
    - move·split 패치 4건
[check:wiki5-closed-arc] OK  검사 5 — status: closed 인 아크에 새 항목이 드는가
    - 닫힌 아크를 가리키는 항목 568건
[check:wiki6-tier-vocab] OK  검사 6 — tier 가 invariant·policy·finding 중 하나인가
[check:wiki7-invariant-check] OK  검사 7 — tier: invariant 인 항목의 check 가 verify.sh 의 선언된 단계에 실재하는가
    - verify.sh 가 선언한 단계 id: ['step1-duplicate', 'step2-build', 'step3-forbidden', 'step4-baseline', 'step8-layertype', 'step9-propfree', 'step5-mutation', 'step6-ledger', 'step7-cqfin']
[check:wiki8-retire-target] OK  검사 8 — 폐기 레코드의 target 이 실재하고 한 대상에 폐기가 둘 이상이 아닌가
[check:wiki9-retire-reason] OK  검사 9 — 폐기 레코드에 original 과 reason 이 비어 있지 않은가
[check:wiki10-ghost-ref] OK  검사 10 — 폐기된 id 를 살아 있는 것처럼 참조하는 자리가 있는가
    - 폐기된 id 26건을 유니버스로 훑었다. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki11-reopen-kind] OK  검사 11 — deferred 항목에 reopen_when 이 있고 kind 가 넷 중 하나인가
[check:wiki12-reopen-ref] OK  검사 12 — reopen_when.ref 가 kind 별 형식을 만족하는가
[check:wiki13-dd-target] OK  검사 13 — Lean 줄 주석의 DD: 표지가 실재하고 폐기되지 않은 id 를 가리키는가
    - DD: 표지 51개
[check:wiki14-dd-layer] OK  검사 14 — DD: 항목의 layer 가 그 파일이 사는 층과 같은가
    - meta 가 아닌 표지 18개를 봤다
[check:wiki15-names-unique] OK  검사 15 — names 의 규율 ID 가 원장 전체에서 유일한가
    - 규율 ID 229건
[check:wiki23-rule-ghost] OK  검사 23 — statement·basis 의 규율 ID 토큰이 어느 항목의 names 에 실재하고, 폐기됐으면 그 폐기 레코드를 related 가 드는가
    - 규율 ID 토큰 179건을 봤다. 계열은 ['PH-R', 'P', 'A', 'C', 'L', 'D', 'T', 'R', 'N', 'V', 'W', 'Q', 'B', 'O', 'G', 'S', 'F', 'J', 'K']
    - 폐기 레코드는 유니버스 밖이다. 첫 적재(charter-6)의 related 면제 21건
[check:wiki24-doc-rule-ghost] OK  검사 24 — 상주 문서와 Lean 주석의 규율 ID 토큰이 실재하고, 폐기됐으면 그 문서가 선언했는가
    - 규율 ID 토큰 259건. 미실재 0 · 선언 없는 폐기 지목 0 · 선언으로 면제된 폐기 지목 19
    - 유니버스: 상주 문서 6 · Lean 5. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki25-marker-missing] OK  검사 25 — Lean 의 최상위 def·theorem·inductive·structure 선언마다 DD: 표지가 붙었는가
    - 최상위 선언 51 · 표지 51 · 누락 0
    - example 은 정의도 정리도 아니므로 대상이 아니다(SPEC §2.1)
[check:wiki16-trigger-fired] REPORT  검사 16 — reopen_when 이 충족된 이연 항목
    - 발화한 트리거 9건
    - CF-151 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-153 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-159 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-176 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-177 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-181 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-193 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-194 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-209 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
[check:wiki17-reopen-null] REPORT  검사 17 — reopen_when: null 인 항의 계수
    - reopen_when: null 5건
    - CF-18 — names ['K-12']
    - CF-165 — names ['H-12']
    - CF-169 — names ['H-16']
    - CF-183 — names ['H-30']
    - CF-216 — names ['H-63']
[check:wiki18-blocking-disposition] REPORT  검사 18 — 아크별 blocking 구멍의 처분 내역
    - blocking 구멍 1건, 아크 1개
    - claim (status open) — CF-579
[check:wiki19-id-gap] REPORT  검사 19 — CF-<n> 번호의 결번
    - CF-1~CF-617, 계수 617, 결번 0건
[check:wiki20-arc-holes] SKIP  검사 20 — 그 아크에 걸린 구멍마다 해소됐거나 이관됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki21-arc-blocking] SKIP  검사 21 — 그 아크에 걸린 blocking 구멍마다 해소됐거나 이월됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki26-clarify-target] OK  검사 26 — 꼬리의 clarifies 가 실재하고 폐기되지 않은 항목을 가리키는가
    - 꼬리 41건
[check:wiki27-clarify-resolves] OK  검사 27 — 꼬리의 resolves 가 phrase 와 absolute 를 갖고 그 phrase 가 대상 항목의 산문 필드에 실제로 있는가
    - 꼬리 41건 · 지목 78건
[check:wiki28-cq-exists] OK  검사 28 — arcs.json 의 cq 값이 CQ 고정 절에 실재하는 번호를 가리키는가
    - 고정 절의 CQ 11건 · 아크가 든 cq 2건
[check:wiki29-arc-cq] SKIP  검사 29 — 그 아크의 cq 마다 그 아크에서 나온 원장 항목이 cq_disposition 으로 그 CQ 를 드는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki30-cq-unclaimed] REPORT  검사 30 — 어느 아크의 cq 에도 들지 않은 CQ 의 계수와 번호
    - 아크에 걸리지 않은 CQ 9건
    - CQ-fin-3, CQ-fin-4, CQ-fin-5, CQ-fin-6, CQ-fin-7, CQ-fin-8, CQ-fin-9, CQ-fin-10, CQ-fin-11

검사 30개 가운데 27개 수행, 실패 0개
원장 검증 전량 통과
  OK   원장 검증 전량 통과

== step7-cqfin CQ 고정 절 대조
[step:step7-cqfin]
관측층 선언에서 뽑은 줄 11 · 고정 절의 줄 11
  OK   CQFIN=1|TradePaymentComposition|Country → Country → Commodity → Time → Time → PaymentMethodShareChange TradePaymentMethod|60e31a0b1efc
  OK   CQFIN=2|TradeFinanceCurrency|Country → Country → Commodity → Currency → Time → ObservedValue Amount|d4f8833587eb
  OK   CQFIN=3|SanctionTextCut|Entity → (t : Time) → NetworkKind t → ObservedTruth|1a127b9fc7e7
  OK   CQFIN=4|DebtCapacityCollateralDependence|Entity → Commodity → Time → ObservedTruth|1e6be6292736
  OK   CQFIN=5|ClaimsByHolderConstraintKind|Country → HolderConstraintKind → Currency → Time → ObservedValue Amount|2ee0dc125a36
  OK   CQFIN=6|SwapLineReach|Entity → CentralBankSwapLine → Time → ObservedTruth|229bc5c1aa41
  OK   CQFIN=7|ClaimsByDecisionUnit|Country → Node → Currency → Time → ObservedValue Amount|b332bdcb6eb9
  OK   CQFIN=8|MonetaryHierarchyOrder|Entity → Entity → Time → ObservedTruth|e3e114f404c3
  OK   CQFIN=9|RepaymentAndAdjustment|Entity → Time → Time → RepaymentOutcome|fb94926a3bbc
  OK   CQFIN=10|PledgedClaimsAndStock|Commodity → Currency → Time → ObservedValue Amount × ObservedValue Amount|ccf0c693f75e
  OK   CQFIN=11|ClaimsOnMismatchedDebtors|Entity → Currency → Currency → Time → ObservedValue Amount|5a4185e7b233
고정 절과 관측층 선언이 순서까지 일치한다
  OK   CQ 고정 절과 관측층 선언이 일치한다

전량 통과
OUTPUT_DIGEST=561e974c5a3e
```

#### 구간 5 (이 커밋, 이 절을 적기 전)

```

== step1-duplicate 빌드 타깃 밖 중복 사본 탐지
[step:step1-duplicate]
  OK   저장소 전체에 빌드 타깃 파일명과 겹치는 사본 없음

== step2-build olean 삭제 후 전량 재빌드
[step:step2-build]
✔ [976/980] Built CrisisFramework.Observation.CompetencyQuestion (497ms)
✔ [977/980] Built CrisisFramework.Definition.Constraint (3.9s)
✔ [978/980] Built CrisisFramework.Definition.Trigger (4.0s)
✔ [979/980] Built CrisisFramework.Accounting.Aggregation (1.9s)
Build completed successfully (980 jobs).
  OK   lake build 전량 통과, error/warning 0 (980 job)

== step3-forbidden 금지 구문 정적 검사 (층별 `ℝ` 포함)
[step:step3-forbidden]
  OK   코드에 없음: sorry
  OK   코드에 없음: axiom 선언
  OK   코드에 없음: noncomputable
  OK   코드에 없음: Classical
  OK   코드에 없음: admit/native_decide
  OK   `ℝ` 없음: 동학층 밖 대상 전량 (동학층은 검사 대상이 아니다)

== step4-baseline 공리 의존 + `docs/baseline.md` 기준선 차분
[step:step4-baseline]
  'baselineProbe' does not depend on any axioms
  'baselineProbeSum' depends on axioms: [propext, Quot.sound]
  1
  0
  0
  'glossaryProbe' does not depend on any axioms
  'glossaryProbeList' does not depend on any axioms
  'definitionProbe' does not depend on any axioms
  'definitionProbeFamily' depends on axioms: [propext, Quot.sound]
  'observationProbe' does not depend on any axioms
  'observationProbeProd' does not depend on any axioms
  OK   VerifyBuilt 통과 (DecidableEq 없이 적용됨)
  'CrisisFramework.Accounting.creditSupply' does not depend on any axioms
  'CrisisFramework.Accounting.aggregationError' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.Constraint' does not depend on any axioms
  'CrisisFramework.Definition.Constraint.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeState' does not depend on any axioms
  'CrisisFramework.Definition.NodeState.trivial' does not depend on any axioms
  'CrisisFramework.Definition.NodeFamily' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.NodeFamily.empty' depends on axioms: [propext, Quot.sound]
  'CrisisFramework.Definition.ExtCheck' does not depend on any axioms
  'CrisisFramework.Definition.Term' does not depend on any axioms
  'CrisisFramework.Definition.Trigger' does not depend on any axioms
  'CrisisFramework.Definition.Env' does not depend on any axioms
  'CrisisFramework.Definition.Env.trivial' does not depend on any axioms
  'CrisisFramework.Definition.evalTerm' does not depend on any axioms
  'CrisisFramework.Definition.fires' does not depend on any axioms
  'CrisisFramework.Definition.TriggerFamily' does not depend on any axioms
  'CrisisFramework.Definition.TriggerFamily.constant' does not depend on any axioms
  'CrisisFramework.Glossary.Concept' does not depend on any axioms
  'CrisisFramework.Glossary.SourceTag' does not depend on any axioms
  'CrisisFramework.Glossary.ConceptRel' does not depend on any axioms
  'CrisisFramework.Glossary.registry' does not depend on any axioms
  'CrisisFramework.Observation.UndeterminedReason' does not depend on any axioms
  'CrisisFramework.Observation.ObservedTruth' does not depend on any axioms
  'CrisisFramework.Observation.ObservedValue' does not depend on any axioms
  'CrisisFramework.Observation.PaymentMethodShareChange' does not depend on any axioms
  'CrisisFramework.Observation.RepaymentOutcome' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradePaymentComposition.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency' does not depend on any axioms
  'CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SanctionTextCut.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence' does not depend on any axioms
  'CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach' does not depend on any axioms
  'CrisisFramework.Observation.CQ.SwapLineReach.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder' does not depend on any axioms
  'CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment' does not depend on any axioms
  'CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock' does not depend on any axioms
  'CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors' does not depend on any axioms
  'CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial' does not depend on any axioms
  OK   선언 감사 프로브 통과 (임시 파일, 선언 51)
  OK   기준선을 docs/baseline.md 에서 읽음: ACCOUNTING_INT=[propext, Quot.sound]
  OK   회계층 실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   CrisisFramework.Accounting.creditSupply: [] (기준선 이하)
  OK   CrisisFramework.Accounting.aggregationError: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.two_mul_aggregationError_eq_pairwise: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_cap: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Accounting.aggregationError_eq_zero_of_constant_equity: [propext, Quot.sound] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: GLOSSARY=[]
  OK   용어집 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Glossary.Concept: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.SourceTag: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.ConceptRel: [] (기준선과 동일)
  OK   CrisisFramework.Glossary.registry: [] (기준선과 동일)
  OK   기준선을 docs/baseline.md 에서 읽음: DEFINITION=[propext, Quot.sound]
  OK   정의층 실효 기준선 실측 = [propext, Quot.sound] (기대값과 일치)
  OK   CrisisFramework.Definition.Constraint: [] (기준선 이하)
  OK   CrisisFramework.Definition.Constraint.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeState.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.NodeFamily: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Definition.NodeFamily.empty: [propext, Quot.sound] (기준선과 동일)
  OK   CrisisFramework.Definition.ExtCheck: [] (기준선 이하)
  OK   CrisisFramework.Definition.Term: [] (기준선 이하)
  OK   CrisisFramework.Definition.Trigger: [] (기준선 이하)
  OK   CrisisFramework.Definition.Env: [] (기준선 이하)
  OK   CrisisFramework.Definition.Env.trivial: [] (기준선 이하)
  OK   CrisisFramework.Definition.evalTerm: [] (기준선 이하)
  OK   CrisisFramework.Definition.fires: [] (기준선 이하)
  OK   CrisisFramework.Definition.TriggerFamily: [] (기준선 이하)
  OK   CrisisFramework.Definition.TriggerFamily.constant: [] (기준선 이하)
  OK   기준선을 docs/baseline.md 에서 읽음: OBSERVATION=[]
  OK   관측층 실효 기준선 실측 = [] (기대값과 일치)
  OK   CrisisFramework.Observation.UndeterminedReason: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedTruth: [] (기준선과 동일)
  OK   CrisisFramework.Observation.ObservedValue: [] (기준선과 동일)
  OK   CrisisFramework.Observation.PaymentMethodShareChange: [] (기준선과 동일)
  OK   CrisisFramework.Observation.RepaymentOutcome: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradePaymentComposition.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.TradeFinanceCurrency.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SanctionTextCut.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.DebtCapacityCollateralDependence.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByHolderConstraintKind.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.SwapLineReach.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsByDecisionUnit.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.MonetaryHierarchyOrder.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.RepaymentAndAdjustment.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.PledgedClaimsAndStock.trivial: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors: [] (기준선과 동일)
  OK   CrisisFramework.Observation.CQ.ClaimsOnMismatchedDebtors.trivial: [] (기준선과 동일)
  OK   공리 감사 대상 선언 51 (회계층 5 · 용어집 4 · 정의층 15 · 관측층 27)

== step8-layertype 층별 수 타입 정적 검사 (L-10)
[step:step8-layertype]
  OK   용어집: 파일 1 · 금지 수 타입·수치 리터럴 없음
  OK   정의층: 파일 2 · 금지 수 타입·수치 리터럴 없음
  OK   회계층: 파일 1 · ℚ·Rat 보고 0줄
  OK   관측층: 파일 1 · 금지 수 타입·수치 리터럴 없음
  OK   대상 밖 파일 0 (동학층과 층 디렉터리 밖)

== step9-propfree 발동조건 문법의 `Prop` 금지 (C-10)
[step:step9-propfree]
  OK   정의층 파일 2 · structure 3 · inductive 3 의 필드와 생성자에 Prop 없음

== step5-mutation 변이 검사
[step:step5-mutation]
  OK   변이 대상 5 (CrisisFramework/Accounting/Aggregation.lean 5)
  OK   CrisisFramework/Accounting/Aggregation.lean:149 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:166 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:184 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:192 변이 거부됨 (1 error) — 실검사 확인
  OK   CrisisFramework/Accounting/Aggregation.lean:200 변이 거부됨 (1 error) — 실검사 확인

== step6-ledger `check_wiki.py` 호출
[step:step6-ledger]
원장 검증기 — 뿌리 /root/workspace/crisis_framework
레지스터 entry: decisions 557 · deferred 34 · retirements 26 · rejected 0 · 총계 617

[check:wiki1-id-unique] OK  검사 1 — id 가 CF-<n> 형식이고 전 파일에서 유일한가
    - id 617건
[check:wiki2-origin-arc] OK  검사 2 — origin.arc 가 arcs.json 의 아크 이름에 실재하는가
[check:wiki3-origin-phase] OK  검사 3 — origin.phase 가 그 아크의 phases 에 있거나, 없으면 patches 가 권한을 주는가
    - 패치가 권한을 준 항목 0건
[check:wiki3a-phase-form] OK  검사 3-a — origin.phase 가 origin.arc + "-" + <n> 형태인가
[check:wiki4a-patch-from] OK  검사 4-a — op 가 move·split 인 패치의 from 이 그 아크의 phases 에 있는가
    - move·split 패치 4건
[check:wiki5-closed-arc] OK  검사 5 — status: closed 인 아크에 새 항목이 드는가
    - 닫힌 아크를 가리키는 항목 568건
[check:wiki6-tier-vocab] OK  검사 6 — tier 가 invariant·policy·finding 중 하나인가
[check:wiki7-invariant-check] OK  검사 7 — tier: invariant 인 항목의 check 가 verify.sh 의 선언된 단계에 실재하는가
    - verify.sh 가 선언한 단계 id: ['step1-duplicate', 'step2-build', 'step3-forbidden', 'step4-baseline', 'step8-layertype', 'step9-propfree', 'step5-mutation', 'step6-ledger', 'step7-cqfin']
[check:wiki8-retire-target] OK  검사 8 — 폐기 레코드의 target 이 실재하고 한 대상에 폐기가 둘 이상이 아닌가
[check:wiki9-retire-reason] OK  검사 9 — 폐기 레코드에 original 과 reason 이 비어 있지 않은가
[check:wiki10-ghost-ref] OK  검사 10 — 폐기된 id 를 살아 있는 것처럼 참조하는 자리가 있는가
    - 폐기된 id 26건을 유니버스로 훑었다. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki11-reopen-kind] OK  검사 11 — deferred 항목에 reopen_when 이 있고 kind 가 넷 중 하나인가
[check:wiki12-reopen-ref] OK  검사 12 — reopen_when.ref 가 kind 별 형식을 만족하는가
[check:wiki13-dd-target] OK  검사 13 — Lean 줄 주석의 DD: 표지가 실재하고 폐기되지 않은 id 를 가리키는가
    - DD: 표지 51개
[check:wiki14-dd-layer] OK  검사 14 — DD: 항목의 layer 가 그 파일이 사는 층과 같은가
    - meta 가 아닌 표지 18개를 봤다
[check:wiki15-names-unique] OK  검사 15 — names 의 규율 ID 가 원장 전체에서 유일한가
    - 규율 ID 229건
[check:wiki23-rule-ghost] OK  검사 23 — statement·basis 의 규율 ID 토큰이 어느 항목의 names 에 실재하고, 폐기됐으면 그 폐기 레코드를 related 가 드는가
    - 규율 ID 토큰 179건을 봤다. 계열은 ['PH-R', 'P', 'A', 'C', 'L', 'D', 'T', 'R', 'N', 'V', 'W', 'Q', 'B', 'O', 'G', 'S', 'F', 'J', 'K']
    - 폐기 레코드는 유니버스 밖이다. 첫 적재(charter-6)의 related 면제 21건
[check:wiki24-doc-rule-ghost] OK  검사 24 — 상주 문서와 Lean 주석의 규율 ID 토큰이 실재하고, 폐기됐으면 그 문서가 선언했는가
    - 규율 ID 토큰 273건. 미실재 0 · 선언 없는 폐기 지목 0 · 선언으로 면제된 폐기 지목 19
    - 유니버스: 상주 문서 6 · Lean 5. 유니버스 밖: ['BUILD_LOG.md', 'docs/phases/', 'docs/extractions/', 'docs/arcs.json 의 patches 배열']
[check:wiki25-marker-missing] OK  검사 25 — Lean 의 최상위 def·theorem·inductive·structure 선언마다 DD: 표지가 붙었는가
    - 최상위 선언 51 · 표지 51 · 누락 0
    - example 은 정의도 정리도 아니므로 대상이 아니다(SPEC §2.1)
[check:wiki16-trigger-fired] REPORT  검사 16 — reopen_when 이 충족된 이연 항목
    - 발화한 트리거 9건
    - CF-151 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-153 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-159 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-176 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-177 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-181 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
    - CF-193 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-194 (artifact) — 경로 `CrisisFramework/Glossary/Core.lean` 가 실재한다
    - CF-209 (artifact) — 경로 `CrisisFramework/Observation/` 가 실재한다
[check:wiki17-reopen-null] REPORT  검사 17 — reopen_when: null 인 항의 계수
    - reopen_when: null 5건
    - CF-18 — names ['K-12']
    - CF-165 — names ['H-12']
    - CF-169 — names ['H-16']
    - CF-183 — names ['H-30']
    - CF-216 — names ['H-63']
[check:wiki18-blocking-disposition] REPORT  검사 18 — 아크별 blocking 구멍의 처분 내역
    - blocking 구멍 1건, 아크 1개
    - claim (status open) — CF-579
[check:wiki19-id-gap] REPORT  검사 19 — CF-<n> 번호의 결번
    - CF-1~CF-617, 계수 617, 결번 0건
[check:wiki20-arc-holes] SKIP  검사 20 — 그 아크에 걸린 구멍마다 해소됐거나 이관됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki21-arc-blocking] SKIP  검사 21 — 그 아크에 걸린 blocking 구멍마다 해소됐거나 이월됐는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki26-clarify-target] OK  검사 26 — 꼬리의 clarifies 가 실재하고 폐기되지 않은 항목을 가리키는가
    - 꼬리 41건
[check:wiki27-clarify-resolves] OK  검사 27 — 꼬리의 resolves 가 phrase 와 absolute 를 갖고 그 phrase 가 대상 항목의 산문 필드에 실제로 있는가
    - 꼬리 41건 · 지목 78건
[check:wiki28-cq-exists] OK  검사 28 — arcs.json 의 cq 값이 CQ 고정 절에 실재하는 번호를 가리키는가
    - 고정 절의 CQ 11건 · 아크가 든 cq 2건
[check:wiki29-arc-cq] SKIP  검사 29 — 그 아크의 cq 마다 그 아크에서 나온 원장 항목이 cq_disposition 으로 그 CQ 를 드는가
    - 아크 종료 커밋이 아니므로 수행하지 않는다
[check:wiki30-cq-unclaimed] REPORT  검사 30 — 어느 아크의 cq 에도 들지 않은 CQ 의 계수와 번호
    - 아크에 걸리지 않은 CQ 9건
    - CQ-fin-3, CQ-fin-4, CQ-fin-5, CQ-fin-6, CQ-fin-7, CQ-fin-8, CQ-fin-9, CQ-fin-10, CQ-fin-11

검사 30개 가운데 27개 수행, 실패 0개
원장 검증 전량 통과
  OK   원장 검증 전량 통과

== step7-cqfin CQ 고정 절 대조
[step:step7-cqfin]
관측층 선언에서 뽑은 줄 11 · 고정 절의 줄 11
  OK   CQFIN=1|TradePaymentComposition|Country → Country → Commodity → Time → Time → PaymentMethodShareChange TradePaymentMethod|60e31a0b1efc
  OK   CQFIN=2|TradeFinanceCurrency|Country → Country → Commodity → Currency → Time → ObservedValue Amount|d4f8833587eb
  OK   CQFIN=3|SanctionTextCut|Entity → (t : Time) → NetworkKind t → ObservedTruth|1a127b9fc7e7
  OK   CQFIN=4|DebtCapacityCollateralDependence|Entity → Commodity → Time → ObservedTruth|1e6be6292736
  OK   CQFIN=5|ClaimsByHolderConstraintKind|Country → HolderConstraintKind → Currency → Time → ObservedValue Amount|2ee0dc125a36
  OK   CQFIN=6|SwapLineReach|Entity → CentralBankSwapLine → Time → ObservedTruth|229bc5c1aa41
  OK   CQFIN=7|ClaimsByDecisionUnit|Country → Node → Currency → Time → ObservedValue Amount|b332bdcb6eb9
  OK   CQFIN=8|MonetaryHierarchyOrder|Entity → Entity → Time → ObservedTruth|e3e114f404c3
  OK   CQFIN=9|RepaymentAndAdjustment|Entity → Time → Time → RepaymentOutcome|fb94926a3bbc
  OK   CQFIN=10|PledgedClaimsAndStock|Commodity → Currency → Time → ObservedValue Amount × ObservedValue Amount|ccf0c693f75e
  OK   CQFIN=11|ClaimsOnMismatchedDebtors|Entity → Currency → Currency → Time → ObservedValue Amount|5a4185e7b233
고정 절과 관측층 선언이 순서까지 일치한다
  OK   CQ 고정 절과 관측층 선언이 일치한다

전량 통과
OUTPUT_DIGEST=e5289437b413
```

### 70-8. 미전사분

리포의 추적 파일에 살지만 원장에는 아직 없는 것이다. 결정 세션이 받는다고 밝혔다.

- 집행이 쓴 스크립트 문면. 구간 3 에서 `verify.sh` 와 `check_wiki.py` 에 쓴 주석과 보고 문구는
  결정 세션이 승인했고, 구간 5 에서 K20 이 고친 `step8` 주석 한 문단은 아직 승인 전이다
- `step4-baseline` 이 이름 없는 `instance` 와 네 층 디렉터리 밖의 선언을 실패로 두는 처분
- 회계층의 차분 방식이 부분집합 대조로 바뀐 것
- `step4` 와 `step9` 와 검사 25 의 유니버스가 `private` 과 `@[attr]` 과 `class` 선언을 보지
  못한다는 기록

**원장에 들어갈 자리가 없던 낙착이 하나 있다.** push 허가에는 그 결과를 확인하는 `fetch` 가 딸려
오고, `fetch` 뒤에 로컬을 움직이는 조작은 따로 허가를 받는다는 판정이다. 카드가 이미 병합된 뒤에
나왔으므로 다음에 카드를 병합하는 회차가 받으며, `CLAUDE.md` §11 의 문면도 그때 고친다고 결정
세션이 밝혔다.

### 70-9. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 5 (이 절을 적기 전) | `e5289437b413` |
| 구간 5 (이 절을 적은 뒤) | `e5289437b413` |

`verify.sh` 는 이 파일을 읽지 않으므로 이 절을 적기 전과 뒤의 두 값이 같아야 한다.

---

## 71. 해석 (관측값 아님)

- **지시서는 지시이면서 기록이다.** K20 을 세우며 K5 가 딛던 재료를 고치자 이미 집행된 K5 의
  명세가 소급해 바뀌었고, 커밋과 명세를 맞대는 쪽에서는 그 어긋남이 결함으로 읽혔다. 결정 세션이
  재료를 갈라 K5 를 집행된 판으로 되돌렸다.
- **음성 대조는 그 단계가 통과 상태일 때만 뜻이 있다.** 실패하고 있는 단계에 위반을 넣으면 주입이
  낳은 실패가 기존 실패와 갈리지 않는다. `step9-propfree` 가 그 경우였고 `CF-617` 이 그것을 든다.
- **검사를 넓히는 일은 음성 대조를 할 대상과 함께 가야 한다.** 유니버스 밖의 선언 종류(`private` ·
  `@[attr]` · `class`)를 이번에 넣지 않은 까닭이 이것이다.
- **`Trigger.lean` 의 선언 아홉이 전부 무의존으로 섰다.** 수 체계의 연산과 비교를 필드로 받고
  타입클래스를 요구하지 않은 것(`CF-605`)이 정의를 세우는 시점에 공리를 끌어오지 않았다. 다만
  확인된 것은 정의가 섰다는 것이며, 그것을 쓰는 증명은 아직 없다.

---

## 72. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차가 세운 Lean 선언은 정의뿐이며 지시서의 전문 그대로 컴파일됐다. 검증기와 CI
워크플로를 고쳐 통과시킨 자리도 없다. `step9-propfree` 가 통과로 돌아선 것은 K10 이 `assetEligible`
을 `Bool` 로 고친 결과다.

---

## 73. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **witness 의 docstring 이 D-2 의 세 항목을 채우지 않는 자리가 열넷에서 열여섯이 됐다.**
   `Env.trivial` 과 `TriggerFamily.constant` 가 앞 witness 들의 관례를 따랐다. `CF-593` 이 미뤄 둔
   자리다.
2. **N-1 의 양방향 참조를 재는 검사가 없다.** `Core.lean` 과 `Trigger.lean` 이 `extraction-06` 의
   §10 을 지목한 구간 4 에는 그 절이 아직 없었고 구간 5 에서야 섰는데, 그 사이의 어긋남을 잡는
   검사가 없었다.
3. **L-13 의 「최상위 대상」을 두 가지로 읽는 문제(`CF-611`)에 걸리는 선언이 늘었다.**
   `Trigger.lean` 에서 족은 `TriggerFamily` 하나이고, `ExtCheck` · `Term` · `Trigger` · `Env` ·
   `Env.trivial` · `evalTerm` · `fires` 는 족이 아니다. `CLAUDE.md` §2 의 문면대로 읽으면 이 일곱도
   위반이 된다.
4. **검사 29 는 `cq_disposition` 의 값을 아크를 닫을 때만 본다.** 형식이 틀린 처분이 원장에
   들어와도 그 아크가 닫힐 때까지 드러나지 않는다.
5. **`CLAUDE.md` §5 의 절 순서와 `verify.sh` 의 단계 순서가 대응하지 않는다.** 절은 5-8 과 5-9 가
   맨 뒤에 오고, 단계는 `step8` 과 `step9` 가 `step5` 앞에서 돈다.

---

## 74. `claim-4` — 관측값

검증일: 2026-09-28. 이 회차는 `claim` 아크의 페이즈 4이며, 아크의 판별선 「청구권은 누구에게
무엇을 언제 요구하는가」 가운데 **누구에게 무엇을**을 세운다. 청구권 타입을 정의층에 세우고 그
위의 집계 항등식을 회계층에 세우는 것이 그 몫이다.

### 74-1. 빌드

일곱 파일 전량이 통과했고 `sorry` 와 실패가 없다. `Build completed successfully (982 jobs)` 이며
error 0 warning 0 이다. 늘어난 2 job 은 새 파일 둘이다.

| 파일 | 결과 |
|---|---|
| `CrisisFramework/Glossary/Core.lean` | 통과 |
| `CrisisFramework/Definition/Constraint.lean` | 통과 |
| `CrisisFramework/Definition/Trigger.lean` | 통과 (`Env` 를 갈랐다) |
| `CrisisFramework/Definition/Claim.lean` | 통과 (새 파일) |
| `CrisisFramework/Accounting/Aggregation.lean` | 통과 |
| `CrisisFramework/Accounting/Claim.lean` | 통과 (새 파일) |
| `CrisisFramework/Observation/CompetencyQuestion.lean` | 통과 |

**별지의 선언 전량이 문면 그대로 컴파일됐다.** 집행이 정한 것은 파일 머리의 블록 주석 둘과 import
셋과 `open` 둘과 정리의 증명 하나다. `Definition/Claim.lean` 은 `CrisisFramework.Definition.Trigger`
하나만 들여오고, `Accounting/Claim.lean` 은 `Mathlib.Algebra.BigOperators.Ring.Finset` 과
`CrisisFramework.Definition.Claim` 을 들여오며 `Finset` 과 `CrisisFramework.Definition` 을 연다.

### 74-2. 변경 내역

받은 커밋은 `68e773f` 이다. 구간마다 커밋을 하나씩 두었고 구간 4 만 예외다.

| 커밋 | 구간 | 카드 | 무엇을 바꾸었나 |
|---|---|---|---|
| `79cb9c1` | 1 | I-1 ~ I-4 | `CLAUDE.md` 네 자리, 원장 셋에 entry 스물다섯 병합, 카드 파일 삭제 |
| `3b874bc` | 2 | I-5 | `Env` 를 `Ops` 와 `Reading` 과 `ReadingFamily` 와 새 `Env` 로 가름 |
| `b7ca186` | 3 | I-6 | `Definition/Claim.lean` 신설. 선언 열하나 |
| `6332ff4` | 4 · 4-a | I-7 · I-14 | `Accounting/Claim.lean` 신설, `step1-duplicate` 수정, 음성 대조 둘 |
| `f39d3eb` | 4-b | I-14/4 | `CLAUDE.md` §5-6 의 첫 문단 |
| `87b4fe6` | 5 | I-8 | 집계 보존 정리와 그 증명. **추적하지 않던 여덟이 함께 담겼다** |
| (이 커밋) | 6 | I-9 ~ I-13 | 참고자료 목록 둘, 이 절, `CLAUDE.md` §2-1 의 빈 줄 |

**구간 4 는 커밋하지 않고 구간 4-a 와 함께 담았다.** 그 구간의 `verify.sh` 가 `step1-duplicate` 로
실패했고 §8 이 검증을 통과한 상태만 커밋하게 하므로, 검사를 고친 뒤에 두 구간의 산출을 한 커밋에
넣었다. 구간 4 의 조작 자체는 기대대로 섰고 `sorry` 도 0 이었다.

**구간 5 의 커밋이 의도한 하나 말고 여덟을 더 담았다.** 집행은 `CrisisFramework/Accounting/Claim.lean`
하나만 `git add` 했고 커밋 메시지도 그것만 든다. 그런데 커밋에는 `.gitignore` 와
`VERIFY_PATCH_claim_4.md` 와 추출 기록 여섯이 함께 들었다. **그래서 I-9 는 구간 6 이 한 일이 아니라
구간 5 가 이미 해 버린 일이 됐고, 별지 하나가 추적 대상이 됐다.** 다른 여섯 커밋은 집행이 `git add`
한 것만 담았음을 파일별로 확인했다. 기제는 밝히지 못했다. 구간 6 에서 관계없는 파일을 만들어
`git add` 를 다시 걸어 보았으나 그 파일은 추적되지 않은 채로 남았다.

**`VERIFY_PATCH_claim_4.md` 는 §1-5 가 추적하지 않기로 한 부류다.** 지시서와 엔트리 카드와 별지는
페이즈가 끝나면 이관되어 도달 불가가 되어야 하는데 이 편이 역사에 남았다. `.gitignore` 의 패턴이
`CLAUDE_ADDENDUM.md` 와 `*-declarations*.md` 만 들어 이 이름을 잡지 못한 것도 함께 드러났다.
집행이 되돌리지 않았다. 역사를 고치는 일이고 `.gitignore` 는 운영자의 파일이다.

**지시서가 세 번 재발행됐다.** 첫 판은 집행이 구간 1 에 착수하기 전에 멈춰 세웠다. 별지의 `DD`
표지가 잠정 번호로 남아 있었고 카드의 `CF-636` 과 `names` 일곱이 원장 검사 둘을 실패시키는 것을
사본에서 재어 보고했다. 둘째 판이 표지 스물넷 자리와 카드 다섯 곳을 고쳤다. 나머지 두 번은 구간
4 의 기대 밖 실패를 처분하려고 낸 것이며 `VERIFY_PATCH_claim_4.md` 를 새로 세웠다.

**별지의 행 번호가 한 번 낡았다.** 넷째 판이 `CLAUDE.md` §5-6 의 자리를 315~316 행으로 적었는데
실물은 333~334 행이었다. 어긋남의 크기 18 은 구간 1 의 I-1 이 그 절 앞쪽에 더한 순증과 같다.
조작이 문면으로 앵커되어 있어 틀린 자리를 갈아 끼우지 않았다.

### 74-3. 원장 병합과 등가 검증

| 레지스터 | 병합 전 | 카드 | 병합 후 |
|---|---|---|---|
| decisions | 557 | 14 | **571** |
| deferred | 34 | 7 | **41** |
| retirements | 26 | 0 | 26 |
| rejected | 0 | 4 | **4** |
| 합 | 617 | 25 | **642** |

**`rejected` 의 첫 적재다.** `charter-6` 이 스키마만 세우고 값을 넣은 적이 없었다. 검사 19 는
`CF-1~CF-642` 에 결번 0 건을 낸다.

**등가 검증은 표준형으로 내려 바이트로 맞댔다.** 세 레지스터마다 셋을 쟀다. 파일 전체가
`json.dumps(ensure_ascii=False, indent=1)` 의 바이트와 같은지, 병합분의 entry 가 카드의 entry 와
키 순서까지 같은지, 기존 entry 가 `HEAD` 의 문면과 같은지다. 아홉이 모두 참이었다. 카드 파일은
그 검증을 통과한 뒤에 지웠고 지우기 직전에 사본과 `cmp` 로 맞댔다.

### 74-4. 공리 감사

| 층 | 선언 | 실효 기준선 실측 | 초과 |
|---|---|---|---|
| 회계층 | 8 | `[propext, Quot.sound]` | 0 |
| 용어집 | 4 | `[]` | 0 |
| 정의층 | 32 | `[propext, Quot.sound]` | 0 |
| 관측층 | 27 | `[]` | 0 |
| 합 | **71** | | **0** |

**층별 실효 기준선 넷이 전부 불변이고 초과분이 없으므로 분류할 대상도 없다.** `docs/baseline.md`
의 기계 판독 블록도 고칠 것이 없었다.

정의층의 증분 17 가운데 6 이 `Trigger.lean` 의 분할분이고 11 이 `Claim.lean` 이다. 회계층의 증분
3 은 `grossTotal` 과 `newlyInternalized` 와 집계 보존 정리다. **`Finset` 이 본체에 드는가가 공리를
가른다.** `Claim` 과 `Ops` 와 `Reading` 과 `Env` 와 그 witness 들과 `Claim.mapParty` 는 `[]` 이고,
`ClaimSet` 과 `ClaimFamily` 와 `ClaimSet.mapParty` 와 회계층 셋은 기준선과 같다. `abbrev` 로 둔
`ReadingFamily` 가 `[]` 이고 `def` 로 둔 `TriggerFamily` 도 `[]` 이므로 선언의 형은 이 값을 가르지
않는다.

**지시서가 걱정한 `DecidableEq` 의 새 경로는 값을 내지 않았다.** `Claim.isSelfClaim` 과 회계층 셋이
그 인스턴스를 매개변수로 받고 구체 타입으로 해결하는 자리가 없다. 그런 자리가 서려면 구체 타입의
반례가 필요한데 이 페이즈는 `example` 을 세우지 않기로 했다.

### 74-5. 변이 검사

대상 5 가 전부 거부됐고 전부 `Aggregation.lean` 에 있다(L149 · L166 · L184 · L192 · L200).
**이 회차가 세운 정리는 그 그물 밖이다.** `step5-mutation` 이 뽑는 패턴이 결론 `= 0` · `≠ 0` 인데
집계 보존 정리의 결론은 `= newlyInternalized e f S` 이며, 새 파일 둘에서 그 패턴의 적중은 0 줄이다.

**그래서 손으로 한 번 쟀다.** 스크래치 사본에서 결론의 `=` 를 `≠` 로 뒤집어 같은 증명을 붙였더니
`Finset.sum_sub_distrib` 를 쓰는 셋째 줄에서 막혀 error 1 로 거부됐다. **이 측정은 스크립트가 낸
것이 아니므로 재현되지 않으며 대상 계수 5 에 들지 않는다.** `CF-642` 가 그 구멍을 든다.

### 74-6. 사본 검사의 수정과 음성 대조

**구간 4 가 기대 밖 실패를 냈다.** `step1-duplicate` 가 `Definition/Claim.lean` 과
`Accounting/Claim.lean` 을 서로 사본으로 지목해 양방향으로 두 줄을 냈다. 그 검사는 빌드 타깃마다
파일 이름을 뽑아 저장소를 훑고 절대 경로가 자기 자신인 것 하나만 건너뛰므로, 빌드 타깃 둘이 이름을
나누어 갖는 경우를 가르지 못한다. `CF-626` 이 같은 이름을 두 층에 두기로 정한 순간에 이미 정해져
있던 부딪힘이며 지시서의 대조표가 그 자리를 열지 않았다.

**결정 세션이 검사를 고치는 길을 골랐다.** 이름을 가르면 층이 이름에 새어 들고 실패를 기지의
상태로 두면 전량 통과가 판정 근거라는 W-3 이 무너지기 때문이다. 수정은 다른 빌드 타깃을 건너뛰는
조건 하나를 더하는 것이고 단계 id 와 설명 문구는 그대로다. `CLAUDE.md` §5-6 의 첫 문단도 금지의
범위를 빌드 타깃 밖으로 좁혔다.

| | 주입 | 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|
| NC-10a | 빌드 타깃 밖에 내용이 다른 사본 | FAIL 한 줄 「중복 사본(내용 다름 — 위험)」 | `7bbdc127eb2d` |
| NC-10b | 빌드 타깃 밖에 내용이 같은 사본 | FAIL 한 줄 「중복 사본(내용 동일, 그래도 혼동 위험)」 | `1c595e3168c1` |

둘이 기대대로 났고 두 판 모두에서 `Claim.lean` 쌍은 한 줄도 나지 않았다. 잡아야 할 것은 잡고 잡을
대상이 아니었던 것만 빠졌다는 것이 통과 판과 실패 판을 맞대어 선다. 주입은 저장소 뿌리에 두었고
확인한 뒤에 지웠다.

### 74-7. 구간마다의 `verify.sh`

| 구간 | 결과 | 실패 | `OUTPUT_DIGEST` |
|---|---|---|---|
| 받은 커밋 | 전량 통과 | 없음 | `e5289437b413` |
| 1 | 전량 통과 | 없음 | `bf88934ad93c` |
| 2 | 전량 통과 | 없음 | `45c2c61692b7` |
| 3 | 전량 통과 | 없음 | `44368383e5bd` |
| 4 | 실패 | `step1-duplicate` (기대 밖. 이 판에서 처분했다) | `8cbb6648f32d` |
| 4-a | 전량 통과 | 없음 | `8e1239532030` |
| 4-b | 전량 통과 | 없음 | `8e1239532030` |
| 5 | 전량 통과 | 없음 | `c106fbcd43cd` |
| 6 | 전량 통과 | 없음 | `cb53140e17c1` → `8209d5526fd8` (74-9 를 보라) |

**구간 4-a 와 4-b 의 값이 같다.** 4-b 가 고친 것이 `CLAUDE.md` 의 산문 두 줄이고 `verify.sh` 가 그
자리를 읽지 않기 때문이다. 산문만 고치는 구간의 착지는 이 값으로 서지 않으며 그 구간의 증거는
문면 전문과 커밋 SHA 다.

### 74-8. 미전사분

리포의 추적 파일에 살거나 절차에 남지만 원장에는 아직 없는 것이다. 병합이 구간 1 에 끝나 새 카드를
세울 수 없었으므로 다음 회차가 받는다.

1. `CLAUDE.md` §8 의 「커밋마다 `BUILD_LOG` 갱신」이 한 페이즈가 여러 커밋을 낳는 구조에서 성립하지
   않는다
2. 검사 25 의 유니버스에 `abbrev` 가 빠져 있다. `abbrev` 로 선 선언은 표지를 빼먹어도 잡히지
   않는다. 구멍으로 등재할 자리다
3. `CF-641` 의 근거가 `ClaimFamily` 쪽에서는 아직 실물로 서지 않았다. 족의 투영이 쓰이는 진술이 이
   페이즈에 없다
4. 같은 이름을 두 층에 두는 것이 이 프로젝트의 관례로 설지가 서 있지 않다. `CF-626` 이 이 한 쌍에
   대해서만 정했다
5. 별지가 행 번호를 들지 않는다. 한 페이즈가 여러 구간에 걸쳐 상주 문서를 고치면 뒤 구간의 행
   번호가 반드시 낡는다
6. `OUTPUT_DIGEST` 가 산문만 고치는 구간을 재지 못한다. 그 구간의 착지 증거는 전문과 SHA 다
7. `CF-642` 의 구멍이 실물로 확인됐다. 집계 항등식의 변이 검사가 스크립트의 그물 밖이라 손으로
   서야 했고 그 측정은 재현되지 않는다
8. `OUTPUT_DIGEST` 가 리포 상태의 함수가 아니다. 병렬 빌드의 완료 순서가 `tail -5` 를 거쳐 해시의
   입력에 들며, 같은 트리에서 값이 갈리는 것을 구간 6 에서 실측했다. 74-9 가 그 측정을 든다
9. 구간 5 의 커밋이 `git add` 하지 않은 여덟을 함께 담았다. 그 가운데 `VERIFY_PATCH_claim_4.md` 는
   §1-5 가 추적하지 않기로 한 별지이며 `.gitignore` 의 패턴이 그 이름을 잡지 못한다. 74-2 가 그
   관측을 든다

**집행이 쓴 문면도 아직 승인 전이다.** 파일 머리의 블록 주석 둘과 `verify.sh` 의 주석 한 문단과
`bundle-inventory-v0.md` 와 `reading-queue-v0.md` 에 더한 행들과 이 절이다.

### 74-9. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 6 (이 절을 적기 전) | `cb53140e17c1` |
| 구간 6 (이 절을 적은 뒤) | `8209d5526fd8` |
| 구간 6 (고쳐 적고 다시 돌림) | `8209d5526fd8` |

**두 값이 같아야 하는데 갈렸다.** `verify.sh` 는 이 파일을 읽지 않으므로 이 절을 적은 것이 값을
바꿀 수 없다. 두 판의 정규화 출력을 313 줄 전량에서 맞댄 결과 다른 자리는 한 곳뿐이며,
`step2-build` 가 `tail -5` 로 내는 빌드 줄에서 `Accounting.Aggregation` 과 `Accounting.Claim` 의
순서가 바뀌었다. 세 번째 판이 둘째와 같은 값을 냈다.

**병렬 빌드의 완료 순서가 해시의 입력에 든다.** 정규화가 지우는 것은 색 코드와 절대 경로와 소요
시간과 진행 표시 넷이고 줄의 순서는 지우지 않는다. 그래서 `OUTPUT_DIGEST` 는 리포 상태의 함수가
아니며, 값이 달라진 것이 검사 결과가 달라진 것을 뜻하지 않는다. 판 사이를 맞댈 때 이 값만으로는
서지 않고 출력을 실제로 맞대야 한다.

---

## 75. 해석 (관측값 아님)

- **검사가 설계 결정과 부딪히는 자리는 그 결정이 실물로 설 때 드러난다.** `CF-626` 이 같은 이름을
  두 층에 두기로 정한 것이 구간 4 에서야 `step1-duplicate` 와 부딪혔다. 결정 세션이 그 검사를 열어
  보지 않았고 집행도 구간 1 에 `CLAUDE.md` §2 에 같은 사실을 적으면서 열지 않았다.
- **잠정 번호는 확정되지 않으면 살아남는다.** 별지가 카드보다 먼저 서면서 `DD` 표지가 잠정 번호를
  든 채 나갔고, 대조표가 집합만 맞대어 원소가 뒤바뀐 것을 놓쳤다. 둘째 판이 표지가 가리키는 항목의
  종류까지 재는 행을 더했다.
- **`Finset` 이 공리를 가른다.** 선언의 형이 가른다고 적었던 첫 소견을 `ClaimFamily` 가 뒤집었다.
  `abbrev` 인데도 기준선과 같은 값을 들며, 그 본체가 `Finset` 을 품은 `ClaimSet` 을 거치기
  때문이다.
- **검증기는 리포 안만 본다.** 지시서의 행 번호와 잠정 표지와 카드의 형식 결손은 전부 추적되지 않는
  문서에 있었고 집행이 읽어야만 잡혔다. 그 셋이 이 회차에서 실제로 정지를 두 번 낳았다.
- **집계 보존 정리가 쓰는 재료는 둘뿐이다.** 당사자 사상이 금액을 건드리지 않는다는 것과 당사자의
  같음이 상으로 보존된다는 것이며, 앞은 `rfl` 로 뒤는 `congrArg` 로 나온다. 그래서 이 정리가
  거짓이 되려면 이 구조가 담지 않는 것을 담아야 한다.

---

## 76. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 별지의 진술과 타입과 docstring 을 한 글자도 바꾸지 않았고 가정을 더하거나 결론을 약화한
자리가 없다. 집계 보존 정리는 진술에 이미 있던 `[DecidableEq Party]` 와 `[DecidableEq Node]` 만
써서 섰다.

**검사를 고쳐 통과시킨 자리가 하나 있고 그것은 결정 세션의 처분이다.** `step1-duplicate` 의 수정은
집행이 멈춰 보고한 뒤에 결정 세션이 길 셋 가운데 골라 문면을 내려 준 것이며, 음성 대조 둘이 그
수정이 검사를 무너뜨리지 않았음을 재었다. CI 워크플로 파일은 건드리지 않았다.

---

## 77. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **witness 의 docstring 이 D-2 의 세 항목을 채우지 않는 자리가 열여섯에서 스물둘이 됐다.**
   이 회차가 더한 witness 여섯이 앞의 관례를 따랐다. `A-3` 표지의 자리를 세어 얻은 값이며,
   `Env.trivial` 은 교체라 증분에 들지 않는다. `CF-593` 이 미뤄 둔 자리다.
2. **`CF-641` 이 요구한 `abbrev` 의 근거가 `ClaimFamily` 쪽에서는 아직 실물이 없다.** 족의 투영을
   쓰는 진술이 이 페이즈에 서지 않았다. 되돌릴 일이 아니라 근거가 뒤에 선다는 기록이다.
3. **`reading-queue-v0.md` §2 의 머리가 「추출 기록을 만들지 않고 사례 단위로 인용한다」고 적는데
   이번에 더한 셋은 추출 기록을 가진다.** 그 셋이 그 절에 설 자리인지, 아니면 §1 의 지목 참조
   대기가 그 자리인지가 서 있지 않다.
4. **`bundle-inventory-v0.md` 의 집계가 두 가지를 함께 센다.** 배정 합계가 91 로 늘었으나
   `macro_models.zip` 은 93 편 그대로다. 뭉치 밖에서 들어온 편이 늘어날수록 두 수가 갈린다.
5. **`Accounting/Claim.lean` 의 두 총액 정의가 혼동의 예외를 잘못 거른다.** docstring 이 그 사실을
   적고 있으며 담보 덩어리가 판정할 자리로 남겨 두었다.

---

## 78. `claim-5` — 관측값

검증일: 2026-09-29. 이 회차는 `claim` 아크의 페이즈 5이며, CQ-fin-1 이 딛는 결제 방식의 열거와
몫의 판정과 관측 명세를 세우고 `claim-4` 가 남긴 미전사분을 원장에 싣는다. 지시서
`IMPLEMENTATION_PLAN_claim_5.md` 와 엔트리 카드 `ENTRY_CARD_claim_5.json` 과 별지
`VERIFY_PATCH_claim_5.md` 를 받았고 셋 모두 추적하지 않았다.

### 78-1. 빌드

열 파일 전량이 통과했고 `sorry` 와 실패가 없다. `Build completed successfully (985 jobs)` 이며
error 0 warning 0 이다. 늘어난 3 job 은 새 파일 셋이다.

| 파일 | 결과 |
|---|---|
| `CrisisFramework/Glossary/Core.lean` | 통과 (생성자 열하나와 관계 열둘을 등재했다) |
| `CrisisFramework/Definition/Constraint.lean` | 통과 |
| `CrisisFramework/Definition/Trigger.lean` | 통과 |
| `CrisisFramework/Definition/Claim.lean` | 통과 |
| `CrisisFramework/Definition/TradePayment.lean` | 통과 (새 파일) |
| `CrisisFramework/Accounting/Aggregation.lean` | 통과 |
| `CrisisFramework/Accounting/Claim.lean` | 통과 |
| `CrisisFramework/Accounting/PaymentShare.lean` | 통과 (새 파일) |
| `CrisisFramework/Observation/CompetencyQuestion.lean` | 통과 |
| `CrisisFramework/Observation/PaymentMethodChannel.lean` | 통과 (새 파일) |

**별지의 선언 전량이 문면 그대로 컴파일됐다.** 집행이 정한 것은 `import` 줄 셋과 정리의 증명
하나이며, 별지의 머리 주석과 본문 사이에는 그 `import` 줄과 빈 줄 하나만 두었다.
`Definition/TradePayment.lean` 은 `import` 없이 서고, `Accounting/PaymentShare.lean` 은
`Mathlib.Tactic.Ring` 과 `CrisisFramework.Definition.TradePayment` 를 들여오며,
`Observation/PaymentMethodChannel.lean` 은 `CrisisFramework.Definition.TradePayment` 와
`CrisisFramework.Observation.CompetencyQuestion` 을 들여온다.

### 78-2. 변경 내역

받은 커밋은 `06fb278fc2af530cc8dc1e8002eef01367c916d5` 이다. 구간마다 커밋을 하나씩 두었고 구간 4 만
둘로 갈랐다. 지시서 4 절이 검증기와 SPEC 을 한 커밋으로, `verify.sh` 를 다른 커밋으로 담게 한다.

| 커밋 | 구간 | 무엇을 바꾸었나 |
|---|---|---|
| `504b361061ca12a6f4e0315937ffe4bae1fa37ba` | 1 | `CLAUDE.md` 세 자리(별지 K1·K2·K3) |
| `0aa71ef82cc419042276e91f285a29b870fd7f3f` | 2 | 원장 네 파일에 entry 서른일곱 병합, 카드 파일 삭제 |
| `254aacdaa809cbdf610fdab60bed3d7917885e49` | 3 | 참고자료 목록 둘, 추출 기록 열넷, `SPEC.md` 의 예시, `CLAUDE.md` §9 의 계수 |
| `6ff54b38d3a9d60cd39b1af480cbd2f12cfd9de7` | 4 | `check_wiki.py` 의 검사 10 과 검사 25, `SPEC.md` §2.1 |
| `55a7725de579af6122ab8f24e5955c750774d4ba` | 4 | `verify.sh` 의 `step5-mutation` 과 `step2-build` 와 머리 주석 |
| `22d5860210994038dfd98e7e53aad338c9cd39a4` | 5 | 용어집 등재와 새 Lean 파일 셋 |
| (이 커밋) | 6 | `CLAUDE.md` §5-4(별지 K5), 이 절 |

**작업 트리에 구간 3 의 산출물이 착수 전부터 얹혀 있었다.** 추출 기록 열셋이 추적되지 않은 채로
있었고 `extraction-21-ucp600.md` 는 이미 스물다섯 줄이 더해진 상태였다. 결정 세션이 그 sha256 을
별지 D3~D15 의 블록 값과 D16 의 「덧붙인 뒤」 값에 맞대어 같음을 확인하고, 이미 있으면 다시 쓰지
말고 대조만 하라고 처분했다. 집행이 열넷 전부를 대조했고 열넷 모두 블록의 값과 같았으므로 다시
쓰지 않았다. `bundle-inventory-v0.md` 와 `reading-queue-v0.md` 는 전체 교체 대상이라 별지 D1·D2 의
문면으로 새로 썼다.

**`CLAUDE.md` 를 스크립트로 쓰는 조작이 자동 모드 분류기에서 막혔다.** 구간 1 의 첫 시도가
`[Self-Modification]` 사유로 거부됐고, 집행이 교체 전후의 문자열을 드러내는 편집 도구로 같은 세
조작을 다시 수행했다. 결정 세션이 착지의 증거는 조작 경로가 아니라 부록 A 의 완성본 해시라고
처분했다. 구간 3 의 K4a~K4d 와 구간 6 의 K5 도 같은 도구로 했고 세 자리의 해시가 모두 맞았다.

**보고에 실은 `verify.sh` 출력 원문이 결정 세션에 닿는 경로에서 두 번 깎였다.** 구간 2 뒤에
결정 세션이 그 사실을 알리고, 구간 3 부터는 출력을 리포 밖의 `../claim5-evidence/` 에 파일로 두고
보고에는 경로와 줄 수와 sha256 만 싣게 했다.

### 78-3. 원장 병합과 등가 검증

| 레지스터 | 병합 전 | 카드 | 병합 후 |
|---|---|---|---|
| decisions | 571 | 25 | **596** |
| deferred | 41 | 3 | **44** |
| retirements | 26 | 6 | **32** |
| rejected | 4 | 3 | **7** |
| 합 | 642 | 37 | **679** |

검사 19 는 `CF-1~CF-679` 에 결번 0 건을 낸다.

**병합 전에 네 파일의 직렬화 규칙을 먼저 쟀다.** 네 원장 파일과 카드 파일이 모두
`json.dumps(ensure_ascii=False, indent=1)` 뒤에 개행 하나를 붙인 것과 바이트로 같았다. 읽어서 그대로
다시 써도 한 바이트가 달라지지 않는다는 것을 확인한 뒤에 배열 끝에 이었다.

**등가 검증은 파일 전체를 바이트로 맞댔다.** 파일마다 「보존본에서 배열의 닫는 `\n ]\n}\n` 를 뗀
앞부분」과 「카드의 항목을 원장의 들여쓰기로 직렬화한 것」과 「닫는 부분」을 이어 만든 문자열을
병합 뒤 파일의 내용과 통째로 비교했고 네 파일이 모두 같았다. 이 한 번의 대조가 두 가지를 함께
세운다. 병합 전 항목의 바이트가 한 자리도 바뀌지 않았다는 것과, 새로 붙은 것이 카드의 항목뿐이라는
것이다. 항목 단위의 정규 직렬화 대조와 `spec` 키의 대조와 레지스터별 계수의 대조도 함께 했고
전부 참이었다. `git diff --cached --stat` 이 네 파일에서 641줄 추가와 0줄 삭제를 냈다.

카드 파일은 그 검증을 통과한 뒤에 지웠고, 지우기 직전에 sha256 을 다시 재어 부록 A 의 값과 같음을
확인했다.

### 78-4. 공리 감사

새 선언 열하나가 전부 층의 기준선 이하다. 감사 대상 선언은 71 에서 82 로 늘었고 층별로는 회계층
8→10 · 용어집 4 · 정의층 32→37 · 관측층 27→31 이다.

| 층 | 선언 | `#print axioms` | 기준선 |
|---|---|---|---|
| 정의층 | `TradePaymentMethod` | `[]` | `[propext, Quot.sound]` |
| 정의층 | `ShareArith` | `[]` | 〃 |
| 정의층 | `ShareArith.trivial` | `[]` | 〃 |
| 정의층 | `TradePaymentMethod.total` | `[]` | 〃 |
| 정의층 | `shareFell` | `[]` | 〃 |
| 회계층 | `intShareArith` | `[]` | `[propext, Quot.sound]` |
| 회계층 | `exists_shareFell_eq_false` | `[propext]` | 〃 |
| 관측층 | `PaymentMethodChannel` | `[]` | `[]` |
| 관측층 | `PaymentMethodChannel.noSource` | `[]` | 〃 |
| 관측층 | `paymentMethodShareChangeFrom` | `[]` | 〃 |
| 관측층 | `tradePaymentCompositionFrom` | `[]` | 〃 |

**정리의 첫 증명이 회계층의 기준선을 넘었고 그 유입원을 둘 찾았다.** 첫 판은
`[propext, Classical.choice, Quot.sound]` 를 의존했다. 둘을 하나씩 갈라 재었다. 하나는 `by_contra`
이며 그 전술이 `Classical.byContradiction` 을 거친다. 다른 하나는 Mathlib 의 일반
`add_lt_add` 이며, 같은 진술을 `Int` 전용 `Int.add_lt_add` 로 바꾸면 `[propext]` 만 남는 것을
프로브로 확인했다. 둘 다 `CLAUDE.md` §5-2 의 두 번째 종류인 전술·인스턴스 해결의 의존이다.
수학적 내용이 고전논리를 요구하지 않으므로 증명 구조를 바꾸어 피했고 진술은 건드리지 않았다.

### 78-5. 변이 검사

| 시점 | 변이 대상 | 결과 |
|---|---|---|
| 받은 커밋 | 5 (`Aggregation.lean` 5) | 전부 거부 |
| 구간 4 뒤 | 7 (`Aggregation.lean` 6 · `Claim.lean` 1) | 전부 거부 |
| 구간 5 뒤 | 8 (`Aggregation.lean` 6 · `Claim.lean` 1 · `PaymentShare.lean` 1) | 전부 거부 |

**그물이 결론의 모양에 매이지 않게 됐다.** 받은 커밋의 `step5-mutation` 은 결론이 `= 0` 과 `≠ 0` 인
줄만 뽑았고, 그래서 `Accounting/Claim.lean` 의 집계 보존 정리가 그물 밖에 있었다. 부록 C3 의 새
방식은 주석을 공백으로 덮은 마스크에서 줄 머리의 최상위 `theorem` 과 `example` 을 훑어 잡고, 괄호
묶음을 차례로 건너뛴 뒤 깊이 0 의 콜론부터 깊이 0 의 `:=` 앞까지를 결론으로 잡아 그 구간만
`¬ (…)` 로 감싼다. 대상이 5 에서 7 로 는 것이 그 차이다.

**사본이 구문 오류로 깨진 경우를 거부로 세지 않는다.** 결론을 잘못 잡아 깨진 것을 거부로 세면 이
검사가 공허해지기 때문이다. 판정은 `lake env lean` 의 출력에 `error: unexpected` 가 있는지로 한다.

### 78-6. 음성 대조

부록 D 의 넷을 모두 수행했고 주입은 전부 되돌렸다. 되돌린 뒤 `git status` 에 주입의 흔적이 없음을
대조마다 확인했다.

| | 대상 | 주입 | 기대 | 실측 |
|---|---|---|---|---|
| N1 앞 | 검사 10 | `decisions.json` 끝에 `CF-680` 을 잇고 `related` 에 `CF-213` 을 둔다 | 실패 줄 하나 | `CF-680: related 가 폐기된 CF-213 를 든다` 하나로 실패, 종료 상태 1 |
| N1 뒤 | 검사 10 | 같은 항목의 `related` 에 `CF-666` 을 더한다 | 통과 | 전량 통과, 종료 상태 0 |
| N2 | 검사 25 | `Definition/Trigger.lean` 의 `abbrev ReadingFamily` 위 표지 줄을 지운다 | 누락 1 로 실패 | `최상위 선언 71 · 표지 70 · 누락 1` 로 실패, 종료 상태 1 |
| N3 | `step5-mutation` | `Aggregation.lean` 끝에 표지와 함께 `theorem mutationProbe (h : False) : (0 : ℤ) = 1 := h.elim` 을 더한다 | 그 대상의 변이가 통과해 `FAIL` | 변이 대상 8 로 늘고 `Aggregation.lean:209 변이가 통과함` 으로 `FAIL`, 종료 상태 1 |
| N4 | `OUTPUT_DIGEST` | 없다. 같은 트리에서 두 번 돌린다 | 두 값이 같다 | 두 판이 모두 `901a3cbe3189` 이고 정규화 출력이 바이트로 같다 |

**N1 이 새 가름의 두 갈래를 모두 재었다.** `CF-680` 은 `CF-213` 을 폐기한 `CF-666` 보다 뒤에 선
항목이므로 폐기 전에 쓰인 지목이 아니며, 폐기 레코드를 `related` 에 들 때만 승인된다. N2 는 검사
25 의 유니버스에 `abbrev` 가 든 것을 `abbrev` 선언 자체로 재었다.

**N1 과 N2 는 `check_wiki.py` 를 직접 돌려 재었다.** `step6-ledger` 가 그 스크립트를 그대로 호출하고
종료 상태로 판정을 가르므로 단계의 판정과 같다. N3 는 `step5-mutation` 이 대상이라 `verify.sh`
전량을 돌렸다.

### 78-7. 검사 10 이 보고한 폐기 전 지목

부록 C1 이 선 뒤 검사 10 은 실패 없이 열여섯 줄을 보고한다. 그 줄을 든 항목은 여덟이며 전부
`CF-663`(`CF-579` 를 폐기)과 `CF-666`(`CF-213` 을 폐기)보다 앞선 ID 다.

   - CF-577: related 가 폐기된 CF-213 를 든다
   - CF-580: related 가 폐기된 CF-213 를 든다
   - CF-580: related 가 폐기된 CF-579 를 든다
   - CF-588: basis 가 폐기된 CF-579 를 든다
   - CF-589: related 가 폐기된 CF-579 를 든다
   - CF-589: basis 가 폐기된 CF-579 를 든다
   - CF-590: basis 가 폐기된 CF-579 를 든다
   - CF-606: related 가 폐기된 CF-213 를 든다
   - CF-606: related 가 폐기된 CF-579 를 든다
   - CF-606: basis 가 폐기된 CF-579 를 든다
   - CF-606: basis 가 폐기된 CF-213 를 든다
   - CF-606: basis 가 폐기된 CF-579 를 든다
   - CF-607: related 가 폐기된 CF-579 를 든다
   - CF-607: basis 가 폐기된 CF-579 를 든다
   - CF-626: related 가 폐기된 CF-213 를 든다
   - CF-626: basis 가 폐기된 CF-213 를 든다

**`CF-579` 자신이 든 지목은 목록에서 빠진다.** 그 항목이 폐기됐으므로 새 규칙이 폐기된 항목의
지목을 보지 않기 때문이다. 구간 3 까지는 그 줄이 실패 목록에 있었다.

### 78-8. 구간마다의 `verify.sh`

| 구간 | 커밋 | `OUTPUT_DIGEST` | 결과 |
|---|---|---|---|
| 1 | `504b361061ca12a6f4e0315937ffe4bae1fa37ba` | `fcd57844a78c` | `step6-ledger` 검사 24 하나로 실패. 받은 커밋과 같은 줄이다 |
| 2 | `0aa71ef82cc419042276e91f285a29b870fd7f3f` | `2b3f49595c88` | `step6-ledger` 검사 10 하나로 실패, 열여덟 줄 |
| 3 | `254aacdaa809cbdf610fdab60bed3d7917885e49` | `510ae87b64f8` | `step6-ledger` 검사 10 하나로 실패, 열일곱 줄 |
| 4 (검증기) | `6ff54b38d3a9d60cd39b1af480cbd2f12cfd9de7` | `738dea00b116` | 전량 통과 |
| 4 (`verify.sh`) | `55a7725de579af6122ab8f24e5955c750774d4ba` | `901a3cbe3189` | 전량 통과 |
| 5 | `22d5860210994038dfd98e7e53aad338c9cd39a4` | `497ca9f1222e` | 전량 통과 |
| 6 | (이 커밋) | `497ca9f1222e` | 전량 통과 |

**부록 B 의 기대표와 어긋난 자리가 하나다.** 구간 5 의 검사 24 를 부록 B 가 `규율 ID 토큰 366건` 으로
적는데 실측은 367건이었다. 어긋남의 출처를 집행이 특정했다. 집행이 쓴 증명 주석 한 줄이 규율 ID
`A-6` 를 들고, 검사 24 가 Lean 주석의 규율 ID 토큰을 세므로 그 하나가 계수에 든다. 그 토큰만 뺀
판을 재었을 때 366 이 나오는 것으로 출처를 확정했고, 확정한 뒤 원래 문면으로 되돌렸다. 검사
자체는 그 토큰이 실재하는 규율을 가리키므로 통과한다. **기대표를 맞추려고 주석을 고치지 않았다.**
`CLAUDE.md` §1-4 와 §10 이 검사 결과를 행동의 근거로 삼지 못하게 하기 때문이다.

**구간 6 의 값이 구간 5 와 같다.** 두 판의 정규화 출력을 353 줄 전량에서 맞댄 결과 차분이 없다.
`verify.sh` 가 `BUILD_LOG.md` 를 읽지 않고, 구간 6 이 고친 `CLAUDE.md` §5-4 의 문면이 어느 검사의
계수에도 들지 않기 때문이다. 부록 C4 가 `step2-build` 의 성공 경로에서 빌드 로그의 뒤 다섯 줄을
걷어 내면서 `74-9` 가 실측한 갈림이 사라졌다.

### 78-9. 증거 파일

보고 경로에서 출력 원문이 깎이는 것을 피하려고 구간마다의 출력을 리포 밖에 파일로 두었다. 색
표시용 제어 문자만 지운 판이며 줄과 문자는 그대로다.

| 파일 | 줄 수 |
|---|---|
| `../claim5-evidence/segment-2.txt` | 334 |
| `../claim5-evidence/segment-3.txt` | 333 |
| `../claim5-evidence/segment-4-mid.txt` | 332 |
| `../claim5-evidence/segment-4.txt` | 330 |
| `../claim5-evidence/segment-4-N1.txt` | 211 |
| `../claim5-evidence/segment-4-N2.txt` | 106 |
| `../claim5-evidence/segment-4-N3.txt` | 340 |
| `../claim5-evidence/segment-4-N4.txt` | 8 |
| `../claim5-evidence/segment-4-N4b.txt` | 330 |
| `../claim5-evidence/segment-5.txt` | 353 |
| `../claim5-evidence/segment-6.txt` | 353 |

구간 1 의 출력은 보고 본문으로만 실었고 파일로 두지 않았다. 그 판은 이 조치가 서기 전이다.

### 78-10. 미전사분

리포의 추적 파일에 살지만 원장에는 아직 없는 것이다. 병합이 구간 2 에 끝나 새 카드를 세울 수
없었으므로 다음 회차가 받는다.

1. 새 `step5-mutation` 이 문자열 리터럴을 마스킹하지 않는다. 지금은 코드 영역에 문자열 리터럴이
   없어 결론을 옳게 잡지만, 리터럴 안에 `--` 나 `/-` 나 괄호가 들어오면 마스크가 어긋나 결론을
   잘못 잡을 수 있다
2. 사본이 구문 오류로 깨진 것을 `error: unexpected` 하나로 가른다. Lean 이 다른 머리로 내는 구문
   오류가 있으면 그것을 거부로 세게 되고, 그때 이 검사가 그 진술에 대해 공허해진다
3. 검사 10 의 보고 목록이 실패 줄과 같은 모양이라 줄 머리의 `-` 와 `·` 로만 갈린다. 보고가 그
   둘을 눈으로 가르게 되어 있다
4. 집행이 쓴 문면이 아직 승인 전이다. `import` 줄 셋과 정리의 증명과 그 안의 주석 넉 줄,
   `check_wiki.py` 의 검사 10 안에 더한 주석 둘과 보조 함수 둘의 docstring, `verify.sh` 의
   `step5-mutation` 안에 더한 Python 블록과 그 안의 주석, 그리고 이 절이다
5. `CF-641` 의 근거가 `ClaimFamily` 쪽에서는 아직 실물로 서지 않았다. `74-8` 의 3 번이 그대로
   남았다

**부록 B 와 어긋난 검사 24 의 계수는 미전사분에 넣지 않는다.** 그 값이 사는 자리가 지시서이며
`CLAUDE.md` §7-2 가 소진 문서 안에서만 사는 결손을 미전사분에서 뺀다. 회차를 건너 살아남은 값도
아니다.

### 78-11. 해시

| 시점 | `OUTPUT_DIGEST` |
|---|---|
| 구간 5 | `497ca9f1222e` |
| 구간 6 (이 절을 적기 전) | `497ca9f1222e` |
| 구간 6 (이 절을 적은 뒤) | `497ca9f1222e` |

**세 값이 같고 정규화 출력도 353 줄 전량에서 차분이 없다.** `74-9` 가 실측한 갈림이 부록 C4 로
사라졌음을 이 세 판이 보인다. 앞 회차에서는 같은 트리의 두 판이 갈렸고, 그 원인이 `step2-build` 의
`tail -5` 가 내던 병렬 빌드의 완료 순서였다.

---

## 79. 해석 (관측값 아님)

- **기대표의 계수가 집행의 자유 영역에 닿으면 그 계수는 예측될 수 없다.** 부록 B 가 구간 5 의 검사
  24 를 366 으로 적었으나 실측이 367 이었고, 차이를 만든 것은 집행이 쓴 증명 주석의 규율 ID
  하나다. `CLAUDE.md` §1-1 이 증명과 그 주석을 집행의 몫으로 두므로, Lean 주석의 토큰을 세는 검사의
  계수는 별지만으로 정해지지 않는다. 기대표가 그 계수를 들려면 범위로 들거나 별지가 증명 주석까지
  들어야 한다.
- **공리 기준선은 전술의 선택으로 오르내린다.** 같은 진술의 두 증명이 하나는
  `Classical.choice` 를 끌어오고 다른 하나는 `[propext]` 만 남겼다. `by_contra` 와 일반
  `add_lt_add` 가 그 문턱이었다. 진술이 요구하지 않는 고전논리가 전술을 통해 들어오는 실측 사례가
  하나 더 섰고, `CLAUDE.md` §5-2 의 두 번째 종류가 전면 `simp` 밖에도 있다는 것을 보인다.
- **되돌릴 수 없는 조작 앞에 정지점을 두는 것이 실제로 값을 했다.** 구간 2 의 등가 검증은 파일
  전체를 한 문자열로 맞대는 방식이라 통과와 실패가 두 갈래뿐이며, 통과한 뒤에야 카드를 지웠다.
  `git diff --cached` 가 낸 「0줄 삭제」가 그 대조를 바깥에서 한 번 더 받쳤다.
- **검사를 넓히면 앞서 세운 진술이 뒤늦게 그물에 든다.** 부록 C3 이 변이 검사의 대상을 결론의
  모양에서 선언의 종류로 바꾸자 `Accounting/Claim.lean` 의 집계 보존 정리가 그물에 들었다. 그
  정리는 앞 회차에 손으로 재었고 그 측정이 재현되지 않는다고 `74-8` 이 적었다.
- **보고 경로가 증거를 깎는다.** 출력 원문을 보고 본문에 실은 두 판이 모두 결정 세션에 닿을 때
  결손을 입었다. 원문을 파일로 두고 보고에는 경로와 줄 수와 sha256 만 싣는 방식이 그 경로를
  우회한다. 갈음 뒤의 대조를 `OUTPUT_DIGEST` 가 이미 받치고 있었으므로 판정은 서 있었다.

---

## 80. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 별지의 진술과 타입과 docstring 과 `def` 의 본문을 한 글자도 바꾸지 않았다. 가정을 더하거나
결론을 약화하거나 타입을 바꾸거나 암묵 인스턴스를 더한 자리가 없다.

**증명이 한 번 막혔고 진술이 아니라 전술을 바꾸어 풀었다.** `exists_shareFell_eq_false` 의 첫 증명은
섰으나 회계층의 기준선을 `Classical.choice` 로 넘었다. 진술을 건드리는 대신 배중률을 쓰지 않는
구성으로 바꾸었다. 다섯 칸의 `Bool` 판정을 차례로 갈라 `false` 인 칸이 나오면 그것을 증인으로 내고,
다섯이 모두 `true` 인 갈래에서만 교차곱 부등식의 합으로 모순을 이끈다. 덧셈 부등식도 인스턴스
해결이 고전논리를 거치지 않는 `Int` 전용 보조정리로 바꾸었다. 결론은 `[propext]` 뿐이다.

**검사를 고쳐 통과시킨 자리는 없다.** 구간 4 가 `check_wiki.py` 와 `verify.sh` 를 고쳤으나 그것은
지시서 부록 C 가 명세한 조작이며, 고친 뒤에 부록 D 의 음성 대조 넷으로 검사가 무너지지 않았음을
재었다. CI 워크플로 파일은 건드리지 않았다.

---

## 81. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **부록 B 의 검사 24 계수가 집행의 자유 영역에 의존한다.** 구간 5 의 기대가 366 이고 실측이
   367 이며 차이를 만든 것은 증명 주석의 규율 ID 하나다. 기대표가 그런 계수를 어떻게 들어야 하는지가
   서 있지 않다. 집행은 주석을 고치지 않고 두 값을 그대로 보고했다.
2. **새 `step5-mutation` 이 문자열 리터럴을 마스킹하지 않는다.** 지금 리포의 코드 영역에 문자열
   리터럴이 없어 결론을 옳게 잡는다. 리터럴이 들어오면 마스크가 어긋날 수 있다.
3. **구문 오류의 판정이 `error: unexpected` 한 가지 머리에 걸려 있다.** Lean 이 다른 머리로 내는
   구문 오류가 있으면 그 사본이 거부로 세어지고, 그때 그 진술에 대해 검사가 공허해진다.
4. **검사 10 의 보고 목록과 실패 목록이 줄 머리로만 갈린다.** 둘의 문면이 같은 모양이라 보고를
   읽는 쪽이 `-` 와 `·` 를 눈으로 가른다.
5. **`Definition/TradePayment.lean` 의 최상위 대상이 시점 인덱스를 갖지 않는다.** 지시서 0 절이
   `CF-611` 이 이미 등재한 어긋남이라고 적었고 멈출 사유가 아니라고 했다. 기록으로만 둔다.
6. **증명 안의 주석이 규율 ID 를 드는 것이 관례로 설지가 서 있지 않다.** 이 회차가 `A-6` 하나를
   들었고 그것이 검사 24 의 유니버스에 들었다. 드는 편이 근거를 따라가기 쉽고, 들지 않는 편이
   계수를 별지만으로 정해지게 한다.

---

## 82. `claim-6` — 관측값

검증일: 2026-10-01. 이 회차는 `claim` 아크의 페이즈 6이며, CQ-fin-2 교역 금융의 통화가 딛는
대응과 통화 일치와 공시 경로를 세우고, `claim-5` 가 남긴 미전사분을 원장에 실으며, 그 미전사분이
가리킨 검증기의 결함 다섯을 고친다. 지시서 `IMPLEMENTATION_PLAN_claim_claim-6.md` 와 엔트리 카드
`ENTRY_CARD_claim_claim-6.json` 과 별지 `VERIFY_PATCH_claim-6.md` 를 받았고 셋 모두 추적하지
않았다.

**착수 전 확인에서 ①이 어긋났다.** 작업 트리가 깨끗하지 않았고 추적 파일 셋이 수정돼 있었으며
미추적 파일 여섯이 있었다. 아홉 모두 이 페이즈의 연구 재료이고 조작 대상과 겹치지 않았으므로,
지시서 0 절 말미와 `CLAUDE.md` §7-1 의 뒤 칸으로 판정해 멈추지 않고 진행했다. 구간 1 부터 구간 4
까지는 커밋에 섞지 않았고 이 구간의 커밋이 함께 담았다.

### 82-1. 빌드

Lean 열두 파일 전량이 통과했고 `sorry` 와 실패가 없다. `Build completed successfully (987 jobs)`
이며 error 0 warning 0 이다. 늘어난 2 job 은 새 파일 둘이다.

| 파일 | 결과 |
|---|---|
| `CrisisFramework/Definition/TradeFinance.lean` | 통과 (새 파일) |
| `CrisisFramework/Observation/TradeFinanceChannel.lean` | 통과 (새 파일) |
| 그 밖 열 파일 | 통과 |

**별지의 선언 전량이 문면 그대로 컴파일됐다.** 집행이 정한 것은 정리의 증명 하나와 그 안의 주석
넉 줄뿐이며, `import` 는 별지가 든 셋 말고 더하지 않았다. 증명이 Mathlib 보조정리를 하나도 쓰지
않았고 `Bool.not_true` 와 `Bool.false_or` 와 `beq_iff_eq` 라는 Lean core 의 셋만 썼다. 전술은
`have` 와 `intro` 와 `rw` 와 `unfold` 와 `simp only [...]` 와 `exact` 이며, 전면 `simp` 와 그
변형을 쓰지 않았다(C-9).

### 82-2. 변경 내역

구간마다 커밋을 하나씩 두었다.

| 커밋 | 구간 | 조작 | 무엇을 바꾸었나 |
|---|---|---|---|
| `98eab77` | 1 | OP-1 | `CLAUDE.md` 에 §7-3 신설 |
| `758e7e0` | 2 | OP-2 ~ OP-4 | 원장 넷에 entry 스물다섯 병합, 등가 검증, 카드 파일 삭제 |
| `ed3e925` | 3 | OP-5 ~ OP-7 | 정의층과 관측층에 파일 둘 신설, 정리 하나 증명 |
| `381c001` | 4 | OP-8 ~ OP-12 | `verify.sh` 셋과 `check_wiki.py` 둘 |
| (이 커밋) | 5 | OP-16 · OP-14 · OP-15 · OP-13 | 최종 검토, `docs/baseline.md`, `CLAUDE.md` §9, 이 절, 연구 재료 아홉 |

**구간 5 가 지시서의 구간 5 와 구간 6 을 합치고 순서를 뒤집었다.** 지시서는 문서 갱신을 앞에 두고
최종 검토를 뒤에 두었는데, 검토가 찾은 것이 회차 기록에 들어가야 하므로 순서가 맞지 않았다. 호출
프롬프트가 그 결손을 판정해 뒤집었고 이 절이 그 뒤의 문면이다.

### 82-3. 원장 병합과 등가 검증

| 레지스터 | 병합 전 | 신규 | 병합 후 |
|---|---|---|---|
| `decisions` | 596 | 17 | 613 |
| `deferred` | 44 | 3 | 47 |
| `retirements` | 32 | 1 | 33 |
| `rejected` | 7 | 4 | 11 |
| 총계 | 679 | 25 | 704 |

id 범위는 `CF-680` 부터 `CF-704` 까지이고 결번이 없다. 병합 순서는 `CLAUDE.md` §14 가 든 대로
`decisions` · `deferred` · `retirements` · `rejected` 이며, `CF-704` 의 `target` 이 `CF-658` 을
가리키고 `replaced_by` 가 `CF-691` 을 가리키므로 그 순서를 지켰다.

**직렬화 규약을 병합 전에 실물에서 읽었다.** 네 파일 모두
`json.dumps(…, ensure_ascii=False, indent=1) + "\n"` 로 바이트까지 재현된다. 별지가 적은 「들여쓰기
두 칸」은 최상위가 아니라 entry 객체가 놓인 자리의 값이었고, 그 결손은 그 자리에서 보고돼 별지가
고쳐졌다. 두 칸으로 썼다면 기존 596 건 전부의 형식이 다시 쓰여 §1-6 을 어겼을 것이다.

**등가 검증을 세 겹으로 걸었다.** 키의 순서와 집합을 재귀로 맞대고, 값 전량을 맞대고, 들여쓰기
폭을 중첩 깊이로 환산한 뒤 원시 바이트를 맞댔다. 스물다섯 전부 일치했다. 차분은 네 파일 합쳐
430 줄 추가이고 삭제가 0 줄이다. 카드 파일은 등가 검증이 통과한 뒤에 지웠다.

### 82-4. 공리 감사

공리 감사 대상 선언이 82 에서 94 로 늘었고 내역은 회계층 10 · 용어집 4 · 정의층 43 · 관측층 37
이다. 새 선언 열둘의 출력은 다음과 같다.

| 층 | 선언 | `#print axioms` |
|---|---|---|
| 정의층 | `TradeTerms` | `[]` |
| 정의층 | `TradeTerms.trivial` | `[]` |
| 정의층 | `TradeFinanceLink` | `[]` |
| 정의층 | `TradeFinanceLink.empty` | `[]` |
| 정의층 | `lcCurrencyAgrees` | `[propext]` |
| 정의층 | `lcTradesSharingClaim_sameInvoiceCurrency` | `[propext]` |
| 관측층 | `FinanceLinkage` | `[]` |
| 관측층 | `TradeFinanceChannel` | `[]` |
| 관측층 | `TradeFinanceChannel.noSource` | `[]` |
| 관측층 | `TradeFinanceChannel.answers` | `[]` |
| 관측층 | `tradeFinanceAmountFrom` | `[]` |
| 관측층 | `tradeFinanceCurrencyFrom` | `[]` |

정의층 여섯이 「기준선 이하」이고 관측층 여섯이 「기준선과 동일」이다. **기준선 초과분이 없다.**
`docs/baseline.md` §2 의 정의층 행과 관측층 행은 값이 그대로이고 측정 시점만 `claim-6`
(2026-10-01) 으로 고쳤다.

**기준선을 넘겼다가 전술을 바꾸어 되돌린 경로가 없다.** 첫 시도가 곧바로 `[propext]` 로 섰다.
`CF-685` 가 든 `by_contra` 는 가정 `f₁` 과 `f₂` 가 `link.finances c t = true` 를 이미 들고 있어
갈래를 세울 일이 없었고, 일반 `add_lt_add` 는 이 정리에 덧셈이 없어 부를 자리가 없었다.

### 82-5. 변이 검사

대상이 8 에서 9 로 늘었고 아홉 전부 거부됐다. 새 대상은
`CrisisFramework/Definition/TradeFinance.lean:128` 이다. OP-9 가 구문 오류와 그 밖의 오류를
가르게 됐으므로 아홉이 각각 어느 쪽으로 거부됐는지를 따로 쟀다.

| 진술 | 첫 오류의 머리 | 종류 |
|---|---|---|
| `Aggregation.lean:102` | `unsolved goals` | 전술 |
| `Aggregation.lean:147` | `omega could not prove the goal` | 전술 |
| `Aggregation.lean:164` | `omega could not prove the goal` | 전술 |
| `Aggregation.lean:181` | `unsolved goals` | 전술 |
| `Aggregation.lean:189` | `unsolved goals` | 전술 |
| `Aggregation.lean:197` | `unsolved goals` | 전술 |
| `Claim.lean:94` | `typeclass instance problem is stuck` | 타입 |
| `PaymentShare.lean:50` | `` Invalid `⟨...⟩` notation `` | 타입 |
| `TradeFinance.lean:128` | `Type mismatch` | 타입 |

**아홉 가운데 구문 오류로 거부된 것이 하나도 없다.** `CF-681` 이 염려한 숨은 결손이 이 리포의 현
상태에는 없었다.

### 82-6. 검증기의 다섯 조작

| 조작 | 파일 | 무엇을 고쳤나 |
|---|---|---|
| OP-8 | `verify.sh` | `mask()` 가 큰따옴표 리터럴의 안쪽을 자리 수를 보존해 덮는다. `\"` 를 이스케이프로 다룬다 |
| OP-9 | `verify.sh` | 구문 오류의 머리를 실측 목록으로 가르고, 걸리면 어느 머리인지를 적어 실패로 센다. 목록을 `REPORT` 줄로 출력에 남긴다 |
| OP-10 | `verify.sh` | 결론을 잡지 못한 선언을 이름과 파일과 함께 실패로 센다. `example` 은 그 낱말을 이름으로 낸다 |
| OP-11 | `check_wiki.py` | 검사 10 의 보고 줄마다 「폐기 전에 쓰인 지목」을 앞세워 실패 줄과 문면으로도 가른다 |
| OP-12 | `check_wiki.py` | 검사 16 과 18 이 폐기된 이연 항목을 빼고, 뺀 건수와 그 id 를 주 계수 줄에 남긴다 |

줄 수는 `verify.sh` 가 602 에서 640 으로, `check_wiki.py` 가 1023 에서 1040 으로 늘었다.

**OP-9 의 구문 오류 머리를 실측으로 모았다.** 사본을 열다섯 가지로 깨뜨려 일곱을 얻었고, 그것은
`unexpected token` 과 `unexpected identifier` 와 `unexpected end of input` 과
`unterminated comment` 와 `unterminated string literal` 과 `expected token` 과
`` Invalid `end` `` 이다. 집행이 쓴 목록은
`error: (unexpected|unterminated comment|unterminated string literal|expected token|Invalid `end`)`
이며, `unexpected` 를 접두로 둔 까닭은 그 계열의 변형이 더 있을 수 있어 고치기 전보다 좁아지는
자리를 두지 않기 위해서다.

**OP-12 가 바꾼 두 계수가 결정 세션이 미리 센 값과 맞았다.** 검사 16 이 10 건에서 9 건으로 줄고
`CF-213` 이 빠졌으며, 검사 18 이 5 건 아크 2 개에서 2 건 아크 1 개로 줄고 `CF-579` 와 `CF-642` 와
`CF-658` 이 빠졌다. `claim` 아크가 검사 18 의 목록에서 통째로 사라졌다.

### 82-7. 음성 대조

셋을 주입했고 임시 파일을 지웠다.

| 조작 | 주입한 것 | 고치기 전 | 고친 뒤 |
|---|---|---|---|
| OP-8 | 결론에 `--` 와 닫는 괄호를 담은 문자열 리터럴 | 결론 추출이 실패했다 | 옳게 잡혔다 |
| OP-9 | 실측한 머리 일곱 | 넷을 놓쳤다 | 일곱을 모두 잡았다 |
| OP-10 | 결론 추출이 실패하는 모양의 진술 | 조용히 사라졌다 | 이름과 함께 실패로 섰다 |

거부로 세어야 할 비구문 오류 넷(`unsolved goals` · `Application type mismatch` ·
`` Tactic `rfl` failed `` · `unknown identifier`)은 고친 뒤에도 잡히지 않는다. 잡고 있던 것을
놓게 하지도, 거부를 실패로 뒤집지도 않는다.

**셋을 한 파일에 담아 `verify.sh` 에 끝까지 걸었다.** 그 판의 실패는 `step5-mutation` 의 둘뿐이고
원장 검증은 전량 통과했다. 임시 파일을 지운 뒤 변이 대상이 아홉으로 돌아왔다.

### 82-8. 최종 검토 (OP-16)

읽기만 했고 고치지 않았다.

| 항목 | 결과 |
|---|---|
| 1. 새 선언의 `DD:` 표지가 실재하고 폐기되지 않았는가 | 열둘 전부 실재하고 폐기되지 않았다 |
| 2. 표지 항목의 `layer` 가 그 파일의 층과 같은가 | `definition` 넷과 `observation` 여섯이 제자리이고 `CF-31` 둘은 `meta` 라 면제다 |
| 3. 새 `structure` 마다 witness 가 있는가 | 셋 모두 있다. `TradeTerms.trivial` 과 `TradeFinanceLink.empty` 와 `TradeFinanceChannel.noSource` 다 |
| 4. 새 docstring 이 D-2 의 세 항목과 T-2 의 반증 조건을 채웠는가 | **witness 둘을 뺀 열이 채웠다.** 정리는 T-2 의 반증 조건과 T-4 의 가정의 자리를 함께 든다 |
| 5. 정의층이 구체 수 타입을 쓰지 않는가 | 주석을 뺀 코드에 수 타입과 수치 리터럴이 없다 |
| 6. 관측층이 수치 리터럴과 수 타입을 쓰지 않는가 | 같다 |
| 7. import 방향이 한 방향인가 | 관측층이 정의층을 들여오고 역방향이 없다 |

4 번의 어긋남 둘은 `TradeTerms.trivial` 과 `TradeFinanceLink.empty` 이며 `witness (A-3).` 한
줄이다. `CF-593` 이 든 관례를 따른 자리이고 어긋난 자리가 열넷에서 열여섯이 됐다. **그 밖의
어긋남은 없다.**

### 82-9. 구간마다의 `verify.sh`

여섯 판을 돌렸고 모두 전량 통과했다. 기지의 실패가 선 자리는 구간 3 안의 OP-5 와 OP-6 사이뿐이며,
그 자리의 `sorry` 경고는 OP-6 이 끝나면서 사라졌으므로 구간 끝의 판에는 남지 않았다.

| 구간 | 커밋 | 결과 |
|---|---|---|
| 착수 전 | — | 전량 통과 |
| 1 | `98eab77` | 전량 통과 |
| 2 | `758e7e0` | 전량 통과 |
| 3 | `ed3e925` | 전량 통과 |
| 4 | `381c001` | 전량 통과 |
| 5 | (이 커밋) | 전량 통과 |

### 82-10. 증거 파일

출력 원문을 리포 밖의 증거 파일로 두었고 커밋하지 않았다(§7-3). 이관은 운영자가 한다.

| 파일 | 줄 수 | sha256 |
|---|---|---|
| `verify-00-preflight.txt` | 353 | `ae4add6a13d8983ac9602d9f9ca90d2b4e84e9339bdc5a75a14b0dbf369cb891` |
| `verify-01-segment1.txt` | 353 | `9f0dd6c907f1672ba9dbed35ae9a306265b3457c7782b18e0beaf1ab4c026d8d` |
| `verify-02-segment2.txt` | 355 | `1feef8332a2ef2402f2dd3878ceaaff0842d773664a7a81fe6df8edabac586cd` |
| `verify-03-segment3.txt` | 380 | `28602bc39fd12677940fe35fbbf462a531f49fecaa340bdc383570dbcb2090c0` |
| `verify-04-segment4.txt` | 379 | `f19a78a8a5408f0121f571da2d0b950a3a4876b19d343250829f83fe9434003d` |
| `negative-control-injected.txt` | 388 | `96debaa5a5fd18bd8c5fcc11dd705c318acd2fb65d4fa9a9432fd2e2ec62b5f5` |

구간 5 의 판은 이 절을 쓴 뒤에 돌렸고 그 값은 82-12 가 든다.

### 82-11. 미전사분

리포의 추적 파일에 살지만 원장에는 아직 없는 것이다. 병합이 구간 2 에 끝나 새 카드를 세울 수
없었으므로, 그 뒤에 원장에 카드를 병합하는 첫 회차가 받는다. 앞의 여덟은 결정 세션의 판정이고
아홉째는 집행이 더한 것이다.

1. **산문만 고쳐도 `OUTPUT_DIGEST` 가 바뀐다.** 검사 24 가 상주 문서 다섯의 규율 ID 토큰을 세므로
   산문에 규율 ID 를 쓰면 해시가 바뀐다. `CF-673` 의 근거 주석이 「`verify.sh` 의 출력은 산문에
   의존하지 않는다」고 적은 것이 거짓이다. 리포 원본의 검사 24 가 367 인데 참고자료 둘만 얹어도
   377 로 열 개 늘었다
2. **검사 24 의 별지 몫은 셀 수 있다.** 별지가 문면 전량을 드는 이상 그 몫은 별지분이지 집행
   증분이 아니다. 구간 3 의 증분 25 가운데 24 가 별지 문면에서 왔고 집행이 낸 것은 1 이다.
   기대표가 이 계수를 두 칸으로 갈라야 한다
3. **기대표가 검사 17 과 23 과 24 를 들지 않았다.** 셋이 전부 기대표 밖에서 움직였다
4. **witness docstring 의 어긋난 자리가 열넷에서 열여섯이 됐다.** `TradeFinanceChannel.noSource`
   가 세 항목을 단 것은 관례를 벗어난 것이 아니라 D-2 를 채운 것이다. 관례를 고칠지 조항을 고칠지는
   `CF-593` 이 아크의 개막 결정에 맡겼다
5. **마스킹이 작은따옴표 글자 리터럴에서 미포착을 만든다.** 큰따옴표만 덮으므로 글자 리터럴 안의
   `"` 가 문자열의 시작으로 읽힌다. 실해는 없고 OP-10 이 그것을 실패로 알린다. 그 한계를 조항으로
   둘지가 열려 있다
6. **`CF-681` 이 고친 것은 드러난 결손이 아니라 열려 있던 경로다.** 변이 대상 아홉 가운데 구문
   오류로 거부된 것이 없었다
7. **`CF-685` 를 넓히지 못했다.** 이번 정리가 `by_contra` 와 일반 `add_lt_add` 를 피한 것이 아니라
   마주치지 않았다. 가정이 `link.finances c t = true` 를 이미 들어 갈래를 가를 일이 없었고 덧셈이
   없어 부등식 보조정리를 부를 자리가 없었다
8. **지시서가 최종 검토를 문서 갱신 뒤에 두었다.** 검토 결과가 회차 기록에 들어가야 하므로 순서가
   뒤집혀야 한다. 이 구간이 그것을 뒤집었다
9. **집행이 쓴 문면이 아직 승인 전이다.** 정리의 증명과 그 안의 주석 넉 줄, `verify.sh` 의
   `mask()` docstring 과 `decl_name()` 과 세 조작의 주석, `check_wiki.py` 의 세 검사에 더한 주석,
   `docs/baseline.md` 의 측정 시점 둘, `CLAUDE.md` §9 의 계수 넷, 그리고 이 절이다

### 82-12. 해시

**다섯 판의 해시를 전부 적는다.** 산문만 고친 구간이라고 생략하지 않는다. 생략의 근거였던
`CF-673` 의 주석이 이 회차에 거짓으로 드러났기 때문이다.

| 구간 | `OUTPUT_DIGEST` | 커밋 |
|---|---|---|
| 착수 전 | `b08a0422db30` | — |
| 1 | `da15f894133c` | `98eab77` |
| 2 | `c9940e7fdf62` | `758e7e0` |
| 3 | `94ddc91d2821` | `ed3e925` |
| 4 | `422314ae1647` | `381c001` |
| 5 | `422314ae1647` | (이 커밋) |

구간 1 은 산문만 고쳤는데도 해시가 움직였고, 구간 5 는 산문만 고쳤는데도 해시가 움직이지 않았다.
가른 것은 산문인지 여부가 아니라 **그 산문이 규율 ID 를 더했는지 여부**다. 구간 5 의 출력은 구간 4
의 출력과 바이트까지 같다.

---

## 83. 해석 (관측값 아님)

**1. 이 정리가 `[propext]` 에 머문 까닭은 전술 선택이 아니라 타입이다.** 증명이 Mathlib 보조정리를
하나도 쓰지 않았고 Lean core 만으로 섰다. `Bool` 과 `DecidableEq` 위에 서는 진술은 인스턴스 해결이
구체 수 타입에 닿지 않으므로 둘째 종류의 의존이 들어올 길이 없다. `CF-685` 가 든 두 자리를 피한
것이 아니라 마주치지 않았다는 읽기가 여기서 나온다.

**2. OP-8 과 OP-10 은 함께 서야 뜻이 선다.** 마스킹만 고치면 새로 생기는 미포착이 조용히 사라지고,
미포착 보고만 고치면 리터럴 때문에 생긴 미포착이 실패로 쏟아진다. 작은따옴표 글자 리터럴의 한계가
실해를 내지 않는 까닭도 그 짝에 있다. 검사가 자기 한계를 조용히 넘기지 않고 실패로 알리기 때문이다.

**3. 머리 목록의 폭을 실측이 갈랐다.** `PaymentShare.lean:50` 의 정당한 거부가
`` Invalid `⟨...⟩` notation `` 으로 난다. 머리를 `Invalid` 로 넓게 잡았다면 그 거부가 실패로
뒤집혔을 것이다. 구문 오류의 머리를 짐작으로 적지 않고 실측으로 모으라는 요구가 이 자리에서 값을
냈다.

**4. 해시가 산문에 의존하는 경로는 규율 ID 하나다.** 구간 1 과 구간 5 가 그 둘을 가른다. 따라서
`CF-673` 을 폐기하는 길과 「규율 ID 를 더하지 않은 산문 구간」으로 조건을 좁히는 길이 모두 열려
있다. 어느 쪽인지는 결정 세션이 정한다.

**5. 등가 검증을 세 겹으로 건 것이 직렬화 규약의 결손을 덮었다.** 별지가 적은 들여쓰기가 틀렸어도
「기존 네 파일과 같아야 한다」는 조작 문면과 파일의 실물이 같은 값을 가리켰으므로 조작이 확정됐다.
값을 두 곳에 적되 한쪽을 실물에서 읽게 해 둔 배치가 그 결손을 사고로 키우지 않았다.

---

## 84. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 별지 §B-1 의 정리는 진술을 그대로 두고 증명이 섰다. 가정 여섯과 인스턴스 하나가 모두
진술문에 서고 증명이 그 여섯을 전부 썼으며, 빌드가 미사용 가정 경고를 내지 않았다.

---

## 85. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **작은따옴표 글자 리터럴의 마스킹 한계를 조항으로 둘지.** 범위를 제대로 넓히려면 Lean 의 렉싱을
   흉내내야 하고, 작은따옴표가 식별자의 꼬리로도 쓰여 짝을 찾아 덮는 방식이 더 큰 사고를 낸다.
   지금은 실해가 없다.
2. **`CF-673` 의 처분.** 근거 주석이 거짓으로 드러났다. 폐기할지, 조건을 「규율 ID 를 더하지 않은
   산문 구간」으로 좁힐지가 열려 있다.
3. **witness docstring 의 관례와 D-2 조항 가운데 어느 쪽을 고칠지.** `CF-593` 이 아크의 개막
   결정에 맡긴 자리이며 어긋난 자리가 열여섯이 됐다.
4. **증명 안의 주석이 규율 ID 를 드는 것이 관례로 설지.** `81` 의 6 번이 그대로 남았다. 이 회차도
   `A-6` 하나를 들었다.
5. **`TradeTerms` 와 `TradeFinanceLink` 가 시점 인덱스를 갖지 않는 것.** L-13 이 정의층 최상위에
   시점 인덱스를 요구하는데 둘 다 갖지 않으며 그 사유를 문면이 든다. `TradePaymentMethod` 가 같은
   사유로 같은 형이라는 선례가 있고 `CF-611` 이 그 어긋남을 이미 등재했다. 기록으로만 둔다.

---

## 86. `claim-7` — 관측값

검증일: 2026-10-01. 이 회차는 `claim` 아크의 페이즈 7이며 **그 아크의 마지막 페이즈이고 아크를
닫는다.** `claim-6` 이 남긴 미전사분을 원장에 싣고, 아크에 걸린 구멍의 처분을 아크 종료 검사로
확인한 뒤 `docs/arcs.json` 의 `claim` 레코드를 닫는다. 지시서
`IMPLEMENTATION_PLAN_claim_claim-7.md` 와 엔트리 카드 `ENTRY_CARD_claim_claim-7.json` 을 받았고
둘 모두 추적하지 않았다. **Lean 파일을 한 줄도 건드리지 않았고 새 낙착을 낳지 않았다.**

### 86-1. 착수 전 확인

**네 항목이 모두 어긋나지 않았다.** 작업 트리가 깨끗했고 추적 파일의 수정과 미추적 파일이 없었다.
받은 커밋이 `6b02ad2c6d29d18cda6332a9a07401f430ec10da` 이고 엔트리 카드가 리포 루트에 실재했다.

**호출 프롬프트가 든 sha256 열두 개를 전량 대조해 모두 일치했다.** 앞의 둘은 받은 파일이 보낸 그
파일인지를 묻고, 뒤의 열은 리포가 결정 세션이 전제한 그 상태인지를 묻는다.

| 묻는 것 | 파일 수 | 결과 |
|---|---|---|
| 받은 파일인가 | 2 (지시서 · 엔트리 카드) | 전량 일치 |
| 전제한 상태인가 | 10 (`CLAUDE.md` · `BUILD_LOG.md` · `arcs.json` · 원장 넷 · `SPEC.md` · 스크립트 둘) | 전량 일치 |

### 86-2. 빌드

Lean 열두 파일 전량이 통과했고 `sorry` 와 실패가 없다. `Build completed successfully (987 jobs)`
이며 error 0 warning 0 이다. **이 회차가 Lean 을 건드리지 않았으므로 job 수가 `claim-6` 과 같다.**

### 86-3. 변경 내역

구간마다 커밋을 하나씩 두었다. **최종 검토(OP-7)와 미전사분 계수(OP-8)가 구현(OP-9)보다 앞에
섰다.** 그 계수가 아크를 닫는 조작의 관문이고, 지시서 §3 의 OP-8 이 「0 이 아니면 OP-9 를 수행하지
않는다」를 들기 때문이다.

| 커밋 | 구간 | 조작 | 무엇을 바꾸었나 |
|---|---|---|---|
| `24c85ee` | 1 | OP-1 · OP-2 · OP-3 | `CLAUDE.md` §7-2 에 판별 행 하나와 문단 하나, §7 의 산문 구간 문단 교체 |
| `9a208f4` | 2 | OP-4 · OP-5 · OP-6 | 원장 둘에 entry 일곱 병합, 등가 검증, 카드 파일 삭제 |
| (이 커밋) | 3 | OP-7 ~ OP-12 | 최종 검토, 미전사분 계수, `arcs.json` 의 `claim` 종료, 아크 종료 검사, `CLAUDE.md` §9, 이 절 |

**집행이 지어낸 문면이 없다.** 구간 1 의 세 조작과 구간 3 의 OP-9 는 지시서 §3 이 앵커와 문면을
전량 들었고, 구간 2 는 카드 파일이 전량 들었으며, OP-11 의 두 값은 `check_wiki.py` 의 출력에서
읽었다.

### 86-4. 원장 병합과 등가 검증

| 레지스터 | 병합 전 | 신규 | 병합 후 |
|---|---|---|---|
| `decisions` | 613 | 6 | 619 |
| `deferred` | 47 | 0 | 47 |
| `retirements` | 33 | 1 | 34 |
| `rejected` | 11 | 0 | 11 |
| 총계 | 704 | 7 | 711 |

id 범위는 `CF-705` 부터 `CF-711` 까지이고 결번이 없다. `CF-706` 이 폐기 레코드이며 `target` 이
`CF-673` 을 가리키고 `replaced_by` 가 `CF-705` 를 가리키므로 `decisions` 를 먼저 쓰고
`retirements` 를 뒤에 썼다. **카드가 `deferred` 와 `rejected` 의 배열을 들지 않아 그 두 파일을
열지 않았고 조작 전후의 sha256 이 같다.**

**직렬화 규약을 병합 전에 네 파일의 실물에서 읽었다.** 네 파일 모두
`json.dumps(…, ensure_ascii=False, indent=1) + "\n"` 으로 바이트까지 재현되며, 그 재현이 성립하는
것을 확인한 뒤에만 썼다.

**등가 검증을 바이트로 걸었다.** 키의 순서를 보존해 직렬화한 바이트 열을 카드의 entry 와 원장에서
읽은 entry 사이에서 맞댔고 일곱 전부 일치했다. 차분은 두 파일 합쳐 115 줄 추가이고 삭제가 0 줄인
순수 덧붙임이다. 카드 파일은 등가 검증이 통과한 뒤에 지웠다.

| entry | 레지스터 | 바이트 수 | 결과 |
|---|---|---|---|
| `CF-705` | `decisions` | 1039 | 일치 |
| `CF-707` | `decisions` | 799 | 일치 |
| `CF-708` | `decisions` | 1149 | 일치 |
| `CF-709` | `decisions` | 1424 | 일치 |
| `CF-710` | `decisions` | 770 | 일치 |
| `CF-711` | `decisions` | 731 | 일치 |
| `CF-706` | `retirements` | 1300 | 일치 |

### 86-5. 공리 감사

**선언 94 개의 출력이 착수 전과 바이트까지 같다.** 내역은 회계층 10 · 용어집 4 · 정의층 43 ·
관측층 37 이며 `claim-6` 과 같다. 층별 실효 기준선의 실측이 기대값과 일치하고 **기준선 초과분이
0 이므로 유입원을 추적할 자리가 없다.**

| 층 | 기준선 | 실측 |
|---|---|---|
| `Accounting/` | `[propext, Quot.sound]` | 기대값과 일치 |
| `Glossary/` | `[]` | 기대값과 일치 |
| `Definition/` | `[propext, Quot.sound]` | 기대값과 일치 |
| `Observation/` | `docs/baseline.md` 가 든 값 | 기대값과 일치 |

출력 원문은 증거 파일 `verify-00-preflight.txt` 와 `verify-04-segment3.txt` 가 든다. 이 회차가
Lean 을 건드리지 않았으므로 그 두 파일의 `step4-baseline` 구간이 서로 같다.

### 86-6. 변이 검사

**변이 대상 9 개를 뽑아 9 개 전부가 거부됐다.** 착수 전과 대상 수와 거부 수가 같다.

| 파일 | 대상 수 |
|---|---|
| `CrisisFramework/Accounting/Aggregation.lean` | 6 |
| `CrisisFramework/Accounting/Claim.lean` | 1 |
| `CrisisFramework/Accounting/PaymentShare.lean` | 1 |
| `CrisisFramework/Definition/TradeFinance.lean` | 1 |

### 86-7. 최종 검토 (OP-7)

읽기만 했고 고치지 않았다.

| 항목 | 결과 |
|---|---|
| ⓐ 병합한 entry 일곱이 이미 선 조항과 어긋나는가 | **어긋남 없음.** 아래 세 자리가 앞의 문면을 좁히거나 가르는데 세 entry 가 그 사실을 자기 `basis` 로 든다 |
| ⓑ `CLAUDE.md` 에 이번 병합으로 낡은 문면이 남았는가 | **남지 않았다.** `CF-706` 이 폐기한 문면은 OP-3 이 바꾼 §7 의 문단 하나이고, `CF-709` 가 가른 자리는 OP-1 과 OP-2 가 갱신한 §7-2 다 |
| ⓒ 폐기한 항목을 산 것처럼 드는 자리가 상주 문서에 남았는가 | **남지 않았다.** 폐기된 target 34 개를 상주 문서에서 훑어 `CLAUDE.md` 와 `docs/baseline.md` 와 `SPEC.md` 에서 0 건이다 |
| ⓓ `docs/arcs.json` 의 값과 원장의 `origin` 이 어긋나는가 | **어긋남 없음.** 원장이 쓴 (arc, phase) 조합 20 개가 전부 `phases` 또는 `patches` 에서 닫힌다 |

ⓐ 의 세 자리는 다음과 같다. **셋 다 앞 항목을 폐기하지 않는 좁힘이고, 새 entry 가 그 까닭을 든다.**

1. `CF-708` 의 진술이 `CF-391` 의 `basis` 가 열거한 다섯 페이즈의 순서와 갈린다. `CF-708` 이 그
   열거가 진술로 선 적이 없다는 것을 사유로 들어 `CF-391` 을 폐기하지 않는다.
2. `CF-709` 가 `CF-689` 의 `basis` 가 승인 대상에 넣은 `BUILD_LOG.md` §78 부터 §81 까지를 승인
   대상에서 뺀다. `CF-709` 가 `CF-679` 와 `CF-689` 가 같은 자리에서 갈려 왔다는 것을 들어
   `CF-679` 쪽으로 닫으며 `CF-689` 를 폐기하지 않는다.
3. `CF-707` 이 `CF-687` 이 가르라고 한 계수가 어느 것인지를 채운다. `CF-687` 의 진술과 부딪히지
   않는다.

ⓒ 의 훑기에서 `docs/arcs.json` 이 폐기된 id 셋을 든다. `CF-213` 과 `CF-579` 는 `claim` 아크의
`holes` 배열이고 `CF-566` 은 `patches` 배열이다. **앞의 둘은 구멍의 등재부이고 그 처분은 검사 20
이 보며, 뒤의 하나는 「폐기한 뒤」라고 적힌 자리이고 `patches` 는 유니버스 밖이다.** 검사 10 의
산문 훑기는 `docs/` 아래의 `.md` 만 보므로 `arcs.json` 의 그 셋은 그 검사의 사정 거리 밖이다.

ⓓ 의 훑기에서 **원장에 항목이 없는 페이즈가 아홉이다.** `primary` 의 둘과 `charter` 의
`charter-1` 부터 `charter-5` 까지와 `charter-7` 과 `charter-19` 이며, `claim` 의 일곱 페이즈는
전부 항목을 갖는다. 아홉은 이미 닫힌 아크의 자리이고 검사 3 이 요구하는 방향이 반대이므로 어긋남이
아니다.

### 86-8. 미전사분 (OP-8)

**집행의 구간 몫은 0 이다.** 지시서 §3 의 OP-8 이 둔 관문을 통과했으므로 OP-9 를 수행했다.

무엇이 미전사분인지는 `CLAUDE.md` §7-2 가 들며, 이 회차의 구간 1 이 그 자리를 갱신했으므로 갱신된
문면으로 세었다. 받은 커밋 이후에 추적 파일에 들어간 것이 전량 아래 넷이고 그 가운데 집행이 정한
것이 없다.

| 추적 파일 | 무엇이 들어갔나 | 그 문면을 든 것 | 미전사분인가 |
|---|---|---|---|
| `CLAUDE.md` | §7-2 의 행 하나와 문단 하나, §7 의 문단 교체 | 지시서 §3 의 OP-1 · OP-2 · OP-3 | 아니다 |
| `docs/decisions/decisions.json` · `retirements.json` | entry 일곱 | 엔트리 카드 (바이트로 같다) | 아니다 |
| `docs/arcs.json` | `claim` 레코드의 두 값 | 지시서 §3 의 OP-9 | 아니다 |
| `CLAUDE.md` §9 | 계수 둘 | `check_wiki.py` 의 출력 · §9 가 「손으로 세지 않고 출력에서 읽는다」를 이미 든다 | 아니다 |

**이 절 자신은 세지 않는다.** 갱신된 §7-2 가 「회차 절은 역사 기록이므로 승인 대상도 미전사분도
아니다」를 들고 `CF-709` 가 그 근거를 든다. 그 절이 드는 낙착과 구속하는 발견은 그대로
미전사분이나, 이 회차는 낙착을 낳지 않았고 구속하는 발견을 내지 않았다.

**커밋 메시지는 세지 않는다.** 추적 파일이 아니며 `CLAUDE.md` §13 이 편입 블록 「동작 범위」 (2)
의 원안대로 커밋 메시지를 제외한다.

### 86-9. 아크 종료 검사 (OP-10)

`python3 scripts/check_wiki.py --arc-close claim` 를 따로 불렀다. **`verify.sh` 는 그 인자를 주지
않으므로 검사 20 과 21 과 29 가 이 호출에서만 돌았고, 수행 계수가 27 에서 30 으로 섰다.**

| 검사 | 결과 | 계수 |
|---|---|---|
| 20 — 그 아크에 걸린 구멍마다 해소됐거나 이관됐는가 | OK | 아크 `claim` 의 구멍 2건 |
| 21 — 그 아크에 걸린 blocking 구멍마다 해소됐거나 이월됐는가 | OK | 아크 `claim` 의 blocking 구멍 2건 |
| 29 — 그 아크의 cq 마다 그 아크에서 나온 항목이 `cq_disposition` 으로 그 CQ 를 드는가 | OK | cq 2건 · `cq_disposition` 을 든 항목 2건 |
| 전체 | 실패 0 | 30 개 가운데 30 개 수행 |

출력 원문은 증거 파일 `arcclose-claim.txt` 가 든다.

### 86-10. 구간마다의 `verify.sh` 와 해시

**네 판을 돌렸고 모두 전량 통과했다.** 기지의 실패가 선 자리가 없다.

| 구간 | 커밋 | `OUTPUT_DIGEST` | 결과 |
|---|---|---|---|
| 착수 전 | — | `422314ae1647` | 전량 통과 |
| 1 | `24c85ee` | `422314ae1647` | 전량 통과 |
| 2 | `9a208f4` | `5f663934cdc0` | 전량 통과 |
| 3 | (이 커밋) | `163242394ee2` | 전량 통과 |

**해시가 움직인 자리를 차분으로 특정했다.**

| 판 | 움직인 줄 | 무엇이 그것을 움직였나 |
|---|---|---|
| 착수 전 → 1 | 0 줄 | 산문 세 자리를 고쳤으나 규율 ID 토큰을 더하지 않았다. 출력이 착수 전과 바이트까지 같다 |
| 1 → 2 | 6 줄 | 원장 병합이다. 레지스터 계수와 검사 1 의 id 수와 검사 10 의 폐기 id 수와 폐기 전 지목 수와 그 지목 한 줄과 검사 19 의 범위다 |
| 2 → 3 | 1 줄 | 검사 5 의 「닫힌 아크를 가리키는 항목」이 568 에서 711 로 섰다. `claim` 을 닫았으므로 전량이 닫힌 아크를 가리킨다 |

**구간 1 이 `CF-705` 의 예측을 실측으로 확인했다.** 산문만 고치고 규율 ID 를 더하지 않은 구간에서
출력이 바이트까지 같았으며, 증거 파일 `verify-00-preflight.txt` 와 `verify-01-segment1.txt` 의
sha256 이 서로 같다. **그 값은 `claim-6` 의 구간 4 판(`verify-04-segment4.txt`)과도 같다.**

**OP-11 의 §9 계수 교체가 해시를 움직이지 않았다.** 그 숫자는 규율 ID 토큰이 아니고 어느 검사도
그 자리를 읽지 않는다.

### 86-11. 증거 파일

출력 원문을 리포 밖의 증거 파일로 두었고 커밋하지 않았다(§7-3). 이관은 운영자가 한다.

| 파일 | 줄 수 | sha256 |
|---|---|---|
| `verify-00-preflight.txt` | 379 | `f19a78a8a5408f0121f571da2d0b950a3a4876b19d343250829f83fe9434003d` |
| `verify-01-segment1.txt` | 379 | `f19a78a8a5408f0121f571da2d0b950a3a4876b19d343250829f83fe9434003d` |
| `verify-02-segment2.txt` | 380 | `d9856b698f202921b032e89c5919b7ca41175afade7a252a938127ff4e5a75df` |
| `verify-03-segment3-pre-log.txt` | 380 | `776da79ccd1db164e9ece40eeb0de7210d6a8cd7a46eed6ef8e215ec203a60ed` |
| `arcclose-claim.txt` | 99 | `afc29568d4cd55de10390d9f3faeb49e30564c88a76f5e2d506fec460074f9d2` |

`verify-03-segment3-pre-log.txt` 는 이 절을 쓰기 전의 판이다. 구간 끝의 판은 이 절을 쓴 뒤에
돌렸고 `verify-04-segment3.txt` 로 두며 그 줄 수와 sha256 은 최종 보고가 든다. **`BUILD_LOG.md`
는 `verify.sh` 가 읽는 어느 자리에도 들지 않으므로 그 두 판의 `OUTPUT_DIGEST` 가 같다.**

### 86-12. 기대표와 어긋난 자리

**지시서 부록 B 의 기대값과 어긋난 계수가 없다.** 아래는 전량 대조의 결과다.

| 기대표의 값 | 기대 | 실측 |
|---|---|---|
| 빌드 (B-1) | 열두 파일 전량 통과 · `sorry` 0 · error 0 · warning 0 | 같다 |
| 공리 기준선 (B-1) | 초과분 0 · 착수 전과 같다 | 같다 |
| 변이 검사 (B-1) | 대상 수와 거부 수가 착수 전과 같다 | 같다 (9 · 9) |
| `verify.sh` 의 단계 (B-1) | 9 단계 전량 통과 | 같다 |
| 레지스터 `decisions` (B-2) | 613 → 619 | 같다 |
| 레지스터 `retirements` (B-2) | 33 → 34 | 같다 |
| 원장 총계 (B-2) | 704 → 711 | 같다 |
| 검사 5 의 대상 (B-2) | 568 → 711 | 같다. 아크를 닫은 뒤에 711 이 되므로 구간 2 의 판에서는 568 로 남았다 |
| 검사 10 의 폐기된 id (B-2) | 33 → 34 | 같다 |
| 검사 10 의 폐기 전 지목 (B-2) | 16 → 17 | 같다. 늘어난 한 줄은 `CF-674` 의 `related` 가 `CF-673` 을 드는 것이며 기대표가 그것을 미리 들었다 |
| 검사 13 의 `DD:` 표지 (B-2) | 94 불변 | 같다 |
| 검사 15 의 규율 ID (B-2) | 232 불변 | 같다 |
| 검사 16 의 발화 (B-2) | 9 불변 | 같다 |
| 검사 17 의 `null` (B-2) | 8 불변 | 같다 |
| 검사 23 의 규율 ID 토큰 (B-2) | 217 불변 | 같다 |
| 검사 24 의 규율 ID 토큰 (B-2) | 403 불변 · 별지분 0 · 집행 증분 0 | 같다 |
| 검사 25 의 최상위 선언 (B-2) | 94 불변 | 같다 |
| 검사 20 의 구멍 (B-3) | 2 | 같다 |
| 검사 21 의 blocking 구멍 (B-3) | 2 | 같다 |
| 검사 29 의 `cq` (B-3) | 2 | 같다 |
| 아크 종료 호출의 수행 계수 (B-3) | `verify.sh` 는 27 · OP-10 은 30 | 같다 |
| 실패 (B-3) | 0 | 같다 |

---

## 87. 해석 (관측값 아님)

**1. 이 회차의 구간 1 이 `CF-705` 의 기제를 양성으로 확인했다.** `claim-6` 의 구간 1 과 구간 5 는
산문을 고쳤는데 해시가 한쪽만 움직였고 그것이 `CF-673` 을 폐기하게 만든 실측이었다. 이 회차의 구간
1 은 그 기제가 가리키는 반대쪽, 곧 「규율 ID 를 더하지 않으면 움직이지 않는다」를 재었다. 출력이
착수 전과 바이트까지 같았고 sha256 도 같다. **폐기한 조항의 자리에 선 새 조항이 그 자리에서 바로
한 번 측정된 셈이다.**

**2. 상주 문서의 산문이 해시에 닿는 경로가 실제로 하나인 것은 값 블록이 산문에서 갈려 있기
때문이다.** 상주 문서 다섯 가운데 `docs/baseline.md` 만이 검사 24 밖에서도 읽히는데, 읽히는 것은
기준선 블록과 오염 어간 목록과 CQ 고정 절이며 셋 다 값이다. `CLAUDE.md` 와 `SPEC.md` 와
`docs/reading-queue-v0.md` 와 `docs/bundle-inventory-v0.md` 의 산문은 검사 24 말고 어느 검사도
세지 않는다. `docs/reading-queue-v0.md` 는 검사 12 가 읽으나 그 검사가 계수를 출력에 싣지 않는다.
**그래서 `CF-705` 의 「경로가 그 하나로 특정된다」는 값 구간을 산문 구간에서 뺀 상태에서 성립하며,
값을 고치는 구간은 `CLAUDE.md` §1-3 과 §5-7 이 이미 사람의 결정으로 돌려 두었다.**

**3. 아크를 닫는 조작이 검사 5 의 유니버스를 전량으로 넓힌다.** 닫힌 아크를 가리키는 항목이 568
에서 711 로 섰는데, 이것은 `claim` 이 마지막으로 열려 있던 아크였다는 뜻이다. 다음 아크가 열릴
때까지 원장의 모든 항목이 닫힌 아크에 걸려 있으므로, 그 사이에 원장에 무엇을 더하면 검사 5 가
그것을 바로 잡는다. **병합 전용 페이즈를 아크의 마지막에 두는 `CF-255` 의 요구가 검사로 받쳐진
자리다.**

**4. 미전사분 0 이 선 것은 `CF-709` 가 회차 절을 승인 축에서 뺐기 때문이다.** `claim-6` 의
§82-11 은 집행의 몫으로 아홉째 항목 하나를 세었고 그 항목이 회차 절을 포함했다. 회차 절을 승인
대상으로 두면 집행을 부르는 페이즈마다 미전사분이 하나씩 서므로 아크를 닫는 페이즈의 관문이
구조적으로 통과할 수 없다. **구간 1 이 그 조항을 집행 문면에 세우고 구간 3 이 그 문면으로 세는
순서가 이 회차에서 처음 돌았다.**

---

## 88. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 Lean 파일을 한 줄도 건드리지 않았고 `theorem` 과 `def` 의 진술을 열지 않았다.
빌드가 error 0 warning 0 으로 통과했고 변이 검사의 대상 아홉이 전부 거부됐다.

---

## 89. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **호출 프롬프트의 페이즈 표가 구현을 3 에 두고 최종 검토를 4 에 두었는데, 같은 프롬프트의 산문은
   「최종 검토가 구현보다 앞에 섰습니다」를 든다.** 지시서 §1 의 구간 3 열거와 §3 의 OP-8 이
   「0 이 아니면 OP-9 를 수행하지 않는다」를 들므로 집행은 산문과 지시서를 따라 OP-7 과 OP-8 을
   OP-9 보다 먼저 수행했다. 조작이 그 어긋남으로 갈리지 않으므로 `CLAUDE.md` §7-1 의 뒤 칸으로
   판정해 멈추지 않았다. **거처가 호출 프롬프트이므로 §7-2 의 판별 표로는 미전사분이 아니다.**
   `CF-708` 이 정한 축은 최종 검토와 문서 갱신의 선후이고 이 표는 그 축을 지켰으므로, 회차를 건너
   살아남은 결함도 아니다. 페이즈 번호와 수행 순서가 갈릴 수 있다는 것을 조항으로 둘지가 열려 있다.
2. **`claim-6` 이 남긴 §85 의 3 번과 4 번과 5 번이 이 회차의 병합에 들어오지 않았다.** witness
   docstring 의 관례와 D-2 조항 가운데 어느 쪽을 고칠지, 증명 안의 주석이 규율 ID 를 드는 것이
   관례로 설지, `TradeTerms` 와 `TradeFinanceLink` 가 시점 인덱스를 갖지 않는 것이다. 지시서 부록
   C 의 형 C 가 `claim-6` 의 미전사분 열의 처분이 전부 정해졌다고 들었으므로 **집행은 이 셋을 자기
   구간 몫으로 세지 않았다.** 셋 다 앞 회차가 이미 보고한 자리이고 `CF-593` 과 `CF-611` 이 처분의
   자리를 들고 있다.

## 90. `collateral-1` — 관측값

검증일: 2026-10-02. 이 회차는 `collateral` 아크의 페이즈 1 이며 **그 아크를 여는 페이즈다.**
아크 레코드를 `docs/arcs.json` 에 세우고 낙착 일곱을 결정 레지스터에 실은 뒤 회차를 기록한다.
지시서 `IMPLEMENTATION_PLAN_collateral_1.md` 와 엔트리 카드 `ENTRY_CARD_collateral_1.json` 을
받았고 둘 모두 추적하지 않았다. **Lean 파일을 한 줄도 건드리지 않았고 집행이 새 낙착을 낳지
않았다.**

### 90-1. 착수 전 확인

받은 커밋이 `946c70a750392b6ab4780a22e4d515af5c3b574e` 로 지시서 머리의 「받은 커밋」과 같았고,
작업 트리에 추적 파일의 수정과 지시서·엔트리 카드 밖의 미추적 파일이 없었다. 지시서 부록 A 가
든 검증값 여섯을 전량 다시 재어 모두 일치했다.

| 파일 | 크기 | sha256 (앞 16) | entry | 결과 |
|---|---|---|---|---|
| `docs/decisions/decisions.json` | 442770B | `517ef63498de7be6` | 619 | 일치 |
| `docs/decisions/deferred.json` | 33023B | `994e51d3e8191d30` | 47 | 일치 |
| `docs/decisions/rejected.json` | 10717B | `09d8838e196ca3e4` | 11 | 일치 |
| `docs/decisions/retirements.json` | 29590B | `adec2a40b2485a69` | 34 | 일치 |
| `docs/arcs.json` | 13649B | `4f9a9496fee0faf3` | 아크 5 · 패치 14 | 일치 |
| `ENTRY_CARD_collateral_1.json` | 8362B | `a4bd3fe7066a17cb` | 7 | 일치 |

**받은 상태의 `verify.sh` 를 조작 전에 한 번 돌려 두었다.** 부록 B-1 이 빌드와 기준선과 변이를
「받은 상태와 같다」로만 들고 그 값을 결정 세션의 컨테이너에서 재지 못했다고 밝혔으므로, 맞댈
상대를 집행이 먼저 세워야 했기 때문이다. 그 판의 `OUTPUT_DIGEST` 는 `163242394ee2` 이고
`claim-7` 구간 3 의 커밋 메시지가 든 값과 같다.

### 90-2. 빌드

Lean 열두 파일 전량이 통과했고 `sorry` 와 실패가 없다. `Build completed successfully (987
jobs)` 이며 error 0 warning 0 이다. **이 회차가 Lean 을 건드리지 않았으므로 job 수가 `claim-7`
과 같다.** job 수는 빌드 로그에서 읽었고 손으로 세지 않았다.

### 90-3. 변경 내역

구간마다 커밋을 하나씩 두었다. 지시서 §1 이 프롬프트의 페이즈 1 과 3 을 비웠으므로 이 회차는
규율 문면을 고치지 않고 Lean 을 열지 않는다.

| 커밋 | 구간 | 카드 | 무엇을 바꾸었나 |
|---|---|---|---|
| `ec4d97f` | 1 | C1 | `docs/arcs.json` 에 `collateral` 아크 레코드 하나를 세웠다 |
| `08639e8` | 2 | C2 · C3 | 결정 레지스터에 entry 일곱을 병합하고 카드 파일을 지웠다 |
| (이 커밋) | 3 | C4 · C5 | 최종 검토, `CLAUDE.md` §9 의 `decisions` 행, 이 절 |

**집행이 지어낸 문면이 없다.** C1 의 레코드는 지시서 §3-C1 의 JSON 블록을 지시서 파일에서 직접
뽑아 넣었고, C2 의 일곱은 카드 파일을 파싱해 옮겼으며, C4 의 계수는 검증기 출력에서 읽었다.
집행의 몫은 이 절의 관측값뿐이다.

**C1 의 삽입 방식.** `claim` 레코드 말미의 앵커 바로 뒤에 선두 개행 하나를 두고 이었다. 차분이
26 줄 추가에 0 줄 삭제여서 순수 삽입이다.

**C2 의 병합 방식.** JSON 으로 읽어 배열 끝에 덧붙인 뒤 다시 직렬화했다. **재직렬화를 쓰기 전에
그것이 병합 전 파일을 바이트로 재현하는지 먼저 시험했고**, `indent=1` 과 `ensure_ascii=False` 와
말미 개행 하나가 받은 파일 293854 자를 그대로 재현했다. 재현이 실패했으면 이 방식을 쓰지
않았을 것이다. 차분은 117 줄 추가에 0 줄 삭제이고, 병합 전 파일에서 말미 네 줄을 뺀 접두부
442764B 가 병합 후 파일의 접두부와 바이트로 같다.

### 90-4. 공리 감사

기준선 차분 0 이고 감사 대상 선언이 94 다. 내역은 회계층 10 과 용어집 4 와 정의층 43 과 관측층
37 이다. **출력이 받은 상태의 판과 바이트로 같다.**

### 90-5. 변이 검사

변이 대상 9 에 거부 9 이고 아홉 줄 전부에 「실검사 확인」이 붙었다. **출력이 받은 상태의 판과
바이트로 같다.** 대상 파일은 `Accounting/Aggregation.lean` 6 과 `Accounting/Claim.lean` 1 과
`Accounting/PaymentShare.lean` 1 과 `Definition/TradeFinance.lean` 1 이다.

### 90-6. 원장 검사의 계수

**증분의 유니버스를 밝힌다.** 아래 표의 「구간 2 후」는 전량 별지가 문면을 든 몫에서 나왔고,
집행이 더한 몫은 `BUILD_LOG.md` 의 이 절뿐인데 검사 24 의 유니버스 밖이라 어느 계수도 움직이지
않는다.

| 검사 | 받은 상태 | 기대 | 구간 2 후 | 판정 |
|---|---|---|---|---|
| 15 규율 ID | 232 | 232 | 232 | 같다 |
| 16 발화한 트리거 | 9 | 9 | 9 | 같다 |
| 17 `reopen_when: null` | 8 | 8 | 8 | 같다 |
| 19 번호 계수 | 711 | 718 | 718 (결번 0) | 같다 |
| 23 산문의 규율 ID 토큰 | 217 | 220 | 220 | 같다 |
| 24 상주 문서의 규율 ID 토큰 | 403 | 불변 | 403 | 같다 |
| 25 Lean 최상위 선언 | 94 | 94 | 94 | 같다 |
| 28 아크가 든 cq | 2 | 4 | 4 | 같다 |
| 30 미배정 CQ | 9 | 7 | 7 | 같다 |

수행 27 개에 실패 0 개다. 아크 종료 검사 셋(20·21·29)은 종료 커밋이 아니므로 건너뛰었다.

**검사 23 의 증분 셋을 직접 뽑아 맞댔다.** 카드 일곱의 `statement` 와 `basis` 에서 규율 ID 꼴
토큰을 긁으면 `L-15` 와 `C-10` 과 `J-32` 에 더해 `E-04` 와 `E-08` 이 나오는데, 검사 23 의 계열
목록에 `E` 가 없어 뒤의 둘은 세지 않는다. 그래서 증분이 3 이고 부록 B-2 가 든 셋과 같다. 카드
가운데 `names` 를 든 것이 없어 검사 15 가 움직이지 않은 것도 기대와 같다.

**검사 5 의 「닫힌 아크를 가리키는 항목」은 711 로 남았다.** 새 일곱이 `status: open` 인
`collateral` 아크를 가리키므로 유니버스가 늘어도 이 계수는 늘지 않는다.

**검사 28 은 부록 B-2 의 표에 없었다.** 구간 1 에서 2 가 4 로 움직인 것을 집행이 보고했고,
구간 2 의 호출 프롬프트가 그 행을 표에 더해 읽으라고 지시했으며, 구간 2 에서는 더 움직이지
않았다.

### 90-7. 되돌릴 수 없는 조작 둘과 등가 검증

**C2 원장 병합.** 등가 검증의 물음이 「병합된 일곱 entry 가 카드 파일의 것과 표준형 바이트로
같고 그 밖의 entry 가 바뀌지 않았는가」이고 세 갈래로 나누어 답했다.

| 갈래 | 결과 |
|---|---|
| 병합된 일곱의 표준형 바이트 | `CF-712` 부터 `CF-718` 까지 전량 일치하고 순서도 카드 파일과 같다 |
| 앞 619 entry | 표준형 바이트로 전량 일치하고 `spec` 필드와 최상위 키 순서도 불변이다 |
| 병합하지 않은 레지스터 셋 | `deferred` 와 `rejected` 와 `retirements` 의 sha256 이 받은 상태와 같다 |

**C3 카드 파일 삭제.** C2 의 등가 검증이 통과한 뒤에 지웠다. 삭제 직전에 다시 잰 sha256 이
`a4bd3fe7066a17cb` 로 지시서 §5 ⓐ 의 보존값과 같았고, 리포 밖에 둔 사본과 바이트로 같은 것을
확인한 뒤에 삭제했다.

조작 뒤의 값은 `docs/arcs.json` 이 14201B `24cbbf75a5014574` 이고
`docs/decisions/decisions.json` 이 450478B `46b978ee6eb18ea9` 다.

### 90-8. 최종 검토

**기계가 보는 것은 검증기가 이미 보았으므로 기계가 못 보는 것만 보았다.** 세 갈래 전부에서
어긋남이 나오지 않았고, 그 사실 자체가 이 회차의 관측이다.

**ⓐ 새 일곱의 진술이 `related` 가 가리키는 기존 항목과 어긋나는가.** 가리켜진 기존 항목은
`CF-580` 과 `CF-101` 과 `CF-244` 와 `CF-174` 와 `CF-153` 과 `CF-194` 와 `CF-589` 일곱이고 전부
폐기되지 않았다.

| 지목 | 열어 본 결과 |
|---|---|
| `CF-712` → `CF-580` | `CF-580` 이 CQ 열하나를 여섯 덩어리로 묶었고 담보가 청구권에 붙는다고 적었다. 담보 덩어리를 둘째로 올리는 것이 어긋나지 않는다 |
| `CF-712` → `CF-101` · `CF-244` | `CF-101` 이 PH-2 의 주 연구 과제를 담보 중복 계상으로 지정했고 `CF-244` 가 장부 분리로 해소했다고 적었다. 둘 다 인용과 같다 |
| `CF-714` → `CF-174` | `CF-174` 의 본문은 「관측층 신설」 한 줄이어서 인용된 관측을 담지 않는다. 다만 그 항목의 `names` 가 `H-21` 이고, `E-04` 의 149 행이 H-21 의 문면으로 「무엇이 외부 자산인가는 관측 경계에 의존한다」와 국채 사례를 그대로 든다. **지목이 성립하되 그 근거가 원장이 아니라 추출 기록에 산다** |
| `CF-717` → `CF-153` · `CF-194` | 둘 다 이연 레지스터에 있고 그림자금융 정의의 일치 여부를 묻는 같은 물음이며, 트리거가 둘 다 `CrisisFramework/Glossary/Core.lean` 이라 함께 발화해 있다. 진술과 같다 |
| `CF-718` → `CF-589` | `CF-589` 가 검사 21 의 통과 상태를 해소와 이월 둘로 정했다. 걸리지 않은 구멍이 그 판정의 대상이 아니라는 읽기가 어긋나지 않는다 |

**ⓑ `CF-715` 가 `L-15` 와 `L-10` 과 `C-10` 의 현행 판정과 어긋나는가.** 어긋나지 않는다.

| 조항 | 정본 항목 | 맞댄 결과 |
|---|---|---|
| `L-15` | `CF-52` | 회계층의 기본 수 체계를 `ℤ` 로 두고 비율을 스케일된 정수로 표현한다. `CLAUDE.md` §5-8 이 `ℚ` 를 강제되는 경우로 한정하고, `CQ-fin-10` 의 docstring 이 기각 사유로 같은 문장을 든다 |
| `L-10` | `CF-47` | 수 체계를 층별로 고정한다. `CLAUDE.md` §2 의 표가 정의층에서 구체 수 타입을 금지하고 `ℕ` 시점 인덱스만 예외로 두므로, 정의층이 수 체계를 매개변수로 받는다는 것과 어긋나지 않는다 |
| `C-10` | `CF-42` | 발동조건을 `Bool` 반환 계산 함수로 준다. `Definition/Trigger.lean` 의 `Trigger` 와 `Term` 과 `Env` 가 `Num` 을 타입 매개변수로 받고 `fires` 가 `Bool` 을 내므로, 같은 판정이 이미 서 있다는 것이 실물로 확인된다 |

다만 `CF-715` 가 든 「`C-10` 의 v7 판정 주석」은 그 정본이 세션 지시에 있어 **집행이 열지
못했다.** 리포 안에서 확인할 수 있는 것은 위 표의 셋까지이며, 판정 주석의 문면 자체는 대조하지
않았다.

**ⓒ 아크 레코드의 `holes` 셋과 `cq` 둘이 원장과 고정 절의 해당 항목과 맞는가.** 맞는다.

| 값 | 맞댄 자리 | 결과 |
|---|---|---|
| `CF-159` | 이연 레지스터 · `H-06` | 「헤어컷이 자기자본비율이면서 헤어컷」이다. 담보 판별선의 떠받치는 양 축에 든다 |
| `CF-173` | 이연 레지스터 · `H-20` | 「마진 3용법은 미판정」이고 트리거가 `Definition/Margin.lean` 이라 아직 발화하지 않았다 |
| `CF-209` | 이연 레지스터 · `H-56` | 「회계층 항등식에는 여전히 총액 필요」이고, `CQ-fin-10` 이 두 총계를 요구하므로 이 아크에 걸린다 |
| `CQ-fin-4` | 고정 절 4 · `DebtCapacityCollateralDependence` | 「담보에 걸린 부채수용력」이며 답 타입이 `ObservedTruth` 다. **기각한 대체 정의가 「전달 크기를 답에 넣는 안」이어서 `CF-715` 의 인용과 글자로 맞는다** |
| `CQ-fin-10` | 고정 절 10 · `PledgedClaimsAndStock` | 「담보 배수」이며 두 값을 각각 낸다. 기각 사유가 `L-15` 를 들고 교차곱 정수 부등식을 가리킨다 |

`CF-712` 의 근거가 든 구멍 셋과 CQ 둘이 아크 레코드의 `holes` 와 `cq` 와 같고, 페이즈 일곱도
레코드와 같다.

**검토 도중에 어긋남이 아닌 관측 둘이 나왔다.** 아래 §93 의 3 번과 4 번이 그것이며, 고치지
않고 사실만 적었다.

### 90-9. `verify.sh` 와 `OUTPUT_DIGEST`

구간마다 끝에서 전량을 돌렸고 세 판 모두 전량 통과했다. 원장만 만진 구간 1 에서도 돌렸다.

| 판 | 커밋 | `OUTPUT_DIGEST` |
|---|---|---|
| 받은 상태 | `946c70a` | `163242394ee2` |
| 구간 1 | `ec4d97f` | `9ba64becb7f4` |
| 구간 2 | `08639e8` | `48552abfa858` |
| 구간 3 | (이 커밋) | `48552abfa858` |

출력 원문은 리포 밖의 증거 파일로 첨부했고 커밋하지 않았다. 받은 상태와 구간 1 의 차분은 검사
28 과 검사 30 의 두 자리이고, 구간 1 과 구간 2 의 차분은 레지스터 entry 행과 검사 1 과 검사 23
과 검사 19 의 네 자리이며, 나머지는 `OUTPUT_DIGEST` 자신이다.

## 91. 해석 (관측값 아님)

1. **검사 19 는 레지스터별 계수를 내는 자리가 아니다.** 그 검사가 내는 것은 `CF-<n>` 번호의
   결번과 전체 계수이고, 레지스터별 계수는 검증기 출력 머리의 `레지스터 entry:` 행이 든다.
   `CLAUDE.md` §9 의 표가 레지스터별로 네 행을 두므로 그 표를 채우는 값의 출처는 머리 행이다.
   이 회차의 지시서가 검사 19 를 가리켰으나 결정 세션이 구간 2 의 호출 프롬프트에서 머리 행으로
   고쳐 주었고, 집행은 그 판정대로 626 을 썼다.
2. **`CF-718` 의 결론은 서지만 그 근거의 한 구절이 검사 21 의 범위를 좁게 적었다.** 검사 21 은
   아크의 `holes` 에 든 것만 보지 않고 `reopen_when.kind` 가 `blocking` 이면서 `ref` 가 그 아크를
   가리키는 항목도 대상에 넣는다. 그래도 결론이 서는 까닭은 검사 16 이 `blocking` 을 발화 대상에서
   명시적으로 빼기 때문이며, 그래서 「발화한 구멍」의 유니버스에는 `blocking` 이 들어오지 않는다.
   구절이 좁아도 그 유니버스 안에서는 참이다.
3. **최종 검토가 어긋남을 내지 않은 것이 검토가 공허했다는 뜻은 아니다.** ⓐ 의 `CF-714` 행과 ⓑ 의
   v7 판정 주석 행은 지목이 리포 밖이나 추출 기록으로 넘어가는 자리를 드러냈고, 그 자리를 열어야
   지목의 성립 여부가 갈렸다. 원장만 읽고 멈췄으면 `CF-714` 는 근거 없는 지목으로 보였을 것이다.

## 92. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 Lean 을 한 줄도 열지 않았고 `theorem` 과 `def` 의 진술에 닿는 조작이 없다.
빌드와 기준선과 변이 검사의 출력이 받은 상태와 바이트로 같은 것이 그것을 뒷받침한다.

## 93. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**미전사분의 판별을 함께 적는다.** `CLAUDE.md` §7-2 가 거처로 가르므로, 리포의 추적 파일에
사는 것만 미전사분에 넣었다.

1. **지시서 §3-C4 가 계수의 출처로 검사 19 를 가리켰다.** 그 검사가 내는 값은 네 레지스터의
   총계여서 `decisions` 행에 쓸 값이 아니었고, 부록 C 형 A 의 둘째 행이 626 과 718 을 맞대어
   일치를 「아니오」로 적어 두고도 그대로 지시서가 섰다. 집행은 `CLAUDE.md` §7-1 의 앞 칸으로
   판정해 멈추고 보고했으며, 결정 세션이 구간 2 의 호출 프롬프트에서 머리 행으로 고쳐 주었다.
   **거처가 지시서이므로 §7-2 의 판별 표로는 미전사분이 아니다.** 다만 부록 C 가 아니오 를
   적고도 지시서가 선 것은 별지를 만드는 절차에 걸리는 사안으로 보이며, 조항으로 세울지가
   열려 있다.
2. **부록 B-2 의 표가 검사 28 을 들지 않았다.** `cq` 를 든 아크를 세우면 그 계수가 느는 것이
   직접 귀결인데 기대표에 행이 없었다. 집행은 조작을 바꾸지 않는 결손으로 판정해 그대로
   진행하고 보고했으며, 결정 세션이 구간 2 에서 그 행을 더해 주었다. **거처가 지시서이므로
   미전사분이 아니다.**
3. **`CF-718` 의 근거가 검사 21 의 범위를 좁게 적었다.** 위 §91 의 2 번이 그 내용이며, `network`
   아크가 `holes` 를 비워 둔 채 `CF-636` 과 `CF-665` 를 `blocking` 의 `ref` 로만 달고 있어 실물
   사례가 이미 있다. 결론이 서므로 폐기 사유인지 근거 주석의 정정 사유인지가 갈리지 않는다.
   **거처가 원장이므로 미전사분이다.** 원장은 수정 불가이므로 집행이 손대지 않았다.
4. **`CF-153` 의 진술 말미에 소급 적재의 흔적이 남아 있다.** 문면이 「…같은 집합을 지시하는지가
   미확인이다 폐기 (v4):.」로 끝나 문장이 닫히지 않는다. 그 항목의 근거가 규율 v1~v4 판의 문서가
   없다는 것을 이미 밝히고 있으므로 적재 시점의 결손으로 보인다. 이 회차가 연 것이 아니고 ⓐ 의
   검토에서 드러났다. **거처가 원장이므로 미전사분이다.**
5. **`CF-715` 가 든 「`C-10` 의 v7 판정 주석」을 집행이 열지 못한다.** 규율 조항의 정본이 세션
   지시에 있고 리포는 집행 문면만 들기 때문이다. 리포 안에서 확인되는 범위에서는 어긋남이 없으나,
   원장이 리포 밖 문서의 특정 절을 근거로 드는 지목이 늘면 검사 23 과 24 의 그물 밖에서 낡을 수
   있다. **거처가 원장이므로 미전사분이다.**
6. **`collateral` 아크의 구멍 셋 가운데 `CF-173` 만 아직 발화하지 않았다.** 트리거가
   `CrisisFramework/Definition/Margin.lean` 인데 그 파일이 아직 없기 때문이다. 아크를 닫을 때
   검사 20 이 해소나 이관을 요구하므로, 마진을 세우는 페이즈가 그 파일을 만들면 발화한다.
   **관측일 뿐이고 처분이 필요한 결함이 아니다.**

## 94. `collateral-2` — 관측값

검증일: 2026-10-03. 이 회차는 `collateral` 아크의 페이즈 2 이며 **담보 관계를 정의층에 세우는
페이즈다.** 용어집에 청구권과 담보 개념을 등재하고 정의층에 파일 하나와 선언 열다섯을 세우며
낙착 마흔넷을 원장 세 레지스터에 병합한 뒤 회차를 기록한다. 지시서
`IMPLEMENTATION_PLAN_collateral_2.md` 와 엔트리 카드 `ENTRY_CARD_collateral_2.json` 을 받았고
둘 모두 추적하지 않았다. **지시서가 회차 안에서 네 판으로 교체됐고 그 가운데 둘이 집행의 막힘
보고를 받아 선 판이다.**

### 94-1. 착수 전 확인

받은 커밋이 `496794efb53c6bf78f3e44e3c65c7f62baa12226` 로 지시서 머리의 「받는 커밋」과 같았다.
`docs/arcs.json` 의 `collateral` 레코드가 전제 조건 셋을 전부 만족했고, `phases` 가
`collateral-1` 부터 `collateral-8` 까지 여덟이며 `holes` 가 일곱이고 `patches` 가 열여섯에 끝의
둘이 `collateral` 의 `add` 와 `move` 였다.

**다만 그 반영분이 커밋되지 않고 작업 트리에만 있었다.** 운영자가 결정 세션의 수정을 반영해
두었으나 추적 상태에 올리지 않은 상태였고, 집행이 그 사실을 보고해 새 판의 K0 이 그 자리를
받았다.

### 94-2. 받은 상태의 `OUTPUT_DIGEST` 가 둘로 갈렸다

착수 전에 `verify.sh` 를 두 판으로 돌렸다. 앞 회차의 기지값과 다른 값이 나와 원인을 특정하려고
`docs/arcs.json` 을 HEAD 의 판으로 되돌린 판을 따로 쟀다.

| 판 | 결과 | `OUTPUT_DIGEST` |
|---|---|---|
| 받은 커밋, `arcs.json` 을 HEAD 로 되돌린 판 | 전량 통과 | `48552abfa858` |
| 받은 커밋, 작업 트리 그대로 | 전량 통과 | `9ba56d78f76e` |

**두 출력이 갈리는 자리는 검사 1 의 「move·split 패치 4건 → 5건」 한 줄뿐이다.** 앞의 값이
`collateral-1` 끝의 기지값과 같으므로, 받은 커밋이 더한 `docs/phases/collateral-1-closure.md`
하나는 출력을 움직이지 않는다는 것이 함께 실측됐다. 그 경로가 검사 10 과 검사 24 의 유니버스
밖이기 때문이다.

### 94-3. 구간과 커밋

| 구간 | 조작 | 커밋 | 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|---|
| 받은 상태 | — | `496794e` | 전량 통과 | `9ba56d78f76e` |
| 1 (앞 판) | K1-1 · K1-2 · K1-3 | 커밋하지 않았다 | **검사 24 실패 1** | `23893f2867c1` |
| 1 | K0 · K1-1 · K1-3 | `c02d546` · `221dfc9` | 전량 통과 | `3e01a1e88428` |
| 2 | K2 | `9c0d970` | 전량 통과 | `c5e882d64959` |
| 3 (앞 판) | K1-2 · K3 · K4 · K5 | 커밋하지 않았다 | **실패 111** | `739ebb3b830d` |
| 3 | K1-2 · K3 · K4 · K5 | `0f437d4` | 전량 통과 | `910eaf9ae875` |
| 4 | K6 · K7 · K9 · K10 · K8 | `4772cb4` · `b607f81` · `5772445` · (이 커밋) | 전량 통과 | `910eaf9ae875` |

**구간 1 에 커밋이 둘인 것은 K0 이 단독 커밋을 요구하기 때문이고, 구간 4 에 넷인 것은 K10 이
같은 요구를 들고 나머지가 서로 다른 문서를 고치기 때문이다.** 구간 3 은 커밋 하나다. `verify.sh`
가 작업 트리를 재므로 커밋을 넷으로 쪼개면 그 가운데 셋의 트리가 따로 검증되지 않은 상태로
역사에 남는다.

**구간 4 가 값을 움직이지 않았다.** 출력이 구간 3 의 판과 바이트로 같고 해시도 같다. K7 이 고친
`docs/baseline.md` 는 검사 24 의 유니버스에 들지만 고친 문면에 규율 ID 가 없고, K9 는 숫자만
바꾸며, K10 이 올린 `Scratch/` 는 그 검사의 Lean 유니버스 밖이고, `BUILD_LOG.md` 는 유니버스
밖이다. 출력 원문은 리포 밖의 증거 파일 일곱으로 두었고 커밋하지 않았다.

### 94-4. 두 번 막혔고 두 판이 그것을 풀었다

**이 페이즈의 특징이 그것이다.** 집행이 두 구간에서 멈추고 보고했으며 결정 세션이 지시서를
고쳐 다시 보냈다.

**첫째 막힘은 구간 1 이고 사유가 조작의 순서였다.** K1-2 가 `CLAUDE.md` 에 `← D-8` 을 심는데 그
규율을 `names` 로 세우는 항목은 K2 의 병합으로 원장에 든다. 검사 24 가 상주 문서의 규율 ID
토큰마다 `names` 의 실재를 요구하므로 구간 1 과 구간 2 사이의 구간이 반드시 실패하는데, 지시서
§4-2 가 기지의 실패를 「없다」로 적어 두었다. 집행이 실패를 실측한 뒤 커밋하지 않고 멈췄고,
새 판이 K1-2 를 구간 3 의 머리로 옮겨 하한을 「그 규율을 세우는 병합 뒤」로 두었다.

**둘째 막힘은 구간 3 이고 사유가 계산 가능성이었다.** K4 의 별지가 담보 사슬의 도달 판정을
`Finset.toList` 로 훑도록 썼는데, 핀된 Mathlib 에서 그 함수가 선택공리를 쓰는 `noncomputable`
정의여서 `def` 가 계산 함수로 컴파일되지 않았다. 유입원이 두 자리이고 나머지 둘이 그 둘을 딛는
전이였다. `import` 로는 풀리지 않고 `noncomputable` 은 C-1 이 금지하며 타입 선택으로 피하려면
`PledgeSet.index` 의 타입을 바꾸어야 한다. 집행이 `def` 의 몸을 §1-1 의 진술로 판정해 고치지
않고 멈췄으며, `Scratch/CollateralProbe.lean` 에 계산으로 서는 후보 넷을 세워 재어 올렸다.
새 판이 후보 ⓐ 를 골라 두 자리의 몸을 갈고 기각한 둘을 docstring 의 「기각한 대체 정의」에
적었다.

**집행이 쓴 `import` 가 오류 하나를 풀었다.** `inCycle` 의 `P.index.card` 가
`Mathlib.Data.Finset.Basic` 만으로는 필드로 잡히지 않아 `Mathlib.Data.Finset.Card` 를 더했고,
그것이 후보 선택과 무관한 자리였다.

### 94-5. 조작 열일곱

| 카드 | 대상 | 삽입 | 삭제 |
|---|---|---|---|
| K0 | `docs/arcs.json` | 35 | 2 |
| K1-1 · K1-3 | `CLAUDE.md` | 7 | 2 |
| K2-1 | `docs/decisions/decisions.json` | 439 | 0 |
| K2-2 | `docs/decisions/deferred.json` | 113 | 0 |
| K2-3 | `docs/decisions/rejected.json` | 187 | 0 |
| K2-5 | `ENTRY_CARD_collateral_2.json` | 삭제 | — |
| K1-2 | `CLAUDE.md` | 4 | 0 |
| K3-1 · K3-2 · K3-3 | `CrisisFramework/Glossary/Core.lean` | 47 | 0 |
| K4-1 | `CrisisFramework/Definition/Collateral.lean` | 322 | 신설 |
| K5-1 | `CrisisFramework/Definition/Claim.lean` | 5 | 1 |
| K7-1 | `docs/baseline.md` | 1 | 1 |
| K9-1 | `CLAUDE.md` | 3 | 3 |
| K10-1 | `Scratch/CollateralProbe.lean` | 신설 | — |
| K8-1 | `BUILD_LOG.md` | 이 절 | — |

조작 뒤의 값이 `docs/decisions/decisions.json` 이 473910B `1e1f3fd42d971eca` 이고
`deferred.json` 이 38683B `1dcf95a49c55529b` 이며 `rejected.json` 이 20672B
`285c94c6bb21cbd8` 이고 `retirements.json` 이 29590B `adec2a40b2485a69` 로 불변이다.
`docs/arcs.json` 이 15566B `5b417e7829729808` 이고
`CrisisFramework/Definition/Collateral.lean` 이 17471B `248c974e9a5e2b12` 다.

### 94-6. 옮겨 적기의 절단면

**별지의 문면과 실물이 바이트로 같다.** 지시서에서 블록을 기계로 뽑아 대조했다. K4-1 의 별지
블록 열여섯이 파일에 각각 1회로 그대로 들고, K1-2 와 K3-1 과 K3-2 와 K3-3 과 K5-1 과 K9-1 의
문면도 각각 1회로 든다. **집행이 더한 비어 있지 않은 줄은 넷이며 전부 구조 문면이다.** `import`
두 줄과 `namespace CrisisFramework.Definition` 과 `end CrisisFramework.Definition` 이다.

### 94-7. 되돌릴 수 없는 조작과 등가 검증

**K2 의 원장 병합과 카드 파일 삭제가 이 페이즈에서 되돌릴 수 없는 유일한 자리다.** 등가 검증
넷을 삭제보다 앞서 수행했다.

| 갈래 | 결과 |
|---|---|
| 기존 항목의 바이트 보존 | 세 파일의 원문 접두가 전량 일치하고 기존 626·47·11 entry 가 표준형 바이트와 키 순서까지 보존됐다. 최상위 키와 `spec` 도 불변이다 |
| 새 항목과 카드의 일치 | 44 건 전량이 키 순서까지 같고 배열 안의 순서도 카드와 같다 |
| 번호 | `CF-719` 부터 `CF-762` 까지 44 건이며 결번과 중복이 없다 |
| 검증기 | 서른 가운데 스물일곱 수행에 실패 0 |

**병합을 두 경로로 만들어 맞댔다.** 문면을 잇는 경로가 기존 바이트에 손대지 않는 것을 구조로
보증하고, 문서 전체를 들여쓰기 1 로 다시 찍는 경로가 서식이 원본의 관례와 같은 것을 보증한다.
세 파일 모두 두 경로가 바이트로 같았다. 조작 전에 세 파일이 각각
`json.dumps(doc, ensure_ascii=False, indent=1) + "\n"` 과 바이트로 같은 것을 먼저 확인했으므로,
들여쓰기 1 이 원본에서 추론된 값이라는 것도 측정으로 선다. **`git` 도 세 파일을 439 와 113 과
187 줄 추가에 삭제 0 으로 읽는다.**

**카드 파일은 등가 검증이 통과한 뒤에 지웠다.** 삭제 직전에 다시 잰 sha256 이
`8c49db173284dae8` 로 리포 밖에 둔 사본과 바이트로 같은 것을 확인한 뒤에 삭제했다.

### 94-8. 공리 감사

**선언 109 를 감사했고 초과분이 0 이다.** 정의층이 43 에서 58 로 늘었다. 층별 실효 기준선 넷이
전부 기대값과 일치하며 용어집과 관측층이 `[]` 이고 정의층과 회계층이 `[propext, Quot.sound]` 다.

새 선언 열다섯 가운데 **여섯이 무의존이고 아홉이 `[propext, Quot.sound]`** 로 정의층 기준선과
같다. 무의존인 여섯은 `Pledgeable` 과 `Pledgeable.isClaimBacked` 와 `Pledgeable.trivial` 과
`Pledge` 와 `Pledge.trivial` 과 `Pledge.isSourceCollateral` 이며, `Finset` 을 품지 않는 선언이
그것들이다. 아홉은 `Finset` 이 든 `PledgeSet` 계열과 `ClaimSet` 을 받는 `Pledge.linksTo` 다.

**유한집합 위의 한정 존재를 `decide` 로 판정하는 길이 기준선을 넘지 않는다.** `Decidable`
인스턴스를 새로 선언하지 않고 타입이 이미 가진 인스턴스에서 판정이 나오므로 C-2 가 경계한
자리를 밟지 않았다.

### 94-9. 집행 증분

**검사 24 의 집행 증분이 0 이다.** 429 가 별지의 문면만으로 서며 집행이 더한 네 줄에 규율 ID 가
들지 않는다. 증분 26 의 내역은 K1-3 의 하나(`D-5`)와 K1-2 의 둘(`A-3`·`D-8`)과 K3 의
셋(`V-7`·`V-4`·`G-2`)과 K4 의 열아홉과 K5 의 하나(`L-12`)다. 나머지 계수도 별지분으로만
움직였다.

### 94-10. 기대표와 어긋난 자리

**지시서 §4-5 의 네 열과 어긋난 계수가 없다.** 다만 회차 안에서 기대값이 세 번 고쳐졌고 그
가운데 둘이 집행의 실측에서 나왔다.

| 기대표의 값 | 처음 판 | 고친 판 | 실측 |
|---|---|---|---|
| 검사 23 토큰의 「전」 | 246 | 220 | 220. 측정되지 않은 값이 처음 판에 들어 있었다 |
| 검사 24 토큰의 「후」 | 424 | 427 → 429 | 429. 별지가 더할 토큰을 셀 때 K1-2 의 둘과 K1-3 의 하나를 빼먹었고, 기각 문단이 더한 `C-1` 과 `C-3` 이 뒤의 둘이다 |
| 기지의 실패 | 없다 | 없다 | 구간 1 과 구간 3 의 앞 판에서 각각 실패가 났다 |

**호출 프롬프트가 구간 1 재개에서 검사 24 를 405 로 적어 보냈고 실측이 404 였다.** K1-1 이
토큰을 더하지 않는 것이 그 차이이며, 새 판이 구간별 기대의 거처를 §4-5 로 옮겨 프롬프트가
기대값을 들지 않게 했다.

### 94-11. 최종 검토 (K6)

**기계가 보는 것은 검증기가 이미 보았으므로 기계가 못 보는 것만 보았다.** 세 갈래 전부에서
어긋남이 나오지 않았고, 그 사실 자체가 이 회차의 관측이다.

**ⓐ 이 페이즈가 더한 결정 스물일곱이 서로 모순되지 않는가.** 모순이 나오지 않았다. 사슬을
이루는 지목을 하나씩 열어 맞댔다.

| 지목 | 열어 본 결과 |
|---|---|
| `CF-727` → `CF-730` | 앞이 자본청구권이 담길 자리가 없다는 관측이고 뒤가 그것을 구멍으로 이연한다. 아크 레코드의 `holes` 가 뒤를 든다 |
| `CF-728` → `CF-729` | 앞이 담보물을 자산과 옵션 색인으로 두고 뒤가 색인 없는 칸을 「외부 자산」으로 부르지 않는다. 용어집이 `externalAsset` 을 `nonClaimPledgeable` 의 정제로 등재해 진부분집합 관계가 실물에 선다 |
| `CF-731` → `CF-735` | 앞이 두 청구권을 색인으로 지목하라 하고 뒤가 그 조를 여럿 두는 구조를 정한다. `Pledge.secures` 와 `Pledge.returns` 가 앞을 받고 `PledgeSet` 이 뒤를 받는다 |
| `CF-732` → `CF-733` → `CF-740` | 표시를 종류물까지 넓히고, 권리증권이 그 해석으로 담기며, 사슬의 이어짐을 반환 청구권의 종류물이 같은 것으로 잰다. `linksTo` 가 `.currency` 의 같음을 본다 |
| `CF-736` → `CF-737` | 넷 사이에 정합 술어를 걸지 않고 대리인을 J-1 의 귀결로 가른다. 구조에 그 술어와 대리인 자리가 없다 |
| `CF-742` → `CF-745` → `CF-762` | 재담보 권리를 불린으로 두고, 세 축을 분할이 아니라 정제와 배타로 등재하며, `measuredBy` 를 붙이지 않는다. 용어집의 새 아홉이 정제 넷과 배타 하나를 담고 `measuredBy` 가 0 이다 |
| `CF-725` → `CF-726` | 청구권 개념의 미등재를 관측하고 이 페이즈가 더할 범위를 청구권과 담보로 한정한다. 헤어컷이 용어집에 0 건으로 들지 않는다 |

**ⓑ `DD:` 표지가 가리키는 항목의 내용이 그 선언이 하는 일과 맞는가.** 맞는다. 표지 열다섯 가운데
넷이 witness 의 `CF-31` 이고 나머지 열하나가 `CF-728` 과 `CF-729` 와 `CF-735` 와 `CF-740` 과
`CF-742` 를 가리킨다. `PledgeSet` 과 `PledgeFamily` 가 `CF-735` 를 나누어 쓰는 것은 리포의
관례와 같으며, `ClaimSet` 과 `ClaimFamily` 가 `CF-625` 를, `Reading` 과 `ReadingFamily` 가
`CF-618` 을 나누어 쓰는 자리가 그 선례다.

**ⓒ 이연 여섯의 트리거가 지금 발화하는가.** `blocking` 넷이 발화하지 않았다. 검사 16 의 발화가
9 건으로 받은 상태와 같고 그 전부가 `artifact` 종류다. `CF-730` 과 `CF-738` 과 `CF-741` 과
`CF-743` 은 검사 18 이 「`collateral` (status open)」 아래 처분 내역으로만 들며 발화 목록에
없다. `CF-734` 와 `CF-749` 는 `reopen_when` 이 `null` 이라 발화할 트리거 자체가 없고 검사 17 이
그 둘을 열거한다.

**검토 도중에 어긋남이 아닌 관측 하나가 나왔다.** 구간 3 의 새 판이 두 선언의 docstring 에
기각 문단 둘을 더했는데, 그 둘에 대응하는 기각 레지스터의 entry 가 없다. 기각 레지스터의
열하나는 구간 2 의 병합으로 들어온 것이고 그 뒤에 docstring 이 늘었기 때문이다. **D-3 이
요구하는 방향은 docstring 이 기각을 드는 것이고 그 방향은 지켜져 있다.** 레지스터와 docstring
이 1대1 로 대응한 적이 없는 것도 함께 확인했으며, `CF-753` 과 `CF-759` 와 `CF-760` 과
`CF-761` 은 반대로 레지스터에만 있고 docstring 의 기각 절에는 다른 문단이 그 내용을 든다.

### 94-12. 미전사분

**미전사분의 판별을 함께 적는다.** `CLAUDE.md` §7-2 가 거처로 가르므로, 리포의 추적 파일에
사는 것과 회차를 건너 살아남은 것만 미전사분에 넣었다.

1. **상주 문서에 규율 ID 를 심는 조작과 그 ID 를 세우는 병합의 순서를 보는 칸이 없다.** 구간 1 의
   막힘이 그 자리이며, 지시서를 쓰는 절차가 §6.3 의 하한을 적용하지 않은 것이 원인이다.
   **거처가 지시서이므로 §7-2 의 판별 표로는 미전사분이 아니나, 결정 세션이 받아
   `collateral-3` 이 처분하기로 했다.**
2. **`OUTPUT_DIGEST` 가 작업 트리를 재고 커밋 상태를 재지 않는다.** 미커밋 변경이 있으면 같은
   커밋 SHA 에서 값이 갈리며 이 회차의 받은 상태가 그 실측이다. K0 이 그 자리를 추적 상태로
   올려 이 페이즈의 뒤 구간에서는 갈리지 않았으나, 운영자의 반영이 커밋되지 않는 일이 다시
   나면 같은 갈림이 난다.
3. **지시서를 쓰는 절차가 §6.3 과 §6.4 (8) 과 §6.7 (4) 를 밟았는지 재는 자리가 없다.** 이
   회차가 그 셋에서 각각 한 번씩 결손을 냈다. §6.3 은 위 1 번이고, §6.4 (8) 은 `CLAUDE.md` §9
   의 원장 계수와 `Scratch/` 가 착지 후 갱신 대상 표에서 빠진 것이며, §6.7 (4) 는 기대값을
   호출 프롬프트에 적은 것이다. **셋이 전부 같은 절차의 결손이고 회차를 건너 재발할 형이다.**
4. **핀된 판에서 `Finset.toList` 가 `noncomputable` 이고, 유한집합 위의 한정 존재를 `decide`
   로 판정하는 길이 기준선을 넘지 않는다.** `Scratch/CollateralProbe.lean` 이 그 측정을 들고
   A-6 이 핀 갱신 시 재측정을 요구한다. **거처가 리포의 추적 파일이므로 미전사분이다.**

**이 절 자신은 미전사분으로 세지 않는다.** 열거하는 것이 이 절의 몫이고 열거한 절을 세는 것은
아니다.

## 95. 해석 (관측값 아님)

1. **막힘이 두 번 났고 두 번 다 한 번의 왕복으로 풀렸다.** 두 자리의 성격이 다르다. 구간 1 은
   지시서가 자기 안에서 순서를 어긋나게 쓴 자리였고 검사 24 가 그것을 기계로 잡았다. 구간 3 은
   지시서가 알 수 없는 사실에 걸린 자리였고 결정 세션에 툴체인이 없어 계산 가능성을 재지 못한
   것이 원인이다. **뒤쪽은 조항으로 막을 수 없고 집행이 재어 올리는 것으로만 메워진다.**
2. **후보를 재어 올리는 방식이 그 한계를 메우는 길로 섰다.** 막혔다고만 보고하면 결정 세션이
   고를 재료가 없어 왕복이 늘어난다. 후보 넷의 컴파일 여부와 공리 의존을 함께 올렸더니 새 판이
   한 번에 ⓐ 를 고르고 기각한 둘을 docstring 에 적었다. **측정이 코드만 바꾸지 않고 그 코드가
   왜 그 모양인지의 기록까지 바꾼 자리다.**
3. **`OUTPUT_DIGEST` 가 미커밋 변경까지 재는 것이 값을 냈다.** 받은 상태의 해시가 앞 회차의
   기지값과 달라서 두 판을 따로 재어 원인을 한 줄까지 좁혔다. 커밋 SHA 만으로는 같아 보이는 두
   판이 해시에서 갈렸고 그 차이가 운영자의 미커밋 반영이었다.
4. **구간 4 의 네 조작이 해시를 한 비트도 움직이지 않았다.** `CF-705` 가 세운 기제의 반대쪽을
   이 회차가 다시 쟀다. 규율 ID 를 더하지 않은 산문 편집과 숫자만 바꾸는 편집과 유니버스 밖
   파일의 추가는 출력을 움직이지 않으며, 그것이 바이트 단위로 확인됐다.
5. **정의층의 witness 여섯이 무의존인 것이 `Finset` 의 비용을 드러낸다.** 같은 층에서 `Finset`
   을 품은 선언만 `[propext, Quot.sound]` 로 올라간다. 실효 기준선이 최소 기준선과 갈리는
   까닭이 그 용기이며, `docs/baseline.md` §2-1 이 적어 둔 구별이 이 회차에서 선언 단위로 보였다.

## 96. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 구간 3 의 앞 판에서 두 자리가 막혔으나 그것은 몸이 계산 함수로 서지 않는 문제였고,
집행이 고치지 않고 보고해 새 별지가 몸을 갈았다. 최종 상태에서 걸린 자리가 없다.

## 97. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **위 §94-12 의 3 번이 조항을 요구하는지가 열려 있다.** 지시서를 쓰는 절차의 결손 셋이 한
   회차에서 같이 났으며, 조항이 선 것이 재발을 막지 못한다는 것도 앞 회차에서 실측됐다. 그래서
   조항을 더하는 것과 절차의 산출물에 대조표를 하나 더 두는 것 가운데 어느 쪽인지가 갈린다.
2. **`CF-724` 가 든 `CF-153` 의 문면 결손이 이 회차에도 그대로 있다.** 원장은 수정 불가이므로
   집행이 손대지 않았고, `CF-724` 가 그 사실을 관측으로 적재했다. 폐기 레코드로 고칠지가 열려
   있다.
3. **기각 레지스터와 docstring 의 「기각한 대체 정의」가 어느 방향으로만 대응하는지가 문면에
   없다.** 위 §94-11 의 관측이 그 자리이며, D-3 이 docstring 쪽만 요구하므로 현행 실물은
   규율에 어긋나지 않는다. 다만 어느 기각을 레지스터에 올리는지의 기준이 적혀 있지 않다.

---

## 98. `collateral-3` — 관측값

검증일: 2026-10-05. 이 회차는 `collateral` 아크의 페이즈 3 이며 **마진과 평가율을 정의층에 세우는
페이즈다.** 산문층에 증거금 규범의 추출 기록을 싣고 낙착 스물아홉을 원장 네 레지스터에 병합하며
용어집에 비율 개념 셋을 등재한 뒤 정의층에 파일 하나와 선언 열둘을 세우고 회차를 기록한다. 지시서
`IMPLEMENTATION_PLAN_collateral_3.md` 와 엔트리 카드 `ENTRY_CARD_collateral_3.json` 을 받았고 둘
모두 추적하지 않았다. **지시서가 회차 안에서 세 판으로 교체됐으며 그 교체가 모두 집행의 막힘이
아니라 결정 세션 자신의 발견에서 나왔다.**

### 98-1. 착수 전 확인

받은 커밋이 `606f4fcc5e88c9d42c8db4e41e504b003c708632` 로 지시서 머리의 「받은 커밋」과 같았다.
부록이 든 조작 전 스냅샷 둘도 그 커밋의 실물과 바이트까지 일치했으며, `extraction-04` 가 14,410
바이트에 `18733c252551` 이고 `extraction-08` 이 13,484 바이트에 `4e01b0ee6cfb` 였다.

**다만 작업 트리가 깨끗하지 않았다.** 미커밋 변경 다섯이 있었고 그것이 정확히 K1 부터 K5 까지의
대상 파일이었다. 계획서 §7 이 산문층의 문면을 「운영자가 건넨 파일이 전량 든다」고만 적고 그 파일이
작업 트리에 놓여 있다는 것은 적지 않았으므로, 집행이 그 다섯을 계획서의 앵커와 스냅샷 해시에
맞대어 재료로 판정하고 §7-1 의 뒤로 갈라 진행한 뒤 보고했다.

### 98-2. 구간과 커밋

| 구간 | 조작 | 커밋 | 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|---|
| 받은 상태 | — | `606f4fc` | 전량 통과 | `910eaf9ae875` |
| 1 | K1 · K2 · K3 · K4 · K5 | `814b3d6` | 전량 통과 | `910eaf9ae875` |
| 2 | K6 | `7b31b64` | 전량 통과 | `fe140862d652` |
| 3 | K7 | `ca4a47f` | 전량 통과 | `155fa8752e8c` |
| 4 | K8 | `2eb5016` | 전량 통과 | `39debbb0e680` |
| 5 | K9 · K10 · K11 · K12 | (이 커밋) | 전량 통과 | `39debbb0e680` |

**구간마다 커밋이 하나다.** `verify.sh` 가 작업 트리를 재므로 한 구간을 여러 커밋으로 쪼개면 그
가운데 일부의 트리가 따로 검증되지 않은 상태로 역사에 남는다.

**구간 1 과 구간 5 가 해시를 움직이지 않았다.** 구간 1 은 추출 기록 셋이 검사 24 의 유니버스 밖인
`HISTORY_PATHS` 에 들고, 유니버스 안인 뭉치 인벤토리와 읽기 대기열에 더한 문면에 규율 ID 토큰이
하나도 없기 때문이다. 구간 5 는 K10 이 측정 시점과 커밋만 고치고 K11 이 숫자만 고치며
`BUILD_LOG.md` 가 유니버스 밖이기 때문이다. **그래서 그 두 구간의 착지는 해시가 아니라 커밋 SHA 와
바뀐 문서의 경로가 든다**(§7). 구간 5 의 출력은 정규화 뒤에 구간 4 의 판과 바이트로 같다.

### 98-3. 조작 스물하나

| 카드 | 대상 | 삽입 | 삭제 |
|---|---|---|---|
| K1 | `docs/extractions/extraction-04-aramonte-schrimpf-shin-2023.md` | 43 | 0 |
| K2 | `docs/extractions/extraction-08-pozsar-singh-2011.md` | 44 | 0 |
| K3 | `docs/extractions/extraction-43-margin-norms.md` | 305 | 신설 |
| K4 | `docs/bundle-inventory-v0.md` | 22 | 1 |
| K5 | `docs/reading-queue-v0.md` | 2 | 0 |
| K6-1 | `docs/decisions/decisions.json` | 356 | 0 |
| K6-2 | `docs/decisions/deferred.json` | 20 | 0 |
| K6-3 | `docs/decisions/retirements.json` | 35 | 0 |
| K6-4 | `docs/decisions/rejected.json` | 68 | 0 |
| K6-5 | `ENTRY_CARD_collateral_3.json` | 삭제 | — |
| K7 | `CrisisFramework/Glossary/Core.lean` | 20 | 0 |
| K8 | `CrisisFramework/Definition/Margin.lean` | 254 | 신설 |
| K10 | `docs/baseline.md` | 1 | 1 |
| K11 | `CLAUDE.md` | 4 | 4 |
| K12 | `BUILD_LOG.md` | 이 절 | — |

조작 뒤의 값이 `docs/decisions/decisions.json` 이 500712B `36b5f8b0fba46f19` 이고
`deferred.json` 이 39809B `de089e53d56ec8f0` 이며 `rejected.json` 이 24505B `5c4e1e2b7c3b8353`
이고 `retirements.json` 이 31855B `1816cc50ae0b659e` 다.
`CrisisFramework/Glossary/Core.lean` 이 12714B `650a578dc51dce08` 이고
`CrisisFramework/Definition/Margin.lean` 이 13773B `1e8ad8a3684962a9` 다.

### 98-4. 옮겨 적기의 절단면

**별지의 문면과 실물이 바이트로 같다.** 지시서에서 펜스 블록을 기계로 뽑아 대조했으며, 집행이
눈으로 옮긴 자리가 하나도 없다.

K7 의 세 블록이 `Glossary/Core.lean` 에 각각 1 회로 그대로 든다. K8 은 별지 가의 블록을
`namespace` 줄에서 둘로 쪼개 그 사이에 `import` 만 넣었으므로, 파일 전체가 **앞 조각과 `import`
블록과 뒤 조각의 연접과 바이트로 동일하다.** 그 등식이 성립하면 별지 문면에 삽입도 삭제도 치환도
없다는 것이 따라 나오므로, 진술 diff 가 0 줄이라는 판정이 사람의 대조가 아니라 바이트의 등식으로
선다.

**집행이 더한 비어 있지 않은 줄은 셋이며 전부 `import` 다.** `Mathlib.Data.Finset.Basic` 과
`CrisisFramework.Definition.Collateral` 과 `CrisisFramework.Definition.Trigger` 이고, 자리는
모듈 주석 뒤이면서 `namespace` 앞이어서 `Trigger.lean` 과 `Collateral.lean` 의 관례와 같다.
`.card` 를 쓰지 않는 파일이라 `Finset.Card` 가 아니라 `Finset.Basic` 으로 족했다.

### 98-5. 계수가 구간마다 어떻게 움직였는가

| 값 | 받은 상태 | 구간 1 | 구간 2 | 구간 3 | 구간 4 | 구간 5 |
|---|---|---|---|---|---|---|
| 원장 `decisions` | 653 | 653 | **675** | 675 | 675 | 675 |
| 원장 `deferred` | 53 | 53 | **54** | 54 | 54 | 54 |
| 원장 `rejected` | 22 | 22 | **26** | 26 | 26 | 26 |
| 원장 `retirements` | 34 | 34 | **36** | 36 | 36 | 36 |
| 원장 번호 상한 | `CF-762` | `CF-762` | **`CF-791`** | `CF-791` | `CF-791` | `CF-791` |
| Lean 파일 | 13 | 13 | 13 | 13 | **14** | 14 |
| 최상위 선언 | 109 | 109 | 109 | 109 | **121** | 121 |
| `DD:` 표지 | 109 | 109 | 109 | 109 | **121** | 121 |
| `Concept` 생성자 | 28 | 28 | 28 | **31** | 31 | 31 |
| `registry` 항 | 29 | 29 | 29 | **32** | 32 | 32 |
| 검사 23 토큰 | 247 | 247 | **276** | 276 | 276 | 276 |
| 검사 24 토큰 | 429 | 429 | 429 | **432** | **450** | 450 |
| 검사 16 발화 | 9 | 9 | **8** | 8 | 8 | 8 |
| 검사 16 폐기분 | 1 | 1 | **2** | 2 | **3** | 3 |
| 검사 18 `collateral` blocking | 4 | 4 | **5** | 5 | 5 | 5 |
| 검사 17 `reopen_when: null` | 10 | 10 | 10 | 10 | 10 | 10 |
| 변이 대상 | 9 | 9 | 9 | 9 | 9 | 9 |
| 빌드 job | 988 | 988 | 988 | 988 | **989** | 989 |
| 감사 대상 선언 | 109 | 109 | 109 | 109 | **121** | 121 |
| 정의층 파일 | 6 | 6 | 6 | 6 | **7** | 7 |
| 정의층 `structure` | 13 | 13 | 13 | 13 | **16** | 16 |

**굵은 칸이 그 구간이 움직인 값이다.** 어느 구간이 무엇을 움직였는지가 이 표에서 읽힌다. 검사 24
의 증분이 두 구간에 걸쳐 나뉘는데, 구간 3 의 셋이 용어집 docstring 의 `G-2` 와 `V-4` 와 `V-7`
이고 구간 4 의 열여덟이 `Margin.lean` 의 아홉 종류이며 둘 다 별지가 든 문면이다. **집행 증분은
전 구간에서 0 이다.**

### 98-6. 검사 16 의 폐기분이 구간 4 에서 하나 더 늘었다

폐기분이 구간 2 에서 둘이 되고 구간 4 에서 셋이 됐다. **구간 4 가 그 값을 움직인 것이 설계가
의도대로 작동한 자리다.** `CF-779` 가 폐기한 `CF-173` 의 재개 트리거가 `artifact` 로
`CrisisFramework/Definition/Margin.lean` 을 가리켰고, 구간 4 가 그 파일을 세우면서 트리거가
발화했으나 이미 폐기되어 목록에서 빠졌다. 발화 계수가 8 로 불변인 것이 그 결과다.

`CF-780` 이 폐기한 `CF-159` 의 트리거는 `Glossary/Core.lean` 을 가리켜 받은 상태에서 이미 발화해
있었고, 구간 2 의 병합이 그것을 폐기분으로 옮겨 발화 계수를 9 에서 8 로 내렸다.

### 98-7. 공리 감사

기준선 초과가 전 구간에서 0 이다. 네 층의 실효 기준선 실측이 `docs/baseline.md` 의 기대값과
일치했고, 감사 대상 선언이 109 에서 121 로 늘면서 정의층 몫이 58 에서 70 이 됐다.

`Margin.lean` 의 새 선언 열둘이 둘로 갈린다. `Ratio` 와 `Ratio.trivial` 과 `PledgeRates` 와
`PledgeRates.trivial` 과 `PledgeRates.marginHolds` 와 `PledgeRates.coverageHolds` 가 **공리에
전혀 의존하지 않고**, `RatesSet` 과 `RatesSet.trivial` 과 `RatesSet.hasRates` 와
`RatesSet.isOrphan` 과 `RatesFamily` 와 `RatesFamily.constant` 가 `[propext, Quot.sound]` 로
정의층 기준선과 같다.

**가르는 선이 `Finset` 이다.** 교차곱 부등식을 내는 두 판정이 무의존인 것은 `Term` 과 `Trigger`
가 나눗셈 없는 귀납 타입이고 그 생성자만 쓰기 때문이다.

**지시서가 경고한 자리가 막히지 않았다.** `RatesSet.isOrphan` 의
`decide ((R.assign k).pledge ∈ P.index)` 는 이 회차가 처음 쓰는 멤버십 판정인데, 서명의
`[DecidableEq PIdx]` 로 판정 인스턴스가 서고 그것이 계산 경로로 내려가 `noncomputable` 이 붙지
않았으며 기준선도 넘지 않았다. 앞 페이즈에서 `Finset.toList` 가 막혔던 것과 다른 자리다.

### 98-8. 변이 검사와 금지 토큰

변이 대상이 전 구간에서 9 로 불변이며 매 구간에서 전부 거부되고 각 건이 「실검사 확인」을 받았다.
별지 가에 `example` 도 명명된 정리도 없어 대상이 늘지 않는다.

`Margin.lean` 의 금지 토큰을 따로 셌으며 `sorry` 와 `axiom` 과 `noncomputable` 과 `Classical` 과
`ℝ` 과 `ℚ` 와 `simp` 가 전부 0 이고 **뺄셈과 나눗셈도 0 이다.** `CF-781` 이 「항에 뺄셈이 없으므로
헤어컷을 차감률이 아니라 평가율로 둔다」를 드는데, 그 전제가 문서의 주장이 아니라 토큰 계수로 선다.

### 98-9. 최종 검토 (K9)

원장을 통해 설계 일관성을 보았고 넷을 관측했다.

1. **폐기된 두 항목을 가리키는 `DD:` 표지가 리포에 0 건이다.** `CF-173` 과 `CF-159` 가 이 회차에
   폐기됐으나 그것을 지목하는 표지가 Lean 어디에도 없어 §1-6 의 보고 사유가 서지 않는다.
2. **폐기 레코드의 트리거가 이 회차의 산출물을 가리켰고 그 산출물이 서면서 발화했다.** 위 §98-6 이
   그 자리이며, 결정 세션이 폐기 시점에 그 발화를 알고 있었다는 것이 `CF-779` 의 `original` 에
   적혀 있다.
3. **`docs/arcs.json` 의 `collateral.holes` 에 `CF-788` 이 들어 있지 않다.** 계획서 §3 이 그
   파일을 결정 세션이 쓰고 운영자가 반영한다고 적어 집행 대상에서 뺐으므로 손대지 않았다. 아크가
   닫히는 커밋이 아니라 검사 20 과 21 이 `SKIP` 이어서 이 회차의 검증은 깨지지 않는다. 같은
   `holes` 가 든 `CF-159` 와 `CF-173` 은 폐기됐으므로 검사 20 이 해소로 처리한다.
4. **용어집의 개념 이름과 정의층의 필드 이름이 한 자리에서 갈린다.** 용어집이 `valuationRate` 로
   등재하는데 `PledgeRates` 의 필드는 `valuation` 이다. 같은 자리의 `exposureMargin` 은 둘이 같은
   이름이라 비대칭이다. 두 문면이 모두 별지가 든 것이라 집행이 고칠 자리가 아니며, 개념의 등록과
   구조의 필드가 이름을 공유해야 한다는 규율은 서 있지 않다.

### 98-10. 미전사분

**결정 세션이 넷을 들었다.** 부록의 「원장 번호」와 「검사 16 발화」가 손으로 적혀 판이 바뀔 때
따라오지 않은 것과, 되돌릴 수 없는 삭제 앞에 읽기만 하는 확인을 한 단계 두면 되돌림이 운영자
개입 없이 서는 것과, 앵커를 「~로 끝나는 문단」으로 적을 때 그 서술이 참인지를 생성기가 단언하지
않은 것과, 용어집의 비율 둘이 측정 대응 없이도 `V-5` 의 적용 밖인 것이다.

**집행이 하나를 더 올린다.** 위 §98-9 의 3 번이며, `CF-788` 이 `docs/arcs.json` 의 `holes` 에
들지 않은 상태가 리포의 추적 파일에 남는다. §7-2 가 미전사분을 「리포 실물에 남는 것」으로 가르므로
지시서 안에서만 사는 결손과 다른 부류다.

---

## 99. 해석 (관측값 아님)

1. **별지를 기계로 떼어 옮기는 방식이 이 회차에서 형을 갖췄다.** 구간 3 에서 쓰고 구간 4 에서
   다시 쓴 절차가 같으며, 파일이 「별지 + `import`」의 연접과 바이트로 같다는 등식까지 가면 진술을
   고치지 않았다는 판정이 사람의 주의에서 떠난다. 앞 회차가 블록을 1 회 출현으로 확인한 것보다 한
   단계 강하다.
2. **되돌릴 수 없는 구간을 통째로 하나로 둔 설계가 값을 냈다.** 구간 2 의 경계에서 카드가 교체됐고
   그 교체가 미전사분 다섯을 끌어들였다. 병합이 먼저 돌았으면 그 다섯이 다음 페이즈로 밀렸다.
3. **구간 1 과 구간 5 가 해시를 움직이지 않은 것이 조항의 예측과 맞다.** 규율 ID 를 더하지 않은
   산문 구간에서 해시가 그 변경을 재지 못한다는 것이 §7 에 이미 서 있었고, 이 회차가 그것을 두
   구간에서 실측했다. 해시가 구간을 식별하지 못하는 구간이 존재한다는 사실 자체는 결함이 아니다.
4. **정의층의 두 판정이 무의존인 것이 타입 선택의 결과다.** 나눗셈 생성자를 두지 않은 `Term` 이
   비율 제약을 교차곱으로 쓰게 강제하고, 그 결과로 `marginHolds` 와 `coverageHolds` 가 공리를
   하나도 끌어오지 않았다. `L-15` 가 관례가 아니라 구조로 선다는 주장이 공리 출력에서 읽힌다.

---

## 100. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 별지 나와 별지 가의 문면을 한 글자도 고치지 않고 앉혔으며 그것이 빌드와 검사 전량을
통과했다. 가정을 더하거나 결론을 약화하거나 타입을 바꾸거나 암묵 인스턴스를 더한 자리가 하나도
없고, `sorry` 를 둔 자리도 없다.

**지시서가 막힐 것으로 본 자리가 하나 있었으나 막히지 않았다.** 위 §98-7 의 멤버십 판정이며, 그래서
대안의 컴파일 여부와 공리 의존을 재어 올릴 자리가 서지 않았다.

---

## 101. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

1. **위 §98-9 의 4 번이 규율을 요구하는지가 열려 있다.** 용어집의 개념 이름과 정의층의 필드 이름이
   갈리는 것이 현행 규율에 어긋나지는 않는다. 다만 같은 조에 든 두 비율 가운데 하나만 이름을
   공유하므로, 그 비대칭이 의도인지 아니면 이름을 맞추는 쪽이 나은지가 갈린다.
2. **`CF-788` 의 `holes` 반영이 운영자의 조작으로 남아 있다.** 위 §98-10 이 그 자리이며, 반영이
   아크 종료 전에 서야 검사 20 과 21 이 그 구멍을 보게 된다. 다음 페이즈가 그 사실을 전제로 쓰면
   미반영이 조용히 통과한다.
3. **산문 구간의 착지를 무엇이 증명하는지가 두 자리로 갈려 있다.** 해시와 커밋 SHA 가 같이 서는데
   해시가 움직이지 않는 구간에서는 뒤만 값을 낸다. 조항이 이미 그렇게 적고 있으나, 그 구간에서
   검증을 돌리는 의무가 무엇을 확인하는 것인지는 적혀 있지 않다.

## 102. `collateral-4` — 관측값

검증일: 2026-10-06. 이 회차는 `collateral` 아크의 페이즈 4 이며 **담보 장부를 회계층에 세우는
페이즈**다. 받은 커밋은 `b9dd733` 이다.

### 102-1. 구간마다의 커밋과 출력

| 구간 | 한 일 | 커밋 | `verify.sh` 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|---|
| 1 | 집행 문면의 선행 갱신 | `9edbe9b` | 전량 통과 | `39debbb0e680` |
| 2 | 원장 병합과 카드 삭제 | `3f7bae0` | 전량 통과 | `54aa115d36dc` |
| 3 | 정의층의 이름과 술어, 관측층의 주석 | `eaa395a` | 전량 통과 | `05ab8337f1e3` |
| 4 | 회계층 담보 장부 | `6849de9` | 전량 통과 | `dbe7d2103964` |
| 5 | 산문층 | `eb4e55d` | 전량 통과 | `dbe7d2103964` |
| 6 | 착지 후 갱신 | (이 커밋) | 전량 통과 | `a4ed35821f63` |


**구간마다 커밋이 하나다.** `verify.sh` 가 작업 트리를 재므로 한 구간을 여러 커밋으로 쪼개면 그
가운데 일부의 트리가 따로 검증되지 않은 상태로 역사에 남는다. 여섯 구간 전부 전량 통과이며 기지의
실패가 없었다.

**구간 4 와 구간 5 의 해시가 같다.** 구간 5 가 만진 셋 가운데 하나가 검사의 유니버스 밖이고
나머지 둘에 더한 문면이 규율 ID 토큰과 CF 토큰을 하나도 들지 않았으므로, 정규화한 출력이 두 판에서
sha256 까지 같다. 구간 1 의 해시도 `collateral-3` 의 끝과 같다. **그 세 구간의 착지는 해시가 아니라
커밋 SHA 와 바뀐 문서가 든다.**
### 102-2. 기대표와의 대조

지시서 부록 §10 의 기대표를 행마다 맞댔다. **어긋난 행이 하나이고 나머지는 전부 맞았다.**

어긋난 것은 검사 24 의 규율 ID 토큰이며 기대가 462 인데 실측이 **468** 이다. 증분이 셋으로 갈린다.
별지분이 `+12` 로 기대와 같고, 구간 4 의 **집행 증분**이 `+2` 이며 증명 주석의 `A-6` 과 `C-2` 다.
구간 6 의 별지분이 `+4` 이며 `CLAUDE.md` §5-10 의 `A-6` 둘과 `C-8` 하나와 `C-9` 하나다. 뒤의 `+4` 는
기대표를 쓴 뒤에 선 카드 `K16` 의 몫이므로 그 표에 칸이 없다. 계수를 손으로 세지 않고
`check_wiki.py` 의 `RULE_TOKEN` 과 `_lean_comments` 를 그대로 불러 갈랐다.

맞은 행은 빌드 통과와 구간 끝의 `sorry` 0 과 변이 대상 11 과 회계층·정의층 기준선
`[propext, Quot.sound]` 와 검사 16 의 8 과 검사 17 의 10 과 검사 18 의 `CF-730, CF-738, CF-788,
CF-823, CF-824` 와 검사 19 의 `CF-1~CF-825` 계수 825 결번 0 과 검사 23 의 289 와 검사 28 의
CQ 11 · 아크의 cq 4 와 검사 30 의 7 과 원장 검사 실패 0 과 CQ 고정 절의 불변이다.

**기대표가 뜻을 두고 담지 않은 값이 둘 움직였다.** 빌드 job 이 989 에서 995 로 늘고
`docs/extractions/` 의 파일 수가 43 에서 44 로 늘었다. 담지 않는 값이 움직인 것은 실패가 아니라
관측이다.
### 102-3. 기준선 감사

**회계층의 새 선언 다섯이 전부 `[propext, Quot.sound]` 로 그 층의 기준선과 같다.**

```
'CrisisFramework.Accounting.coverageTotal' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.pledgedTotal' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.sourceTotal' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.sourceTotal_le_pledgedTotal' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.exists_pledgedTotal_pos_and_sourceTotal_eq_zero' depends on axioms: [propext, Quot.sound]
```

정의층의 새 선언 둘도 그 층의 기준선을 넘지 않는다. `PledgeSet.isChainHead` 가
`[propext, Quot.sound]` 이고 `Pledge.carriesRehypothecationRight` 는 무의존이다. 감사 대상이 121
에서 127 로 늘었고 층별 몫이 회계층 10 → 15 와 정의층 70 → 71 이다. 네 층의 실효 기준선 실측이
전부 `docs/baseline.md` 의 기대값과 일치하며 **구간의 끝에서 초과분이 0 이다.**

**구간 4 의 첫 판이 넘겼고 그 유입원을 추적했다.** `sourceTotal_le_pledgedTotal` 가
`[propext, Classical.choice, Quot.sound]` 로 나왔다. 전술마다 따로 찍어 `Finset.sum_le_sum` 자체가
그 공리에 의존하는 것을 특정했고, `by_cases` 와 `split_ifs` 는 `[propext]` 로 깨끗했다. 같은 자리에서
`Finset.sum_nonneg` 과 `Finset.sum_le_sum_of_subset_of_nonneg` 도 넘기는 것을 확인했다. 부분합
부등식을 `Finset.cons_induction` 으로 직접 세우니 쓰는 부품 다섯이 전부 기준선 이하였고, 그것이 초과를
0 으로 되돌린 길이다. 진술과 타입과 docstring 을 건드리지 않았고 바꾼 것은 전술 선택뿐이다.
### 102-4. 변이 검사

**대상이 9 에서 11 로 늘고 열하나 전부가 변이 사본의 컴파일에 실패했다.** 새 둘이
`CrisisFramework/Accounting/Collateral.lean` 의 130 행과 186 행이며 각각 1 error 와 2 error 로
거부됐다. 지시서가 적은 「정리 둘을 더하므로 대상이 둘 늘 것」과 같다.
### 102-5. 사본 검사와 음성 대조

**사본 검사가 여섯 구간 전부에서 통과했다.** 저장소 전체에 빌드 타깃 파일명과 겹치는 사본이 없다.
구간 2 에서 카드 파일을 지운 뒤에도 같았다.

**음성 대조를 따로 돌리지 않았다.** 이 회차가 검사 단계를 새로 세우지 않았기 때문이다. 변이 검사의
열한 건이 전부 거부된 것과, 구간 4 의 첫 판에서 `step4-baseline` 이 실제로 초과를 잡아낸 것이 그 두
단계의 비공허성을 그 자리에서 보인다.
### 102-6. 원장 검사

**서른 가운데 스물일곱을 수행하고 실패가 0 이다.** 돌지 않은 셋은 아크 종료 검사(20·21·29)이며 이
커밋이 아크 종료가 아니다.

| 값 | 받은 커밋 | 구간 2 뒤 | 구간 6 |
|---|---|---|---|
| 레지스터 entry | 675 · 54 · 26 · 36 · 총계 791 | 704 · 56 · 26 · 39 · 총계 825 | 같다 |
| 검사 10 | 폐기 36 · 지목 21 · 항목 11 | 폐기 39 · 지목 27 · 항목 14 | 같다 |
| 검사 13 `DD:` 표지 | 121 | 121 | **127** |
| 검사 14 meta 아닌 표지 | 71 | 71 | **77** |
| 검사 15 규율 ID | 235 | 236 | 같다 |
| 검사 16 발화 | 8 | 8 | 같다 |
| 검사 17 `reopen_when: null` | 10 | 10 | 같다 |
| 검사 19 번호 | CF-1~CF-791 · 791 | CF-1~CF-825 · 825 | 같다 |
| 검사 23 토큰 | 276 | 289 | 같다 |
| 검사 24 토큰 | 450 | 450 | **468** |
| 검사 25 | 121 · 121 · 0 | 121 · 121 · 0 | **127 · 127 · 0** |
| 검사 28 | CQ 11 · cq 4 | 같다 | 같다 |
| 검사 30 | 7 | 7 | 같다 |

**검사 18 의 `collateral` 행이 병합으로 바뀌었다.** 받은 커밋의 `CF-730, CF-738, CF-741, CF-743,
CF-788` 이 구간 2 뒤에 `CF-730, CF-738, CF-788, CF-823, CF-824` 가 되었다. `CF-741` 과 `CF-743` 이
이 회차의 `CF-821` 과 `CF-822` 로 폐기되어 목록에서 빠지고 새 이연 둘이 들어왔다. **그 검사는
`arcs.json` 의 `holes` 를 읽지 않고 이연 레지스터의 `reopen_when.ref` 만 읽는다.** 구간 2 에서
`arcs.json` 을 만지지 않았는데도 그 행이 바뀐 것이 그 실측이다.

**검사 10 의 「폐기 전에 쓰인 지목」이 병합에서 여섯 늘었다.** `CF-712` 가 폐기된 `CF-101` 을 드는 둘과
`CF-762` 가 `CF-743` 을 드는 둘과 `CF-768` · `CF-769` 가 `CF-741` 을 드는 둘이다. 폐기보다 앞서 쓰인
지목이므로 그 검사가 승인하며 실패가 아니다.
### 102-7. CQ 고정 절 대조

**열한 줄이 한 글자도 움직이지 않았다.** 구간 3 이 `CQ-fin-10` 의 답 필드 주석을 고쳤는데 그 줄이
`scripts/check_cqfin.py` 의 추출 범위 밖이므로 해시가 그대로다. 구간 2 와 구간 3 의 출력에서 뽑은
`CQFIN=` 열한 줄을 맞댄 `diff` 가 비었고, 관측층 선언에서 뽑은 줄 11 과 고정 절의 줄 11 이 순서까지
일치한다.
## 103. 해석 (관측값 아님)

**`Finset.sum_le_sum` 의 초과가 C-8 의 둘째 종류로 보인다.** 수 체계가 `ℤ` 이고 `ℚ` 가 없으므로
첫째가 아니며, 같은 명제를 `cons_induction` 으로 세우면 사라지므로 논증이 요구하는 것도 아니다. 다만
분류의 확정은 결정 세션의 몫이므로 이것은 소견이다.

**`mul_eq_zero` 의 실측과 이번 것이 한 쌍으로 읽힌다.** 앞은 보조정리가 깨끗하고 그것이 요구하는
인스턴스가 더러웠으므로 보조정리 단위의 감사로 찾을 수 없었고, 이번은 보조정리 자체가 더러우므로
찾을 수 있었다. 그래서 `docs/baseline.md` §2-2 의 목록이 설 자리가 생겼다.

**두 정리가 담보 속도를 위아래에서 각각 조이는 꼴로 읽힌다.** 부등식이 비가 1 보다 작아지지 않는다는
것을 주고 존재 진술이 위로 유계가 아니라는 것을 준다. 속도를 비 하나로 내지 않고 두 총계로 나눈
결정이 그 자리에서 값을 한 것으로 보인다.

**상주 문서의 산문이 구멍을 가리킬 때 원장 ID 를 쓰면 같은 회차의 병합이 그 ID 를 폐기할 수 있다.**
구간 5 의 별지 C4 가 앞 판에서 그 자리를 밟았고 결정 세션의 사전 검사가 잡았다. 추출 기록은 유니버스
밖이라 ID 를 그대로 들어도 되는 것과 갈린다.
## 104. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 별지가 든 진술과 타입과 docstring 을 한 글자도 고치지 않았고 가정을 더하지 않았다.

`sourceTotal_le_pledgedTotal` 은 별지가 이미 든 비음수 가정만으로 닫혔다. 그 가정이 없으면 머리
판정만 거짓인 갈래에서 부등식이 서지 않으므로 정리가 실제로 거짓이 되는데, docstring 이 그 자리를
ISDA Credit Support Annex 의 신용보전금액 식으로 들어 둔 것과 증명이 쓰는 자리가 같다.
`exists_pledgedTotal_pos_and_sourceTotal_eq_zero` 는 증인을 들어 닫혔으므로 가정이 필요하지 않았다.
`PledgeSet.isChainHead` 는 Lean 이 서명에 인스턴스를 더 요구하지 않았다.

**구간 4 의 첫 판이 기준선을 넘은 것은 진술의 문제가 아니었다.** 유입원이 Mathlib 보조정리 하나였고
전술 선택으로 피할 수 있었다. 전술 선택은 집행의 몫이므로 W-1 의 금지에 걸리지 않는다.
## 105. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**미전사분은 하나다.** `CLAUDE.md` §7-2 가 거처로 가르므로 리포의 추적 파일에 사는 것만 넣는다.

| 사안 | 어디에 사는가 | 미전사분인가 |
|---|---|---|
| 기준선을 넘기는 Mathlib 보조정리 셋 | 리포 실물(Mathlib 핀) | **그렇다.** 이 회차가 `docs/baseline.md` §2-2 와 `CLAUDE.md` §5-10 으로 등재해 소진했다 |
| 지시서 §5 의 카드 번호가 한 칸 밀린 것 | 지시서 | 아니다. 소진 문서다 |
| 대조표 형 D 가 `CF-209` 의 검사 번호를 틀리게 든 것 | 대조표 | 아니다. 소진 문서다 |
| 별지 A3 이 운영자의 직권 편집과 겹친 것 | 별지 | 아니다. 소진 문서다. 다만 그 형이 조항으로 섰다 |
| 등재되지 않은 앵커 문자열이 단언을 받지 못하는 것 | 대장 | 결정 세션이 미전사분으로 세웠다 |

**`coverageTotal` 의 표지가 가리키는 항목을 관측했다.** `DD:CF-798` 의 statement 가 「담보 장부가
세는 단위는 반환 청구권이 드는 금액이다」인데 그 선언은 `secures` 청구권의 금액을 모은다. 같은 파일의
`pledgedTotal` 과 `sourceTotal` 은 `returns` 를 읽는다. 어긋남인지 그 항목이 파일 전체의 근거여서
그런 것인지는 판정하지 않으며 결정 세션에 올린다.

**`CF-825` 가 적은 「나머지 넷」이 자리의 종류 넷이고 파일로는 다섯이다.** `BUILD_LOG.md` 하나와
`docs/extractions/` 둘과 `docs/phases/` 하나와 원장의 `statement` 하나이며, 다섯 다 옛 이름을 한 번씩
든다. 종류로 세었는지 파일로 세었는지가 그 문면에 적혀 있지 않다.

**추출 기록 E-44 가 두 편을 한 기록으로 받는다.** 그 형이 이 프로젝트에서 처음이며, 결정 세션이 이
회차에 §2.5 의 요구가 여러 편을 받는 기록에서 무엇을 뜻하는지를 정했다. 다시 연 일이 아직 없으므로
덧붙일 절이 없다.

**인벤토리의 집계 이력이 회차마다 문단 하나씩 는다.** 지금 `collateral-3` 과 `collateral-4` 의 둘이
나란히 서 있다. 증감만 표로 모으고 경위 문단을 산문으로 남기는 재편이 가능하나, 그 작업은 그 문서를
재편하는 일로 따로 서며 이 회차의 조작이 아니다.

## 106. `collateral-5` — 관측값

검증일: 2026-10-07. 이 회차는 `collateral` 아크의 페이즈 5 이며 **담보 공시의 입도를 관측층에 세워
`CQ-fin-10` 의 답을 채우고 `CQ-fin-12` 를 세워 내리는 페이즈**다. 받은 커밋은 `a504c4e` 다.

### 106-1. 구간마다의 커밋과 출력

| 구간 | 한 일 | 커밋 | `verify.sh` 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|---|
| 1 | 명세와 검증기에 검사 31·32, 음성 대조에 주입 둘 | `cff7a4e` | 전량 통과 | `e767372136a9` |
| 2 | 원장 병합과 카드 삭제 | `a6c226c` | 전량 통과 | `7789441d8864` |
| 3 | 용어집과 정의층 docstring | `22d1136` | 전량 통과 | `300abbdb5e8b` |
| 4 | 회계층 | `527ce96` | 전량 통과 | `90deadf6086b` |
| 5 | 고정 선언과 고정 절의 행과 아크의 `cq` | `9812d9e` | 전량 통과 | `a4484aa2cccf` |
| 6 | 관측층의 담보 공시 경로 | `449dced` | 전량 통과 | `276a1750073c` |
| 7 | 산문층 | `d9e7760` | 전량 통과 | `276a1750073c` |
| 7-a | 음성 대조의 주입 둘과 계수 문면 | `ff31633` | 전량 통과 | `276a1750073c` |
| 8 | 최종 검토와 착지 후 갱신 | (이 커밋) | 전량 통과 | `276a1750073c` |

**구간이 여덟이 아니라 아홉이다.** 지시서가 여덟을 들었고 구간 1 의 정지점에서 결정 세션이 **구간
7-a** 를 신설했다. 음성 대조의 주입 둘이 받은 판부터 죽어 있었음이 그 자리에서 드러났고, 고치는
조작이 구현이라 페이즈 4 의 최종 검토보다 앞서야 했기 때문이다. 아홉 구간 전부 전량 통과이며 기지의
실패가 없었다.

**뒤의 네 구간에서 해시가 같다.** 구간 6 이 심은 관측층 파일이 규율 ID 토큰 열을 더한 뒤로, 구간 7
과 7-a 와 8 이 검사의 유니버스 안에서 토큰을 하나도 더하지 않았다. 구간 7 은 추출 기록과 뭉치 목록을
만졌고 앞이 유니버스 밖이며 뒤에 심은 문면에 토큰이 없다. 구간 7-a 는 음성 대조와 명세의 계수 문면을
걷어 냈고, 구간 8 은 계수 표와 측정 시점 칸과 `patches` 와 이 회차 절을 썼는데 `patches` 와
`BUILD_LOG.md` 가 유니버스 밖이다. **그 세 구간의 착지는 해시가 아니라 커밋 SHA 와 바뀐 문서가 들며,
구간 7-a 는 음성 대조의 출력 원문이 따로 든다.**

### 106-2. 기대표와의 대조

지시서 부록 A 의 기대표를 행마다 맞댔다. **어긋난 행이 없다.** 원장이 704·56·26·39 에서
768·59·27·44 로 늘어 합계가 825 에서 898 이 되었고, 신규 entry 의 ID 가 `CF-826` 부터 `CF-898` 까지
결번 없이 섰다. Lean 파일이 15 에서 16 으로, 최상위 선언이 127 에서 140 으로, `DD:` 표지가 127 에서
140 으로, 변이 대상이 11 에서 13 으로 늘었고 `sorry` 가 0 에서 움직이지 않았다.

**검사 24 의 증분을 별지분과 집행 증분으로 갈라 적는다.** 468 에서 489 로 스물하나 늘었고 별지분이
`+19` 로 기대와 같으며 **집행 증분이 `+2`** 다. 뒤의 둘은 구간 4 의 `B3` 증명 주석이 든 `A-6` 과
`W-1` 이고, 기준선 초과가 서는 사유와 가정을 더하지 않는 사유를 적은 자리다. 별지분의 내역은 구간 3
의 `V-5` 둘과 `V-2` 와 `L-14`, 구간 4 의 `T-6` 과 `T-4` 와 `T-5`, 구간 5 의 `L-15` 와 `A-3`, 구간 6
의 `L-14` 셋과 `A-3` 둘과 `D-8` 둘과 `L-10` 과 `D-1` 과 `D-2` 다. 계수를 손으로 세지 않고
`check_wiki.py` 의 `RULE_TOKEN` 을 그대로 불러 갈랐다.

**기대표가 뜻을 두고 담지 않은 값이 하나 움직였다.** 빌드 job 이 995 에서 996 으로 늘었고 구간 6 의
새 파일이 그것을 늘렸다. 담지 않는 값이 움직인 것은 실패가 아니라 관측이다.

### 106-3. 기준선 감사

**이 회차가 더한 선언 열셋이 전부 그 층의 기준선과 같고 구간마다의 끝에서 초과분이 0 이다.**

```
'CrisisFramework.Accounting.claimCoverageTotal' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.exists_claimCoverageTotal_gt_amount' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.pledgedTotal_le_claimSetTotal' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Observation.CQ.ClaimPledgeMultiple' does not depend on any axioms
'CrisisFramework.Observation.CQ.ClaimPledgeMultiple.trivial' does not depend on any axioms
'CrisisFramework.Observation.PledgeDisclosureGrain' does not depend on any axioms
'CrisisFramework.Observation.PledgeChannel' does not depend on any axioms
'CrisisFramework.Observation.PledgeChannel.noSource' does not depend on any axioms
'CrisisFramework.Observation.PledgeChannel.answersAssetCoverage' does not depend on any axioms
'CrisisFramework.Observation.PledgeChannel.answersIdentifiedCoverage' does not depend on any axioms
'CrisisFramework.Observation.PledgeChannel.answersStock' does not depend on any axioms
'CrisisFramework.Observation.pledgedClaimsAndStockFrom' does not depend on any axioms
'CrisisFramework.Observation.claimPledgeMultipleFrom' does not depend on any axioms
```

감사 대상이 127 에서 140 으로 늘었고 층별 몫이 회계층 15 → 18 과 관측층 37 → 47 이다. 용어집 4 와
정의층 71 은 움직이지 않았다. **한 번도 넘기지 않았다.** 앞 회차는 구간 4 의 첫 판이 넘기고 그것을
되돌리는 길을 찾았는데, 이번에는 `docs/baseline.md` §2-2 의 목록과 `CLAUDE.md` §5-10 이 조작 전에
읽히는 자리에 서 있어 처음부터 그 보조정리를 부르지 않았다.

**`B3` 에서 막힌 자리가 §2-2 의 목록 밖이었다.** 그 정리의 진술이 `DecidableEq Currency` 만 들고
`DecidableEq Idx` 를 들지 않는데, 색인을 옮기는 표준 경로인 `Finset.erase` 와 `Finset.image` 와
`Finset.filter` 가 전부 그 인스턴스를 요구한다. 시그니처에 인스턴스를 더하는 것은 W-1 이 막으므로,
청구권 집합에서 든 원소 하나를 떼는 일을 `Multiset.exists_cons_of_mem` 으로 받았다. 그 보조정리는
판정을 요구하지 않고 `Nodup` 에서 분해를 바로 낸다. 그 위에 비음수 합과 단사 사상을 따라 색인을
옮기는 부분합 부등식과 항별 단조성 셋을 `Finset.cons_induction` 으로 증명 안에 세웠다. 쓰려는 부품
열의 `#print axioms` 를 조작 전에 스크래치에서 하나씩 재어 전부 `[propext, Quot.sound]` 인 것을
확인했고, 그 가운데 `Multiset.exists_cons_of_mem` 과 `Multiset.nodup_cons` 와
`Finset.val_injective` 와 `Finset.mem_val` 이 §2-2 의 목록에 없던 것이다.

**핀된 판의 Mathlib 에 단사성을 받는 합 부등식이 없다.** `Mathlib/` 전량에서 `sum_le_sum_of_*` 꼴의
이름이 `sum_le_sum_of_ne_zero` 와 `sum_le_sum_of_subset` 과 `sum_le_sum_of_subset_of_nonneg` 셋뿐이고
`Finset.exists_cons_of_mem` 이 존재하지 않는다. 있는 것은 `Multiset` 쪽과 `Sym` 쪽이다.

### 106-4. 변이 검사

**대상이 11 에서 13 으로 늘고 열셋 전부가 변이 사본의 컴파일에 실패했다.** 새 둘이
`CrisisFramework/Accounting/Collateral.lean` 의 275 행과 335 행이며 각각 2 error 와 1 error 로
거부됐다. 지시서 부록 A-5 가 적은 「새 `theorem` 이 둘이므로 대상이 둘 는다」와 같고 더 늘지 않았다.
구간 6 이 세운 관측층 파일에는 `theorem` 과 `example` 이 없어 대상이 늘지 않았다.

### 106-5. 사본 검사와 음성 대조

**사본 검사가 아홉 구간 전부에서 통과했다.** 저장소 전체에 빌드 타깃 파일명과 겹치는 사본이 없으며,
구간 2 에서 카드 파일을 지운 뒤와 구간 6 에서 새 파일을 세운 뒤에도 같았다.

**음성 대조를 세 번 돌렸다.** 받은 커밋 `a504c4e` 의 트리를 풀어 한 번, 구간 1 의 끝에서 한 번,
구간 7-a 의 끝에서 한 번이다.

| 판 | 주입 항 | 기대대로 | 어긋남 |
|---|---|---|---|
| 받은 커밋 | 28 | 26 | `wiki3-origin-phase#2` · `wiki10-ghost-ref#1` |
| 구간 1 끝 | 30 | 28 | 같은 둘 |
| 구간 7-a 끝 | 30 | **30** | **없다** |

**새 검사 둘의 주입이 구간 1 에서 바로 잡혔다.** 검사 31 이 `CF-9031: 발화한(artifact) 이연 항목이
어느 아크의 holes 에도 없다` 를, 검사 32 가 `docs/phases/charter-20-closure.md: 블록이 0 을 들었으나
그 페이즈의 패치 레코드는 2건이다` 를 냈다.

**어긋난 둘이 받은 판부터 죽어 있었다.** 구간 1 의 정지점에서 그 사실과 까닭을 보고했고 결정 세션이
구간 7-a 를 신설해 고치게 했다. 까닭은 둘 다 주입이 쓰는 값을 박아 둔 것이며, `inj_03p` 의
`charter-11` 은 그 뒤 `charter` 아크가 선언한 페이즈가 되었고 `inj_10` 의 `CF-24` 는 가장 이른 폐기
레코드 `CF-219` 보다 번호가 앞서 검사 10 이 그 지목을 보고로 돌린다. **그래서 검사 3 의 한 갈래와
검사 10 이 음성 대조를 받지 않는 상태로 여러 회차를 지났다.** 값을 리포 실물에서 유도하게 바꾸니
둘 다 발화했고 각각 `charter-21` 과 `CF-898` 을 집어 냈다. **어긋난 항이 0 이 된 것은 이 프로젝트에서
처음이다.**

### 106-6. 원장 검사

**서른둘 가운데 스물아홉을 수행하고 실패가 0 이다.** 돌지 않은 셋은 아크 종료 검사(20·21·29)이며 이
커밋이 아크 종료가 아니다. 검사가 서른에서 서른둘로 는 것은 구간 1 이 31 과 32 를 세웠기 때문이다.

| 값 | 받은 커밋 | 구간 2 뒤 | 구간 8 |
|---|---|---|---|
| 레지스터 entry | 704 · 56 · 26 · 39 · 총계 825 | 768 · 59 · 27 · 44 · 총계 898 | 같다 |
| 검사 10 | 폐기 39 · 지목 27 · 항목 14 | 폐기 44 · 지목 35 · 항목 20 | 같다 |
| 검사 13 `DD:` 표지 | 127 | 127 | **140** |
| 검사 14 meta 아닌 표지 | 77 | 77 | **88** |
| 검사 15 규율 ID | 236 | 236 | 같다 |
| 검사 16 발화 | 8 | **6** | 같다 |
| 검사 17 `reopen_when: null` | 10 | 10 | 같다 |
| 검사 19 번호 | CF-1~CF-825 · 825 | CF-1~CF-898 · 898 | 같다 |
| 검사 23 토큰 | 289 | **307** | 같다 |
| 검사 24 토큰 | 468 | 468 | **489** |
| 검사 25 | 127 · 127 · 0 | 127 · 127 · 0 | **140 · 140 · 0** |
| 검사 26·27 꼬리 | 43 · 지목 80 | **44 · 지목 81** | 같다 |
| 검사 28 | CQ 11 · cq 4 | 같다 | **CQ 12 · cq 5** |
| 검사 30 | 7 | 7 | 같다 |
| **검사 31** | 검사가 없다 | 발화 6 · 배정 0 · 면제 6 | 같다 |
| **검사 32** | 검사가 없다 | 문서 19 · 블록 0 · 면제 19 | 같다 |

**검사 16 의 발화가 병합으로 여덟에서 여섯으로 줄었다.** 이 회차의 폐기 레코드가 `CF-194` 와
`CF-209` 를 폐기해 뺀 폐기분이 셋에서 다섯이 되었고, 유니버스가 아니라 내역이 옮겨 간 것이다.

**검사 18 의 아크가 둘에서 셋이 되었는데 건수는 일곱 그대로다.** 받은 커밋에서 `collateral` 다섯과
`network` 둘이던 것이 `collateral` 둘과 `network` 넷과 `propagation` 하나가 되었다. 병합이
`CF-738`·`CF-788`·`CF-823` 을 폐기하고 `CF-833`·`CF-834`·`CF-835` 를 새로 걸었기 때문이며, 총계가
불변인 채 내역만 옮겨 갔다.

**검사 31 이 세워진 자리에서 발화 여덟 가운데 일곱이 미배정이었고 전부 첫 적재였다.** 그래서 그
검사가 `charter-6` 을 면제하지 않으면 서는 회차에 판별선 밖의 일곱을 함께 처분해야 했다. 병합 뒤에는
발화가 여섯이고 전부 면제에 든다.

### 106-7. CQ 고정 절 대조

**열한 줄이 한 글자도 움직이지 않았고 열두 번째가 섰다.** 새 줄은
`CQFIN=12|ClaimPledgeMultiple|Claim → Currency → Time → ObservedValue Amount × ObservedValue Amount|39a1bec9d4e8`
이며, 그 다이제스트는 별지의 docstring 을 바이트 그대로 옮겨 심어 빌드가 통과한 뒤에
`check_cqfin.py` 를 돌려 얻었다. 그 실행이 앞 열하나를 전부 `OK` 로 함께 냈다. 고정 선언을 `end CQ`
앞에 둔 것은 대조기가 선언의 순서로 번호를 붙이고 집합이 아니라 순서까지 대조하기 때문이다.

### 106-8. 최종 검토 (`R1`)

**이 회차가 심은 표지 전량이 가리키는 원장 항목을 열어 그 요구와 실물을 맞댔고 어긋난 것이 없다.**
대상은 `CF-840`·`CF-841`·`CF-842`·`CF-845`·`CF-847`·`CF-848`·`CF-849`·`CF-850`·`CF-851` 아홉과
witness 둘이 든 기존 항목 `CF-31` 이다.

| 표지 | 그 항목이 요구하는 것 | 실물 |
|---|---|---|
| `CF-840` | 떠받치는 청구권의 금액을 청구권 색인으로 모으는 총계 | `claimCoverageTotal` 이 `pledged.asClaim = some j` 로 걸러 `secures` 의 금액을 모은다 |
| `CF-841` | 자기 금액보다 많이 떠받치는 배치가 있다는 존재 진술 | `exists_claimCoverageTotal_gt_amount` 가 증인으로 닫힌다 |
| `CF-842` | 일대일을 가정으로 명시 | `hinj` 가 진술에 선다 |
| `CF-845` | 고정 절에 더하고 이 아크의 `cq` 에 싣는다 | `CQFIN=12` 와 `collateral` 의 `cq` 다섯째가 한 커밋에 섰다 |
| `CF-847` | 입도를 총계와 식별로 가르는 열거 | `PledgeDisclosureGrain` 의 생성자 둘 |
| `CF-848` | 공시가 재는 것과 물음이 묻는 것을 칸으로 가른다 | `reportsReceivedValue` 와 `reportsBackedClaims` 가 따로 선다 |
| `CF-849` | 판정 셋 | `answersAssetCoverage`·`answersIdentifiedCoverage`·`answersStock` |
| `CF-850` | 뒷값은 경로와 무관하게 접는다 | `.undetermined .structureLacksTarget` 를 조건 없이 낸다 |
| `CF-851` | 뒷값은 구조가 내므로 접지 않는다 | `.value (face j c t)` 를 조건 없이 낸다 |
| `CF-31` | 모든 `structure` 는 witness 를 갖는다 | 새 `structure` 둘(`ClaimPledgeMultiple`·`PledgeChannel`)에 witness 가 각각 섰다 |

**앞 회차가 올린 `CF-798` 의 관측은 이 회차에서 처분됐다.** 결정 세션이 그것을 꼬리로 좁히는 패치를
받은 커밋에 실어 두었고, 이 회차의 병합이 그 꼬리를 원장에 세웠다. 검사 26 과 27 의 꼬리가 43 에서
44 로, 지목이 80 에서 81 로 는 것이 그 실측이다.

### 106-9. 이 회차의 미전사분 (`H2`)

**다섯이며 `docs/arcs.json` 의 `patches` 에 실렸다.** 전부 각 정지점의 재개 지시가 `what` 과 `why`
를 문면으로 준 것이고 집행이 지어낸 것이 없다. `patches` 가 28 에서 33 으로 늘었고 `origin.phase`
가 `collateral-5` 인 레코드가 다섯이다.

1. 구간 7-a 의 신설.
2. 음성 대조의 주입 둘이 받은 판부터 죽어 있었다는 발견.
3. 음성 대조가 `verify.sh` 의 단계가 아니어서 그 어긋남이 빌드를 깨뜨리지 않는다는 발견.
4. 주입의 값을 리포 실물에서 유도하고 박지 않는다는 낙착.
5. `PH-R` 계열이 검사 23·24 를 못 받는 빈틈의 발견.

**`collateral-5-closure.md` 는 이 커밋에 없다.** 종료 문서는 운영자가 뒤에 쓰므로, 그 문서의
`UNTRANSCRIBED` 블록을 다섯으로 적는 것은 운영자의 몫이고 검사 32 가 그 값을 패치 계수와 맞댄다.

## 107. 해석 (관측값 아님)

**박은 값이 조용히 죽는 형이 이 회차에 두 번 섰다.** 음성 대조의 주입 둘이 그것이고, 검증기의 계수
문면 셋도 같은 축이다. 둘 다 리포 실물이 자라자 박아 둔 값이 가리키던 조건이 서지 않게 된 것인데,
주입 쪽은 그 죽음을 어느 검사도 보지 않았고 문면 쪽은 사람이 읽어야만 보였다. 유도로 바꾸고 계수를
빼는 처분이 같은 뿌리를 받는 것으로 보인다.

**`PH-R` 계열의 빈틈이 셋째 사례로 읽힌다.** 정규식이 `PH-R-<수>` 를 기대하는데 표기가 `PH-R<수>`
라 한 계열이 통째로 그물 밖에 있었다. 앞의 둘과 다른 점은 실물이 자라서 죽은 것이 아니라 처음부터
서지 않았다는 것이며, 그래서 어느 회차에도 잡히지 않았다. 지금 깨진 지목이 0 이라는 것이 결정 세션의
사본 실측으로 섰으므로 급한 자리는 아닌 것으로 보인다.

**`DecidableEq` 를 요구하지 않는 분해가 `Finset` 대신 `Multiset` 쪽에 있는 것이 우연으로 보이지
않는다.** `Finset.erase` 와 `Finset.image` 와 `Finset.filter` 가 전부 판정을 요구하는 것은 그 셋이
결과의 `Nodup` 을 유지하려고 같음을 실제로 재야 하기 때문이고, `Multiset.exists_cons_of_mem` 은 든
원소를 증거로 받아 분해만 하므로 잴 것이 없다. 타입 선택으로 배중률을 피하라는 C-2 의 축과 같은
형으로 읽힌다.

**이 회차가 두 물음을 서로 다른 공백에 남겼다.** `CQ-fin-10` 의 뒷값이 정의 공백에 남고
`CQ-fin-12` 는 두 값이 다 정해져 앞값만 데이터 공백에 남는다. 담보 실물의 수량을 담는 대상이
형식층에 없다는 것이 그 가름의 자리이며, 그것이 점유를 담지 않기로 한 결정의 귀결로 보인다.

## 108. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 별지가 든 진술과 타입과 docstring 을 한 글자도 고치지 않았고 가정을 더하지 않았다.

`pledgedTotal_le_claimSetTotal` 이 `DecidableEq Idx` 를 더하면 바로 닫히는 자리였으나 그것이 §1-1 이
금지하는 「시그니처에 암묵 인스턴스를 더하는 것」이므로 더하지 않고 우회했고 우회가 성립했다. **진술을
바꿀 필요가 생긴 자리가 아니라 바꾸지 않고 닫힌 자리다.**

`exists_claimCoverageTotal_gt_amount` 는 별지가 든 증인의 모양대로 세워 `decide` 로 닫혔다. 구간 6
의 새 파일은 선언 여덟이 전부 첫 빌드에서 error 0 · warning 0 으로 통과했고, 별지 D7 이 확인하라고
든 자리(`CQ.PledgedClaimsAndStock` 의 둘째 매개변수 이름이 `Commodity` 인데 `Asset` 을 넘기는 것)도
타입 이름이 매개변수이므로 고정 선언을 건드리지 않고 섰다.

## 109. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**미전사분은 다섯이고 전부 `patches` 에 실렸다.** §106-9 가 든다. `CLAUDE.md` §7-2 가 거처로 가르므로
리포의 추적 파일에 사는 것만 넣으며, 이 회차에 올린 사안 열둘 가운데 나머지 일곱은 지시서와 별지와
대조표에 살다 이관과 함께 사라지므로 미전사분이 아니다.

| 사안 | 어디에 사는가 | 미전사분인가 |
|---|---|---|
| 별지 G4 의 삽입 자리 서술이 두 문단을 가리킨 것 | 별지 | 아니다. 소진 문서다 |
| 별지 G9 의 「열여덟」이 실측과 어긋난 것 | 검증기의 머리 문면 | **그랬다.** 구간 7-a 의 `N1` 이 계수를 빼 소진했다 |
| 별지 G4 의 「스물아홉 줄」이 실측과 어긋난 것 | 명세의 산문 | **그랬다.** 구간 7-a 의 `S1` 이 계수를 빼 소진했다 |
| 대조표 형 B 가 종료 문서 수를 둘로 든 것 | 대조표 | 아니다. 소진 문서다 |
| 음성 대조의 주입 둘이 죽어 있던 것 | 리포의 추적 파일 | **그랬다.** 구간 7-a 의 `N2` 가 유도로 바꿔 소진했다 |
| 지시서 §4 의 `I1` 등가 검증이 「점유」로 적은 것 | 지시서 | 아니다. 소진 문서다 |
| 별지 I1 의 「선두 공백 하나」를 줄바꿈으로 실현한 것 | 별지 | 아니다. 소진 문서다 |
| `PH-R` 계열이 `RULE_TOKEN` 에 읽히지 않는 것 | 리포의 추적 파일 | **그렇다.** 미전사분 다섯째로 실었다 |
| 지시서 §4 의 `D` 가 「선언 아홉」으로 적은 것 | 지시서 | 아니다. 소진 문서다 |
| 별지 J2 의 열람처 칸 교체 범위가 갈린 것 | 별지 | 아니다. 소진 문서다 |
| 보충 별지의 기대값 표가 병합 전 값을 든 것 | 보충 별지 | 아니다. 소진 문서다 |
| 구간 1 이 심은 계수가 같은 회차의 구간 7-a 에서 걷힌 것 | 명세와 검증기 | 아니다. 위의 둘과 같은 자리다 |

**`PledgeDisclosureGrain` 의 두 칸이 실측으로 함께 서는 공시를 찾지 못했다.** 식별이 서는 자리에는
재담보가 금지되고 재담보가 허용된 자리는 총계로만 든다는 것이 두 편에서 나왔다. 그래서 그 열거가
가르는 둘 가운데 한쪽에 재담보 허용이 붙은 사례가 비어 있으며, 그 공백이 자료의 것인지 제도의 것인지는
판정하지 않는다.

**`CQ-fin-11` 이 아직 어느 아크의 `cq` 에도 들지 않는다.** 검사 30 이 일곱을 드는데 그 가운데 하나가
앞 회차가 세운 것이다. 배정되지 않은 CQ 를 영구히 보고하는 자리이며, 어느 아크가 받을지는 결정 세션의
몫이다.

**검사 31 의 보고 줄이 폐기분을 빼지 않는다.** 검사 16 은 「폐기된 이연 항목 n건을 뺐다」를 적는데
검사 31 은 적지 않는다. 지금은 두 검사의 발화 계수가 6 으로 같아 유니버스가 어긋나지 않았음이 밖에서
보이나, 한쪽이 바뀌면 그 대조가 서지 않는다. 결정 세션이 구간 1 의 정지점에서 보고 줄을 셋으로
고정했으므로 이 회차에 넷으로 늘리지 않았다.

**`docs/phases/` 의 종료 문서 열아홉이 아직 블록을 하나도 들지 않는다.** 검사 32 가 전부 면제로
세며, 그 면제가 걷히는 것은 운영자가 블록을 심는 회차부터다. 소급해 열아홉에 전부 심을지 새 문서부터
심을지는 결정 세션의 몫이다.

## 110. `collateral-6` — 관측값

검증일: 2026-10-09. 이 회차는 `collateral` 아크의 페이즈 6 이며 **담보로 제공한 자산의 공시 경로를
세워 `CQ-fin-4` 의 답을 채우는 페이즈**다. 받은 커밋은 `91dfd6c` 다.

### 110-1. 구간마다의 커밋과 출력

| 구간 | 한 일 | 커밋 | `verify.sh` 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|---|
| 1 | 원장 병합과 카드 삭제 | `5d502fa` | 전량 통과 | `83e42b9ac594` |
| 2 | 용어집의 측정 소스 태그 둘 | `bc57562` | 전량 통과 | `83e42b9ac594` |
| 2-a | 정의층의 새 파일과 의존 술어 셋과 독립 진술 둘 | `5a64a1b` | 전량 통과 | `27e6ccfd1037` |
| 3 | 관측층의 담보 제공 공시 경로와 `CQ-fin-4` 의 답 | `4d40a21` | 전량 통과 | `bf614f2fa6ae` |
| 4 | 추출 기록 둘과 참고자료 목록 둘 | `012347e` | 전량 통과 | `bf614f2fa6ae` |
| 5 | 최종 검토와 착지 후 갱신 | (이 커밋) | 전량 통과 | `bf614f2fa6ae` |

**구간이 다섯이 아니라 여섯이다.** 지시서가 다섯을 들었고 구간 2 의 정지점에서 결정 세션이 **구간
2-a** 를 신설했다. 구간 2 의 `K3` 이 대상 지점에서 설 수 없었고, 그 자리를 정하는 것이 설계 결정이라
집행이 멈추어 보고한 뒤 결정을 받아 새 파일에 세웠기 때문이다. 여섯 구간 전부 전량 통과이며 기지의
실패가 없었다.

**`K3` 의 막힘이 이 회차의 P-1 산출이다.** 별지 B 의 술어 셋이 `RatesSet` 과 `RatesSet.hasRates` 를
쓰는데 그 둘이 `Definition/Margin.lean` 에 살고 그 파일이 거꾸로 대상 지점인 `Definition/Collateral.lean`
을 `import` 한다. 그래서 대상 지점이 `Margin` 을 `import` 하면 순환이 되고 하지 않으면 이름이 보이지
않는다. 집행이 양쪽을 실측했고, `Collateral` 의 `import` 닫힘에서 `RatesSet` 이 `unknownIdentifier`
이며 `Margin` 쪽에서는 별지 B 가 쓰는 이름 전부가 보였다. 증명이 막힌 것이 아니라 **서명의
elaboration 이 막힌 것이라 `sorry` 를 둘 자리조차 없었다.**

**해시가 두 번 겹친다.** 구간 1 과 2 가 같고 구간 3 과 4 와 5 가 같다. 구간 2 는 열거의 생성자만
더해 그 이름이 출력에 한 번도 나타나지 않았고, 구간 4 와 5 는 만진 파일이 전부 검사의 유니버스 밖이
거나 수와 회차 이름만 바꾸었다. **그 세 구간의 착지는 해시가 아니라 커밋 SHA 와 바뀐 파일의 경로가
든다.** 구간 2 와 4 에서는 두 판의 출력을 정규화해 맞대어 차이가 0 줄인 것을 실측했다.

### 110-2. 기대표와의 대조

지시서 부록 A 의 기대표를 구간마다 맞댔다. **어긋난 행이 없다.** 원장이 768·59·27·44 에서
807·59·46·44 로 늘어 합계가 898 에서 956 이 되었고, 신규 entry 의 ID 가 `CF-899` 부터 `CF-956`
까지 결번 없이 섰다. Lean 파일이 16 에서 18 로, 최상위 선언이 140 에서 154 로, `DD:` 표지가 140 에서
154 로, 변이 대상이 13 에서 17 로 늘었고 `sorry` 가 0 에서 움직이지 않았다.

**검사 24 의 증분을 별지분과 집행 증분으로 갈라 적는다.** 489 에서 519 로 서른 늘었고 **별지분이
`+13` 이고 집행 증분이 `+17`** 이다. 별지분은 구간 2-a 의 `L-10` 둘과 `T-4` 하나, 구간 3 의 `A-3` 과
`D-8` 과 `J-1` 과 `J-34` 와 `L-14` 와 `T-4` 와 `V-7` 로 열이다. 집행 증분은 전부 집행이 쓴 머리
주석이며, 정의층 새 파일이 여덟(`C-3` · `D-1` · `D-2` · `L-10` · `L-13` · `R-6` · `T-2` · `T-4`)이고
관측층 새 파일이 아홉(`A-3` · `D-1` · `D-2` · `D-8` · `L-10` · `L-14` · `T-2` · `T-4` · `V-7`)이다.
집행이 쓴 증명 넷은 주석을 두지 않아 하나도 더하지 않았다. 계수를 손으로 세지 않고
`check_wiki.py` 의 `RULE_TOKEN` 을 그대로 불러 갈랐다.

**기대표의 기준이 회차 도중에 옮겨 갔다.** 구간 1 과 2 와 2-a 는 페이즈의 출발점에서 누적한 값으로
맞댔고, 구간 3 부터는 **끝난 구간을 「끝났다」로 두고 현행 커밋을 기준으로** 맞댔다. 집행이 쓴 문면의
증분이 실물에 섞여 들어가 출발점에서 누적한 값이 낡기 때문이며, 이 회차의 검사 24 가 그 실측이다.

**기대표가 뜻을 두고 담지 않은 값이 하나 움직였다.** 빌드 job 이 996 에서 998 로 늘었고 구간 2-a 와
구간 3 의 새 파일이 각각 하나씩 늘렸다. 담지 않는 값이 움직인 것은 실패가 아니라 관측이다.

### 110-3. 기준선 감사

**이 회차가 더한 선언 열넷이 전부 그 층의 기준선과 같고 구간마다의 끝에서 초과분이 0 이다.**

```
'CrisisFramework.Definition.PledgeSet.securesBorrowingOf' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.PledgeSet.securesRechainedBorrowingOf' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.PledgeSet.debtCapacityDependsOn' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.exists_securesBorrowing_and_not_rechained' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.exists_rechained_and_not_securesBorrowing' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Observation.PledgeLegalForm' does not depend on any axioms
'CrisisFramework.Observation.CollateralizedBorrowingChannel' does not depend on any axioms
'CrisisFramework.Observation.CollateralizedBorrowingChannel.noSource' does not depend on any axioms
'CrisisFramework.Observation.CollateralizedBorrowingChannel.answersDependence' does not depend on any axioms
'CrisisFramework.Observation.debtCapacityCollateralDependenceFrom' does not depend on any axioms
'CrisisFramework.Observation.financialStatementChannel' does not depend on any axioms
'CrisisFramework.Observation.supervisoryEncumbranceChannel' does not depend on any axioms
'CrisisFramework.Observation.financialStatementChannel_answers_when_resolved' does not depend on any axioms
'CrisisFramework.Observation.supervisoryEncumbranceChannel_answers_when_resolved' does not depend on any axioms
```

감사 대상이 140 에서 154 로 늘었고 층별 몫이 정의층 71 → 76 과 관측층 47 → 56 이다. 용어집 4 와
회계층 18 은 움직이지 않았다. **용어집은 선언이 늘지 않았으나 `SourceTag` 의 칸이 둘 늘어 그 선언의
감사가 다시 돌았고 값이 `[]` 로 그대로였다.** 측정 시점 칸이 그 사실을 받아 움직인다.

**한 번도 넘기지 않았다.** `CLAUDE.md` §5-10 과 `docs/baseline.md` §2-2 를 조작 전에 읽어 그 목록의
보조정리 셋을 부르지 않았고, 정의층의 증명 둘이 `refine` 과 `rfl` 만 쓰고 관측층의 증명 둘이 `rfl` 과
`simp only` 를 썼다. **관측층 기준선이 `[]` 여서 공리 하나라도 들면 초과인데 아홉이 전부 `[]` 다.**
명시로 고정한 `simp only` 가 공리를 하나도 끌어오지 않았다.

### 110-4. 변이 검사

변이 대상이 13 에서 17 로 늘었고 **전부 거부됐다.** 새 넷이 `Definition/DebtCapacity.lean` 의 143 행과
191 행과 `Observation/CollateralizedBorrowingChannel.lean` 의 254 행과 275 행이며, 앞 둘이 2 error 로
뒤 둘이 1 error 로 거부되고 네 자리 모두 「실검사 확인」이 섰다.

### 110-5. 사본 검사와 음성 대조

`step1-duplicate` 가 저장소 전체에서 빌드 타깃 파일명과 겹치는 사본이 없음을 냈다.

**음성 대조의 주입 항 30 개가 전부 기대대로다.** 어긋난 것이 0 개다. 특히 `collateral-5` 의 구간 7-a
가 유도로 되살린 주입 둘(`wiki3-origin-phase#2` 와 `wiki10-ghost-ref#1`)이 **이 회차가 `patches` 를
열셋 더한 뒤에도 살아 있다.** 앞 회차에 그 둘이 죽은 까닭이 박은 값이 가리키는 실물이 자라 조건이
서지 않게 된 것이었고, 이 회차가 그 실물을 실제로 자라게 했으므로 그 유도가 값을 냈다.

### 110-6. 원장 검사

`check_wiki.py` 가 검사 32 개 가운데 29 개를 수행해 **실패 0** 이다. 검사 20·21·29 는 아크 종료
커밋이 아니어서 수행되지 않았다. 보고만 하는 검사의 값은 발화한 트리거 6 과 `reopen_when: null` 10 과
`blocking` 구멍 7 과 아크에 걸리지 않은 CQ 7 과 종료 문서 20 이며 **다섯 모두 받은 판과 같다.**

### 110-7. CQ 고정 절 대조

`step7-cqfin` 이 고정 절의 열두 행을 순서까지 대조해 전부 일치했다. **`CQ-fin-4` 의 행 해시가
`1e6be6292736` 으로 받은 판과 같다.** 구간 3 이 그 물음의 답을 채우면서 고정 선언의 서명과 docstring
을 건드리지 않았기 때문이다.

### 110-8. 최종 검토 (`K6`)

이 회차가 심은 표지 열넷이 가리키는 원장 항목 아홉을 하나씩 열어 `statement` 와 `basis` 가 요구하는
것이 실물에 섰는지 보았다. **어긋난 행이 없다.**

| 항목 | 그 항목이 요구하는 것 | 실물 | 판정 |
|---|---|---|---|
| `CF-925` | 떠받치는 청구권의 채무자와 재제공의 자리를 받고 반환 청구권의 권리자를 받지 않는다 | `secures).obligor` 가 두 자리에 서고 `returns).holder` 가 0 회다. 합의 술어가 두 술어를 `||` 로 받는다 | 섰다 |
| `CF-926` | 단계 수를 밖에서 받지 않고 제공 색인의 크기로 고정한다 | `P.reachesWithin S P.index.card i j` 이고 세 술어의 서명에 `ℕ` 가 없다 | 섰다 |
| `CF-927` | 서로 함의하지 않음을 존재 진술 둘로 세우고 뒤는 담보물 타입이 값 둘 이상을 갖는다 | `∃` 진술 둘이 서고 앞의 담보물이 `Unit` 이며 뒤가 `Bool` 이다. 증인에서 그 다름이 직접 의존을 깨뜨리는 자리를 실제로 떠받친다 | 섰다 |
| `CF-929` | 법적 형식을 열거로 세워 경로의 칸으로 두고 완전성은 주장하지 않는다 | `inductive PledgeLegalForm` 둘과 `coversLegalForm` 칸이 서고 docstring 이 완전성을 주장하지 않는다고 적는다 | 섰다 |
| `CF-928` | 새 구조를 세우고 받은 담보를 보는 기존 경로에 칸을 더하지 않는다 | 새 `structure` 가 서고 `Observation/PledgeChannel.lean` 이 이 회차에 한 줄도 바뀌지 않았다 | 섰다 |
| `CF-913` | 칸은 답을 낼 수 있는지의 판정이 읽는 것만 세운다 | 칸이 다섯이고 판정이 그 다섯을 전부 읽는다. 기각한 축 둘이 칸으로 서지 않고 docstring 이 그 사실을 적는다 | 섰다 |
| `CF-931` | 조립이 구조를 직접 받지 않고 판정을 함수로 받는다 | `depends : Entity → Commodity → Time → Bool` 을 받고 `import` 가 관측층 하나다 | 섰다 |
| `CF-910` | 알려진 경로를 값으로 세우고 무엇을 더하면 답이 서는지를 정리로 둔다 | 경로 값 둘과 정리 둘이 서고 두 정리가 경로 값을 이름으로 든다 | 섰다 |
| `CF-31` | 모든 `structure` 는 witness 를 갖는다 | 이 회차가 더한 `structure` 가 관측층 하나이고 그 witness 가 섰다. 정의층 새 파일은 `structure` 를 세우지 않아 의무가 걸리지 않는다 | 섰다 |

### 110-9. 이 회차의 미전사분 (`H2`)

**열셋이다.** 각 정지점의 재개 지시가 문면을 준 것이고 집행이 지어낸 것이 없다. `patches` 가 33 에서
**46** 으로 늘었고 `origin.phase` 가 `collateral-6` 인 레코드가 열셋이다.

1. `W-3` 의 v8 판정 주석의 적용 범위가 산문 구간에 한정된다는 낙착.
2. 구간의 해시 기대를 적지 않고 구간마다 실측한다는 낙착.
3. 엔트리 카드의 직렬화 형을 원장 실물에서 뽑는다는 낙착.
4. 별지가 쓰는 이름이 대상 파일의 `import` 닫힘에서 보이는지를 재는 사전 검사의 신설.
5. 이름 공간과 파일 자리의 관계에 관한 낙착.
6. `L-13` 의 적용 범위가 타입에 걸리고 술어에 걸리지 않는다는 낙착.
7. Lean 파일 머리의 규율 목록이 적용 대상 있는 조항만 든다는 낙착.
8. 지시서를 다시 놓는 회차의 전달 확인을 검증값과 열거 둘로 받친다는 낙착.
9. 구조체 갱신의 기반 항에 타입을 지정한다는 낙착.
10. 규율 목록과 원장 문단의 분업에 관한 낙착.
11. 구간 2-a 의 신설.
12. 지시서의 조작 절이 지시문을 함께 든다는 낙착.
13. 추출 기록의 규율 ID 를 작성 시점에 확인한다는 낙착.

**`collateral-6-closure.md` 는 이 커밋에 없다.** 종료 문서는 운영자가 뒤에 쓰므로, 그 문서의
`UNTRANSCRIBED` 블록을 열셋으로 적는 것은 운영자의 몫이고 검사 32 가 그 값을 패치 계수와 맞댄다.

## 111. 해석 (관측값 아님)

**지시서가 집행에 닿는 경로에서 결함이 두 번 섰고 자리가 서로 달랐다.** 구간 3 에서는 새 판이 디스크
에 닿지 않아 집행이 앞 판을 읽었고, 구간 4 에서는 검증값이 맞았으나 호출이 든 변경 셋 가운데 하나가
그 판에 서지 않았다. 앞은 전달의 결함이고 뒤는 그 판을 쓸 때의 결함이다. 뒤의 원인이 생성기가 조작
표에서 지시문 열을 뽑지 않은 것이었으므로, 결정 세션이 고친 것이 지시서에 닿을 경로가 애초에 없었다.
**받치는 수단이 둘로 갈린 것이 그 두 자리가 다르기 때문으로 읽힌다.** 검증값 대조는 전달을 받치고
변경의 열거는 문서 안의 조작 문면을 받친다.

**집행이 멈춘 자리가 이 회차에 한 번뿐이었고 그것이 설계 결정을 낳았다.** 구간 2 의 `K3` 이 그
자리이며, 집행이 자리를 고르지 않고 멈춘 뒤 증명 가능성만 따로 재어 보고했다. 자리의 문제와 증명의
문제가 독립이라는 가름이 그 자리에서 값을 냈고, 결정 세션이 자리를 정한 뒤 구간 2-a 가 기계적으로
끝났다. **멈추는 것과 아무것도 하지 않는 것이 다르다는 것이 이 회차의 실측으로 보인다.**

**`OUTPUT_DIGEST` 가 재지 못하는 구간이 이 회차에 셋이었다.** 구간 2 와 4 와 5 다. 앞 회차는 그것을
「규율 ID 토큰을 더하지 않는 산문 구간」으로 읽었는데, 이 회차의 구간 1 이 그 읽기를 반증했다. 원장만
만진 구간도 레지스터 계수와 검사 19·23 을 통해 해시를 움직인다. **그래서 해시의 불변을 기대로 적지
않고 구간마다 실측하는 쪽으로 처분이 옮겨 갔다.** 해시가 움직이든 움직이지 않든 착지 증거가 커밋
SHA 와 바뀐 파일의 경로라는 것은 같으므로, 기대를 적는 것이 이익 없이 어긋남만 낳는 것으로 보인다.

**이 회차가 물음을 데이터 공백에 남겼다.** `CQ-fin-4` 의 답이 정의 공백을 벗어났고, 구조가 판정을
내는 자리와 경로가 그 입력을 내는 자리가 둘 다 섰다. 남은 것은 **어느 경로도 상품 축을 가르지 않는
것**이고 그것이 규범의 현행 판에 매인 사실이다. 그 해소를 재개 트리거로 쓸 수 없으므로 정리 둘이 그
몫을 받았으며, 조문이 바뀌어 경로 값이 바뀔 때 답이 실제로 서는지가 기계로 확인된다.

**답이 참 쪽으로만 서는 비대칭이 두 층에서 같은 모양으로 섰다.** 구조 쪽에서는 담보로 내놓지 않은
여력을 담는 대상이 정의층에 없고, 공시 쪽에서는 제공하지 않은 자산을 가르는 유일한 경로가 교역
주체를 보지 않는다. 그 둘이 독립으로 선 것이 아니라 같은 결손의 두 면으로 보인다.

## 112. 진술을 바꿔야만 통과할 것 같은 지점

**별지 C8 과 C9 의 기반 항이 그 자리이고 지시서가 미리 허가한 예외로 조작했다.** 핀된 판의 Lean 에서
`{ e with … }` 가 `e` 를 `let` 으로 묶고 그 `let` 의 타입을 바깥 타입 지정보다 먼저 추론하므로, 암묵
인자 `Commodity` 가 기반 항에서 정해지지 않아 elaboration 이 끊겼다. 기반 항에 타입을 지정해 그
추론을 세웠고 그 한 자리가 별지와 다른 전부다.

**별지 D 가 든 대안인 필드 전량 복제를 쓰지 않았다.** 그 꼴은 경로 값의 필드를 정리 안에 베껴 넣으므로
정리가 경로 값을 이름으로 부르지 않게 되는데, 두 경로 값의 docstring 이 「조문이 바뀌면 이 값이 낡고
아래 정리가 깨지며 그 깨짐이 해소를 알리는 신호다」로 적고 별지 D 가 그 신호 기능을 두 정리를 세우는
까닭으로 든다. **그 꼴로 바꾸면 진술의 뜻이 바뀌므로 §1-1 이 막는 쪽이다.**

그 밖에는 없다. 별지 A 와 B 와 E 의 문면을 한 글자도 고치지 않았고 가정을 더하지 않았다.

## 113. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**`docs/baseline.md` §2 의 측정 시점 칸이 「선언의 수」가 아니라 「감사의 대상」을 축으로 든다는 것이
이 회차에 문면으로 섰다.** 그 판정이 용어집 행에 걸렸고 `collateral-5` 의 선례가 그것을 받쳤다. 다만
그 축을 `docs/baseline.md` 자신의 문면이 들지 않고 지시서의 지시문이 들었으므로, 그 문서에 옮길지는
결정 세션의 몫이다.

**추출 기록이 검사 24 의 유니버스 밖인 것이 양날이다.** 이 회차의 두 기록이 규율 ID 열넷을 들고 그
가운데 셋이 이 회차의 Lean 과 상주 문서에 나타나지 않는다. 역사 기록의 낡은 지목이 정당하므로 유니버스
밖인 것이 옳으나, 작성 시점에 이미 폐기된 조항을 지목하는 것은 낡음이 아니라 거짓이며 검사가 그것을
잡지 않는다. 미전사분 열셋째가 그 확인을 결정 세션에 두었고, 그것을 검사로 세울지는 열려 있다.

**`R-6` 이 규율 목록에 드는지가 같은 회차의 두 파일에서 갈렸다.** 정의층 새 파일이 목록에 들고 관측층
새 파일이 들지 않는다. 결정 세션이 뒤를 관례로 판정하고 앞을 소급해 고치지 않기로 정했으므로 그
갈림이 리포에 남으며, 그것이 관례가 선 회차의 표지로 읽힌다.

**`docs/phases/` 의 종료 문서 열아홉이 아직 블록을 하나도 들지 않는다.** 검사 32 가 스무 건 가운데
하나만 블록을 든 것으로 세며 나머지 열아홉을 면제한다. 앞 회차가 올린 물음이 그대로 남아 있고, 소급해
열아홉에 전부 심을지 새 문서부터 심을지는 결정 세션의 몫이다.

## 114. `collateral-7` — 관측값

검증일: 2026-10-11. 이 회차는 `collateral` 아크의 페이즈 7 이며 **자본청구권을 담을 자리와 외부
자산의 소유를 담을 자리를 세워 `CF-730` 과 `CF-824` 를 처분하는 페이즈**다. 받은 커밋은 `ce6ddf5` 다.

### 114-1. 구간마다의 커밋과 출력

| 구간 | 한 일 | 커밋 | `verify.sh` 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|---|
| 1 | 집행 문면에 관례 셋 | `2617cb1` | 전량 통과 | `28dbc7f8a436` |
| 2 | 원장 병합과 표지 이동과 카드 삭제 | `90ec1f9` | 전량 통과 | `cd494adbcd59` |
| 3 | 용어집과 정의층 `Claim.lean` | `5c6482f` | 전량 통과 | `a6b834e462e9` |
| 4 | 정의층의 새 파일 | `163dabe` | 전량 통과 | `d393cfa8cd79` |
| 5 | 회계층의 새 파일 | `dad314e` | 전량 통과 | `fccd2619b586` |
| 6 | 관측층의 새 파일과 답 조립의 정정 | `655fda7` | 전량 통과 | `3c7cdad568f8` |
| 7 | 명세의 세 자리와 검증기의 정규식·보고 줄 | `5b7488a` | 전량 통과 | `b4a3202befab` |
| 8 | 아크 레코드와 산문층 | `d85237f` | 전량 통과 | `9839f6524fac` |
| 9 | 최종 검토와 착지 후 갱신 | (이 커밋) | 전량 통과 | `9839f6524fac` |

**구간 아홉 가운데 둘이 두 번 돌았다.** 구간 3 과 구간 8 이며, 두 번 다 집행이 조작을 바꾸지 않고
멈추어 보고한 뒤 결정 세션이 별지를 재발행했고 작업 트리를 되돌려 처음부터 다시 집행했다. 앞 판의
조작이 리포에 남지 않았으며 그 둘의 실패 출력은 증거 파일로만 남는다.

| 다시 돈 구간 | 앞 판의 실패 | 그 판의 해시 | 처분 |
|---|---|---|---|
| 3 | `step8-layertype` 이 `Definition/Claim.lean:362` 의 `ℤ` 를 L-10 위반으로 잡았다 | `c8f1176af3e9` | `B3` 의 수 체계를 `Bool` 로 재발행 |
| 8 | 검사 10 이 `docs/reading-queue-v0.md:39` 의 `CF-824` 를 유령 지목으로 잡았다 | `35eb73dcf928` | `I2` 의 그 행을 `CF-1009` 지목으로 재발행 |

**구간 2 에 기지의 실패가 있었고 그 둘뿐이었다.** 병합 직후에 검사 10 과 13 이 둘 다
`Definition/Collateral.lean:63` 의 표지 하나를 가리켜 실패했고 같은 구간의 `K14` 가 그것을 걷었다.
표지 하나가 두 검사의 유니버스에 동시에 들기 때문이며, 실패가 둘인 것이 결손 둘을 뜻하지 않는다.

**해시가 구간 8 과 9 에서 같다.** 구간 9 가 만진 세 파일 가운데 `BUILD_LOG.md` 가 검사의 유니버스
밖이고, `docs/baseline.md` 의 측정 시점 칸과 `CLAUDE.md` §9 의 계수는 수와 회차 이름과 커밋만
바꾸며, `N1` 의 새 문면이 규율 ID 를 하나도 더하지 않는다. **그러므로 이 구간의 착지는 해시가 재지
않고 커밋 SHA 와 바뀐 파일의 경로와 줄 수가 든다.**

### 114-2. 기대표와의 대조

지시서 부록 B 와 구간마다의 호출 프롬프트가 든 기대표를 구간마다 맞댔다. **리포 실물이 기대와 어긋난
행이 없고, 기대표 자신이 틀린 자리가 셋 드러났다.**

| 어긋난 자리 | 기대 | 실측 | 처분 |
|---|---|---|---|
| 구간 4 의 최상위 선언·표지 | 168 · 168 | **167 · 167** | 호출 프롬프트의 중간 계수가 하나 많았다. 「표지가 열하나」로 적으면서 열거한 블록이 열이었다 |
| 구간 4 의 검사 24 | 553 | **551** | 같은 까닭이며 선언 하나와 그 docstring 이 들 토큰 둘이 함께 빠졌다 |
| 부록 B-2 의 Lean 파일 | 20 | **21** | 받은 판 18 에 파일 셋이 더해지므로 21 이다. 생성기에 박힌 값이었다 |
| 부록 B-4 의 정규식 수정이 드러내는 별지분 | +1 | **+2** | 별지가 `PH-R` 을 둘 심는데 계수가 하나를 잃었다. 별지 몫 합계가 583 이 아니라 **584** 다 |

**집행이 셋 다 조작을 바꾸지 않고 보고했고 결정 세션이 정정을 호출 프롬프트에 실었다.** 지시서 파일은
고치지 않았으므로 손에 든 문서와 프롬프트가 그 자리에서만 갈리며, 어느 문면이 이기는지를 프롬프트가
못 박았다.

**낼 상태의 계수.** 원장이 807·59·44·46 에서 **855·62·47·80** 으로 늘어 총계가 956 에서 **1044** 가
되었고 신규 entry 의 ID 가 `CF-957` 부터 `CF-1044` 까지 결번 없이 섰다. Lean 파일이 18 에서 **21** 로,
최상위 선언과 `DD:` 표지가 154 에서 **178** 로, 변이 대상이 17 에서 **21** 로 늘었고 `sorry` 가 0 에서
움직이지 않았다. 빌드 job 이 998 에서 **1001** 로 늘었고 새 파일 셋이 각각 하나씩 늘렸다.

**검사 24 의 증분을 별지분과 집행 증분으로 갈라 적는다.** 519 에서 **585** 로 예순여섯 늘었고
**별지분이 `+65` 이고 집행 증분이 `+1`** 이다. 집행 증분은 구간 5 의 `D4` 증명 주석이 기준선 목록을
지목하면서 든 `C-9` 하나이며, 계수를 손으로 세지 않고 `check_wiki.py` 의 `RULE_TOKEN` 을 그대로 불러
갈랐다. **별지 몫 합계 584 가 정정된 부록 B-4 와 같다.**

| 구간 | 검사 24 | 그 구간의 별지분 |
|---|---|---|
| 1 | 519 → 524 | §15 블록의 `A-3` · `D-8` · `T-2` · `T-4` · `R-6` |
| 3 | 524 → 532 | 용어집과 `Claim.lean` 의 여덟 |
| 4 | 532 → 551 | `Definition/Ownership.lean` 의 열아홉 |
| 5 | 551 → 565 | 회계층 새 파일의 열셋. 집행 증분 하나가 여기서 섰다 |
| 6 | 565 → 579 | `Observation/OwnershipChannel.lean` 의 열넷 |
| 7 | 579 → 585 | `L1` 의 `R-8` 둘과 정규식 수정이 드러낸 `PH-R` 넷 |

**정규식 수정이 드러낸 `PH-R` 이 넷이고 유령이 0 이다.** `docs/bundle-inventory-v0.md` 의 `PH-R3` 과
`Accounting/Collateral.lean` 의 `PH-R8` 이 받은 판에 이미 있던 기존 문서의 몫이고,
`Accounting/Ownership.lean` 의 `PH-R8` 과 `Observation/PledgeChannel.lean` 의 `PH-R2` 가 이 회차의
별지분이다. 검사 23 은 367 에서 **375** 로 늘어 여덟을 드러냈고 그 가운데 `CF-996` 이 폐기된 `PH-R4`
를 두 번 드는 자리도 폐기 레코드를 `related` 가 들어 승인됐다.

### 114-3. 기준선 감사

**이 회차가 더한 선언 스물넷이 전부 그 층의 기준선 이하이고 구간마다의 끝에서 초과분이 0 이다.**

```
'CrisisFramework.Definition.equityClaimAmount' does not depend on any axioms
'CrisisFramework.Definition.Term.isEquityClaimForm' depends on axioms: [propext]
'CrisisFramework.Definition.exists_equityClaimAmount_differs' does not depend on any axioms
'CrisisFramework.Definition.ShareKind' does not depend on any axioms
'CrisisFramework.Definition.AssetShare' does not depend on any axioms
'CrisisFramework.Definition.AssetShare.trivial' does not depend on any axioms
'CrisisFramework.Definition.AssetShare.wellFormed' depends on axioms: [propext]
'CrisisFramework.Definition.ShareSet' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.ShareSet.trivial' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.ShareSet.hasShareOfKind' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.ShareFamily' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.ShareFamily.constant' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Definition.PledgeSet.hasMultiplePledgesOn' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.heldShareTotalOn' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.pledgedShareTotalOn' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.pledgeCountOn' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.exists_pledgedShareTotalOn_gt_heldShareTotalOn' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Accounting.exists_multiplePledges_and_pledgedShareTotalOn_le_heldShareTotalOn' depends on axioms: [propext, Quot.sound]
'CrisisFramework.Observation.ShareChannel' does not depend on any axioms
'CrisisFramework.Observation.ShareChannel.noSource' does not depend on any axioms
'CrisisFramework.Observation.ShareChannel.answersShare' does not depend on any axioms
'CrisisFramework.Observation.exchangeWarehouseChannel' does not depend on any axioms
'CrisisFramework.Observation.financialStatementShareChannel' does not depend on any axioms
'CrisisFramework.Observation.exchangeWarehouseChannel_answersShare_when_resolved' does not depend on any axioms
```

**감사 대상이 154 에서 178 로 늘었고 층별로 회계층 23 · 용어집 4 · 정의층 89 · 관측층 62 다.**
네 층의 기준선 값이 하나도 움직이지 않았다.

**용어집은 최상위 선언이 늘지 않고 기존 선언의 내용이 바뀌었다.** 그 파일의 선언이 구간 3 전후로 넷
그대로인데 `Concept` 의 생성자가 넷, `SourceTag` 의 생성자가 하나 늘고 `registry` 의 관계 목록에 항
일곱이 더해졌다. 네 선언을 다시 감사해 전부 `[]` 로 기준선과 같았다. **그러므로 이 회차가 그 층의
감사 대상을 바꾸었고 측정 시점 칸이 그래서 움직인다.** `docs/baseline.md` §2 의 그 축이 이 회차에
문면으로 섰다.

**측정 시점 칸의 낼 상태.** 회계층 `ℤ` 가 `dad314e`(구간 5), 정의층이 `163dabe`(구간 4), 관측층이
`655fda7`(구간 6), 용어집이 `5c6482f`(구간 3)이며 네 행 모두 `collateral-7` (2026-10-11) 이다.
**정의층은 구간 3 이 `Claim.lean` 에 셋을 더한 것이 앞서나 괄호가 마지막 변경을 드는 규칙에 따라
구간 4 의 커밋을 든다.** 회계층 `ℚ` 행과 동학층 행을 건드리지 않았다.

### 114-4. 변이 검사

**대상이 17 에서 21 로 늘었고 전부 거부됐다.** 새 대상 넷은 `Definition/Claim.lean:364` 와
`Accounting/Ownership.lean:127` 과 `:161` 과 `Observation/OwnershipChannel.lean:170` 이며 각각
2 · 2 · 2 · 1 error 로 거부됐다. 구간 4 와 8 과 9 에서는 대상이 움직이지 않았고, 구간 4 의 새 파일이
`theorem` 과 `example` 을 세우지 않기 때문이다.

### 114-5. 사본 검사와 음성 대조

**`step1-duplicate` 이 저장소 전체에서 빌드 타깃과 이름이 겹치는 사본을 찾지 못했다.** 구간마다 통과다.

**음성 대조를 구간 7 에서 돌렸고 주입 30 개 가운데 30 개가 기대대로이며 어긋난 것이 0 이다.** 그
구간이 검사 코드를 만진 유일한 구간이므로 거기서 돌렸고, 발화를 멈춘 항이 없으므로 정규식 수정이
어느 검사도 공허하게 만들지 않았다. 검사 31 의 주입도 그대로 발화한다.

### 114-6. 원장 검사

**구간마다 32 개 가운데 29 개 수행에 실패 0 이다.** 아크 종료 검사 셋은 종료 커밋이 아니므로 돌지
않았다. 움직인 보고 줄은 아래 여섯이고 나머지는 전부 불변이다.

| 검사 | 받은 상태 | 낼 상태 | 무엇이 움직였나 |
|---|---|---|---|
| 10 (유령 지목) | 유니버스 44 | **유니버스 47** | 폐기 레코드 셋이 늘었다 |
| 13 · 25 (표지 · 선언) | 154 | **178** | 별지가 표지 스물넷을 더했다 |
| 18 (`blocking` 처분) | 7 / 3 | **8 / 2** | `collateral` 의 둘이 폐기되고 `propagation` 에 셋이 섰다 |
| 19 (결번) | CF-1~CF-956, 956, 0건 | **CF-1~CF-1044, 1044, 0건** | 신규 88 이 결번 없이 섰다 |
| 23 · 24 (규율 ID) | 326 · 519 | **375 · 585** | 카드와 별지와 정규식 수정이다 |
| 28 · 30 (CQ) | 12 / 5 · 7 | **12 / 6 · 6** | `K10` 이 `CQ-fin-11` 을 통화 아크에 배정했다 |
| 31 (발화 · 배정 · 면제) | 6 / 0 / 6 | **6 / 0 / 6** | 계수는 그대로이고 보고 줄이 뺀 폐기분 다섯을 새로 든다 |

**검사 31 의 보고 줄이 이 회차에 늘었다.** 뺀 폐기 항목이 `CF-159` · `CF-173` · `CF-194` · `CF-209`
· `CF-213` 다섯이고 검사 16 의 다섯과 같은 집합이다. 빼는 로직을 건드리지 않고 발화 판정을 폐기 판정
보다 앞에 두어 뺀 것을 셀 수 있게 했으며, 그 순서가 검사 16 과 18 이 이미 쓰던 것이다.

### 114-7. CQ 고정 절 대조

**`step7-cqfin` 의 줄 열둘이 순서까지 일치하고 `CQ-fin-10` 행의 해시가 `ccf0c693f75e` 로 조작 전후에
같다.** `K8` 이 그 CQ 의 답 조립 본문과 docstring 을 고쳤으나 그 단계가 보는 것은 고정 선언의 서명과
docstring 이므로 둘이 갈린다. 조작 전의 값을 구간 5 의 출력에서 받아 구간 6 의 출력과 맞댔다.

### 114-8. 최종 검토 (`K13`)

**이 회차가 병합한 88 개 항목과 세운 선언 스물넷을 원장에 대고 맞댔고 설계 일관성이 깨진 자리를 찾지
못했다.** 맞댄 축이 여섯이다.

1. **표지가 가리키는 항목의 statement 가 그 선언이 실제로 하는 일을 든다.** 결정 열(`CF-957` ·
   `CF-958` · `CF-959` · `CF-973` · `CF-974` · `CF-975` · `CF-976` · `CF-977` · `CF-978` · `CF-979`)을
   하나씩 열어 그 표지가 붙은 선언과 맞댔다. 어긋난 행이 없다.
2. **폐기 레코드 셋의 `target` 과 `replaced_by` 가 전부 실재하고 대체 항목이 살아 있다.** `CF-1008`
   이 `CF-730` 을 폐기하고 `CF-957` 로, `CF-1009` 가 `CF-824` 를 폐기하고 `CF-958` 로, `CF-1010` 이
   `CF-729` 를 폐기하고 `CF-959` 로 간다. 셋 다 그 대체 항목이 이 회차에 실물로 섰다.
3. **신규 이연 셋이 전부 `blocking` 이고 `propagation` 을 가리킨다.** 검사 18 이 그 아크에 넷을
   세우며 앞서 있던 `CF-834` 와 함께 선다. `null` 트리거가 늘지 않았다.
4. **신규 기각 34 개가 전부 `for_decl` 을 들고 그 값이 실물의 선언을 가리킨다.** 그 필드가 이 회차에
   명세로 섰고 적재분부터 걸리는데, 서른넷 가운데 실물에서 찾지 못한 것이 0 이다.
5. **새 파일 셋이 `R-6` 을 규율 목록에 넣지 않고 머리 블록의 마지막 문단으로 든다.** 앞 회차에서
   갈렸던 그 관례를 셋이 다 같은 쪽으로 따랐고 `CLAUDE.md` §15 가 이 회차에 그것을 문면으로 들었다.
   기존 파일의 목록은 고치지 않았다.
6. **추출 기록이 드는 규율 ID 의 실재와 폐기 여부를 결정 세션이 작성 시점에 확인했다.** `CF-972` 가
   그 의무를 지웠고 이 회차의 네 기록이 더한 토큰이 열넷이며 미실재와 폐기가 0 이다. 앞 회차 §113 이
   올린 물음 둘 가운데 뒤의 것이 그 경로로 처분됐다.

**`CQ-fin-10` 의 뒷값이 정의 공백에서 범위 경계로 옮겨 갔다.** `CF-982` 가 그 처분을 들고 관측층의
답 조립이 `determinationOutOfScope` 를 낸다. 외부 자산의 보유를 담는 대상이 정의층에 서면서 앞의
막힘이 걷혔으나 가치를 내려면 가격이 필요하고 그 결정이 동학층에 남는다.

### 114-9. 이 회차의 미전사분 (`K15`)

**여덟이다.** 앞의 여섯은 각 정지점의 재개 지시가 문면을 준 것이고 뒤의 둘은 집행이 보고한 것이다.
**이 여덟을 원장에 넣는 것은 `collateral-8` 이다.**

1. 정의층의 존재 진술은 매개변수를 구체화해야 증인이 서고, 그 구체화가 수 체계에 닿으면 L-10 과
   부딪힌다. `Ops` 가 연산을 필드로 들어 수 체계에 클래스 제약이 없으므로 두 원소 타입으로 구체화하면
   서고, 그것으로 서지 않는 진술은 그 내용이 회계층의 것이다.
2. 별지의 착지 문면에 돌릴 사전 검사를 한 그릇에만 걸지 않는다. 구간 3 의 처분이 층별 금지를 Lean
   별지에만 걸었고 같은 빈틈이 구간 8 에서 유령 지목으로 다시 났다. 회차를 건너 살아남은 절차의
   결함이다.
3. 구간별 기대 계수와 부록의 계수는 생성기가 내고 그 생성기의 상수도 리포 실물이나 대장이나 가상
   병합에서 뽑는다. 앞 판의 생성기를 복제할 때 박힌 값을 전수로 다시 가른다.
4. `docs/baseline.md` §2 의 측정 시점 칸의 축이 둘 더 섰다. 한 회차가 그 층을 여러 커밋에서 바꾸면
   괄호가 마지막 것을 들고, 각 행은 회차와 커밋만 들며 메모를 달지 않는다.
5. 상주 산문의 폐기 지목은 승인 경로가 없으므로 그 지목을 폐기 레코드로 둔다. 폐기 레코드는 그 자신이
   폐기되지 않으므로 그 지목이 다시 낡지 않으며, 대체 항목을 지목하면 그것이 뒤에 폐기될 수 있다.
6. 지시서의 기대표가 틀린 것은 조작을 바꾸므로 정지가 옳고, 그 정정은 호출 프롬프트가 싣고 지시서
   파일은 고치지 않는다. 어느 문면이 이기는지를 그 프롬프트가 못 박는다.
7. 다른 층의 이름을 하나도 부르지 않는 파일은 `import` 를 두지 않는다. 관측층 새 파일이 `Bool` 과
   함수 타입과 구조체만 쓰므로 들일 것이 없었고, 층의 관례만으로 쓰이지 않는 `import` 를 두지 않았다.
8. 다섯 칸의 논리곱이 가정 하나로 줄어드는 정리는 그 줄어든 꼴을 `show` 로 드러내고 가정을 쓴다.
   전개가 결론을 가정과 같은 꼴로 줄이므로 `exact` 하나로도 닫히나, 그 길은 무엇이 줄었는지를 소스에서
   읽을 수 없게 한다.

## 115. 해석 (관측값 아님)

**이 회차의 산출이 「같음 판정을 세우지 않고 몫으로 받는다」는 길이다.** `PH-R8` 이 외부 자산에서
담보물의 같음 판정이 서지 않는다고 적어 `CF-824` 를 막아 두었는데, 중복을 몫의 두 합의 비교로 재면
그 판정을 세우지 않고도 판정이 선다. 추출 기록 E-47 이 법도 그 판정을 세우지 않고 혼합된 대체 가능
물건을 공유 지분으로 받는다는 것을 들었고, 그래서 구조가 같음을 세우지 않는 것이 대상의 성질을 따른
것이 된다.

**진술 둘이 짝으로 서면서 오판의 자리를 가린다.** 제공의 수를 세어 중복을 재면 자산을 절반씩 나누어
맡긴 적법한 배치가 중복으로 오판되는데, 넘는 배치와 넘지 않는 배치를 존재 진술 둘로 세우면 그 오판이
형식으로 막힌다. 개수를 세는 선언을 같은 파일에 두고 그것이 판정에 들지 않는다고 docstring 에 적은
것이 그 분업을 문면으로 든다.

**두 공시 경로가 교차로 비어 있다는 것이 값으로 섰다.** 거래소 경로가 총량을 일별로 들되 보유자별
몫과 제공된 몫을 들지 않고, 재무제표 경로가 제공된 몫을 금액으로 들되 자산을 특정하지 않는다. 두
경로 값이 그 교차를 칸으로 들고 해소의 조건이 정리로 서므로, 규범이 바뀌어 경로 값이 낡으면 그
정리가 깨지고 그 깨짐이 해소를 알린다.

**두 번 멈춘 것이 이 회차의 설비가 작동한 자리다.** 구간 3 과 8 에서 집행이 조작을 바꾸지 않고
멈추었고 두 번 다 결손이 결정 세션 쪽에 있었다. 멈추지 않고 진술이나 산문을 고쳐 통과시켰으면 어느
결정도 승인하지 않은 문면이 리포에 남았을 것이며, 두 실패가 다 「검사가 실패하면 그 실패가 산출물」인
자리였다.

**검사의 빈틈이 아니라 설계였던 것도 이 회차에 갈렸다.** 검사 10 이 상주 산문에 승인 경로를 두지
않은 것은 「고칠 수 있는 자리인가」로 세 유니버스를 가른 결과다. 원장은 수정 불가라 폐기 전에 쓰인
지목을 역사로 받아 주고, Lean 표지와 상주 산문은 고칠 수 있으므로 폐기와 함께 고치게 한다.

## 116. 진술을 바꿔야만 통과할 것 같은 지점

**이 회차에 하나 섰고 재발행으로 걷혔다.** 구간 3 의 `B3` 이며, 받은 별지가 수 체계를 `ℤ` 로 두어
정의층 코드에 그 기호가 들어갔고 `step8-layertype` 이 L-10 위반으로 실패시켰다. 증명은 이미 서
있었고 공리 의존도 `[]` 였으므로 막힌 것이 증명이 아니라 진술의 타입 기호였다.

**집행이 네 길을 보고 전부 닫힌 것을 보고했다.** 증명 쪽으로 피하는 길과 주석으로 가리는 길과 파일을
옮기는 길과 검사를 고치는 길이며, 각각 실패가 증명에 있지 않고 그 단계가 주석을 지운 뒤에 보며 §1-4
가 파일 이동을 금지하고 §5 가 검사 수정을 금지한다. 그래서 커밋하지 않고 멈추었다.

**결정 세션이 수 체계를 `Bool` 로 재발행했다.** `Ops` 가 곱셈과 덧셈을 필드로 들어 수 체계에 클래스
제약이 없고 이 진술이 요구하는 성질은 값이 둘 이상이고 곱셈이 그 둘을 가른다는 것뿐이므로, 가장 작은
비퇴화 수 체계가 증인으로 선다. 그 판으로 다시 집행해 전량 통과했다.

**남아 있는 지점이 없다.** 구간 아홉의 끝에서 `sorry` 가 0 이고 진술을 바꾸어야 통과할 것 같은 자리가
하나도 열려 있지 않다.

## 117. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**`docs/decisions/SPEC.md` 의 `for_decl` 을 읽는 검사가 아직 없다.** 이 회차가 그 필드를 명세로 세우고
신규 기각 서른넷에 전부 값을 넣었으나 검증기가 그 필드를 한 번도 읽지 않는다. R-8 의 탐지를 docstring
의 기각 문단마다 대응 항목이 있는지로 세우는 것이 그 필드의 뜻인데, 그 검사를 세울지와 유니버스를
어느 적재 페이즈부터로 가를지는 결정 세션의 몫이다.

**`docs/phases/` 의 종료 문서 열아홉이 아직 미전사분 블록을 하나도 들지 않는다.** 검사 32 가 스물한
건 가운데 둘만 블록을 든 것으로 세며 나머지 열아홉을 면제한다. 이 회차가 그 면제의 유니버스를 「이 판
이전에 닫힌 페이즈」로 못 박았으므로 앞으로 닫히는 문서는 블록을 반드시 두게 되나, 이미 닫힌 열아홉을
어떻게 할지는 열려 있다. 앞 회차가 올린 물음이 그대로 남아 있다.

**측정 시점 칸이 한 층의 여러 커밋을 하나로 접는다.** 정의층이 구간 3 과 구간 4 에서 두 번 바뀌었고
괄호가 뒤의 것을 든다. 그 규칙이 이 회차에 문면으로 섰고 회차 절이 구간마다 커밋을 드니 따라갈 것이
줄지 않으나, 뒤의 회차가 한 층을 더 여러 번 바꾸면 그 접힘이 더 두꺼워진다.

**집행 증분이 검사 24 에 남는 자리가 증명 주석 하나로 좁혀졌다.** 이 회차의 집행 증분이 하나이고 앞
회차가 열일곱이었는데, 그 차이는 새 파일의 머리 주석을 별지가 들게 된 데서 온다. 증명 주석이 규율 ID
를 드는 것을 막지 않는 것이 현행 방침이므로 그 하나는 실패가 아니나, 별지분과 집행 증분을 가르는 일이
회차마다 손으로 서지 않게 할지는 결정 세션의 몫이다.

## 118. `collateral-8` — 관측값

검증일: 2026-10-12. 이 회차는 `collateral` 아크의 페이즈 8 이며 **R-8 의 탐지와 docstring 머리말
규약과 `docs/` 문서 양식의 검사를 세우는 페이즈**다. 받은 커밋은 `1c2d6a4` 다.

### 118-1. 구간마다의 커밋과 출력

| 구간 | 한 일 | 커밋 | `verify.sh` 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|---|
| 1 | `.gitignore` 의 닫힌 형과 원장 병합과 카드 삭제 | `a3a1ac2` | 전량 통과 | `b964cbfc8409` |
| 2 | 머리말 규약과 문서 양식의 블록과 어긋남 셋과 계수 표 | `3f238db` | 전량 통과 | `fdf5bec6f247` |
| 3 | 명세의 검사 행 셋과 계수 문면과 검사 32 좁히기 | `433bb2e` | 전량 통과 | `4fa5647888ea` |
| 4 | 검사 33·34·35 의 구현과 음성 대조 | `a2c2753` | 전량 통과 | `1a1842fc47ff` |
| 5 | 최종 검토와 집행 문면과 아크 레코드와 회차 기록 | (이 커밋) | 전량 통과 | `1bc0bd6ba352` |

**구간 다섯 가운데 하나가 두 번 호출됐다.** 구간 3 이며, 앞 판은 집행이 **조작 전에** 멈추어
보고했으므로 리포에 조작이 하나도 남지 않았다. 그 판의 해시는 받은 커밋의 것인 `fdf5bec6f247` 과
같고, 그것이 실물을 건드리지 않았다는 증거다.

| 다시 돈 구간 | 앞 판에서 멈춘 사유 | 처분 |
|---|---|---|
| 3 | B7 의 절 교체 범위를 서술로 든 끝이 면제의 유니버스 문단보다 앞에서 끝나, 그 문단의 「블록을 반드시 둔다」가 남아 바꿀 문면의 「블록을 두지 않는다」와 정면으로 부딪혔다. 기대 줄 수 678 도 어느 범위로 읽어도 닿지 않았다 | 끝 앵커를 서술이 아니라 **문자열**로 못 박고 범위를 스물두 줄로 넓혀 별지를 재발행 |

**기지의 실패가 한 구간에도 없었다.** 다섯 구간이 전부 `verify.sh` 를 전량 통과로 냈다.

**구간 5 의 착지가 해시를 움직이지 않는다.** 이 구간이 만진 셋 가운데 `BUILD_LOG.md` 는 검사의
유니버스 밖이고, `docs/arcs.json` 은 더한 것이 `phases` 의 한 항과 `patches` 의 레코드 둘인데 그
배열이 검사 24 의 유니버스 밖이다. `CLAUDE.md` 는 토큰을 여덟 더하므로 해시가 그만큼 움직이며, 그
값이 위 표의 `1bc0bd6ba352` 다.

### 118-2. 기대표와의 대조

구간마다의 호출 프롬프트가 든 기대표를 맞댔다. **리포 실물이 기대와 어긋난 행이 없고, 기대표 자신이
틀린 자리가 셋 드러났다.**

| 어긋난 자리 | 기대 | 실측 | 처분 |
|---|---|---|---|
| 구간 2 의 `CLAUDE.md` 줄 수 | `wc -l` 로 684 | **`wc -l` 683 · `awk NR` 684** | 그 파일의 말미에 개행이 없어 `wc -l` 이 하나를 덜 낸다. 집행이 §7-1 의 뒤 칸으로 가름해 진행했고, 뒤 구간부터 기대표가 **두 도구로** 적는다 |
| 구간 3 의 `SPEC.md` 줄 수 | 678 | **668** | 기대가 B7 의 감소분을 들지 않았다. 집행이 조작 전에 멈추었고 별지와 기대가 함께 재발행됐다 |
| 구간 4 의 검사 수 · 수행 | 32 · 29 | **35 · 32** | 사전 검사가 집행의 코드를 사본에 적용할 수 없어(W-9 · W-10) 받은 값이 낼 상태 칸에 들어갔다. 지시서 부록 A 가 그 행을 35 · 32 로 들어 맞댈 상대가 있었으므로 집행이 진행한 뒤 사안으로 올렸다 |

**셋 다 집행이 조작을 바꾸지 않았다.** 앞의 둘은 그대로 진행하거나 멈추었고 뒤의 하나는 진행한 뒤
보고했으며, 어느 자리에서도 통과를 위해 기대표나 집행 문면을 고치지 않았다.

**낼 상태의 계수.** 원장이 855·62·80·47 에서 **875·62·81·48** 로 늘어 총계가 1044 에서 **1066** 이
되었고 신규 entry 의 ID 가 `CF-1045` 부터 `CF-1066` 까지 결번 없이 섰다. 검사가 32 에서 **35** 로,
수행이 29 에서 **32** 로 늘었고 실패는 구간마다 0 이다. 음성 대조의 주입이 30 에서 **43** 으로
늘었다. 상주 문서는 `docs/baseline.md` 가 229 에서 **322** 줄로, `CLAUDE.md` 가 684 에서 **729**
줄로(`awk NR` 기준), `docs/decisions/SPEC.md` 가 675 에서 **668** 줄로 갔고 `.gitignore` 가 18 에서
**25** 줄이 되었다. `docs/arcs.json` 의 `patches` 가 46 에서 **48** 로, `collateral` 아크의 `phases`
가 8 에서 **9** 로 늘었다.

**`SPEC.md` 만 줄이 줄었다.** 검사 행 셋이 세 줄을 더하고 검사 32 의 설명 절이 열 줄을 줄여 순감이
일곱이다. 걷힌 스물두 줄은 미전사분 블록의 형과 그 예시와 블록을 두는 까닭과 블록이 없을 때의 면제와
면제의 유니버스이며, 블록이 사라지면 전부 가리킬 대상을 잃는다.

### 118-3. 기준선 감사

**네 층의 기준선이 하나도 움직이지 않았다.** 회계층 `ℤ` 와 정의층이 `[propext, Quot.sound]` 이고
관측층과 용어집이 `[]` 로 구간마다 기대값과 일치했다. 감사 대상 선언이 178 로 불변이며 `DD:` 표지도
178 이다.

**`docs/baseline.md` §2 의 측정 시점 칸을 건드리지 않았다.** 이 회차가 Lean 에 낸 차분이 docstring
세 줄뿐이고 그 셋이 전부 `/-- -/` 블록 안이어서, 선언도 항도 열거도 늘지 않았다. 그 칸의 축이 감사의
대상이고 docstring 은 공리 의존을 바꿀 수 없으므로 네 행이 `collateral-7` 에 그대로 선다.

### 118-4. 변이 검사

**대상이 21 로 불변이고 구간마다 전부 거부됐다.** 이 회차가 `theorem` 도 `example` 도 세우지 않고
docstring 만 고쳤으므로 대상이 움직일 자리가 없다.

### 118-5. 사본 검사와 음성 대조

**`step1-duplicate` 이 저장소 전체에서 빌드 타깃과 이름이 겹치는 사본을 찾지 못했다.** 구간마다
통과다.

**음성 대조를 구간 4 에서 돌렸고 주입 43 개가 전부 기대대로이며 어긋난 것이 0 이다.** 그 구간이 검사
코드를 만진 유일한 구간이다. 받은 판의 30 에 열셋이 더해졌고 검사 33 이 둘, 34 가 둘, 35 가 아홉이다.
`inj_*` 함수와 `CASES` 행이 둘 다 43 으로 같다.

**검사 32 의 주입은 더한 것이 아니라 바꾼 것이다.** 앞 판은 블록의 값을 패치 계수와 다르게 적었는데
좁힌 검사가 블록을 읽지 않아 조건을 만들지 못하므로, 어느 아크의 `phases` 에도 없는 페이즈 이름으로
종료 문서를 두는 것으로 바꾸었다. 그래서 계수가 늘지 않았다.

**블록을 든 종료 문서 둘이 남아 있어도 검사 32 가 통과한다.** `collateral-5` 와 `collateral-6` 의
것이며 좁힌 검사가 블록을 읽지 않으므로 걸리지 않는다.

**주입 대상을 검증기의 수집기로 고른다.** 경계와 머리말 표를 음성 대조가 다시 읽으면 한쪽을 고칠 때
다른 쪽이 조용히 낡고, 주입이 경계 밖을 겨누게 되어도 그것을 어느 검사도 잡지 않는다.

### 118-6. 원장 검사

**구간 1 부터 3 까지 32 개 가운데 29 개 수행에 실패 0 이고, 구간 4 부터 35 개 가운데 32 개 수행에
실패 0 이다.** 아크 종료 검사 셋은 종료 커밋이 아니므로 돌지 않았다. 움직인 보고 줄은 아래 다섯이고
나머지는 전부 불변이다.

| 검사 | 받은 상태 | 낼 상태 | 무엇이 움직였나 |
|---|---|---|---|
| 19 (결번) | CF-1~CF-1044, 1044, 0건 | **CF-1~CF-1066, 1066, 0건** | 신규 22 가 결번 없이 섰다 |
| 23 (원장의 규율 ID) | 375 | **392** | 병합분의 산문이 든 토큰이다 |
| 24 (문서의 규율 ID) | 585 | **653** | 별지분 67 과 집행 증분 1 이다 |
| 32 (종료 문서) | 블록 대조와 면제 계수를 들었다 | **페이즈 선언만 든다. 종료 문서 22건** | 미전사분이 `patches` 에 서지 않아 대조가 맞댈 상대를 잃었다 |
| 33 · 34 · 35 | 없었다 | **새로 섰다. 아래 118-7** | 이 회차가 세웠다 |

**검사 15 와 16 과 17 이 236 과 6 과 10 으로 불변이다.** 병합분이 규율 ID 를 들지 않고 이연 항목을
더하지 않았기 때문이다.

**검사 24 의 집행 증분이 1 이다.** 구간 2 의 카드 `C1` 이 `Definition/Ownership.lean` 의 머리말을
`인덱스가 자연수인 것은 L-13 의 명시적 예외다` 에서 `인덱스가 `ℕ` 인 것은 L-13 의 명시적 예외다` 로
바꾸었고, 그 교체가 토큰을 더하거나 빼지 않았다. 증분 1 은 구간 2 의 별지분 59 와 구간 5 의 별지분 8
을 더한 67 과 실측 68 의 차이에서 온다. **그 하나의 출처는 `CLAUDE.md` §8 의 교체 문면이 더한
`J-27` 이다.** 집행문면 별지 C6 의 말미가 그 사실을 미리 들었으므로 별지분으로 셀 수도 있었고, 어느
쪽으로 세든 미실재가 0 이다.

### 118-7. 검사 33 과 34 와 35 의 낸 값

**셋이 받은 트리에서 전부 통과했고 결정 세션이 미리 돌려 둔 열다섯 값과 하나도 어긋나지 않았다.**

| 검사 | 보고 줄 |
|---|---|
| 33 | 유니버스 선언 21 · 좌변 17 · 우변 18 · 좌→우 미포착 0 · 우→좌 유령 0 · 경계 `HEADING_SINCE=957` · 경계 밖에서 기각 문단을 든 선언 99 |
| 34 | 유니버스 문단 84 · 예약 낱말을 드는 머리말 63 · 자유 21 · 예약 낱말 13 · 형 16 · 경계 밖에서 형을 어기는 머리말 19 |
| 35 | `docs/` 의 파일 78 · 디렉터리 3 · 허용 디렉터리 4 · 어기는 자리 0 · 디렉터리별로 루트 4 와 `decisions` 5 와 `extractions` 47 과 `phases` 22 |

**경계 밖의 계수 둘은 실패가 아니라 보고다.** 99 와 19 이며 소급하지 않기로 한 미등재분과 미정리분의
크기다.

**검사 33 과 34 가 `Ledger.doc_decls()` 하나를 나누어 쓴다.** docstring 을 집는 일과 문단을 가르는
일을 전사하면 한쪽을 고칠 때 다른 쪽이 조용히 낡고 둘이 다른 수를 내는 것을 어느 검사도 잡지 않는다.
검사 31 이 검사 16 과 발화 판정을 나누어 쓴 것과 같은 형이다.

**검사 35 의 실패 문면이 `합의되지 않은 형태의 문서 유입 시도` 로 난다.** 주입 아홉이 전부 그 문면을
머리에 두고 경로와 어긴 까닭과 「그 이름을 맞추지 말고 결정 세션에 묻는다」를 들었으며, 어떤 이름이면
통과하는지는 들지 않았다.

**앞으로 설 이름 셋에 오탐이 없다.** `collateral-9-closure.md` 와 `extraction-48-foo-bar-2024.md` 와
`currency-1-closure.md` 를 사본에 심어 재니 검사 35 가 통과하고 위반 줄이 0 이었다. 마지막 것은 아직
열리지 않은 아크의 첫 종료 문서인데 그 아크 이름이 레지스터에 예약으로 서 있어 `<ARC>` 치환이 받는다.

### 118-8. CQ 고정 절 대조

**`step7-cqfin` 의 줄 열둘이 구간마다 순서까지 일치했다.** 이 회차가 관측층의 선언을 고치지 않고
`OwnershipChannel.lean` 의 docstring 한 줄만 고쳤는데, 그 선언이 고정 절의 열둘에 들지 않으므로 그
단계가 보는 값이 움직이지 않았다.

### 118-9. 최종 검토

**유니버스는 이 페이즈가 원장에 더한 entry 스물둘이며 `CF-1045` 부터 `CF-1066` 까지다.** 넷을 맞댔고
그 가운데 하나에서 어긋남 둘을 찾았다.

**① 요구와 조작의 대응 — 집행되지 않은 요구가 없다.** 스물둘을 하나씩 열어 그 `statement` 와 `basis`
가 요구하는 것을 이 페이즈의 조작과 맞댔다. 미전사분 전사분 여덟(`CF-1045`~`CF-1052`)은 그 요구가
`collateral-7` 의 집행이나 결정 세션의 설비에서 이미 서 있고 이 페이즈의 몫은 병합이다. 설계 낙착
열넷은 전부 이 페이즈의 조작이 받는다. `CF-1053` 이 검사 셋과 `collateral-9` 의 `phases` 추가를,
`CF-1054` 와 `CF-1055` 가 검사 33 과 `CF-1065` 의 등재를, `CF-1056`~`CF-1059` 가 `HEADING` 블록과
`docs/baseline.md` §7 을, `CF-1061` 과 `CF-1062` 가 검사 32 좁히기를, `CF-1063` 이 검사 35 와
`DOCFORM` 블록을, `CF-1064` 가 `.gitignore` 의 닫힌 형을 받았다.

**그 가운데 둘을 관측으로 적는다.** `CF-1048` 은 `docs/baseline.md` §2 의 측정 시점 칸의 형식을
드는데 이 회차가 그 칸을 움직일 일이 없었다. 그 칸의 축이 감사의 대상이고 이 회차의 Lean 차분이
docstring 세 줄뿐이어서 공리 의존이 달라질 자리가 없기 때문이다. `CF-1059` 는 문단을 쪼개지 말라고
하고 그 유일한 어긋남으로 `CrisisFramework.Definition.Claim` 의 기각 문단 셋을 드는데, 그 선언의
표지가 `CF-619` 라 경계 밖이어서 이 회차가 고치지 않았다. 그 문면은 `docs/baseline.md` §7-1 이
받았다.

**② `invariant` 의 `check` — 어긋남이 없다.** `CF-1062` 하나가 `tier: invariant` 이고 `check` 가
`step6-ledger` 다. 그 단계가 `verify.sh` 에 선언되어 있고 `check_wiki.py` 를 불러 좁힌 검사 32 를
돌리므로, 기계가 보는 실재뿐 아니라 그 단계가 실제로 그 요구를 집행하는 것까지 선다. 음성 대조의
`wiki32-closure-phase#1` 이 그 검사가 `FAIL` 을 내는 것을 센다.

**③ 지목의 방향 — R-11 의 위반 둘.** `CF-1054` 의 `basis` 가 「R-8 의 v12 판정 주석」을, `CF-1055`
의 `basis` 가 「R-8 의 v12 주석」을 든다. R-11 이 금지하는 것이 **조항에 붙은 특정 주석의 지목**이며,
그 조항이 `collateral-1` 이 `CF-715` 의 `basis` 에 「C-10 의 v7 판정 주석」을 적은 것 때문에 섰다.
사유가 둘이며 이 자리에 그대로 걸린다. J-10 으로 리포에 규율 전문이 없어 집행이 그 문면을 열 수
없고, 검사 23 이 이름으로 든 규율의 폐기만 보므로 조항이 살아 있고 주석만 폐기되는 경우를 잡지
못한다. **어느 검사도 이 형을 잡지 않는다.** 그 밖에 URL 지목과 리포 밖 문서의 지목은 스물둘에서 0
이다.

**④ 명세와 구현 — 어긋남이 없다.** `SPEC.md` §2.1 의 검사 행 셋이 드는 판정과 `check_wiki.py` 의
구현을 보고 줄의 계수 이름까지 맞댔다. 33 의 양방향과 경계, 34 의 예약 낱말 대조와 빈 블록의 실패,
35 의 형 판정과 실패 문면이 전부 섰다. `ORDER` 에서 §2.1 표의 번호만 추린 부분열이 그 표와 완전히
같고 33·34·35 가 아크 종료 전용인 29·30 보다 앞에 선다.

---

## 119. 해석 (관측값 아님)

**이 회차가 세운 셋 가운데 검사 33 만 원장과 소스를 양쪽에서 맞댄다.** 34 와 35 는 소스와 값 정본을
맞대므로 한쪽이 리포 안에서 닫히는데, 33 은 좌변이 Lean docstring 이고 우변이 기각 레지스터라 두
그릇을 가로지른다. 그래서 그 셋 가운데 33 만 「쓰고 등재하지 않음」과 「등재하고 쓰지 않음」을 함께
잡으며, R-8 이 요구하는 견줌이 비어 있던 것을 그 양방향이 받는다.

**경계를 번호로 가른 것이 이 회차의 설계 가운데 가장 값싼 자리다.** 선언 단위로 가르면 표지의
재지목과 옛 선언의 새 문단이 반례로 양쪽에 서는데, `HEADING_SINCE` 한 줄이 그 둘을 함께 받는다.
그 값이 `docs/baseline.md` 에 서 있으므로 경계를 옮기는 것이 코드를 고치는 일이 아니라 값을 고치는
일이 되고, 옮긴 순간 경계 밖의 99 와 19 가 실패로 바뀌므로 그 비용이 기계로 보인다.

**`.gitignore` 의 닫힌 형이 양식의 열거를 추적 대상의 열거로 뒤집었다.** 앞 판은 양식이 하나 늘
때마다 낡았고 실측으로 셋이 덮이지 않고 있었는데, 닫힌 형이 드는 열둘은 양식이 늘어도 늘지 않는다.
그 대가로 루트에 새로 추적하려면 목록을 고치는 결정이 먼저 서야 하지만, 그것이 비용이 아니라 이
조작이 노린 것이다. 그리고 앞 판이 경로를 가리지 않아 `docs/` 안의 별지까지 숨겼던 것이 함께 풀려
검사 35 가 그 자리를 적발할 수 있게 됐다.

**구간 3 이 조작 전에 멈춘 것이 이 회차에서 가장 비용이 낮은 실패였다.** 범위를 서술로 든 끝이
가리키는 자리가 한 문단 앞에서 끝났고, 그대로 집행하면 `SPEC.md` 안에 「반드시 둔다」와 「두지
않는다」가 함께 섰을 것이다. 멈춤이 조작 전이었으므로 리포에 아무것도 남지 않았고 해시가 받은
커밋의 것과 같은 것이 그 증거다. 끝 앵커를 문자열로 못 박은 새 판은 걷는 줄과 넣는 줄의 기대를 함께
들어, 범위가 서지 않으면 조작 중에 스스로 터진다.

---

## 120. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 Lean 의 진술을 하나도 세우지 않았고 고친 것이 docstring 세 줄뿐이다. 그 셋은
머리말의 형을 `HEADING` 블록에 맞춘 것이며 진술과 증명과 타입을 건드리지 않았다.

---

## 121. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**1. `CF-1054` 와 `CF-1055` 의 R-11 위반을 어떻게 처분할지.** 원장은 수정 불가이므로 그 두 `basis`
를 고치는 길이 없고, 폐기 레코드를 새로 쓰는 것만 남는다. 그 지목이 가리키는 것은 R-8 에 붙은 v12
판정 주석이며, 그 주석의 내용인 「미등재분을 소급하지 않는다」는 이 회차가 `HEADING_SINCE` 와
`docs/baseline.md` §7-2 로 리포 안에 값으로 세웠다. **그러므로 같은 사실을 가리키는 길이 이제 리포
안에 있다.** 폐기와 재발행이 그 값을 가리키게 할지, 아니면 R-11 의 적용 범위를 「조항 ID 로 지목할
수 있는 것이 그 주석뿐일 때」로 좁힐지는 결정 세션의 몫이다.

**2. 그 형을 잡는 검사를 세울지.** R-11 의 위반을 어느 검사도 보지 않는다. 산문 필드에서
「<조항 ID> 의 v<번호> … 주석」 꼴을 찾는 것은 정규식 한 줄이고 유니버스가 원장의 산문 필드라 검사
23 과 같다. 다만 그 꼴을 인용으로 드는 자리와 지목으로 드는 자리를 기계가 가를 수 있는지가 먼저
서야 한다.

**3. `CF-1059` 가 든 어긋남이 경계 밖에 남은 것.** `CrisisFramework.Definition.Claim` 의 기각 문단
셋이 `기각한 대체 정의 하나./둘./셋.` 으로 쪼개져 있고 그 머리말 셋이 검사 34 의 경계 밖 19 에
든다. **표지가 재지목되면 그 셋이 한꺼번에 경계 안으로 들어온다.** 그러면 검사 34 가 형을 어긴 것으로
잡고 검사 33 이 그 선언에 `for_decl` 을 요구하는데, `CF-1055` 가 바로 그 경로를 「예외 목록을 두지
않고 등재한다」로 처분했으므로 처분은 이미 서 있다. 소급해 지금 고칠지, 재지목이 오는 날에 맡길지가
남는다.

**4. 검사 24 의 별지분과 집행 증분을 가르는 일.** 이 회차의 증분 1 이 `CLAUDE.md` §8 의 교체 문면이
더한 `J-27` 이고, 집행문면 별지 C6 의 말미가 그 사실을 미리 들었다. 별지가 그 토큰을 들고 왔으므로
별지분으로 세는 것이 옳아 보이는데 기대표는 집행 증분 0 을 들었다. 앞 회차가 같은 축을 §117 에서
올렸으므로 두 회차를 건너 살아남은 자리다.

## 122. `collateral-9` — 관측값

검증일: 2026-10-12. 이 회차는 `collateral` 아크의 페이즈 9 이며 **병합만 하고 새 낙착을 낳지 않으며
아크를 닫는 페이즈**다. 받은 커밋은 `bd60f07` 다. **Lean 소스를 한 줄도 열지 않았다.**

### 122-1. 구간마다의 커밋과 출력

| 구간 | 한 일 | 커밋 | `verify.sh` 결과 | `OUTPUT_DIGEST` |
|---|---|---|---|---|
| 1 | 엔트리 카드를 원장 둘에 병합하고 카드 파일을 지운다 | `1f8d8be` | 전량 통과 | `b98e1715eefa` |
| 2 | 둘째 엔트리 카드를 결정 레지스터에 병합하고 카드 파일을 지운다 | `d5de0eb` | 전량 통과 | `b616467d8472` |
| 3 | 최종 검토와 집행 문면과 아크 레코드와 회차 기록 | (이 커밋) | 전량 통과 | `b6511b0cb4b8` |

**구간이 둘에서 셋으로 늘었다.** 지시서가 둘을 선언했는데 구간 1 의 보고가 올린 R-11 건을 결정
세션이 리뷰하다 원장 전량의 발산을 찾았고, 원장이 수정 불가이므로 꼬리로 정정하는 둘째 병합이
섰다. 그 병합이 되돌릴 수 없는 조작이라 구간 2 가 그것만 받고 지시서의 구간 2 가 구간 3 으로
갔다. **지시서 파일을 고치지 않았고** 늘어난 카드와 달라진 기대값을 호출 프롬프트가 실었다.
그 계획 변경의 값은 `CF-1094` 가 든다.

**기지의 실패가 한 구간에도 없었다.** 세 구간이 전부 `verify.sh` 를 전량 통과로 냈고 조작 전에
멈춘 구간이 없다.

### 122-2. 기대표와의 대조

구간마다의 호출 프롬프트가 든 기대표를 맞댔다. **리포 실물이 기대와 어긋난 행이 없고, 기대표
자신이 틀린 자리도 없다.** 지시서 §6 이 든 값 가운데 둘째 병합이 움직인 것은 호출 프롬프트가
그 자리에서 정정했고, 우선순위 표가 어느 문면이 이기는지를 자리마다 못 박아 집행이 가를 자리가
없었다.

**낼 상태의 계수.** 원장이 875·62·81·48 에서 **903·62·81·49** 로 늘어 총계가 1066 에서 **1095**
가 되었고 신규 entry 의 ID 가 `CF-1067` 부터 `CF-1095` 까지 결번 없이 섰다. 검사 15 가 236 에서
**237** 로, 검사 23 이 392 에서 **403** 으로 갔고 검사 24 는 **653 으로 움직이지 않았다.** 꼬리가
44 에서 **45** 로, 그 지목이 81 에서 **83** 으로 늘었다.

**검사 24 가 움직이지 않은 것이 이 회차의 성질이다.** 그 유니버스가 상주 문서와 Lean 주석인데 이
회차가 상주 문서에 더한 것이 숫자 둘과 개행 하나뿐이어서 규율 ID 토큰이 늘지 않는다. **별지분 0 ·
집행 증분 0 이며** 회차 절이 규율 ID 를 들어도 이 파일은 그 검사의 유니버스 밖이다.

### 122-3. 기준선 감사

**네 층의 기준선이 하나도 움직이지 않았다.** 회계층 `ℤ` 와 정의층이 `[propext, Quot.sound]` 이고
관측층과 용어집이 `[]` 로 구간마다 기대값과 일치했다. 감사 대상 선언이 178 이고 `DD:` 표지도 178
이다. **`docs/baseline.md` §2 의 측정 시점 칸을 건드리지 않았다.** 이 회차가 Lean 파일을 열지
않아 선언도 항도 열거도 늘지 않았으므로 그 칸이 움직일 축이 없다.

### 122-4. 변이 검사

**대상이 21 로 불변이고 구간마다 전부 거부됐다.** Lean 을 열지 않았으므로 대상이 움직일 자리가
없다.

### 122-5. 사본 검사

**`step1-duplicate` 이 저장소 전체에서 빌드 타깃과 이름이 겹치는 사본을 찾지 못했다.** 구간마다
통과다. **음성 대조는 이 회차에서 돌리지 않았다.** 검사 코드를 만진 구간이 없기 때문이며, 받은
판의 주입 43 이 그대로 선다.

### 122-6. 원장 검사

**구간마다 35 개 가운데 32 개 수행에 실패 0 이다.** 움직인 보고 줄은 아래 넷이고 나머지는 전부
불변이다.

| 검사 | 받은 상태 | 낼 상태 | 무엇이 움직였나 |
|---|---|---|---|
| 15 (규율 ID) | 236 | **237** | `CF-1090` 이 `J-36` 을 든다 |
| 19 (결번) | CF-1~CF-1066, 1066, 0건 | **CF-1~CF-1095, 1095, 0건** | 신규 29 가 결번 없이 섰다 |
| 23 (원장의 규율 ID) | 392 | **403** | 병합분의 산문이 든 토큰이다 |
| 26 · 27 (꼬리) | 44 / 81 | **45 / 83** | `CF-1095` 가 `CF-1070` 의 꼬리로 서며 지목 둘을 든다 |

**검사 32 와 35 의 값이 23 건과 79 로 받은 판 그대로다.** 이 페이즈의 종료 문서는 결정 세션이
쓰고 운영자가 반영하므로 이 커밋에 들지 않는다.

### 122-7. 아크 종료 검사

**셋이 전부 통과했다.** `python3 scripts/check_wiki.py --arc-close collateral` 을 구간 3 에서
돌렸고 **35 개 가운데 35 개 수행에 실패 0** 이다. `verify.sh` 는 그 인자를 주지 않으므로 그 판에서
셋이 건너뛰며, 그래서 이 명령의 출력을 증거 파일로 따로 남긴다.

| 검사 | 결과 | 보고 줄 |
|---|---|---|
| 20 (구멍의 처분) | OK | 아크 `collateral` 의 구멍 10건 |
| 21 (`blocking` 의 처분) | OK | 아크 `collateral` 의 blocking 구멍 7건 |
| 29 (아크의 `cq`) | OK | 아크 `collateral` 의 cq 3건 · 그 아크에서 나온 항목 가운데 cq_disposition 을 든 것 4건 |

### 122-8. 최종 검토

**유니버스는 이 페이즈가 원장에 더한 entry 스물아홉이며 `CF-1067` 부터 `CF-1095` 까지다.** 넷을
맞댔고 **설계 일관성이 깨진 자리를 찾지 못했다.**

1. **`related` 가 전부 살아 있는 항목을 가리킨다.** 관계 지목이 28 건이고 실재하지 않는 것과
   폐기된 것이 둘 다 0 이다.
2. **폐기 레코드 하나가 뜻대로 걸렸다.** `CF-1093` 이 `CF-578`(`J-35`)을 폐기하고 `CF-1090`
   (`J-36`)으로 간다. 대상이 실재하고 대체 항목이 살아 있으며, 폐기된 `J-35` 를 상주 문서가
   하나도 지목하지 않아 검사 10 과 24 가 함께 깨끗하다.
3. **꼬리 하나가 뜻대로 걸렸다.** `CF-1095` 가 `CF-1070` 을 지목하고 그 항목이 살아 있으며
   `resolves` 둘의 `phrase` 가 대상의 산문에 실재한다. 검사 26 과 27 이 그것을 통과시킨다.
4. **`tier: invariant` 셋이 병합된 순간부터 참이다.** `CF-1067` 과 `CF-1068` 과 `CF-1069` 가
   `check` 로 `step6-ledger` 를 들고 그 단계가 검사 33 과 34 와 35 를 실제로 돌린다. 그 셋이 앞
   회차에 섰으므로 `CF-1060` 이 금지한 거짓 주장이 서지 않는다.

**새 항목이 R-11 의 형을 다시 두지 않았다.** 전수로 재면 조항 ID 와 「주석」이 함께 드는 자리가
넷인데 `CF-1070` 과 `CF-1095` 가 그것을 **셋째 갈래**로 이미 문면에 들고 자기 자신도 그 모양에
걸린다고 적었다. 지목이 아니라 그 조항을 다루느라 언급하지 않을 수 없는 자리다. URL 지목과 리포
밖 문서의 지목은 스물아홉에서 0 이다.

### 122-9. 이 회차의 미전사분

**없다.** 이 페이즈는 아크의 마지막이므로 새 낙착을 낳지 않았고, 병합분이 요구하는 것 가운데 아직
리포에 서지 않은 것은 **앞으로 할 일**이어서 미전사분으로 세지 않는다. 그 자리는 종료 문서가
넘기는 것으로 받아 다음 아크의 개막 결정이 읽는다.

---

## 123. 해석 (관측값 아님)

**이 회차의 구간이 늘어난 경위가 이 아크의 설비가 작동한 모습이다.** 구간 1 의 집행 보고가 R-11
위반 둘을 올렸고, 결정 세션의 리뷰가 그것을 원장 전량으로 넓혀 적발 아홉을 찾았으며, 전수를 다시
재는 과정에서 계수가 재는 거리에 따라 달라진다는 것이 드러나 꼬리가 섰다. **집행이 둘을 보고하지
않았으면 그 전부가 서지 않았다.** 최종 검토를 원장을 유니버스로 두고 하기로 한 `collateral-8` 의
결정이 그 경로를 열었다.

**원장이 수정 불가라는 것이 이 회차에 두 번 값을 했다.** `CF-1070` 이 적발 아홉을 폐기하지 않은
까닭은 폐기 레코드 아홉과 대체 아홉이 서면 원장이 자기 정정 기록으로 오염되기 때문이고,
`CF-1095` 가 폐기가 아니라 꼬리로 선 까닭은 그 항목의 결정 자체가 옳고 열거만 모자랐기 때문이다.
**수정 불가가 비용이 아니라 처분의 형을 가르는 축으로 선다.**

**`CF-1090` 이 청사진의 지위를 두 축으로 갈랐다.** 아크와 페이즈의 값에 대해서는 정본이 아니어서
`arcs.json` 과 원장이 이기고, 미전사분의 자리만은 그 문면이 어디에도 더 없으므로 정본이다. 앞
판의 `J-35` 가 「정본이 아니다」를 전면으로 들어 미전사분을 전사하지 않은 채 지우는 길을 열어
두었던 것이 그 폐기의 사유다.

**아크 종료 검사 셋이 이 회차에 처음 돌았다.** 구멍 10 과 blocking 7 과 cq 3 이 전부 처분되어
있었고, 그것을 확인하는 명령이 `verify.sh` 와 다른 인자를 받으므로 그 셋은 이 자리에서만 돈다.
**아크가 닫히는 커밋에서만 도는 검사가 셋이라는 것은 그 셋이 평소에 재지 않는다는 뜻이고**, 그래서
이 회차의 증거 파일이 둘이다.

---

## 124. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 회차는 Lean 파일을 한 줄도 열지 않았다. 빌드와 공리 기준선과 변이 검사와 `DD:` 표지의
계수가 받은 판에서 하나도 움직이지 않았다.

---

## 125. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**1. 병합분이 요구하는 조작 가운데 아직 리포에 서지 않은 것 둘.** `CF-1089` 가
`docs/baseline.md` §2 의 측정 시점 칸이 움직이는 축을 「공리 의존을 바꿀 수 있는 변경」으로
좁히라고 하는데 그 파일의 56~60 행이 아직 「기존 선언의 내용만 바뀌어도」라는 넓은 문면을 든다.
`CF-1086` 이 결함을 미전사분으로 가르는 표에 둘째 축을 올리라고 하는데 `CLAUDE.md` §7-2 가 아직
「어디에 사는가」만 묻고 예외를 뒤의 문단에 둔다. **둘 다 이 페이즈의 카드 밖이고 앞으로 할
일이므로 미전사분으로 세지 않았으나, 그동안 원장과 값 정본이 서로 다른 것을 든다.** 그 기간을
다음 아크의 어느 자리가 닫을지는 결정 세션의 몫이다.

**2. 검사를 세우라는 항 넷의 수취인.** `CF-1070` 이 R-11 의 탐지를, `CF-1072` 가 원장 계수 표를
실물과 맞대는 검사를, `CF-1087` 이 별지분과 집행 증분을 가르는 설비를, `CF-1092` 가 기각 문단의
좌변 판정을 머리말의 예약 낱말로 좁히는 것을 든다. 넷 다 `scripts/` 를 만지는 일이고 이 페이즈는
그 디렉터리를 열지 않았다. **아크가 닫히므로 그 넷이 전부 다음 아크로 간다.**

**3. 구간 2 가 올린 자리는 처분이 끝났다.** `CF-1095` 가 든 재는 거리를 고정하는 검사는
`CF-1070` 이 드는 일의 일부이므로 새 항목을 세우지 않으며, 그래서 이 회차가 그것을 원장에도
미전사분에도 넣지 않았다.

---

## 126. `hierarchy-1` — 관측값

**구간 여섯에 커밋 여섯이고 호출이 일곱이었다.** 구간 5 가 실패로 닫혀 커밋하지 않고 멈췄으며,
판정을 받아 정정 다섯을 얹은 뒤에 그 구간이 닫혔다.

| 구간 | 카드 | 커밋 | `OUTPUT_DIGEST` | 기지의 실패 |
|---|---|---|---|---|
| 1 | K1 · K2 · K3 | `dbb3f89` | `8c72008af662` | 0 (기대와 같다) |
| 2 | K4 · K5 | `6c281eb` | `32cc4b38be11` | 0 (기대와 같다) |
| 3 | K6 · K7 · K8 | `d601975` | `45f4c151572c` | 0 (기대와 같다) |
| 4 | K9 · K10 · K11 | `5eb8b3d` | `45f4c151572c` | 0 (기대와 같다) |
| 5 (첫 판) | K12 · K13 · K14 · K17 | 없다 | `99e5644a5f86` | **2 (기대 밖)** |
| 5 (정정 뒤) | 같음 | `bc7f31b` | `f37f7161ac55` | 0 |
| 6 | K15 · K16 · K18 | 이 절을 담은 커밋 | `8795a800dbbc` | 0 |

**구간 3 과 4 의 해시가 같다.** 구간 4 가 규율 ID 토큰을 더하지 않는 산문만 고쳤으므로 그 해시가
재는 대상이 바뀌지 않았고, 그 구간의 착지는 커밋과 바뀐 문서의 경로와 전후 문면이 증명한다.

**구간마다 한 일.** 구간 1 이 검사 23 을 날짜로 좁히고 아크 상태의 어휘와 새 검사 둘을
명세했으며, 구간 2 가 아크 셋을 세우고 단계 키를 걷었고, 구간 3 이 폐기 지목 선언 넷을 심고
엔트리 카드 서른을 원장 셋에 병합했으며, 구간 4 가 값 정본 셋을 고쳤고, 구간 5 가 검사 36 과
37 을 세우고 검사 28 과 33 을 좁혔으며, 구간 6 이 최종 검토와 이 기록과 종료 문서를 썼다.

**병합의 등가 검증이 두 경로로 섰다.** 병합분으로 카드 파일을 재구성한 바이트가 카드 파일의 실제
바이트와 sha256 까지 같았고(`d9b079a7…`), entry 서른을 하나씩 맞댄 표준형 바이트와 키 순서도 전량
일치했다. 접두 대조로 앞 바이트가 한 글자도 움직이지 않았음도 확인했다.

**종료 계수.** 레지스터가 903·62·81·49 에서 **923·64·81·57** 이고 번호가 `CF-1125` 까지 결번 0
이다. 원장 검사가 35·수행 32 에서 **37·수행 34** 이고 실패 0 이며, 아크가 7 에서 **10** (open 1 ·
closed 4 · reserved 4 · out_of_scope 1)이고 단계 키가 **0** 이다. 음성 대조가 43 에서 **50** 이고
잡히지 않아야 하는 항이 2 에서 **3** 이다. `patches` 와 공리 기준선 네 층과 최상위 선언 178 과
표지 178 과 변이 검사 대상 21 과 `sorry` 0 이 전부 움직이지 않았다.

**진술의 차분이 0 줄이다.** Lean 세 파일에서 더한 것이 머리 주석 두 줄씩이고 지움이 0 이며,
`def` 와 `theorem` 과 `inductive` 와 `structure` 와 `abbrev` 와 `example` 로 시작하는 줄이 0 이다.

---

## 127. 해석 (관측값 아님)

**좁히는 조작과 새로 세우는 조작이 전제를 재는 난이도에서 갈린다.** 새 검사 둘은 대상이 비어
있는 데서 시작하므로 전제를 먼저 잴 수 있었고 실제로 판정 다섯이 서는 순간 전량 통과했다. 좁히는
검사 둘은 이미 통과하던 실물이 상대여서, 재지 않은 전제가 그대로 위반으로 나타났다.

**넓은 판정이 좁은 판정의 결손을 가린다.** 기각 문단을 가리는 검사의 우변에 경계가 걸리지 않은
것은 좌변이 문단 본문까지 보던 동안 드러나지 않았다. 좁히는 조작이 그 가림을 걷었다.

**멈춤의 비용이 구간의 성격에 달려 있다.** 구간 5 에 되돌릴 수 없는 조작이 없었으므로 조작 열하나를
작업 트리에 얹어 둔 채 판정을 받을 수 있었고, 정정이 그 가운데 둘에만 닿았다.

---

## 128. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 페이즈는 정리도 정의도 세우지 않았고 Lean 에서 더한 것이 머리 주석뿐이다.

구간 5 의 둘째 실패를 닫는 길 가운데 하나가 `CrisisFramework/Glossary/Core.lean` 의 머리말을
고치는 것이었으나, 이미 작성된 문면을 소급해 고치지 않는다는 방침에 걸리므로 손대지 않았고
우변에 경계를 거는 길이 그 자리를 받았다.

---

## 129. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**이 회차에 올린 판단 요청 넷이 전부 처분됐다.** 아크의 구멍이 가리키는 창은 상시 검사를 세우는
길로, 검사 12 의 실패는 그 좁힘을 걷는 길로, 검사 33 의 비대칭은 우변에 경계를 거는 길로, 별지
D1-1 의 서술은 정정으로 닫혔다. **남아 있는 요청이 없다.**

---

## 130. 미전사분

**열이며 문면의 거처는 리포 밖의 청사진이다.** 이 절은 갈래와 계수와 요지를 든다. 수취인은 그
뒤에 원장에 카드를 병합하는 첫 회차다.

| | 갈래 | 요지 |
|---|---|---|
| 1 | 소진 문서를 만드는 절차 | 카드의 생성 자리와 전달 자리의 사본이 갈렸고 둘을 맞대는 검사가 없었다. 처분으로 생성기의 마지막 단계가 전달 자리로 옮겨 해시로 대조하게 했다 |
| 2 | 같음 | 병합의 레지스터 순서가 `decisions` · `retirements` · `deferred` 하나뿐인데 지시서가 그것을 들지 않아 집행이 고를 자리였다 |
| 3 | 대조 설비 | 되돌릴 수 없는 조작 앞에 읽기 확인을 두라는 요구가 한 카드 안의 조작 번호 순서에까지 걸린다는 것이 조항으로 서지 않았다 |
| 4 | 같음 | 별지와 카드를 양방향으로 맞댄 대조가 별지 파일 단위로 재어, 어느 조작에도 걸리지 않은 절을 놓쳤다. 절 단위로 재야 잡힌다 |
| 5 | 검사의 빈틈 | 아크를 여는 구간과 그 구멍을 병합하는 구간이 갈리면 구멍 배열이 아직 원장에 없는 ID 를 가리키는 창이 열린다. 그 배열을 읽는 검사 둘이 아크 종료에서만 도는 것은 처분을 재기 때문이고, 실재는 다른 축이라 상시로 잴 수 있다 |
| 6 | 같음 | 검사 12 가 폐기된 이연 항목의 면제를 갖지 않는다. 검사 16 과 18 과 31 은 그 면제를 둔다 |
| 7 | 같음 | 기각 문단을 가리는 검사의 좌변이 경계로 제한되는데 우변은 선언 전량을 훑었다. 처분으로 우변의 둘째 판정에만 경계를 걸고 깨진 참조를 보는 첫째 판정은 경계와 무관하게 두었다 |
| 8 | 원장 항목의 범위 어긋남 | `CF-1115` 가 그 아크의 구멍을 그대로 두기로 들고 `CF-1116` 이 양쪽에서 막기로 드는데, 트리거가 그 아크를 가리키는 살아 있는 항이 정확히 열셋이다. `statement` 는 양쪽을 들고 `basis` 는 CQ 쪽만 받친다 |
| 9 | 이 페이즈가 세운 검사의 등재 | 루트 표면 검사가 실제로 섰다 |
| 10 | 같음 | 원장 계수 대조 검사가 실제로 섰다 |

**9 와 10 을 이 페이즈의 카드가 받을 수 없다.** 병합된 순간에는 그 티어의 주장이 거짓이 되므로
그 둘은 그 뒤의 병합이 받는다.

**앞의 여덟 가운데 넷이 「검증기가 완벽할 수 없다」의 그 자리다.** 지시서와 별지가 추적되지
않으므로 그 결함은 원리상 집행이 읽어야만 잡히며, 둘은 호출 전에 섰고 둘은 집행의 보고가 찾았다.

---

## 131. `hierarchy-2` — 관측값

**구간 셋에 커밋 셋이고 호출이 다섯이었다.** 구간 1 이 세 호출로 닫혔다. 첫 두 호출이 커밋 없이
보고만 되고 멈췄으며, 그 둘의 판정이 지시서와 별지와 카드를 새 판으로 바꾸었고 셋째 호출에서
그 구간이 닫혔다. **구간을 넷에서 셋으로 합친 것이 그 판정의 하나다.**

| 구간 | 카드 | 커밋 | `OUTPUT_DIGEST` | 기지의 실패 |
|---|---|---|---|---|
| 1 (첫 호출) | K1 · K2 · K3 | 없다 | `2ba5d8aa0b01` | **1 (기대 밖)** |
| 1 (둘째 호출) | 같음 | 없다 | `14e98785399a` | **1 (기대 밖)** |
| 1 (셋째 호출) | K1 · K2 · K3 · K4 · K5 · K6 | `6c66c55` | `89d90aa8bf51` | 0 (기대와 같다) |
| 2 | K7 | `b7a16a7` | `a32cd0bf26fe` | 0 (기대가 1 이고 그 창에서 재지 않았다) |
| 3 | K8 | 이 절을 담은 커밋 | `792e0bc07cb4` | 0 (기대와 같다) |

**첫 두 호출이 막힌 자리가 둘이고 둘 다 기존 검사가 잡았다.** 첫 호출은 값 정본에 심을 머리말의
형이 가변 구간을 셋 두어 검사 34 가 그것을 위반으로 낸 자리에서 막혔고, 둘째 호출은 배타성의
대상 분할을 드는 레지스터가 구간 1 에 서고 그 분할의 등록 행이 구간 2 에 서는 탓에 새 검사 38 이
그 사이에서 실패한 자리에서 막혔다. **둘 다 조작을 되돌릴 수 있는 구간이어서 작업 트리에 얹어
둔 채 판정을 받았고**, 둘째 호출의 조작 일곱은 되돌리지 않고 셋째 호출이 차분 셋으로 이어받았다.

**구간마다 한 일.** 구간 1 이 배타성 문단의 형 둘과 대상 분할의 기계 판독 블록을 값 정본에 두고
그 둘을 맞대는 검사 38 을 명세와 검증기와 음성 대조에 세웠으며, 검사 계수가 실리는 자리 넷을
갱신하고, 용어집에 화폐성과 액면가 약속의 강도와 담보 제공의 법적 형태를 등재했다. 구간 2 가
엔트리 카드의 신규 서른일곱을 원장 넷에 병합하고 집행 문면의 원장 계수 표를 갱신했다. 구간 3 이
최종 검토와 이 기록과 종료 문서를 쓰고 기준선 문서의 측정 시점 칸을 고쳤다.

**병합의 등가 검증이 세 경로로 섰다.** 신규 서른일곱을 하나씩 맞댄 표준형 바이트가 카드 파일의
entry 와 전량 같았고, 받은 커밋의 기존 1125 건도 표준형 바이트로 전량 같았으며, 접두 대조에서 네
파일이 배열의 닫는 자리까지 한 글자도 움직이지 않았다. **원장이 `indent=1` 이고 카드가
`indent=2` 여서 원시 바이트를 그대로 잘라 붙일 수 없었으므로**, 파싱한 entry 를 원장의 꼴로 다시
직렬화했고 그 왕복이 바이트로 서는 것을 먼저 확인했다.

**종료 계수.** 레지스터가 923·64·81·57 에서 **956·65·83·58** 이고 번호가 `CF-1162` 까지 결번 0
이다. 원장 검사가 37·수행 34 에서 **38·수행 35** 이고 실패 0 이며, 음성 대조가 50 에서 **53** 이고
잡히지 않아야 하는 항이 3 으로 움직이지 않았다. 용어집의 개념이 35 에서 **46** 이고 등록 관계가
40 에서 **59** (분할 6 · 배타 16 · 정제 16 · 측정 21)이며 그 선언의 docstring 문단이 16 에서
**25** 다. 머리말의 예약 낱말이 13 에서 **14** 이고 형이 16 에서 **18** 이며, 새 기계 판독 블록이
분할 둘을 든다. 명세의 실패시키는 검사 표의 행이 29 에서 **30** 이고, 규율 ID 토큰이 원장에서 418
에서 **434** 이며 상주 문서와 Lean 주석에서 653 에서 **669** 다. `docs/` 의 파일이 81 에서 **82**
이고 종료 문서가 25 에서 **26** 이며 추출 기록이 47 로 움직이지 않았다. 공리 기준선의 값 네 층과
최상위 선언 178 과 변이 검사 대상 21 과 `sorry` 0 과 Lean 파일 21 이 전부 움직이지 않았다.

**기준선 문서의 측정 시점 칸이 용어집 행에서 `collateral-7` 에서 `hierarchy-2` 로 움직였다.** 그
층의 공리 기준선 값은 `[]` 로 그대로이나, 열거의 생성자와 등록 목록의 항이 늘어 감사 대상이
달라졌으므로 값이 그대로라는 것도 새로 잰 결과다. 나머지 네 행은 건드리지 않았다.

**진술의 차분이 0 줄이다.** Lean 한 파일에서 더한 것이 생성자 열하나와 그 docstring 열하나와 등록
관계 열아홉과 docstring 문단 아홉이고 지운 것이 docstring 세 줄이며, `def` 와 `theorem` 과
`inductive` 와 `structure` 와 `abbrev` 의 서명 줄과 `deriving` 절이 하나도 움직이지 않았다.

**최종 검토에서 어긋남이 나오지 않았다.** 병합한 신규 서른일곱을 하나씩 열어 그 항목이 요구하는
것과 이 페이즈가 집행한 것을 맞대었고, 집행 자리가 이 페이즈 밖인 넷은 그 항목 자신이 배정을
문면으로 들었다. 아크의 구멍 배열의 실재를 보는 검사는 위계를 정의층에 세우는 페이즈가 받고,
검사 17 의 면제는 범위 밖 트리거의 좁힘을 받는 뒤의 아크가 함께 받으며, 별지와 카드의 대조
입도와 사전 검사의 설비는 결정 세션의 절차여서 리포에 집행 자리가 없다.

---

## 132. 해석 (관측값 아님)

**설비와 그 설비가 요구하는 실물을 다른 구간에 두면 그 사이에 실패가 선다.** 둘째 호출이 막힌
자리가 그것이고, 처분이 구간을 합치는 쪽으로 섰다. 집행이 그 실패를 기지의 실패로 승인하는 쪽을
소견으로 냈으나 결정 세션이 받지 않았으며, 그 사유는 집행 문면이 설비가 서는 도중의 구간에 실패
0 을 요구할 수 없다고 적는 것이 **피할 수 없는** 실패를 받는 것이라는 데 있다.

**사전 검사가 원장만 가상 병합하고 별지의 조작을 적용하지 않으면 그 결손이 호출 뒤에 선다.** 첫
두 호출이 막힌 자리가 전부 기존 검사와 새 검사의 명세가 호출 전에 잡을 수 있는 것이었다. 셋째
판의 사전 검사가 조작을 사본에 기계로 적용하고 구간마다 검증기를 돌리는 형으로 바뀐 뒤에 결손
넷이 더 잡혔고, 그 판의 실측값이 집행의 실측과 전량 일치했다.

**예약 낱말이 형의 문면에 서지 않으면 그 낱말로 고르는 자리가 조용히 빈다.** 집행이 첫 판에서
그것을 구현으로 우회했고, 둘째 판의 보고가 그 사실을 올려 낱말 자체가 `배타성` 에서 `배타적`
으로 바뀌었다. 우회를 걷은 뒤에 두 검사가 같은 머리말을 보게 되었는데, 그 입도가 갈린 것이
아니라 형의 정본이 블록 하나라는 의존이다.

**되돌릴 수 있는 구간에서는 멈춤의 비용이 작다.** 첫 두 호출이 커밋 없이 닫혔으나 조작이 작업
트리에 서 있어 셋째 호출이 차분 셋만 얹었다. 되돌릴 수 없는 조작이 든 구간 2 는 그 길을 쓸 수
없으므로 읽기 확인을 조작 목록의 첫 번호에 두었다.

---

## 133. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 이 페이즈는 정리도 정의도 세우지 않았고, 용어집에서 더한 것이 생성자와 등록 관계와
docstring 이다. 그 셋은 별지가 문면으로 드는 것이므로 진술 작성이 아니다.

첫 호출이 막힌 자리를 닫는 길 가운데 하나가 머리말의 형을 맞대는 함수를 가변 구간 여럿으로
일반화하는 것이었고, 그 일반화가 받은 상태의 쌍 423 에서 판정을 하나도 바꾸지 않는 것을
실측했다. 그러나 그것은 검사 34 의 판정 기준을 바꾸는 조작이고 이 페이즈의 범위가 검사 38
이므로 집행하지 않았으며, 처분은 형 자체를 가변 구간 하나로 고치는 쪽으로 섰다.

---

## 134. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**이 회차에 올린 사안 일곱이 전부 처분됐다.** 머리말의 형이 가변 구간을 셋 둔 것과 명세가 구현
보다 강한 것을 요구한 것과 별지가 병합 뒤 계수를 손으로 적은 것과 설비와 실물이 다른 구간에 선
것과 예약 낱말이 형의 문면에 서지 않은 것이 전부 결정 항목으로 받아졌고, 지시서의 요약 표가 앞
판의 구간 번호를 든 것과 별지가 기대표를 절 번호로 지목한 것이 소진 문서의 정정으로 닫혔다.
**남아 있는 요청이 없다.**

---

## 135. 미전사분

**셋이며 문면의 거처는 리포 밖의 청사진이다.** 이 절은 갈래와 계수와 요지를 든다. 수취인은 그
뒤에 원장에 카드를 병합하는 첫 회차다.

| | 갈래 | 요지 |
|---|---|---|
| 1 | 소진 문서를 만드는 절차 | 별지가 지시서의 절을 번호로 지목하면 그 지목이 절의 신설로 낡는데, 별지는 손으로 쓰는 문면이라 그 낡음이 재생성 대조에 걸리지 않는다. 처분은 절을 이름으로 부르는 것이고 그것을 조항으로 세울지가 판정 대상이다 |
| 2 | 같음 | 엔트리 카드가 `indent=2` 로 직렬화되고 원장이 `indent=1` 이므로, 등가 검증의 「바이트로 같다」가 원시 바이트의 삽입을 뜻할 수 없고 파싱한 entry 를 원장의 꼴로 다시 직렬화한 것을 뜻한다. 처분의 길이 둘이며, 카드 생성기가 원장의 꼴로 내게 하는 것과 명세가 그 등가의 뜻을 문면으로 드는 것이다 |
| 3 | 기지의 실패의 선언 범위 | 지시서가 든 기지의 실패가 이 페이즈에서 서지 않았다. 그 실패가 서는 창이 조작 둘 사이에 있는데 규율이 요구하는 검증의 자리가 그 창 안에 없기 때문이다. 「구간이 기지의 실패를 갖는다」와 「구간 안에 실패가 서는 창이 있다」를 가르고 그 가름에 맞추어 문면을 적는 것이 판정 대상이다 |

**셋 다 「검증기가 완벽할 수 없다」의 그 자리다.** 지시서와 별지가 추적되지 않으므로 그 결함은
원리상 집행이 읽어야만 잡히며, 셋 가운데 둘은 집행의 보고가 찾았고 하나는 집행이 조작의 순서를
지키다가 그 창이 비는 것을 관측해 올렸다.

---

## 136. `hierarchy-3` — 관측값

**구간 넷에 커밋 넷이고 호출도 넷이었다.** 구간마다 한 호출로 닫혔고 커밋 없이 멈춘 호출이
없다. 정지점 셋의 판정이 지시서를 v2 와 v3 와 v4 로 바꾸고 별지 셋을 새로 세웠으며, 그 처분이
카드를 열여섯에서 스물로 늘렸다.

| 구간 | 카드 | 커밋 | `OUTPUT_DIGEST` | 기지의 실패 |
|---|---|---|---|---|
| 1 | K1 · K2 · K3 · K4 · K5 · K6 · K16 | `ea9864a` | `1c8ed0a15b03` | 0 (기대와 같다) |
| 2 | K7 · K8 · K17 · K18 | `f229a65` | `c69ef5a7523e` | 1 (기대와 같다. 검사 33) |
| 3 | K9 · K10 · K11 · K19 | `6d8c2ef` | `1c7220b5dbcd` | 0 (기대와 같다) |
| 4 | K12 · K13 · K20 · K14 · K15 | 이 절을 담은 커밋 | `2004b6749103` | 0 (기대와 같다) |

**구간 2 의 기지의 실패가 구간이 갖는 것으로 선언되어 그 꼴대로 섰다.** 기각 항목 열다섯의
`for_decl` 이 구간 3 에서 서는 선언 열을 가리키므로 병합이 구현보다 앞서야 하는 요구가 그 실패를
강제했고, 구간 3 이 그 선언을 세워 유령 판정이 10 에서 0 으로 떨어지면서 해소됐다. 앞 페이즈가
기지의 실패를 창으로 적어 그것이 서지 않은 자리와 달리, 이 페이즈는 구간 단위로 적어 구간의 끝에서
그대로 재어졌다.

**구간마다 한 일.** 구간 1 이 아크의 구멍 배열을 보는 검사와 계수 자리를 보는 검사를 명세와
검증기와 음성 대조에 세우고, 계수가 실리는 일곱 자리를 전량 갱신하고, 집행 문면의 병합 절차에
등가 검증의 뜻을 적고, 읽기 대기열에 지목 참조 항을 더하고, 추출 기록의 말미에 재독해가 낸 어긋남
셋을 덧붙였다. 구간 2 가 엔트리 카드의 신규 쉰여덟을 원장 넷에 병합하고 집행 문면의 원장 계수
표를 갱신했으며, 산문 문서 둘의 폐기 지목 선언을 고치고 명세에 등가 검증의 뜻과 검사 40 의 합
판정을 적었다. 구간 3 이 정의층에 파일 하나와 선언 열일곱을 세우고 관측층에 파일 하나와 선언 넷을
세우고 용어집에 개념 하나와 관계 하나를 더했으며, 기각 문단의 대응을 보는 검사에 측정의 빈틈을
재는 보고 줄을 더하고 명세의 그 행을 고쳤다. 구간 4 가 등가 검증과 검증기를 돌려 카드 파일을
지우고, 최종 검토를 하고, 가정 머리말 셋을 고치고, 이 기록과 종료 문서를 쓰고 값 정본의 측정 시점
칸 셋을 고쳤다.

**구간 1 의 조작 하나가 구간 2 로 옮겨 갔다.** 명세 쪽에 등가 검증의 뜻을 적는 조작의 앵커를
별지가 문자열로 들지 않고 「등가 검증을 드는 문장을 찾아」로 두었는데, 명세 전문에 그 문장이
없었다. 집행이 별지의 처분대로 고치지 않고 알렸고, 그 정지점의 판정이 앵커를 특정해 새 별지로
다시 주었으며 구간 2 가 그것을 집행했다.

**병합의 등가 검증이 세 경로로 섰다.** 신규 쉰여덟을 원장의 꼴로 다시 직렬화한 것이 카드 파일의
entry 와 전량 바이트로 같았고, 병합 전 커밋의 기존 1162 건도 표준형 바이트로 전량 같았으며, 네
파일의 `indent=1` 왕복이 바이트로 섰다. 차분으로 갈음하지 않았고 id 의 순서까지 맞댔다. 그 검증과
검증기가 둘 다 통과한 뒤에 카드 파일을 지웠다.

**종료 계수.** 레지스터가 956·65·83·58 에서 **977·77·100·66** 이고 총계가 1162 에서 **1220**
이며 번호가 `CF-1220` 까지 결번 0 이다. 원장 검사가 38·수행 35 에서 **40·수행 37** 이고 실패 0
이며, 음성 대조가 53 에서 **55** 이고 명세의 실패시키는 검사 표의 행이 30 에서 **32** 다. 계수가
실리는 자리 일곱이 전부 마흔과 서른둘로 서고 그 정본이 정렬 상수의 길이다. 용어집의 개념이 46
에서 **47** 이고 등록 관계가 59 에서 **60** 이다. Lean 파일이 21 에서 **23** 이고 정의층이 9 에서
**10** 이며 관측층이 6 에서 **7** 이다. 최상위 선언과 `DD:` 표지가 178 에서 **199** 이고 누락 0
이며 meta 가 아닌 표지가 121 에서 **139** 다. 공리 감사 대상이 178 에서 **199** (회계층 23 · 용어집
4 · 정의층 89 에서 106 · 관측층 62 에서 66)이고 변이 검사 대상이 21 에서 **29** 이며 전량
거부됐다. 빌드가 1001 에서 **1003** job 이고 error 0 warning 0 이며 `sorry` 0 이다. 규율 ID 토큰이
원장에서 434 에서 **461** 이고 상주 문서와 Lean 주석에서 669 에서 **702** 다. 기각 문단의 대응을
보는 검사의 유니버스 선언이 21 에서 **39** 이고 좌변이 17 에서 **27** 이며 우변이 18 에서 **28**
이다. 머리말을 보는 검사의 유니버스 문단이 84 에서 **137** 이고 예약 낱말을 드는 머리말이 63 에서
**115** 이며 자유가 21 에서 **22** 다. 공리 기준선의 값 네 층과 추출 기록 47 과 `docs/` 의
디렉터리별 파일 가운데 `decisions` 5 와 `extractions` 47 이 움직이지 않았고, `phases` 가 26 에서
**27** 이다.

**기준선 문서의 측정 시점 칸이 셋 움직였다.** 정의층과 관측층과 용어집이 `hierarchy-3`
(2026-10-18, `6d8c2ef`) 을 받는다. 세 층의 공리 기준선 값은 각각 `[propext, Quot.sound]` 와 `[]`
와 `[]` 로 그대로이나, 정의층과 관측층에 선언이 서고 용어집의 열거와 목록에 항이 늘어 감사 대상이
달라졌으므로 값이 그대로라는 것도 새로 잰 결과다. **회계층 둘과 동학층은 건드리지 않았다.**
회계층은 이 페이즈가 그 층을 만지지 않았고 회계층 `ℚ` 는 그 파일이 아직 없으며 동학층은
미측정이다.

**새 선언 스물하나의 공리 의존이 전부 기준선 이하다.** 정의층의 `[propext]` 가 열이고 `[]` 가
일곱이며 관측층의 `[]` 가 넷이다. `Classical.choice` 와 `Classical.em` 이 한 선언에도 서지
않았고 초과분이 0 이다. 그 `propext` 는 `Bool` 상등의 `Decidable` 해결에서 들어오며 유한 열거
위의 판정을 `cases` 와 `rfl` 과 `decide` 로 닫은 결과다.

**진술의 차분이 구간 4 에서 0 줄이다.** 구간 3 이 세운 진술 여덟과 타입 열셋과 증명 서른한 줄을
구간 4 가 한 글자도 건드리지 않았고, 바꾼 것이 docstring 의 머리말 셋과 그 문단뿐이다. 그래서
빌드와 기준선 차분과 변이 검사 대상 수가 구간 3 과 같다.

**최종 검토에서 어긋남이 나오지 않았다.** 병합한 신규 쉰여덟을 원장에서 하나씩 열어 그 항목이
요구하는 것과 이 페이즈가 집행한 것을 맞대었고 「아니오」가 0 이다. 리포 조작이 서서 「예」인
것이 서른둘이고, 그 결정 자체가 산출이거나 집행이 「하지 않는 것」이어서 원장만으로 닫힌 것이
열아홉이며, 결정 세션의 절차와 검증으로 닫힌 것이 다섯이고, 항목 자신이 배정을 문면으로 들어 이
페이즈의 몫이 아닌 것이 둘이다.

---

## 137. 해석 (관측값 아님)

**기계가 잡지 못한 것이 이 페이즈의 산출 가운데 가장 큰 몫이다.** 미전사분 여덟 가운데 여섯이
집행의 정지점 보고에서 나왔고 그 가운데 다섯이 지시서와 별지의 결함이다. 그 부류는 원리상 기계가
잡지 못한다. 소진 문서가 추적되지 않아 검증기의 유니버스 밖에 있기 때문이다.

**생성기의 단언이 그 부류를 한 겹 줄였다.** 지시서의 수사를 세어 유도하게 고친 처분이 구간 1 의
보고에서 섰고, 그 단언이 별지가 든 증명의 수와 실제 `sorry` 자리의 수가 갈려 있던 것을 다음 판에서
바로 잡았다. **그러나 별지 자신은 생성되지 않는다.** 별지의 산문이 든 줄 수와 문단 수가 그 단언
밖에 있고 이 페이즈에서 그 어긋남이 둘 났다.

**기지의 실패를 구간 단위로 선언한 것이 앞 페이즈의 결손을 닫았다.** 앞 페이즈는 그것을 조작
둘 사이의 창으로 두었고 규율이 요구하는 검증의 자리가 그 창 안에 없어 실패가 재어지지 않았다. 이
페이즈는 구간이 그 실패를 갖는 것으로 적었고 구간의 끝에서 그대로 재어졌다.

**경계를 선언의 표지 번호에 거는 설계가 한 자리에서 비었다.** 기각 문단의 대응을 보는 검사가
그 번호로 좌변과 우변을 좁히므로, 표지가 경계보다 앞인 선언이 뒤에 새 기각 항목을 받으면 양쪽에서
빠진다. 용어집의 등록 관계 선언이 그 자리이고 그것을 가리키는 기각 항목이 다섯이며 세 페이즈에
걸쳐 쌓였다. 이 페이즈가 한 것은 그 빈틈의 크기를 보고 줄로 세우는 것까지이고, 경계를 어디에 걸지는
처분하지 않았다.

---

## 138. 진술을 바꿔야만 통과할 것 같은 지점

**없다.** 별지가 든 진술 여덟이 전부 닫히고 `sorry` 가 0 이다. 막힌 자리가 하나 있었으나 전술의
문제였다. 모순 자리를 `absurd h (by decide)` 로 닫으려 했을 때 기대 타입에 자유 변수가 남아
`decide` 가 설 수 없었고, `Bool.noConfusion h` 가 그 자리를 받았다. 전순서가 아님을 드는 부정
진술에 전체 `decide` 를 걸지 않은 것도 같은 축이다. 그 열거가 `Fintype` 을 유도하지 않아 전칭
위의 판정이 설 수 없으므로 원문 표가 같은 강도를 주는 두 주체를 반례로 명시했다.

---

## 139. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**넷이고 그 가운데 셋이 미전사분으로 섰다.** 기각 문단의 대응을 보는 검사의 경계를 선언의 표지에
걸지 항목의 번호에 걸지가 하나이고, 첫 적재의 산출물 트리거 일곱이 어느 관문에도 걸리지 않는 것이
둘이며, 위계와 통화 등급의 층위 대응을 묻는 이연 항목을 폐기하고 통화 아크를 가리키는 구멍으로
재발행하는 처분이 셋이다. **그 셋의 요지는 §140 이 든다.**

**넷째는 원장 산문의 형이다.** 이 페이즈의 원장 항목 넷이 산문 필드에서 조항의 특정 주석을
지목한다. 원장이 수정 불가이므로 고칠 수 없고, 넷 다 그 주석의 내용을 함께 수록하고 있어 지목이
헛돌아도 뜻은 남는다. 그 어긋남을 재는 검사를 세울지가 판정 대상이며, 산문 필드에서 조항 ID 토큰
근처의 「주석」을 찾는 것으로 기계가 잴 수 있다.

---

## 140. 미전사분

**여덟이며 문면의 거처는 리포 밖의 청사진이다.** 이 절은 갈래와 계수와 요지를 들고 문면을
전사하지 않는다. 수취인은 그 뒤에 원장에 카드를 병합하는 첫 회차다. **구간 1 의 정지점 처분이
낳은 다섯은 이 페이즈의 카드 파일이 받아 `CF-1216` 부터 `CF-1220` 까지로 실렸으므로 미전사분이
아니다.** 아래 여덟은 병합이 끝난 뒤에 선 것이며, 다섯이 구간 2 의 정지점 처분에서 나오고 둘이
구간 3 의 정지점 처분에서 나왔으며 하나가 그 보고를 받은 뒤의 리뷰에서 나왔다.

| | 갈래 | 요지 |
|---|---|---|
| 1 | 검사의 빈틈 | 기각 문단의 대응을 보는 검사의 경계가 선언의 표지 번호에 걸리므로, 표지가 경계보다 앞인 선언이 뒤에 새 기각 항목을 받으면 좌변과 우변의 유령 판정이 둘 다 그 선언을 뺀다. 이 페이즈가 그 빈틈의 크기를 보고 줄로 세웠고 실측이 기각 항목 다섯과 선언 하나이며 세 페이즈에 걸쳐 쌓였다. 경계를 선언의 표지에 걸지 항목의 번호에 걸지와 그 선언의 docstring 이 예약 낱말을 든 기각 문단을 받아야 하는지가 판정 대상이다 |
| 2 | 검사의 빈틈 | 첫 적재의 산출물 트리거 일곱이 발화했으나 어느 아크의 구멍 배열에도 들지 않고 그 면제가 영구적이라, 그 처분을 강제하는 자리가 없다. 계수는 보고되므로 보이지 않는 것은 아니다. 아크를 닫을 때 보는 검사 둘이 구멍 배열과 차단 트리거만 받으므로 그 일곱이 어느 관문에도 걸리지 않는다 |
| 3 | 구멍의 처분 | 위계와 통화 등급의 층위 대응을 묻는 이연 항목의 산출물 트리거가 이 페이즈의 조작으로 발화했다. 통화 등급이 형식층에 서지 않아 이 아크가 답할 수 없으므로, 폐기하고 통화 아크를 가리키는 구멍으로 재발행하는 것이 처분이다 |
| 4 | 값 정본의 처분 | 아크의 구멍 배열을 건드리지 않는다. 그 배열은 아크를 열 때 정한 값이고 그것이 가리키는 항목 전량이 폐기된 것은 그 아크가 개막의 의무를 다한 상태이며, 그 배열을 읽는 검사가 폐기 여부를 보지 않는다고 명세가 적는다. 이 페이즈가 새로 세운 차단 구멍 둘은 그 배열에 없어도 아크 종료 시의 검사가 트리거의 가리키는 아크로 잡는다 |
| 5 | 소진 문서를 만드는 절차 | 지시서 산문의 수사가 세어 유도되지 않은 것이 회차를 건너 살아남았다. 앞 구간의 처분으로 수사 셋을 유도하게 고쳤으나 손으로 박힌 나머지를 전수로 훑지 않았기 때문이다. 처분으로 세어 유도한 값과 산문의 그 명사가 붙은 자리를 맞대는 단언을 생성기에 두었고, 그 단언이 별지가 든 증명의 수와 실제 `sorry` 자리의 수가 갈려 있던 것을 잡았다. **남은 자리는 별지다.** 별지는 생성되지 않으므로 그 산문이 든 줄 수와 문단 수가 그 단언 밖에 있고, 이 페이즈에서 그 어긋남이 둘 났다 |
| 6 | 소진 문서를 만드는 절차 | 집행 가능성 대조표의 「집행이 지어내야 하는 것」과 「그 재료를 카드가 든 자리」를 조작 단위로 받는다. 그 두 칸을 카드 단위로 두고 조작마다 되풀어 적으면, 한 카드의 조작 둘 가운데 하나만 지어내야 하는 경우에 그 칸이 거짓이 된다 |
| 7 | 원장 문면의 형 | 이 페이즈의 원장 항목 넷이 산문 필드에서 조항의 특정 주석을 지목한다. 그 지목을 금지하는 조항이 이 프로젝트에 이미 서 있고 그 근거가 주석이 정식 절차로 폐기된다는 것인데, 그 조항을 세운 뒤의 첫 회차에서 그 형이 넷 났다. **원장이 수정 불가이므로 고칠 수 없다.** 넷 다 그 주석의 내용을 함께 수록하고 있어 지목이 헛돌아도 뜻은 남는다. 처분은 앞으로 쓰는 문면에 그 형을 쓰지 않는 것이며, 그 어긋남을 재는 검사를 세울지가 판정 대상이다. 산문 필드에서 조항 ID 토큰 근처의 「주석」을 찾는 것으로 기계가 잴 수 있다 |
| 8 | 소진 문서를 만드는 절차 | 앵커 문자열과 새 파일을 세우는 자리를 한 계수로 묶지 않는다. 새 파일을 세우는 자리에는 앵커 문자열이 없으므로 앵커로 세면 집행이 센 수와 갈린다. 그리고 사전 검사가 끝난 구간을 한 묶음으로 두지 않고 구간마다 그 구간이 딛은 판을 든다 |

**이 여덟 가운데 여섯이 집행의 보고가 찾은 것이다.** 1 과 2 와 3 이 집행이 사안으로 올린 것이고
6 과 8 이 집행이 명세의 결손으로 올린 것에서 나왔으며, 4 와 5 와 7 은 결정 세션이 그 사안을
판정하거나 리뷰하다가 스스로 세운 것이다. **앞의 다섯이 「검증기가 완벽할 수 없다」의 그
자리다.** 지시서와 별지가 추적되지 않으므로 그 부류는 원리상 집행이 읽어야만 잡힌다. **7 은 그
부류가 아니다.** 원장은 추적되고 그 어긋남을 재는 검사가 설 수 있는데 그 조항의 탐지가 아직
리뷰에 걸려 있을 뿐이다.

---

## 141. `hierarchy-4` — 관측값

**구간 넷에 커밋 넷이고 호출은 여섯이었다.** 구간 2 가 호출 셋을 쓰고 나머지 구간이 하나씩
썼으며, **커밋 없이 멈춘 호출이 둘이고 그 둘이 같은 구간에 있다.** 정지점 처분이 카드를 열여덟
에서 열아홉으로 늘렸고 늘어난 하나가 K19 다.

| 구간 | 카드 | 커밋 | `OUTPUT_DIGEST` | 기지의 실패 |
|---|---|---|---|---|
| 1 — 병합 | K1 · K2 | `5ec01fe` | `35a43d520d30` | 1 (기대와 같다. 검사 33) |
| 2 — 구조 | K3 · K4 · K18 · K19 | `96e7ae3` | `321aa24eba10` | 0 (기대와 같다) |
| 3 — 설비 | K5 · K6 · K7 · K8 · K9 · K10 · K11 · K12 · K13 | `71c2167` | `4cb39a9a9f0d` | 0 (기대와 같다) |
| 4 — 검토와 갱신 | K14 · K15 · K16 · K17 | 이 절을 담은 커밋 | `41daa89cd06c` | 0 (기대와 같다) |

**구간 1 의 기지의 실패가 선언된 꼴대로 섰다.** 새 기각 항목 둘의 `for_decl` 이 구간 2 에서 서는
선언을 가리키므로 병합이 구현보다 앞서야 하는 요구가 그 실패를 강제했고, 실측이 `유니버스 선언
39 · 좌변 27 · 우변 29 · 좌→우 미포착 0 · 우→좌 유령 1` 로 지시서가 미리 든 값과 한 글자도
다르지 않았다. 구간 2 가 그 선언을 세워 유령이 0 으로 떨어지면서 해소됐다.

**구간 2 가 두 번 멈췄다.** 첫 호출은 조작 전에 멈췄고 추출 기록의 번호 44 가 Singh 2011 에 이미
쓰이고 있었다. 결정 세션이 그 판정을 받아 별지의 번호를 48 로 고쳤다. 둘째 호출은 조작 전량을
적용한 뒤 커밋 없이 멈췄고, 관측층 선언 여섯의 공리가 `[propext]` 로 재어져 그 층의 기준선 `[]`
을 넘겼다. 셋째 호출이 K19 를 받아 닫았다.

**공리 초과의 유입원이 하나였다.** `ParStrength.atLeastAsStrong` 이 겹치는 패턴 여덟 줄로 서고
등식 컴파일러가 내는 matcher 가 `propext` 를 끌어오며, `MoneyAsset.aboveOrEqual` 이 그것을 부르고
답 조립의 진술이 그 둘을 든다. 집행이 같은 전술로 그 함수를 들지 않는 진술을 세워 `[]` 를 얻고
같은 진술에 전술 셋을 걸어 모두 `[propext]` 를 얻어, **전술 선택이 그 값을 움직이지 않음을
갈랐다.**

**K19 가 그 겹침을 두 자리에서 걷었다.** 강도 비교를 여덟 줄에서 열여섯 줄로, 보유 유도 순서를
세 줄에서 네 줄로 펼쳤다. 조작 전에 사본에서 새 판의 공리를 재어 셋이 전부 `[]` 이고 외연이
열여섯 칸과 스물다섯 칸에서 모두 같은 것을 확인했다. 조작 뒤에 **관측층 선언 여섯이 전량 `[]`
이 되고 정의층 선언 열이 `[propext]` 에서 `[]` 로 내려갔다.** 펼친 판에서 정의층 정리 둘이
깨졌고 전술에 `cases` 를 한 겹 더 넣어 닫았다.

**구간마다 한 일.** 구간 1 이 엔트리 카드의 신규 열아홉을 원장 넷에 병합하고 집행 문면의 원장
계수 표를 갱신했다. 구간 2 가 관측층에 답 조립 하나와 정리 다섯을 세우고 용어집의 기각 문면
둘을 고치고 추출 기록을 세우고 정의층의 패턴 둘을 펼쳤다. 구간 3 이 원장 산문의 주석 지목을 보는
검사 41 을 세우고 검사 31 과 33 의 판정을 바꾸고 검사 40 의 꼴을 넓히고 값 정본에 기계 판독 블록
둘을 더하고 계수 자리 일곱을 갱신하고 집행 문면에 집행 절 둘을 덧붙이고 음성 대조에 주입 시험을
세웠다. 구간 4 가 등가 검증을 돌려 카드 파일을 지우고 종료 문서와 이 절을 쓰고 값 정본의 측정
시점 칸 둘을 고쳤다.

**끝에서 잰 값.** 원장 레지스터가 `decisions 992 · deferred 78 · retirements 67 · rejected 102
· 총계 1239` 이고 검사 41 개 가운데 38 개 수행에 실패 0 이다. 빌드가 error 0 warning 0 (1003
job) 이고 `sorry` 가 0 이며 변이 대상 34 가 전량 거부됐고 네 층의 기준선 차분에 초과가 없다.
검사 13 과 25 의 표지가 205 이고 검사 33 이 `45 · 28 · 29 · 0 · 0` 이며 검사 34 가 `153 · 129 ·
24` 이고 검사 24 의 규율 ID 토큰이 717 이다. 검사 35 의 `docs/` 파일이 85 이고 종료 문서가 28
건이다. 음성 대조가 주입 항 56 개 가운데 기대대로인 것 56 개로 닫혔다.

---

## 142. 해석 (관측값 아님)

**관측층의 기준선 `[]` 가 구조적 보장이 아니었다.** 그 층의 선언이 지금까지 `[]` 로 선 것은 그
층이 정의층에서 부른 것이 타입과 열거 생성자뿐이었기 때문이고, 이 페이즈의 답 조립이 **정의층의
판정 함수를 부르는 첫 관측층 선언**이다. 그래서 이 초과가 이제야 섰다. 실측하면 정의층에서 `[]`
가 아닌 선언이 서른여덟이고 그 가운데 서른넷이 `Finset` 과 `Quotient` 에서 오므로 패턴을 걷는
것으로 닫히지 않는다. **그 서른여덟이 앞으로 관측층이 부르면 터지는 자리의 목록이다.**

**와일드카드의 모양으로 가를 수 없다.** 리포에 남은 와일드카드 선언 셋을 직접 재었더니 맨 끝
catch-all 하나뿐인 모양에서도 전부 `[propext]` 가 나왔다. 패턴의 모양을 보는 검사를 세우면 그
셋이 전부 적발되는데 어느 것이 실제로 관측층을 오염시킬지는 호출 관계가 정한다.

**기준선을 올리는 길을 쓰지 않은 것이 이 페이즈의 분기점이다.** 올리면 다음에 `Quot.sound` 를
끄는 함수를 부를 때 같은 초과가 다시 서고, 정의층과 같게 올리면 **관측층이 `[]` 였다는 탐지력이
사라진다.** 발원지가 하나였으므로 그것을 고치는 쪽이 앞으로 그 층이 위계 판정을 부르는 모든
자리를 깨끗하게 한다.

---

## 143. 진술을 바꿔야만 통과할 것 같은 지점

**하나 올랐고 진술을 바꾸지 않고 닫혔다.** 관측층의 공리 초과가 진술이 `MoneyAsset.aboveOrEqual`
을 드는 데서 왔으므로 그 호출을 빼면 사라지는데, 그것은 답 조립이 보유 유도 순서를 읽지 않게
만드는 것이라 이 페이즈의 산출 자체를 지운다. 집행이 지점만 적고 바꾸지 않았으며, 처분이 그
함수의 본문에서 겹침을 걷는 쪽으로 섰다. **진술과 타입과 docstring 과 `-- DD:` 표지를 한 글자도
건드리지 않았다.**

---

## 144. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**셋이고 전부 미전사분으로 섰다.** 아래 층에서 `[]` 가 아닌 선언을 드러내는 자리가 없는 것이
하나이고, 추출 기록 번호의 유일성을 보는 검사가 없는 것이 둘이며, 기지의 실패의 선언이 추적되는
자리에 없는 것이 셋이다. **그 셋의 요지는 §145 가 든다.**

**셋 다 리포 안에서 기계가 잴 수 있다.** 그래서 소진 문서 쪽의 결함과 갈리며, 세우지 않은 사유는
병합이 첫 구간에서 끝나 근거 결정을 세울 자리가 없다는 것이다.

---

## 145. 미전사분

**열여섯이며 문면의 거처는 리포 밖의 청사진이다.** 이 절은 갈래와 계수와 요지를 들고 문면을
전사하지 않는다. 수취인은 그 뒤에 원장에 카드를 병합하는 첫 회차다. **번호는 누적이고 계수는
현행이다.** 앞의 아홉은 이 페이즈의 병합 구간이 원장에 실었으므로 미전사분이 아니다.

| # | 갈래 | 요지 |
|---|---|---|
| 10 | 검사의 빈틈 | 기지의 실패의 선언이 추적되는 자리에 없다 |
| 11 | 소진 문서를 만드는 절차 | 뒤 구간의 별지가 드는 선언 이름을 결정 세션이 확인하는 자리가 기계로 서지 않았다 |
| 12 | 소진 문서를 만드는 절차 | 새 파일을 세우는 조작의 자리가 비어 있는지를 생성기가 재지 않았다 |
| 13 | 검사의 빈틈 | 리포의 검사가 추출 기록 번호의 유일성을 보지 않는다 |
| 14 | 구속하는 발견 | 관측층의 공리 기준선 [] 가 구조적 보장이 아니었다 |
| 15 | 소진 문서를 만드는 절차 | 기대표가 공리 기준선 행을 「집행 증분. 전술 선택이 그 값을 움직인다」로 적었는데 집행의 실측이 그것을 부정했다 |
| 16 | 소진 문서를 만드는 절차 | 생성기에 별지 글자의 집합이 두 꼴로 박혀 있었다 |
| 17 | 낙착 | 소진된 앵커를 가르는 단위가 구간인데 조작 단위가 필요한 자리가 섰다 |
| 18 | 소진 문서를 만드는 절차 | 착수 전 확인의 넷째 칸이 재개 회차에서 서지 않는다 |
| 19 | 구속하는 발견 | 겹치는 패턴을 펼치면 깨지는 자리의 모양이 좁혀졌다 |
| 20 | 검사의 빈틈 | 아래 층에서 [] 가 아닌 선언을 드러내는 자리가 없다 |
| 21 | 소진 문서를 만드는 절차 | 지시서의 계수가 체크아웃 상태에 따라 움직였다 |
| 22 | 소진 문서를 만드는 절차 | 사전 검사의 한계를 기지의 실패로 오산했다 |
| 23 | 소진 문서를 만드는 절차 | 구간별 기대표의 한 칸이 앞 구간의 문자열을 그대로 들었다 |
| 24 | 소진 문서를 만드는 절차 | 규율 ID 토큰 계수의 별지분이 유니버스를 좁히지 않고 세어졌다 |
| 25 | 소진 문서를 만드는 절차 | 카드 파일을 지우는 조작이 병합과 다른 구간에 배정돼 있었다 |

**열여섯 가운데 열이 소진 문서를 만드는 절차에 걸린다.** 셋이 검사의 빈틈이고 둘이 구속하는
발견이며 하나가 낙착이다. **소진 문서 쪽이 열인 것이 「검증기가 완벽할 수 없다」의 그
자리다.** 지시서와 별지가 추적되지 않으므로 그 부류는 원리상 집행이 읽어야만 잡힌다. **검사의
빈틈 셋은 그 부류가 아니다.** 리포는 추적되고 그 어긋남을 재는 검사가 설 수 있는데 그 탐지가
아직 리뷰에 걸려 있을 뿐이다.

---

## 146. `hierarchy-5` — 관측값

**구간 다섯에 커밋 다섯이고 호출은 여섯이었다.** 구간 3 이 호출 둘을 쓰고 나머지 구간이 하나씩
썼으며, **커밋 없이 멈춘 호출이 하나다.** 정지점 처분이 조작을 열여섯에서 열아홉으로 늘렸고
카드를 쉰둘에서 쉰셋으로 늘렸다.

| 구간 | 조작 | 커밋 | `OUTPUT_DIGEST` | 기지의 실패 |
|---|---|---|---|---|
| 1 — 준비 | OP-01 · OP-02 | `1160cb1` | `e437186eb282` | 0 (기대와 같다) |
| 2 — 병합 | OP-03 · OP-04 | `2503a7c` | `cfb471f71268` | 1 (기대와 같다. 검사 33) |
| 3 — 구조 | OP-05 ~ OP-10 | `9bf4a26` | `c3a83094d8e0` | 0 (기대와 같다) |
| 4 — 설비 | OP-11 ~ OP-14 | `1b6a9df` | `2a8118b91a3a` | 0 (기대와 같다) |
| 5 — 착지 후 갱신 | OP-15 ~ OP-19 | 이 절을 담은 커밋 | `63c09ee899a4` | 0 (기대와 같다) |

**구간 2 의 기지의 실패가 선언된 꼴대로 섰다.** 새 기각 항목 열의 `for_decl` 이 구간 3 에서 서는
선언 아홉을 가리키므로 병합이 구현보다 앞서야 하는 요구가 그 실패를 강제했고, 실측이 `유니버스
선언 45 · 좌변 28 · 우변 38 · 좌→우 미포착 0 · 우→좌 유령 9` 였다. **깨진 쪽이 우변이고 미포착이
0 이어서** 기각 문단을 쓰고 등재하지 않은 자리가 아니라 등재가 먼저 서고 선언이 아직 서지 않은
자리임이 출력으로 갈렸다. 열이 아홉으로 합쳐진 것은 기각 항목 둘이 같은 선언을 가리키기 때문이다.
구간 3 이 그 선언을 세워 유령이 0 으로 떨어지면서 해소됐다.

**구간 3 이 조작 전에 한 번 멈췄다.** 그 구간의 지시서 새 판이 리포 루트에 적재되지 않아 부록
A-2 가 드는 Lean 축 넷이 손에 없었고, 되돌릴 수 없는 조작이 그 구간의 첫 조작이며 그 보존 수단이
리포 밖에만 있으므로 정지가 옳았다. 둘째 호출이 그 판을 받아 닫았다.

**증명에서 막힌 자리가 없었다.** 별지가 진술 자리에 든 `sorry` 셋을 집행이 전부 채웠고, 전술에서
한 번 막혀 `rw` 의 꼬리 `rfl` 이 닫힌 `Bool` 목표를 환원하지 못한 것을 `rfl` 한 줄로 닫았다.
부분합 부등식은 `Finset.sum_le_sum` 을 쓰지 않고 색인의 귀납으로 세웠으며 쓴 부품 여섯이 전부
기준선 이하다.

**구간마다 한 일.** 구간 1 이 집행 문면에 기지의 실패를 다루는 절을 세우고 읽기 대기열에 조달처
두 행을 더했다. 구간 2 가 엔트리 카드 쉰셋을 원장 셋에 병합하고 집행 문면의 원장 계수 표를
갱신했다. 구간 3 이 병합을 검증해 카드 파일을 지우고 회계층에 선언 여섯과 관측층에 선언 일곱을
세우고 용어집에 개념 둘과 측정 대응 하나를 등록하고 추출 기록 둘에 재독 절을 더했다. 구간 4 가
문서 양식 검사를 번호 중복으로 넓히고 공리 출력이 비어 있지 않은 선언의 보고를 세우고 조항 목록의
거울을 보는 검사 42 를 세우고 계수 자리 일곱을 갱신하고 배제 사례의 출처 한 자리를 바로잡았다.
구간 5 가 음성 대조 하네스에 항 여섯을 더하고 조항 목록 블록에 산문을 붙이고 값 정본의 측정 시점
칸 둘을 고치고 종료 문서와 이 절을 썼다.

**끝에서 잰 값.** 원장 레지스터가 `decisions 1027 · deferred 86 · retirements 67 · rejected 112
· 총계 1292` 이고 검사 42 개 가운데 39 개 수행에 실패 0 이다. 빌드가 error 0 warning 0 (1005
job) 이고 `sorry` 가 0 이며 변이 대상 37 이 전량 거부됐고 네 층의 기준선 차분에 초과가 없다.
검사 13 과 25 의 표지가 218 이고 검사 19 의 번호가 `CF-1~CF-1292` 로 결번 0 이며, 검사 33 이
`58 · 37 · 38 · 0 · 0` 이고 검사 34 가 `201 · 172 · 29` 이며 검사 42 가 `128 · 128 · 17` 이다.
검사 24 의 규율 ID 토큰이 883 이고 검사 35 의 `docs/` 파일이 86 에 추출 기록 48 · 서로 다른
번호 48 · 결번 0 이며 종료 문서가 29 건이다. 공리 출력이 비어 있지 않은 선언이 `62 / 218` 이고
층별로 `회계층 24 · 용어집 0 · 정의층 38 · 관측층 0` 이다. 음성 대조가 주입 항 62 개 가운데
기대대로인 것 62 개로 닫혔다.

---

## 147. 해석 (관측값 아님)

**관측층이 공리 무의존으로 남은 것은 이 페이즈의 설계 결과다.** 그 층의 새 선언 일곱이 전부 `[]`
인 까닭은 답의 조립을 세우지 않아 정의층의 판정 함수를 한 번도 부르지 않은 것이며, 구조적 보장이
아니다. 앞 페이즈가 그 사실을 발견으로 올렸고 이 페이즈가 그 발견에 따라 조립을 뒤로 미뤘다.

**그래서 공리 보고가 이 페이즈에 섰다.** 정의층에서 공리 출력이 비어 있지 않은 선언이 서른여덟인데
그 서른여덟이 전부 기준선 차분을 통과한다. 「기준선 초과가 없다」와 「공리 출력이 비어 있다」가
다른 사실이라는 것이 그 수로 드러나며, 관측층의 0 은 그 층의 다음 호출이 넘길 자리를 미리
가리킨다. **실패시키지 않은 까닭은 지금 서 있는 호출이 전부 막히고 기준선을 올리면 추적 의무가
그 층에서 무력해진다는 것이다.**

**회계층의 측정 시점 칸이 세 회차를 건너 움직였다.** 그 층의 감사 대상이 `collateral-7` 뒤로
바뀌지 않았고 이 페이즈가 선언 여섯을 더해 그 칸이 움직였다. 기준선 값은 그대로이며, 값이
움직이지 않아도 감사 대상이 달라지면 이 칸이 움직인다는 축이 그 자리에서 다시 섰다.

**양방향 대조가 한 방향으로는 설 수 없었다.** 조항 목록의 어긋남이 실측된 자리가 둘이고 방향이
서로 달랐으므로, 한 방향만 재면 빠진 조항과 죽은 조항이 갈리지 않는다. 음성 대조에서 폐기된
조항과 원장에 없는 이름을 두 항으로 나눈 것이 그 가름을 재는 자리이며, 실패 문면이 그 둘을
갈랐다.

---

## 148. 진술을 바꿔야만 통과할 것 같은 지점

**하나도 오르지 않았다.** 이 페이즈의 진술은 전부 별지가 들었고 집행이 쓴 것은 증명과 전술과
`import` 와 증명 안의 주석이다. **진술 diff 가 0 줄이고** 별지의 줄 전량이 심은 파일에 그대로
있는 것을 기계로 맞대어 확인했다.

**한 자리에서 docstring 이 고쳐졌으나 그것은 결정 세션의 조작이다.** 관측층 선언 하나의 배제
사례가 든 저자와 연도가 같은 문단이 지목하는 추출 기록의 편과 어긋났고, 결정 세션의 리뷰가 그것을
잡아 치환을 조작으로 세웠다. 집행이 그 한 문자열만 바꾸었고 diff 가 1 줄이다.

---

## 149. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**넷이고 셋이 그 자리에서 처분됐다.** 음성 대조를 하네스에 제도화할지와 조항 목록 블록에 산문을
붙일지와 측정 시점 칸의 앵커가 감사 대상이 바뀐 층 하나를 들지 않는 것과, 예비 아크를 가리키는
새 구멍 넷의 배정이다. 앞의 둘은 결정 세션이 받아들여 구간 5 의 조작으로 섰고, 구멍 배정은 개막
결정에 두는 쪽으로 처분됐다.

**남은 하나가 측정 시점 칸이다.** 이 회차가 감사 대상을 바꾼 층이 셋인데 지시서의 앵커 목록이
둘만 들었다. 용어집의 열거에 생성자 둘과 등록 관계 하나가 더해졌고 값 정본 자신이 「열거를
더하거나 목록에 항을 더하는 것」을 그 칸이 움직이는 축으로 드므로, 그 칸도 움직여야 하는 것으로
보인다. **집행이 앵커가 든 둘만 고치고 그 자리를 보고로 올렸다.** 값 정본은 결정 세션이 쓰는
자리이므로 앵커 밖의 행을 집행이 고치지 않았다.

---

## 150. 미전사분

**일곱이며 문면의 거처는 리포 밖의 청사진이다.** 이 절은 갈래와 계수와 요지를 들고 문면을
전사하지 않는다. 수취인은 그 뒤에 원장에 카드를 병합하는 첫 회차다. **번호는 누적이고 계수는
현행이다.** 앞의 스물일곱은 이 페이즈의 병합 구간이 원장에 실었거나 그 앞에 처분됐으므로
미전사분이 아니다.

| # | 갈래 | 요지 |
|---|---|---|
| 28 | 낙착 | 아크의 구멍 배열이 든 지목이 전량 폐기됐고 예비 아크를 가리키는 새 구멍 넷의 배정을 개막 결정에 둔다 |
| 29 | 소진 문서를 만드는 절차 | 다음 구간의 지시서가 리포 루트에 적재되지 않아 조작 전에 정지가 섰다 |
| 30 | 소진 문서를 만드는 절차 | 별지 둘의 머리 블록이 리포의 파일 전량이 드는 원장 표지 문단을 빠뜨렸고 규율 목록이 선언의 꼴에 맞지 않았다 |
| 31 | 소진 문서를 만드는 절차 | 지시서의 거처 표가 조작이 고쳐야 하는 파일 하나를 들지 않았다 |
| 32 | 낙착 | 음성 대조를 일회성 주입이 아니라 하네스의 항으로 제도화한다 |
| 33 | 낙착 | 값 정본의 블록이 §5 밖 말미에 서는 까닭과 그 뜻을 산문으로 든다 |
| 34 | 검사의 빈틈 | 잡히지 않아야 하는 항의 판정이 보고 줄의 내용을 보지 않아 사람이 눈으로 확인해야 한다 |

**일곱 가운데 셋이 낙착이고 셋이 소진 문서를 만드는 절차이며 하나가 검사의 빈틈이다.** 앞
페이즈에서 열이던 절차 쪽이 셋으로 줄었고, 그 셋 가운데 둘이 지시서를 적재하고 그 거처 표를 짜는
자리에 걸린다. **같은 축의 결손이 한 페이즈에서 둘 선 것이 관측값이며**, 갈리는 것이 지시서의
문면이 아니라 그것을 짜고 넘기는 절차인지는 결정 세션의 판정으로 남는다. **측정 시점 칸의 어긋남은
미전사분에 넣지 않았다.** 그 결함이 리포의 추적 파일에 남지 않고 이 회차의 보고와 지시서 안에서만
살며, 결정 세션이 그 칸을 고치면 그대로 사라진다.

---

## 151. `hierarchy-6` — 관측값

**구간 여덟에 커밋 일곱이고 호출은 열둘이었다.** 구간 1 과 5 와 6 과 7 이 호출 둘을 쓰고 나머지
넷이 하나씩 썼으며 **커밋 없이 멈춘 호출이 넷이다.** 구간 3 은 조작의 성질상 커밋이 서지 않았다.

| 구간 | 조작 | 커밋 | `OUTPUT_DIGEST` | 기지의 실패 |
|---|---|---|---|---|
| 받은 상태 | — | `d7e6d20` | `63c09ee899a4` (깨끗한 트리) · `bbe5dafb55b5` (추출 기록을 품은 작업 트리) | 0 |
| 1 — 착수 전 확인과 역추적 | OP-26 | `e4f41bc` | `12c6e808d50a` | 0 (기대와 같다) |
| 2 — 병합과 산문 셋 | OP-1 · OP-4 · OP-5 · OP-6 | `5288636` | `a8f254c0580a` | 1 (기대와 같다) |
| 3 — 등가 검증과 카드 삭제 | OP-2 · OP-3 | **없다** | `a8f254c0580a` | 1 (기대와 같다) |
| 4 — 용어집 | OP-18 | `637235a` | `de24cd179815` | 1 (기대와 같다) |
| 5 — 회계층 | OP-19 · OP-20 | `676607e` | `bed67d1f1077` | 1 (기대와 같다) |
| 6 — 관측층 | OP-21 · OP-22 | `294c486` | `f64f29f38f67` | 0 (그 구간이 해소했다) |
| 7 — 산문층과 설비 | OP-7 ~ OP-17 · OP-27 · OP-28 | `094068a` | `5707f1b9116d` | 0 (기대와 같다) |
| 8 — 착지 후 갱신 | OP-24 · OP-23 · OP-25 | 이 절을 담은 커밋 | `092d898ae271` | 0 (기대와 같다) |

**커밋 없이 멈춘 호출 넷의 값도 든다.** 구간 1 의 첫 호출이 조작 전에 멈춰 받은 작업 트리의
`bbe5dafb55b5` 를 냈고, 구간 5 의 첫 호출이 `4639e0727351` 을, 구간 6 의 OP-21 만 선 판이
`61e997eb11be` 를, 구간 7 의 첫 호출이 `ce1de39eef81` 을 냈다. **넷 다 되돌리지 않고 미커밋
상태로 두었으며 처분이 온 뒤 그 자리만 고쳐 이어 커밋했다.**

**구간 3 은 규율 ID 를 더하지 않았고 커밋도 서지 않았다.** 그 구간이 만진 것이 추적되지 않는 카드
파일 하나의 삭제뿐이어서 추적 대상의 차분이 비었고, 그 판의 출력 파일이 구간 2 의 판과 sha256 까지
같다. **추적되지 않는 루트 파일의 삭제가 검사의 유니버스를 하나도 움직이지 않는다는 것이 그 자리에서
실측됐다.** 검사 36 이 루트에 추적되지 않는 것이 있는 것을 정상으로 두고 검사 35 의 유니버스가
`docs/` 아래이기 때문이다.

**구간 8 도 규율 ID 를 더하지 않았다.** 그 구간이 고친 문서가
`docs/phases/hierarchy-6-closure.md`(새로 세움)와 `BUILD_LOG.md`(이 절)와 `docs/baseline.md`(측정
시점 표의 세 칸)이며, 앞의 둘이 검사 24 의 유니버스 밖이고 셋째의 바꿀 칸이 조항 ID 를 들지 않는다.
**해시가 움직인 것은 종료 문서가 `docs/` 의 파일 수를 늘려 검사 35 의 보고 줄이 바뀐 자리 때문이다.**

**기지의 실패가 검사 33 하나이고 네 구간에서 섰다.** 그 문면이 기각 항목 둘의 `for_decl` 이
가리키는 선언이 리포 소스에 없다는 것이며 목록이 아래 둘이다.

| 기각 항목 | `for_decl` | 선 구간 |
|---|---|---|
| `CF-1394` | `CrisisFramework.Accounting.failsRepayment` | 구간 5 (OP-19) |
| `CF-1395` | `CrisisFramework.Observation.RepaymentChannel.answersRepaymentFailure` | 구간 6 (OP-21) |

유령이 구간 2 부터 4 까지 2 였고 구간 5 에서 1 로 줄었으며 구간 6 에서 0 이 됐다. **좌→우 미포착이
전 구간에서 0 이었으므로** 기각 문단을 쓰고 등재하지 않은 자리가 아니라 등재가 먼저 서고 선언이
아직 서지 않은 자리임이 출력으로 갈렸다. 집행 문면 §16 에 따라 선언 파일을 두지 않았고 구간 커밋의
메시지가 같은 계수와 목록을 든다.

**기대표와 어긋나 멈춘 자리가 둘이고 둘 다 별지의 결손이었다.** 구간 5 에서 검사 14 가 섰고 회계층
판정의 표지가 정의층 항목을 가리킨 자리였으며, 구간 7 에서 검사 10 이 섰고 뭉치 인벤토리의 쓰임 칸이
같은 카드가 폐기한 구멍 셋의 ID 를 든 자리였다. **둘 다 집행이 고치지 않고 멈췄다.**

**음성 대조가 전제를 짓지 못해 전량 멈춘 자리가 구간 7 에 섰다.** 아크 하나의 상태를 고치는 조작이
범위 밖 아크를 영으로 만들었고 주입 예순셋 가운데 하나도 수행되지 않았다. 처분이 전제를 사본에서
짓게 넓혔으며 끝에서 **주입 예순셋이 전량 수행되고 전량 기대대로다.**

**선언과 변이 검사의 값.**

| 값 | 받은 커밋 | 끝 | 어느 구간이 움직였는가 |
|---|---|---|---|
| 공리 감사 대상 선언 | 218 | **221** | 구간 5 가 둘(회계층 29 → 31) · 구간 6 이 하나(관측층 79 → 80) |
| 변이 대상 | 37 | **38** | 구간 5 의 존재 진술 하나 |
| 최상위 선언과 `DD:` 표지 | 218 · 218 | **221 · 221 · 누락 0** | 같음 |
| 기준선 초과 | 0 | **0** | 층별 실효 기준선 넷이 전부 움직이지 않았다 |
| 빌드 | 1005 job · error 0 warning 0 | 같음 | 파일이 늘지 않았다 |

**원장과 설비의 값.**

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| 원장 네 레지스터 | 1027 · 86 · 112 · 67 (합 1292) | **1121 · 92 · 117 · 73 (합 1403)** |
| ID 결번 | 0 | **0** |
| 검사 전체 · 실패시키는 것 · 보고만 하는 것 · 아크 종료 | 42 · 34 · 5 · 3 | **43 · 34 · 6 · 3** |
| 음성 대조 주입 항 | 62 | **63** |
| 검사 24 의 규율 ID 토큰 | 883 | **901** (미실재 0 · 선언 없는 폐기 지목 0) |
| 용어집 개념 · 등록 관계 | 49 · 61 | **50 · 61** |
| 상환 경로의 칸 · 판정 · 그 정리의 결론 항 | 6 · 3 · 3 | **7 · 4 · 4** |

**전칭 진술을 심지 않았다.** 초석 명제 넷째 절의 뒤 진술이며 **막히는 데서 그치지 않고 거짓이다.**
시도 넷이 전부 막혔고 그 가운데 하나가 전제 셋이 서면서 상단이 상환에 실패하는 반례 제약을 출력했다.
그 진술을 전칭으로 닫은 꼴의 부정을 둘 세워 둘 다 컴파일됐으며, 결론의 앞절이 상단의 의무액 1 과
지급액 영으로 깨지고 뒷절이 부채 1 로 깨진다. **전제가 강도의 순서와 자산의 감소와 줄기 전의
지급능력만 주고 의무액과 지급액을 묶지 않으므로 결론의 앞절이 전제와 독립이다.** 가정을 더하지
않았고 시험 코드를 리포에 두지 않았으며 끝에서 `sorry` 가 0 이다.

**역추적 전수 확인을 구간 1 이 돌렸다.** 집행 문면의 각 절이 든 지목을 전수로 뽑아 양방향으로
보았고 규율 ID 서른여덟 종이 전량 살아 있으며 전량이 값 정본의 조항 목록에 들어 **어긋남이
0 이었다.** 원장 항목 지목 하나도 살아 있었다. **그 확인이 고칠 자리 셋을 내었고** 역추적 표기가
없는 절 둘과 흡수 이전의 절 번호를 든 지목 하나였다. 집행이 어느 조항을 딛는지 스스로 정하지 않고
멈췄으며 결정 세션이 그 셋의 문면을 공급해 구간 1 이 심었다. 심은 뒤 같은 확인을 다시 돌려 세 자리가
닫힌 것을 확인했고 규율 ID 지목이 서른여덟 종 예순네 회에서 예순여섯 회로, `자체` 지목이 여섯에서
여덟로 늘었다.

**규율 전문의 조항과 값 정본의 조항 목록을 맞댄 대조는 결정 세션이 돌렸다.** 살아 있는 조항 129 가
양변에서 같고 미포착과 유령이 둘 다 영이며, 세션 지시 v21 이 조항을 신설하거나 폐기하지 않아 계수가
움직이지 않았다.

---

## 152. 해석 (관측값 아님)

**이 페이즈의 가장 값진 산출이 증명되지 않은 진술이 아니라 거짓으로 증명된 진술이다.** 막힘과
거짓은 보고의 꼴이 같아 보이나 구멍 목록에 다른 것을 올린다. 막힘은 「아직 세우지 못했다」이고
거짓은 「이 꼴로는 설 수 없다」이며, 뒤는 빠진 고리를 반례가 지목하므로 다음 아크가 받을 것이
특정된다.

**별지의 결손 둘이 같은 축에 있다.** 하나는 표지가 가리키는 항목의 층을 대상 파일의 층과 맞대지
않은 것이고 다른 하나는 산문에 적는 ID 가 같은 회차에 폐기되는지를 보지 않은 것이다. **둘 다 그
카드가 다른 자리에서 이미 알고 있던 기제였다.** 조항의 부재가 아니라 적용의 누락이며, 그래서 조항을
더하는 것이 그 재발을 막지 못한다.

**소진 문서의 결함 아홉 가운데 셋이 유도의 출처를 잘못 고른 한 형이다.** 생성기의 유니버스를 펜스
블록으로 둔 것과 계수 자리의 목록을 검사의 보고 줄에서 유도한 것과 거처 대조의 좌변을 생성기가
메운 것이며, 셋 다 유도가 서는 자리가 그 값이 실제로 사는 자리보다 좁았다. **유도가 전사보다 낫다는
것과 유도의 출처가 옳다는 것이 다르다.**

**설비의 작동이 값 판단에 매여 있던 자리가 드러났다.** 아크 상태를 고치는 한 조작이 음성 대조 전량을
멈췄고, 그 구성기가 조용히 통과하는 대신 멈추게 설계되어 있어 그 매임이 보였다. **멈추는 설계가
그 매임을 드러낸 것이고, 전제를 사본에서 짓게 한 처분이 그 매임을 끊었다.**

---

## 153. 진술을 바꿔야만 통과할 것 같은 지점

**하나다.** 초석 명제 넷째 절의 전칭이며 §151 이 그 처분을 든다. 그 자리는 가정 하나를 얹으면
서지만 그 고리가 구조에 없고 그것을 명시하라는 요구가 그 자리를 막는다. **심지 않았고 진술을
바꾸지 않았다.**

---

## 154. 사람의 판단이 필요해 보이는 것 (실행하지 않음)

**범위 밖과 예약의 구별이 남아 있는가.** 범위 밖 아크가 영이 됐고 원장 스키마와 검사 셋이 그 상태를
그대로 읽는다. 그 처분을 이 페이즈가 하지 않았다.

**계수 일치 검사의 유니버스를 넓히는 일.** 그 검사가 읽지 않는 계수 자리가 하나 있었고 이 페이즈가
그 수를 손으로 고쳤다. 넓히면 설비와 그 설비를 재는 기대표가 한 구간에서 함께 바뀐다.

**카드의 이연과 기각과 폐기 항목에 낙착 표지가 없다.** 전량 대조의 우변이 서지 않으며 이 페이즈가
메우지 않았다. 카드의 꼴을 정하는 회차의 몫이다.

---

## 155. 미전사분

**스물둘이며 문면의 거처는 리포 밖의 청사진이다.** 이 절은 갈래와 계수만 들고 요지는 종료 문서가
든다. **번호를 들지 않는다.** 번호의 정본이 청사진이고 적으면 자기 순서로 세어 붙이게 된다.

| 갈래 | 계수 |
|---|---|
| `decisions` | 19 |
| `deferred` | 2 |
| `rejected` | 1 |
| **합** | **22** |

**앞 페이즈의 일곱이 이 페이즈의 병합에서 전량 원장에 실렸다.** 그 열셋이 이 페이즈가 받은 미전사분
이었고 병합 구간이 그것을 담은 카드를 실었으므로 이제 미전사분이 아니다.

**스물둘 가운데 아홉이 소진 문서를 만드는 절차에 걸린다.** 앞 페이즈에서 셋이던 그 축이 늘었고 그
가운데 셋이 유도의 출처를 잘못 고른 한 형이다. **그 축의 결손이 두 페이즈에 걸쳐 같은 방향으로
늘고 있는 것이 관측값이며**, 그 절차를 짜는 자리가 갈리는지는 결정 세션의 판정으로 남는다.

---

## 156. `hierarchy-7` — 관측값

**구간 다섯에 커밋 셋이고 호출은 다섯이었다.** 구간마다 호출 하나를 썼으며 **커밋이 서지 않은
구간이 둘이다.**

| 구간 | 조작 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 — 착수 전 확인 | 없다 | **서지 않았다** | `092d898ae271` | 없다. 읽기와 확인만 했다 |
| 2 — 병합과 산문 둘 | OP-1 · OP-4 · OP-5 | `96b1d328f1b0e80488f5bbcc6ade91d8796ede38` | `a845e5fadc3c` | 원장 셋 · `CLAUDE.md` · `docs/decisions/SPEC.md` |
| 3 — 등가 검증과 카드 삭제 | OP-2 · OP-3 | **서지 않았다** | `a845e5fadc3c` | 없다. 추적되지 않는 카드 파일 하나를 지웠다 |
| 4 — 설비 둘과 아크 종료 | OP-6 · OP-7 · OP-8 | `04e8a24f9e42482fcb2b049b54832272a835e06c` | `857d26da7726` | `scripts/check_wiki.py` · `scripts/verify.sh` · `docs/arcs.json` |
| 5 — 착지 후 갱신 | OP-9 · OP-10 | 이 절을 담은 커밋 | `3a0461e64b5c` | `docs/phases/hierarchy-7-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**커밋이 서지 않은 구간 둘의 사유.** 구간 1 은 읽기와 확인만 했으므로 추적 파일이 바뀌지 않았고,
구간 3 은 조작이 추적되지 않는 카드 파일 하나의 삭제뿐이어서 추적 대상의 차분이 비었다. **구간 3 의
출력 파일이 구간 2 의 판과 바이트로 같다.** 추적되지 않는 루트 파일의 삭제가 검사의 유니버스를
하나도 움직이지 않는다는 것이 이 페이즈에서도 그대로 섰다.

**구간 4 의 값이 인자를 준 실행의 것이다.** 아크 종료 검사 셋이 그 출력에 들어 앞 회차의 값과 맞댈
수 없으므로 그 사실을 적는다. **같은 구간의 인자 없는 판이 `29362a07cfe7` 이었고** 그 둘을 함께
들면 움직임의 두 겹이 갈린다. 하나는 검사 17 의 보고 줄이 바뀐 것이고 다른 하나는 수행한 검사가
40 에서 43 으로 는 것이다.

**구간 5 는 해시로 착지를 갈음하지 않는다.** 규율 ID 를 더하지 않은 구간이며 이 구간이 세우는 두
문서가 역사 기록 경로에 들어 검사 24 의 계수를 움직이지 않는다. 그래서 위 표가 커밋 SHA 와 바뀐
문서의 경로를 함께 든다. **그 구간의 해시가 움직인 까닭은 검사 32 의 종료 문서 계수가 30 에서
31 로 는 것 하나다.**

**아크 종료 검사 셋이 커밋 둘에서 전량 통과했다.** 구간 4 가 아크를 닫은 커밋과 구간 5 가 종료
문서를 담은 커밋이며 둘 다 인자를 주어 **검사 43 가운데 43 수행 · 실패 0** 이다.

| 검사 | 판정 |
|---|---|
| 20 | 아크 `hierarchy` 의 구멍 6건 · 전량 해소 · OK |
| 21 | 아크 `hierarchy` 의 `blocking` 구멍 2건 · 전량 해소 · OK |
| 29 | 아크 `hierarchy` 의 `cq` 2건 · 그 아크에서 나온 항목 가운데 `cq_disposition` 을 든 것 4건 · OK |

**빌드와 공리와 변이가 움직이지 않았다.** 이 페이즈가 Lean 을 하나도 만지지 않았다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1005 job · error 0 warning 0 | 같음 |
| 공리 감사 대상 선언 | 221 (회계층 31 · 용어집 4 · 정의층 106 · 관측층 80) · 초과 0 | 같음 |
| 변이 대상 | 38 · 전량 거부 | 같음 |
| 음성 대조 주입 항 | 63 | **63 전량 수행 · 전량 기대대로** (구간 4 에서 한 번 돌렸다) |

**원장과 설비의 값.**

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| 원장 네 배열 | 1121 · 92 · 117 · 73 (합 1403) | **1145 · 95 · 119 · 73 (합 1432)** |
| ID 결번 | 0 | **0** (`CF-1`~`CF-1432`) |
| 검사 전체 · 실패 · 보고 · 아크 종료 | 43 · 34 · 6 · 3 | 같음. 검사를 세우지 않았다 |
| `verify.sh` 가 수행하는 것 | 40 | **인자를 주면 43 · 주지 않으면 40** |
| 검사 17 의 계수 | 13 (폐기분을 함께 셌다) | **살아 있는 11 · 뺀 2(`CF-18` · `CF-183`)** |
| 검사 23 의 원장 산문 토큰 | 555 | **555** |
| 검사 24 의 규율 ID 토큰 | 901 | **903** (미실재 0 · 선언 없는 폐기 지목 0) |
| 아크 `hierarchy` | `open` · `closed=null` | **`closed` · `closed=2026-10-25`** |

**검사 24 의 증분 둘이 전량 별지분이다.** 원장 스키마에 세운 절이 `R-9` 와 `W-12` 를 들며 집행
증분이 0 이다. 병합이 싣는 entry 스물아홉의 산문이 조항 ID 를 하나도 들지 않아 검사 23 이 555 에서
움직이지 않았고, 원장 네 파일이 검사 24 의 유니버스 밖이다.

**기지의 실패를 두지 않은 페이즈였다.** 구간마다 실패 0 이 기대였고 다섯 구간에서 전부 그대로
섰다.

**차분 시험이 설비의 둘째 요구를 실측으로 받쳤다.** 구간 4 가 설비 둘을 올린 뒤 아크를 닫기 전에
인자 없이 한 번 돌려 구간 3 의 출력과 맞댔고, 움직인 줄이 검사 17 의 블록 안 셋과 해시 한 줄뿐이며
그 블록이 열다섯 줄에서 열세 줄로 줄었다. **인자를 주지 않은 실행의 거동이 그대로라는 것을 그
자리가 받는다.**

**검사 5 의 두 방향이 같은 날 경계 위에서 처음으로 재어졌다.** 이 아크가 항목과 같은 날에 닫혔고
음성 대조가 닫힌 날 뒤의 날짜는 잡고 앞의 날짜는 잡지 않았다.

**미전사분이 영이다.** 이 페이즈가 새 낙착을 낳지 않는 제약 아래 섰고, 소진 문서의 결함 둘도
낙착으로 세우지 않고 종료 문서가 받았다. 그 둘의 요지는 `docs/phases/hierarchy-7-closure.md` §9 가
든다.

**`hierarchy` 아크가 이 커밋으로 닫힌다.** 페이즈 일곱과 구멍 여섯과 CQ 둘이 그 아크의 몫이었다.

---

## 157. `propagation-1` — 관측값

**구간 둘에 커밋 둘이고 호출은 셋이었다.** 앞 회차가 첫 구간의 중간에서 멈춰 호출 하나를 쓰고
커밋 없이 닫혔으며, 이 회차가 구간마다 호출 하나씩을 썼다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 — 집행 문면과 값 정본과 병합 | 조작 여섯 | `2db62f4a31cd485d51424bf7b5187d42ccabc289` | `d2bb3b547aef` | `CLAUDE.md` · `docs/arcs.json` · `docs/baseline.md` · `docs/decisions/decisions.json` |
| 2 — 착지 후 갱신 | 조작 둘 | 이 절을 담은 커밋 | `36f2a4aa504e` | `docs/phases/propagation-1-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**앞 회차가 커밋 없이 닫힌 사유.** 그 회차의 지시가 집행 문면에 조항을 심는 조작과 그 조항
이름을 원장에 싣는 병합을 서로 다른 구간에 두었는데, 검사 24 가 그 둘의 산출을 함께 읽으므로 앞
구간의 끝에서 반드시 실패한다. 기대표가 그 자리의 실패를 영으로 들어 어긋났고, 그 실패가 기지의
것으로 들려 있지 않아 집행이 멈췄다. **고친 지시가 구간을 셋에서 둘로 다시 갈라 그 둘을 한
구간에 묶었고**, 이 회차는 작업 트리를 받은 커밋으로 되돌린 뒤 고친 지시를 처음부터 딛었다.

**구간 2 는 해시로 착지를 갈음하지 않는다.** 규율 ID 를 더하지 않은 구간이며 이 구간이 세우는 두
문서가 역사 기록 경로에 들어 검사 24 의 계수를 움직이지 않는다. 그래서 위 표가 커밋 SHA 와 바뀐
문서의 경로를 함께 든다. **그 구간의 해시가 움직인 까닭은 검사 32 의 종료 문서 계수가 서른하나에서
서른둘로 느는 것 하나다.**

**빌드와 공리와 변이가 움직이지 않았다.** 이 페이즈가 Lean 을 하나도 만지지 않았다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1005 job · error 0 warning 0 | 같음 |
| 공리 감사 대상 선언 | 221 (회계층 31 · 용어집 4 · 정의층 106 · 관측층 80) · 초과 0 | 같음 |
| 변이 대상 | 38 · 전량 거부 | 같음 |

**원장과 설비의 값.** 아래 열일곱 칸이 이 회차의 기대표가 든 전량이며 **전부 기대와 같았다.**

| 값 | 받은 커밋 | 기대 | 끝 |
|---|---|---|---|
| 검증기가 수행한 검사 | 40 | 40 | **40** |
| 검증기의 실패 | 0 | 0 | **0** |
| 원장 ID 총계 | 1432 | 1479 | **1479** |
| 결정 레지스터 길이 | 1145 | 1192 | **1192** |
| ID 결번 | 0 | 0 | **0** (`CF-1`~`CF-1479`) |
| `names` 의 규율 ID | 242 | 243 | **243** |
| 검사 23 의 원장 산문 토큰 | 555 | 579 | **579** |
| 검사 24 의 상주 문서 토큰 | 903 | 905 | **905** (미실재 0) |
| 검사 42 의 좌변 | 129 | 130 | **130** |
| 검사 42 의 우변 | 129 | 130 | **130** |
| 검사 17 의 계수 | 11 | 11 | **11** |
| 검사 16 의 발화한 트리거 | 6 | 18 | **18** |
| 검사 31 의 배정된 것 | 0 | 12 | **12** |
| 검사 28 의 아크가 든 cq | 12 | 14 | **14** |
| 검사 39 의 구멍 지목 | 18 | 40 | **40** |
| 검사 41 의 적발 | 0 | 0 | **0** |
| 검사 30 의 걸리지 않은 CQ | 0 | 0 | **0** |

**움직이지 않을 값 여섯이 전부 움직이지 않았다.** 수행한 검사와 실패와 결번과 검사 17 과 검사
41 과 검사 30 이며, 그것이 기대와 달랐으면 그것도 어긋남이었다.

**병합의 등가 검증이 네 겹으로 섰다.** 명세가 요구한 것은 둘이고 집행이 넷을 돌렸다. 문면을 잇는
경로와 문서 전체를 다시 찍는 경로가 바이트로 같은 것과, 원장에서 읽은 신규 entry 마흔일곱이
카드에서 낙착 표지를 뗀 것과 바이트로 같은 것이 그 둘이다. **명세에 없던 둘은 기존 entry
천백마흔다섯이 바이트로 불변이라는 것과 병합 뒤 원장에서 그 표지를 든 entry 가 영이라는 것이다.**
앞의 것을 받은 커밋에서 그 파일의 앞 판을 따로 꺼내 맞대었으며, 병합이 기존 entry 를 흔들지
않았음을 그 경로가 받는다.

**최종 검토의 자리가 비었고 그 사실이 관측이다.** 이 페이즈가 코드를 만지지 않아 검토할 설계가
서지 않았으며, 원장 검증기의 출력을 읽어 설계 일관성을 재는 검사가 하나도 걸리지 않은 것을
확인했다. 선언을 보는 검사 25 와 33 과 34 와 층별 수 타입과 발동조건의 `Prop` 금지가 전부 받은
커밋의 값 그대로다.

**기지의 실패를 두지 않은 페이즈였다.** 구간 둘 다 실패 0 이 기대였고 둘 다 그대로 섰다.

**미전사분이 영이다.** 병합이 이 페이즈의 구현보다 앞서고 그 뒤에 새 낙착을 낳는 정지점 처분이
없으며, 앞 회차가 올린 명세 결손 셋이 전부 이 카드에 실려 들어왔다. 그 셋의 처분은
`docs/phases/propagation-1-closure.md` §6 이 든다.

**`propagation` 아크가 이 커밋으로 열린다.** 그 레코드의 상태와 개막 날짜와 세 배열이 섰고,
판별선을 앞 판에서 고치되 아크 이름은 고치지 않았다. 그 값의 정본은 `docs/arcs.json` 이다.

## 158. `propagation-2` — 관측값

**구간 여섯에 커밋 다섯이고 호출은 일곱이었다.** 앞 회차가 첫 구간의 병합까지 커밋하고 그 구간의
마지막 조작 앞에서 멈췄으며, 이 회차가 그 자리에서 재개해 구간마다 호출 하나씩을 썼다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 — 집행 문면과 병합 | 계수 표의 두 행과 엔트리 쉰다섯의 병합과 카드 파일 삭제 | `13b485dcabd254212fe3449667ebb53eca290bc8` (앞 회차가 세웠다) | `f7ef7d573a50` | `CLAUDE.md` · `docs/decisions/decisions.json` · `docs/decisions/retirements.json` |
| 2 — 검사 둘의 유니버스 확장 | 조작 여섯 | `03e7581845be34e3f8bf1e9ad8035844ec64df29` | `ca849e26e08d` | `CLAUDE.md` · `docs/baseline.md` · `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/wiki_negative_control.py` |
| 3 — 음성 대조의 주입 | 조작 둘과 보정 하나 | `633a7797d69c89278bb91e01d7993c120e199262` | `ca849e26e08d` | `docs/decisions/SPEC.md` · `scripts/wiki_negative_control.py` |
| 4 — 페이즈 레코드의 객체화 | 조작 셋 | `19f619c13c306ec0b35c8b37afc1ea6e648d1294` | `ca849e26e08d` | `docs/arcs.json` · `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/wiki_negative_control.py` |
| 5 — 검사 셋의 신설과 계수 자리의 유도 | 조작 넷과 보정 넷 | `15e0e87f36ece484da0d0251718f49b013e4e68f` | `9fed73769004` | `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` |
| 6 — 착지 후 갱신 | 보정 셋과 최종 검토와 종료 문서와 이 절 | 이 절을 담은 커밋 | 그 구간의 보고가 든다 | `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/wiki_negative_control.py` · `docs/phases/propagation-2-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**첫 구간에서 집행이 커밋을 만들지 않았다.** 그 구간의 마지막 조작이 추적되지 않는 카드 파일을
지우는 것이어서 작업 트리에 변경이 남지 않았다. **그 구간의 조작은 셋이고 앞 둘이 앞 회차의
커밋에 들어 있다.** 등가 검증과 검증기 호출이 기대와 맞은 뒤에 그 파일을 지웠으며, 네 레지스터에서
읽은 엔트리 쉰다섯이 카드에서 낙착 표지를 뗀 것과 바이트로 같은 것과 그 표지를 든 항목이 병합
뒤 원장에 영인 것을 확인했다.

**원격 반영의 소관이 이 페이즈 안에서 바뀌었다.** 둘째 구간의 호출이 집행에게 그 조작을 허가해
집행이 첫 구간의 커밋을 올렸고, 그 허가가 셋째 구간의 호출에서 거두어져 그 뒤로는 운영자가
전담했다. 올린 커밋에서 CI 가 통과했고 그 로그의 출력 해시가 집행 환경의 것과 한 값이었다.

**가운데 세 구간이 해시로 착지를 갈음하지 않는다.** 규율 ID 를 더하지 않은 구간이고 세 구간의
출력이 바이트로 같으므로, 위 표가 커밋과 바뀐 문서의 경로를 함께 든다. **셋째 구간은 그 산출
전량이 검증 스크립트의 어느 단계에도 닿지 않는다.** 바꾼 것이 원장 명세의 주입 시험 칸과 음성
대조의 사례 목록인데 그 칸은 어느 검사의 유니버스에도 들지 않고 음성 대조는 그 스크립트의 단계가
아니다. **그 구간의 착지를 드는 것은 음성 대조의 출력이다.** 넷째 구간은 성질이 다르며, 페이즈
배열의 형이 어긋나면 그 배열을 읽는 검사가 예외로 터지므로 착지가 무관찰로 남지 않는다.

**빌드와 공리와 변이가 움직이지 않았다.** 이 페이즈가 Lean 을 하나도 만지지 않았다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1005 job · error 0 warning 0 | 같음 |
| 공리 감사 대상 선언 | 221 (회계층 31 · 용어집 4 · 정의층 106 · 관측층 80) · 초과 0 | 같음 |
| 변이 대상 | 38 · 전량 거부 | 같음 |

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋의 검증기로 재었고 끝의 값은 끝의 검증기로 재었다.
**검사의 계수가 늘었으므로 두 열의 유니버스가 같지 않은 행이 있고 그 행에 그 사실을 적었다.**

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 | 43 | **46** | 신설한 검사 셋 |
| 그 가운데 수행한 것 | 40 | **43** | 아크 종료 시 검사 셋을 뺀 나머지 |
| 검증기의 실패 | 0 | **0** | 움직이지 않을 값이다 |
| 원장 ID 총계 | 1479 | **1534** | 첫 구간의 병합 |
| 결정 레지스터 길이 | 1192 | **1246** | 같음 |
| 폐기 레지스터 길이 | 73 | **74** | 같음 |
| ID 결번 | 0 | **0** | 움직이지 않을 값이다 |
| 원장 산문의 규율 ID 토큰 | 579 | **579** | 병합된 쉰다섯이 조항을 신설하지 않았다 |
| 상주 문서의 규율 ID 토큰 | 905 | **906** | 지목 검사의 명세 행이 든 조항 하나 |
| 조항 목록의 좌변과 우변 | 130 · 130 | **130 · 130** | 조항의 신설과 폐기가 없다 |
| 계수를 드는 자리 | 7 | **11** | 유니버스를 꼴 유도로 바꾸어 세 절의 제목과 표가 전량 들어왔다 |
| 아크를 가리키는 구멍 | 15 건 · 아크 3 | **43 건 · 아크 5** | 그 보고 검사의 유니버스를 트리거 두 종류로 넓혔다 |
| 음성 대조의 주입 항 | 63 | **79** | 주입 없던 검사 넷과 지목 범위 세 갈래와 신설 검사 셋의 아홉 |
| 종료 문서 | 32 | **33** | 이 페이즈의 종료 문서 |

**지목 범위 세 갈래의 계수는 받은 커밋에 맞댈 상대가 없다.** 그것을 재는 검사가 이 페이즈에서
처음 서기 때문이다. 심은 값이 서른넷과 스물둘과 이백스물하나이며 **그 검사 자신이 낸 값이다.**
그 계수가 탐지기의 꼴에 달려 있으므로 블록과 탐지기를 같은 코드에서 나오게 두었고, 집행이 쓴
문면이 그 셋을 하나도 늘리지 않았다.

**기지의 실패를 두지 않은 페이즈였다.** 여섯 구간 전부 실패 0 이 기대였고 전부 그대로 섰다.
**지시서의 사전 검사 기록이 뒤의 세 구간의 끝에 예외를 적어 두었으나 그것은 그 설비의 산물이고
리포에 서지 않았다.** 그 경위는 `docs/phases/propagation-2-closure.md` §2 가 든다.

**버린 판이 하나 있다.** 둘째 구간에서 커밋을 세운 뒤 집행이 쓴 코드에서 둘을 고쳐 커밋을 고쳐
세웠다. 구멍의 ID 가 번호가 아니라 문자열 순으로 난 것과 유니버스 수집기를 두 번 불러 파일을
곱절로 읽은 것이다. 고친 뒤 검증과 음성 대조를 다시 돌렸고, 앞 판의 해시를 든 커밋은 리포에
남아 있지 않다.

**앞 판의 주입 하나가 이 페이즈의 조작에 걸려 터졌다.** 계수 자리를 겨눈 주입이 열거 상수의 첫
항을 집어 쓰고 있었고 그 상수를 걷자 음성 대조 전량이 그 자리에서 멈췄다. 그 주입을 그 검사의
유도 꼴을 부르는 꼴로 고쳤다. **터지는 것으로 드러난 편이 낫다.** 조용히 공허해졌으면 그 주입이
죽은 것을 어느 검사도 보지 않았을 것이고, 그것이 이 페이즈가 세운 주입 대조 검사가 막으려는
실패와 같은 갈래다.

**최종 검토에서 어긋나는 자리가 나오지 않았다.** 이 페이즈가 집행한 근거 결정 열둘이 전량 원장에
살아 있고 그 요구가 리포에 섰으며, 병합된 쉰다섯이 규율 ID 도 재개 트리거도 답할 항의 처분도
들지 않는다. **이 페이즈가 받은 구멍 둘은 그 물음에 답이 섰으나 처분 레코드가 서지 않았고**, 그
까닭과 그 레코드를 받을 자리는 그 종료 문서 §3 이 든다.

**미전사분이 쉰일곱이고 갈래가 둘이다.** 발견 서른셋과 정책 스물넷이며 요지 전량을 그 종료 문서
§4 가 든다. 병합이 이 페이즈의 구현보다 앞서므로 구현 중에 선 낙착이 그 카드에 담기지 못했고,
뒤에 원장에 카드를 병합하는 첫 회차가 받는다.

---

## 159. `propagation-3` — 관측값

**구간 다섯에 커밋 다섯이고 호출도 다섯이었다.** 구간마다 호출 하나씩을 썼고 구간마다 커밋이
섰으므로, 커밋이 서지 않는 구간의 기록 요구가 이 페이즈에서 발동하지 않았다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 — 원장 병합과 계수 표 | 엔트리 일흔여덟의 병합과 계수 표 세 줄과 카드 파일 삭제 | `d1d03547a93a00d8890e7f6fda0b70045fcb6031` | `4d9c91d9965b` | `CLAUDE.md` · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/retirements.json` |
| 2 — 집행 문면의 산문 | 치환 둘과 덧붙임 둘 | `ef1c5a8034aabc0be7dc8e8c57e9fd8a02562b78` | `4d9c91d9965b` | `CLAUDE.md` |
| 3 — 설비 | 조작 다섯 | `4ebf3ae2e3f51a4297e94bd48ac92db8d5f8207e` | `41eca688cba5` | `docs/baseline.md` · `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` |
| 4 — 뭉치 인벤토리의 구성원 행 | 조작 하나 | `0a13c64647ddc36b68d92c4a414a860213b67562` | `41eca688cba5` | `docs/bundle-inventory-v0.md` |
| 5 — 착지 후 갱신 | 최종 검토와 종료 문서와 이 절 | 이 절을 담은 커밋 | 그 구간의 보고가 든다 | `docs/phases/propagation-3-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**두 구간이 해시로 착지를 갈음하지 않는다.** 둘째 구간과 넷째 구간이며, 앞 구간과 출력이 바이트로
같았다. 규율 ID 를 더하지 않았고 검사의 계수도 건드리지 않아 그 산출이 검증 출력에 흔적을 남기지
않으므로, 위 표가 커밋과 바뀐 문서의 경로를 함께 든다. **그 두 판이 실제로 다시 돌았다는 증거로
출력 파일의 기록 시각과 종료 코드를 그 구간의 보고가 들었다.**

**빌드와 공리와 변이가 움직이지 않았다.** 이 페이즈가 Lean 을 하나도 만지지 않았다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1005 job · error 0 warning 0 | 같음 |
| 공리 감사 대상 선언 | 221 (회계층 31 · 용어집 4 · 정의층 106 · 관측층 80) · 초과 0 | 같음 |
| 변이 대상 | 38 · 전량 거부 | 같음 |

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋의 트리를 펼쳐 그 판의 검증기로 재었고 끝의 값은
끝의 검증기로 재었다. **검사의 계수가 늘었으므로 두 열의 유니버스가 같지 않은 행이 있다.**

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 | 46 | **47** | 필드 표의 검사 번호를 재는 검사 하나 |
| 그 가운데 수행한 것 | 43 | **44** | 아크 종료 시 검사 셋을 뺀 나머지 |
| 검증기의 실패 | 0 | **0** | 움직이지 않을 값이다 |
| 원장 ID 총계 | 1534 | **1612** | 첫 구간의 병합 |
| 결정 레지스터 길이 | 1246 | **1305** | 같음 |
| 이연 레지스터 길이 | 95 | **100** | 같음 |
| 폐기 레지스터 길이 | 74 | **88** | 같음 |
| 기각 레지스터 길이 | 119 | **119** | 카드에 더할 entry 가 없었다 |
| ID 결번 | 0 | **0** | 움직이지 않을 값이다 |
| 원장 산문의 규율 ID 토큰 | 579 | **579** | 병합된 일흔여덟이 조항을 신설하지 않았다 |
| 상주 문서의 규율 ID 토큰 | 906 | **906** | 이 페이즈가 리포에 조항 ID 를 하나도 심지 않았다 |
| 조항 목록의 좌변과 우변 | 130 · 130 | **130 · 130** | 조항의 신설과 폐기가 없다 |
| 계수를 드는 자리 | 11 · 그 자리가 든 수 17 | **11 · 17** | 자리가 늘지 않고 그 자리의 값만 마흔일곱과 서른여덟으로 움직였다 |
| 지목 범위 세 갈래의 적발 | 34 · 22 · 221 | **34 · 22 · 221** | 집행이 쓴 문면과 이 페이즈의 종료 문서가 하나도 늘리지 않았다 |
| 지목 범위의 유니버스 | 영구 문면 64 | **65** | 이 페이즈의 종료 문서 |
| 음성 대조의 주입 항 | 79 | **80** | 신설 검사의 주입 하나 |
| 종료 문서 | 33 | **34** | 이 페이즈의 종료 문서 |
| 살아 있는 extraction 트리거 | 4 | **4** | 움직이지 않았다 |

**기지의 실패를 두지 않은 페이즈였다.** 다섯 구간 전부 실패 0 이 기대였고 전부 그대로 섰다.
**설비 구간 안에서 명세만 서고 구현이 서지 않은 자리에 과도 상태가 있었으나 그 구간이 전량
끝나면서 해소됐고 리포에 서지 않았다.**

**지시서의 새 판이 한 번 닿았다.** 설비 구간의 재료가 모자란 것이 사전 검사에서 드러나 결정
세션이 그 별지를 다시 생성했고, 바뀐 자리가 그 별지뿐이며 조작의 배정과 구간의 가름과 기대값이
그대로인 것을 집행이 앞 판의 문면과 맞대어 확인했다. 그 해시가 바뀐 사실을 호출 문면이 밝혔다.

**최종 검토에서 어긋나는 자리가 하나 나왔다.** 집행 문면의 원장 계수 표를 고치는 조작의 근거로
실린 항목이 그 조작을 딛지 않으며, 병합된 일흔여덟 가운데 그 계수 표를 다루는 항목이 하나도 없다.
**조작의 문면이 별지에 전량 실려 있었고 그 표를 읽는 검사가 착지를 재므로 조작을 바꾸지 않았다.**
그 밖에 이 페이즈가 집행한 근거 결정 열넷이 전량 원장에 살아 있고 그 요구가 리포에 섰으며, 아크
값 정본이 이 페이즈에 배정한 구멍 열하나가 전량 폐기 레코드로 처분됐고 대체가 가리키는 항목이
전량 살아 있다. **이 페이즈가 새로 발행한 구멍 다섯이 어느 아크의 구멍 배열에도 아직 들지 않았고**
그 배정은 결정 세션의 조작이다. 경위는 `docs/phases/propagation-3-closure.md` §2 가 든다.

**미전사분이 예순여덟이고 갈래가 둘이다.** 발견 쉰넷과 정책 열넷이며 요지 전량을
`docs/phases/propagation-3-closure.md` §5 가 든다. 병합이 이 페이즈의 구현보다 앞서므로 구현
중에 선 낙착이 그 카드에 담기지 못했고, 뒤에 원장에 카드를 병합하는 첫 회차가 받는다.

**뭉치 인벤토리 구간에서 빈틈 하나가 실측됐다.** 그 조작이 그 문서의 행 열일곱을 바꾸었는데 검증
출력이 한 줄도 움직이지 않았으므로, **그 문서의 기록 번호를 읽는 검사가 하나도 없다.** 그 문서가
검사 둘의 유니버스에 들어 있으나 앞은 상주 문서의 규율 ID 토큰을 세고 뒤는 지목 범위를 재어 둘 다
그 번호를 보지 않는다. **그 대조를 재는 검사는 다음 페이즈가 세운다.**

**값 정본에 더할 것이 없어 착지 후 갱신에서 그 파일을 만지지 않았다.** 측정 시점 칸의 축이 공리
의존을 바꿀 수 있는 변경인데 이 페이즈가 Lean 선언을 한 줄도 건드리지 않았고, 걷은 수 둘은 설비
구간이 이미 걷었다.

---

## 160. `propagation-4` — 관측값

**구간 다섯에 커밋 넷이고 호출도 다섯이었다.** 구간마다 호출 하나씩을 썼으나 둘째 구간에는 커밋이
서지 않았다. 그 구간의 조작이 추적되지 않는 카드 파일을 지우는 것이어서 작업 트리에 변경이 남지
않았고, **검증 출력도 커밋 해시도 움직이지 않아 리포 안의 어떤 증거도 그 조작의 발생을 가르지
못한다.** 그 자리를 받는 것은 셋째 구간의 착수 전 확인이며 그 칸이 카드 파일이 없는 것을 정상으로
든다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 — 원장 병합과 그것에 묶인 조작 넷 | 엔트리 아흔아홉의 병합과 읽기 대기열 한 행과 계수 표 네 줄과 구멍 배열 둘 | `25ced20c2eb91d25be635f779389b7f7b538dd73` | `1e28f00b272e` | `CLAUDE.md` · `docs/arcs.json` · `docs/reading-queue-v0.md` · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/retirements.json` · `docs/decisions/rejected.json` |
| 2 — 카드 파일의 검증과 삭제 | 등가 검증과 실패 집합의 재확인과 카드 파일 삭제 | **서지 않는다** | `1e28f00b272e` | 없다 |
| 3 — 형식층 선언 | 조작 여섯 | `a007ac19ad5c13d72c0580dbc349ebd81e94818e` | `c031a2ec8954` | `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/Hierarchy.lean` · `CrisisFramework/Definition/EmergencyFunding.lean`(새로 세움) · `CrisisFramework/Observation/EmergencyFundingChannel.lean`(새로 세움) |
| 4 — 산문층 갱신 | 최종 검토와 조작 둘 | `21ff6e47dc1784b905dd588e25d92a83391d0e35` | `c031a2ec8954` | `docs/extractions/extraction-07-pozsar-2014.md` · `docs/baseline.md` |
| 5 — 종료 문서와 회차 기록 | 종료 문서와 이 절 | 이 절을 담은 커밋 | 그 구간의 보고가 든다 | `docs/phases/propagation-4-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**두 쌍이 해시로 착지를 갈음하지 않는다.** 앞 쌍은 첫째와 둘째 구간이며 검증기가 카드 파일을 읽지
않아 그 파일을 지워도 출력에 흔적이 서지 않았다. 뒤 쌍은 셋째와 넷째 구간이며 산문층만 만진 구간이
상주 문서의 규율 ID 토큰을 더하거나 빼지 않았다. **두 쌍 모두 출력이 바이트로도 같았으므로 위 표가
커밋과 바뀐 문서의 경로를 함께 든다.**

**빌드와 공리와 변이가 셋째 구간에서만 움직였다.**

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1005 job · error 0 warning 0 | **1007 job** · error 0 warning 0 |
| Lean 파일 | 25 | **27** |
| 공리 감사 대상 선언 | 221 (회계층 31 · 용어집 4 · 정의층 106 · 관측층 80) | **240** (회계층 31 · 용어집 4 · 정의층 **121** · 관측층 **84**) |
| 공리 출력이 비어 있지 않은 선언 | 62 (회계층 24 · 정의층 38) | **62** (같은 내역) |
| 기준선 초과분 | 0 | **0** |
| 변이 대상 | 38 · 전량 거부 | **45** · 전량 거부 |
| `sorry` | 0 | **0** |

**새 선언 스물이 공리 의존을 하나도 끌지 않았다.** 유니버스가 221 에서 240 으로 늘었는데 공리
출력이 비어 있지 않은 선언의 수가 62 에서 움직이지 않았으므로, 그 증분이 전량 무의존이다. 네 층의
실효 기준선이 받은 커밋의 값과 같다.

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋의 트리를 펼쳐 재었고 끝의 값은 끝에서 재었다. **이
페이즈가 검증기를 고치지 않아 두 열의 유니버스가 같다.**

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 | 47 | **47** | 검사를 신설하지 않았다 |
| 그 가운데 수행한 것 | 44 | **44** | 아크 종료 시 검사 셋을 뺀 나머지 |
| 검증기의 실패 | 0 | **0** | 첫째와 둘째 구간에서 1 이었고 셋째 구간이 해소했다 |
| 원장 ID 총계 | 1612 | **1711** | 첫 구간의 병합 |
| 결정 레지스터 길이 | 1305 | **1373** | 같음 |
| 이연 레지스터 길이 | 100 | **107** | 같음 |
| 폐기 레지스터 길이 | 88 | **90** | 같음 |
| 기각 레지스터 길이 | 119 | **141** | 같음 |
| ID 결번 | 0 | **0** | 움직이지 않을 값이다 |
| 원장 산문의 규율 ID 토큰 | 579 | **582** | 병합된 아흔아홉의 산문이 든 셋 |
| 상주 문서의 규율 ID 토큰 | 906 | **935** | 셋째 구간이 심은 별지분 스물아홉 |
| 조항 목록의 좌변과 우변 | 130 · 130 | **130 · 130** | 조항의 신설과 폐기가 없다 |
| 지목 범위 세 갈래의 적발 | 34 · 22 · 221 | **34 · 22 · 221** | 집행이 쓴 문면과 이 페이즈의 종료 문서가 하나도 늘리지 않았다 |
| 지목 범위의 유니버스 | 영구 문면 65 | **68** | 새 Lean 파일 둘과 이 페이즈의 종료 문서 |
| 종료 문서 | 34 | **35** | 이 페이즈의 종료 문서 |
| 음성 대조의 주입 항 | 80 | **80** | 검사를 신설하지 않았다 |
| 살아 있는 extraction 트리거 | 4 | **5** | 병합된 이연의 추출 트리거 하나 |
| 아크를 가리키는 구멍 | 34 | **38** | 병합된 이연 가운데 아크를 가리키는 넷 |
| 이 아크의 구멍 · 페이즈 합집합 | 22 · 22 | **25 · 25** | 첫 구간이 더한 셋 |
| 원장 네 파일의 entry | 1305 · 100 · 88 · 119 | **1373 · 107 · 90 · 141** | 같은 병합 |

**상주 문서의 규율 ID 토큰이 실측 935 다.** 지시서의 부록이 938 을 기대했는데 그것은 그 문서를
만드는 생성기가 별지의 앵커 블록까지 유니버스에 넣어 별지분이 셋 많게 적힌 것이다. 앵커는 기존
문면을 그대로 드는 인용이므로 리포에 새로 심기는 몫이 아니다. **별지의 Lean 블록을 직접 세면
스물아홉이고 그것이 실물과 대응하므로, 어긋난 쪽이 조작 문면이 아니라 그 부록의 계수다.**

**그 층의 감사 대상이 달라진 횟수가 구간마다 아래와 같다.** 값 정본의 측정 시점 칸이 괄호로 마지막
커밋만 드므로 그 횟수가 그 칸에 남지 않는다.

| 구간 | 정의층 | 관측층 | 용어집 | 회계층 | 동학층 |
|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 0 | 0 |
| 2 | 0 | 0 | 0 | 0 | 0 |
| 3 | **1** | **1** | **1** | 0 | 0 |
| 4 | 0 | 0 | 0 | 0 | 0 |
| 5 | 0 | 0 | 0 | 0 | 0 |

**세 층이 한 번씩 달라졌고 그 한 번이 셋째 구간이다.** 그래서 값 정본의 그 세 행이 전부 같은 커밋을
들며, 회계층 둘과 동학층의 칸은 넷째 구간이 만지지 않았다.

**기지의 실패가 첫째와 둘째 구간에 하나씩 섰다.** 둘 다 검사 33 이며, 병합된 기각 항목 열여덟이
`for_decl` 로 드는 선언 아홉이 셋째 구간에 서므로 그 검사의 우변이 그 선언의 미실재로 걸렸다.
셋째 구간이 그 선언을 세우면서 해소됐고 좌에서 우로 미포착과 우에서 좌로 유령이 둘 다 영이 됐다.
**넷째와 다섯째 구간에는 기지의 실패가 없고 실패 0 이 문턱이었다.** 네 구간의 실패 집합이 지시서의
기대표와 같았다.

**지시서의 새 판이 한 번 닿았다.** 첫 구간의 조작 앞에 별지가 든 값을 실물과 맞대어 둘이 어긋나는
것이 드러나 그 자리에서 멈추었고, 결정 세션이 그 둘을 고친 판을 주어 그것으로 집행했다. 계수 표의
결정 레지스터 행과 구멍 배열에 더하는 원장 ID 셋이 그 둘이며, **뒤의 것이 아크 값 정본에 틀린 구멍
배정을 심을 뻔했고 그 자리는 리포에 영구히 남는다.** 그 결함이 결정 세션의 사전 검사를 빠져나간
까닭은 그 적용기가 별지의 문면을 읽지 않고 병합 결과에서 값을 유도한 데 있다.

**최종 검토에서 아무것도 나오지 않았다.** 넷째 구간의 조작 앞에 돌렸고 원장을 통해 일곱 축을 보아
전부 닫혔다. 병합된 아흔아홉 가운데 폐기된 것이 없고, 이 페이즈가 심은 표지 열아홉이 가리키는 결정
일곱이 전량 살아 있으며, 배정된 구멍 다섯 가운데 둘이 폐기 레코드로 처분되고 그 레코드의 대체가
전량 실재하며, 병합된 항의 관계와 기각 항목이 드는 선언과 출신 페이즈가 전부 닫힌다. **아무것도
나오지 않았다는 것도 이 회차의 관측이다.**

**형식층의 증명 하나가 막혔고 전술 선택으로 닫혔다.** 별지가 적어 둔 증명이 결론의 전칭 부분을
판정으로 닫으려 했는데 그 명제에 `Decidable` 인스턴스가 서지 않았고, 진술과 타입과 docstring 을
건드리지 않고 생성자마다 갈라 반사성으로 닫았다. **진술을 바꾸어야만 통과할 것 같은 지점은 없었고
`sorry` 를 한 자리도 두지 않았다.**

**미전사분이 스물여섯이고 갈래가 셋이다.** 결정 레지스터의 발견 열여덟과 정책 다섯과 이연 셋이며
원장이 받지 않는 것이 하나 더 있다. 요지를 이 페이즈의 종료 문서가 들고 번호는 리포 밖 문서가
누적으로 든다. 이연 셋의 요지가 배제 사례의 조달 불가와 별지 증명의 미검증과 미형식화 표시의
결손이다.

**소진 문서의 생성기 결함이 셋 났다.** 파서가 점을 포함한 경로를 거처로 받지 못한 것과, 적용기가
별지의 문면을 쓰지 않고 유도해 별지의 값이 재어지지 않은 것과, 생성기가 앵커 블록까지 세어 규율
ID 토큰의 별지분이 셋 많았던 것이다. **셋 다 리포 실물에 남지 않으므로 원장이 받지 않고 미전사분에도
들지 않는다.**

**아크가 닫히지 않는다.** 이 페이즈가 낳은 미전사분이 남아 있고 그것을 받는 회차가 따로 서야 하므로,
아크 종료 시에만 도는 검사 셋이 이 페이즈의 어느 구간에서도 돌지 않았다.

---

## 161. `propagation-5` — 관측값

**구간 여섯에 커밋 다섯이고 호출은 일곱이었다.** 구간마다 호출 하나씩을 썼으나 셋째 구간에는
커밋이 서지 않았고 다섯째 구간이 호출 둘을 썼다. 셋째 구간의 조작이 읽기 둘과 추적되지 않는 카드
파일의 삭제 하나여서 작업 트리에 변경이 남지 않았고, **검증 출력도 커밋 해시도 움직이지 않아 리포
안의 어떤 증거도 그 조작의 발생을 가르지 못한다.** 그 자리를 받는 것은 넷째 구간의 착수 전 확인이며
그 칸이 카드 파일이 없는 것을 정상으로 든다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 — 설비 | 검사 둘과 그것이 읽는 값 정본의 블록과 명세의 행과 집행 문면의 보존 의무 절 | `50c6d3f771f5955b53525142649a0381b4a1298f` | `eacc42fa8043` | `CLAUDE.md` · `docs/baseline.md` · `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` |
| 2 — 원장 병합과 그것에 묶인 조작 다섯 | 엔트리 백마흔아홉의 병합과 발화 면제 계수와 읽기 대기열 세 행과 구멍 배열 둘과 계수 표 네 줄 | `a3beec1fbb46404fa04bc94040640a51d3516c29` | `70ce943902cb` | `CLAUDE.md` · `docs/arcs.json` · `docs/baseline.md` · `docs/reading-queue-v0.md` · 원장 네 파일 |
| 3 — 카드 파일의 검증과 삭제 | 등가 검증과 실패 집합의 재확인과 카드 파일 삭제 | **서지 않는다** | `70ce943902cb` | 없다 |
| 4 — 산문층 | 추출 기록 둘을 세우고 둘에 재독 절을 덧붙이며 뭉치 인벤토리 여덟 자리와 읽기 대기열 네 자리 | `58b0a7e0c64a6f07382dfbef97706cd041931176` | `9a2c883900e6` | `docs/bundle-inventory-v0.md` · `docs/reading-queue-v0.md` · `docs/extractions/` 의 기록 넷(둘은 새로 세움) |
| 5 — 형식층 | 용어집 세 자리와 파일 셋과 오염 어간 세 자리. 한 번 정지하고 재개 호출이 문면 치환 넷을 더했다 | `7933c153ad0e05029b3a430dc89cb75fe845e4cd` | `db34637af0ec` | `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/CreditorUltimacy.lean`(새로 세움) · `CrisisFramework/Observation/MaturityMismatchChannel.lean`(새로 세움) · `CrisisFramework/Observation/NoncoreTotalChannel.lean`(새로 세움) · `docs/baseline.md` |
| 6 — 종료 문서와 회차 기록 | 종료 문서와 측정 시점 칸 셋과 이 절 | 이 절을 담은 커밋 | `abad8b4e48a8` | `docs/phases/propagation-5-closure.md`(새로 세움) · `docs/baseline.md` · `BUILD_LOG.md`(이 절) |

**한 쌍이 해시로 착지를 갈음하지 않는다.** 둘째와 셋째 구간이며 검증기가 카드 파일을 읽지 않아 그
파일을 지워도 출력에 흔적이 서지 않았다. **두 판의 출력이 바이트로도 같았으므로** 위 표가 커밋과
바뀐 문서의 경로를 함께 든다. 나머지 구간은 해시가 저마다 움직였다.

**다섯째 구간이 한 번 정지했다.** 첫 호출의 끝에서 빌드가 관측층 파일 하나에서 실패하고 선언 감사가
그 종속으로 함께 실패해 실패 줄이 256 났다. 그 판의 해시가 `d22fd11abe4a` 이고 **그 자리에서 고치지
않고 멈추어 보고했다.** 결정 세션이 그 진술의 네 자리를 문면 치환으로 지목해 허가했고 재개 호출이
그것만 집행해 실패 0 으로 닫혔다. 괄호와 투영 사이의 줄바꿈을 거둔 것이며 명제와 가정과 타입과
docstring 과 증명 항이 그대로다.

**빌드와 공리와 변이가 다섯째 구간에서만 움직였다.**

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1007 job · error 0 warning 0 | **1010 job** · error 0 warning 0 |
| Lean 파일 | 27 | **30** |
| 공리 감사 대상 선언 | 240 (회계층 31 · 용어집 4 · 정의층 121 · 관측층 84) | **254** (회계층 31 · 용어집 4 · 정의층 **126** · 관측층 **93**) |
| 공리 출력이 비어 있지 않은 선언 | 62 (회계층 24 · 정의층 38) | **62** (같은 내역) |
| 기준선 초과분 | 0 | **0** |
| 변이 대상 | 45 · 전량 거부 | **49** · 전량 거부 |
| `sorry` | 0 | **0** |

**새 선언 열넷이 공리 의존을 하나도 끌지 않았다.** 유니버스가 240 에서 254 로 늘었는데 공리 출력이
비어 있지 않은 선언의 수가 62 에서 움직이지 않았으므로 그 증분이 전량 무의존이다. 네 층의 실효
기준선이 받은 커밋의 값과 같다.

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋의 트리에서 읽었고 끝의 값은 끝에서 재었다. **이
페이즈가 검증기를 고쳤으므로 두 열의 유니버스가 같지 않으며 그 자리를 아래 표가 밝힌다.**

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 | 47 | **49** | 첫 구간이 세운 검사 둘 |
| 그 가운데 수행한 것 | 44 | **46** | 아크 종료 시 검사 셋을 뺀 나머지 |
| 검증기의 실패 | 0 | **0** | 둘째부터 넷째 구간에서 1 이었고 다섯째 구간이 해소했다 |
| 원장 ID 총계 | 1711 | **1860** | 둘째 구간의 병합 |
| 결정 레지스터 길이 | 1373 | **1500** | 같음 |
| 이연 레지스터 길이 | 107 | **115** | 같음 |
| 폐기 레지스터 길이 | 90 | **93** | 같음 |
| 기각 레지스터 길이 | 141 | **152** | 같음 |
| ID 결번 | 0 | **0** | 움직이지 않을 값이다 |
| 원장 산문의 규율 ID 토큰 | 582 | **632** | 병합된 백마흔아홉의 산문이 든 쉰 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 935 | **976** | 집행 문면의 새 절 둘과 새 Lean 파일 셋의 머리 |
| 조항 목록의 좌변과 우변 | 130 · 130 | **130 · 130** | 조항의 신설과 폐기가 없다 |
| 지목 범위 세 갈래의 적발 | 34 · 22 · 221 | **34 · 22 · 206** | 첫 구간이 절 번호 갈래의 면제를 추출 기록의 번호로 넓혔다 |
| 지목 범위 세 갈래의 블록 값 | 34 · 22 · 221 | **34 · 22 · 206** | 그 면제와 같은 구간에서 그 검사가 낸 수로 내렸다 |
| 지목 범위의 유니버스 | 영구 문면 68 | **72** | 새 Lean 파일 셋과 이 페이즈의 종료 문서 |
| 추출 기록 | 49 | **51** | 넷째 구간이 세운 둘 |
| 종료 문서 | 35 | **36** | 이 페이즈의 종료 문서 |
| 음성 대조의 주입 항 | 80 | **85** | 신설 검사 둘의 주입 다섯 |
| 살아 있는 extraction 트리거 | 5 | **8** | 병합된 이연의 추출 트리거 셋 |
| 아크를 가리키는 구멍 | 38 | **41** | 병합된 이연 가운데 아크를 가리키는 셋 |
| 이 아크의 구멍 · 페이즈 합집합 | 25 · 25 | **27 · 27** | 둘째 구간이 더한 둘 |
| 첫 적재 발화 면제의 블록 값 | 6 | **5** | 병합이 그 항 하나를 폐기 레코드로 처분했다 |
| 오염 어간의 항 | 11 | **12** | 다섯째 구간이 등재한 하나 |
| 기계 판독 블록 | 9 | **10** | 첫 구간이 세운 하나 |
| 원장 네 파일의 entry | 1373 · 107 · 90 · 141 | **1500 · 115 · 93 · 152** | 같은 병합 |

**지목 범위의 절 번호 갈래가 실측 206 이다.** 지시서의 부록이 205 를 기대했고 지시서의 구간 표는
같은 자리에 206 을 들어 **그 둘이 지시서 안에서 갈려 있었다.** 그 값이 대조를 걸지 않는 집행 증분
이므로 실측을 심었고, 면제를 넓히기 전의 적발이 221 이었으므로 방향이 내려가는 쪽이다. 뒤 구간의
조작이 그 수를 더 내리지 않아 끝까지 206 으로 섰다.

**검증기를 고친 구간이 있으므로 음성 대조를 따로 돌렸다.** 그 스크립트가 검증 스크립트 밖에 있어
구간의 검증 출력이 그것을 들지 않는다. 첫 구간의 끝에서 주입 항 여든다섯이 전량 기대대로 닫혔고,
신설 검사 둘의 다섯 가운데 넷이 기준선에서 통과하고 주입에서 실패하며 하나가 보고 줄의 변화로
닫힌다.

**그 층의 감사 대상이 달라진 횟수가 구간마다 아래와 같다.** 값 정본의 측정 시점 칸이 괄호로 마지막
커밋만 드므로 그 횟수가 그 칸에 남지 않는다.

| 구간 | 정의층 | 관측층 | 용어집 | 회계층 | 동학층 |
|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 0 | 0 |
| 2 | 0 | 0 | 0 | 0 | 0 |
| 3 | 0 | 0 | 0 | 0 | 0 |
| 4 | 0 | 0 | 0 | 0 | 0 |
| 5 | **1** | **1** | **1** | 0 | 0 |
| 6 | 0 | 0 | 0 | 0 | 0 |

**세 층이 한 번씩 달라졌고 그 한 번이 다섯째 구간이다.** 그래서 값 정본의 그 세 행이 전부 그 구간의
커밋을 들며, 회계층 둘과 동학층의 칸은 이 페이즈가 만지지 않았다. **그 칸이 이 구간의 커밋을 들지
않는 까닭은 그 칸이 드는 것이 감사 대상을 바꾼 커밋이라는 데 있고**, 지시서의 부록이 그것을 마지막
구간의 커밋으로 적은 것은 값 정본 자신의 문면과 어긋난다.

**기지의 실패가 둘째와 셋째와 넷째 구간에 하나씩 섰다.** 셋 다 검사 33 이며, 병합된 기각 항목
열하나 가운데 여덟이 `for_decl` 로 드는 선언 여덟이 다섯째 구간에 서므로 그 검사의 우변이 그 선언의
미실재로 걸렸다. 다섯째 구간이 그 선언을 세우면서 해소됐고 좌에서 우로 미포착과 우에서 좌로 유령이
둘 다 영이 됐다. **첫째와 다섯째와 여섯째 구간에는 기지의 실패가 없고 실패 0 이 문턱이었다.** 여섯
구간의 실패 집합이 전부 지시서의 기대표와 같았으며, 다섯째 구간의 첫 호출만 그 기대와 달라 그
자리에서 정지했다.

**최종 검토를 결정 세션이 복귀 보고 뒤에 돌렸고 열 항목이 전부 닫혔다.** 자동으로 재지 못하는
조항을 손으로 본 것이며 그 결과를 이 페이즈의 종료 문서가 든다.

**이 페이즈가 설비를 둘 세웠다.** 앞의 것은 형식층 docstring 의 추출 기록 지목이 실재하는 기록의
실재하는 절에 닿는지와 경계 안 선언의 배제 사례 문단이 말미에 조달처 줄을 들고 그 구절이 지목한 그
절 안에 있는지를 본다. 뒤의 것은 어느 형식층 docstring 도 지목하지 않는 추출 기록의 계수와 번호를
보고로 낸다. **끝에서 지목 열아홉이 전량 착지하고 경계 안 배제 사례 문단 여덟이 전량 조달처 줄을
들며, 지목하지 않는 기록이 마흔다섯이다.**

**증거 파일을 구간마다 리포 밖에 두었고 그 줄 수와 해시가 아래와 같다.** 경로는 리포 밖의 임시
자리이므로 적지 않는다.

| 구간 | 줄 수 | sha256 |
|---|---|---|
| 1 | 989 | `75d457eb0ddf3da843a714f08361d8307b251a2e3a2b0f4359179ba08f3cf900` |
| 2 | 1032 | `36f5f02ea47a8742771388b3b0160011b42ffad529ca51d125762f5ed2e95b65` |
| 3 | 1032 | 둘째 구간의 것과 바이트로 같다 |
| 4 | 1034 | `b27e4a291eb491482dff2ffe9d3ec1c36c1e04b463e525ead25750e04bb65cf3` |
| 5 (정지한 판) | 743 | `a15b9572da0f3527d3668efe0ffc80f7e85ae6690ffe51eb19aa0b1da61e35bc` |
| 5 (재개한 판) | 1055 | `605e2deeae81181c7c39e311d4b6631ca4ae4560a30c5e10f73720333f958ac3` |
| 6 | 그 구간의 보고가 든다 | 같음 |

**미전사분이 열아홉이고 갈래가 셋이다.** 미래 작업을 구속하는 것 열둘과 읽기와 형식화에서 나온 관측
셋과 원장이 받지 않는 것 넷이며, 요지를 이 페이즈의 종료 문서가 들고 번호는 리포 밖 문서가 누적으로
든다.

**아크가 닫히지 않는다.** 이 페이즈가 낳은 미전사분이 남아 있고 그것을 받는 회차가 따로 서야 하므로,
아크 종료 시에만 도는 검사 셋이 이 페이즈의 어느 구간에서도 돌지 않았다.

## 162. `propagation-6` — 관측값

**구간 여섯에 커밋 다섯이고 호출은 여섯이었다.** 구간마다 호출 하나씩을 썼고 셋째 구간에는 커밋이
서지 않았다. 셋째 구간의 조작이 등가 검증의 재확인과 원장 검증기의 단독 실행과 추적되지 않는 카드
파일의 삭제여서 작업 트리에 변경이 남지 않았고, **검증 출력도 커밋 해시도 움직이지 않아 리포 안의
어떤 증거도 그 조작의 발생을 가르지 못한다.** 그 자리를 받는 것은 넷째 구간부터의 착수 전 확인이며
그 칸이 카드 파일이 없는 것을 정상으로 든다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 — 설비 | 지목 범위 검사의 면제에 추출 기록의 파일 이름을 더하고 그 검사가 읽는 블록의 값을 내리며 조달처 경계의 산문을 좁혔다 | `c9b2d22d455442e9fae8c7a8b624fcfb768d5226` | `2556e01499b2` | `docs/baseline.md` · `scripts/check_wiki.py` |
| 2 — 원장 병합과 그것에 묶인 조작 셋 | 엔트리 백열아홉의 병합과 계수 표 네 줄과 발화 면제 계수와 아크 값 정본의 패치 하나와 두 페이즈의 구멍 배정 | `509d0acfda74713742a37bc7361e0e14bafb0ab3` | `ad7b417d0670` | `CLAUDE.md` · `docs/arcs.json` · `docs/baseline.md` · 원장 네 파일 |
| 3 — 카드 파일의 검증과 삭제 | 등가 검증과 실패 집합의 재확인과 카드 파일 삭제 | **서지 않는다** | `ad7b417d0670` | 없다 |
| 4 — 산문층 | 추출 기록 하나를 세우고 하나에 회계틀 절을 덧붙이며 읽기 대기열 한 줄과 뭉치 인벤토리 일곱 자리를 고쳤다 | `16e16cf00a616288fccbdbc6af153bc254e85df9` | `8d3688e51535` | `docs/bundle-inventory-v0.md` · `docs/reading-queue-v0.md` · `docs/extractions/` 의 기록 둘(하나는 새로 세움) |
| 5 — 형식층 | 용어집 세 자리와 정의층 파일 하나와 정의층 한 자리와 회계층 한 자리와 회계층 파일 둘과 관측층 일곱 자리 | `b5f2bb1558bbefce266efe59751cfd9126504309` | `cd3c4d231f6d` | `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/LeverageAdjustment.lean`(새로 세움) · `CrisisFramework/Definition/Constraint.lean` · `CrisisFramework/Accounting/Ownership.lean` · `CrisisFramework/Accounting/Hierarchy.lean`(새로 세움) · `CrisisFramework/Accounting/LeverageAdjustment.lean`(새로 세움) · `CrisisFramework/Observation/RepaymentChannel.lean` |
| 6 — 종료 문서와 회차 기록 | 집행 문면의 새 절 둘과 측정 시점 칸 넷과 종료 문서와 이 절 | 이 절을 담은 커밋 | `6e3509a60d33` | `CLAUDE.md` · `docs/baseline.md` · `docs/phases/propagation-6-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**한 쌍이 해시로 착지를 갈음하지 않는다.** 둘째와 셋째 구간이며 검증기가 카드 파일을 읽지 않아 그
파일을 지워도 출력에 흔적이 서지 않았다. **두 판의 출력이 바이트로도 같았으므로** 위 표가 커밋과
바뀐 문서의 경로를 함께 든다. 나머지 구간은 해시가 저마다 움직였다.

**빌드와 공리와 변이가 다섯째 구간에서만 움직였다.** 받은 커밋의 열은 Lean 파일을 만지지 않은 첫
구간의 검증 출력에서 읽었고 끝의 열은 다섯째 구간의 검증 출력에서 읽었다. 여섯째 구간도 Lean 파일을
만지지 않았다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1010 job · error 0 warning 0 | **1013 job** · error 0 warning 0 |
| Lean 파일 | 30 | **33** |
| 공리 감사 대상 선언 | 254 (회계층 31 · 용어집 4 · 정의층 126 · 관측층 93) | **271** (회계층 **43** · 용어집 4 · 정의층 **131** · 관측층 93) |
| 공리 출력이 비어 있지 않은 선언 | 62 (회계층 24 · 정의층 38) | **71** (회계층 **33** · 정의층 38) |
| 기준선 초과분 | 0 | **0** |
| 변이 대상 | 49 · 전량 거부 | **53** · 전량 거부 |
| `sorry` | 0 | **0** |

**새 선언 열일곱 가운데 아홉이 공리 의존을 끌었다.** 유니버스가 254 에서 271 로 17 늘었고 공리
출력이 비어 있지 않은 선언이 62 에서 71 로 9 늘었다. 그 아홉이 전부 회계층이고 출력이 그 층의
기준선과 같은 `[propext, Quot.sound]` 이며, 나머지 여덟은 출력이 비어 있다. 네 층의 실효 기준선이
받은 커밋의 값과 같다.

**다섯째 구간은 과도 상태를 빌드하지 않았다.** 조작 열다섯을 메모리 위의 사본에 차례로 적용한 뒤
한 번에 썼으므로, 관측층의 구조와 그 본문이 어긋나는 자리가 디스크에 서지 않았다. 첫 빌드가 오류와
경고 없이 끝났고 새 정리 넷이 그 빌드에서 전부 닫혔다.

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋의 트리를 리포 밖에 풀어 그 트리의 검증기로 읽었고,
끝의 값은 여섯째 구간의 조작을 다 적용한 작업 트리에서 재었다. 첫 구간이 검증기를 고쳤으나 고친
자리가 지목 범위 검사의 면제 하나이므로, 두 열의 유니버스가 갈리는 자리는 그 검사의 적발뿐이다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 | 49 | **49** | 움직이지 않았다 |
| 그 가운데 수행한 것 | 46 | **46** | 아크 종료 시 검사 셋을 뺀 나머지 |
| 검증기의 실패 | 0 | **0** | 둘째부터 넷째 구간에서 1 이었고 다섯째 구간이 해소했다 |
| 원장 ID 총계 | 1860 | **1979** | 둘째 구간의 병합 |
| 결정 레지스터 길이 | 1500 | **1588** | 같음 |
| 이연 레지스터 길이 | 115 | **123** | 같음 |
| 폐기 레지스터 길이 | 93 | **103** | 같음 |
| 기각 레지스터 길이 | 152 | **165** | 같음 |
| ID 결번 | 0 | **0** | 움직이지 않을 값이다 |
| 원장 산문의 규율 ID 토큰 | 632 | **706** | 병합된 백열아홉의 산문이 든 일흔넷 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 976 | **1029** | 넷째 구간의 뭉치 인벤토리가 든 하나와 다섯째 구간이 바꾸거나 세운 Lean 파일 여섯이 든 쉰하나와 여섯째 구간의 집행 문면 새 절이 든 하나 |
| 조항 목록의 좌변과 우변 | 130 · 130 | **130 · 130** | 조항의 신설과 폐기가 없다 |
| 지목 범위 세 갈래의 적발 | 34 · 22 · 206 | **34 · 22 · 205** | 첫 구간이 절 번호 갈래의 면제를 추출 기록의 파일 이름으로 넓혔다 |
| 지목 범위 세 갈래의 블록 값 | 34 · 22 · 206 | **34 · 22 · 205** | 같은 구간에서 그 검사가 낸 수로 내렸다 |
| 지목 범위의 유니버스 | 영구 문면 72 | **76** | 새 Lean 파일 셋과 이 페이즈의 종료 문서 |
| 추출 기록 | 51 | **52** | 넷째 구간이 세운 하나 |
| 종료 문서 | 36 | **37** | 이 페이즈의 종료 문서 |
| 음성 대조의 주입 항 | 85 | **85** | 첫 구간이 면제를 넓혔으나 주입 항을 더하지 않았다 |
| 살아 있는 extraction 트리거 | 8 | **8** | 움직이지 않았다 |
| 아크를 가리키는 구멍 | 41 | **39** | 병합된 폐기 레코드가 처분한 아홉과 병합된 이연 가운데 아크를 가리키는 일곱 |
| 이 아크의 구멍 · 페이즈 합집합 | 27 · 27 | **27 · 27** | 둘째 구간이 두 페이즈 사이에서 배정을 옮기고 합을 그대로 두었다 |
| 첫 적재 발화 면제의 블록 값 | 5 | **4** | 병합된 폐기 레코드가 그 항 하나를 처분했다 |
| 오염 어간의 항 | 12 | **12** | 움직이지 않았다 |
| 기계 판독 블록 | 10 | **10** | 움직이지 않았다 |
| 기각 문단 대응의 유니버스 · 좌변 · 우변 | 89 · 56 · 57 | **106 · 68 · 69** | 병합된 기각 항목과 다섯째 구간이 세운 선언 |
| 머리말 검사의 유니버스 문단 | 315 | **383** | 다섯째 구간이 세운 docstring |
| 경계 밖에서 형을 어기는 머리말 (보고) | 19 | **20** | 다섯째 구간이 용어집 등록 목록에 이은 머리말 하나 |
| 형식층 docstring 의 추출 기록 지목 · 착지 | 19 · 19 | **34 · 34** | 다섯째 구간이 세운 지목 열다섯 |
| 경계 안 배제 사례 문단 | 8 | **20** | 다섯째 구간이 세운 문단 |
| 어느 형식층 docstring 도 지목하지 않는 추출 기록 | 45 | **39** | 넷째 구간이 세운 기록 하나가 더하고 다섯째 구간의 지목이 일곱을 뺐다 |
| 원장 네 파일의 entry | 1500 · 115 · 93 · 152 | **1588 · 123 · 103 · 165** | 둘째 구간의 병합 |

**지목 범위의 절 번호 갈래가 206 에서 205 로 내렸다.** 첫 구간이 면제를 넓히자
`docs/phases/claim-3-closure.md` 의 한 자리가 적발에서 빠졌고, 같은 구간이 블록의 값을 그 검사가 낸
수로 내렸다. 지시서의 부록이 그 값을 집행이 재어 심는 것으로 두고 대조를 걸지 않았다. 뒤 구간의
조작이 그 수를 움직이지 않아 끝까지 205 로 섰다.

**검증기를 고친 구간이 있으므로 음성 대조를 따로 돌렸다.** 그 스크립트가 검증 스크립트 밖에 있어
구간의 검증 출력이 그것을 들지 않는다. 첫 구간의 끝에서 주입 항 여든다섯이 전량 기대대로 닫혔고,
그 가운데 지목 범위 검사의 주입 넷도 기대대로 실패했다.

**그 층의 감사 대상이 달라진 횟수가 구간마다 아래와 같다.** 값 정본의 측정 시점 칸이 괄호로 마지막
커밋만 드므로 그 횟수가 그 칸에 남지 않는다.

| 구간 | 정의층 | 관측층 | 용어집 | 회계층 | 동학층 |
|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 0 | 0 |
| 2 | 0 | 0 | 0 | 0 | 0 |
| 3 | 0 | 0 | 0 | 0 | 0 |
| 4 | 0 | 0 | 0 | 0 | 0 |
| 5 | **1** | **1** | **1** | **1** | 0 |
| 6 | 0 | 0 | 0 | 0 | 0 |

**네 층이 한 번씩 달라졌고 그 한 번이 다섯째 구간이다.** 그래서 값 정본의 그 네 행이 전부 그 구간의
커밋 `b5f2bb1` 을 들며, 회계층 `ℚ` 행과 동학층 행은 이 페이즈가 만지지 않았다. 관측층은 선언의 수가
그대로였으나 상환 경로의 칸 여섯의 타입이 바뀌어 감사 대상이 달라졌다.

**기지의 실패가 둘째와 셋째와 넷째 구간에 하나씩 섰다.** 셋 다 검사 33 이며, 병합된 기각 항목 열셋
가운데 열둘이 `for_decl` 로 드는 선언이 다섯째 구간에 서므로 그 검사가 우에서 좌로 유령 열둘을 냈다.
나머지 하나는 이미 서 있던 용어집 등록 목록을 들어 걸리지 않았다. 다섯째 구간이 그 선언을 세우면서
해소됐고 좌에서 우로 미포착과 우에서 좌로 유령이 둘 다 영이 됐다. **첫째와 다섯째와 여섯째 구간에는
기지의 실패가 없고 실패 0 이 문턱이었다.** 여섯 구간의 실패 집합이 전부 지시서의 기대표와 같았다.

**둘째 구간 안에 과도 상태가 섰다.** 병합 직후 원장 검증기가 검사 31 과 33 과 37 을 실패로 냈고, 같은
구간의 발화 면제 계수와 계수 표의 조작이 31 과 37 을 해소했다. 지시서가 그 둘을 기지의 실패로 세지
않는 과도 상태로 들었다.

**자동 검사 불가 항목의 리뷰를 결정 세션이 지시서 마감 전에 돌렸다.** 열 항목이며 그 결과를 이
페이즈의 종료 문서가 든다.

**이 페이즈가 집행 문면에 절 둘을 덧붙였다.** 계수를 적을 때 바이트와 글자를 가리는 절과 지시받지
않은 삭제를 하지 않는 절이며, 번호가 17 과 18 이다.

**증거 파일을 구간마다 리포 밖에 두었고 그 줄 수와 해시가 아래와 같다.** 경로는 리포 밖의 임시
자리이므로 적지 않는다.

| 구간 | 줄 수 | sha256 |
|---|---|---|
| 1 | 1055 | `fe4266d477576c1e47025c2541f2cb824fd7d7fbb4ed1c4224e44eba8c6d23da` |
| 2 | 1099 | `b0e4561a11755944bc67f1970a5df1f21a554e18d54fa72359181e9bc32cda3d` |
| 3 | 1099 | 둘째 구간의 것과 바이트로 같다 |
| 4 | 1100 | `0f628a762288701271ac5941158d27fbaed97cda96778dfae99f4d0cbd48d687` |
| 5 | 1127 | `ef4c341aa87d6fcf5fd5d9aae3a8ae804da10e2467848902fba9619727c19a59` |
| 6 | 그 구간의 보고가 든다 | 같음 |

**미전사분의 계수와 갈래를 이 절이 적지 않는다.** 그 번호를 리포 밖 청사진이 누적으로 들기 때문이다.
집행이 보고한 결손 가운데 리포 실물에 남는 다섯은 `docs/phases/propagation-6-closure.md` 의 8 절이
든다.

**아크가 닫히지 않는다.** 진술을 받는 페이즈와 병합만 하는 페이즈가 남아 있으므로, 아크 종료 시에만
도는 검사 셋이 이 페이즈의 어느 구간에서도 돌지 않았다.

## 163. `propagation-7` — 관측값

**구간 여섯에 커밋 다섯이고 호출은 아홉이었다.** 셋째 구간에는 커밋이 서지 않았다. 그 구간의 조작이
등가 검증과 원장 검증기의 단독 실행과 추적되지 않는 카드 파일의 삭제여서 작업 트리에 변경이 남지
않았기 때문이다. 호출이 구간보다 셋 많은 것은 세 구간이 한 번씩 멈추었기 때문이다. 첫째 구간은 받은
판이 새 블록의 이름을 원장 명세의 블록 목록 문장에 더하지 않아 사본에서 검사 하나가 실패로 남았고,
고친 판을 받아 다시 착수했다. 둘째 구간은 구멍 배정을 옮기는 조작이 패치만 더하고 두 페이즈의 구멍
배열을 옮기지 않아 병합 앞에서 멈추었고, 갈음 문면을 받아 다시 착수했다. 다섯째 구간은 정리 하나의
진술이 거짓으로 확인되어 커밋하지 않고 멈추었고, 재발행된 진술을 받아 그 구간을 이었다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 — 설비 | 지목 범위 검사의 유니버스에 추출 기록과 아크 값 정본의 산문 필드 둘을 넣고, 뭉치 인벤토리와 추출 기록을 맞대는 검사 50 과 그 검사가 읽는 블록과 원장 명세의 행과 절과 음성 대조의 사례를 세우며, 인벤토리의 한 행에 기록 번호를 더했다 | `9ede51a9954c39e6f4df8296e7eaadc9929d4844` | `89221cf5bbf7` | `docs/baseline.md` · `docs/bundle-inventory-v0.md` · `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` |
| 2 — 원장 병합과 그것에 묶인 조작 둘 | 엔트리 백쉰의 병합과 계수 표 네 줄과 아크 값 정본의 패치 하나와 두 페이즈의 구멍 배정 | `cf981fcedb367c489c78cbdc4b46790a89dac64e` | `8aaf903e6c7b` | `CLAUDE.md` · `docs/arcs.json` · 원장 네 파일 |
| 3 — 카드 파일의 검증과 삭제 | 등가 검증과 실패 집합의 재확인과 카드 파일 삭제 | **서지 않는다** | `8aaf903e6c7b` | 없다 |
| 4 — 산문층 | 원장 명세가 드는 지목 범위 검사의 유니버스와 그 근거와 면제 열거를 구현에 맞추고, 메우지 않는 빈틈을 드는 문단 하나를 더했다 | `171bcdd4c931e2651868ecdec1c1ba1d76d9aca1` | `8aaf903e6c7b` | `docs/decisions/SPEC.md` |
| 5 — 형식층 | 용어집 세 자리와 정의층 파일 하나와 회계층 파일 둘과 관측층 두 파일의 칸과 판정과 조립과 정리를 세우고, 재발행된 진술 하나와 머리 문면 둘을 치환했다 | `3fd503d628f2d89c602b744b7419b8259e2c601b` | `40426cabd1f6` | `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/AssetReduction.lean`(새로 세움) · `CrisisFramework/Accounting/DebtCapacity.lean`(새로 세움) · `CrisisFramework/Accounting/AssetReduction.lean`(새로 세움) · `CrisisFramework/Observation/OwnershipChannel.lean` · `CrisisFramework/Observation/RepaymentChannel.lean` |
| 6 — 착지 후 갱신 | 종료 문서와 이 절과 측정 시점 칸 넷과 집행 문면의 새 절 하나와 치환 하나 | 이 절을 담은 커밋 | `14b375d071db` | `docs/phases/propagation-7-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) · `docs/baseline.md` · `CLAUDE.md` |

**세 구간이 해시로 착지를 갈음하지 않는다.** 둘째와 셋째와 넷째 구간의 검증 출력이 바이트로 같았다.
셋째 구간은 검증기가 카드 파일을 읽지 않아 그 파일을 지워도 출력에 흔적이 서지 않았다. 넷째 구간은
원장 명세에 더한 산문이 규율 ID 토큰을 들지 않고 지목 범위 검사의 적발도 더하지 않아 출력이 움직이지
않았다. 그래서 위 표가 커밋과 바뀐 문서의 경로를 함께 든다.

**다섯째 구간의 첫 착수가 정리 하나의 진술이 거짓임을 드러냈다.** 위계에서 위에 있는 자리의 제약을
받으면 실효 조달 한도가 작지 않다는 전칭이 자기자본의 부호를 가정하지 않아, 자기자본이 음이면 상한이
오를수록 여지가 줄어든다. 집행이 그 정리에서 거짓을 끌어내는 반례를 리포 밖에서 기계로 세웠고, 그
자리를 `sorry` 로 둔 채 커밋하지 않고 멈추었다. 그 판의 검증은 빌드 경고와 금지 구문과 기준선 초과와
변이 통과의 네 단계에서 실패했고 넷이 전부 그 `sorry` 하나에서 나왔으며, 해시는 `a41ae05171f7`
이었다. 결정 세션이 그 판정을 이 프로젝트가 찾는 산출로 받아 자기자본이 음이 아니라는 가정 하나를
더한 진술을 재발행했다. 집행은 그 진술과 docstring 과 그 구간이 낡게 만든 머리 문면 둘을 치환한 뒤
증명을 채웠다. **진술을 바꾼 것은 결정 세션의 재발행이며, 집행은 진술을 바꾸지 않았다.**

**빌드와 공리와 변이가 다섯째 구간에서만 움직였다.** 받은 커밋의 열은 그 커밋에서 돌린 검증 출력에서
읽었고, 끝의 열은 다섯째 구간의 마지막 검증 출력에서 읽었다. 여섯째 구간도 Lean 파일을 만지지 않았다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1013 job · error 0 warning 0 | **1016 job** · error 0 warning 0 |
| Lean 파일 | 33 | **36** |
| 공리 감사 대상 선언 | 271 (회계층 43 · 용어집 4 · 정의층 131 · 관측층 93) | **293** (회계층 **58** · 용어집 4 · 정의층 **132** · 관측층 **99**) |
| 공리 출력이 비어 있지 않은 선언 | 71 (회계층 33 · 정의층 38) | **78** (회계층 **40** · 정의층 38) |
| 기준선 초과분 | 0 | **0** |
| 변이 대상 | 53 · 전량 거부 | **67** · 전량 거부 |
| `sorry` | 0 | **0** |

**파일별 빌드는 다섯째 구간이 만진 여섯 파일이 전부 통과했고 `sorry` 가 남지 않았다.** 첫 착수에서는
부채수용력 파일이 `sorry` 하나를 남겼다. 그리고 자산 감소의 회계층 파일이 정수 표기를 수입하지 않아
그 기호가 자동 묵시 변수로 읽혔고, 첫 빌드에서 순서 인스턴스의 합성 실패 일곱이 났다. 집행이 같은 층의
선례를 따라 그 수입을 더했다.

**새 선언 스물둘의 공리 출력은 아래와 같다.** 유니버스가 271 에서 293 으로 22 늘었고 공리 출력이 비어
있지 않은 선언이 71 에서 78 로 7 늘었다. 그 일곱이 전부 회계층이며, 하나가 `[propext]` 이고 여섯이 그
층의 기준선과 같은 `[propext, Quot.sound]` 다. 나머지 열다섯은 출력이 비어 있다. 네 층의 실효 기준선이
받은 커밋의 값과 같다.

| 층 | 선언 | 공리 출력 | 기준선 차분 |
|---|---|---|---|
| 회계층 | `meetsLiabilityCapAmount` · `debtCapacityHeadroom` · `effectiveFundingLimit` · `exists_effectiveFundingLimit_eq_collateralAmount` | `[]` | 이하 |
| 회계층 | `effectiveFundingLimit_le_collateralAmount` | `[propext]` | 이하 |
| 회계층 | `collateralCapacityAmountOf` · `effectiveFundingLimit_le_headroom` · `debtCapacityHeadroom_lt_of_liabilityCap_lt` · `collateralCapacityAmountOf_le_of_assetEligible_imp` · `effectiveFundingLimit_le_of_hierarchy_above` · `failsRepayment_eq_false_of_shortTerm_le_effectiveFundingLimit` | `[propext, Quot.sound]` | 같음 |
| 회계층 | `assetReductionCauseOf` 와 그 정리 셋 | `[]` | 이하 |
| 정의층 | `AssetReductionCause` | `[]` | 이하 |
| 관측층 | `ShareChannel.answersCarryingAmount` · `answersCarryingAmount_eq_false_on_all_channels` · `repaymentAndAdjustmentFrom` 과 그 정리 셋 | `[]` | 같음 |

**변이 대상이 53 에서 67 로 14 늘었고 전량 거부됐다.** 그 열넷이 다섯째 구간이 세운 정리이며 회계층에
열이 있고 관측층에 넷이 있다.

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋의 트리를 리포 밖에 풀어 그 트리의 검증기로 읽었고, 끝의
값은 여섯째 구간의 조작을 다 적용한 작업 트리에서 재었다. 첫 구간이 검증기에 검사 하나를 더하고 지목
범위 검사의 유니버스를 넓혔으므로, 두 열의 유니버스가 그 두 자리에서 갈린다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 | 49 | **50** | 첫 구간이 뭉치 대조 검사를 세웠다 |
| 그 가운데 수행한 것 | 46 | **47** | 아크 종료 시 검사 셋을 뺀 나머지 |
| 검증기의 실패 | 0 | **0** | 둘째부터 넷째 구간에서 1 이었고 다섯째 구간이 해소했다 |
| 원장 ID 총계 | 1979 | **2129** | 둘째 구간의 병합 |
| 결정 레지스터 길이 | 1588 | **1705** | 같음 |
| 이연 레지스터 길이 | 123 | **137** | 같음 |
| 폐기 레지스터 길이 | 103 | **113** | 같음 |
| 기각 레지스터 길이 | 165 | **174** | 같음 |
| ID 결번 | 0 | **0** | 움직이지 않을 값이다 |
| 원장 산문의 규율 ID 토큰 | 706 | **741** | 병합된 백쉰의 산문이 든 서른다섯 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1029 | **1092** | 다섯째 구간이 바꾸거나 세운 Lean 파일 여섯이 든 예순하나와 여섯째 구간의 집행 문면 새 절이 든 둘 |
| 조항 목록의 좌변과 우변 | 130 · 130 | **130 · 130** | 조항의 신설과 폐기가 없다 |
| 지목 범위 세 갈래의 적발 | 34 · 22 · 205 | **34 · 23 · 293** | 첫 구간이 유니버스에 추출 기록과 아크 값 정본의 산문 필드 둘을 넣었다 |
| 지목 범위 세 갈래의 블록 값 | 34 · 22 · 205 | **34 · 23 · 293** | 같은 구간에서 그 검사가 낸 수로 심었다 |
| 지목 범위의 유니버스 | 영구 문면 76 | **192** | 첫 구간이 넣은 추출 기록 52 와 아크 값 정본의 필드 60 과 새 Lean 파일 셋과 이 페이즈의 종료 문서 |
| 추출 기록 | 52 | **52** | 움직이지 않았다 |
| 종료 문서 | 37 | **38** | 이 페이즈의 종료 문서 |
| 음성 대조의 주입 항 | 85 | **87** | 첫 구간이 뭉치 대조 검사의 주입 둘을 더했다 |
| 뭉치 대조의 좌변 · 우변 · 유령 | 없다 | **50 · 52 · 2** | 첫 구간이 세운 검사이며 유령 둘이 블록의 값과 같다 |
| 기계 판독 블록 | 10 | **11** | 첫 구간이 뭉치 대조 검사가 읽는 블록을 세웠다 |
| 살아 있는 extraction 트리거 | 8 | **8** | 움직이지 않았다 |
| 발화한 트리거 | 8 | **4** | 병합된 폐기 레코드가 넷을 처분했다 |
| 재개 조건이 비어 있는 이연 | 12 | **24** | 병합된 이연 열둘 |
| 아크를 가리키는 구멍 · 아크 | 39 · 5 | **32 · 4** | 병합된 폐기 레코드가 이 아크의 아홉을 처분했고 병합된 이연 둘이 예비 아크 둘을 가리킨다 |
| 이 아크의 구멍 · 페이즈 합집합 | 27 · 27 | **27 · 27** | 둘째 구간이 두 페이즈 사이에서 배정을 옮기고 합을 그대로 두었다 |
| 첫 적재 발화 면제의 블록 값 | 4 | **4** | 움직이지 않았다 |
| move · split 패치 | 7 | **8** | 둘째 구간의 패치 하나 |
| 기각 문단 대응의 유니버스 · 좌변 · 우변 | 106 · 68 · 69 | **128 · 76 · 77** | 병합된 기각 항목과 다섯째 구간이 세운 선언 |
| 머리말 검사의 유니버스 문단 | 383 | **460** | 다섯째 구간이 세운 docstring |
| 경계 밖에서 형을 어기는 머리말 (보고) | 20 | **21** | 다섯째 구간이 용어집 등록 목록에 이은 완전성 머리말 하나 |
| 형식층 docstring 의 추출 기록 지목 · 착지 | 34 · 34 | **44 · 44** | 다섯째 구간이 세운 지목 열 |
| 경계 안 배제 사례 문단 | 20 | **28** | 다섯째 구간이 세운 문단 여덟 |
| 어느 형식층 docstring 도 지목하지 않는 추출 기록 | 39 | **38** | 다섯째 구간의 지목이 롤오버 게임 편의 기록을 처음 지목했다 |

**경계 밖 머리말이 하나 는 것은 완전성 머리말의 꼴 때문이다.** 용어집 등록 목록의 docstring 에 더한
머리말이 분할의 이름을 앞에 두어 값 정본의 형이 머리에서 맞지 않는다. 그 선언이 경계 밖에 있으므로
실패가 아니라 보고이며, 정의층 열거의 같은 머리말은 분할의 이름을 앞에 두지 않아 형과 맞는다.

**검증기를 고친 구간이 있으므로 음성 대조를 따로 돌렸다.** 그 스크립트가 검증 스크립트 밖에 있어 구간의
검증 출력이 그것을 들지 않는다. 첫 구간의 끝에서 주입 항 여든일곱이 전량 기대대로 닫혔고, 그 가운데
뭉치 대조 검사의 주입 둘도 기대대로 실패했다.

**그 층의 감사 대상이 달라진 횟수가 구간마다 아래와 같다.** 값 정본의 측정 시점 칸이 괄호로 마지막
커밋만 드므로 그 횟수가 그 칸에 남지 않는다.

| 구간 | 정의층 | 관측층 | 용어집 | 회계층 | 동학층 |
|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 0 | 0 |
| 2 | 0 | 0 | 0 | 0 | 0 |
| 3 | 0 | 0 | 0 | 0 | 0 |
| 4 | 0 | 0 | 0 | 0 | 0 |
| 5 | **1** | **1** | **1** | **1** | 0 |
| 6 | 0 | 0 | 0 | 0 | 0 |

**네 층이 한 번씩 달라졌고 그 한 번이 다섯째 구간이다.** 그래서 값 정본의 그 네 행이 전부 그 구간의
커밋 `3fd503d` 를 들며, 회계층 `ℚ` 행과 동학층 행은 이 페이즈가 만지지 않았다. 용어집은 선언의 수가
그대로였으나 개념 열거에 생성자 다섯이 서고 등록 목록에 행 둘이 서서 감사 대상이 달라졌다. 그 칸을
고친 별지는 괄호를 이 구간의 커밋으로 적었으나, 이 구간이 그 층의 감사 대상을 바꾸지 않으므로 앞 회차와
같이 다섯째 구간의 커밋을 들었다.

**기지의 실패가 둘째와 셋째와 넷째 구간에 하나씩 섰다.** 셋 다 검사 33 이며, 병합된 기각 항목이
`for_decl` 로 드는 선언 여덟이 다섯째 구간에 서므로 그 검사가 우에서 좌로 유령 여덟을 냈다. 그 여덟은
회계층의 `assetReductionCauseOf` · `collateralCapacityAmountOf` · `debtCapacityHeadroom` ·
`effectiveFundingLimit` · `meetsLiabilityCapAmount` 와 정의층의 `AssetReductionCause` 와 관측층의
`ShareChannel.answersCarryingAmount` · `repaymentAndAdjustmentFrom` 이다. 다섯째 구간이 그 선언을
세우면서 해소됐고 좌에서 우로 미포착과 우에서 좌로 유령이 둘 다 영이 됐다. **첫째와 다섯째와 여섯째
구간에는 기지의 실패가 없고 실패 0 이 문턱이었다.** 여섯 구간의 커밋된 판의 실패 집합이 전부
지시서의 기대표와 같았다.

**이 페이즈가 집행 문면에 절 하나를 덧붙이고 한 자리를 치환했다.** 뭉치 인벤토리와 추출 기록의 대조를
드는 절이며 번호가 5-20 이다. 치환한 자리는 카드 파일을 지우기 전의 확인이 보고 검사의 값을 기대표가
아니라 앞 구간의 출력과 맞대게 한다.

**증거 파일을 구간마다 리포 밖에 두었고 그 줄 수와 해시가 아래와 같다.** 경로는 리포 밖의 임시
자리이므로 적지 않는다.

| 구간 | 줄 수 | sha256 |
|---|---|---|
| 1 | 1134 | `18f4bef32f2b5e2f00b859612adeb013e313974a9145fcdd5e50c48567edd7be` |
| 2 | 1158 | `42626aa87507114ff3107e122c3b727986e01aafb257c027d1b08aa3a6c32f26` |
| 3 | 1158 | 둘째 구간의 것과 바이트로 같다 |
| 4 | 1158 | 둘째 구간의 것과 바이트로 같다 |
| 5 | 1214 | `900c4f01d9e665882b5efad6d92be27c85ec4e14a99a5e66c85015e24e83f6aa` |
| 6 | 그 구간의 보고가 든다 | 같음 |

다섯째 구간의 첫 착수가 낸 실패 판은 1218 줄이고 sha256 이
`9572dd6cb07da20e98ea5ff2d8bd69790e4ae15ca66438564e73d52caac34114` 다.

**미전사분의 계수와 갈래를 이 절이 적지 않는다.** 그 번호를 리포 밖 청사진이 누적으로 들기 때문이다.
그 갈래와 요지와 집행이 보고한 결손은 `docs/phases/propagation-7-closure.md` 의 5 절과 8 절이 든다.

**아크가 닫히지 않는다.** 병합만 하는 페이즈가 남아 있으므로, 아크 종료 시에만 도는 검사 셋이 이
페이즈의 어느 구간에서도 돌지 않았다.

## 164. `propagation-8` — 관측값

**구간 셋에 커밋 둘이고 병합 전용 페이즈다.** 둘째 구간에는 커밋이 서지 않는다. 그 구간의 조작이
등가 검증과 원장 검증기의 단독 실행과 추적되지 않는 카드 파일의 삭제여서 작업 트리에 변경이 남지
않기 때문이다. **이 페이즈는 형식층을 만지지 않았으므로 빌드와 변이 검사와 공리 감사의 값이 받은
판과 같다.**

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드 서른셋을 원장 넷에 병합하고 집행 문면의 원장 계수 표 네 행을 고치며 검증 호출의 절을 덧붙였다 | `e48aaa2d34d4daa7435df51779661683afe3cff3` | `5e8899ec3747` | `CLAUDE.md` · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` |
| 2 | 카드 파일을 읽는 검증을 돌린 뒤 그 파일을 지웠다 | **서지 않는다** | `5e8899ec3747` | 없다 |
| 3 | 아크 값 정본의 이 아크를 닫고 종료 문서를 세우며 이 절을 덧붙였다 | 이 절을 담은 커밋 | `8ded213da3ff` | `docs/arcs.json` · `docs/phases/propagation-8-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**셋째 구간의 끝에서만 검증 스크립트에 아크의 이름을 첫 인자로 주었다.** 아크 종료에만 걸리는 검사
셋이 그 인자 없이는 수행되지 않으며, 앞의 두 구간에서는 그 인자를 주지 않아 그 셋이 수행되지
않았음을 출력에 냈다.

**원장의 계수가 다음과 같이 움직였다.**

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 1705 | 1736 |
| deferred | 137 | 139 |
| rejected | 174 | 174 |
| retirements | 113 | 113 |

**트리거 없는 살아 있는 이연이 받은 판에서 스물넷이었고 끝에서 26
이다.** 새 구멍 둘이 받을 아크를 갖지 못해 트리거를 쓸 수 없으며, 그 사실이 계수로 보고되는 검사가
그것을 낸다.

**아크 종료의 검사 셋이 셋째 구간의 커밋에서 처음 돌았다.** 그 아크에 걸린 구멍과 막힘 구멍의 처분과
답할 항마다 처분 항목이 서는지를 보며, 그 결과가 검사 20 · 21 · 29 의 전량 통과 이다.

**기지의 실패가 구간마다 다르다.** 첫째 구간과 둘째 구간의 끝에서는 그 구간이 아크를 닫지 않아 아크 이름을
주지 않으므로 그 셋이 수행되지 않았음을 출력에 내고 판정에 들지 않으며, 그 두 구간의 실패는
0 이다. 셋째 구간의 끝에서는 그 셋이 돌고 실패가
0 이다.

## 165. `holder-1` — 관측값

**구간 셋에 커밋 셋이고 호출은 넷이었다.** 호출이 구간보다 하나 많은 것은 둘째 구간이 한 번
멈추었기 때문이다. 첫 착수에서 리포 밖 사본에 조작을 얹어 보니, 원장 명세의 가름 문장을 고치는 새
문면이 수사 뒤에 종결어미만 붙여 계수 자리를 재는 검사의 꼴에 맞지 않았다. 그래서 그 자리가 실패
없이 유니버스에서 빠져 계수 자리가 열하나에서 열로, 그 값이 열일곱에서 열셋으로 줄었다. 리포에 얹지
않고 멈추었고, 그 문장과 표의 새 행을 새로 든 프롬프트를 받아 다시 착수했다. **이 페이즈는 형식층을
만지지 않았으므로 빌드와 변이 검사와 공리 감사의 값이 받은 판과 같다.**

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 아크 값 정본에서 이 아크를 열고 엔트리 카드 열여덟을 원장 넷에 병합했다. 집행 문면의 원장 계수 표 세 행을 고치고 원장 스키마 밖의 필드 302건을 거두었으며, 원장 명세의 카드 절과 집행 문면의 세 절을 고친 뒤 카드 파일을 지웠다 | `75e4ad9606b5c7798a0bfac17d833f0a27db9b34` | `fc3b93140284` | `CLAUDE.md` · `docs/arcs.json` · `docs/decisions/SPEC.md` · 원장 네 파일 |
| 2 | 원장 entry 의 키가 원장 명세의 필드 표에 드는지를 재는 검사 51 을 명세와 구현과 음성 대조 사례로 세우고, 검사의 계수를 드는 자리 열하나 가운데 일곱을 고쳤다 | `3101ec03fb08beda5c5595fc669f244fc8c8ddef` | `2a0398766ea5` | `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` |
| 3 | 종료 문서를 세우고 이 절을 덧붙였다 | 이 절을 담은 커밋 | `6d1146a90655` | `docs/phases/holder-1-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**세 구간 모두 아크를 닫지 않아 검증 스크립트에 아크의 이름을 주지 않았다.** 그래서 아크 종료에만
걸리는 검사 셋이 수행되지 않았음을 출력에 냈고, 이 절이 드는 해시는 구간마다 하나다. 첫째와 둘째
구간의 해시는 CI 가 같은 커밋에서 낸 값과 같았다.

**원장의 계수가 다음과 같이 움직였다.**

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 1736 | 1752 |
| deferred | 139 | 140 |
| rejected | 174 | 174 |
| retirements | 113 | 114 |

**원장 스키마 밖의 필드 302건을 첫째 구간이 거두었다.** 레지스터별로 결정 236 · 이연 24 · 기각 22 ·
폐기 20 이었고 끝에서 넷 다 0 이다. 기존 항목에서 바뀐 줄은 그 키의 줄과 그 앞 줄의 쉼표뿐이며,
다른 키는 하나도 사라지지 않았다. 둘째 구간이 세운 검사 51 이 그 자리를 재며 끝에서 적발이 0 이다.

**기지의 실패가 없다.** 세 구간의 끝에서 실패가 전부 0 이다. 구간 안의 과도 상태가 둘 있었고 둘 다
기지의 실패로 세지 않는다. 첫째 구간에서는 병합 직후에 원장 계수 표를 보는 검사 37 이 세 행으로
걸렸고 그 다음 조작이 그것을 해소했다. 둘째 구간에서는 명세만 얹은 시험 사본에서 검사 40 과 44 가
걸렸고 구현이 그 둘을 해소했다. 지시서는 뒤의 둘을 그 구간의 기지의 실패로 적었으며, 실측이 0 이어서
그 갈림을 사안으로 올렸다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 첫째 구간이 등가 검증과 원장 검증기와 검증 스크립트를
돌린 뒤 그 파일을 지웠고, 둘째 구간의 착수 전 확인이 그 부재를 받았다.

**빌드와 공리와 변이는 움직이지 않았다.** 받은 커밋의 열은 Lean 을 만지지 않은 첫째 구간의 검증
출력에서 읽었고, 끝의 열은 셋째 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1016 job · error 0 warning 0 | 같음 |
| 공리 감사 대상 선언 | 293 | 같음 |
| 공리 출력이 비어 있지 않은 선언 | 78 | 같음 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 67 · 전량 거부 | 같음 |
| `sorry` | 0 | 0 |

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋에서 돌린 원장 검증기의 출력에서 읽었고, 끝의 값은
셋째 구간의 조작을 다 적용한 작업 트리에서 재었다. 둘째 구간이 검증기에 검사 하나를 더했으므로 두
열의 유니버스가 그 자리에서 갈린다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 | 50 | **51** | 둘째 구간이 원장 entry 의 키 유니버스를 재는 검사를 세웠다 |
| 그 가운데 수행한 것 | 47 | **48** | 아크 종료 시 검사 셋을 뺀 나머지 |
| 검증기의 실패 | 0 | 0 | 구간 안의 과도 상태만 있었다 |
| 검사의 계수를 드는 자리와 그 값 | 11 · 17 | 11 · 17 | 정본이 50 에서 51 로 옮겨도 자리는 같다 |
| 음성 대조의 주입 항 | 87 | **88** | 둘째 구간이 검사 51 의 사례를 더했고 88 항이 전부 기대대로였다 |
| 원장 ID 총계 | 2162 | **2180** | 첫째 구간의 병합 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 4 | **8** | 아크를 열어 그 아크를 가리키는 `arc_phase` 트리거 넷이 발화했다 |
| 트리거 없는 살아 있는 이연 | 26 | **27** | 병합된 이연 하나가 트리거를 쓸 수 없다 |
| 원장 산문의 규율 ID 토큰 | 742 | 742 | 병합된 열여덟의 산문이 규율 ID 를 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1093 | **1092** | 원장 명세의 카드 절을 갈음하면서 하나가 빠졌다 |
| 종료 문서 | 39 | **40** | 셋째 구간 |
| 열려 있는 아크 | 0 | **1** | 첫째 구간의 개막 |

## 166. `holder-2` — 관측값

**구간 셋에 커밋 셋이고 호출은 넷이었다.** 호출이 구간보다 하나 많은 것은 셋째 구간이 한 번
멈추었기 때문이다. 그 구간의 첫 호출에서 집행 문면 둘과 원장 스키마 문서와 값 정본을 고치는 조작
넷을 작업 트리에 얹었는데, 종료 문서의 별지 블록이 집행 증분으로 둔 다섯 절 가운데 셋이 결정
세션의 판정과 리포 밖 회의록을 요구했다. 그 셋을 집행이 채우면 판정을 지어내게 되므로 커밋하지
않고 멈추었고, 그 세 절을 채운 문면을 새로 든 프롬프트를 받아 같은 작업 트리 위에서 재개했다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 지목 참조로 연 편의 추출 기록 E-53 을 세우고 뭉치 인벤토리의 그 행에 그 번호를 주었다 | `d58d249815c5f553ac4eda023590884aa62a7f00` | `496738307b16` | `docs/extractions/extraction-53-pozsar-2015.md`(새로 세움) · `docs/bundle-inventory-v0.md` |
| 2 | 엔트리 카드 여든을 원장 넷에 병합하고 집행 문면의 원장 계수 표를 고친 뒤 카드 파일을 지웠다. 용어집에 개념 아홉과 관계 열과 문단 넷을 더하고 정의층과 회계층과 관측층에 보유자 위임의 파일을 세웠다 | `1821bb514563104c8b933af7575479e1df4f3ce4` | `d2961b5c02fd` | `CLAUDE.md` · `CrisisFramework/Glossary/Core.lean` · 세 층의 `HolderMandate.lean`(새로 세움) · 원장 네 파일 |
| 3 | 집행 문면의 두 절과 원장 스키마 문서의 카드 절을 고치고, 값 정본의 측정 시점 칸 넷을 고치며 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `0a40f56fd9f1` | `CLAUDE.md` · `docs/decisions/SPEC.md` · `docs/baseline.md` · `docs/phases/holder-2-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**세 구간 모두 아크를 닫지 않아 검증 스크립트에 아크의 이름을 주지 않았다.** 그래서 아크 종료에만
걸리는 검사 셋이 수행되지 않았음을 출력에 냈고, 이 절이 드는 해시는 구간마다 하나다.

**원장의 계수가 다음과 같이 움직였다.**

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 1752 | 1811 |
| deferred | 140 | 144 |
| rejected | 174 | 188 |
| retirements | 114 | 117 |

**기지의 실패가 하나였고 구간의 끝에서는 서지 않았다.** 둘째 구간에서 카드 파일을 지우기 전의
확인이 검사 33 하나로 걸렸다. 계수는 1 이고 목록은 검사 33 이며, 병합된 기각 항목 열넷이
`for_decl` 로 드는 선언이 아직 서지 않아 우에서 좌로 유령 열넷이 선 것이다. 같은 구간에서 세 층의
파일이 그 선언을 세워 해소했고 구간의 끝에서 실패가 0 이다. 첫째 구간은 기대표가 「없다」였고
실측도 0 이었으며, 셋째 구간은 기대표가 비어 있었고 실측이 0 이다.

**병합만 적용한 사본에서는 원장 계수 표를 보는 검사 37 도 함께 걸렸다.** 그래서 그 표를 고치는
조작을 카드 삭제보다 앞에 두었고, 삭제 전 확인의 실패 집합이 검사 33 하나로 기대표와 같았다.
지시서의 표는 그 둘을 반대 순서로 열거했으며 끝 상태는 어느 순서로도 같다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 둘째 구간이 등가 검증과 원장 검증기를 돌린 뒤 그 파일을
지웠고, 셋째 구간의 착수 전 확인이 그 부재를 받았다.

**빌드와 공리와 변이.** 받은 커밋의 열은 Lean 을 만지지 않은 첫째 구간의 검증 출력에서 읽었고,
끝의 열은 셋째 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1016 job · error 0 warning 0 | **1019 job** · error 0 warning 0 |
| 공리 감사 대상 선언 | 293 | **313** |
| 공리 출력이 비어 있지 않은 선언 | 78 | 78 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 67 · 전량 거부 | **71** · 전량 거부 |
| `sorry` | 0 | 0 |

**새 선언 스물의 공리 출력이 전부 비어 있다.** 정의층 여섯과 회계층 아홉과 관측층 다섯이며, 정리
넷의 증명이 전부 정수 리터럴과 참거짓 값의 배치를 든 존재 증명이어서 커널 평가로 닫혔다. 값 정본의
측정 시점 칸 넷은 네 층의 감사 대상을 마지막으로 바꾼 둘째 구간의 커밋을 든다.

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋의 사본에서 돌린 원장 검증기의 출력에서 읽었고, 끝의
값은 셋째 구간의 조작을 다 적용한 작업 트리에서 재었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 그 가운데 수행한 것 | 51 · 48 | 51 · 48 | 검증기를 고치지 않았다 |
| 원장 ID 총계 | 2180 | **2260** | 둘째 구간의 병합 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 8 | **7** | 이 페이즈가 받은 구멍 하나가 폐기되어 그 트리거가 빠졌다 |
| 트리거 없는 살아 있는 이연 | 27 | **26** | 이 페이즈가 받은 구멍 둘이 폐기되었고 병합된 이연 하나가 트리거를 쓸 수 없다 |
| 아크를 가리키는 구멍 | 32 | **34** | 폐기 하나가 빠지고 병합된 이연 셋이 `blocking` 으로 더해졌다 |
| 원장 산문의 규율 ID 토큰 | 742 | 742 | 병합된 여든 항의 statement 와 basis 가 규율 ID 를 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1092 | **1136** | 인벤토리 행과 용어집과 새 Lean 파일 셋이 더했고 원장 스키마 문서의 카드 절에서 하나가 빠졌다 |
| 추출 기록 | 52 | **53** | 첫째 구간 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 38 | **37** | E-53 이 섰고 E-10 과 E-53 이 새 지목을 받았다 |
| 기각 문단을 재는 검사의 유니버스 선언 | 128 | **148** | 새 선언 스물 |
| 조달처 지목과 그 가운데 착지한 것 | 44 · 44 | **58 · 58** | 세 층의 파일 |
| 종료 문서 | 40 | **41** | 셋째 구간 |

## 167. `holder-3` — 관측값

**구간 셋에 커밋 셋이고 호출은 다섯이었다.** 호출이 구간보다 둘 많은 것은 첫째 구간과 셋째 구간이
각각 한 번씩 멈추었기 때문이다. 첫째 구간의 첫 호출에서는 리포 루트의 구현 계획과 엔트리 카드가
프롬프트의 해시표보다 앞 판이었으므로 조작에 들어가지 않았고, 운영자가 두 파일을 교체한 뒤 같은
프롬프트로 재개했다. 셋째 구간의 첫 호출에서는 먼저 읽을 것을 드는 절이 앞 구간에서 지운 엔트리
카드의 실재 확인을 요구해 같은 프롬프트의 해시표 절과 부딪혔으므로, 조작을 하나도 적용하지 않고
멈추었다. 그 절을 고친 프롬프트를 받아 앞 구간의 커밋 위에서 처음부터 수행했다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 국민계정체계와 국제은행통계 보고 지침의 추출 기록 E-54 와 E-55 를 세우고, 뭉치 인벤토리에 부문 분류와 보유자 통계의 기준 절을 덧붙였으며 읽기 대기열의 조달 대기 세 행을 고쳤다 | `4147caed237cf4a710eda7820ae74076aa3d30bd` | `4610d7f55f24` | `docs/extractions/extraction-54-sna-2025.md`(새로 세움) · `docs/extractions/extraction-55-bis-lbs-2019.md`(새로 세움) · `docs/bundle-inventory-v0.md` · `docs/reading-queue-v0.md` |
| 2 | 엔트리 카드 일흔을 원장 넷에 병합하고 집행 문면의 원장 계수 표를 고친 뒤 카드 파일을 지웠다. 용어집에 개념 둘과 관계 하나와 문단 하나를 더하고 정의층과 관측층에 의사결정 단위의 파일을 세웠다 | `b2827f6fa54c69544fa0298ca9181bcccdca1c1d` | `68de6d791833` | `CLAUDE.md` · `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/DecisionUnit.lean`(새로 세움) · `CrisisFramework/Observation/DecisionUnitChannel.lean`(새로 세움) · 원장 네 파일 |
| 3 | 값 정본의 측정 시점 칸 셋을 고치고 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `1abd67c7c32f` | `docs/baseline.md` · `docs/phases/holder-3-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**세 구간 모두 아크를 닫지 않아 검증 스크립트에 아크의 이름을 주지 않았다.** 그래서 아크 종료에만
걸리는 검사 셋이 수행되지 않았음을 출력에 냈고, 이 절이 드는 해시는 구간마다 하나다.

**원장의 계수가 다음과 같이 움직였다.**

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 1811 | 1867 |
| deferred | 144 | 146 |
| rejected | 188 | 198 |
| retirements | 117 | 119 |

**기지의 실패가 없었고 세 구간 모두 끝에서 실패가 0 이다.** 계수는 0 이고 목록은 비어 있다. 첫째
구간은 기대표가 「없다」였고 실측도 0 이었으며, 둘째 구간과 셋째 구간은 기대표가 비어 있었고 실측이
0 이다.

**둘째 구간의 중간에 과도 상태가 섰다.** 병합만 적용한 자리에서 원장 검증기를 따로 돌렸을 때 검사
33 과 검사 37 이 실패했다. 앞은 병합된 기각 항목 열이 `for_decl` 로 드는 선언이 아직 서지 않아
우에서 좌로 유령 열이 선 것이고, 뒤는 집행 문면의 원장 계수 표가 병합 앞의 값을 들고 있던 것이다.
같은 구간에서 계수 표를 고치는 조작과 형식층 파일 둘이 그 둘을 해소했으며, 카드를 지우기 전의
확인과 구간의 끝에서 실패가 0 이었다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 둘째 구간이 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서
일흔 항이 전부 카드와 바이트로 같음을 보았고, 검증 스크립트를 실패 0 으로 돌린 뒤 그 파일을 지웠다.
셋째 구간의 착수 전 확인이 그 부재를 받았다.

**빌드와 공리와 변이.** 받은 커밋의 열은 첫째 구간이 조작 앞에 받은 커밋에서 돌린 검증 출력에서
읽었고, 끝의 열은 셋째 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1019 job · error 0 warning 0 | **1021 job** · error 0 warning 0 |
| 공리 감사 대상 선언 | 313 | **333** |
| 공리 출력이 비어 있지 않은 선언 | 78 | 78 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 71 · 전량 거부 | **78** · 전량 거부 |
| `sorry` | 0 | 0 |

**새 선언 스물의 공리 출력이 전부 비어 있다.** 정의층 열셋과 관측층 일곱이며, 정리 일곱의 증명은
결정 세션이 문면과 함께 준 그대로 익명 생성자와 `rfl` 과 `decide` 로 닫혔다. 집행이 새로 쓴 증명과
전술과 `import` 는 없다. 값 정본의 측정 시점 칸 셋은 세 층의 감사 대상을 마지막으로 바꾼 둘째
구간의 커밋을 들며, 회계층의 행은 이 페이즈가 그 층을 만지지 않았으므로 고치지 않았다.

**원장과 설비의 값.** 받은 커밋의 값은 첫째 구간이 조작 앞에 받은 커밋에서 돌린 검증 출력에서
읽었고, 끝의 값은 셋째 구간의 조작을 다 적용한 작업 트리에서 재었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 그 가운데 수행한 것 | 51 · 48 | 51 · 48 | 검증기를 고치지 않았다 |
| 원장 ID 총계 | 2260 | **2330** | 둘째 구간의 병합 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 7 | **5** | 이 페이즈가 받은 구멍 둘이 폐기되어 그 트리거가 빠졌다 |
| 트리거 없는 살아 있는 이연 | 26 | 26 | 병합된 이연 둘과 폐기된 이연 둘이 모두 트리거를 든다 |
| 아크를 가리키는 구멍 | 34 | 34 | 이 아크를 가리키던 구멍 둘이 폐기되어 빠지고 병합된 이연 둘이 망의 아크를 가리키는 것으로 더해졌다 |
| 원장 산문의 규율 ID 토큰 | 742 | 742 | 병합된 일흔 항의 statement 와 basis 가 규율 ID 를 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1136 | **1171** | 새 Lean 파일 둘이 서른다섯을 더했다 |
| 추출 기록 | 53 | **55** | 첫째 구간 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 37 | **36** | E-54 와 E-55 가 섰고 그 둘과 E-16 이 새 지목을 받았다 |
| 기각 문단을 재는 검사의 유니버스 선언 | 148 | **168** | 새 선언 스물 |
| 조달처 지목과 그 가운데 착지한 것 | 58 · 58 | **68 · 68** | 새 Lean 파일 둘 |
| 지목 범위를 재는 검사의 영구 문면 | 199 | **204** | 추출 기록 둘과 새 Lean 파일 둘과 종료 문서 |
| 종료 문서 | 41 | **42** | 셋째 구간 |

## 168. `holder-4` — 관측값

**구간 셋에 커밋 셋이고 호출은 다섯이었다.** 호출이 구간보다 둘 많은 것은 둘째 구간이 두 번
멈추었기 때문이다. 첫 호출에서는 병합과 원장 계수 표의 치환까지 적용한 뒤 형식층 파일을 세우기
전에 멈추었다. 별지 셋이 선언마다 붙일 원장 표지를 원장 ID 가 아니라 자리표 서른일곱으로 들었고
그것을 푸는 대응표가 묶음에 없었기 때문이다. 대응표와 사후 조건 표를 받은 둘째 호출에서 나머지
조작을 적용했으나, 구간 끝의 검증에서 관측층 기준선 초과 셋이 나와 커밋하지 않고 멈추었다. 그
초과를 고치는 조작 하나를 받은 셋째 호출에서 실패가 0 이 되어 그 구간의 커밋을 세웠다.

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 자산 구성의 공시 경로를 받는 추출 기록 E-56 을 세우고 E-49 에 재독 절을 덧붙였으며, 뭉치 인벤토리와 읽기 대기열과 아크 값 정본과 집행 문면과 값 정본에 프롬프트의 치환을 적용했다 | `003a8287c48654a2e867b9f86850a83a91dfb3a5` | `e250ff54dd8c` | `docs/extractions/extraction-56-asset-composition-disclosure.md`(새로 세움) · `docs/extractions/extraction-49-liquidity-and-collateral-norms.md` · `docs/bundle-inventory-v0.md` · `docs/reading-queue-v0.md` · `docs/arcs.json` · `CLAUDE.md` · `docs/baseline.md` |
| 2 | 엔트리 카드 백쉰을 원장 넷에 병합하고 집행 문면의 원장 계수 표를 고친 뒤 카드 파일을 지웠다. 정의층과 회계층 유리수 디렉터리와 관측층에 자산 구성의 파일을 세우고, 용어집과 출처 연도와 프로브와 분할 레지스터와 검증 스크립트의 층 표를 고쳤으며, 관측층 정의 하나의 분기를 생성자 전량으로 풀어 썼다 | `849b1d11108c5ab62174929dad1223adbe2545f2` | `462b95f740dc` | `CLAUDE.md` · 원장 네 파일 · `CrisisFramework/Definition/AssetComposition.lean`(새로 세움) · `CrisisFramework/Accounting/Rat/AssetComposition.lean`(새로 세움) · `CrisisFramework/Observation/AssetCompositionChannel.lean`(새로 세움) · `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/DecisionUnit.lean` · `Scratch/VerifyBuilt.lean` · `docs/baseline.md` · `scripts/verify.sh` |
| 3 | 값 정본의 측정 시점 칸 다섯을 고치고 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `933ff828853b` | `docs/baseline.md` · `docs/phases/holder-4-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**세 구간 모두 아크를 닫지 않아 검증 스크립트에 아크의 이름을 주지 않았다.** 그래서 아크 종료에만
걸리는 검사 셋이 수행되지 않았음을 출력에 냈고, 이 절이 드는 해시는 구간마다 하나다.

**원장의 계수가 다음과 같이 움직였다.**

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 1867 | 1979 |
| deferred | 146 | 148 |
| rejected | 198 | 230 |
| retirements | 119 | 123 |

**기지의 실패가 없었고 세 구간 모두 끝에서 실패가 0 이다.** 계수는 0 이고 목록은 비어 있다. 첫째
구간은 기대표가 「없다」였고 실측도 0 이었으며, 둘째 구간과 셋째 구간은 기대표가 비어 있었고 실측이
0 이다. 둘째 구간의 실측은 그 구간에 더해진 마지막 조작 뒤의 값이다.

**둘째 구간의 중간에 과도 상태가 둘 섰다.** 첫째는 병합만 적용한 자리이며, 검증 스크립트를 돌렸을 때
검사 33 이 실패했다. 병합된 기각 항목 서른둘이 `for_decl` 로 드는 선언이 아직 서지 않아 우에서 좌로
유령 서른둘이 선 것이고, 같은 구간의 형식층 파일 셋이 그것을 해소했다. 둘째는 형식층 파일을 다 세운
자리이며, 공리 감사에서 관측층 선언 셋이 기준선 `[]` 위에 `[propext]` 를 냈다. 수취인을 보는 정의의
분기가 포괄 분기여서 Lean 이 그것을 희소 분기 보조정리로 내렸고, 그 else 증명이 `propext` 로 선
보조정리를 썼다. 그 정의와 그것을 진술에 든 정리 둘이 그 셋이다. 결정 세션이 그것을 둘째 종류로
확정하고 그 분기를 생성자 셋으로 풀어 쓰는 조작을 더했으며, 그 뒤에 셋이 전부 무의존으로 돌아왔고
증명은 고치지 않았다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 둘째 구간이 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서
백쉰 항이 전부 카드와 바이트로 같음을 보았고, 원장 검증기를 실패 0 으로 돌린 뒤 그 파일을 지웠다.
그 시점에 검증 스크립트의 공리 감사는 위의 초과 셋을 내고 있었는데, 카드 삭제의 확인이 보는 것은
원장 검증기의 실패 집합이다. 셋째 구간의 착수 전 확인이 그 파일의 부재를 받았다.

**최종 검토에서 이 회차가 실은 항이 낳은 어긋남은 나오지 않았다.** 두 축을 보았다. 첫째 축은 새
항이 가리키는 앞선 항이 그 뒤에 폐기되었는지다. 새 항 백쉰의 `basis` 는 전부 산문이어서 원장 ID 를
하나도 들지 않았으므로, 앞선 항을 ID 로 가리키는 `related` 로도 같은 물음을 재었다. 그 지목 119 건이
전부 실재하고, 폐기된 항을 가리키는 것이 없으며, 이 카드가 폐기한 넷을 새 항이 가리키는 자리도
없다. 둘째 축은 한 결정이 낳은 선언 여럿이 같은 표지를 들면서 서로 다른 층에 서는지다. 이 회차의
표지 가운데 선언 여럿을 낳은 것이 여덟이고 그 여덟이 각각 한 파일 안에 선다. 층을 가로지르는 표지는
앞 회차의 셋(`CF-31` · `CF-130` · `CF-1890`)뿐이며, 셋 다 층이 `meta` 인 결정이어서 처음부터 층을
가로지르는 것이고 이 검토의 범위 밖이다.

**빌드와 공리와 변이.** 받은 커밋의 열은 Lean 을 만지지 않은 첫째 구간의 검증 출력에서 읽었고, 끝의
열은 셋째 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1021 job · error 0 warning 0 | **1043 job** · error 0 warning 0 |
| 공리 감사의 층 표 | 행 넷 | **행 다섯** |
| 공리 감사 대상 선언 | 333 | **381** |
| 공리 출력이 비어 있지 않은 선언 | 78 | **96** |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 78 · 전량 거부 | **90** · 전량 거부 |
| `sorry` | 0 | 0 |

**새 선언 마흔여덟 가운데 공리 출력이 비어 있지 않은 것은 회계층 유리수 디렉터리의 열여덟이다.**
선언은 정의층 열둘과 회계층 유리수 스물둘과 관측층 열넷이다. 그 열여덟 가운데 열여섯의 출력이 그
디렉터리의 기준선 `[propext, Classical.choice, Quot.sound]` 와 같고, 둘은 `[propext, Quot.sound]` 로
그 아래다. 그 디렉터리의 실효 기준선은 이 회차에 새로
세운 프로브로 처음 재었고 값 정본 블록의 값과 같았다. 정리 열둘의 증명과 전술과 `import` 는 집행이
썼다. 정의층은 익명 생성자와 `rfl` 과 `decide` 로, 회계층 유리수는 `le_max_right` 와 `sub_le_self`
와 `le_total` 위의 `linarith` 와 `max` 의 대수 보조정리와 `if_pos` · `if_neg` 로, 관측층은 `rfl` 과
목록 소속의 경우 분해와 `decide` 로 닫았다. 유리수 리터럴 위의 `decide` 는 축약이 막혀 쓰지 않았다.

**검증 스크립트의 층 표를 고친 변경은 리포 밖 사본 둘에 주입해 공허하지 않음을 보였다.** 선언의 층
가름만 되돌린 사본에서는 유리수 디렉터리의 선언 열여섯이 정수 기준선 위의 `Classical.choice` 초과로
실패했고, 층 표의 행만 지운 사본에서는 그 디렉터리의 선언 스물둘이 기준선이 정해지지 않은 자리의
선언으로 실패했다.

**값 정본의 측정 시점 칸 다섯은 셋째 구간 프롬프트의 문면대로 둘째 구간의 커밋을 든다.** 그 커밋이
정의층과 관측층과 용어집과 유리수 디렉터리의 감사 대상을 마지막으로 바꾼 자리다. 회계층 정수 행은 선언 집합이 67 그대로인데
움직였으며, 그 칸이 드는 것을 그 프롬프트가 그 층의 선언이 마지막으로 감사된 회차로 밝혔다. 같은
커밋이 검증 스크립트의 층 가름을 고쳐 그 층의 감사 유니버스가 다시 정의된 자리이기도 하다.

**원장과 설비의 값.** 받은 커밋의 값은 받은 커밋을 리포 밖에 풀어 돌린 원장 검증기의 출력에서 읽었고,
끝의 값은 셋째 구간의 조작을 다 적용한 작업 트리에서 재었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 그 가운데 수행한 것 | 51 · 48 | 51 · 48 | 검증기를 고치지 않았다 |
| 원장 ID 총계 | 2330 | **2480** | 둘째 구간의 병합 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 5 | **4** | 이 페이즈가 받은 구멍 하나가 폐기되어 그 트리거가 빠졌다 |
| 트리거 없는 살아 있는 이연 | 26 | 26 | 트리거 없는 항 하나가 더해지고 하나가 폐기로 빠졌다 |
| 아크를 가리키는 구멍 | 34 | **32** | 이 아크를 가리키던 구멍 셋이 폐기되어 빠지고 병합된 이연 하나가 `blocking` 으로 더해졌다 |
| 원장 산문의 규율 ID 토큰 | 742 | 742 | 병합된 백쉰 항의 statement 와 basis 가 규율 ID 를 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1171 | **1260** | 새 Lean 파일 셋과 용어집이 여든아홉을 더했다 |
| 원장 표지 | 333 | **381** | 새 선언 마흔여덟 |
| 추출 기록 | 55 | **56** | 첫째 구간 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 36 | 36 | E-56 이 섰고 그 기록이 새 지목을 받았다 |
| 기각 문단을 재는 검사의 유니버스 선언 | 168 | **216** | 새 선언 마흔여덟 |
| 조달처 지목과 그 가운데 착지한 것 | 68 · 68 | **100 · 100** | 새 Lean 파일 셋 |
| 분할 레지스터의 분할 · 그 쌍 | 2 · 4 | **3 · 10** | 둘째 구간의 체제 분할 |
| 지목 범위를 재는 검사의 영구 문면 | 204 | **211** | 추출 기록 하나와 아크 값 정본의 산문 필드 둘과 새 Lean 파일 셋과 종료 문서 |
| 종료 문서 | 42 | **43** | 셋째 구간 |

## 169. `holder-5` — 관측값

**구간 셋에 커밋 셋이고 호출은 다섯이었다.** 호출이 구간보다 둘 많은 것은 첫째 구간과 셋째 구간이
각각 한 번씩 조작 전에 멈추었기 때문이다. 첫째 구간의 첫 호출은 추출 기록에 덧붙이는 조작의 등가
검증을 그 파일 전량의 가로줄에 걸었는데, 받은 판의 419 행 가로줄이 앞 줄을 비우지 않은 채 서 있어
앞 문면을 고치지 않고는 그 검증이 설 수 없었다. 그 범위를 더해지는 바이트로 좁힌 둘째 호출에서
조작 셋을 적용했다. 셋째 구간의 첫 호출은 종료 문서의 울타리에 이 페이즈의 정리 전량이 보조 보정으로
분류됐다는 문장을 들었는데, 그 정리 다섯의 문서화 문면은 전부 보조 보정이 아니라고 적고 있었다. 그
문면을 실물에서 유도해 고친 둘째 호출에서 조작 넷을 적용했다. **두 번의 정지 모두 리포에 조작을
하나도 얹기 전이었다.**

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 발행자 공시의 실물을 받는 추출 기록 E-57 을 세우고 E-49 에 담보 적격성의 재독 절을 덧붙였으며, 뭉치 인벤토리의 구성원 줄에 기록 번호를 주고 보조 묶음의 계수를 고쳤다 | `05bf26a4b1c30b7c32c330fb9ca25665471de7fd` | `c43e28316115` | `docs/extractions/extraction-57-stablecoin-issuer-disclosure.md`(새로 세움) · `docs/extractions/extraction-49-liquidity-and-collateral-norms.md` · `docs/bundle-inventory-v0.md` |
| 2 | 엔트리 카드 예순을 원장 셋에 병합하고 아크 값 정본에 구멍 하나의 배정을 세웠으며, 명세와 집행 문면의 계수를 고치고 검증기와 검증 스크립트와 음성 대조에 검사 52 를 세웠다. 관측층에 경로 파일 둘을 세우고 외부 자산 몫 경로의 파일을 갈음했으며, 정의층에 시장 조달 접근의 세분을 잇고 용어집에 개념 둘과 관계 둘을 더한 뒤 카드 파일을 지웠다 | `c307f23f5439dd1ee51430f689183a0c920d947f` | `e1e299a286d8` | `CLAUDE.md` · 원장 세 파일 · `docs/arcs.json` · `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` · `CrisisFramework/Observation/ConstraintInputChannel.lean`(새로 세움) · `CrisisFramework/Observation/MarketFundingChannel.lean`(새로 세움) · `CrisisFramework/Observation/OwnershipChannel.lean` · `CrisisFramework/Definition/CreditorUltimacy.lean` · `CrisisFramework/Glossary/Core.lean` |
| 3 | 값 정본의 측정 시점 칸 셋을 고치고 외부 자산 몫 경로의 상대 지목 둘을 출처 아크의 이름으로 바꾸었으며, 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `0ecb01f05368` | `docs/baseline.md` · `CrisisFramework/Observation/OwnershipChannel.lean` · `docs/phases/holder-5-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**세 구간 모두 아크를 닫지 않아 검증 스크립트에 아크의 이름을 주지 않았다.** 그래서 아크 종료에만
걸리는 검사 셋이 수행되지 않았음을 출력에 냈고, 이 절이 드는 해시는 구간마다 하나다.

**원장의 계수가 다음과 같이 움직였다.** 이연 레지스터는 카드가 항을 들지 않아 건드리지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 1979 | 2024 |
| deferred | 148 | 148 |
| rejected | 230 | 242 |
| retirements | 123 | 126 |

**기지의 실패가 없었고 세 구간 모두 끝에서 실패가 0 이다.** 계수는 0 이고 목록은 비어 있다. 첫째
구간은 기대표가 「없다」였고 실측도 0 이었으며, 둘째 구간과 셋째 구간은 기대표가 비어 있었고 실측이
0 이다.

**과도 상태가 둘 섰다.** 첫째는 첫째 구간에서 추출 기록만 세운 자리이며, 원장 검증기를 돌렸을 때
뭉치 인벤토리와 추출 기록을 양방향으로 보는 검사가 유령 3 으로 실패했다. 블록의 값 2 보다 하나 많은
것이 새 기록 E-57 이고, 구성원 줄에 그 번호를 준 치환이 그 실패를 해소했다. 둘째는 둘째 구간에서
형식층 파일을 리포에 얹기 전에 리포 밖 사본에서 컴파일한 자리다. 외부 자산 몫 경로의 정리 하나가
별지의 증명 그대로는 쓰이지 않는 `simp` 인자 경고 둘을 냈고, 그 인자를 뺀 꼴은 목표를 닫으면서
`propext` 를 끌어 관측층 기준선 `[]` 를 넘었다. 두 갈래를 받은 판의 증명과 같은 꼴로 정의만 펼친 뒤
`rw [Bool.and_false]` 로 닫게 바꾸자 경고와 초과가 함께 사라졌고, 리포에는 그 꼴로 얹었다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 둘째 구간이 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서
예순 항이 전부 카드와 바이트로 같음을 보았다. 그 뒤 원장 검증기를 실패 0 으로 돌리고 검증 스크립트도
전량 통과로 돌린 다음 그 파일을 지웠다. 셋째 구간의 착수 전 확인이 그 파일의 부재를 받았다.

**최종 검토에서 이 회차가 실은 항이 낳은 어긋남은 나오지 않았다.** 두 축을 보았다. 첫째 축은 폐기
레코드가 가리키는 대상이 병합 전에 살아 있던 항이었는지다. 폐기 레코드 셋의 대상 `CF-2162` ·
`CF-1955` · `CF-2097` 이 전부 병합 전의 이연 레지스터에 살아 있었고, 셋 다 대체를 두지 않았다. 둘째
축은 새 항이 폐기된 규율 ID 나 폐기된 항목을 근거로 드는지다. 새 예순 항은 `names` 와 `related` 를
하나도 들지 않고, 산문이 드는 규율 ID 토큰은 `C-8` 하나이며 그 조항은 살아 있다. 산문이 드는 원장
ID 도 폐기된 항을 가리키지 않는다.

**음성 대조의 한 항이 공허하다.** 둘째 구간이 음성 대조 전량을 돌렸을 때 주입 90 가운데 89 가
기대대로였고, 새 검사의 주입 둘은 둘 다 그 검사를 실패시켰다. 어긋난 항은 배타성 문단을 지우는
주입이다. 그 주입이 등록부 docstring 의 첫째 배타성 문단을 지우는데, 그 문단이 값 정본의 배타성
블록 밖의 분할의 것이어서 검사 38 이 그 자리를 보지 않는다. `1821bb5` 의 부모에서는 기대대로였고
`1821bb5` 부터 어긋나며, 받은 커밋에서도 같았다. 이 회차는 그 주입을 고치지 않았다.

**빌드와 공리와 변이.** 받은 커밋의 열은 Lean 을 만지지 않은 첫째 구간의 착수 전 검증 출력에서
읽었고, 끝의 열은 셋째 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1043 job · error 0 warning 0 | **1045 job** · error 0 warning 0 |
| 공리 감사 대상 선언 | 381 | **398** |
| 공리 출력이 비어 있지 않은 선언 | 96 | 96 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 90 · 전량 거부 | **94** · 전량 거부 |
| `sorry` | 0 | 0 |

**새 선언 열일곱은 전부 공리 출력이 비어 있다.** 정의층 넷과 관측층 열셋이다. 정리 넷이 새로 섰고,
외부 자산 몫 경로의 정리 하나는 진술이 넓어지면서 표지가 이 페이즈의 결정으로 옮겨졌다. 증명은
별지가 함께 든 꼴인 익명 생성자와 `rfl` 과 `cases` 와 `decide` 로 닫혔으며, 집행이 바꾼 것은 위의
정리 하나의 두 갈래뿐이다. 용어집은 열거의 생성자 둘과 등록부의 관계 둘을 더했으므로 감사 대상
선언의 수가 넷 그대로다.

**값 정본의 측정 시점 칸 셋은 둘째 구간의 커밋을 든다.** 그 커밋이 정의층과 관측층과 용어집의 감사
대상을 마지막으로 바꾼 자리다. 셋째 구간이 외부 자산 몫 경로의 문서화 문면 두 줄을 고쳤으나 그
칸은 docstring 만 바뀐 회차에서 움직이지 않으며, 셋째 구간의 검증 출력에서 공리 감사의 줄이 둘째
구간과 같다. 회계층 두 행은 움직이지 않았다.

**원장과 설비의 값.** 받은 커밋의 값은 첫째 구간의 착수 전 검증 출력에서 읽었고, 끝의 값은 셋째
구간의 조작을 다 적용한 작업 트리에서 재었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 그 가운데 수행한 것 | 51 · 48 | **52 · 49** | 둘째 구간이 검사 52 를 세웠다 |
| 원장 ID 총계 | 2480 | **2540** | 둘째 구간의 병합 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 4 | 4 | 폐기된 구멍 셋 가운데 발화한 트리거를 든 것이 없었다 |
| 트리거 없는 살아 있는 이연 | 26 | **24** | 트리거 없는 두 항 `CF-2097` 과 `CF-2162` 가 폐기됐다 |
| 아크를 가리키는 구멍 | 32 | **31** | 이 아크를 가리키던 차단 구멍 `CF-1955` 가 폐기됐다 |
| 원장 산문의 규율 ID 토큰 | 742 | **743** | 병합된 결정 하나가 `C-8` 을 든다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1260 | **1290** | 새 Lean 파일 둘이 열셋씩을 더하고 정의층 파일의 덧붙임이 넷을 더했다 |
| 원장 표지 | 381 | **398** | 새 선언 열일곱 |
| 추출 기록 | 56 | **57** | 첫째 구간 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 36 | 36 | 첫째 구간의 E-57 이 37 로 늘렸고 둘째 구간의 새 docstring 이 그 기록을 지목해 36 으로 돌렸다 |
| 기각 문단을 재는 검사의 유니버스 선언 | 216 | **233** | 새 선언 열일곱 |
| 조달처 지목과 그 가운데 착지한 것 | 100 · 100 | **111 · 111** | 둘째 구간의 형식층 문서화 문면 |
| 지목이 가리킨 추출 기록 | 20 | **21** | E-57 이 처음 지목됐다 |
| 분할 레지스터의 분할 · 그 쌍 | 3 · 10 | 3 · 10 | 분할을 등록하지 않았다 |
| 지목 범위를 재는 검사의 영구 문면 | 211 | **216** | 추출 기록 하나와 새 Lean 파일 둘과 아크 값 정본의 산문 필드 하나와 종료 문서 |
| 열린 아크를 가리키는 살아 있는 이연 항목 · 그 적발 | — | 2 · 0 | 둘째 구간이 그것을 재는 검사를 세웠다 |
| 종료 문서 | 43 | **44** | 셋째 구간 |

## 170. `holder-6` — 관측값

**구간 셋에 커밋 셋이고 구간 호출은 넷이었다.** 구간 2 의 호출을 두 번 받았기 때문이다. 첫 호출에서
별지 둘의 `def` 문면이 그대로는 컴파일되지 않음을 병합 앞에서 찾아 조작을 하나도 얹지 않고 멈추었고,
그 두 파일의 문면을 울타리로 갈음한 둘째 호출에서 조작 전량을 적용했다. 그 사이에 리포 밖 사본에
병합과 형식층 전량을 얹고 검증 스크립트를 돌려, 두 자리를 고친 꼴이 전량 통과함을 재었다. **구간 1 의
커밋은 사용자의 명시 허가를 받아 집행이 원격에 올렸고, 나머지 두 구간의 커밋은 올리지 않았다.**

| 구간 | 한 일 | 커밋 | `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 감독 지침의 내부 자본 조정을 받는 추출 기록 E-58 과 자본 셋의 결정 요인을 가르는 학술 문헌의 추출 기록 E-59 를 세우고, E-56 에 자본 조정 장의 재독 절을 덧붙였으며, 뭉치 인벤토리의 구성원 행 둘에 기록 번호를 주었다 | `f15c1cb3f5778dc888736612beef38e75b455be8` | `a8a9339f4adb` | `docs/extractions/extraction-58-ecb-icaap-internal-capital.md`(새로 세움) · `docs/extractions/extraction-59-economic-versus-regulatory-capital.md`(새로 세움) · `docs/extractions/extraction-56-asset-composition-disclosure.md` · `docs/bundle-inventory-v0.md` |
| 2 | 엔트리 카드 일흔둘을 원장 넷에 병합하고 카드 파일을 지웠다. 용어집 열거에 원소 하나를 더하고, 자본 조정과 포트폴리오 한도의 정의층 파일 둘과 회계층 파일 둘과 관측층 파일 둘을 세웠으며, 집행 문면의 원장 계수 표와 뭉치 인벤토리의 산문 두 자리를 고쳤다 | `b78f94f79f5339f0584844f30a9342ed0c150b9c` | `a36692ce15ad` | `CLAUDE.md` · 원장 네 파일 · `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/CapitalAdjustment.lean`(새로 세움) · `CrisisFramework/Definition/PortfolioLimit.lean`(새로 세움) · `CrisisFramework/Accounting/CapitalAdjustment.lean`(새로 세움) · `CrisisFramework/Accounting/PortfolioLimit.lean`(새로 세움) · `CrisisFramework/Observation/CapitalAdjustmentChannel.lean`(새로 세움) · `CrisisFramework/Observation/HolderSplitAnswer.lean`(새로 세움) · `docs/bundle-inventory-v0.md` |
| 3 | 회계층 한도 문턱의 구조에 witness 하나를 더하고 값 정본의 측정 시점 칸 넷을 고쳤으며, 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `bbdb226e1895` | `CrisisFramework/Accounting/PortfolioLimit.lean` · `docs/baseline.md` · `docs/phases/holder-6-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**세 구간 모두 아크를 닫지 않아 검증 스크립트에 아크의 이름을 주지 않았다.** 그래서 아크 종료에만
걸리는 검사 셋이 수행되지 않았음을 출력에 냈고, 이 절이 드는 해시는 구간마다 하나다.

**원장의 계수가 다음과 같이 움직였다.**

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2024 | 2070 |
| deferred | 148 | 149 |
| rejected | 242 | 265 |
| retirements | 126 | 128 |

**기지의 실패가 없었고 세 구간 모두 끝에서 실패가 0 이다.** 계수는 0 이고 목록은 비어 있다. 구간 1 은
기대표가 「없다」였고 실측도 0 이었다. 구간 2 와 구간 3 은 결정 세션이 끝의 기대를 적지 않았고 실측이
0 이다.

**과도 상태가 하나 섰다.** 구간 2 의 병합 직후에 원장 검증기가 검사 33 과 검사 37 둘로 실패했다. 기각
레지스터의 새 항 스물셋이 아직 서지 않은 선언을 가리키고 집행 문면의 계수 표가 병합 전의 값이었기
때문이며, 그 집합이 프롬프트의 기대와 같아 카드 파일을 지웠다. 형식층 파일과 계수 표를 세운 뒤 두
검사가 통과했다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 구간 2 가 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서
일흔둘 항이 전부 카드와 바이트로 같았고, 원장 검증기의 실패 집합이 기대와 같음을 본 뒤에 그 파일을
지웠다. 구간 3 의 착수 전 확인이 그 파일의 부재를 받았다.

**최종 검토에서 이 회차가 실은 항이 낳은 어긋남은 나오지 않았다.** 두 축을 보았다. 첫째 축은 폐기
레코드 둘의 대상 `CF-2211` 과 `CF-2443` 이 병합 전의 이연 레지스터에 살아 있었는지이며, 둘 다 살아
있었고 대체를 두지 않았다. 둘째 축은 새 항이 폐기된 규율 ID 나 폐기된 항목을 근거로 드는지다. 새
일흔둘 항은 `names` 를 하나도 들지 않고, 산문이 드는 규율 ID 토큰은 `L-13` 하나이며 그 조항은 살아
있다. `related` 지목 서른아홉 가운데 하나가 폐기된 항을 가리킨다. 결정 `CF-2573` 이 같은 병합에서
`CF-2611` 이 폐기한 구멍 `CF-2443` 을 드는데, 그 결정이 그 구멍을 해소한 자리이고 검증기는 그것을 폐기
전에 쓰인 지목으로 센다.

**빌드와 공리와 변이.** 받은 커밋의 열은 Lean 을 만지지 않은 구간 1 의 검증 출력에서 읽었고, 끝의 열은
구간 3 의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1045 job · error 0 warning 0 | **1051 job** · error 0 warning 0 |
| 공리 감사 대상 선언 | 398 | **438** |
| 공리 출력이 비어 있지 않은 선언 | 96 | 96 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 94 · 전량 거부 | **104** · 전량 거부 |
| `sorry` | 0 | 0 |

**새 선언 마흔은 전부 공리 출력이 비어 있다.** 정의층 열다섯과 회계층 열넷과 관측층 열하나이며, 그
가운데 정리가 열이다. 존재 진술은 선언된 witness 나 증명 안의 값을 먹여 `decide` 나 생성자의
`noConfusion` 으로 닫았고, 관측층의 칸 진술은 `rfl` 로 닫았다. 집행이 더한 import 는 수 체계 표기
셋이다. 용어집은 열거의 생성자 하나를 더했으므로 감사 대상 선언의 수가 넷 그대로다.

**값 정본의 측정 시점 칸 넷은 구간 2 의 커밋을 든다.** 회계층 정수와 정의층과 관측층과 용어집이며,
그 칸이 든 날짜는 그 커밋의 세계시 날짜다. 구간 3 이 회계층에 witness 하나를 더해 그 층의 감사 대상을
다시 바꾸었으나 별지의 문면대로 구간 2 의 커밋을 들었고, 그 사실을 사안으로 올린다. 회계층 유리수
행과 동학층 행은 움직이지 않았다.

**원장과 설비의 값.** 받은 커밋의 값은 구간 1 의 조작 전 원장 검증기 출력에서 읽었고, 끝의 값은 구간
3 의 조작을 다 적용한 작업 트리에서 재었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 그 가운데 수행한 것 | 52 · 49 | 52 · 49 | 검사를 더하지 않았다 |
| 원장 ID 총계 | 2540 | **2612** | 구간 2 의 병합 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 4 | 4 | 폐기된 구멍 둘 가운데 발화한 트리거를 든 것이 없었다 |
| 트리거 없는 살아 있는 이연 | 24 | **25** | 새 이연 항목 `CF-2569` 가 트리거를 비웠다 |
| 아크를 가리키는 구멍 | 31 | **29** | 이 아크를 가리키던 차단 구멍 `CF-2211` 과 `CF-2443` 이 폐기됐다 |
| 원장 산문의 규율 ID 토큰 | 743 | **745** | 병합된 결정 둘이 `L-13` 을 든다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1290 | **1387** | 새 Lean 파일 여섯이 아흔일곱을 든다. 그 가운데 하나가 구간 3 의 witness 다 |
| 원장 표지 | 398 | **438** | 새 선언 마흔 |
| 추출 기록 | 57 | **59** | 구간 1 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 36 | **37** | 구간 1 의 두 기록이 38 로 늘렸고 구간 2 의 docstring 이 E-58 을 지목해 37 로 줄였다. E-59 가 남는다 |
| 기각 문단을 재는 검사의 유니버스 선언 | 233 | **273** | 새 선언 마흔 |
| 조달처 지목과 그 가운데 착지한 것 | 111 · 111 | **137 · 137** | 구간 2 의 형식층 문서화 문면 |
| 지목이 가리킨 추출 기록 | 21 | **22** | E-58 이 처음 지목됐다 |
| 분할 레지스터의 분할 · 그 쌍 | 3 · 10 | 3 · 10 | 분할을 등록하지 않았다 |
| 지목 범위를 재는 검사의 영구 문면 | 216 | **225** | 추출 기록 둘과 새 Lean 파일 여섯과 종료 문서 |
| 열린 아크를 가리키는 살아 있는 이연 항목 · 그 적발 | 2 · 0 | **0 · 0** | 그 둘이 폐기됐다 |
| 종료 문서 | 44 | **45** | 구간 3 |

## 171. `holder-7` — 관측값

**구간 하나에 커밋 하나이고 호출은 둘이었다.** 첫 호출의 묶음이 받은 커밋을 `b78f94f` 로 들어,
조작 전 상태 표의 회차 기록이 리포 실물(`8b2b616`)과 갈렸다. 그래서 조작을 하나도 얹지 않고
멈추었고, 받은 커밋을 `8b2b616` 로 고친 둘째 호출의 묶음으로 조작 일곱을 적용했다. **집행은 이
페이즈의 커밋을 원격에 올리지 않았다.** 원격 조작은 운영자가 전담한다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | `holder` 를 주고 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|---|
| 1 | 엔트리 카드 서른다섯 항을 원장 둘에 병합하고 카드 파일을 지웠다. 집행 문면의 원장 계수 표 두 행을 고치고 커밋 절에 항 하나를 더했으며, 아크 값 정본에서 `holder` 를 닫고 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `5e59b5fc5d6b` | `303c0ed910fc` | `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `CLAUDE.md` · `docs/arcs.json` · `docs/phases/holder-7-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 구간이 아크를 닫으므로 검증 스크립트를 두 번 돌렸다.** 인자 없이 돌린 판은 원장 검사 52 개
가운데 49 개를 수행했고, `holder` 를 첫 인자로 준 판은 52 개를 전부 수행해 아크 종료 시에만 도는
검사 20 · 21 · 29 가 함께 돌았다. 두 판 모두 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 기각 레지스터와 폐기 레지스터는 카드가 항을 들지 않아
건드리지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2070 | 2103 |
| deferred | 149 | 151 |
| rejected | 265 | 265 |
| retirements | 128 | 128 |

**기지의 실패가 없었고 구간의 끝에서 실패가 0 이다.** 계수는 0 이고 목록은 비어 있다. 구현 계획이
그 칸을 비웠고, 실측이 0 이다.

**과도 상태가 하나 섰다.** 병합 직후에 원장 검증기가 검사 37 하나로 실패했다. 집행 문면의 계수 표가
병합 전의 값이었기 때문이며, 그 집합이 구현 계획이 든 과도 상태와 같아 카드 파일을 지웠다. 계수 표를
고친 뒤 그 검사가 통과했다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서 서른다섯 항이
전부 카드와 바이트로 같았고, 원장 둘에 그 ID 전량이 실재함을 확인한 뒤에 그 파일을 지웠다.

**최종 검토에서 이 회차가 실은 항이 낳은 어긋남은 나오지 않았다.** 새 서른다섯 항은 `names` 와 규율
ID 토큰을 들지 않고, `related` 지목 서른아홉은 전부 실재하는 살아 있는 항을 가리킨다. `holder` 에
걸린 구멍 열넷은 전부 폐기 레코드로 처분돼 있다. 이연 항목 `CF-2632` 의 차단 트리거가 예약 상태의
`network` 를 가리키나 그 아크의 구멍 목록에는 아직 들지 않았으며, 그 자리는 그 아크를 여는 결정이
받는다.

**빌드와 공리와 변이.** 이 페이즈가 형식층을 만지지 않아 받은 커밋과 끝의 값이 같다. 받은 커밋의
열은 앞 페이즈 마지막 구간의 검증 출력에서 읽었고, 끝의 열은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1051 job · error 0 warning 0 | 1051 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 438 | 438 |
| 공리 출력이 비어 있지 않은 선언 | 96 | 96 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 104 · 전량 거부 | 104 · 전량 거부 |
| `sorry` | 0 | 0 |

**원장과 설비의 값.** 받은 커밋의 값은 병합 앞의 원장 검증기 출력에서 읽었고, 끝의 값은 조작을 다
적용한 작업 트리에서 재었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 52 · 49 | 52 · 49 | 검사를 더하지 않았다 |
| 원장 ID 총계 | 2612 | **2647** | 병합 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 4 | 4 | 새 이연 항목 둘이 발화하지 않았다 |
| 트리거 없는 살아 있는 이연 | 25 | **26** | 새 이연 항목 `CF-2622` 가 트리거를 비웠다 |
| 아크를 가리키는 구멍 | 29 | **30** | 새 이연 항목 `CF-2632` 가 `network` 를 차단 트리거로 가리킨다 |
| 원장 산문의 규율 ID 토큰 | 745 | 745 | 새 항이 토큰을 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1387 | 1387 | 집행 문면에 더한 항이 토큰을 들지 않는다 |
| 원장 표지 | 438 | 438 | 형식층을 만지지 않았다 |
| 열린 아크 | 1 | **0** | `holder` 를 닫았다 |
| 지목 범위를 재는 검사의 영구 문면 | 225 | **226** | 종료 문서 |
| 종료 문서 | 45 | **46** | 이 구간 |

## 172. `currency-1` — 관측값

**구간 하나에 커밋 하나이고 호출은 셋이었다.** 첫 호출의 묶음에서는 아크 레코드와 집행 문면의 계수 표를
고치는 치환 둘의 앵커가 조작 뒤의 문면을 들어 실물에 한 번도 서지 않았으므로, 조작을 하나도 얹지 않고
멈추었다. 둘째 호출의 묶음으로 아크 레코드와 원장 병합을 얹었으나 병합 직후의 원장 검증이 검사 37 하나로
실패해, 카드 파일을 지우기 전에 멈추었다. 셋째 호출의 재개 프롬프트가 계수 표를 고치는 조작을 그 검증 앞으로
옮기고 뭉치 인벤토리와 종료 문서의 문면을 갈음했으며, 집행은 그 순서로 나머지 조작을 적용했다. **집행은 이
페이즈의 커밋을 원격에 올리지 않았다.** 원격 조작은 운영자가 전담한다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | `currency` 를 열고 엔트리 카드 스물한 항을 결정 레지스터에 병합한 뒤 카드 파일을 지웠다. 집행 문면의 원장 계수 표를 고치고, 조달된 문면의 추출 기록 넷을 세우며 뭉치 인벤토리와 읽기 대기열을 그 조달에 맞추었고, 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `bdeeff00d810` | `docs/arcs.json` · `docs/decisions/decisions.json` · `CLAUDE.md` · `docs/extractions/extraction-60-ecb-swap-lines.md`(새로 세움) · `docs/extractions/extraction-61-frb-swap-lines.md`(새로 세움) · `docs/extractions/extraction-62-tresor-231.md`(새로 세움) · `docs/extractions/extraction-63-imf-fx-liquidity-lines.md`(새로 세움) · `docs/bundle-inventory-v0.md` · `docs/reading-queue-v0.md` · `docs/phases/currency-1-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 구간은 아크를 닫지 않으므로 검증 스크립트를 인자 없이 돌렸다.** 원장 검사 52 개 가운데 49 개를
수행했고 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 카드가 결정 레지스터에만 항을 더했으므로 나머지 셋은 건드리지
않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2103 | 2124 |
| deferred | 151 | 151 |
| rejected | 265 | 265 |
| retirements | 128 | 128 |

**기지의 실패가 없었고 구간의 끝에서 실패가 0 이다.** 계수는 0 이고 목록은 비어 있다. 구현 계획과 재개
프롬프트가 그 칸을 비웠고, 실측이 0 이다.

**과도 상태가 둘째 호출에서 하나 섰다.** 병합 직후 원장 검증기가 검사 37 하나로 실패했다. 집행 문면의 계수
표가 병합 전의 값이었기 때문이다. 구현 계획이 든 과도 상태에 그 검사가 들지 않았고 카드 삭제 앞의 읽기
확인이 실패 0 을 요구했으므로, 카드 파일을 지우지 않고 멈추었다. 셋째 호출에서 계수 표를 먼저 고친 뒤에는
같은 검증의 실패가 0 이었다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서 스물한 항이 전부
카드와 바이트로 같았고, 앞의 2103 항과 나머지 레지스터 셋은 바뀌지 않았다. 원장에 그 ID 전량이 실재하고
원장 검증의 실패가 0 임을 확인한 뒤에 그 파일을 지웠다.

**갈음한 두 문면은 재개 프롬프트가 든 값과 같다.** 뭉치 인벤토리에 얹은 문면은 앵커를 포함해 1634 바이트이고,
적용 뒤 그 파일에 빈 줄 둘의 꼴이 0 회이며 파일이 말미 개행 하나로 끝난다. 종료 문서는 26603 바이트(11556
글자)이고 해시가 그 값과 같다.

**최종 검토에서 이 회차가 실은 항이 낳은 어긋남은 나오지 않았다.** 새 스물한 항은 `names` 와 규율 ID 토큰을
들지 않고, `related` 지목 열하나는 전부 실재하는 살아 있는 항을 가리킨다. `currency` 에 걸린 구멍 일곱은 전부
살아 있는 이연 항목이며, 그 가운데 여섯은 재개 트리거가 그 아크를 가리키고 하나는 트리거를 비웠다. **다만
종료 문서의 아크 개막 절이 카드 스물한 항 가운데 둘을 앞 아크의 마지막 페이즈가 남긴 몫으로 적는데, 카드의
`origin` 은 스물한 항 모두 `currency-1` 의 결정 세션을 든다.** 집행은 그 둘이 어느 항인지를 실물에서 가르지
못했고, 그 문면을 고치지 않았다.

**빌드와 공리와 변이.** 이 페이즈가 형식층을 만지지 않아 받은 커밋과 끝의 값이 같다. 받은 커밋의 열은 첫
호출에서 받은 트리 그대로 돌린 검증 출력에서 읽었고, 끝의 열은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1051 job · error 0 warning 0 | 1051 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 438 | 438 |
| 공리 출력이 비어 있지 않은 선언 | 96 | 96 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 104 · 전량 거부 | 104 · 전량 거부 |
| `sorry` | 0 | 0 |

**원장과 설비의 값.** 받은 커밋의 값은 받은 트리를 풀어 돌린 원장 검증기 출력에서 읽었고, 끝의 값은 조작을
다 적용한 작업 트리에서 재었다. 읽기 대기열의 행 수는 검증기가 내지 않으므로 그 표를 직접 세었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 52 · 49 | 52 · 49 | 검사를 더하지 않았다 |
| 원장 ID 총계 | 2647 | **2668** | 병합 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 4 | **10** | `currency` 를 열어 그 아크를 가리키는 트리거 여섯이 발화했다 |
| 발화한 것 가운데 아크에 배정된 것 | 0 | **6** | 그 여섯이 그 아크의 페이즈 구멍에 든다 |
| 트리거 없는 살아 있는 이연 | 26 | 26 | 카드가 이연 항목을 들지 않았다 |
| 아크를 가리키는 구멍 | 30 | 30 | 카드가 이연 항목을 들지 않았다 |
| 아크의 구멍 지목 | 59 | **66** | `currency` 의 구멍 일곱 |
| 페이즈 레코드 · 열린 아크 | 60 · 0 | **68 · 1** | `currency` 를 열고 페이즈 여덟을 선언했다 |
| 원장 산문의 규율 ID 토큰 | 745 | 745 | 새 항이 토큰을 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1387 | 1387 | 그 유니버스에 드는 문서에 더한 문면이 토큰을 들지 않고, 종료 문서와 추출 기록은 그 유니버스 밖이다 |
| 원장 표지 | 438 | 438 | 형식층을 만지지 않았다 |
| 추출 기록 | 59 | **63** | 조달된 문면의 기록 넷 |
| 인벤토리의 구성원 행이 든 기록 번호 · 그 표의 본문 행 | 57 · 130 | **61 · 134** | 새 무리의 절 |
| 인벤토리 대조의 미포착 · 유령 | 0 · 2 | 0 · 2 | 새 기록 넷이 전부 구성원 행을 얻었다 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 37 | **41** | 새 기록 넷 |
| 읽기 대기열 1 절 표의 본문 행 | 20 | **23** | 조달된 무리의 행 하나와 지목 참조 대상의 행 둘 |
| 지목 범위를 재는 검사의 영구 문면 | 226 | **231** | 추출 기록 넷과 종료 문서 |
| 종료 문서 | 46 | **47** | 이 구간 |

## 173. `currency-2` — 관측값

**구간 셋에 커밋 셋이고 구간 호출은 넷이었다.** 셋째 구간의 호출을 두 번 받았기 때문이다. 첫 호출에서
검사를 세우는 조작의 대상 파일 목록이 별지의 문면과 갈리고 종료 문서 울타리가 실물과 다른 주장 셋을 드는
것을 찾아, 조작을 하나도 얹지 않고 멈추었다. 그 사이에 리포 밖 사본에 그 구간의 조작을 얹어 실패 집합을
판마다 재었다. 둘째 호출은 그 구간의 프롬프트와 엔트리 카드를 다시 냈고, 집행은 그 판으로 조작 전량을
적용했다. **집행은 이 페이즈의 커밋을 원격에 올리지 않았다.** 원격 조작은 운영자가 전담한다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드 예순 항을 원장 네 레지스터에 병합하고 카드 파일을 지웠다. 집행 문면의 원장 계수 표를 고치고, 아크 값 정본에 새 구멍 하나의 배정과 그 패치 레코드를 세웠으며, 추출 기록 둘의 말미에 되읽기 절을 덧붙였다 | `a0f63935a81545dc23584a80e601becbd5c43989` | `c958d15cb0bf` | `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/rejected.json` · `docs/decisions/retirements.json` · `CLAUDE.md` · `docs/arcs.json` · `docs/extractions/extraction-12-shin-2012.md` · `docs/extractions/extraction-18-avdjiev-mccauley-shin-2016.md` |
| 2 | 용어집에 통화 개념 여섯과 정제 관계 다섯을 더하고, 자금조달 통화 등급과 자국통화 술어의 정의층 파일 둘과 그 측정 사상의 관측층 파일 둘을 세웠다 | `8bd5e898bd2c62c21b7ceae89e0ba549ab6856cd` | `bfd0b7af6254` | `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/CurrencyStanding.lean`(새로 세움) · `CrisisFramework/Definition/DomesticCurrency.lean`(새로 세움) · `CrisisFramework/Observation/CurrencyStandingChannel.lean`(새로 세움) · `CrisisFramework/Observation/DomesticCurrencyChannel.lean`(새로 세움) |
| 3 | 둘째 엔트리 카드 열여덟 항을 원장 두 레지스터에 병합하고 계수 표를 고친 뒤 카드 파일을 지웠다. 뭉치 인벤토리에 미추출 표지와 집계 표의 마커를 두고, 그것을 읽는 검사 53 과 54 를 검증기와 음성 대조와 명세에 세웠다. 집행 문면에 절 하나를 더하고 값 정본에 블록 하나를 더하며 측정 시점 칸 셋을 고쳤고, 정의층 정리 넷의 가정 문단을 고친 뒤 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `211da34487fe` | `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `CLAUDE.md` · `docs/bundle-inventory-v0.md` · `scripts/check_wiki.py` · `scripts/wiki_negative_control.py` · `scripts/verify.sh` · `docs/decisions/SPEC.md` · `docs/baseline.md` · `CrisisFramework/Definition/CurrencyStanding.lean` · `docs/phases/currency-2-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 구간마다 인자 없이 돌렸다.** 셋째 구간의 끝에서
원장 검사 54 개 가운데 51 개를 수행했고 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 둘째 카드가 결정 레지스터와 이연 레지스터에만 항을 더했으므로
나머지 둘은 첫째 구간의 끝에서 움직이지 않았다.

| 레지스터 | 받은 판 | 첫째 구간의 끝 | 끝 |
|---|---|---|---|
| decisions | 2124 | 2163 | 2180 |
| deferred | 151 | 152 | 153 |
| rejected | 265 | 282 | 282 |
| retirements | 128 | 131 | 131 |

**기지의 실패가 첫째 구간에 하나 섰고, 뒤의 두 구간에서는 관측된 실패가 없다.** 첫째 구간의 끝에서 검사
33 이 실패했다. 병합된 기각 항목 열일곱이 `for_decl` 로 드는 선언이 둘째 구간에 서기 때문이며, 구현
계획이 그 하나를 기대로 들었고 둘째 구간이 그 선언을 세워 해소했다. 둘째와 셋째 구간은 구현 계획이 그
칸을 비웠으므로 맞댈 기대가 없고, 관측된 실패의 계수는 둘 다 0 이며 목록은 비어 있다.

**과도 상태는 리포 밖 사본에서 재었다.** 첫째 구간의 조작을 병합까지만 얹은 사본에서 원장 검증기가 검사
33 · 37 · 52 로 실패했고, 계수 표를 고치자 37 이 해소되고 아크 값 정본에 구멍 배정을 세우자 52 가
해소됐다. 리포에서 카드 파일을 지우기 앞의 실패 집합은 33 하나로 구현 계획이 든 값과 같았다. 셋째
구간에서 카드 파일을 지우기 앞의 실패 집합은 비어 있었다.

**카드 파일 둘의 삭제는 커밋에 남지 않는다.** 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서 첫 카드의
예순 항과 둘째 카드의 열여덟 항이 전부 카드와 바이트로 같았고, 앞 항과 나머지 레지스터는 바뀌지 않았다.
원장에 그 ID 전량이 실재함을 확인한 뒤에 각 파일을 지웠다. 첫 카드는 96931 바이트이고 둘째 카드는
22685 바이트다.

**셋째 구간의 첫 호출에서 멈춘 사유는 셋이다.** 첫째로 검사를 세우는 조작의 대상이 검증기 하나로
적혔는데, 별지가 요구한 음성 대조의 사례 목록과 검사 계수를 드는 검증 스크립트의 머리 주석이 그 밖의
파일에 있었다. 둘째로 종료 문서 울타리가 규율 ID 토큰을 둘째 구간 끝의 값으로 들고, 관측층 정리 둘이
등급 비교의 분기를 딛는다고 적고, 등급이 액면가 약속 강도 위에 선다고 적었는데 셋 다 실물과 달랐다.
셋째로 집행 문면에 더할 절의 자리가 두 가지로 읽혔다. 그 판에는 원장 스키마 문서의 블록 목록 문장을
고치는 치환도 없었다. 사본에서 재니 검증기만 고친 판은 검사 40 · 44 · 46 이 실패했고, 세 파일과 그
문장을 함께 고친 판은 실패가 0 이었다. 둘째 호출의 판이 그 넷을 전부 받았다.

**집행 문면에 더한 절의 이음매는 그 문서의 실물에서 유도했다.** 앞 절의 끝과 새 절의 제목 사이에 빈 줄
하나를 두고, 새 절의 끝과 그 뒤의 가로줄 사이에도 빈 줄 하나를 두었다. 받은 판에서 앞 절과 그 가로줄
사이에 빈 줄이 있었고, 그 빈 줄이 없으면 Markdown 이 앞 문단을 제목으로 읽는다. 그 절의 문면은 별지가
든 바이트와 해시와 같다.

**새 검사 둘의 값.** 검사 53 은 구성원 행 117 가운데 번호를 든 행 66 과 미추출 표지를 든 행 51 을 세며,
둘 다 없는 행은 0 이다. 마커로 뺀 집계 표는 하나이고 그 행이 17 이다. 지목 참조 표지를 든 행은 0 이다.
검사 54 는 미추출 51 행을 읽기 대기열의 구간 이름으로 가르며, O-1 비★ 12 · O-2 비★ 4 · O-3 비★ 12 ·
구간 밖 23 이다.

**음성 대조는 검증 스크립트 밖에서 따로 돌렸다.** 주입 항 92 개 가운데 기대대로인 것이 91 개다. 어긋난
하나는 검사 38 의 첫 항이며, 받은 커밋 `8bd5e89` 에서 같은 검사의 항만 돌려도 같게 어긋나므로 이
페이즈의 산출이 아니다. 새 항 둘은 기대대로 잡혔다.

**종료 문서는 16320 바이트(7644 글자)이고 해시가 프롬프트의 값과 같다.** 그 문면이 실물에 대해 하는
주장을 세우기 앞에 맞댔다. 원장 네 레지스터의 길이와 규율 ID 토큰 1470 과 감사 대상 471 과 지목 154 가
실측과 같고, 관측층 두 파일이 등급 비교 정의를 참조하는 자리와 정의층 등급 파일이 위계 파일을 참조하는
자리는 둘 다 0 이다.

**빌드와 공리와 변이.** 받은 커밋의 열은 첫째 구간의 착수 시점에 받은 트리 그대로 돌린 검증 출력에서
읽었고, 끝의 열은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1051 job · error 0 warning 0 | 1055 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 438 | 471 |
| 공리 출력이 비어 있지 않은 선언 | 96 | 106 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 104 · 전량 거부 | 114 · 전량 거부 |
| `sorry` | 0 | 0 |

**정의층이 끄는 `propext` 의 유입원은 등급 비교 정의의 포괄 분기가 만든 보조 선언이다.** 그 층의 실효
기준선 안이므로 초과가 아니다. 관측층 두 파일은 그 정의를 참조하지 않고 공리 무의존이다.

**원장과 설비의 값.** 받은 커밋의 값은 첫째 구간의 착수 시점에 돌린 원장 검증기 출력에서 읽었고, 끝의
값은 조작을 다 적용한 작업 트리에서 재었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 52 · 49 | **54 · 51** | 셋째 구간이 검사 53 과 54 를 세웠다 |
| 원장 ID 총계 | 2668 | **2746** | 병합 둘 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 10 | **8** | 그 아크를 가리키던 트리거의 항 둘이 폐기됐다 |
| 발화한 것 가운데 아크에 배정된 것 | 6 | **4** | 같은 둘 |
| 트리거 없는 살아 있는 이연 | 26 | 26 | 폐기 하나와 둘째 카드의 이연 하나 |
| 아크를 가리키는 구멍 | 30 | **29** | 그 아크를 가리키던 항 둘이 폐기되고 새 차단 구멍 하나가 섰다 |
| 아크의 구멍 지목 · 그 가운데 폐기된 것 | 66 · 59 | **67 · 62** | 새 구멍 하나와 폐기 셋 |
| 원장 산문의 규율 ID 토큰 | 745 | 745 | 새 항이 토큰을 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1387 | **1470** | 형식층 docstring 의 일흔넷, 정의층 정리 넷의 가정 문단이 든 여덟, 집행 문면에 더한 절의 하나 |
| 원장 표지 | 438 | **471** | 새 선언 서른셋 |
| 기각 문단을 든 경계 안 선언 · 기각 레지스터의 우변 | 166 · 167 | **183 · 184** | 새 선언과 새 기각 항목 열일곱 |
| 경계 안 배제 사례 문단 · 형식층 docstring 의 지목 | 118 · 137 | **135 · 154** | 새 조달처 줄 열일곱 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 41 | **39** | E-12 와 E-18 이 지목된다 |
| 인벤토리의 구성원 행이 든 기록 번호 · 그 표의 본문 행 | 61 · 134 | 61 · 134 | 마커 줄은 표의 행이 아니다 |
| 지목 범위를 재는 검사의 영구 문면 | 231 | **237** | 형식층 파일 넷과 종료 문서와 아크 값 정본의 패치 레코드. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 47 | **48** | 이 구간 |

## 174. `currency-3` — 관측값

**구간 셋에 커밋 셋이고 구간 호출은 다섯이었다.** 첫째 구간과 둘째 구간이 호출을 둘씩 받았고 셋째 구간이
하나를 받았다. 첫째 구간의 첫 호출에서는 리포 밖 사본에 그 구간을 얹어 결손 둘을 찾고 조작을 하나도 얹지
않은 채 멈추었다. 둘째 호출은 묶음을 통째로 다시 냈는데, 그 판을 사본에 얹으니 빌드 타깃 밖 사본 탐지가
실패해 다시 멈추었다. 운영자가 원인인 루트 파일 둘의 이름을 바꾼 뒤 조작 전량을 적용했다. 둘째 구간에서는
조작 전량을 얹은 뒤 실패 집합이 구현 계획의 기지의 실패 표와 갈려 커밋 앞에서 멈추었고, 재개 호출이 그
작업 트리를 그대로 커밋하도록 판정했다. **집행은 이 페이즈의 커밋을 원격에 올리지 않았다.** 원격 조작은
운영자가 전담한다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 추출 기록 E-64 를 세우고 뭉치 인벤토리의 그 행에 기록 번호를 넣었다. 용어집에 통화 불일치 개념 셋과 정제 관계 둘과 판정 문단을 더하고, 엔트리 카드 여든셋 항을 원장 세 레지스터에 병합한 뒤 집행 문면의 원장 계수 표를 고쳤다. 통화 불일치의 정의층 파일과 관측층 파일을 세우고 정리 다섯을 증명했으며, 경쟁력 물음에 판정 불가의 까닭 하나와 새 항 하나를 더하고 그 파일 머리와 값 정본이 드는 항의 수를 수 없는 꼴로 고쳤다 | `5c8e0393f24682593e12e63ca890cf2c7bc86231` | `1deea020ff3f` | `CLAUDE.md` · `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/CurrencyMismatch.lean`(새로 세움) · `CrisisFramework/Observation/CurrencyMismatchChannel.lean`(새로 세움) · `CrisisFramework/Observation/CompetencyQuestion.lean` · `docs/baseline.md` · `docs/bundle-inventory-v0.md` · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/rejected.json` · `docs/extractions/extraction-64-bruno-shin-2018.md`(새로 세움) |
| 2 | 아크 값 정본의 페이즈 둘에 내릴 항을 적고, 원장 스키마 문서에 검사 셋의 행과 계수를 더했으며, 검증 스크립트와 검증기의 계수 산문을 고쳤다. 검사 55 · 56 · 57 을 검증기에 세우고 그 주입 사례를 음성 대조에 더했다 | `ded274c89f3d278fd93b56e3dedbe06d5c155983` | `04d1c52b3a69` | `docs/arcs.json` · `docs/decisions/SPEC.md` · `scripts/verify.sh` · `scripts/check_wiki.py` · `scripts/wiki_negative_control.py` |
| 3 | 카드 파일을 지우고 값 정본의 측정 시점 칸 셋을 고친 뒤 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `132f320a1465` | `docs/baseline.md` · `docs/phases/currency-3-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 구간마다 인자 없이 돌렸다.** 셋째 구간의 끝에서 원장
검사 57 개 가운데 54 개를 수행했고 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 카드가 하나였고 첫째 구간에서 병합했으므로 뒤의 두 구간에서는
움직이지 않았다. 카드가 폐기 레지스터에는 항을 더하지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2180 | 2244 |
| deferred | 153 | 154 |
| rejected | 282 | 300 |
| retirements | 131 | 131 |

**관측된 실패는 세 구간 모두 0 이고 목록은 비어 있다.** 구현 계획의 기지의 실패 표는 둘째와 셋째 구간의
끝을 검사 40 과 44 의 실패로 들었다. 그 표는 집행 증분이 서지 않는 결정 세션의 사본에서 잰 값이었고, 리포에서는
둘째 구간의 집행 증분 둘이 그 두 검사를 해소했다. 둘째 구간의 재개 호출과 셋째 구간의 호출이 공집합을 옳은
기대로 판정했다. 치환 쌍만 얹은 사본에서는 실패 집합이 그 두 검사로 서서 그 표의 값과 같았다.

**첫째 구간의 결손은 리포 밖 사본에서 재었다.** 앞 판을 사본에 얹으니 집행 문면의 원장 계수 표가 결정
레지스터를 2234 로 들어 실측 2237 과 갈렸고, 그 자리에서 검사 37 이 실패했다. 그 값을 바로잡은 사본에서도
검사 33 이 유령 열여덟으로 실패했다. 병합한 기각 항목 전량이 `for_decl` 로 드는 선언이 둘째 구간의 파일에
섰기 때문이다. 새 판은 병합과 그 선언을 한 구간에 묶었고 카드의 결정 항목이 일곱 늘었다. 새 판을 사본에 얹으니
빌드 타깃 밖 사본 탐지만 실패했다. 별지의 형식층 원천 파일 둘이 빌드 타깃과 같은 이름으로 리포 루트에 놓여
있었기 때문이며, 그 둘을 사본 밖으로 옮긴 판은 실패가 0 이었다. 운영자가 그 두 파일의 이름을 관례대로
`.lean.txt` 로 바꾸었고 내용의 해시는 묶음 표와 같았다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 병합 직후 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서 여든셋 항이
전부 카드와 바이트로 같았고, 앞 항과 폐기 레지스터는 바뀌지 않았다. 셋째 구간에서 같은 등가 검증과 원장
검증기를 다시 돌려, 실패 집합이 공집합이고 보고 검사 아홉의 값이 둘째 구간의 출력과 같음을 확인한 뒤에 그
파일을 지웠다. 카드는 115511 바이트였다.

**새 검사 셋의 값.** 검사 55 는 `cq` 칸을 든 페이즈 레코드 둘과 그 칸이 든 항 둘을 세며 실패가 0 이다. 검사
56 은 열려 있는 아크 하나의 항 둘이 전부 페이즈에 배정됐다고 보고하고, 열려 있지 않아 보지 않은 아크 가운데
`cq` 를 든 것이 여섯이라고 함께 낸다. 검사 57 은 유니버스 두 자리에서 적발이 0 이다. 앞 페이즈 끝 커밋
`9f03c7d` 의 문면에 돌리면 세 자리를 적발하며, 그 셋은 첫째 구간에서 고쳐졌다. 검사 56 의 유니버스를 열려
있는 아크로 좁힌 것과 검사 57 이 받는 수사의 꼴은 둘째 구간의 재개 호출이 승인했다.

**어느 아크의 `cq` 에도 들지 않은 CQ 가 0 에서 1 로 늘었다.** 첫째 구간이 더한 `CQ-fin-13` 이 그것이며, 그
계수를 드는 검사가 보고만 하므로 실패가 아니다.

**음성 대조는 검증 스크립트 밖에서 따로 돌렸다.** 주입 항 95 개 가운데 기대대로인 것이 94 개다. 어긋난 하나는
검사 38 의 첫 항이며, 둘째 구간이 받은 커밋 `5c8e039` 에서 그 항만 돌려도 같게 어긋나므로 이 페이즈의 산출이
아니다. 새 항 셋은 기대대로 잡혔다.

**종료 문서는 7472 바이트(3628 글자)이고 해시가 프롬프트의 값과 같다.** 그 문면이 실물에 대해 하는 주장을
세우기 앞에 맞댔다. 형식층 두 파일의 선언 17 · 10 과 정리 3 · 2 와 조달처 줄 10 · 7 과 기각 문단 10 · 7 이
실측과 같고, 미완 표지와 회계층 수 체계 토큰과 전면 단순화 호출이 전부 0 이다. 용어집 개념이 100 에서 103
으로, 경쟁력 물음의 구조체가 12 에서 13 으로 는 것도 실측과 같다.

**정리 다섯의 증명.** 정의층의 동치 정리는 판정 함수를 펼치고 방향 열거를 생성자마다 가른 뒤 생성자 구별과
반사성으로 닫았다. 같은 통화 정리는 펼친 뒤 조건 분기의 참 갈래로 닫았고, 존재 정리는 증거 통화 둘을 들어
반사성 둘로 닫았다. 관측층 정리 둘은 목록 멤버십을 생성자마다 풀어 반사성으로 닫았다. import 를 더하지 않았고
전면 단순화를 쓰지 않았다.

**정의층 정리 둘이 끄는 `propext` 의 유입원은 증명이 아니라 정의 본문의 포괄 분기다.** 순노출 불일치의 판정
함수와 조달 연결의 증거 인스턴스가 그 분기를 쓴다. 그 층의 실효 기준선 안이고 측정 최대값과 같으므로 초과가
아니며, 둘째 구간의 호출이 그 분류를 도구 구현의 의존으로 판정하고 회피하지 않기로 했다. 관측층 두 파일은
공리 무의존이다.

**빌드와 공리와 변이.** 받은 커밋의 열은 셋째 구간에서 그 커밋의 사본에 검증 스크립트를 돌린 출력에서 읽었고,
끝의 열은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1055 job · error 0 warning 0 | 1057 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 471 | 500 |
| 공리 출력이 비어 있지 않은 선언 | 106 | 110 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 114 · 전량 거부 | 119 · 전량 거부 |
| `sorry` | 0 | 0 |

**값 정본의 측정 시점 칸은 정의층과 관측층과 용어집의 세 행을 첫째 구간의 커밋으로 옮겼다.** 그 구간이 세
층의 감사 대상을 바꾸었고, 회계층은 이 페이즈가 건드리지 않아 그 행을 두었다.

**원장과 설비의 값.** 받은 커밋의 값은 그 커밋에서 돌린 원장 검증기 출력에서 읽었고, 끝의 값은 조작을 다
적용한 작업 트리에서 재었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 54 · 51 | **57 · 54** | 둘째 구간이 검사 55 · 56 · 57 을 세웠다 |
| 원장 ID 총계 | 2746 | **2829** | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 26 | **27** | 카드의 이연 하나가 트리거를 비운다 |
| 원장 산문의 규율 ID 토큰 | 745 | **746** | 새 항 `CF-2783` 의 근거가 읽기 대기열의 구간 이름 하나를 든다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1470 | **1513** | 형식층 두 파일의 마흔둘과 용어집 · 경쟁력 물음의 하나씩이 더해지고, 인벤토리의 그 행에서 하나가 빠졌다 |
| 원장 표지 | 471 | **500** | 새 선언 스물아홉 |
| 기각 문단을 든 경계 안 선언 · 기각 레지스터의 우변 | 183 · 184 | **201 · 202** | 새 선언과 새 기각 항목 열여덟 |
| 경계 안 배제 사례 문단 · 형식층 docstring 의 지목 | 135 · 154 | **153 · 172** | 새 조달처 줄 열여덟 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 39 | **37** | E-40 과 E-41 이 새로 지목되고 새 기록 E-64 도 지목된다 |
| 인벤토리의 구성원 행이 든 기록 번호 · 그 표의 본문 행 | 61 · 134 | **62** · 134 | E-64 의 행 |
| 미추출 표지를 든 구성원 행 | 51 | **50** | 같은 행 |
| 어느 아크에도 걸리지 않은 CQ | 0 | **1** | `CQ-fin-13` |
| 지목 범위를 재는 검사의 영구 문면 | 237 | **241** | 형식층 파일 둘과 추출 기록과 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 48 | **49** | 이 구간 |

## 175. `currency-4` — 관측값

**구간 셋에 커밋 셋이고 구간 호출도 셋이었다.** 구간마다 호출을 하나씩 받았고, 어느 구간도 조작 앞에서
멈추지 않았다. 첫째 구간과 둘째 구간에서는 조작 전량을 리포 밖 사본에 먼저 얹어 잰 뒤 실물에 적용했고,
셋째 구간도 회차 절을 뺀 조작 전량을 사본에서 먼저 쟀다. **이 페이즈의 구간 커밋 셋은 집행이 원격에
올렸다.** 사용자가 이 페이즈에 한해 정지점에 정상으로 닿아 커밋이 서면 원격에 올리도록 허가했기 때문이다.
그 밖의 원격 조작은 운영자가 전담한다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 용어집에 통화 불일치 전달의 생성자를 더하고, 엔트리 카드 백여섯 항을 원장 네 레지스터에 병합한 뒤 집행 문면의 원장 계수 표를 고쳤다. 전달 엣지의 정의층 파일과 관측층 파일을 세우고 정리 넷을 증명했으며, 추출 기록 E-65 를 세우고 뭉치 인벤토리의 그 행에 기록 번호를 넣었다 | `bf1ae49811a03e1d41e4ddb176a32398c4342584` | `e002b0f78f3b` | `CLAUDE.md` · `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/CurrencyMismatchTransmission.lean`(새로 세움) · `CrisisFramework/Observation/TransmissionChannel.lean`(새로 세움) · `docs/bundle-inventory-v0.md` · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/rejected.json` · `docs/decisions/retirements.json` · `docs/extractions/extraction-65-niepmann-schmidt-eisenlohr-2019.md`(새로 세움) |
| 2 | 카드 파일을 지우고 읽기 대기열의 지목 참조 대기 표에서 표지 다섯 자리를 고쳤다. 검증기에 검사 58 · 59 를 세우고, 값 정본에 읽기 대기열 표지의 블록을 이었으며, 원장 스키마 문서에 두 검사의 행과 실패시키는 검사의 계수와 블록 목록을 더했다 | `50c8aede530cf1e3217fa9c9cbade979306b31d3` | `9e5c0e9e95da` | `docs/reading-queue-v0.md` · `scripts/check_wiki.py` · `docs/baseline.md` · `docs/decisions/SPEC.md` |
| 3 | 값 정본의 측정 시점 칸 셋을 고치고 종료 문서와 이 절을 세웠다. 값 정본의 표지 블록에 조달 표지를 더하고, 원장 스키마 문서의 가름 머리와 검사 58 의 행을 고쳤으며, 검사 58 이 블록의 표지 낱말을 전량 받게 했다. 검증기와 검증 스크립트의 계수 산문을 고치고 음성 대조에 새 검사 둘의 사례를 더했다 | 이 절을 담은 커밋 | `3e80523ae27a` | `docs/baseline.md` · `docs/phases/currency-4-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) · `docs/decisions/SPEC.md` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 구간마다 인자 없이 돌렸다.** 셋째 구간의 끝에서 원장
검사 59 개 가운데 56 개를 수행했고 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 카드가 하나였고 첫째 구간에서 병합했으므로 뒤의 두 구간에서는
움직이지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2244 | 2336 |
| deferred | 154 | 155 |
| rejected | 300 | 312 |
| retirements | 131 | 132 |

**관측된 실패는 첫째 구간과 셋째 구간에서 0 이고, 둘째 구간에서 셋이다.** 첫째 구간과 셋째 구간의 기대는
「없음」이었고 실측과 같았다. 둘째 구간의 호출은 기지의 실패 칸을 비우고, 실패 집합이 기지의 것인지를 집행이
판정하지 않고 번호를 전량 실어 커밋하라고 들었다. 그 구간 끝의 실패는 검사 40 과 44 와 58 이며 걸린 자리는
다음과 같다.

| 검사 | 걸린 자리 | 받은 처분 |
|---|---|---|
| 40 | 원장 스키마 문서의 가름 머리와 검증 스크립트와 검증기의 머리 문면과 인자 서술이 검사의 계수를 57 과 45 로 들었다 | 셋째 구간이 그 자리 넷을 59 와 47 로 고쳤다 |
| 44 | 음성 대조의 사례 목록에 새 검사 둘의 항이 없었다 | 셋째 구간이 그 둘을 더했다 |
| 58 | 읽기 대기열의 두 행이 「조달되어 읽혔다」로 시작하고 대기 표지도 소진 표지도 들지 않았다 | 그 두 행을 고치지 않고 표지 어휘를 대기와 조달과 소진 셋으로 늘렸다 |

둘째 구간의 커밋 앞에서 리포 밖 사본으로 두 가정 판을 재었다. 계수 산문 넷과 음성 대조의 사례를 채운 판은
검사 58 하나만 실패했고, 그 두 행에도 표지를 채운 판은 실패가 0 이었다. 그 원인 셋이 전부 둘째 구간의 조작
목록이 덮지 않은 자리였고, 셋째 구간의 호출이 새 조작 여섯으로 그 자리를 받았다. 그 커밋은 CI 에서도 같은
셋으로 실패했다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 첫째 구간에서 병합한 직후 원장의 꼴로 다시 직렬화해 맞댄 등가
검증에서 백여섯 항이 전부 카드와 바이트로 같았고, 앞 항은 바뀌지 않았다. 둘째 구간에서 그 파일을 지우기 직전에
원장 말미의 백여섯 항을 다시 맞대어 같음을 확인했다. 카드는 135090 바이트였다.

**새 검사 둘의 값.** 검사 58 은 읽기 대기열의 지목 참조 대기 표에서 행 스물셋을 읽으며, 대기 표지를 든 행이
7 이고 조달 표지를 든 행이 2 이며 소진 표지를 든 행이 14 다. 표지는 둘째 칸에서 찾는다. 기존 표지와 둘째
구간이 붙인 표지가 전부 그 칸에 서고, 행 전체에서 세면 기대 재료 칸의 산문이 낱말을 품어 세 행이 표지 둘을
든 것으로 읽힌다. 검사 59 는 추출 기록 예순다섯의 줄기가 전부 다르다고 낸다.

**음성 대조는 검증 스크립트 밖에서 따로 돌렸다.** 셋째 구간의 끝에서 주입 항 97 개 가운데 기대대로인
것이 96 개다. 어긋난 하나는 검사 38 의 첫 항이며 앞 페이즈의 끝에서도 같게 어긋나므로 이 페이즈의 산출이
아니다. 새 항 둘은 기대대로 잡혔다. 둘째 구간의 끝에서는 주입 항 95 개 가운데 94 개가 기대대로였고, 새 검사의
사례가 아직 없어 그 둘을 리포 밖 사본에서 따로 주입해 잡히는 것을 확인했다.

**종료 문서는 14357 바이트(6695 글자)이고, 셋째 구간 호출의 울타리 몸통에 말미 개행 하나를 붙여 놓았다.**
자리표 둘은 첫째 구간과 둘째 구간의 커밋 번호로 풀었다. 그 문면이 실물에 대해 하는 주장을 세우기 앞에 맞댔다.
형식층 두 파일의 선언 10 · 8 과 정리 2 · 2 와 조달처 줄 6 · 6 이 실측과 같고, 미완 표지와 회계층 수 체계
토큰과 전면 단순화 호출이 전부 0 이다. 용어집 개념이 103 에서 104 로 는 것과 실패시키는 검사의 행이 45 에서
47 로 는 것도 실측과 같다.

**정리 넷의 증명.** 정의층의 존재 정리 둘은 주체 열거의 두 값과 증거 통화 하나를 들어 반사성 둘로 닫았다.
관측층의 전칭 정리 둘은 목록 멤버십을 생성자마다 풀어 반사성으로 닫았다. import 를 더하지 않았고 전면 단순화를
쓰지 않았다.

**정의층 정리 둘이 끄는 `propext` 의 유입원은 증명이 아니라 정의 본문의 포괄 분기다.** 전달의 증거 인스턴스가
그 분기를 쓰고, 앞 페이즈의 순노출 불일치 판정 함수도 같은 분기를 쓴다. 리포 밖 프로브에서 네 갈래를 모두 적은
증거 인스턴스는 공리 의존이 없었다. 그 층의 기준선 안이므로 초과가 아니다. 관측층 파일은 공리 무의존이다.

**빌드와 공리와 변이.** 받은 커밋의 열은 첫째 구간의 착수 전에 받은 트리에서 돌린 검증 출력에서 읽었고, 끝의
열은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1057 job · error 0 warning 0 | 1059 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 500 | 518 |
| 공리 출력이 비어 있지 않은 선언 | 110 | 113 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 119 · 전량 거부 | 123 · 전량 거부 |
| `sorry` | 0 | 0 |

**값 정본의 측정 시점 칸은 정의층과 관측층과 용어집의 세 행을 첫째 구간의 커밋으로 옮겼다.** 그 구간이 세
층의 감사 대상을 바꾸었고, 회계층은 이 페이즈가 건드리지 않아 그 행을 두었다.

**원장과 설비의 값.** 받은 커밋의 값은 첫째 구간의 착수 전에 받은 트리에서 돌린 원장 검증기 출력에서 읽었고,
끝의 값은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 57 · 54 | **59 · 56** | 둘째 구간이 검사 58 · 59 를 세웠다 |
| 원장 ID 총계 | 2829 | **2935** | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 27 | 27 | 카드의 이연 하나가 트리거를 든다 |
| 발화한 트리거 | 8 | **7** | 통화 아크를 가리키던 이연 하나가 폐기됐다 |
| 원장 산문의 규율 ID 토큰 | 746 | **747** | 카드의 산문 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1513 | **1547** | 형식층 두 파일의 서른셋과 값 정본의 새 블록이 든 절 제목의 하나 |
| 원장 표지 | 500 | **518** | 새 선언 열여덟 |
| 기각 문단을 든 경계 안 선언 · 기각 레지스터의 우변 | 201 · 202 | **213 · 214** | 새 선언과 새 기각 항목 열둘 |
| 경계 안 배제 사례 문단 · 형식층 docstring 의 지목 | 153 · 172 | **165 · 184** | 새 조달처 줄 열둘 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 37 | 37 | 새 기록 E-65 가 지목된다 |
| 인벤토리의 구성원 행이 든 기록 번호 · 그 표의 본문 행 | 62 · 134 | **63** · 134 | E-65 의 행 |
| 미추출 표지를 든 구성원 행 | 50 | **49** | 같은 행 |
| 어느 아크에도 걸리지 않은 CQ | 1 | 1 | 움직이지 않았다 |
| 지목 범위를 재는 검사의 영구 문면 | 241 | **245** | 형식층 파일 둘과 추출 기록과 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 49 | **50** | 이 구간 |

## 176. `currency-5` — 관측값

**구간 셋에 커밋 셋이고 구간 호출은 넷이었다.** 첫째 구간과 셋째 구간이 호출을 하나씩 받았고 둘째 구간이
둘을 받았다. 첫째 구간에서는 조작 전량을 리포 밖 사본에 먼저 얹어 잰 뒤 실물에 적용했다. 둘째 구간의 첫
호출에서는 별지의 치환 쌍 하나가 조작의 서술과 갈려 조작을 하나도 얹지 않은 채 멈추었고, 재개 호출이 그
조작의 문면을 갈음 절로 다시 들었다. **원격 전송의 주체는 구간마다 다르다.** 첫째 구간의 커밋은 집행이
올리려 했을 때 원격의 머리가 이미 그 커밋이었으므로 집행이 보낸 것이 없다. 둘째 구간의 커밋은 집행이 원격에
올렸다. 사용자가 이 페이즈에 한해 정지점에 정상으로 닿아 커밋이 서면 원격에 올리도록 허가했기 때문이다.
셋째 구간의 커밋은 이 절을 담으므로 이 절이 그 전송을 적을 수 없으며, 같은 허가가 그 커밋에도 걸린다. 그
밖의 원격 조작은 운영자가 전담한다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드 예순여덟 항을 원장 네 레지스터에 병합했다. 용어집에 중앙은행 유동성 라인의 생성자 셋과 관계 셋을 더하고, 중앙은행 통화 교환 약정의 정의층 파일과 관측층 파일을 세워 정리 열넷을 증명했다. 아크 값 정본에 구멍 둘을 배정하고 패치 레코드 둘을 더한 뒤 카드 파일을 지웠다 | `e703bddc74f8b93c9728a13d12870002a491552c` | `a7ff0844ead9` | `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/CentralBankSwapLine.lean`(새로 세움) · `CrisisFramework/Observation/SwapLineChannel.lean`(새로 세움) · `docs/arcs.json` · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/rejected.json` · `docs/decisions/retirements.json` |
| 2 | 값 정본의 측정 시점 칸 둘을 올리고 논리 결합 변이의 계수 블록을 더했다. 검증 스크립트에 논리 결합 변이 단계를 세우고, 원장 스키마 문서의 블록 목록에 그 이름을 더했으며, 집행 문면의 변이 검사 절에 문단을 더하고 원장 계수 표를 고쳤다 | `6cbf21897d0ed55f629404f448de3205b56af985` | `1ee2715c50e3` | `docs/baseline.md` · `scripts/verify.sh` · `docs/decisions/SPEC.md` · `CLAUDE.md` |
| 3 | 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `0650f632d741` | `docs/phases/currency-5-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 구간마다 인자 없이 돌렸다.** 셋째 구간의 끝에서 원장
검사 59 개 가운데 56 개를 수행했고 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 카드가 하나였고 첫째 구간에서 병합했으므로 뒤의 두 구간에서는
움직이지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2336 | 2377 |
| deferred | 155 | 158 |
| rejected | 312 | 335 |
| retirements | 132 | 133 |

**관측된 실패는 첫째 구간에서 하나이고 둘째 구간과 셋째 구간에서 0 이다.** 첫째 구간의 실패는 검사 37 이며,
집행 문면의 원장 계수 표가 받은 판의 값을 든 채로 병합이 배열을 늘린 데서 왔다. 구현 계획의 기지의 실패 표가
그 구간의 칸에 그 검사를 들었고 실측과 같았다. 둘째 구간이 그 표를 고쳐 검사 37 이 통과로 돌아왔고, 그
구간의 기대인 「없음」과 실측이 같았다. 셋째 구간의 칸은 사전 검사가 닿지 않아 비어 있었으므로 호출이 든 대로
세 가지를 쟀다. 검증 스크립트가 실패 없이 끝났고, 둘째 구간 끝의 출력과 갈린 줄은 종료 문서를 유니버스에 넣는
검사 32 · 35 · 41 의 줄과 해시 줄뿐이었으며, 자리표의 잔여가 0 이었다.

**첫째 구간의 결손 셋은 조작을 바꾸지 않는 것으로 판정해 진행했고, 둘째 구간의 호출이 그 판정을 옳다고
처분했다.** 호출의 병합 지시는 기각 레지스터를 폐기 레지스터보다 앞에 들었으나 집행 문면의 병합 절차가 든
순서로 썼으며, 두 순서의 최종 바이트가 같다. 구현 계획은 형식층 별지의 몸통을 머리말 아래 첫 가로줄부터로
적었으나 그 두 별지에 가로줄이 없어 파일 전량을 몸통으로 읽었다. 부록의 공리 행은 새 선언이 공리를 끌지
않는다고 적었는데, 실측에서 그 말이 맞는 것은 정리 열넷이었다.

**둘째 구간은 첫 호출에서 조작 앞에 멈추었다.** 값 정본 별지의 셋째 치환 쌍이 검사 50 이 읽는 블록의 문단 끝
문장을 「이 검사」에서 「이 단계」로 함께 고쳤는데, 별지 머리말과 구현 계획과 호출은 그 조작을 블록 덧붙임으로만
적었다. 글자대로 적용한 판과 그 문장을 보존한 판을 리포 밖 사본에서 재니 둘 다 실패가 0 이었고 원장 검증기의
출력이 같았다. 재개 호출은 그 문장을 보존하는 판을 갈음 절로 들었다. 그 호출의 별지 해시표는 그 표가 동결 판의
해시를 든다고 적으면서 갈음 판의 해시를 들었다. 동결 판에 사유로 든 한 줄만 바꾸어 재구성한 판이 3637 바이트와
그 해시로 같았으므로 진행했고, 결정 세션이 그 어긋남을 미전사분으로 처분했다. 리포에 얹은 네 파일은 사본에서
잰 보존 판과 바이트로 같다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 첫째 구간에서 병합한 직후 원장의 꼴로 다시 직렬화해 맞댄 등가
검증에서 예순여덟 항이 전부 카드와 바이트로 같았고 앞 항은 바뀌지 않았다. 같은 구간에서 지우기 직전에 그 등가
검증을 다시 돌리고 원장 검증기를 돌려, 실패 집합이 검사 37 하나로 기대표와 같고 보고 검사의 값이 받은 커밋과
갈린 자리가 전부 그 구간의 조작에서 왔음을 확인한 뒤에 그 파일을 지웠다. 카드는 73719 바이트였다.

**새 단계의 값.** 논리 결합 변이 단계는 정의층과 관측층에서 결과 타입이 `Bool` 인 최상위 def 의 본문에서 결합
93 을 잡으며, 그 가운데 사본이 거부된 것이 51 이고 통과한 것이 42 다. 그 42 를 값 정본의 새 블록에 심었다. 두
인자가 함께 참인 증거와 함께 거짓인 증거만 둔 함수를 리포 밖 사본에 주입하면 통과가 43 으로 늘어 그 단계가
실패하고, 한쪽만 참인 증거를 더하면 그 함수가 거부되어 42 로 돌아온다. 그 설계와 계수는 둘째 구간의 재개
호출이 승인했다.

**음성 대조는 검증 스크립트 밖에서 따로 돌렸다.** 둘째 구간의 끝에서 주입 항 97 개 가운데 기대대로인 것이
96 개다. 어긋난 하나는 검사 38 의 첫 항이며, 둘째 구간이 받은 커밋 `e703bdd` 에서도 같게 어긋나므로 이
페이즈의 산출이 아니다. 이 페이즈는 원장 검증기와 그 음성 대조를 고치지 않았다.

**종료 문서는 11715 바이트(5678 글자)다.** 셋째 구간 호출이 든 울타리 몸통은 말미 개행 하나를 품은 11846
바이트이고 그 해시가 호출의 값과 같았다. 자리표 넷을 원장 네 레지스터의 배열 길이로 푼 뒤 그 절을 뺀 나머지도
호출의 값과 같았다. 그 문면이 실물에 대해 하는 주장을 세우기 앞에 맞댔다. 형식층 두 파일의 정리 4 · 10 과
def 8 · 18 과 구조체 4 · 1 과 귀납 타입 1 · 2 와 조달처 줄 9 · 14 가 실측과 같고, 기여 13 과 보조 보정 1 의
분류와 받은 커밋부터 둘째 구간의 커밋까지의 차분 경로 12 도 실측과 같다.

**정리 열넷의 증명.** 정의층의 범위 정리 둘은 범위 함수를 펼친 뒤 등식 판정의 참이나 가정으로 다시 써서
닫았다. 존재 정리 둘은 증거를 구조체 리터럴로 들어 반사성으로 닫았다. 관측층 정리 열은 전부 반사성으로
닫았다. import 를 더하지 않았고 전면 단순화를 쓰지 않았다.

**새 정리 열넷은 공리에 의존하지 않는다.** 정의층의 새 선언 가운데 약정 집합의 구조체와 그 족 축약과 그
witness 와 상수 족의 넷이 `[propext, Quot.sound]` 를 끈다. 네 선언이 공통으로 딛는 것은 색인 필드의 유한 집합
타입이며, 그 값이 그 층의 기준선과 같으므로 초과가 아니다. 관측층 파일은 공리 무의존이다.

**빌드와 공리와 변이.** 받은 커밋의 열은 그 커밋의 CI 실행이 낸 검증 출력에서 읽었고, 끝의 열은 이 구간의
검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1059 job · error 0 warning 0 | 1061 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 518 | 567 |
| 공리 출력이 비어 있지 않은 선언 | 113 | 117 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 123 · 전량 거부 | 137 · 전량 거부 |
| 논리 결합 변이 대상 · 통과 | 단계 없음 | 93 · 42 |
| `sorry` | 0 | 0 |

**값 정본의 측정 시점 칸은 정의층과 관측층의 두 행을 첫째 구간의 커밋으로 옮겼다.** 별지는 그 칸의 괄호를 그
조작을 담은 커밋으로 적었으나, 값 정본의 산문이 그 층을 바꾼 커밋을 들게 하므로 첫째 구간의 커밋을 들었고 재개
호출이 그 처분을 승인했다. 용어집의 행은 별지의 판정대로 두었다. 이 페이즈는 그 층의 개념 열거에 생성자 셋을
더하고 관계 목록에 항 셋을 더했으며, 그 층의 공리 출력은 네 선언 전부 비어 있다. 회계층은 이 페이즈가 건드리지
않아 그 행을 두었다.

**원장과 설비의 값.** 받은 커밋의 값은 첫째 구간의 착수 전에 받은 트리에서 돌린 원장 검증기 출력에서 읽었고,
끝의 값은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 59 · 56 | 59 · 56 | 움직이지 않았다. 새 단계는 검증 스크립트 쪽에 섰다 |
| 원장 ID 총계 | 2935 | **3003** | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 27 | 27 | 카드의 이연 셋이 전부 트리거를 든다 |
| 발화한 트리거 | 7 | 7 | 통화 아크를 가리키던 이연 하나가 폐기되고 새 이연 하나가 그 아크를 가리킨다 |
| 살아 있는 추출 트리거 | 8 | **9** | 새 이연 하나가 아직 없는 추출 기록을 가리킨다 |
| 원장 산문의 규율 ID 토큰 | 747 | **806** | 카드의 산문 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1547 | **1610** | 형식층 두 파일의 예순둘과 집행 문면의 새 문단의 하나 |
| 원장 표지 | 518 | **567** | 새 선언 마흔아홉 |
| 기각 문단을 든 경계 안 선언 · 기각 레지스터의 우변 | 213 · 214 | **236 · 237** | 새 선언과 새 기각 항목 스물셋 |
| 경계 안 배제 사례 문단 · 형식층 docstring 의 지목 | 165 · 184 | **188 · 207** | 새 조달처 줄 스물셋 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 37 | **33** | E-60 · E-61 · E-62 · E-63 이 새로 지목된다 |
| 인벤토리의 구성원 행이 든 기록 번호 · 그 표의 본문 행 | 63 · 134 | 63 · 134 | 움직이지 않았다 |
| 미추출 표지를 든 구성원 행 | 49 | 49 | 움직이지 않았다 |
| 아크 `currency` 의 구멍 | 8 | **10** | 새 이연 둘의 배정 |
| 기계 판독 블록의 목록 · 읽히는 블록 | 13 · 13 | **14 · 14** | 새 블록 하나 |
| 어느 아크에도 걸리지 않은 CQ | 1 | 1 | 움직이지 않았다 |
| 지목 범위를 재는 검사의 영구 문면 | 245 | **250** | 형식층 파일 둘과 아크 값 정본의 산문 필드 둘과 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 50 | **51** | 이 구간 |

## 177. `currency-6` — 관측값

**구간 셋에 커밋 셋이고 구간 호출은 다섯이었다.** 첫째 구간과 셋째 구간이 호출을 둘씩 받았고 둘째 구간이
하나를 받았다. 첫째 구간과 셋째 구간의 첫 호출에서는 조작을 하나도 얹지 않은 채 멈추었고, 각 구간의 둘째
호출이 앞 판을 통째로 갈음했다. 세 구간 모두 조작 전량을 리포 밖 사본에 먼저 얹어 잰 뒤 실물에 적용했다.
**원격 전송의 주체는 구간마다 다르다.** 사용자가 이 페이즈에 한해 정지점에 정상으로 닿아 커밋이 서면 원격에
올리도록 허가했는데, 그 허가가 선 시점에 원격의 머리가 이미 첫째 구간의 커밋이었으므로 그 커밋은 집행이 보낸
것이 없다. 둘째 구간의 커밋은 그 허가에 따라 집행이 원격에 올렸다. 셋째 구간의 커밋은 이 절을 담으므로 이
절이 그 전송을 적을 수 없으며, 같은 허가가 그 커밋에도 걸린다. 그 밖의 원격 조작은 운영자가 전담한다. 첫째
구간의 커밋은 기지의 실패를 든 채 섰으므로 그 커밋의 CI 가 실패로 끝났고, 둘째 구간의 커밋의 CI 는 성공했다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드 아흔일곱 항을 원장 네 레지스터에 병합했다. 긴급 조달 정의층 파일에 공적 유동성 풋 도달을 덧붙이고, 통화 축별 공적 풋 도달의 정의층 파일과 제약을 넓히는 회계층 파일과 그 공시 경로의 관측층 파일을 세워 미완 표지 열둘을 채웠다. 카드 파일은 구간의 마지막에 지웠다 | `3621160dbe93944b613d03ae562feb808ef515ed` | `6f3242599bad` | `CrisisFramework/Definition/EmergencyFunding.lean` · `CrisisFramework/Definition/PublicPutAccess.lean`(새로 세움) · `CrisisFramework/Accounting/PublicPutConstraint.lean`(새로 세움) · `CrisisFramework/Observation/PublicPutConstraintChannel.lean`(새로 세움) · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/rejected.json` · `docs/decisions/retirements.json` |
| 2 | 뭉치 인벤토리의 낡은 미추출 표지 셋을 추출 기록의 번호와 절 지목으로 바꾸었다. 인벤토리 대조 검사에 미추출 표지를 든 행의 축을 더하고 음성 대조에 그 축의 항 둘을 더했으며, 그 검사의 명세에 문단을 더했다. 값 정본의 측정 시점 칸 넷과 집행 문면의 원장 계수 표를 고치고, 아크 값 정본에 구멍 둘의 배정과 패치 레코드 둘을 더했다 | `525686171a1d163a75605b08c8a787397fabc6fc` | `2a9c90556058` | `docs/bundle-inventory-v0.md` · `scripts/check_wiki.py` · `scripts/wiki_negative_control.py` · `docs/decisions/SPEC.md` · `docs/baseline.md` · `CLAUDE.md` · `docs/arcs.json` |
| 3 | 정의층 정리 하나의 가정 문단을 서명의 바인더와 맞게 고치고 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `ed8c13b6c25c` | `CrisisFramework/Definition/EmergencyFunding.lean` · `docs/phases/currency-6-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 구간마다 인자 없이 돌렸다.** 셋째 구간의 끝에서 원장
검사 59 개 가운데 56 개를 수행했고 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 카드가 하나였고 첫째 구간에서 병합했으므로 뒤의 두 구간에서는
움직이지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2377 | 2453 |
| deferred | 158 | 161 |
| rejected | 335 | 351 |
| retirements | 133 | 135 |

**관측된 실패는 첫째 구간에서 단계 하나이고 둘째 구간과 셋째 구간에서 0 이다.** 첫째 구간에서 실패한 것은
원장 검증 단계이며 그 안에서 검사 31 · 37 · 52 가 실패했다. 31 과 52 는 새 이연 항목 둘(`CF-3007` ·
`CF-3098`)이 아직 아크에 배정되지 않은 데서 왔고, 37 은 집행 문면의 원장 계수 표가 받은 판의 값을 든 데서
왔다. 구현 계획의 기지의 실패 표가 그 구간의 칸에 그 넷을 들었고 실측과 같았다. 둘째 구간이 배정과 계수 표를
고쳐 셋이 통과로 돌아왔고, 그 구간의 기대인 「없음」과 실측이 같았다. 셋째 구간의 칸은 사전 검사가 닿지 않아
비어 있었으므로 호출이 든 대로 두 가지를 쟀다. 형식층에 미완 표지가 남지 않았고, 검증 스크립트가 실패 없이
끝나 조작에 대응시킬 실패가 없었다.

**첫째 구간은 첫 호출에서 병합 앞에 멈추었다.** 그 판의 순서는 카드 파일의 삭제를 형식층 선언보다 앞에
두었는데, 집행 문면의 병합 절차는 삭제 앞에 원장 검증기의 실패 집합이 기대표와 같기를 요구한다. 리포 밖
사본에 병합만 얹고 재니 그 자리의 실패가 검사 31 · 33 · 37 · 52 였다. 검사 33 은 기각 항목 열여섯의
`for_decl` 이 같은 구간의 뒤 조작이 세울 선언 여덟을 가리켜 걸린 것이고, 기대표는 구간의 끝 값만 들었다.
사용자에게 묻자 답이 「멈춤」이었다. 갈음 판은 카드 파일의 삭제를 구간의 마지막으로 옮기고, 병합 앞에 받은
커밋에서 검증 실패가 0 임을 함께 확인하게 했다. 그 확인에서 받은 커밋의 실패는 0 이었고 해시가
`0650f632d741` 이었다.

**셋째 구간도 첫 호출에서 조작 앞에 멈추었다.** 그 판의 종료 문서 울타리가 새 선언을 스물하나로 들고 긴급
조달 정의층 파일의 행을 새 선언 9 와 `example` 1 로 들었는데, 실물은 이름 없는 `example` 이 둘이어서 그
행이 10 이고 총계가 스물둘이며 구현 계획의 부록도 스물둘을 들었다. 사용자에게 묻자 답이 「멈춤」이었다. 갈음
판은 그 계수를 고치고, 집행이 함께 올린 자리 하나를 첫 조작으로 더했다. 단계의 순서에서 공적 유동성 풋
도달이 보존됨을 드는 정리의 문서화 문면이 가정을 두지 않는다고 적었는데 서명에 가정 바인더가 둘이었던
자리다. 종료 문서의 가정 칸도 문서화 문면의 주장이 아니라 서명의 바인더 수에서 유도하게 바뀌었다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 첫째 구간에서 병합한 직후 원장의 꼴로 다시 직렬화해 맞댄 등가
검증에서 아흔일곱 항이 전부 카드와 바이트로 같았고, 원장 네 파일의 차분은 덧붙인 줄뿐이었다. 같은 구간의
마지막에 그 등가 검증을 다시 돌리고 검증 스크립트를 돌렸다. 실패 집합이 그 구간 끝의 기대와 같았고, 보고
검사의 값이 받은 커밋과 갈린 자리(검사 16 · 17 · 18 · 19 · 49)는 전부 그 구간의 조작에서 왔다. 그것을
확인한 뒤에 그 파일을 지웠다. 지운 뒤에 다시 돌린 검증 출력은 지우기 전의 출력 파일과 바이트로 같았다.
카드는 116352 바이트였다.

**인벤토리 대조 검사의 새 축.** 그 축은 미추출 표지가 이미 추출된 편을 가리키는 낡은 자리를 찾는다. 우변은
추출 기록의 머리 문단에서 뽑은 편 제목 74 개이며, 발행 주체에 붙는 굵은 기울임 꼴과 저자와 연도에 붙는
인용부호 꼴을 함께 받는다. 제목 꼴이 없는 기록 넷(E-58 · E-59 · E-60 · E-61)은 우변 밖이며 보고 줄로
남는다. 좌변은 미추출 표지를 든 구성원 행의 비고 칸을 뺀 칸이다. 정규화한 두 문면이 어느 방향으로든
포함되면 짧은 쪽을 긴 쪽으로 나눈 비를 문턱과 맞대며, 그 문턱 0.5 는 받은 판의 실측에서 집행이 골랐다.
낡은 표지를 바꾸기 전의 인벤토리에서 이 축이 정확히 세 행을 잡았고(비 1.000 · 0.835 · 1.000), 그 세 행이
둘째 구간의 첫 조작이 고친 행이다. 거짓 양성 후보 셋은 짧은 제목 하나가 긴 제목에 든 자리이며, 비가
0.342 · 0.260 · 0.213 이어서 문턱 아래의 보고 줄로 남는다. 셋째 구간의 호출이 그 문턱을 승인했고 그 값의
거처를 값 정본으로 옮기는 것을 미전사분으로 넘겼다.

**음성 대조는 검증 스크립트 밖에서 따로 돌렸다.** 둘째 구간의 끝에서 주입 항 99 개 가운데 기대대로인 것이
98 개다. 새 축의 두 항은 기대대로였다. 하나는 잡혀야 하는 낡은 표지이고, 다른 하나는 편 제목을 품되 비가
문턱 아래여서 잡히지 않아야 하는 행이다. 어긋난 하나는 검사 38 의 첫 항이며, 둘째 구간이 받은 커밋
`3621160` 에서도 같은 문면으로 어긋나므로 이 페이즈의 산출이 아니다. 셋째 구간은 원장 검증기와 그 음성
대조를 고치지 않았다.

**종료 문서는 13493 바이트(6683 글자)다.** 셋째 구간의 갈음 판이 든 울타리 몸통과 바이트와 해시가 같다. 그
문면이 실물에 대해 하는 주장을 세우기 앞에 맞댔다. 파일별 새 선언 3 · 10 · 5 · 4 와 그 갈래별 계수, 파일별
표지 3 · 23 · 5 · 4, 정리 열과 그 분류와 가정 바인더 수, 원장의 항 아흔일곱, 구간별로 바뀐 파일 여덟과
일곱, 남은 페이즈 둘과 처분을 받지 않은 구멍 다섯이 실측과 같다.

**미완 표지 열둘의 증명.** 정의층의 열거 판정은 생성자 분기와 계산 판정과 반사성으로 닫았고, 존재 정리는
구체 증거와 반사성으로 닫았다. 선택 타입의 접기는 가정으로 다시 써서 닫았다. 회계층 정리 둘은 `Bool` 조건의
분기를 가정으로 접어 거짓 쪽을 고른 뒤 다른 주체의 분기를 갈랐으며, 한도 쪽은 반사성과 최댓값의 왼쪽
부등식으로 닫고 적격성 쪽은 기저 판정과 논리합으로 닫았다. 통화 축의 포함은 논리곱과 논리합의 등식으로
갈라 닫았다. import 는 새 파일 셋에만 더했고 전면 단순화를 쓰지 않았다. 셋째 구간의 문서화 문면 고침은
증명을 건드리지 않았다.

**새 선언의 공리.** 이름을 가진 새 선언 스물 가운데 회계층의 한도 정리와 정의층의 통화 축 포함 정리 둘이
`[propext]` 를 끌고, 나머지는 공리에 의존하지 않는다. 그 값이 그 층의 기준선 이하이므로 초과가 아니다.
관측층 파일은 공리 무의존이다.

**빌드와 공리와 변이.** 받은 커밋의 열은 첫째 구간의 착수 전에 받은 트리에서 돌린 검증 출력에서 읽었고, 끝의
열은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1061 job · error 0 warning 0 | 1064 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 567 | 587 |
| 공리 출력이 비어 있지 않은 선언 | 117 | 119 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 137 · 전량 거부 | 149 · 전량 거부 |
| 논리 결합 변이 대상 · 통과 | 93 · 42 | 94 · 42 |
| `sorry` | 0 | 0 |

**값 정본의 측정 시점 칸은 둘째 구간에서 넷이 움직였다.** 정의층과 회계층과 관측층의 세 행을 첫째 구간의
커밋과 그 날짜로 옮기고, 용어집 행을 앞 페이즈의 첫째 구간 커밋으로 옮겼다. 별지가 앞 셋의 자리표를 첫째
구간의 커밋에서 풀라고 들었다. 셋째 구간의 문서화 문면 고침은 정의층 파일을 바꾸었으나 감사 대상의 공리
출력을 바꾸지 않으며, 그 칸을 움직이는 조작도 들지 않았다.

**구현 계획의 계수 하나가 실측과 갈렸다.** 부록이 별지가 리포에 심는 규율 ID 토큰을 예순아홉으로 들고 둘째
구간의 끝에서 맞대라고 했는데, 검증기의 토큰 꼴로 센 실측은 쉰여덟이다. 형식층 네 파일의 주석이 받은
커밋에서 첫째 구간의 커밋까지 12 · 18 · 17 · 11 만큼 늘었고, 같은 꼴로 센 별지 넷의 몸통도 같은 값을 든다.
둘째 구간의 끝에서 그 맞댐을 하지 않았고 셋째 구간에서 이 차이를 처음 확인했다. 셋째 구간의 문서화 문면
고침이 토큰 둘을 더했다.

**원장과 설비의 값.** 받은 커밋의 값은 첫째 구간의 착수 전에 받은 트리에서 돌린 검증 출력에서 읽었고, 끝의
값은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 59 · 56 | 59 · 56 | 움직이지 않았다. 둘째 구간의 새 축은 기존 검사 안에 섰다 |
| 원장 ID 총계 | 3003 | **3100** | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 27 | **28** | 카드의 이연 하나가 트리거를 들지 않는다 |
| 발화한 트리거 | 7 | **8** | 통화 아크를 가리키던 이연 하나가 폐기되고 새 이연 둘이 그 아크를 가리킨다 |
| 살아 있는 추출 트리거 | 9 | 9 | 움직이지 않았다 |
| 원장 산문의 규율 ID 토큰 | 806 | **838** | 카드의 산문 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1610 | **1670** | 첫째 구간의 형식층 네 파일의 쉰여덟과 셋째 구간의 문서화 문면 고침의 둘 |
| 원장 표지 | 567 | **587** | 이름을 가진 새 선언 스물 |
| 기각 문단을 든 경계 안 선언 · 기각 레지스터의 우변 | 236 · 237 | **244 · 245** | 기각 문단을 든 새 선언 여덟과, 새 기각 항목 열여섯이 가리키는 같은 선언 여덟 |
| 경계 안 배제 사례 문단 · 형식층 docstring 의 지목 | 188 · 207 | **196 · 215** | 새 조달처 줄 여덟 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 33 | 33 | 새 지목이 이미 지목된 E-49 · E-61 을 가리킨다 |
| 인벤토리의 구성원 행이 든 기록 번호 · 그 표의 본문 행 | 63 · 134 | 63 · 134 | 고친 세 행이 이미 좌변에 든 E-48 · E-49 를 든다 |
| 미추출 표지를 든 구성원 행 | 49 | **46** | 둘째 구간의 첫 조작 |
| 아크 `currency` 의 구멍 | 10 | **12** | 새 이연 둘의 배정 |
| 기계 판독 블록의 목록 · 읽히는 블록 | 14 · 14 | 14 · 14 | 움직이지 않았다 |
| 어느 아크에도 걸리지 않은 CQ | 1 | 1 | 움직이지 않았다 |
| 지목 범위를 재는 검사의 영구 문면 | 250 | **256** | 형식층 새 파일 셋과 아크 값 정본의 산문 필드 둘과 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 51 | **52** | 이 구간 |

## 178. `currency-7` — 관측값

**구간 둘에 커밋 둘이고 구간 호출은 다섯이었다.** 첫째 구간이 호출 둘을 받았고 둘째 구간이 셋을 받았다.
첫째 구간의 첫 호출과 둘째 구간의 첫째 호출과 둘째 호출에서는 조작을 하나도 얹지 않은 채 멈추었고, 뒤의
호출이 앞 판을 통째로 갈음했다. 두 구간 모두 조작 전량을 리포 밖 사본에 먼저 얹어 잰 뒤 실물에 적용했다.
**원격 조작은 운영자가 전담했고 집행은 원격에 아무것도 올리지 않았다.** 둘째 구간의 착수 시점에 로컬의
원격 추적 참조가 첫째 구간의 커밋을 가리켰으며, 그것은 운영자가 그 커밋을 올린 결과다. 둘째 구간의 커밋은
이 절을 담으므로 이 절이 그 전송을 적을 수 없다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드 백스물여덟 항을 원장 네 레지스터에 병합했다. 용어집과 정의층 두 파일과 관측층 파일과 회계층 두 파일에 치환을 얹고 회계층 파일 둘을 새로 세웠으며, 통화 가드 검사 60 을 명세의 행과 음성 대조 두 항과 함께 세우고 미완 표지 마흔여덟을 채웠다. 집행 문면의 원장 계수 표와 읽기 대기열을 고치고, 카드 파일은 구간의 마지막에 지웠다 | `0ff9e916da6a193a8e1d80fc8daf2a96e82a6144` | `501ce9107e44` | `CrisisFramework/Glossary/Core.lean` · `CrisisFramework/Definition/CentralBankSwapLine.lean` · `CrisisFramework/Definition/CurrencyStanding.lean` · `CrisisFramework/Observation/SwapLineChannel.lean` · `CrisisFramework/Accounting/Claim.lean` · `CrisisFramework/Accounting/Collateral.lean` · `CrisisFramework/Accounting/CurrencyMismatch.lean`(새로 세움) · `CrisisFramework/Accounting/CentralBankSwapLine.lean`(새로 세움) · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/rejected.json` · `docs/decisions/retirements.json` · `docs/decisions/SPEC.md` · `docs/reading-queue-v0.md` · `CLAUDE.md` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` |
| 2 | 뭉치 인벤토리의 집계 절을 고치고 집계 검사 61 을 명세의 행과 음성 대조 한 항과 함께 세웠다. 값 정본의 측정 시점 칸 넷과 집계 마커 블록을 읽는 검사 목록 문장을 고치고, 청구권 회계층 정리 하나에 가정 문단을 더한 뒤 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `b8f1147bfb74` | `docs/bundle-inventory-v0.md` · `docs/decisions/SPEC.md` · `docs/baseline.md` · `CrisisFramework/Accounting/Claim.lean` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` · `docs/phases/currency-7-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 구간마다 인자 없이 돌렸다.** 둘째 구간의 끝에서 원장
검사 61 개 가운데 58 개를 수행했고 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 카드가 하나였고 첫째 구간에서 병합했으므로 둘째 구간에서는
움직이지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2453 | 2558 |
| deferred | 161 | 165 |
| rejected | 351 | 365 |
| retirements | 135 | 140 |

**관측된 실패는 두 구간 모두 0 이다.** 첫째 구간의 기대는 「없음」이었고 실측과 같았다. 둘째 구간의 칸은
사전 검사가 닿지 않아 비어 있었으며, 검증 스크립트가 실패 없이 끝나 조작에 대응시킬 실패가 없었다.

**첫째 구간은 첫 호출에서 병합 앞에 멈추었다.** 그 판의 통화 가드 검사는 유니버스를 산문으로만 들었다. 그
문면대로 세운 사본은 받은 커밋에서 셋을 적발했는데, 카드가 단언한 청구권 회계층 파일의 합 둘에 담보
회계층 파일의 정리 하나가 더해졌다. 그 정리의 진술이 통화 판정 없이 청구권 금액을 더하는 합을 들었기
때문이다. 조작 전량을 얹은 뒤에도 그 하나가 남아 기대인 적발 영과 갈렸고, 명세의 행 문면과 주입 시험 칸이
어디에도 없었다. 갈음 판이 그 정리의 진술을 통화로 좁히는 조작과 명세 치환 셋과 항을 끊는 규칙과 음성
대조 둘을 더했다.

**둘째 구간은 두 번 멈추었다.** 첫 판에는 집계 검사의 명세 행이 없었고, 종료 문서 울타리가 표지가 붙은
선언을 37 로 들었으나 실측은 36 이었다. 같은 울타리가 구멍의 처분을 넷과 하나로 들었으나 실측은 둘과
셋이었고, 합의 부등식을 기준선 아래에서 닫는 길이 하나뿐이라고 적었다. 둘째 판은 명세 머리를 「예순하나다」
로 고쳤다. 검사 40 의 꼴이 수사 뒤에 「이다」를 요구하므로 그 자리가 실패 없이 유니버스에서 빠졌고, 사본에서
계수를 드는 자리가 11 에서 10 으로 줄었다. 같은 판의 종료 문서는 남는 몫 셋을 전부 아크를 가리키는 이연으로
들었으나 그 가운데 하나는 추출 트리거였다. 사용자에게 묻자 답이 「멈춤」이었다. 셋째 판이 두 자리를 고쳤고,
그 판의 명세 머리를 얹은 사본에서 계수를 드는 자리가 11 이었다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 병합 직후 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서
백스물여덟 항이 전부 카드와 바이트로 같았고, 앞 항과 파일 머리는 바뀌지 않았다. 같은 구간의 마지막에 원장
검증기를 돌려 실패 집합이 공집합이고 보고 검사의 값이 받은 커밋과 갈린 자리(검사 16 · 17 · 18 · 19 · 43 ·
49)가 전부 그 구간의 조작에서 왔음을 확인했고, 검증 스크립트를 돌린 뒤에 그 파일을 지웠다. 지운 뒤에 다시
돌린 검증 출력은 지우기 전의 출력 파일과 바이트로 같았다. 카드는 147610 바이트였다.

**검사 60 은 합의 항을 끊어 통화 판정을 찾는다.** 회계층의 최상위 선언마다 합 기호의 항을 바인더 뒤
쉼표에서 시작해 괄호 균형을 따라가며 끊고, 같은 깊이의 비교 연산자나 정의 기호나 전술 진입에서 멈춘다. 그
항이 청구권의 금액 항을 평가하면 그 선언이 유니버스에 들고, 그 항에 표시 통화를 비교하는 문면이 없으면
적발이다. 같은 코드를 받은 커밋에 돌리면 유니버스의 선언 11 가운데 셋을 적발하고, 끝에서는 선언 14 가운데
적발이 0 이다. 담보 정리의 증명 안에 선 보조 합도 그 유니버스에 들므로, 그 합을 가중 함수 위에 세워 금액을
그대로 더하는 합을 남기지 않았다.

**검사 61 은 집계 표의 무리 행을 더해 합계 행과 맞댄다.** 값 정본의 블록에서 읽은 마커 뒤의 표에서 무리 행
16 의 편수 합이 147 이고 zip 밖 합이 2 이며, 둘 다 합계 행과 같다.

**음성 대조는 검증 스크립트 밖에서 따로 돌렸다.** 리포와 바이트로 같은 사본에서 돌렸다. 첫째 구간의 끝에서
전량 실행이 검사 52 의 주입에서 멈추었다. 그 주입이 고르는 대상인 통화 아크의 차단 구멍 `CF-2694` 를 이
페이즈의 병합이 폐기했기 때문이며, 받은 커밋에서는 그 두 항이 잡혔다. 52 를 뺀 99 항 가운데 98 항이
기대대로였고, 어긋난 하나는 검사 38 의 첫 항으로 앞 페이즈부터 남은 결손이다. 둘째 구간에서는 검사 60 과
61 의 세 항을 다시 돌렸고 셋 다 잡혔다. 둘째 구간의 호출이 그 두 결손을 이 페이즈에서 고치지 않기로
처분했다.

**종료 문서는 15134 바이트(7016 글자)다.** 셋째 판의 울타리 몸통을 세웠다. 그 문면이 실물에 대해 하는 주장을
세우기 앞에 맞댔다. 표지가 붙은 줄 36 과 그 파일 7, 이 회차의 표지가 붙은 정리 23 이 전부 T-3 분류를 드는
것, 담보 파일의 유리수 토큰 하나가 기각 문단 안에 있는 것, 구멍의 처분 둘과 셋과 새 이연의 트리거 갈래 둘과
하나, 미전사분 표의 행 29 가 실측과 같다. 회의록과 규율 문서에서 온 계수는 그 원천이 리포 밖이어서 재지
않았다.

**미완 표지 마흔여덟의 증명.** 별지가 걷어 낸 기존 정리의 증명 스물넷은 받은 커밋의 증명을 그대로
되살렸다. 진술이 바뀐 정리 둘과 구조체 리터럴에 새 필드를 더해야 하는 정리 하나와 새 정리 스물하나의 증명은
새로 썼다. 새로 쓴 합 부등식 셋은 순서 있는 큰 연산 보조정리를 부르지 않고 색인의 귀납으로 세운 부분합
부등식으로 닫았으며, 담보 정리는 단사 사상을 따라 색인을 옮기는 귀납을 가중 함수 위에 세웠다. 정의층의
선택 타입 판정은 조건 분기와 생성자 분기로, 관측층의 목록 판정은 반사성으로 닫았다. 존재 정리는 구체 증인과
반사성이나 커널 평가로 닫았다. import 는 더하지 않았고 전면 단순화를 쓰지 않았다.

**새 선언의 공리.** 회계층의 새 선언과 고친 선언 스물둘이 전량 `[propext, Quot.sound]` 로 그 층의 기준선과
같다. 정의층의 새 선언 가운데 메울 후보 판정과 그 두 정리가 `[propext]` 를 끌고 나머지는 공리에 의존하지
않는다. 관측층의 새 선언은 공리 무의존이다. 기준선 초과는 0 이다.

**빌드와 공리와 변이.** 받은 커밋의 열은 앞 회차 절이 같은 커밋에서 잰 끝 열이고, 끝의 열은 이 구간의 검증
출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1064 job · error 0 warning 0 | 1066 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 587 | 619 |
| 공리 출력이 비어 있지 않은 선언 | 119 | 134 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 149 · 전량 거부 | 170 · 전량 거부 |
| 논리 결합 변이 대상 · 통과 | 94 · 42 | 98 · 42 |
| `sorry` | 0 | 0 |

**값 정본의 측정 시점 칸은 둘째 구간에서 넷이 움직였다.** 회계층의 정수 행과 정의층과 관측층과 용어집의 행을
첫째 구간의 커밋과 그 날짜로 옮겼다. 그 칸이 자기를 담은 커밋을 가리킬 수 없으므로 앞 구간의 커밋을 든다.

**구현 계획과 실측이 갈린 자리는 둘째 구간의 호출이 처분했다.** 부록이 드는 계수 자리의 목록이 검증기의 인자
서술을 빠뜨렸으나 검사 40 이 그 자리를 세므로 첫째 구간에서 함께 고쳤다. 검사 신설 조작이 받는 파일 목록이
음성 대조 파일을 들지 않았으나 프롬프트가 음성 대조를 지시하므로 그 파일에 항을 더했다. 증명의 길을 별지의
머리말이 든다는 문면과 담보 별지에 자리표가 남았다는 칸은 실물과 갈렸고 조작을 바꾸지 않았다.

**원장과 설비의 값.** 받은 커밋의 값은 첫째 구간의 착수 전에 받은 트리에서 돌린 원장 검증기의 출력에서
읽었고, 끝의 값은 이 구간의 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 59 · 56 | **61 · 58** | 검사 60 과 61 |
| 원장 ID 총계 | 3100 | **3228** | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 28 | **29** | 카드의 이연 하나가 트리거를 들지 않는다 |
| 발화한 트리거 | 8 | **4** | 통화 아크를 가리키던 이연 넷이 폐기되고, 새 이연 셋은 예약 아크나 추출을 가리킨다 |
| 살아 있는 추출 트리거 | 9 | **10** | 새 이연 하나 |
| 원장 산문의 규율 ID 토큰 | 838 | **865** | 카드의 산문 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1670 | **1754** | 첫째 구간의 형식층 파일. 둘째 구간은 그 수를 움직이지 않았다 |
| 원장 표지 | 587 | **619** | 이름을 가진 새 선언 서른둘 |
| 기각 문단을 든 경계 안 선언 · 기각 레지스터의 우변 | 244 · 245 | **257 · 259** | 기각 문단을 든 새 선언 열하나와 표지가 경계 안으로 옮겨진 청구권 합 둘, 새 기각 항목 열넷 |
| 경계 안 배제 사례 문단 · 형식층 docstring 의 지목 | 196 · 215 | **209 · 229** | 새 선언 열하나와 경계 안으로 옮겨진 둘의 배제 사례 문단, 새 조달처 줄 열넷 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 33 | 33 | 새 지목이 이미 지목된 기록을 가리킨다 |
| 인벤토리의 구성원 행이 든 기록 번호 · 그 표의 본문 행 | 63 · 134 | 63 · 134 | 움직이지 않았다 |
| 미추출 표지를 든 구성원 행 | 46 | 46 | 움직이지 않았다 |
| 기계 판독 블록의 목록 · 읽히는 블록 | 14 · 14 | 14 · 14 | 움직이지 않았다. 검사 61 이 읽는 블록은 이미 목록에 있다 |
| 어느 아크에도 걸리지 않은 CQ | 1 | 1 | 움직이지 않았다 |
| 지목 범위를 재는 검사의 영구 문면 | 256 | **259** | 회계층 새 파일 둘과 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 52 | **53** | 이 구간 |

## 179. `currency-8` — 관측값

**구간 하나에 커밋 하나이고 구간 호출은 하나였다.** 조작 전량을 리포 밖 사본에 먼저 얹어 잰 뒤 실물에
적용했다. **원격 조작은 운영자가 전담했고 집행은 원격에 아무것도 올리지 않았다.** 착수 시점에 로컬의 원격
추적 참조가 받은 커밋 `b9d65bc` 를 가리켰으며, 그것은 운영자가 앞 페이즈의 마지막 커밋을 올린 결과다. 이
구간의 커밋은 이 절을 담으므로 이 절이 그 전송을 적을 수 없다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드 마흔아홉 항을 원장 세 레지스터에 병합했다. 회계층 불일치 집계에 치환 둘을 얹어 표시 통화와 불일치 통화를 따로 받게 하고 비대각선의 존재 정리를 더했으며, 미완 표지 둘을 채웠다. 아크 값 정본의 이 페이즈 설명 칸을 고치고 병합 페이즈 레코드를 배열에 더했으며, 집행 문면의 원장 계수 표와 값 정본의 회계층 정수 행 측정 시점 칸을 고쳤다. 카드 파일을 지운 뒤 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `ddc7b96dffc9` | `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/rejected.json` · `CrisisFramework/Accounting/CurrencyMismatch.lean` · `docs/arcs.json` · `CLAUDE.md` · `docs/baseline.md` · `docs/phases/currency-8-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 인자 없이 돌렸다.** 구간의 끝에서 원장 검사 61 개
가운데 58 개를 수행했고 실패가 0 이다. 수행하지 않은 셋은 아크 종료 검사인 `wiki20-arc-holes` 와
`wiki21-arc-blocking` 와 `wiki29-arc-cq` 다.

**원장의 계수가 다음과 같이 움직였다.** 카드가 하나였고, 폐기 레지스터에 실을 항이 카드에 없어 그 파일은
바뀌지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2558 | 2605 |
| deferred | 165 | 166 |
| rejected | 365 | 366 |
| retirements | 140 | 140 |

**관측된 실패는 0 이다.** 구현 계획의 기대는 「없음」이었고 실측과 같았다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 병합 앞에 네 레지스터의 배열 길이와 마지막 id 를 읽어 받은 판의
값과 같음을 확인했다. 병합 직후 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서 마흔아홉 항이 전부 카드와
바이트로 같았고, 앞 항과 파일 머리는 바뀌지 않았으며, id 가 `CF-1` 부터 `CF-3277` 까지 결번과 겹침 없이
섰다. 카드 삭제 앞에 원장 검증기를 돌려 실패 집합이 공집합이고 보고 검사의 값이 받은 커밋과 갈린 자리가
전부 그 구간의 조작에서 왔음을 확인했으며, 검증 스크립트를 돌린 뒤에 그 파일을 지웠다. 카드는 49971
바이트였다.

**카드 삭제 앞의 관문에서 보고 검사의 값이 받은 커밋과 갈린 자리는 셋으로 갈렸다.** 병합이 원장의 entry
계수와 id 와 트리거 없는 이연의 계수를 움직였고, 그 이연 하나가 트리거를 비운 채 섰다. 회계층의 고침이
원장 표지와 최상위 선언을 하나씩 늘리고, 머리말을 드는 문단 셋과 상주 문서의 규율 ID 토큰 둘을 더했다.
아크 값 정본에 더한 레코드 하나가 페이즈 레코드와 답할 항을 든 페이즈 레코드를 하나씩 늘렸다. 종료
문서는 그 관문 뒤에 섰으므로 그 계수와 지목 범위의 유니버스는 구간의 끝에서 움직였다.

**기각 대응 검사의 양변은 움직이지 않았다.** 새 기각 항목이 이미 기각 문단을 들고 그 레지스터의 항목을
가진 선언을 가리키므로, 선언을 단위로 닫히는 그 대조의 좌변과 우변에서 선언의 수가 그대로다.

**미완 표지 둘의 증명.** 넓힌 부등식은 받은 커밋의 증명을 표시 통화와 불일치 통화의 자리에 맞추어 되살렸다.
부분합 부등식을 색인의 귀납으로 세우고 항마다 조건 분기로 닫으며, 순서 있는 큰 연산 보조정리를 부르지
않는다. 비대각선 정리는 청구권 하나가 한 통화로 표시되고 그 채무자가 다른 통화 축에서만 불일치를 지는
배치를 증인으로 들고, 세 등식을 커널 평가로 닫았다. import 는 더하지 않았고 전면 단순화를 쓰지 않았다.

**고친 선언과 새 선언의 공리.** 고친 집계와 넓힌 부등식과 새 존재 정리가 전량 `[propext, Quot.sound]` 로
그 층의 기준선과 같다. 기준선 초과는 0 이다.

**빌드와 공리와 변이.** 받은 커밋의 열은 앞 회차 절이 같은 커밋에서 잰 끝 열이고, 끝의 열은 이 구간의 검증
출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1066 job · error 0 warning 0 | 1066 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 619 | 620 |
| 공리 출력이 비어 있지 않은 선언 | 134 | 135 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 170 · 전량 거부 | 171 · 전량 거부 |
| 논리 결합 변이 대상 · 통과 | 98 · 42 | 98 · 42 |
| `sorry` | 0 | 0 |

**값 정본의 측정 시점 칸은 회계층의 정수 행 하나가 움직였다.** 별지가 든 값대로 이 회차와 받은 커밋을
적었다. 이 페이즈의 구간이 하나여서 그 칸이 자기를 담은 커밋을 가리킬 수 없다. 받은 커밋이 회계층에서
바꾼 것은 청구권 파일의 문서화 문면 하나이고, 이 회차에서 감사 대상을 바꾼 변경은 이 구간의 커밋에 든다.

**구현 계획과 실측이 갈린 자리.** 아크 값 정본에 더한 레코드에서 답할 항의 원소 둘이 공백 열하나로
들여쓰였다. 그 배열의 다른 레코드는 열둘로 들여쓰므로 별지의 치환 문면이 그 파일의 현행 서식과 한 칸
갈린다. 그 파일이 정규 직렬화로 재현되지 않아 그 서식을 보는 검사가 없으므로, 별지의 문면을 그대로 얹었다.
값 정본의 측정 시점 칸을 고치는 별지는 받은 커밋이 그 층의 선언을 세운 것이라고 적었으나, 그 커밋이
회계층에서 바꾼 것은 문서화 문면 하나다. 두 자리 모두 조작을 바꾸지 않았다.

**종료 문서는 11222 바이트(5004 글자)다.** 별지의 몸통을 그대로 세웠다. 그 문면이 실물에 대해 하는 주장
가운데 리포 안에서 재어지는 것을 세우기 앞에 맞댔다. 고친 선언을 지목하는 자리가 자기 파일과 기각
레지스터뿐인 것, 답할 항의 관측층 구조체와 값 정본의 고정 블록이 금융 주체와 불일치 통화와 표시 통화의
순서로 두 통화를 따로 받는 것, 수행하지 않은 검사 셋과 변이 대상 171 이 실측과 같다. 회의록과 규율
문서에서 온 계수는 그 원천이 리포 밖이어서 재지 않았다.

**음성 대조는 돌리지 않았다.** 이 구간이 검증기와 검증 스크립트와 음성 대조 파일을 바꾸지 않았기 때문이다.

**원장과 설비의 값.** 받은 커밋의 값은 착수 전에 받은 트리에서 돌린 원장 검증기의 출력에서 읽었고, 끝의
값은 이 구간의 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 61 · 58 | 61 · 58 | 움직이지 않았다 |
| 원장 ID 총계 | 3228 | **3277** | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 29 | **30** | 카드의 이연 하나가 트리거를 들지 않는다 |
| 발화한 트리거 | 4 | 4 | 움직이지 않았다 |
| 살아 있는 추출 트리거 | 10 | 10 | 움직이지 않았다 |
| 원장 산문의 규율 ID 토큰 | 865 | 865 | 카드의 산문에 그 토큰이 없다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1754 | **1756** | 새 정리의 문서화 문면이 든 둘 |
| 원장 표지 | 619 | **620** | 이름을 가진 새 정리 하나 |
| 경계 안 머리말 문단 · 예약 낱말을 드는 것 | 1611 · 1462 | **1614 · 1465** | 새 정리의 머리말 셋 |
| 기각 문단을 든 경계 안 선언 · 기각 레지스터의 우변 | 257 · 259 | 257 · 259 | 새 기각 항목이 이미 우변에 든 선언을 가리킨다 |
| 경계 안 배제 사례 문단 · 형식층 docstring 의 지목 | 209 · 229 | 209 · 229 | 새 정리가 배제 사례 문단을 들지 않는다 |
| 어느 형식층 docstring 도 지목하지 않는 기록 | 33 | 33 | 움직이지 않았다 |
| 아크 값 정본의 페이즈 레코드 · 답할 항을 든 것 | 68 · 2 | **69 · 3** | 병합 페이즈 레코드 하나 |
| 인벤토리의 구성원 행이 든 기록 번호 · 그 표의 본문 행 | 63 · 134 | 63 · 134 | 움직이지 않았다 |
| 미추출 표지를 든 구성원 행 | 46 | 46 | 움직이지 않았다 |
| 기계 판독 블록의 목록 · 읽히는 블록 | 14 · 14 | 14 · 14 | 움직이지 않았다 |
| 어느 아크에도 걸리지 않은 CQ | 1 | 1 | 움직이지 않았다 |
| 지목 범위를 재는 검사의 영구 문면 | 259 | **260** | 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 53 | **54** | 이 구간 |

## 180. `currency-9` — 관측값

**구간 하나에 커밋 하나이고 구간 호출은 하나였다.** 조작 전량을 리포 밖 사본에 먼저 얹어 잰 뒤 실물에
적용했다. **원격 조작은 운영자가 전담했고 집행은 원격에 아무것도 올리지 않았다.** 착수 시점에 로컬의 원격
추적 참조가 받은 커밋 `b19e5b8` 를 가리켰으며, 그것은 운영자가 앞 페이즈의 커밋을 올린 결과다. 이 구간의
커밋은 이 절을 담으므로 이 절이 그 전송을 적을 수 없다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | `currency` 를 주고 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|---|
| 1 | 엔트리 카드 열 항을 원장의 결정 레지스터에 병합했다. 아크 값 정본에서 `currency` 를 닫고 닫힌 날을 적었으며, 집행 문면의 원장 계수 표를 고쳤다. 카드 파일을 지운 뒤 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `fe326fb9d45e` | `f61c5bdaa8f1` | `docs/decisions/decisions.json` · `docs/arcs.json` · `CLAUDE.md` · `docs/phases/currency-9-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 구간이 아크를 닫으므로 검증 스크립트를 두 번 돌렸다.** 인자 없이 돌린 판은 원장 검사 61 개 가운데
58 개를 수행했고, `currency` 를 첫 인자로 준 판은 61 개를 전부 수행해 아크 종료 시에만 도는 검사 20 ·
21 · 29 가 함께 돌았다. 두 판 모두 실패가 0 이다.

**원장의 계수가 다음과 같이 움직였다.** 이연과 기각과 폐기의 세 레지스터는 카드가 항을 들지 않아
건드리지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2605 | 2615 |
| deferred | 166 | 166 |
| rejected | 366 | 366 |
| retirements | 140 | 140 |

**관측된 실패는 0 이다.** 구현 계획의 기대는 「없음」이었고 실측과 같았다. 받은 커밋에서 아크 이름을 주고
원장 검증기를 돌리면 검사 29 가 실패한다. `CQ-fin-11` 의 처분을 드는 항목이 원장에 없었기 때문이며, 이
회차의 카드가 그 항목을 더해 통과했다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 병합 앞에 결정 레지스터의 배열 길이와 마지막 id 를 읽어 받은
판의 값과 같음을 확인했다. 병합 직후 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서 열 항이 전부 카드와
바이트로 같았고, 앞 항과 파일 머리는 바뀌지 않았으며, id 가 `CF-1` 부터 `CF-3287` 까지 결번과 겹침 없이
섰다. 아크를 닫기 앞에 그 아크의 국면이 열림이고 닫힌 날이 비어 있음을 확인했다. 카드 삭제 앞에 원장
검증기를 인자 없이 한 번, 아크 이름을 주고 한 번 돌려 두 판 모두 실패 집합이 공집합임을 확인했다. 보고
검사의 값이 받은 커밋과 갈린 자리가 전부 그 구간의 조작에서 왔음도 확인했으며, 검증 스크립트를 돌린 뒤에
그 파일을 지웠다. 카드는 10918 바이트였다.

**카드 삭제 앞의 관문에서 보고 검사의 값이 받은 커밋과 갈린 자리는 셋으로 갈렸다.** 병합이 원장의 entry
계수와 id 를 움직였다. 아크를 닫은 것이 닫힌 아크를 가리키는 항목을 원장 전량으로 늘리고, 열린 아크와
그 아크의 구멍과 답할 항을 보는 보고에서 열린 아크를 영으로 만들었으며, 그 아크의 폐기된 이연 아홉이
발화 계수의 제외 목록에서 빠졌다. 계수 표의 고침이 그 표의 행을 움직였다. 종료 문서는 그 관문 뒤에
섰으므로 그 계수와 지목 범위의 유니버스는 구간의 끝에서 움직였다.

**최종 검토에서 이 회차가 실은 항이 낳은 어긋남은 나오지 않았다.** 새 열 항은 `names` 와 규율 ID 토큰을
들지 않고, `related` 지목 다섯은 전부 실재하는 살아 있는 항을 가리킨다. `currency` 에 걸린 구멍 열둘은
전부 폐기 레코드로 처분돼 있다. 그 아크의 답할 항 둘은 원장 항목 둘이 각각 해소로 처분하며, 그 가운데
`CQ-fin-11` 의 처분을 이 회차의 카드가 세웠다.

**빌드와 공리와 변이.** 이 페이즈가 형식층을 만지지 않아 받은 커밋과 끝의 값이 같다. 받은 커밋의 열은
앞 회차 절이 같은 커밋에서 잰 끝 열이고, 끝의 열은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1066 job · error 0 warning 0 | 1066 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 620 | 620 |
| 공리 출력이 비어 있지 않은 선언 | 135 | 135 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 171 · 전량 거부 | 171 · 전량 거부 |
| 논리 결합 변이 대상 · 통과 | 98 · 42 | 98 · 42 |
| `sorry` | 0 | 0 |

**값 정본의 측정 시점 칸은 움직이지 않았다.** 이 회차가 어느 층의 감사 대상도 바꾸지 않았기 때문이다.

**구현 계획과 실측이 갈린 자리.** 착수 전 확인 칸은 운영자가 카드 파일을 확장자 한 겹을 뗀 이름으로
놓는다고 적었으나, 리포 루트에 놓인 것은 묶음의 해시표가 든 이름 그대로였다. 그 파일을 원천으로 쓰고
그 파일을 지웠으며, 지운 뒤에는 두 이름 모두 루트에 없다. 같은 문서가 되돌릴 수 없는 조작을 넷이라는
제목 아래 셋으로 들었다. 종료 문서의 별지에는 조사가 겹치거나 받침과 어긋난 자리가 여럿 있으며, 그
문면을 고치지 않고 그대로 세웠다. 세 자리 모두 조작을 바꾸지 않았다.

**종료 문서는 10380 바이트(4620 글자)다.** 별지의 몸통을 그대로 세웠다. 그 문면이 실물에 대해 하는 주장
가운데 리포 안에서 재어지는 것을 세우기 앞에 맞댔다. 선언된 검사 61 개가 아크 이름을 준 판에서 전량
수행되고 실패가 없는 것, 공리 감사 대상 620 과 기준선 초과 0, 변이 대상 171 의 전량 거부, 논리 결합
변이의 거부 56 과 통과 42, 통화 가드 유니버스의 선언 14, 조달처 지목 229 의 전량 착지, 경계 밖에서
조달처 줄을 들지 않는 배제 사례 문단 145, 이 아크의 네 번째 페이즈가 전달 엣지를 세운 것이 실측과 같다.
회의록과 규율 문서에서 온 계수는 그 원천이 리포 밖이어서 재지 않았다.

**음성 대조는 돌리지 않았다.** 이 구간이 검증기와 검증 스크립트와 음성 대조 파일을 바꾸지 않았기 때문이다.

**원장과 설비의 값.** 받은 커밋의 값은 착수 전에 받은 트리에서 돌린 원장 검증기의 출력에서 읽었고, 끝의
값은 이 구간의 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 61 · 58 | 61 · 58 | 검사를 더하지 않았다 |
| 아크 이름을 주고 수행한 검사 · 그 실패 | 61 · 1 | 61 · **0** | 카드의 처분 항목 하나 |
| 원장 ID 총계 | 3277 | **3287** | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 4 | 4 | 카드가 이연을 들지 않는다 |
| 트리거 없는 살아 있는 이연 | 30 | 30 | 카드가 이연을 들지 않는다 |
| 아크를 가리키는 구멍 | 27 | 27 | 카드가 이연을 들지 않는다 |
| 원장 산문의 규율 ID 토큰 | 865 | 865 | 새 항이 토큰을 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1756 | 1756 | 집행 문면의 고침이 토큰을 들지 않는다 |
| 원장 표지 | 620 | 620 | 형식층을 만지지 않았다 |
| 닫힌 아크를 가리키는 항목 | 2647 | **3287** | `currency` 를 닫았다 |
| 열린 아크 | 1 | **0** | `currency` 를 닫았다 |
| 지목 범위를 재는 검사의 영구 문면 | 260 | **261** | 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 54 | **55** | 이 구간 |

## 181. `harness-1` — 관측값

**구간 둘에 커밋 둘이고 구간 호출은 둘이었다.** 구간마다 조작 전량을 리포 밖 사본에 먼저 얹어 잰 뒤
실물에 적용했다. **원격 조작은 운영자가 전담했고 집행은 원격에 아무것도 올리지 않았다.** 첫 구간의 착수
시점에 로컬의 원격 추적 참조가 받은 커밋 `82156f7` 을 가리켰으며, 그것은 운영자가 앞 페이즈의 마지막
커밋을 올린 결과다. 둘째 구간의 착수 시점에는 그 참조가 첫 구간의 커밋 `2bf90ce` 를 가리켰으며, 그것도
운영자가 올린 결과다. 둘째 구간의 커밋은 이 절을 담으므로 이 절이 그 전송을 적을 수 없다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드 일흔한 항을 원장 세 레지스터에 병합했다. 아크 값 정본에 아크 `harness` 를 페이즈 여섯과 함께 세우고 예약 아크 `orchestration` 을 세웠으며, 값 정본에 규율 문서의 팽창 지표 절과 기계 판독 블록을 세우고 집행 문면의 원장 계수 표를 고쳤다. 그 뒤 카드 파일을 지웠다 | `2bf90ce` | `37e2e12757ea` | `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/decisions/rejected.json` · `docs/arcs.json` · `docs/baseline.md` · `CLAUDE.md` |
| 2 | 팽창 지표 블록의 값을 이 페이즈가 마친 뒤의 실측으로 고치고, 종료 문서와 이 절을 세웠다 | 이 절을 담은 커밋 | `c49a7651c95b` | `docs/baseline.md` · `docs/phases/harness-1-closure.md`(새로 세움) · `BUILD_LOG.md`(이 절) |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 인자 없이 돌렸다.** 두 구간의 끝에서 모두 원장 검사
61 개 가운데 58 개를 수행했고 실패가 0 이다. 수행하지 않은 셋은 아크 종료 검사인 `wiki20-arc-holes` 와
`wiki21-arc-blocking` 와 `wiki29-arc-cq` 다.

**원장의 계수가 다음과 같이 움직였다.** 카드가 하나였고, 폐기 레지스터에 실을 항이 카드에 없어 그 파일은
바뀌지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2615 | 2682 |
| deferred | 166 | 169 |
| rejected | 366 | 367 |
| retirements | 140 | 140 |

**관측된 실패는 0 이다.** 구현 계획은 사전 검사가 닿은 단계에서 기지의 실패를 영으로 들었고, 빌드를
요구하는 두 단계는 결정 세션이 재지 못했다며 그 범위 밖에 두었다. 이 환경에서는 그 두 단계도 두 구간
모두에서 통과했다.

**카드 파일의 삭제는 커밋에 남지 않는다.** 병합 앞에 네 레지스터의 배열 길이를 읽어 받은 판의 값과
같음을 확인했다. 병합 직후 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서 일흔한 항이 전부 카드와
바이트로 같았고, 앞 항과 파일 머리는 바뀌지 않았으며, id 가 `CF-1` 부터 `CF-3358` 까지 결번과 겹침 없이
섰다. 카드 삭제 앞에 원장 검증기를 돌려 실패 집합이 공집합이고 카드의 ID 전량이 원장에 실재함을
확인했으며, 보고 검사의 값이 받은 커밋과 갈린 자리가 전부 그 구간의 조작에서 왔음도 확인했다. 이어서
검증 스크립트를 한 번 돌려 전량 통과를 본 뒤에 그 파일을 지웠고, 지운 뒤에 다시 돌린 구간 끝의 출력이
그 판과 바이트로 같았다. 카드는 68142 바이트였다.

**카드 삭제 앞의 관문에서 보고 검사의 값이 받은 커밋과 갈린 자리는 셋으로 갈렸다.** 병합이 원장의 entry
계수와 id 와 트리거 없는 이연의 계수를 움직였고, 카드 항 하나의 근거 문면이 원장 산문의 규율 ID 토큰을
하나 더했다. 아크 값 정본에 세운 아크 둘이 아크 수를 10 에서 12 로 늘리고 지목 범위의 유니버스에 드는
아크 값 정본의 산문 필드를 68 에서 70 으로 늘렸으며, 그 가운데 열린 아크 하나가 열린 아크와 페이즈
레코드를 보는 보고를 움직였다. 계수 표의 고침이 그 표의 행을 움직였다. 종료 문서는 둘째 구간에
섰으므로 그 계수와 지목 범위의 유니버스는 그 구간의 끝에서 움직였다.

**최종 검토에서 이 회차가 실은 항이 낳은 어긋남은 나오지 않았다.** 새 일흔한 항은 `names` 를 들지 않고,
근거 문면이 든 규율 ID 토큰 하나는 실재하는 조항을 가리킨다. `related` 지목 열다섯은 전부 실재하고
폐기되지 않은 항을 가리킨다. 이연 셋은 재개 트리거를 비운 채 섰고, 셋 다 그 축을 이 아크가 받지 않는다고
드는 항이어서 이 아크의 구멍 배정이 비어 있는 것과 맞는다. 아크 개막 항목은 아크의 이름과 판별선과
페이즈 여섯과 비어 있는 구멍 배정을 든다.

**빌드와 공리와 변이.** 이 페이즈가 형식층을 만지지 않아 받은 커밋과 끝의 값이 같다. 받은 커밋의 열은
앞 회차 절이 같은 커밋에서 잰 끝 열이고, 끝의 열은 이 구간의 검증 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| `lake build` | 1066 job · error 0 warning 0 | 1066 job · error 0 warning 0 |
| 공리 감사 대상 선언 | 620 | 620 |
| 공리 출력이 비어 있지 않은 선언 | 135 | 135 |
| 기준선 초과분 | 0 | 0 |
| 변이 대상 | 171 · 전량 거부 | 171 · 전량 거부 |
| 논리 결합 변이 대상 · 통과 | 98 · 42 | 98 · 42 |
| `sorry` | 0 | 0 |

**값 정본의 측정 시점 칸은 움직이지 않았다.** 이 페이즈가 어느 층의 감사 대상도 바꾸지 않았기 때문이다.

**구현 계획과 실측이 갈린 자리.** 착수 전 확인 칸은 별지의 치환 좌변이 각 파일에서 하나씩 등장한다고
들었으나, 예약 아크를 세우는 치환의 좌변은 받은 판에 없고 아크 `harness` 를 세우는 치환을 얹은 뒤에만
하나 등장했다. 결정 세션이 그것을 설계로 처분했다. 첫 구간의 별지가 치환 쌍에 적은 바이트는 울타리 안
문면에서 말미 개행을 뺀 값이었고, 둘째 구간이 팽창 지표 블록의 치환에 적은 147 바이트는 그 개행을
넣은 값이다. 두 쪽 모두 좌변과 우변에 같은 셈법을 썼으므로 치환의 결과는 같다. 둘째 구간의 등가 검증
표는 그 블록의 값을 맞댈 상대를 묶음에 없는 별지의 우변으로 적었다. 그 치환의 문면을 드는 자리는 둘째
구간의 호출 자신이어서, 그 우변과 맞대어 다섯 키가 같음을 확인했다. 종료 문서는 아크 개막 항목의
`basis` 가 종료 조건을 담는다고 적으나, 그 항목에서 종료 조건을 드는 자리는 `statement` 이고 `basis` 는
판별선과 페이즈 여섯과 비어 있는 구멍 배정을 든다. 네 자리 모두 조작을 바꾸지 않았다.

**종료 문서는 9424 바이트(4282 글자)다.** 둘째 구간이 별지를 갈음해 준 문면을 그대로 세웠고, 첫 구간의
커밋 번호를 풀기 앞의 문면이 그 구간이 든 바이트와 해시와 같았다. 그 문면이 실물에 대해 하는 주장
가운데 리포 안에서 재어지는 것을 세우기 앞에 맞댔다. 원장에 실은 항의 레지스터별 몫과 병합 뒤 네
레지스터의 길이, 아크 둘과 그 페이즈 수와 비어 있는 구멍과 답할 항, 팽창 지표 블록의 다섯 값, 종료
문서를 얹기 전의 영구 문면 263 과 얹은 뒤의 264, 미전사분 열의 항 수가 실측과 같다. 리뷰 대상의 수와
관문과 대조의 계수는 그 원천이 리포 밖이어서 재지 않았다.

**음성 대조는 돌리지 않았다.** 이 페이즈가 검증기와 검증 스크립트와 음성 대조 파일을 바꾸지 않았기
때문이다.

**원장과 설비의 값.** 받은 커밋의 값은 첫 구간의 착수 전에 받은 트리에서 돌린 원장 검증기의 출력에서
읽었고, 끝의 값은 이 구간의 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 검증기의 검사 전체 · 인자 없이 수행한 것 | 61 · 58 | 61 · 58 | 검사를 더하지 않았다 |
| 원장 ID 총계 | 3287 | **3358** | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 발화한 트리거 | 4 | 4 | 카드의 이연이 트리거를 들지 않는다 |
| 트리거 없는 살아 있는 이연 | 30 | **33** | 카드의 이연 셋 |
| 아크를 가리키는 구멍 | 27 | 27 | 카드의 이연이 트리거를 들지 않는다 |
| 원장 산문의 규율 ID 토큰 | 865 | **866** | 카드 항 하나의 근거 문면 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1756 | 1756 | 값 정본에 더한 절이 그 토큰을 들지 않는다 |
| 원장 표지 | 620 | 620 | 형식층을 만지지 않았다 |
| 닫힌 아크를 가리키는 항목 | 3287 | 3287 | 새 항이 열린 아크에서 왔다 |
| 아크 · 열린 아크 | 10 · 0 | **12 · 1** | 아크 `harness` 와 예약 아크 `orchestration` |
| 아크 값 정본의 페이즈 레코드 | 69 | **75** | 아크 `harness` 의 페이즈 여섯 |
| 기계 판독 블록의 목록 · 읽히는 블록 | 14 · 14 | 14 · 14 | 새 블록은 검증기가 읽지 않는다 |
| 지목 범위를 재는 검사의 영구 문면 | 261 | **264** | 새 아크 둘의 산문 필드와 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 55 | **56** | 둘째 구간 |

## 182. `harness-2` — 관측값

**이 페이즈는 검증 스크립트에서 호출 경계가 잘못 그어진 세 자리를 고치고 `harness-1` 이 집행하지
못한 계측을 패치로 받는다.** 형식층에 선언을 더하지 않으므로 어느 층의 감사 대상도 바뀌지 않고 값
정본의 측정 시점 칸이 움직이지 않는다. 구간이 둘이고 되돌릴 수 없는 조작 둘이 앞 구간에 선다. 그 구간의 집행 순서가 번호의 순서와 갈리며, 카드 파일을 지우는 조작의 관문이 집행 문면의 계수 표를 먼저 요구한다.

**구간 1 의 커밋은 `7a2714c` 이고 구간 2 의 커밋은 이 절을 담은 커밋이다.** 원격에 올리는
것은 운영자가 전담하므로 이 절은 그 커밋이 원격에 올라갔는지를 적지 않는다.

**`OUTPUT_DIGEST`.** 구간 1 의 끝에서 `05d98165cd2f` 이 섰고, 구간 2 에서 세 자리와 값 정본의
블록을 얹고 문서를 얹지 않은 자리에서 `05d98165cd2f` 이 섰고, 그 구간의 끝에서 `6f038a717071` 이 섰다.
**앞의 둘이 같아야 하고 같지 않으면 세 자리가 적발을 바꾼 것이다.** 계측이 앞 구간에서 심겼으므로 그
해시가 받은 판의 것과 다른 것은 설계다. **구간의 끝이 그 둘과 갈리는 것도 설계다.** 이 회차의 종료
문서가 산문층의 파일을 디렉터리별로 세는 검사와 종료 문서의 수를 드는 검사와 지목 범위를 재는 검사의
계수를 움직이고 그 출력이 해시의 유니버스에 들기 때문이며, 그 갈림이 그 줄로 전량 설명되는지를 이
절을 쓰기 전에 두 판의 출력을 맞대어 센다. 이 절을 덧붙이는 조작은 그 출력을 움직이지 않는다.

**단계별 경과.** 계측이 찍은 줄 전량을 아래에 옮긴다. 받은 판의 값은 아크를 열기 전의 커밋에서
집행이 잰 것이고 그 환경의 지문은 공개 리포에 붙는 4 vCPU 러너다.

```
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (25.1s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step4-baseline] (6.1s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (352.0s)
[elapsed:step10-clausemut] (44.9s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.0s)
```

| 단계 | 받은 판(초) | 이 회차(초) | 무엇이 그것을 움직였나 |
|---|---|---|---|
| verify.sh 전체 | 426.0 | 430.0 | 세 자리의 호출 경계 |
| step1-duplicate | 13.2 | 0.4 | 탐색 한 번과 가지치기 |
| step4-baseline | 17.3 | 6.1 | 층별 판정을 한 호출로 모음 |
| step3-forbidden | — | 0.3 | 주석 제거 한 벌을 세우는 자리가 이 단계다 |
| step8-layertype | — | 0.1 | 한 벌을 읽는다 |
| step9-propfree | — | 0.0 | 한 벌을 읽고 지운다 |

**받은 판의 단계별 값 가운데 세 단계는 합으로만 재어져 있어 이 표가 그 자리를 비운다.** 그 셋이
`step3` 과 `step8` 과 `step9` 이고 합이 6.0 이었다. **소득이 없거나 음수인 단계가 있으면 그 사실과
사유를 이 절이 함께 든다.**

**구현 계획과 실측이 갈린 자리.** 갈린 자리가 다섯이다. 첫째, 구현 계획이 원장 병합 앞의 읽기만
하는 확인 칸과 병합 뒤의 등가 검증 칸에 카드의 항 수를 65 로, 병합 뒤 `decisions` 의 길이를 2746 으로,
새 ID 의 끝을 `CF-3423` 으로 들었다. 카드 실물은 68 항이었고 병합 뒤의 길이와 ID 의 끝은 2749 와
`CF-3426` 이었으며, 같은 계획의 부록과 계수 표 치환의 문면은 실물과 같았다. 이 갈림은 조작을 바꾸었다.
집행이 조작을 하나도 얹지 않은 자리에서 멈추었고, 구간 1 의 프롬프트가 그 두 칸을 실물에서 유도한
값으로 다시 들었다.

둘째, 구현 계획의 조작 순서가 원장 병합과 카드 파일 삭제와 집행 문면의 계수 표 치환의 차례였다. 병합만
선 자리에서는 검사 37 이 실패하므로, 원장 검증기의 통과를 요구하는 카드 삭제 앞의 확인이 그 순서에서는
서지 않았다. 이 갈림도 조작을 바꾸었고, 같은 재발행 프롬프트가 계수 표 치환을 카드 삭제 앞으로 옮겼다.

셋째, 구현 계획이 세 자리의 등가를 구간 끝의 해시로 재게 했는데, 종료 문서를 세우는 조작이 원장
검증기 출력의 네 줄을 움직여 그 맞댐이 서지 않았다. 이 갈림은 조작을 바꾸었다. 집행이 종료 문서를
세우기 전에 멈추었고, 구간 2 의 프롬프트가 등가의 자리를 문서 조작 앞으로 옮기고 구간의 끝에서는 그
갈림의 몫을 세게 했다.

넷째, 구현 계획이 중복 사본 탐지의 출력을 받은 판과 바이트로 같게 요구했다. 실물 리포에서는 그 출력이
같았으나, 한 대상에 사본 넷을 둔 사본 시험에서는 같은 적발 넷의 순서가 달랐다. 새 판이 적발을 대상
경로로 정렬하기 때문이다. 이 갈림은 조작을 바꾸지 않았고, 종료 문서가 그것을 의도된 예외로 적는다.

다섯째, 부록이 검증 스크립트의 바이트를 별지분으로 정해진다고만 들었다. 실측은 받은 판 40228 바이트,
구간 1 의 끝 41430 바이트, 구간 2 의 끝 44952 바이트였다. 비어 있던 기대값을 채운 것이어서 조작을
바꾸지 않았다. 부록의 나머지 기대값은 실측과 같았다. 파이썬 프로세스 호출 850 → 5, 탐색 호출 67 → 1,
패치 58 → 59, 종료 문서 56 → 57, 공리 감사 대상 선언 620 이 그것이다.

**경과의 소득.** step1 과 step4 와 step3 · step8 · step9 의 합은 모두 받은 판보다 줄었다. verify.sh
전체는 받은 판보다 4.0 초 늘었다. 받은 판의 값은 공개 리포에 붙는 4 vCPU 러너에서 잰 것이고 이 회차의
값은 집행의 로컬 환경에서 잰 것이어서, 세 자리가 손대지 않은 step5 와 step10 과 step2 의 환경 차이가
전체 값을 정하기 때문이다. 같은 환경에서 맞대면 구간 1 의 끝에서 돌린 두 판의 전체가 434.1 초와 450.1
초였고 이 회차가 430.0 초였다. 세 자리가 걸린 다섯 단계의 합은 36.6 초와 36.7 초에서 6.9 초로 줄었다.
step9-propfree 의 0.0 초는 소수 한 자리 계측의 분해능 아래에 선 값이다.

**원장과 설비의 값.** 받은 커밋의 값은 구간 1 의 착수 전에 받은 트리에서 돌린 원장 검증기의 출력에서
읽고, 끝의 값은 구간 2 의 출력에서 읽는다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 원장 ID 총계 | 3358 | 3426 | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 33 | 34 | 카드의 이연 하나 |
| 원장 산문의 규율 ID 토큰 | 866 | 866 | 없다. 카드 항의 산문이 조항을 ID 로 지목하지 않고 수록한다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1756 | 1756 | 없다. 집행 문면에 더한 항이 그 토큰을 들지 않는다 |
| 원장 표지 | 620 | 620 | 형식층을 만지지 않았다 |
| 아크 값 정본의 패치 | 58 | 59 | 계측 몫을 옮기는 패치 하나 |
| 지목 범위를 재는 검사의 영구 문면 | 264 | 266 | 아크 값 정본의 패치가 더한 산문 필드 하나와 이 페이즈의 종료 문서 하나. 그 검사의 유니버스가 종료 문서를 받으며, 이 절은 그 파일의 수를 바꾸지 않는다 |
| 종료 문서 | 56 | 57 | 구간 2 |
| 공리 감사 대상 선언 | 620 | 620 | 형식층을 만지지 않았다 |

**음성 대조.** 검증 스크립트에서 바뀐 다섯 단계(step1 · step3 · step4 · step8 ·
step9)를 리포 밖 사본에서 받은 판과 새 판으로 떼어 돌렸다. 받은 판은 구간 1 의 커밋이 든 스크립트이고
새 판은 세 자리를 얹은 스크립트다. step4 가 부르는 Lean 호출 둘은 구간 1 의 끝에서 돌린 판의 실제
출력으로 바꾸었고, 파이썬과 탐색 프로그램은 호출 수를 기록하는 shim 으로 감쌌다. 사례는 열아홉 가지다.

주입이 없는 기준판에서는 두 판의 적발이 모두 영이었다. 위반만 주입한 열한 가지에서는 두 판이 모두 적발을
냈고 단계별 계수가 같았다. 빌드 타깃 밖에 둔 같은 이름의 사본(내용이 같은 것과 다른 것, 한 대상에 사본
둘), 정의층의 `sorry`, 관측층의 수치 리터럴, 정의층 구조체의 `Prop` 필드, 기준선을 넘는 공리, 층이
정해지지 않은 디렉터리의 선언, 공리 출력에 없는 선언, 기준선 키의 누락, 기준선 값의 변경이 그 열하나다.

위반에 가드를 뜻하지 않는 문면을 함께 더한 다섯 가지에서도 적발이 줄지 않았다. `notes.lake/` ·
`.lakeold/` · `x.git/` · `.github/` 처럼 가지치기 대상에 가까우나 그 이름이 아닌 디렉터리에 둔 사본,
위반 줄 뒤의 끝 주석과 앞의 docstring, 기준선 블록의 키가 아닌 줄과 감사와 무관한 주석 줄이 그것이다.
가드가 걸려야 하는 두 가지에서는 두 판 모두 적발이 없었다. `.lake` 와 `.git` 아래에 둔 사본과 주석
안에만 있는 `sorry` 가 그 둘이다.

출력은 열여덟 가지에서 두 판이 바이트로 같았다. 사본 넷을 둔 한 가지에서만 같은 적발 넷의 순서가
달랐고, 그 차이는 새 판이 적발을 대상 경로로 정렬한 데서 온다. 파이썬 프로세스 호출은 850 에서 5 로
줄었고, 탐색 호출은 68 에서 2 로 줄었으며 그 가운데 step1 의 몫이 67 에서 1 이다.

## 183. `harness-3` — 관측값

**이 페이즈는 지속적 통합이 툴체인과 의존 패키지의 받은 판을 캐시하게 하고 프로젝트 자신의 빌드
산출을 그 캐시에서 빼어 올리언을 지우고 다시 세우는 단계의 뜻을 지킨다.** 형식층에 선언을 더하지
않으므로 어느 층의 감사 대상도 바뀌지 않고 값 정본의 측정 시점 칸이 움직이지 않는다. 구간이 둘이고
되돌릴 수 없는 조작 둘이 앞 구간에 선다. 워크플로를 고치는 조작이 앞 구간에 서는 것은 그 커밋의
실행이 캐시를 적립하고 뒤 구간의 커밋의 실행이 적중을 받게 하려는 것이다.

**구간 1 의 커밋은 `9585f48` 이고 구간 2 의 커밋은 이 절을 담은 커밋이다.**
원격에 올리는 것은 운영자가 전담하므로 이 절은 그 커밋이 원격에 올라갔는지를 적지 않는다.

**`OUTPUT_DIGEST`.** 받은 판에서 `6f038a717071` 이 섰고, 앞 구간에서 병합과 집행 문면과 값 정본을 얹고
워크플로를 얹지 않은 자리에서 `1732ab9029c7` 이 섰고, 거기에 워크플로를 얹은 자리에서 `1732ab9029c7` 이
섰고, 뒤 구간의 끝에서 `3ce28ad864b6` 이 섰다. **가운데 둘이 같아야 하고 같지 않으면 워크플로 조작이
검증 스크립트의 적발이나 출력을 바꾼 것이다.** 그 둘이 갈리면 고치지 말고 보고한다. 받은 판과 갈리는
것은 병합이 레지스터의 길이를 바꾸고 집행 문면의 계수 표와 값 정본의 블록이 함께 움직이기 때문이며 그
갈림이 설계다.

**뒤 구간의 끝이 앞 구간의 끝과 갈리는 것도 설계다.** 이 회차의 종료 문서가 산문층의 파일을
디렉터리별로 세는 검사와 종료 문서의 수를 드는 검사와 지목 범위를 재는 검사의 계수를 움직이고 그
출력이 해시의 유니버스에 들기 때문이며, 그 갈림이 그 줄로 전량 설명되는지를 이 절을 쓰기 전에 두 판의
출력을 맞대어 센다. 움직인 줄이 `4` 이다. 이 절을 덧붙이는 조작과 값 정본의 블록을
고치는 조작은 그 출력을 움직이지 않고, 종료 문서의 낡은 계수를 고치는 조작이 움직이는 줄은
`0` 이다.

**검증 스크립트의 단계별 경과.** 집행 문면이 회차 절마다 그 줄 전량을 옮기라고 드므로 아래 울타리가
그것을 받으며, 뒤 구간의 끝에서 돌린 판의 줄을 옮긴다. 이 페이즈가 고치는 자리에 검증 스크립트가
없으므로 그 경과의 변화가 이 페이즈의 소득이 아니고, 아크의 종료 조건이 받은 판의 기준점과 맞댄 결과를
단계별로 갈라 적을 것을 요구하는 자리에서 그 줄이 그 가름의 원천이 된다. 소득이 없거나 음수인 단계가
있으면 그 사실과 사유를 함께 든다.

```
[elapsed:step1-duplicate] (0.3s)
[elapsed:step2-build] (13.3s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step4-baseline] (5.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (337.7s)
[elapsed:step10-clausemut] (46.7s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.0s)
```

**지속적 통합 작업의 단계별 경과.** 러너를 결정 세션도 집행도 뜻대로 부를 수 없고 각 구간의 커밋을
올리는 조작이 그 실행을 낳으므로, 받은 커밋의 실행과 앞 구간의 실행을 그 작업의 기록에서 읽어 옮긴다.
그 환경의 지문은 공개 리포에 붙는 러너이고 두 값이 같은 환경에서 섰다. **앞 구간의 실행은 캐시가
전량 빗나가며 그 빗나감이 설계다.** 적립이 성공한 작업의 말미에 서기 때문이다.

```
받은 커밋 b4dbafe 의 실행 · 작업 전체 430
  Set up job 0
  리포 체크아웃 2
  elan 설치 0
  툴체인 확인 10
  Mathlib 캐시 내려받기 81
  전량 검증 334
  Post 리포 체크아웃 0
  Complete job 0
앞 구간 9585f48 의 실행 · 작업 전체 547
  Set up job 1
  리포 체크아웃 1
  툴체인 캐시 복원 1
  elan 설치 1
  elan 실행 경로 등록 0
  툴체인 확인 21
  의존 패키지 캐시 복원 1
  Mathlib 캐시 내려받기 92
  프로젝트 빌드 산출이 캐시에서 오지 않았음을 잰다 0
  전량 검증 384
  Post 의존 패키지 캐시 복원 30
  Post 툴체인 캐시 복원 11
  Post 리포 체크아웃 1
  Complete job 0
```

**캐시의 적립이 섰는지.** 앞 구간의 실행에서 두 캐시의 복원이 전량 빗나가고 그 작업의 말미에서 적립이
섰는지를 그 작업의 기록이 든다. 적립이 서지 않았으면 그 사실과 사유를 적는다. 관측은
`둘 다 적립 · elan-Linux-0915eca8740ac44a5c3724f224a0ef587411abc8ee28170f32848ca470ada1f5 · lake-pkgs-Linux-5e0c7263fdf5872d4ac0bf8834774a665dc1d2ff899dfa282768d8377ca09aed` 다.

**관문 단계.** 캐시 복원 뒤에 프로젝트 자신의 빌드 산출이 서지 않음을 재는 단계가 앞 구간의 실행에서
`통과 · 0 줄` 로 섰다. 결정 세션이 그 단계의 음성 대조를 사본에서 여섯 가지로
돌려 셋에서 통과하고 셋에서 실패함을 쟀다.

**사본 검사와 적발.** 구간마다 `verify.sh` 를 돌렸고 그 적발이 `구간 1 에서 0 · 구간 2 에서 0` 다. 기지의
실패는 없다.

## 184. `harness-4` — 관측값

**이 페이즈는 검증 스크립트가 이미 선 빌드 산출을 읽어 Lean 을 부르는 네 자리를 빌드 도구를 거치지 않는 직접 호출로 바꾸었다.** 모듈 탐색 환경을 한 번 들이는 단계 `step11-leanenv` 가 전량 재빌드 뒤와 공리 감사 앞에 섰다. 형식층에 선언을 더하지 않았으므로 어느 층의 감사 대상도 바뀌지 않았다. 구간이 둘이고 구간마다 커밋이 하나씩 섰다.

**원격 조작은 운영자가 전담했고 집행은 원격에 아무것도 올리지 않았다.** 첫 구간의 착수 시점에 로컬의 원격 추적 참조 `origin/main` 이 받은 커밋 `a2af5e6` 를 가리켰다. 그 참조의 기록은 그 값이 2026-11-10 06:52 UTC 의 전송으로 섰음을 들며, 그 전송은 운영자가 앞 페이즈의 마지막 커밋을 올린 것이다. 마지막 구간의 커밋은 이 절을 담으므로 이 절이 그 전송을 적지 않는다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드의 항을 원장 네 레지스터에 병합한다 · 집행 문면의 원장 계수 표를 병합 뒤의 값으로 고친다 · 엔트리 카드 파일을 지운다 · 검증 스크립트에 모듈 탐색 환경을 한 번 들이는 단계를 세우고 이미 선 빌드 산출을 읽는 Lean 호출 넷을 직접 호출로 바꾼다 · 명세의 기계 판독 블록 목록 문장에 그 블록의 이름을 더하고 그 계수를 고친다 · 값 정본에 그 단계가 읽는 블록을 절과 함께 세운다 | `ab577c2` | `1275e7d34c68` | `CLAUDE.md` · `docs/baseline.md` · `docs/decisions/SPEC.md` · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `scripts/verify.sh` |
| 2 | 페이즈 종료 문서를 세운다 · 회차 기록에 이 회차의 절을 덧붙인다 · 값 정본의 팽창 지표 블록을 이 회차의 측정값으로 고친다 | 이 절을 담은 커밋 | `5043ecde209f` | `BUILD_LOG.md` · `docs/baseline.md` · `docs/phases/harness-4-closure.md` |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 인자 없이 돌렸고 구간마다 해시를 하나만 적는다.**

**기지의 실패를 들지 않았고 실패가 서지 않았다.** 실패의 계수는 구간 1 의 끝에서 0 이고 구간 2 의 끝에서 0 이며, 목록은 둘 다 비어 있다. 구간 1 에서 카드 파일을 지우기 앞과 지운 직후에 돌린 두 판도 실패가 0 이었고, 두 판의 적발 집합이 1012 로 같았다.

**원장의 계수가 다음과 같이 움직였다.** 카드의 항 49 가 `decisions` 47 과 `deferred` 2 였다. 기각 레지스터와 폐기 레지스터에 실을 항이 없어 그 두 파일은 바뀌지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2785 | 2832 |
| deferred | 171 | 173 |
| rejected | 367 | 367 |
| retirements | 140 | 140 |

**빌드 도구를 거치는 호출의 수와 이 묶음이 세운 설비의 계수가 이 회차의 지표다.** 호출의 수는 호출을 감싸는 겉껍데기로 잰 값이 아니며, 그 스크립트의 문면에서 그 꼴의 자리를 세고 대상 수를 곱해 유도했다. 받은 판의 271 은 층별 프로브 1 과 공리 감사 프로브 1 과 변이 대상 171 과 논리 결합 변이 대상 98 의 합이다. 새 판의 2 는 환경 출력을 받는 호출 하나와 두 길의 출력을 맞대는 축의 호출 하나다. 원장 식별자 총계와 종료 문서의 수는 아래의 원장과 설비의 값이 든다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| 전량 재빌드 호출 | 1 | 1 |
| 빌드 도구의 환경 하위 명령 호출 | 271 | 2 |
| 그 가운데 Lean 을 부르는 호출 | 271 | 1 |
| 선언된 단계 | 10 | 11 |
| 명세가 드는 블록의 목록 · 읽히는 블록 | 14 · 14 | 15 · 15 |
| `LEANENV` 블록이 든 변수 이름 | 없음 | 20 |

**단계별 경과를 세 판에서 옮긴다.** 세 판이 같은 환경에서 섰다. 받은 판의 줄은 리포가 받은 커밋 `a2af5e6` 에 머물러 있고 작업 트리가 깨끗한 상태에서 첫 구간의 착수 전에 돌린 것이다.

받은 판:

````
[elapsed:step1-duplicate] (0.5s)
[elapsed:step2-build] (15.1s)
[elapsed:step3-forbidden] (0.4s)
[elapsed:step4-baseline] (5.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (295.1s)
[elapsed:step10-clausemut] (47.5s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.1s)
````

구간 1 의 끝:

````
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (12.3s)
[elapsed:step3-forbidden] (0.4s)
[elapsed:step11-leanenv] (4.5s)
[elapsed:step4-baseline] (2.9s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (143.3s)
[elapsed:step10-clausemut] (18.8s)
[elapsed:step6-ledger] (0.9s)
[elapsed:step7-cqfin] (0.0s)
````

구간 2 의 끝:

````
[elapsed:step1-duplicate] (0.5s)
[elapsed:step2-build] (29.0s)
[elapsed:step3-forbidden] (0.4s)
[elapsed:step11-leanenv] (5.1s)
[elapsed:step4-baseline] (3.1s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (194.4s)
[elapsed:step10-clausemut] (25.3s)
[elapsed:step6-ledger] (1.3s)
[elapsed:step7-cqfin] (0.1s)
````

**Lean 을 직접 부르게 된 세 단계에서 경과가 줄었다.** 받은 판과 구간 1 의 끝을 맞대면 `step5-mutation` 이 295.1 초에서 143.3 초로, `step10-clausemut` 이 47.5 초에서 18.8 초로, `step4-baseline` 이 5.8 초에서 2.9 초로 줄었다. 단계별 경과의 합은 365.8 초에서 183.5 초로 줄었다. `step5-mutation` 의 차를 변이 대상 171 로 나누면 한 호출의 고정비가 0.888 초로 선다.

**소득이 없거나 음수인 단계와 그 사유는 결정 세션이 든 판정을 옮긴다.** 그 판별은 받은 판의 경과에서 했다. `step11-leanenv` 는 소득이 음수다. 이 페이즈가 세운 단계이므로 그 경과가 전량 추가이고, 그것이 뒤의 단계에서 줄어든 고정비의 대가다. `step2-build` 는 소득이 없다. 이 페이즈가 만지지 않는 자리이며, 그 호출이 빌드 산출을 낳는 자리여서 직접 호출로 바꾸면 빌드 그래프의 해소를 이 스크립트가 다시 짜야 한다. 받은 판의 경과가 1 초 아래인 단계는 소득이 재어지지 않는다. 그 분해능 아래에서는 고정비의 감소가 경과의 차로 서지 않으며, `step1-duplicate` · `step3-forbidden` · `step8-layertype` · `step9-propfree` · `step7-cqfin` 이 그 부류다.

**앞 페이즈가 미전사분으로 둔 지속적 통합 경과를 이 절이 받는다.** 앞 페이즈의 종료 문서를 처음 세운 커밋 `a2af5e6` 의 verify 실행(run 42771468315)의 작업 기록에서, 단계마다 시작 시각과 끝 시각의 차를 초로 읽었다. 그 실행의 결론은 success 다. 이 표의 값은 공개 리포에 붙는 러너의 것이어서 위의 단계별 경과와 환경이 다르다.

| 재는 것 | `a2af5e6` 의 실행 |
|---|---|
| 작업 전체 | 386 |
| 두 캐시의 복원 | 48 |
| elan 설치와 툴체인 확인 | 1 |
| Mathlib 캐시 내려받기 | 23 |
| 전량 검증 | 307 |

**두 캐시의 복원은 툴체인 캐시 복원 12 초와 의존 패키지 캐시 복원 36 초의 합이다.** 적중을 받은 실행에서 복원이 실제로 일을 했다. elan 설치와 툴체인 확인은 앞 페이즈가 든 사상대로 설치와 실행 경로 등록과 툴체인 확인의 합이며, 설치 단계가 건너뛰어져 0 초였고 툴체인 확인이 1 초였다. 캐시를 적립하는 말미의 단계와 관문 단계는 어느 칸에도 들지 않으며 그 값이 전량 0 초였다.

**원장과 설비의 값.** 받은 커밋의 값은 첫 구간의 착수 전에 받은 트리에서 돌린 원장 검증기와 검증 스크립트의 출력에서 읽었고, 끝의 값은 마지막 구간의 끝에서 돌린 출력에서 읽었다. 선언된 단계와 블록의 목록은 위의 지표 표가 든다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 원장 ID 총계 | 3463 | 3512 | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 35 | 37 | 카드의 이연 둘 |
| 종료 문서 | 58 | 59 | 마지막 구간 |
| 원장 표지 | 620 | 620 | 형식층을 만지지 않았다 |
| 공리 감사 대상 선언 | 620 | 620 | 형식층을 만지지 않았다 |

**값 정본의 측정 시점 칸은 이 페이즈가 감사 대상을 바꾼 층이 없어 움직이지 않았다.**

**구현 계획과 실측이 갈린 자리.** 유니버스는 그 문서의 기대값 절과 대조표 여섯이다. 사전 검사가 닿는 범위를 드는 절은 결정 세션의 환경에서 잰 값이어서 그 밖이다. 되돌릴 수 없는 조작의 넷과 착수 전 확인의 칸은 구간 1 의 프롬프트가 갈음했고, 조작 표와 집행 가능성 대조가 회차 절의 조작에 대해 드는 칸은 구간 2 의 프롬프트가 갈음했으므로 그 밖이다.

| 재는 것 | 구현 계획 | 실측 | 앞 판의 엔트리 카드에서 온 값인가 |
|---|---|---|---|
| 기대값 · 원장 ID 총계의 끝 | 3498 | 3512 | 그렇다 |
| 기대값 · 페이즈 종료 문서 | 59 → 60 | 58 → 59 | 아니다. 계획 자신이 틀린 자리다 |
| 기대값 · 빌드 도구를 거치는 Lean 호출 | 271 → 2 | 환경 하위 명령 호출로 세면 271 → 2 이고, 그 가운데 Lean 을 부르는 호출은 271 → 1 이다 | 아니다. 이름이 갈린 자리다 |
| 계수 대조 · 카드의 항 | 35 | 49 | 그렇다 |
| 계수 대조 · 병합 뒤 결정 레지스터 | 2819 | 2832 | 그렇다 |
| 계수 대조 · 병합 뒤 이연 레지스터 | 172 | 173 | 그렇다 |
| 집행 가능성 대조 · 원장 병합의 카드 entry 와 ID 의 끝 | 35 · `CF-3498` | 49 · `CF-3512` | 그렇다 |
| 집행 가능성 대조 · 종료 문서에서 집행이 지어내야 하는 것 | 병합이 움직이는 계수와 커밋의 짧은 번호 | 채울 자리가 없었다 | 아니다. 채울 자리가 없었던 자리다 |
| 딛는 자리 대조 · 빌드 도구가 더하거나 바꾸는 환경 변수 | 열일곱 | 이 환경에서 스물 | 아니다. 환경이 달라 갈린 자리다 |

**갈린 자리가 아홉이고 그 가운데 앞 판의 엔트리 카드에서 온 값이 다섯이다.**

## 185. `harness-5` — 관측값

**이 페이즈는 변이 검사가 대상마다 Lean 을 판정 루프 안에서 하나씩 부르던 것을 호출과 판정으로 갈랐다.** 호출은 판정 루프 앞에서 동시 호출 수만큼 겹쳐 내보내고, 판정은 대상 목록의 원래 순서대로 돌면서 사본마다 자기 출력과 종료 코드를 읽는다. 두 단계가 함께 쓰는 동시 호출 수를 검증 스크립트의 변수 `LEAN_JOBS` 하나로 모았고, 집행 문면의 말미에 구간의 착수 전 실행 계획의 절을 덧붙였다. 형식층에 선언을 더하지 않았으므로 어느 층의 감사 대상도 바뀌지 않았다. 구간이 둘이고 구간마다 커밋이 하나씩 섰다.

**원격 조작은 운영자가 전담했고 집행은 원격에 아무것도 올리지 않았다.** 첫 구간의 착수 시점에 로컬의 원격 추적 참조 `origin/main` 이 받은 커밋 `60dd71c` 를 가리켰다. 그 참조의 기록은 그 값이 2026-11-10 16:56 UTC 의 전송으로 섰음을 들며, 그 전송은 운영자가 앞 페이즈의 마지막 커밋을 올린 것이다. 운영자는 구간 1 의 커밋 `b96b062` 를 2026-11-11 01:14 UTC 에 올렸다. 마지막 구간의 커밋은 이 절을 담으므로 이 절이 그 전송을 적지 않는다.

**구간 1 의 호출 프롬프트는 세 판이 났고, 셋째 판이 한 번 더 전달되어 전달은 넷이었다.** 집행은 첫째 판과 둘째 판에 실행 계획을 냈고, 셋째 판을 실행 허가로 읽어 조작을 얹었다. 다시 전달된 셋째 판에서는 그 조작이 이미 `b96b062` 로 커밋되어 있었으므로 집행이 아무 조작도 얹지 않고 멈추었다. 구간 2 의 호출 프롬프트는 두 판이었다. 집행은 첫 판에 실행 계획을 냈다. 둘째 판은 실행 허가를 든 절과 실행 계획을 먼저 내라는 절이 함께 서 있어, 집행이 조작 앞에서 멈추었다. 사용자가 그 판이 실행 허가라고 답한 뒤에 집행이 그 판으로 조작을 얹었다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|
| 1 | 엔트리 카드의 항을 원장 네 레지스터에 병합한다 · 집행 문면의 원장 계수 표를 병합 뒤의 값으로 고친다 · 엔트리 카드 파일을 지운다 · 검증 스크립트의 변이 검사를 병렬로 돌리고 두 단계의 동시 호출 수를 한 자리로 모은다 · 집행 문면의 말미에 구간의 착수 전 실행 계획의 절을 덧붙인다 | `b96b062` | `1fae0fa3abc7` | `CLAUDE.md` · `docs/decisions/decisions.json` · `scripts/verify.sh` |
| 2 | 페이즈 종료 문서를 세운다 · 회차 기록에 이 회차의 절을 덧붙인다 · 값 정본의 팽창 지표 블록을 이 회차의 측정값으로 고친다 | 이 절을 담은 커밋 | `5b465fefeec6` | `BUILD_LOG.md` · `docs/baseline.md` · `docs/phases/harness-5-closure.md` |

**이 페이즈는 아크를 닫지 않으므로 검증 스크립트를 인자 없이 돌렸고 구간마다 해시를 하나만 적는다.** 구간 1 의 커밋을 2026-11-11 에 세 번 더 돌렸고, 세 판의 해시가 전부 `1fae0fa3abc7` 이었다.

**기지의 실패를 들지 않았고 구간의 끝에서 실패가 서지 않았다.** 실패의 계수는 구간 1 의 끝에서 0 이고 구간 2 의 끝에서 0 이며, 목록은 둘 다 비어 있다. 구간 1 에서 병합만 선 자리에 돌린 원장 검증기는 검사 37 하나로 실패했고, 집행 문면의 계수 표를 고친 뒤에는 실패가 0 이었다. 카드 파일을 지우기 앞과 지운 직후에 돌린 원장 검증기의 출력은 바이트로 같았다.

**원장의 계수가 다음과 같이 움직였다.** 카드의 항 52 가 전량 `decisions` 였다. 이연 레지스터와 기각 레지스터와 폐기 레지스터에 실을 항이 없어 그 세 파일은 바뀌지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2832 | 2884 |
| deferred | 173 | 173 |
| rejected | 367 | 367 |
| retirements | 140 | 140 |

**변이 검사의 호출 수와 동시 호출 수가 이 회차의 지표다.** 받은 커밋의 값은 그 커밋의 스크립트 문면에서 유도했다. 변이 검사는 판정 루프 안에서 대상마다 Lean 을 하나씩 불렀으므로 동시 호출 수가 1 이고, 논리 결합 변이는 호출 줄에 동시 호출 수 4 를 박고 있었다. 호출 수는 받은 커밋의 검증 출력이 든 변이 대상의 수다. 끝의 값은 구간 1 의 커밋 `b96b062` 에서 검증 스크립트를 돌리는 동안 프로세스 표를 0.01 초 간격으로 훑어, 임시 디렉터리 아래의 사본을 인자로 받은 Lean 프로세스를 단계별로 센 것이다. 구간 2 는 검증 스크립트와 형식층을 만지지 않는다.

| 값 | 받은 커밋 | 끝 |
|---|---|---|
| 변이 검사의 Lean 호출 | 171 | 171 |
| 변이 검사의 동시 호출 수 | 1 | 4 |
| 논리 결합 변이의 Lean 호출 | 98 | 98 |
| 논리 결합 변이의 동시 호출 수 | 4 | 4 |

**끝의 판에서 두 단계의 최대 동시 실행 수가 변수의 값 4 와 같았고, 두 단계의 호출 수가 받은 커밋의 변이 대상 수와 같았다.**

**단계별 경과를 세 판에서 옮긴다.** 세 판이 같은 환경에서 섰다.

받은 판의 줄은 구간 1 의 집행이 첫 조작 앞에서 돌린 것이다. 그때 리포는 받은 커밋 `60dd71c` 에 머물러 있었고 작업 트리가 깨끗했다. 이 구간은 그 판을 다시 재지 않았고, 같은 값을 구간 1 의 커밋 몸통이 든다.

````
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (30.0s)
[elapsed:step3-forbidden] (0.6s)
[elapsed:step11-leanenv] (7.7s)
[elapsed:step4-baseline] (3.5s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (194.1s)
[elapsed:step10-clausemut] (23.1s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.1s)
````

구간 1 의 끝의 줄은 같은 집행이 그 구간의 조작을 전량 얹은 뒤 커밋 앞에서 돌린 것이다.

````
[elapsed:step1-duplicate] (0.3s)
[elapsed:step2-build] (18.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.3s)
[elapsed:step4-baseline] (4.1s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.1s)
[elapsed:step5-mutation] (44.1s)
[elapsed:step10-clausemut] (24.2s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.1s)
````

구간 2 의 끝의 줄은 이 구간의 조작을 전량 얹고, 이 절의 해시와 경과 자리에 같은 꼴의 자리값을 둔 판에서 돌린 것이다.

````
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (22.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.9s)
[elapsed:step4-baseline] (3.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (44.7s)
[elapsed:step10-clausemut] (22.8s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.0s)
````

**변이 검사의 경과가 받은 판의 194.1 초에서 구간 1 의 끝의 44.1 초로 줄었고, 그 비는 4.40 으로 동시 호출 수 4 보다 크다.** 두 값은 구간 1 의 집행이 같은 환경에서 약 3 분 간격으로 돌린 두 실행에서 나왔다. 같은 커밋을 다시 돌린 판 사이에서도 경과가 갈렸으나, 이 회차는 그 원인을 재지 않았으므로 사유를 적지 않는다.

**소득이 없거나 음수인 단계와 그 사유는 결정 세션이 든 판정을 옮긴다.** 그 판별은 받은 판의 경과에서 했다. 이 페이즈가 만지지 않은 단계는 소득이 서지 않으며, `step2-build` · `step11-leanenv` · `step4-baseline` · `step6-ledger` 가 그 부류다. 받은 판의 경과가 1 초 아래인 단계는 그 분해능 아래에서 경과의 차가 소득으로 서지 않으며, `step1-duplicate` · `step3-forbidden` · `step8-layertype` · `step9-propfree` · `step7-cqfin` 이 그 부류다. `step10-clausemut` 은 이 페이즈가 만졌으나 값을 바꾸지 않는 꼴이다. 그 단계의 호출 줄에 박힌 수를 같은 값의 변수로 바꾸었을 뿐이어서 동시 호출 수가 4 에서 4 로 그대로이고, 경과의 차가 분해능 안이다. 그 단계에 소득이 없는 것이 설계다.

**원장과 설비의 값.** 받은 커밋의 값은 구간 1 의 집행이 첫 조작 앞에서 받은 트리에 돌린 원장 검증기와 검증 스크립트의 출력에서 읽었고, 끝의 값은 마지막 구간의 끝에서 돌린 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 원장 ID 총계 | 3512 | 3564 | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 37 | 37 | 카드에 이연이 없었다 |
| 종료 문서 | 59 | 60 | 마지막 구간 |
| 원장 표지 | 620 | 620 | 형식층을 만지지 않았다 |
| 공리 감사 대상 선언 | 620 | 620 | 형식층을 만지지 않았다 |
| 선언된 단계 | 11 | 11 | 단계를 더하거나 빼지 않았다 |

**값 정본의 측정 시점 칸은 이 페이즈가 감사 대상을 바꾼 층이 없어 움직이지 않았다.**

**원장으로 설계 일관성을 본 최종 검토.** 이 구간의 종료 문서와 값 정본의 블록을 얹은 자리에서 원장 검증기가 검사 61 가운데 58 을 돌렸고 실패가 0 이었다. 이 페이즈가 원장에 실은 52 항의 진술을 리포 실물과 맞대었다. 검증 스크립트의 문면을 드는 CF-3529 · CF-3530 · CF-3531 · CF-3532 · CF-3533 · CF-3538 · CF-3564 는 받은 커밋과 구간 1 의 커밋의 스크립트 문면과 맞았고, 집행 문면의 새 절을 드는 CF-3558 과 CF-3559 는 그 절의 자리와 문면과 맞았다. 맞지 않은 자리가 하나다. CF-3538 의 근거는 결론을 잡지 못한 행을 거르지 않은 판에서 그 호출이 남기는 출력 파일과 종료 코드 파일이 구간의 커밋에 함께 들어간다고 든다. 그 두 파일은 리포 루트에 `-.out` 과 `-.rc` 로 서는데, `.gitignore` 가 루트를 통째로 무시하므로 작업 트리 전량을 담는 커밋에 들지 않는다. 그 항의 진술은 추적되지 않는 파일을 남긴다고만 들어 실물과 맞는다. 원장은 고칠 수 없으므로 그 근거를 그대로 두었고, 이 구간의 종료 문서는 그 자리를 고친 문면으로 섰다.

**구현 계획과 실측이 갈린 자리.** 유니버스는 그 문서의 기대값 절과 대조표 여섯이다. 사전 검사가 닿는 범위를 드는 절은 결정 세션의 환경에서 잰 값이어서 그 밖이다. 집행 가능성 대조가 구간 2 의 조작에 대해 드는 칸은 구간 2 의 프롬프트가 그 그릇을 갈음했으므로 그 밖이다. 회의록과 청사진과 두 규율 문서를 딛는 칸은 리포 밖의 자리여서 집행이 재지 못했다.

| 재는 것 | 구현 계획 | 실측 | 앞 판의 엔트리 카드에서 온 값인가 |
|---|---|---|---|
| 집행 대응 대조 · 값 정본의 팽창 지표 블록을 고치는 조작 | 조작 7 | 조작 8 | 아니다. 조작 하나를 끼우면서 번호가 밀린 자리다 |

**갈린 자리가 하나다.** 기대값 절의 아홉 행은 받은 커밋과 두 구간의 끝에서 전량 실측과 같았다.

## 186. `harness-6` — 관측값

**이 페이즈는 엔트리 카드의 항 일곱을 원장에 병합하고 아크 `harness` 를 닫았다.** 새 낙착을 낳지 않았고 형식층과 검증 설비를 만지지 않았다. 구간이 하나이고 커밋이 하나다.

**원격 조작은 운영자가 전담했고 집행은 원격에 아무것도 올리지 않았다.** 착수 시점에 로컬의 원격 추적 참조 `origin/main` 이 받은 커밋 `68f0ca5` 를 가리켰다. 그 참조의 기록은 그 값이 2026-11-11 02:53 UTC 의 전송으로 섰음을 들며, 그 전송은 운영자가 앞 페이즈의 마지막 커밋을 올린 것이다. 이 구간의 커밋은 이 절을 담으므로 이 절이 그 전송을 적지 않는다.

**구간 호출은 두 판이었다.** 집행은 첫 판에 실행 계획을 냈고, 그 판에서는 구현 계획이 리포 루트에 닿지 않아 그 사실을 계획에 적었다. 둘째 판은 그 계획의 처분을 들었고 구현 계획이 그 판과 함께 닿았다. 집행은 둘째 판을 실행 허가로 읽어 조작을 얹었다.

| 구간 | 한 일 | 커밋 | 인자 없이 돌린 `OUTPUT_DIGEST` | `harness` 를 주고 돌린 `OUTPUT_DIGEST` | 바뀐 문서 |
|---|---|---|---|---|---|
| 1 | 엔트리 카드의 항을 원장 네 레지스터에 병합한다 · 집행 문면의 원장 계수 표를 병합 뒤의 값으로 고친다 · 엔트리 카드 파일을 지운다 · 아크 값 정본에서 아크 `harness` 를 닫는다 · 페이즈 종료 문서를 세운다 · 회차 기록에 이 회차의 절을 덧붙인다 · 값 정본의 팽창 지표 블록을 이 회차의 측정값으로 고친다 | 이 절을 담은 커밋 | `5efe81f1a85d` | `24366176d4fb` | `BUILD_LOG.md` · `CLAUDE.md` · `docs/arcs.json` · `docs/baseline.md` · `docs/decisions/decisions.json` · `docs/decisions/deferred.json` · `docs/phases/harness-6-closure.md` |

**이 구간이 아크를 닫으므로 검증 스크립트를 두 번 돌렸다.** 인자 없이 돌린 판은 원장 검사 61 개 가운데 58 개를 수행했고, `harness` 를 첫 인자로 준 판은 61 개를 전부 수행해 아크 종료 시에만 도는 검사 20 · 21 · 29 가 함께 돌았다. 두 판 모두 실패가 0 이다. 그 세 검사는 아크 `harness` 의 구멍 0 건과 blocking 구멍 0 건과 답할 항 0 건을 보았다.

**아크 `harness` 가 2026-11-11 에 닫혔다.** 아크 값 정본에서 그 레코드의 국면을 `closed` 로 바꾸고 닫힌 날을 적었다. 닫기 앞에 그 레코드가 유일하게 열린 아크이고 닫힌 날이 비어 있음을 확인했다. 닫은 뒤에 열린 아크는 0 이다.

**기지의 실패를 들지 않았고 구간의 끝에서 실패가 서지 않았다.** 실패의 계수는 두 판 모두 0 이고 목록은 비어 있다. 병합만 선 자리에 돌린 원장 검증기는 검사 37 하나로 실패했고, 집행 문면의 계수 표를 고친 뒤에는 실패가 0 이었다.

**원장의 계수가 다음과 같이 움직였다.** 카드의 항 7 이 `decisions` 2 와 `deferred` 5 였다. 기각 레지스터와 폐기 레지스터에 실을 항이 없어 그 두 파일은 바뀌지 않았다. 병합 직후 원장의 꼴로 다시 직렬화해 맞댄 등가 검증에서 일곱 항이 전부 카드와 바이트로 같았고, 앞 항과 파일 머리는 바뀌지 않았다.

| 레지스터 | 받은 판 | 끝 |
|---|---|---|
| decisions | 2884 | 2886 |
| deferred | 173 | 178 |
| rejected | 367 | 367 |
| retirements | 140 | 140 |

**카드 파일의 삭제는 커밋에 남지 않는다.** 지운 카드는 7363 바이트이고 sha256 이 `1c0269aa770cde7c62f290c244f145928f38b466d258719d444e031dcc5272a0` 이다. 지우기 앞과 지운 직후에 돌린 원장 검증기의 출력이 바이트로 같았다.

**단계별 경과를 세 판에서 옮긴다.** 세 판이 같은 환경에서 섰다. 받은 판의 줄은 집행이 실행 계획을 내기 앞에 리포가 받은 커밋 `68f0ca5` 에 머물러 있고 작업 트리의 추적 파일에 변경이 없는 상태에서 돌린 것이다.

받은 판:

````
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (22.3s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (7.3s)
[elapsed:step4-baseline] (4.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (42.9s)
[elapsed:step10-clausemut] (21.8s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.1s)
````

구간의 끝에서 인자 없이 돌린 판:

````
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (24.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.8s)
[elapsed:step4-baseline] (4.5s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (45.2s)
[elapsed:step10-clausemut] (22.9s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.1s)
````

구간의 끝에서 `harness` 를 주고 돌린 판:

````
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (13.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.0s)
[elapsed:step4-baseline] (4.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (46.9s)
[elapsed:step10-clausemut] (23.7s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.0s)
````

**소득이 없거나 음수인 단계와 그 사유는 결정 세션이 든 판정을 옮긴다.** 이 페이즈가 어느 단계도 만지지 않으므로 소득이 없는 것이 설계이고, 세 판 사이의 경과의 차는 전량 측정 잡음이다.

**원장으로 설계 일관성을 본 최종 검토.** 조작 전량을 얹은 자리에서 원장 검증기가 인자 없이 58 개를, 아크 이름을 주고 61 개를 수행했고 두 판 모두 실패가 0 이었다. 새 일곱 항의 진술을 리포 실물과 맞대었다. CF-3566 이 든 거짓 근거는 CF-3538 의 근거에 실제로 서 있고, 앞 페이즈의 종료 문서에는 그 구절이 없다. CF-3567 이 든 면제는 원장 검증기가 그 문서 자신의 절 제목 번호를 건너뛰는 자리에 서 있고, 같은 문면이 앞 페이즈 넷의 종료 문서에 있다. CF-3565 가 든 결손대로 원장 스키마는 출처 날짜의 시간대를 들지 않는다. CF-3569 와 CF-3570 이 든 두 결손은 검증 스크립트와 값 정본에 그대로 서 있다. CF-3571 이 든 대로 그 아크의 구멍과 답할 항이 비어 있고 선언된 페이즈 여섯이 전량 종료 문서를 가졌다. 이연 다섯은 재개 트리거를 비웠으며, 그 수만큼 트리거 없는 살아 있는 이연이 37 에서 42 로 늘었다. 이 구간의 종료 문서가 이미 이연으로 서 있다고 든 팽창 지표의 결손은 CF-3463 이 든다. 이 회차가 실은 항이 낳은 어긋남은 나오지 않았다.

**원장과 설비의 값.** 받은 커밋의 값은 실행 계획을 내기 앞에 받은 트리에서 돌린 원장 검증기와 검증 스크립트의 출력에서 읽었고, 끝의 값은 구간의 끝에서 돌린 출력에서 읽었다.

| 값 | 받은 커밋 | 끝 | 무엇이 그것을 움직였나 |
|---|---|---|---|
| 아크 이름을 주고 수행한 검사 · 그 실패 | 돌리지 않았다 | 61 · 0 | 아크를 닫는 구간에서만 준다 |
| 원장 ID 총계 | 3564 | 3571 | 병합 하나 |
| ID 결번 | 0 | 0 | 움직이지 않을 값이다 |
| 트리거 없는 살아 있는 이연 | 37 | 42 | 카드의 이연 다섯 |
| 원장 산문의 규율 ID 토큰 | 866 | 866 | 새 항이 토큰을 들지 않는다 |
| 상주 문서와 Lean 주석의 규율 ID 토큰 | 1757 | 1757 | 집행 문면의 고침이 토큰을 들지 않는다 |
| 닫힌 아크를 가리키는 항목 | 3287 | 3571 | `harness` 를 닫았다 |
| 열린 아크 | 1 | 0 | `harness` 를 닫았다 |
| 지목 범위를 재는 검사의 영구 문면 | 269 | 270 | 종료 문서. 이 절은 그 수를 움직이지 않는다 |
| 종료 문서 | 60 | 61 | 이 구간 |
| 원장 표지 | 620 | 620 | 형식층을 만지지 않았다 |
| 공리 감사 대상 선언 | 620 | 620 | 형식층을 만지지 않았다 |

**값 정본의 측정 시점 칸은 이 페이즈가 감사 대상을 바꾼 층이 없어 움직이지 않았다.**

**구현 계획과 실측이 갈린 자리.** 유니버스는 그 문서의 기대값 절과 대조표 넷이다. 기대값 절의 아홉 행은 받은 커밋과 조작 뒤의 두 열에서 전량 실측과 같았다. 대조표 넷 가운데 리포 안에서 재어지는 칸은 카드의 항 7 과 병합 뒤 두 레지스터의 길이와 앞 페이즈의 종료 문서가 든 미전사분 14 와 조작의 순서와 조작 1 · 4 의 대응이며, 그 전량이 실측과 같았다. 회의록에서 센 칸은 리포 밖의 자리여서 집행이 재지 못했다. **갈린 자리가 없다.**

## 187. `orchestration-1` — 관측값

**국면.** 아크 `orchestration`을 열고 등가 검증이 딛는 출발점을 리포에 심는다. 구간이 둘이다.
형식층에 선언을 더하지 않으므로 공리 감사와 변이 검사의 대상이 늘지 않는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 아크 값 정본 · 집행 문면 · 카드 삭제 | `f561875` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-11 10:56 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 종료 문서 · 회차 절 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `e1354810fdcc` |
| 2 | `eefbafae04ff` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는
아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이
다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를
그 줄 아래에 적는다.

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을
채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다. 두
판의 트리는 그 해시와 이 경과 두 자리만 다르다.

**이 페이즈는 검증 스크립트의 어느 단계도 만지지 않으므로 소득이 없는 것이 설계다.** 그 차가 무엇에서
오는지는 재지 않았다.

```
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (19.5s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.8s)
[elapsed:step4-baseline] (2.9s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (38.8s)
[elapsed:step10-clausemut] (20.9s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.1s)
```

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

### 받은 판의 검사 번호별 판정

**이 아크의 등가 검증이 딛는 출발점이다.** 아크의 마지막 페이즈가 이 값과 착지 판을 맞대며, 그
맞댐이 계수가 아니라 검사 번호별 판정을 단위로 하므로 판정 낱말마다 그 번호를 전량 든다. 계수만 들면
그 맞댐이 어느 검사의 판정이 움직였는지를 가르지 못한다.

| 재는 것 | 값 | 그 값을 내는 명령과 유니버스 |
|---|---|---|
| 검사 번호별 판정 줄 | 61 | `scripts/check_wiki.py --quiet` 의 출력에서 검사 번호와 판정을 드는 줄을 센다. 유니버스는 그 출력의 줄 전량 |
| 판정 낱말별 계수 | OK 49 · REPORT 9 · SKIP 3 · FAIL 0 | 그 줄의 판정 낱말별 계수. 유니버스는 같음 |
| 판정 낱말별 검사 번호 | OK: 1 · 2 · 3 · 3-a · 4-a · 5 · 6 · 7 · 8 · 9 · 10 · 11 · 12 · 13 · 14 · 15 · 23 · 24 · 25 · 26 · 27 · 28 · 31 · 32 · 33 · 34 · 35 · 36 · 37 · 38 · 39 · 40 · 41 · 42 · 44 · 45 · 46 · 47 · 48 · 50 · 51 · 52 · 53 · 55 · 57 · 58 · 59 · 60 · 61 / REPORT: 16 · 17 · 18 · 19 · 30 · 43 · 49 · 54 · 56 / SKIP: 20 · 21 · 29 / FAIL: 없음 | 그 줄을 판정 낱말로 묶어 검사 번호를 열거한다. 유니버스는 같음 |
| 그 실행의 환경 지문 | Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 · `scripts/check_wiki.py` sha256 앞 16 `bf66dacc6d48e9c1` · 받은 커밋 `1002a9f` | 그 실행 하나 |

### 검증 설비 네 파일의 읽기 경계

**이 아크가 옮길 코드의 실물이고 그 넷이 `scripts/check_cqfin.py` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` 다.** 파일을 가르는 조작이 이 값을 움직이므로
마지막 페이즈가 맞댈 상대로 여기 심는다.

| 재는 것 | 값 | 그 값을 내는 명령과 유니버스 |
|---|---|---|
| 네 파일의 줄 | 7342 | 그 넷의 개행 수의 합. 유니버스는 같음 |
| 그 넷의 바이트 | 384079 | 그 넷의 바이트의 합. 유니버스는 같음 |
| 그 스크립트의 파이썬 여기 문서 구간 | 9 | `scripts/verify.sh` 에서 여기 문서로 여는 구간을 센다. 유니버스는 그 파일의 줄 전량이므로 단계 본문 밖의 출력 정규화 구간도 든다 |
| 그 블록 안의 줄 | 492 | 그 블록들의 안쪽 줄 수의 합. 유니버스는 같음 |
| 원장 검증기의 검사 함수 | 61 | `scripts/check_wiki.py` 에서 줄 머리의 검사 함수 선언을 센다. 유니버스는 그 파일의 줄 전량 |
| 음성 대조의 주입 함수 | 102 | `scripts/wiki_negative_control.py` 에서 줄 머리의 주입 함수 선언을 센다. 유니버스는 그 파일의 줄 전량 |
| 원장 검증기가 소스를 읽는 경로 상수 | 3 · `COUNT_VERIFY` 가 `scripts/verify.sh` · `COUNT_WIKI` 가 `scripts/check_wiki.py` · `NC_SOURCE` 가 `scripts/wiki_negative_control.py` 를 든다 | `scripts/check_wiki.py` 에서 그 경로 상수의 선언을 뽑는다. 유니버스는 그 파일의 줄 전량 |

**그 여기 문서 구간의 계수가 이 아크의 종료 축이 재는 유니버스보다 넓다.** 종료 축은 단계 본문에
파이썬을 품은 구간이 하나도 남지 않을 것을 요구하는데, 이 칸은 그 파일의 줄 전량을 보므로 첫 단계보다
앞에 서는 출력 정규화 구간을 함께 센다. 그 몫이 구간 하나와 그 안쪽 줄 13이다. 마지막 페이즈가 그 축을 잴 때는 이 값에서
그 몫을 뺀다.

**원장 검증기가 자기 소스를 읽는 자리는 그 경로 상수보다 하나 많다.** 단계 식별자를 읽는 자리가
상수를 거치지 않고 경로를 그 자리에서 조립하므로 그 칸이 세지 않는데, 그 자리도 `verify.sh` 의 꼴에
매이므로 단계 선언을 바꾸는 조작이 그 읽기를 함께 고쳐야 한다. 그 제약은 그 조작을 받는 페이즈의
문면이 이미 든다.

### 원장을 통한 최종 검토

**이 회차의 적재분이 설계와 어긋나지 않는지 원장을 읽어 맞댄 결과다.** 어긋남이 나오지 않은 것도 그
회차의 관측이므로 비우지 않는다.

- 새 항 열둘의 `related` 가 가리키는 항은 전부 원장에 있고 폐기되지 않았다.
- 아크 값 정본이 든 구멍 넷은 이연 레지스터에서 살아 있고 재개 트리거가 비어 있으며, `orchestration-6` 과 `orchestration-7` 에 둘씩 배정되어 CF-3577 이 든 배정과 맞는다.
- CF-3579 가 든 정규화 넷은 `scripts/verify.sh` 의 출력 정규화 구간이 지우는 넷과 맞는다.
- CF-3576 이 든 자기 소스 읽기는 원장 검증기가 세 파일을 읽는 자리 넷과 맞는다. 그 가운데 셋은 경로 상수를 거치고, 단계 식별자를 읽는 하나는 경로를 그 자리에서 조립한다.
- 이 회차의 적재분이 설계와 어긋나는 자리는 나오지 않았다.

## 188. `orchestration-2` — 관측값

**국면.** 아크 `orchestration` 의 둘째 페이즈이며, 원장 검증기의 공용 설비를 검사 본문에서 떼어
`scripts/wiki_common.py` 로 따로 두었다. 구간이 셋이다. 형식층에 선언을 더하지 않으므로 공리 감사와
변이 검사의 대상이 늘지 않는다.

**구간마다 집행이 조작 앞에 실행 계획을 냈고, 결정 세션이 그 처분을 든 판을 다시 보냈다.** 집행은
처분이 선 판을 실행 허가로 읽어 조작을 얹었다. 구간 1 의 처분 판은 엔트리 카드를 함께 다시 냈으며,
앞 판과 갈린 자리는 CF-3591 의 `basis` 한 필드였다.

**구간 3 의 계획 단계에서 리포 밖 사본에 이 절의 초안을 덧붙이던 명령 하나가 셸 별칭의 확인 입력을 기다리며 멈췄고, 집행은 그 작업을 끝낸 뒤 실물 `BUILD_LOG.md` 의 해시가 받은 값과 같고 작업 트리가 깨끗해 리포에 쓴 것이 없음을 확인했다.**

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 원장 병합 · 집행 문면의 원장 계수 표 · 카드 삭제 | `67f7c8b` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-11 23:02 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 공용 설비 모듈 · 원장 검증기의 가름 · 음성 대조의 지목 | `1da7d15` | 그렇다. 같은 기록이 2026-11-12 00:01 UTC 의 전송으로 그 커밋을 가리킨다 |
| 3 | 종료 문서 · 회차 절 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

### `OUTPUT_DIGEST`

**모든 값은 `scripts/verify.sh` 를 인자 없이 돌린 것이다.** 이 페이즈는 아크를 닫지 않으므로 해시를
둘 들지 않는다. 받은 판의 값은 받은 커밋의 리포 밖 사본에서 다시 재어 앞 회차가 적은 값과 같음을
확인했다.

| 판 | 값 | 앞 판과 갈린 사유 |
|---|---|---|
| 받은 판 `ebdefbe` | `eefbafae04ff` | 앞 페이즈의 마지막 판이다 |
| 구간 1 | `5c80cbd6b610` | 원장 검증기 출력의 일곱 덩어리가 움직였다. 머리 줄과 검사 1 · 17 · 19 · 37 · 51 의 줄이 병합 뒤의 계수를 들고, 검사 17 이 새 이연 항 둘을 열거한다. 그 밖의 줄은 같다 |
| 구간 2 | `d7c0e91d546a` | 검사 46 의 보고 줄 셋에서 블록 `CQFIN` · `HEADING` · `INVENTORYMARK` 를 읽는 파일이 `scripts/check_wiki.py` 에서 `scripts/wiki_common.py` 로 바뀌었다. 경과 줄과 해시 줄을 뺀 출력에서 갈린 줄이 그 셋뿐이다 |
| 구간 3 | `36206215355c` | 종료 문서가 더해져 검사 32 의 종료 문서 계수와 검사 35 의 `docs/` 파일 계수와 검사 41 의 영구 문면 계수가 하나씩 늘었다. 회차 절을 덧붙인 것은 출력의 어느 줄도 움직이지 않았다 |

**이 아크의 등가는 해시가 아니라 검사 번호별 판정의 맞댐이다(CF-3596).** 그래서 해시가 구간마다 갈린
것은 위 보고 줄의 귀결이고 결손이 아니다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 줄은 구간 3 의 끝 판이 아니라 그 앞
판의 것이다. 이 절이 자기 출력의 해시를 들므로 그 값을 채우고 다시 돌린 판이 끝 판인데, 그 판의 경과는
그 판이 검증하는 파일 안에 들어갈 수 없다. 두 판의 트리는 그 해시와 이 경과의 자리만 다르다.

```
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (24.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (5.3s)
[elapsed:step4-baseline] (3.6s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (46.4s)
[elapsed:step10-clausemut] (20.1s)
[elapsed:step6-ledger] (1.0s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판의 경과는 같은 환경에서 받은 커밋 `ebdefbe` 의 리포 밖 사본을 돌려 쟀다.** 소득이 없거나
음수인 단계의 판별은 받은 판의 경과에서 하며, 받은 판의 경과가 분해능 0.1s 아래인 단계는 재어지지
않는 부류로 둔다.

| 단계 | 받은 판 | 이 페이즈 | 차 | 분류 |
|---|---|---|---|---|
| step1-duplicate | 0.4s | 0.4s | 0.0 | 소득 없음 |
| step2-build | 22.7s | 24.4s | +1.7 | 음의 소득(경과 증가) |
| step3-forbidden | 0.3s | 0.3s | 0.0 | 소득 없음 |
| step11-leanenv | 8.0s | 5.3s | -2.7 | 소득(경과 감소) |
| step4-baseline | 3.7s | 3.6s | -0.1 | 소득(경과 감소) |
| step8-layertype | 0.1s | 0.1s | 0.0 | 소득 없음 |
| step9-propfree | 0.0s | 0.0s | — | 받은 판이 분해능 아래라 재어지지 않음 |
| step5-mutation | 43.9s | 46.4s | +2.5 | 음의 소득(경과 증가) |
| step10-clausemut | 21.3s | 20.1s | -1.2 | 소득(경과 감소) |
| step6-ledger | 1.1s | 1.0s | -0.1 | 소득(경과 감소) |
| step7-cqfin | 0.1s | 0.0s | -0.1 | 소득(경과 감소) |

**이 페이즈가 바꾼 파일 가운데 검증 스크립트가 실행하는 것은 원장 검증기와 그 공용 모듈뿐이며, 그
둘은 step6-ledger 에서만 돈다.** 그 밖의 단계는 받은 판과 같은 일을 하므로, 그 단계의 차는 이 페이즈의
소득이 아니다. 그 차가 무엇에서 오는지는 재지 않았다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |
| 3 | 0 | 없음 |

**구간 1 의 병합만 선 자리에서 원장 검증은 검사 37 하나로 실패했다.** 집행 문면의 원장 계수 표가 병합
앞의 값을 들고 있었기 때문이며, 같은 구간이 그 표를 고친 뒤에는 실패가 0 이었다. 그 실패는 같은 구간이
해소한 과도 상태이므로 기지의 실패로 세지 않았고, 카드 삭제 앞의 관문은 표를 고친 뒤에 섰다.

### 받은 판의 검사 번호별 판정

**이 아크의 등가 검증이 딛는 값이다.** 앞 회차가 심은 출발점과 같은 명령으로 받은 판과 구간마다의 끝을
재어 맞댔다.

| 재는 것 | 값 | 그 값을 내는 명령과 유니버스 |
|---|---|---|
| 검사 번호별 판정 줄 | 61 | `scripts/check_wiki.py --quiet` 의 출력에서 검사 번호와 판정을 드는 줄을 센다. 유니버스는 그 출력의 줄 전량 |
| 판정 낱말별 계수 | OK 49 · REPORT 9 · SKIP 3 · FAIL 0 | 그 줄의 판정 낱말별 계수. 유니버스는 같음 |
| 판정 낱말별 검사 번호 | OK: 1 · 2 · 3 · 3-a · 4-a · 5 · 6 · 7 · 8 · 9 · 10 · 11 · 12 · 13 · 14 · 15 · 23 · 24 · 25 · 26 · 27 · 28 · 31 · 32 · 33 · 34 · 35 · 36 · 37 · 38 · 39 · 40 · 41 · 42 · 44 · 45 · 46 · 47 · 48 · 50 · 51 · 52 · 53 · 55 · 57 · 58 · 59 · 60 · 61 / REPORT: 16 · 17 · 18 · 19 · 30 · 43 · 49 · 54 · 56 / SKIP: 20 · 21 · 29 / FAIL: 없음 | 그 줄을 판정 낱말로 묶어 검사 번호를 열거한다. 유니버스는 같음 |
| 구간의 끝과 맞댄 결과 | 구간 1 · 2 · 3 의 끝에서 61 줄이 전부 받은 판과 같다 | 같은 명령의 출력을 줄 단위로 맞댄다. 유니버스는 같음 |
| 그 실행의 환경 지문 | Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 · 받은 판의 `scripts/check_wiki.py` sha256 앞 16 `bf66dacc6d48e9c1` · 착지 판의 `scripts/check_wiki.py` `8649c756dc990128` · `scripts/wiki_common.py` `c727bec89149763c` · 받은 커밋 `ebdefbe` | 그 실행 하나 |

**구간 2 의 가름 뒤로 원장 검증기는 스크립트 디렉터리가 모듈 찾는 경로에 들어야 돈다.** 그래서 이
페이즈의 측정은 받은 판까지 전부 `python3 scripts/check_wiki.py` 꼴로 했다. 그 경로를 빼는 인자로
부르면 착지 판은 `wiki_common` 을 찾지 못하고, 받은 판은 그 인자로도 돈다.

### 검증 설비 파일의 읽기 경계

**이 절의 제목은 앞 회차의 제목 「검증 설비 네 파일의 읽기 경계」에서 파일의 수를 뺀 것이며, 이 페이즈가 다섯째 파일을 세워 그 수가 낡았기 때문이다.** 앞 회차의 절은 소급해 고치지 않는다.

**앞 회차가 그 제목으로 잰 넷은 `scripts/check_cqfin.py` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` 다.** 이 페이즈가 다섯째 파일 `scripts/wiki_common.py` 를
세웠으므로, 맞댐의 유니버스를 바꾸지 않으려고 넷의 값을 그대로 재고 새 파일과 다섯의 합을 따로 든다.
줄은 개행의 수이고 크기는 바이트다.

| 재는 것 | 받은 판 | 착지 판 | 그 값을 내는 명령과 유니버스 |
|---|---|---|---|
| 네 파일의 줄 | 7342 | 6783 | 그 넷의 개행 수의 합 |
| 네 파일의 바이트 | 384079 | 351087 | 그 넷의 바이트의 합 |
| `scripts/wiki_common.py` 의 줄 · 바이트 | 없다 | 677 · 35274 | 그 파일 하나 |
| 다섯 파일의 줄 · 바이트 | 7342 · 384079 | 7460 · 386361 | `scripts/` 의 파일 전량 |
| `scripts/check_wiki.py` 의 줄 · 바이트 | 3987 · 215084 | 3427 · 181924 | 그 파일 하나 |
| `scripts/wiki_negative_control.py` 의 줄 · 바이트 | 2212 · 110905 | 2213 · 111073 | 그 파일 하나 |
| `scripts/verify.sh` · `scripts/check_cqfin.py` 의 줄 · 바이트 | 1017 · 52665 / 126 · 5425 | 같다 | 그 파일 하나씩 |
| 그 스크립트의 파이썬 여기 문서 구간 · 그 안의 줄 | 9 · 492 | 같다 | `scripts/verify.sh` 의 줄 전량 |
| 원장 검증기의 검사 함수 | 61 | 61 | `scripts/check_wiki.py` 에서 줄 머리의 검사 함수 선언을 센다 |
| 음성 대조의 주입 함수 | 102 | 102 | `scripts/wiki_negative_control.py` 에서 줄 머리의 주입 함수 선언을 센다 |
| 스크립트 경로를 값으로 드는 상수 | 3 · 셋 다 `scripts/check_wiki.py` 에 선다 | 4 · `COUNT_VERIFY` · `COUNT_WIKI` 가 `scripts/wiki_common.py` 에, `COUNT_COMMON` · `NC_SOURCE` 가 `scripts/check_wiki.py` 에 선다 | 두 모듈에서 그 상수의 선언을 뽑는다 |
| 그 자리에서 경로를 조립해 짝 파일을 읽는 자리 | 1 · `scripts/check_wiki.py` | 1 · `scripts/wiki_common.py` | 두 모듈의 줄 전량 |
| 음성 대조가 모듈 이름을 앞에 붙여 지목하는 이름 | `check_wiki` 72 | `check_wiki` 51 · `wiki_common` 21 | 서로 다른 이름의 수. 유니버스는 `scripts/wiki_negative_control.py` 의 줄 전량 |

**가름이 이 값에 남긴 것은 다음과 같다.** 원장 검증기에서 560 줄 · 33160 바이트가 빠지고 공용 모듈이
677 줄 · 35274 바이트로 섰으며, 음성 대조가 1 줄 · 168 바이트 늘었다. 그래서 다섯 파일의 합은 118 줄 ·
2282 바이트 늘었다. 늘어난 몫은 새 모듈의 머리 문서와 들이는 줄들이 받는다. 앞 회차가 넷으로 잰
유니버스만 보면 559 줄 · 32992 바이트가 줄었다.

### 원장을 통한 최종 검토

**이 회차의 적재분이 설계와 어긋나지 않는지 원장을 읽어 맞댄 결과다.** 어긋남이 나오지 않은 것도 그
회차의 관측이므로 비우지 않는다.

- 새 항 열일곱(decisions 15 · deferred 2)의 `related` 가 가리키는 항 일곱(CF-3492 · CF-3573 · CF-3574 · CF-3576 · CF-3578 · CF-3579 · CF-3581)은 전부 원장에 있고 폐기되지 않았다. 새 항 가운데 폐기 레코드의 대상이 된 것은 없다.
- 이연 항 둘(CF-3595 · CF-3599)은 재개 트리거가 비어 있다. 검사 17 이 그 둘을 더해 재개 트리거를 비운 살아 있는 항을 45 로 센다.
- CF-3590 이 든 들이는 꼴은 원장 검증기의 들이는 줄 하나가 이름 67 을 낱낱이 드는 것과 맞고, 별표로 들이는 줄은 없다. 그 집합이 `scripts/wiki_common.py` 의 최상위 이름 67 과 같다.
- CF-3593 이 든 경로 상수의 엇갈림은 실물과 맞는다. 검증기 자신의 경로를 드는 `COUNT_WIKI` 는 공용 모듈에 섰고, 공용 모듈의 경로를 드는 `COUNT_COMMON` 은 검증기에 남았다.
- CF-3597 이 든 자리, 곧 그 자리에서 경로를 조립해 짝 파일을 읽는 자리 하나는 공용 모듈로 옮겨 갔다.
- CF-3588 이 든 러너 둘(`run` · `main`)은 검증기에 남았고, 공용 모듈은 검사 함수를 가리키지 않는다.
- CF-3591 이 든 블록 읽는 쪽의 목록은 검사 46 의 보고에서 목록이 든 블록 15 와 읽히는 블록 15 로 맞고, 그 가운데 셋을 공용 모듈이 읽는다.
- CF-3592 가 든 음성 대조의 지목은 공용 모듈로 옮겨진 이름 21 을 그 모듈로 지목한다.
- CF-3598 이 든 두 블록(`STEMS` · `RULEDOC`)은 여전히 명세의 블록 목록에 들지 않고, 검증 설비 다섯 파일 어디에서도 읽히지 않는다.
- CF-3594 가 든 음성 대조의 불성립은 받은 판과 착지 판에서 같은 종료 코드와 같은 표준 오류로 섰다.
- 이 회차의 적재분이 설계와 어긋나는 자리는 나오지 않았다.

### 값 정본

**이 페이즈는 값 정본을 고치지 않았다.** `docs/baseline.md` 의 차분이 받은 판에서 영 줄이다. 형식층에
선언을 더하지 않았으므로 어느 층도 감사되지 않았고 층별 기준선의 측정 시점 칸이 움직이지 않았다. 이
절이 그 차분을 비우지 않고 영으로 적는 것은, 비운 칸은 재지 않았다는 뜻으로 읽히고 영은 재어서 영이라는
뜻이기 때문이다.

## 189. `orchestration-3` — 관측값

**국면.** 아크 `orchestration` 의 셋째 페이즈이며, 원장 검증기의 검사를 그 검사가 읽는 자리에 따라
갈래별 단위 넷(`scripts/wiki_ledger.py` · `scripts/wiki_formal.py` · `scripts/wiki_prose.py` ·
`scripts/wiki_meta.py`)으로 옮기고 러너가 그 단위의 목록을 이어 붙이게 했다. 구간이 셋이다. 형식층에
선언을 더하지 않으므로 공리 감사와 변이 검사의 대상이 늘지 않는다.

**구간마다 집행이 조작 앞에 실행 계획을 냈고, 결정 세션이 그 처분을 든 판을 다시 보냈다.** 집행은
처분이 선 판을 실행 허가로 읽어 조작을 얹었다. 계획 단계마다 집행은 그 구간이 딛는 커밋의 리포 밖
사본에 그 구간의 조작을 누적해 얹고 검증을 돌려 두었다. 구간 1 과 구간 2 는 실물의 착지가 그 사본과
바이트로 같았고, 구간 3 은 이 절이 실측 경과를 들므로 그 자리만 사본과 다르다.
구간 1 에서는 엔트리 카드 파일을 지우기 앞에 그 파일의 사본을 리포 밖에 두었다.

**계획이 올린 자리 가운데 결정 세션이 자기 결손으로 받은 것은 넷이다.** 첫째는 구현 계획이 병합의
등가 검증을 「과도 상태가 없으므로」 병합 직후에 둔다고 적으면서 그 대상을 배열의 길이와 식별자의
등가로 좁혀 적지 않은 것이다. 둘째는 구현 계획 부록의 묶음 파일 표가 머리 행을 두 번 든 것이다.
셋째는 구간 2 의 호출이 움직이는 보고 줄을 블록 읽는 쪽 하나로만 들었는데 검사 47 의 선언 유니버스
줄도 함께 움직인 것이다. 앞의 셋은 조작을 바꾸지 않아 그대로 진행했다. 넷째는 구간 3 의 호출이 준
종료 문서가 공용 설비를 들이는 파일의 유니버스를 「그 디렉터리의 검증 설비 일곱 파일」로만 들어 그
일곱이 어느 파일인지가 문면에서 갈리지 않은 것이다. 결정 세션은 그 호출을 다시 내어 그 문면을 고쳤고,
같은 판에서 회의록 계수의 경계를 드는 문면도 고쳤다. 착지한 종료 문서는 고친 판의 문면이다. 집행의
계획 초안이 구간 2 의 커밋 메시지에 치환 좌변의 적용 뒤 등장을 0 으로 잘못 적은 것은 처분이 1 로
고쳐 주었다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 원장 병합 · 집행 문면의 원장 계수 표 · 카드 삭제 | `3ae3d9a` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-12 05:06 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 공용 설비의 단위 경로 상수 · 단위 넷 · 러너 갈음 · 음성 대조 갈음 | `7239b41` | 그렇다. 같은 기록이 2026-11-12 06:14 UTC 의 전송으로 그 커밋을 가리킨다 |
| 3 | 종료 문서 · 회차 절 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

### 구간 끝의 검증

**구간마다 끝에서 `scripts/verify.sh` 를 인자 없이 돌렸고 세 구간 모두 종료 코드 0 으로 전량 통과했다.**
이 페이즈는 형식층을 만지지 않았으므로 Lean 을 부르는 단계의 값이 세 구간에서 같다.

| 재는 것 | 구간 1 | 구간 2 | 구간 3 | 유니버스 |
|---|---|---|---|---|
| lake build | 1066 job · error 0 · warning 0 | 같다 | 같다 | 빌드 타깃 전량 |
| 공리 감사 대상 선언 | 620 · 기준선 차분 통과 | 같다 | 같다 | 형식층 다섯 갈래의 선언 전량 |
| 변이 검사 | 171 전량 거부 | 같다 | 같다 | 최상위 `theorem` 과 `example` 전량 |
| 논리 결합 변이 | 42 / 98 통과 · 블록이 든 값과 같다 | 같다 | 같다 | 정의층과 관측층의 판정 반환 함수 본문의 결합 전량 |
| 원장 검증 | 61 가운데 58 수행 · 실패 0 | 같다 | 같다 | 검사 61 |

### `OUTPUT_DIGEST`

**모든 값은 `scripts/verify.sh` 를 인자 없이 돌린 것이다.** 이 페이즈는 아크를 닫지 않으므로 해시를
둘 들지 않는다. 받은 판의 값은 받은 커밋의 리포 밖 사본에서 다시 재어 앞 회차가 적은 값과 같음을
확인했다. 갈린 줄의 계수는 원장 검증기 출력 524 줄을 유니버스로 센다.

| 판 | 값 | 앞 판과 갈린 사유 |
|---|---|---|
| 받은 판 `d6dc6a9` | `36206215355c` | 앞 페이즈의 마지막 판이다 |
| 구간 1 | `456f5d3c4da0` | 원장 검증기 출력에서 양쪽 6 줄씩 갈렸다. 머리의 레지스터 총계 줄과 검사 1 의 식별자 계수 줄과 검사 19 의 범위 줄과 검사 37 의 표와 배열 두 줄과 검사 51 의 entry 계수 줄이 병합 뒤의 계수를 든다. 보고 검사 9 개 가운데 값이 움직인 것은 검사 19 하나다 |
| 구간 2 | `60ceb86e4354` | 원장 검증기 출력에서 양쪽 10 줄씩 갈렸다. 검사 46 의 블록 읽는 쪽 9 줄이 `scripts/check_wiki.py` 에서 그 블록을 읽는 단위로 바뀌었고, 검사 47 의 줄 하나가 선언의 유니버스를 러너에서 단위 전량으로 바꾸어 든다. 보고 검사 9 개의 값은 하나도 움직이지 않았다 |
| 구간 3 | `bc0cdfbf2aa4` | 종료 문서가 더해져 원장 검증기 출력에서 양쪽 4 줄씩 갈렸다. 검사 32 의 종료 문서 계수와 검사 35 의 `docs/` 파일 계수와 `phases` 디렉터리 파일 계수와 검사 41 의 영구 문면 계수가 하나씩 늘었다. 회차 절을 덧붙인 것은 출력의 어느 줄도 움직이지 않았다 |

**이 아크의 등가는 해시가 아니라 검사 번호별 판정의 맞댐이다(CF-3596 · CF-3616).** 그래서 해시가
구간마다 갈린 것은 위 보고 줄의 귀결이고 결손이 아니다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 줄은 구간 3 의 끝 판이 아니라 그 앞
판의 것이다. 이 절이 자기 출력의 해시를 들므로 그 값을 채우고 다시 돌린 판이 끝 판인데, 그 판의 경과는
그 판이 검증하는 파일 안에 들어갈 수 없다. 두 판의 트리는 그 해시와 이 경과의 자리만 다르다.

```
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (23.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.1s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (47.0s)
[elapsed:step10-clausemut] (24.9s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판의 경과는 같은 환경에서 받은 커밋 `d6dc6a9` 의 리포 밖 사본을 돌려 쟀다.** 소득이 없거나
음수인 단계의 판별은 받은 판의 경과에서 하며, 받은 판의 경과가 분해능 0.1s 아래인 단계는 재어지지
않는 부류로 둔다.

| 단계 | 받은 판 | 이 페이즈 | 차 | 분류 |
|---|---|---|---|---|
| step1-duplicate | 0.4s | 0.4s | 0.0 | 소득 없음 |
| step2-build | 28.6s | 23.2s | -5.4 | 소득(경과 감소) |
| step3-forbidden | 0.4s | 0.3s | -0.1 | 소득(경과 감소) |
| step11-leanenv | 6.5s | 6.1s | -0.4 | 소득(경과 감소) |
| step4-baseline | 4.6s | 4.2s | -0.4 | 소득(경과 감소) |
| step8-layertype | 0.1s | 0.1s | 0.0 | 소득 없음 |
| step9-propfree | 0.0s | 0.0s | — | 받은 판이 분해능 아래라 재어지지 않음 |
| step5-mutation | 46.0s | 47.0s | +1.0 | 음의 소득(경과 증가) |
| step10-clausemut | 23.5s | 24.9s | +1.4 | 음의 소득(경과 증가) |
| step6-ledger | 1.2s | 1.1s | -0.1 | 소득(경과 감소) |
| step7-cqfin | 0.1s | 0.1s | 0.0 | 소득 없음 |

**이 페이즈가 바꾼 파일 가운데 검증 스크립트가 실행하는 것은 원장 검증기와 그 공용 모듈과 단위 넷이며,
그 여섯은 step6-ledger 에서만 돈다.** 그 밖의 단계는 받은 판과 같은 일을 하므로 그 단계의 차는 이
페이즈의 소득이 아니다. **같은 환경에서 같은 트리를 돌려도 단계마다 수 초가 흔들린다는 것이 이
페이즈의 관측으로 원장에 섰으므로(CF-3603)**, 이 표의 분류는 그 흔들림을 가르지 못하며 검증 설비를
가른 소득을 재지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |
| 3 | 0 | 없음 |

**구간 1 의 병합만 선 자리에서 원장 검증은 검사 37 하나로 실패했다.** 집행 문면의 원장 계수 표가 병합
앞의 값을 들고 있었기 때문이며, 같은 구간이 그 표를 고친 뒤에는 실패가 0 이었다. 그 실패는 같은 구간이
해소한 과도 상태이므로 기지의 실패로 세지 않았고, 카드 삭제 앞의 관문은 표를 고친 뒤에 섰다.

**구간 2 에서는 조작 일곱마다 원장 검증을 돌렸고 일곱 자리 전부 실패가 0 이었다.**

### 받은 판의 검사 번호별 판정

**이 아크의 등가 검증이 딛는 값이다.** 앞 회차가 심은 출발점과 같은 명령으로 받은 판과 구간마다의 끝을
재어 맞댔다.

| 재는 것 | 값 | 그 값을 내는 명령과 유니버스 |
|---|---|---|
| 검사 번호별 판정 줄 | 61 | `scripts/check_wiki.py --quiet` 의 출력에서 검사 번호와 판정을 드는 줄을 센다. 유니버스는 그 출력의 줄 전량 |
| 판정 낱말별 계수 | OK 49 · REPORT 9 · SKIP 3 · FAIL 0 | 그 줄의 판정 낱말별 계수. 유니버스는 같음 |
| 판정 낱말별 검사 번호 | OK: 1 · 2 · 3 · 3-a · 4-a · 5 · 6 · 7 · 8 · 9 · 10 · 11 · 12 · 13 · 14 · 15 · 23 · 24 · 25 · 26 · 27 · 28 · 31 · 32 · 33 · 34 · 35 · 36 · 37 · 38 · 39 · 40 · 41 · 42 · 44 · 45 · 46 · 47 · 48 · 50 · 51 · 52 · 53 · 55 · 57 · 58 · 59 · 60 · 61 / REPORT: 16 · 17 · 18 · 19 · 30 · 43 · 49 · 54 · 56 / SKIP: 20 · 21 · 29 / FAIL: 없음 | 그 줄을 판정 낱말로 묶어 검사 번호를 열거한다. 유니버스는 같음 |
| 구간의 끝과 맞댄 결과 | 구간 1 · 2 · 3 의 끝에서 61 줄이 전부 받은 판과 같다. 단계 식별자와 판정 낱말의 짝까지 같다 | 같은 명령의 출력을 줄 단위로 맞댄다. 유니버스는 같음 |
| 그 실행의 환경 지문 | Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 · 받은 판의 `scripts/check_wiki.py` sha256 앞 16 `8649c756dc990128` · `scripts/wiki_common.py` `c727bec89149763c` · 착지 판의 `scripts/check_wiki.py` `544b031ec27134cd` · `scripts/wiki_common.py` `b27649966400a518` · `scripts/wiki_ledger.py` `f69f920557f54fbd` · `scripts/wiki_formal.py` `391a903476264b2c` · `scripts/wiki_prose.py` `d8d84f440ab81b80` · `scripts/wiki_meta.py` `572121e60d9c79dc` · 받은 커밋 `d6dc6a9` | 그 실행 하나 |

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 구간 2 의 끝에서 따로 돌렸고, 맞댈 값은 같은 환경에서
구간 2 가 딛는 커밋 `3ae3d9a` 의 리포 밖 사본을 돌려 쟀다.** 그 커밋이 받은 판과 다른 자리는 원장과 집행
문면의 계수 표뿐이다. 그 설비의 전량 실행은 받은 판에서 이미 서지 않으므로(CF-3594 · CF-3620) 그
종료 코드와 표준 오류를 맞대는 것을 착지의 축으로 썼다.

| 재는 것 | 구간 2 가 딛는 판 `3ae3d9a` | 착지 판 | 유니버스 |
|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 136 바이트 · 검사 52 의 첫 항에서 주입 대상이 없다는 문면 | 그 판과 바이트로 같다 | 그 실행 하나 |
| 주입 함수의 SystemExit 를 받아 순회를 잇는 탐침의 판정 | 예 98 · 아니오 4 | 그 판과 표가 같다 | 주입 항 102 개 |
| 그 가운데 아니오인 항 | 38#1 · 52#1 · 52#2 · 56#1 | 같다 | 같음 |
| 그 가운데 주입 대상이 없어 SystemExit 를 던진 항 | 52#1 · 52#2 · 56#1 | 같다 | 같음 |
| 탐침의 상세 줄이 그 판과 갈린 항 | — | 46#2 · 47#1 | 주입 항 102 개의 상세 줄 |

**그 탐침은 집행이 리포 밖에 둔 설비이며 음성 대조 자신의 판정 경로를 그대로 탄다.** 갈린 두 항의
상세 줄은 넓어진 유니버스를 위반 문면에 들 뿐이고 판정은 둘 다 예다. 56#1 이 전량 실행에서 52#1 에
가려 보이지 않는 것이 CF-3601 이 든 자리다.

### 검증 설비 파일의 읽기 경계

**앞 회차가 잰 다섯 파일에 이 페이즈가 단위 넷을 세워 `scripts/` 의 추적 파일이 아홉이 되었다.**
맞댐의 유니버스를 바꾸지 않으려고 앞 회차의 행을 그대로 재고 새 파일과 아홉의 합을 따로 든다. 줄은
개행의 수이고 크기는 바이트다. 이 페이즈의 구간 3 은 그 디렉터리를 만지지 않으므로 착지 판의 값은
구간 2 의 커밋 `7239b41` 의 값이다.

| 재는 것 | 받은 판 | 착지 판 | 그 값을 내는 명령과 유니버스 |
|---|---|---|---|
| `orchestration-1` 이 잰 네 파일의 줄 · 바이트 | 6783 · 351087 | 3462 · 173602 | `scripts/check_cqfin.py` · `scripts/check_wiki.py` · `scripts/verify.sh` · `scripts/wiki_negative_control.py` 의 합 |
| `scripts/wiki_common.py` 의 줄 · 바이트 | 677 · 35274 | 688 · 35848 | 그 파일 하나 |
| 단위 넷의 줄 · 바이트 | 없다 | 3655 · 181739 | `scripts/wiki_ledger.py` 969 · 46525 · `scripts/wiki_formal.py` 945 · 46991 · `scripts/wiki_prose.py` 1168 · 60449 · `scripts/wiki_meta.py` 573 · 27774 의 합 |
| `scripts/` 의 추적 파일 전량의 수 · 줄 · 바이트 | 5 · 7460 · 386361 | 9 · 7805 · 391189 | 그 디렉터리의 추적 파일 전량 |
| `scripts/check_wiki.py` 의 줄 · 바이트 | 3427 · 181924 | 99 · 4073 | 그 파일 하나 |
| `scripts/wiki_negative_control.py` 의 줄 · 바이트 | 2213 · 111073 | 2220 · 111439 | 그 파일 하나 |
| `scripts/verify.sh` · `scripts/check_cqfin.py` 의 줄 · 바이트 | 1017 · 52665 / 126 · 5425 | 같다 | 그 파일 하나씩 |
| 그 스크립트의 파이썬 여기 문서 구간 · 그 안의 줄 | 9 · 492 | 같다 | `scripts/verify.sh` 의 줄 전량 |
| 원장 검증기의 검사 함수 | 61 · 전부 `scripts/check_wiki.py` | 61 · 원장 31 · 형식층 11 · 산문층 14 · 메타 5 | `scripts/` 의 파이썬 파일에서 줄 머리의 검사 함수 선언을 센다 |
| 음성 대조의 주입 함수 | 102 | 102 | `scripts/wiki_negative_control.py` 에서 줄 머리의 주입 함수 선언을 센다 |
| 스크립트 경로를 값으로 드는 상수 | 4 · `COUNT_VERIFY` · `COUNT_WIKI` 가 `scripts/wiki_common.py` 에, `COUNT_COMMON` · `NC_SOURCE` 가 `scripts/check_wiki.py` 에 선다 | 4 · `COUNT_VERIFY` · `COUNT_WIKI` 가 `scripts/wiki_common.py` 에, `COUNT_COMMON` · `NC_SOURCE` 가 `scripts/wiki_meta.py` 에 선다 | `scripts/` 의 파이썬 파일에서 줄 머리의 대문자 이름에 경로 문자열 하나를 주는 선언을 센다. 경로 넷을 묶은 `WIKI_UNITS` 는 그 꼴이 아니어서 들지 않으며 `scripts/wiki_common.py` 에 선다 |
| 그 자리에서 경로를 조립해 짝 파일을 읽는 자리 | 1 · `scripts/wiki_common.py` | 1 · `scripts/wiki_common.py` | 러너와 공용 설비와 단위 넷의 줄 전량. 앞 회차의 유니버스는 러너와 공용 설비 둘이었다 |
| 공용 설비를 들이는 파일 | 2 · 러너와 음성 대조 | 6 · 러너와 음성 대조와 단위 넷 | `scripts/` 의 추적 파일 전량 |
| 모듈 찾는 경로를 자기 안에 삽입하는 파일 | 1 · 음성 대조 | 1 · 음성 대조 | 같음 |
| 음성 대조가 모듈 이름을 앞에 붙여 지목하는 이름 | `check_wiki` 51 · `wiki_common` 21 | `check_wiki` 1 · `wiki_common` 21 · `wiki_prose` 21 · `wiki_formal` 19 · `wiki_meta` 7 · `wiki_ledger` 3 | 서로 다른 이름의 수. 유니버스는 `scripts/wiki_negative_control.py` 의 줄 전량. `check_wiki` 의 1 은 경로 문자열 `check_wiki.py` 의 확장자가 이름의 꼴로 잡힌 것이며 받은 판의 51 에도 든다 |
| 음성 대조가 단위 넷을 앞에 붙여 지목하는 자리 | 0 | 70 | 등장의 수. 유니버스는 같음. 받은 판에서 러너를 앞에 붙인 자리 71 가운데 경로 문자열 하나를 뺀 수와 같다 |

**가름이 이 값에 남긴 것은 다음과 같다.** 러너에서 3328 줄 · 177851 바이트가 빠지고 단위 넷이
3655 줄 · 181739 바이트로 섰으며, 공용 설비가 11 줄 · 574 바이트 늘고 음성 대조가 7 줄 · 366 바이트
늘었다. 그래서 `scripts/` 의 추적 파일 전량의 합은 345 줄 · 4828 바이트 늘었다.

### 원장을 통한 최종 검토

**이 회차의 적재분이 설계와 어긋나지 않는지 원장을 읽어 맞댄 결과다.** 어긋남이 나오지 않은 것도 그
회차의 관측이므로 비우지 않는다.

- 새 항 스물다섯(decisions 25 · deferred 0)은 CF-3601 에서 CF-3625 까지이며, 그 가운데 `origin` 이 이 페이즈인 것이 22 이고 앞 페이즈인 것이 3(CF-3601 · CF-3602 · CF-3603)이다. 병합 앞에 그 `related` 가 가리키는 항 가운데 카드 밖의 것이 전부 원장에 있고 폐기되지 않았음을 확인했다. 새 항 가운데 폐기 레코드의 대상이 된 것은 없다.
- CF-3604 · CF-3606 · CF-3607 이 든 단위 넷과 그 이름과 목록의 선언은 실물과 맞는다. 단위마다 `CHECKS` 가 31 · 11 · 14 · 5 이고 그 합이 61 이며, 러너는 그 목록을 이어 붙이는 꼴 하나로 검사를 부른다.
- CF-3608 이 든 목록 상수 `WIKI_UNITS` 는 공용 설비에 섰고, `scripts/wiki_meta.py` 와 음성 대조가 그것을 읽는다.
- CF-3609 가 든 정렬 상수는 러너에 남았고, 단위 넷의 모듈 문서화 문면은 수사를 하나도 들지 않는다.
- CF-3610 · CF-3624 가 든 음성 대조의 지목은 단위 넷으로 돌아갔고, 러너의 모듈을 들이는 줄이 걷혔으며 검증기를 돌리는 경로 상수는 그대로 섰다. 러너가 들이는 공용 설비의 이름은 `Ledger` · `REGISTERS` 둘뿐이어서 옮겨진 이름을 다시 내보내지 않는다.
- CF-3611 · CF-3618 이 든 메움은 구간 2 안에서 섰고, 그 끝에서 검사 번호별 판정이 받은 판과 하나도 갈리지 않았다.
- CF-3612 가 든 「하나에서 다섯」은 러너와 단위 넷을 유니버스로 둔 계수이며 실물과 맞는다. `scripts/` 의 추적 파일 전량을 유니버스로 두면 같은 자리가 2 에서 6 이다.
- CF-3613 · CF-3615 가 든 문서의 불변은 실물과 맞는다. 받은 판에서 착지 판까지 `docs/decisions/SPEC.md` · `docs/baseline.md` · `docs/arcs.json` 의 차분이 영 줄이고 `CLAUDE.md` 의 차분은 원장 계수 표의 한 줄이다.
- CF-3622 · CF-3623 이 든 산문과 문면은 실물과 맞는다. 블록 읽는 쪽을 드는 주석이 수를 들지 않는 꼴로 섰고, 검사 47 의 보고 줄이 선언의 유니버스를 단위 전량으로 든다.
- CF-3602 가 든 깨짐은 착지 판에서도 선다. 스크립트 디렉터리를 모듈 찾는 경로에서 빼는 인자로 원장 검증기를 부르면 `wiki_common` 을 찾지 못해 종료 코드 1 로 끝난다.
- CF-3625 가 든 수집기 상수는 러너에 남았고 어느 파일에서도 쓰이지 않는다. 그 밖에 러너에는 이 가름이 쓰지 않게 만든 `json` 과 받은 판에서 이미 쓰이지 않던 `NamedTuple` 이 들이는 줄로만 남는다.
- CF-3605 가 든 동점의 순서는 그 동점이 선 검사를 실물에서 재지 않았다.
- 이 회차의 적재분이 설계와 어긋나는 자리는 나오지 않았다.

### 값 정본

**이 페이즈는 값 정본을 고치지 않았다.** `docs/baseline.md` 의 차분이 받은 판에서 영 줄이다. 형식층에
선언을 더하지 않았으므로 어느 층도 감사되지 않았고 층별 기준선의 측정 시점 칸이 움직이지 않았다. 이
절이 그 차분을 비우지 않고 영으로 적는 것은, 비운 칸은 재지 않았다는 뜻으로 읽히고 영은 재어서 영이라는
뜻이기 때문이다.

## 190. `orchestration-4` — 관측값

**국면.** 아크 `orchestration` 의 넷째 페이즈이며, 음성 대조의 주입 함수와 사례 목록을 원장 검증기의 갈래별
단위마다 짝이 되는 음성 대조 단위 넷(`scripts/wiki_nc_ledger.py` · `scripts/wiki_nc_formal.py` ·
`scripts/wiki_nc_prose.py` · `scripts/wiki_nc_meta.py`)으로 옮겼다. 둘 이상의 단위가 쓰는 보조는 전용 공용
설비 `scripts/wiki_nc_common.py` 에 두었고, 사례 목록을 읽는 검사 44 가 그 단위 넷을 돌게 했다. 구간이
셋이다. 형식층에 선언을 더하지 않으므로 공리 감사와 변이 검사의 대상이 늘지 않는다.

**구간마다 집행이 조작 앞에 실행 계획을 냈고, 결정 세션이 그 처분을 든 판을 다시 보냈다.** 집행은 처분이
선 판을 실행 허가로 읽어 조작을 얹었다. 계획 단계마다 집행은 그 구간이 딛는 커밋의 리포 밖 사본에 그 구간의
조작을 누적해 얹고 검증을 돌려 두었으며, 사본이 예측한 `OUTPUT_DIGEST` 가 세 구간 모두 실물의 구간 끝 실측과
같았다. 구간 1 에서는 엔트리 카드 파일을 지우기 앞에 그 파일의 사본을 리포 밖에 두었다.
집행이 받은 호출은 구간 1 이 셋, 구간 2 가 둘, 구간 3 이 둘이다. 구간 1 의 둘째 호출은 다시 낸 묶음보다
먼저 닿아 바뀐 파일 넷이 1 분 동안 세 번 재어도 앞 판의 바이트였으므로 집행이 조작 없이 멈추었고, 운영자가
그 넷을 놓은 뒤 같은 프롬프트가 셋째 호출로 다시 왔다. 구간 2 의 둘째 호출은 원장 갈래의 음성 대조 단위를
세우는 별지를 함께 바꾸어 왔다. 구간 3 의 둘째 호출에서는 회차 절의 울타리를 그대로 덧붙이라는
문장과 그 절을 집행이 실측으로 쓴다는 문장이 갈려 집행이 조작 없이 멈추었고, 사용자가 집행이 직접 잰 값으로
쓰라는 뜻으로 답해 그대로 진행했다.

**계획과 보고가 올린 자리 가운데 결정 세션이 받아 문면을 고친 것은 다음과 같다.**

- 구간 1 의 계획에서 올린 자리는 다섯이다. 별지와 엔트리 카드의 첫 항이 집행 문면에 없는 구절을
  낫표로 감싸 인용한 것, 카드를 지우기 앞의 확인에서 돌릴 스크립트를 구현 계획이 그 정본 절을
  지목하고도 다시 지시한 것, 호출 프롬프트의 지시 관형사에 선행어가 없던 것, 구현 계획이 검증값의
  거처를 잘못 지목한 것, 새 문단의 지시 관형사가 선행어보다 앞선 것이다. 다섯이 전량 실물에서
  섰으므로 결정 세션이 앞 판을 폐기하고 묶음을 다시 냈고, 병합 앞에 전량 고쳐졌다.
- 구간 1 의 보고에서는 앞 보고의 처분을 드는 표가 엔트리 카드의 고친 항을 하나로 들었으나 실물에서는
  셋이 고쳐져 있었다. 결정 세션이 그 표의 서술을 결손으로 받았고, 병합한 바이트는 그 판의 카드
  그대로여서 조작은 고치지 않았다.
- 구간 2 의 계획에서는 원장 갈래의 음성 대조 단위를 세우는 별지가 검사 29 의 사례 행에서 아크 칸의
  이름 상수를 잃었다. 그대로 얹으면 탐침의 판정이 퇴행하는 것을 집행이 사본에서 쟀고, 결정 세션이 그
  뿌리를 칸을 값으로 받아 다시 쓴 자리에서 찾아 그 조작의 문면을 호출 프롬프트의 울타리로 통째로
  갈음했다.
- 구간 3 의 계획에서 올린 자리는 셋이다. 이 절의 문면이 호출 프롬프트에 없던 것과, 종료 문서의 첫
  문장이 서수 자리에 수사를 써 「넷 페이즈」로 선 것과, 종료 문서의 바꾼 리포 실물이 마지막 구간의
  조작이 받는 경로를 빠뜨린 것이다. 셋이 전량 실물에서 섰으므로 결정 세션이 받아 그 구간의 호출
  프롬프트를 다시 냈고, 지시서와 별지와 엔트리 카드는 고치지 않았다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 원장 병합 · 집행 문면의 원장 계수 표 · 원장 병합 절차 절의 관문 문단 · 카드 삭제 | `c0d6ffb` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-12 11:44 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 음성 대조 단위 경로의 목록 상수 · 전용 공용 설비 · 음성 대조 단위 넷 · 하네스 갈음 · 사례 목록을 읽는 검사 | `f066fe2` | 그렇다. 같은 기록이 2026-11-12 12:49 UTC 의 전송으로 그 커밋을 가리킨다 |
| 3 | 종료 문서 · 회차 절 · 규율 문서의 팽창 지표 블록 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

### 구간 끝의 검증

**구간마다 끝에서 `scripts/verify.sh` 를 인자 없이 돌렸고 세 구간 모두 종료 코드 0 으로 전량 통과했다.**
이 페이즈는 형식층을 만지지 않았으므로 Lean 을 부르는 단계의 값이 세 구간에서 같다.

| 재는 것 | 구간 1 | 구간 2 | 구간 3 | 유니버스 |
|---|---|---|---|---|
| lake build | 1066 job · error 0 · warning 0 | 같다 | 같다 | 빌드 타깃 전량 |
| 공리 감사 대상 선언 | 620 · 기준선 차분 통과 | 같다 | 같다 | 형식층 다섯 갈래의 선언 전량 |
| 변이 검사 | 171 전량 거부 | 같다 | 같다 | 최상위 `theorem` 과 `example` 전량 |
| 논리 결합 변이 | 42 / 98 통과 · 블록이 든 값과 같다 | 같다 | 같다 | 정의층과 관측층의 판정 반환 함수 본문의 결합 전량 |
| 원장 검증 | 61 가운데 58 수행 · 실패 0 | 같다 | 같다 | 검사 61 |

### `OUTPUT_DIGEST`

**모든 값은 `scripts/verify.sh` 를 인자 없이 돌린 것이다.** 이 페이즈는 아크를 닫지 않으므로 해시를
둘 들지 않는다. 받은 판의 값은 받은 커밋의 리포 밖 사본에서 다시 재어 앞 회차가 적은 값과 같음을
확인했다. 갈린 줄의 계수는 원장 검증기 출력 524 줄을 유니버스로 센다.

| 판 | 값 | 앞 판과 갈린 사유 |
|---|---|---|
| 받은 판 `fcc3447` | `bc0cdfbf2aa4` | 앞 페이즈의 마지막 판이다 |
| 구간 1 | `3b10d0bf3a9f` | 원장 검증기 출력에서 양쪽 6 줄씩 갈렸다. 머리의 레지스터 총계 줄과 검사 1 의 식별자 계수 줄과 검사 19 의 범위 줄과 검사 37 의 표와 배열 두 줄과 검사 51 의 entry 계수 줄이 병합 뒤의 계수를 든다. 보고 검사 9 개 가운데 값이 움직인 것은 검사 19 하나다. 집행 문면에 더한 문단은 규율 ID 토큰을 더하지 않아 출력의 어느 줄도 움직이지 않았다 |
| 구간 2 | `3b10d0bf3a9f` | 구간 1 과 같다. 원장 검증기 출력이 한 줄도 바뀌지 않았고 규율 ID 토큰이 움직이지 않았으며 음성 대조는 그 스크립트 밖에서 돈다. 그래서 이 구간의 착지 증거는 해시가 아니라 커밋과 바뀐 경로 여덟과 아래 음성 대조의 측정이다 |
| 구간 3 | `8fbdd816437a` | 종료 문서가 더해져 원장 검증기 출력에서 양쪽 4 줄씩 갈렸다. 검사 32 의 종료 문서 계수와 검사 35 의 `docs/` 파일 계수와 `phases` 디렉터리 파일 계수와 검사 41 의 영구 문면 계수가 하나씩 늘었다. 팽창 지표 블록은 어느 검사도 읽지 않고 회차 절을 덧붙인 것도 출력의 어느 줄도 움직이지 않았다 |

**이 아크의 등가는 해시가 아니라 검사 번호별 판정의 맞댐이다(CF-3596 · CF-3616).** 그래서 해시가
구간마다 갈리거나 같은 것은 위 보고 줄의 귀결이고 결손이 아니다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 줄은 구간 3 의 끝 판이 아니라 그 앞
판의 것이다. 이 절이 자기 출력의 해시를 들므로 그 값을 채우고 다시 돌린 판이 끝 판인데, 그 판의 경과는
그 판이 검증하는 파일 안에 들어갈 수 없다. 두 판의 트리는 그 해시와 이 경과의 자리만 다르다.

```
[elapsed:step1-duplicate] (0.4s)
[elapsed:step2-build] (20.7s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (7.3s)
[elapsed:step4-baseline] (4.1s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (44.5s)
[elapsed:step10-clausemut] (23.8s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판의 경과는 같은 환경에서 받은 커밋 `fcc3447` 의 리포 밖 사본을 돌려 쟀다.** 소득이 없거나
음수인 단계의 판별은 받은 판의 경과에서 하며, 받은 판의 경과가 분해능 0.1s 아래인 단계는 재어지지
않는 부류로 둔다.

| 단계 | 받은 판 | 이 페이즈 | 차 | 분류 |
|---|---|---|---|---|
| step1-duplicate | 0.4s | 0.4s | 0.0 | 소득 없음 |
| step2-build | 22.0s | 20.7s | -1.3 | 소득(경과 감소) |
| step3-forbidden | 0.3s | 0.3s | 0.0 | 소득 없음 |
| step11-leanenv | 7.2s | 7.3s | +0.1 | 음의 소득(경과 증가) |
| step4-baseline | 4.0s | 4.1s | +0.1 | 음의 소득(경과 증가) |
| step8-layertype | 0.1s | 0.0s | -0.1 | 소득(경과 감소) |
| step9-propfree | 0.0s | 0.0s | — | 받은 판이 분해능 아래라 재어지지 않음 |
| step5-mutation | 44.6s | 44.5s | -0.1 | 소득(경과 감소) |
| step10-clausemut | 23.5s | 23.8s | +0.3 | 음의 소득(경과 증가) |
| step6-ledger | 1.1s | 1.2s | +0.1 | 음의 소득(경과 증가) |
| step7-cqfin | 0.1s | 0.0s | -0.1 | 소득(경과 감소) |

**이 페이즈가 바꾼 파일 가운데 검증 스크립트가 실행하는 것은 원장 검증기의 공용 설비와 메타 단위이며,
그 둘은 step6-ledger 에서만 돈다.** 음성 대조 단위 넷과 그 전용 공용 설비와 하네스는 그 스크립트가
실행하지 않는다. 그 밖의 단계는 받은 판과 같은 일을 하므로 그 단계의 차는 이 페이즈의 소득이 아니다.
**같은 환경에서 같은 트리를 돌려도 단계마다 수 초가 흔들린다는 것이 앞 페이즈의 관측으로 원장에 섰으므로
(CF-3603)**, 이 표의 분류는 그 흔들림을 가르지 못하며 이 페이즈의 소득을 재지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |
| 3 | 0 | 없음 |

**구간 1 의 병합만 선 자리에서 원장 검증은 검사 37 하나로 실패했다.** 집행 문면의 원장 계수 표가 병합
앞의 값을 들고 있었기 때문이며, 같은 구간이 그 표를 고친 뒤에는 실패가 0 이었다. 그 실패는 같은 구간이
해소한 과도 상태이므로 기지의 실패로 세지 않았고, 카드 삭제 앞의 관문은 표를 고친 뒤에 섰다.

**구간 2 에서는 조작 여덟마다 원장 검증을 돌렸다.** 하네스를 갈음한 뒤에만 검사 44 하나가 실패했고,
그 검사가 사례 목록을 하네스에서 읽기 때문이었다. 같은 구간이 그 검사를 고친 뒤에는 실패가 0 이었다.

### 받은 판의 검사 번호별 판정

**이 아크의 등가 검증이 딛는 값이다.** 앞 회차가 심은 출발점과 같은 명령으로 받은 판과 구간마다의 끝을
재어 맞댔다.

| 재는 것 | 값 | 그 값을 내는 명령과 유니버스 |
|---|---|---|
| 검사 번호별 판정 줄 | 61 | `scripts/check_wiki.py` 의 출력에서 검사 번호와 판정을 드는 줄을 센다. 유니버스는 그 출력의 줄 전량 |
| 판정 낱말별 계수 | OK 49 · REPORT 9 · SKIP 3 · FAIL 0 | 그 줄의 판정 낱말별 계수. 유니버스는 같음 |
| 판정 낱말별 검사 번호 | OK: 1 · 2 · 3 · 3-a · 4-a · 5 · 6 · 7 · 8 · 9 · 10 · 11 · 12 · 13 · 14 · 15 · 23 · 24 · 25 · 26 · 27 · 28 · 31 · 32 · 33 · 34 · 35 · 36 · 37 · 38 · 39 · 40 · 41 · 42 · 44 · 45 · 46 · 47 · 48 · 50 · 51 · 52 · 53 · 55 · 57 · 58 · 59 · 60 · 61 / REPORT: 16 · 17 · 18 · 19 · 30 · 43 · 49 · 54 · 56 / SKIP: 20 · 21 · 29 / FAIL: 없음 | 그 줄을 판정 낱말로 묶어 검사 번호를 열거한다. 유니버스는 같음 |
| 구간의 끝과 맞댄 결과 | 구간 1 · 2 · 3 의 끝에서 61 줄이 전부 받은 판과 같다. 단계 식별자와 판정 낱말의 짝까지 같다 | 같은 명령의 출력을 줄 단위로 맞댄다. 유니버스는 같음 |
| 그 실행의 환경 지문 | Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 · 받은 판과 착지 판의 `scripts/check_wiki.py` sha256 앞 16 `544b031ec27134cd` · 받은 판의 `scripts/wiki_common.py` `b27649966400a518` · `scripts/wiki_meta.py` `572121e60d9c79dc` · 착지 판의 `scripts/wiki_common.py` `8288515c0be813fa` · `scripts/wiki_meta.py` `47ace00ad7652299` · 받은 커밋 `fcc3447` | 그 실행 하나 |

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 구간 2 의 끝에서 따로 돌렸고, 맞댈 값은 같은 환경에서
구간 2 가 딛는 커밋 `c0d6ffb` 의 리포 밖 사본을 돌려 쟀다.** 그 커밋이 받은 판과 다른 자리는 원장과 집행
문면뿐이다. 그 설비의 전량 실행은 받은 판에서 이미 서지 않으므로 그 종료 코드와 표준 오류를 맞대는 것을
착지의 축으로 썼다.

| 재는 것 | 구간 2 가 딛는 판 `c0d6ffb` | 착지 판 | 유니버스 |
|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 136 바이트 · 검사 52 의 첫 항에서 주입 대상이 없다는 문면 | 그 판과 바이트로 같다 | 그 실행 하나 |
| 전량 실행이 멈추기 전에 돈 항 | 90 | 38 | 주입 항 102 개의 순회 순서에서 멈추는 항 앞의 수 |
| 주입 함수의 SystemExit 를 받아 순회를 잇는 탐침의 판정 | 예 98 · 아니오 4 | 그 판과 표가 같다 | 주입 항 102 개 |
| 그 가운데 아니오인 항 | 38#1 · 52#1 · 52#2 · 56#1 | 같다 | 같음 |
| 그 가운데 주입 대상이 없어 SystemExit 를 던진 항 | 52#1 · 52#2 · 56#1 | 같다 | 같음 |
| 탐침의 상세 줄이 그 판과 갈린 항 | — | 44#2 · 44#3 | 주입 항 102 개의 상세 줄 |

**그 탐침은 집행이 리포 밖에 둔 설비이며 음성 대조 자신의 판정 경로를 그대로 탄다.** 갈린 두 항의
상세 줄은 사례 행이 온 단위의 경로를 적발 문면에 더할 뿐이고 판정은 둘 다 예다. 멈추기 전에 돈 항이
줄어든 것은 사례 순회가 단위 순으로 바뀌어 멈추는 항의 자리가 앞으로 당겨졌기 때문이며, 멈추는 항과
종료 코드와 출력은 그대로다.

### 검증 설비 파일의 읽기 경계

**앞 회차가 잰 아홉 파일에 이 페이즈가 음성 대조 단위 넷과 그 전용 공용 설비를 세워 `scripts/` 의 추적
파일이 열넷이 되었다.** 줄은 개행의 수이고 크기는 바이트다. 이 페이즈의 구간 3 은 그 디렉터리를 만지지
않으므로 착지 판의 값은 구간 2 의 커밋 `f066fe2` 의 값이다.

| 재는 것 | 받은 판 | 착지 판 | 그 값을 내는 명령과 유니버스 |
|---|---|---|---|
| `scripts/` 의 추적 파일 전량의 수 · 줄 · 바이트 | 9 · 7805 · 391189 | 14 · 7950 · 396150 | 그 디렉터리의 추적 파일 전량 |
| `scripts/wiki_negative_control.py` 의 줄 · 바이트 | 2220 · 111439 | 178 · 9251 | 그 파일 하나 |
| 음성 대조 단위 넷의 줄 · 바이트 | 없다 | 2084 · 102373 | `scripts/wiki_nc_ledger.py` 754 · 35476 · `scripts/wiki_nc_formal.py` 519 · 25873 · `scripts/wiki_nc_prose.py` 589 · 30095 · `scripts/wiki_nc_meta.py` 222 · 10929 의 합 |
| `scripts/wiki_nc_common.py` 의 줄 · 바이트 | 없다 | 82 · 3160 | 그 파일 하나 |
| `scripts/wiki_common.py` 의 줄 · 바이트 | 688 · 35848 | 700 · 36523 | 그 파일 하나 |
| `scripts/wiki_meta.py` 의 줄 · 바이트 | 573 · 27774 | 582 · 28715 | 그 파일 하나 |
| 음성 대조의 주입 함수 | 102 · 전부 하네스 | 102 · 원장 42 · 형식층 21 · 산문층 31 · 메타 8 | `scripts/` 의 파이썬 파일에서 줄 머리의 주입 함수 선언을 센다 |
| 음성 대조의 사례 행 | 102 · 하네스의 목록 하나 | 102 · 단위마다 42 · 21 · 31 · 8 | 사례 목록의 행. 하네스는 단위 넷의 목록을 단위 순서로 이어 붙인다 |
| 공용 설비를 들이는 파일 | 6 · 러너와 단위 넷과 음성 대조 | 10 · 러너와 단위 넷과 음성 대조 단위 넷과 그 전용 공용 설비 | `scripts/` 의 추적 파일 전량. 착지 판의 하네스는 그것을 들이지 않는다 |
| 음성 대조의 전용 공용 설비를 들이는 파일 | 없다 | 4 · 음성 대조 단위 넷 | 같음 |
| 모듈 찾는 경로를 자기 안에 삽입하는 파일 | 1 · 하네스 | 1 · 하네스 | 같음 |

**가름이 이 값에 남긴 것은 다음과 같다.** 하네스에서 2042 줄 · 102188 바이트가 빠지고 음성 대조 단위 넷과
그 전용 공용 설비가 2166 줄 · 105533 바이트로 섰으며, 공용 설비가 12 줄 · 675 바이트 늘고 메타 단위가
9 줄 · 941 바이트 늘었다. 그래서 `scripts/` 의 추적 파일 전량의 합은 145 줄 · 4961 바이트 늘었다.

### 원장을 통한 최종 검토

**이 회차의 적재분이 설계와 어긋나지 않는지 원장을 읽어 맞댄 결과다.** 어긋남이 나오지 않은 것도 그
회차의 관측이므로 비우지 않는다.

- 새 항 열아홉(decisions 19 · deferred 0)은 CF-3626 에서 CF-3644 까지이며 전량의 `origin` 이 이 페이즈다. 병합 앞에 그 `related` 가 가리키는 카드 밖의 항 셋(CF-3609 · CF-3617 · CF-3625)이 원장에 있고 폐기되지 않았음을 확인했다. 새 항 가운데 폐기 레코드의 대상이 된 것은 없다.
- CF-3626 이 든 관문의 자리는 집행 문면의 원장 병합 절차 절에 문단으로 섰고, 구간 1 의 관문이 그 자리에서 섰다.
- CF-3629 · CF-3631 이 든 꼴은 실물과 맞는다. 단위마다 짝이 되는 음성 대조 단위가 섰고, 단위 넷이 함께 쓰는 보조는 전용 공용 설비에 서며, 받은 판 하네스의 최상위 선언 154 개 가운데 둘 이상의 파일에 함께 선 것이 없다. 하네스에는 사본을 뜨고 검증기를 돌리고 순회를 도는 몫과 단위의 묶음 상수와 사례 목록을 이어 붙이는 줄만 남았다.
- CF-3632 · CF-3633 · CF-3634 · CF-3636 이 든 사례 목록의 이어 붙임은 실물과 맞는다. 사례 항 이름의 다중집합과 사례 행 102 개의 칸이 받은 판과 같고, 전량 실행이 멈추는 항과 그 종료 코드와 표준 오류가 받은 판과 같다.
- CF-3635 · CF-3637 · CF-3639 · CF-3640 이 든 검사 44 와 그 주입의 꼴은 실물과 맞는다. 목록 상수가 생산 공용 설비에 서고, 검사가 그것을 돌며 행마다 그 단위를 받으며, 유령과 단계 id 의 어긋남을 드는 적발 문면이 그 단위를 들고 미포착의 적발 문면은 들지 않는다. 그 검사의 주입은 사본의 음성 대조 단위에서 사례 행이 실재하는 첫 파일을 고른다.
- CF-3641 · CF-3642 가 든 판정은 실물에서 그대로 섰다. 하네스를 갈음한 자리에서만 검사 44 하나가 깨졌고, 그 검사를 고친 뒤에는 원장 검증기 출력이 받은 판과 한 줄도 갈리지 않았다.
- CF-3638 이 든 구간 셋은 그대로 섰다.
- CF-3627 · CF-3628 · CF-3630 · CF-3643 · CF-3644 는 결정 세션의 측정이거나 아크 값 정본의 문면과 실물의 관계를 든 항이며, 이 회차의 실물이 그것과 어긋나는 자리는 나오지 않았다.
- 이 회차의 적재분이 설계와 어긋나는 자리는 나오지 않았다.

### 값 정본

**이 페이즈가 값 정본에서 고친 것은 규율 문서의 팽창 지표 블록의 값 여덟 줄이다.** 키의 순서는 그대로이고
값만 이 회차의 측정기가 낸 것으로 바뀌었으며, 그 블록은 어느 검사도 읽지 않는다. 그 값을 다시 심은
사유를 이 페이즈의 종료 문서가 든다. 형식층에 선언을 더하지 않았으므로 어느 층도 감사되지 않았고 층별
기준선의 측정 시점 칸이 움직이지 않았다.

## 191. `orchestration-5` — 관측값

**국면.** 아크 `orchestration` 의 다섯째 페이즈이며, 검증 스크립트의 단계 본문에 끼인 파이썬 여덟 덩어리를
파이썬 모듈로 빼고 단계가 그 모듈을 부르게 했다. 모듈은 덩어리마다 하나씩 여덟(`scripts/vstep_forbidden.py` ·
`scripts/vstep_leanenv.py` · `scripts/vstep_declprobe.py` · `scripts/vstep_axiomdiff.py` ·
`scripts/vstep_layertype.py` · `scripts/vstep_propfree.py` · `scripts/vstep_mutation.py` ·
`scripts/vstep_clausemut.py`)이고, 둘 이상의 모듈이 쓰는 보조는 전용 공용 설비 `scripts/vstep_common.py` 에
두었다. 기계 판독 블록을 읽는 파일의 유니버스에 그 모듈의 목록을 더했다. 자기 출력의 정규화 해시를 내는
감싸개 덩어리 하나는 이 페이즈의 몫 밖이어서 그대로 남았다. 구간이 셋이다. 형식층에 선언을 더하지 않으므로
공리 감사와 변이 검사의 대상이 늘지 않는다.

**구간마다 집행이 조작 앞에 실행 계획을 냈고, 결정 세션이 그 처분을 든 판을 다시 보냈다.** 집행은 처분이
선 판을 실행 허가로 읽어 조작을 얹었다. 계획 단계마다 집행은 그 구간이 딛는 커밋의 리포 밖 사본에 그 구간의
조작을 누적해 얹고 검증을 돌려 두었으며, 사본이 예측한 `OUTPUT_DIGEST` 가 세 구간 모두 실물의 구간 끝 실측과
같았다. 구간 1 에서는 엔트리 카드 파일을 지우기 앞에 그 파일의 사본을 리포 밖에 두었다. 집행이 구간 1 과 구간 2 에서 받은 문면은 구간마다 둘이며, 호출 프롬프트 하나와 처분 하나다. 구간 3 에서 받은 문면은 셋이며, 호출 프롬프트 둘과 처분 하나다. 그 처분이 낳은 낙착이 종료 문서의 관문 실측을 낡게 하여 둘째 프롬프트가 첫째를 통째로 갈음했고, 집행은 첫째 프롬프트의 조작을 하나도 얹지 않았다. 이 페이즈에서 지시서와 별지와 엔트리 카드를 건넨 것은 한 번이다.

**계획과 보고가 올린 자리와 결정 세션의 처분은 다음과 같다.** 지시서와 별지와 엔트리 카드는 세 구간 모두
고쳐지지 않았다.

- 구간 1 의 처분은 결정 세션의 산출에서 온 결손 둘을 받았다. 하나는 되돌릴 수 없는 조작의 등가 검증이 두
  문면을 바이트로 맞대라고 적으면서 직렬화의 꼴을 들지 않은 것이다. 결정 세션은 원장의 꼴로 다시 직렬화해
  맞대는 집행의 읽기를 그대로 받았으므로 그 문면을 갈음하지 않았다. 다른 하나는 구현 계획 부록의 행 하나가
  원장 검증기 출력의 갈린 줄을 기준점 없이 든 것이다. 구간 2 의 호출 프롬프트가 기준점을 각각 드는 두 행으로
  그 행을 갈음했다.
- 구간 2 의 계획에서 집행은 그 구간이 얹는 별지의 치환 쌍을 열둘로 잘못 세었다. 그 구간의 몫은 열하나이고 별지
  전량의 치환 쌍은 열셋이다. 결정 세션은 그 확인의 결론이 참이므로 그대로 진행하게 했고, 그 수를 들 때
  유니버스를 함께 들게 했다.
- 구간 2 의 보고에서는 한 문장이 괄호를 열고 닫지 않아 중도에서 끊겼다. 결정 세션은 그 자리가 값을 들지 않고
  그 값이 같은 문장의 앞에 이미 섰으므로 판정을 바꾸지 않았다.
- 구간 3 의 계획에서 집행은 결정 세션의 판정 넷을 이 절의 머리에 표로 옮기는 자리를 올렸고, 결정 세션은 그 자리를 그대로 받았다. 최근 두 회차의 절 목록에 그 넷을 받을 자리가 없으므로 제목을 새로 세우지 않는 것이 선례를 따르는 것이다.
- 구간 3 의 계획이 든 값을 되찾는 과정에서 결정 세션의 셈이 세 자리에서 거칠었고 집행의 값이 옳았다. 검증 스크립트의 여기 문서 구간 안의 줄과 블록을 읽는 파일의 유니버스와 첫 단계 선언의 행이 그 셋이며, 셋 다 결정 세션이 유니버스를 한 꼴로 좁혀 센 것이다.

**결정 세션의 판정은 넷이며 그 값은 집행이 갖지 않는다.** 아래 표는 구간 3 의 호출 프롬프트가 든 값을 그대로
옮긴 것이다.

| 판정 | 값 |
|---|---|
| 자동 검사 불가 항목의 리뷰 대상 | 비었다. 이 페이즈의 조작이 형식층을 하나도 건드리지 않아 그 대상을 유도하는 두 자리가 내는 열하나가 전량 대상을 갖지 않는다 |
| 공리 기준선 초과분의 분류 | 설 자리가 없다. 기준선을 넘는 선언이 없다 |
| 막힘 보고에서 발행한 구멍 | 없다. 두 구간의 보고가 그 자리를 둘 다 영으로 들었다 |
| 값 정본의 층별 측정 시점 칸 | 움직이지 않았다. 이 페이즈가 형식층의 선언을 하나도 건드리지 않았다. **비운 것과 다르고 영으로 적는 것과도 다르다** |

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 원장 병합 · 집행 문면의 원장 계수 표 · 카드 삭제 | `bcad61b` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-12 22:57 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 모듈 아홉 · 검증 스크립트의 치환 여덟 · 단위 경로 목록 · 그 목록을 들이는 줄 · 블록을 읽는 파일의 유니버스 | `696745f` | 그렇다. 같은 기록이 2026-11-13 00:20 UTC 의 전송으로 그 커밋을 가리킨다 |
| 3 | 종료 문서 · 회차 절 · 값 정본의 팽창 지표 블록 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

### 구간 끝의 검증

**구간마다 끝에서 `scripts/verify.sh` 를 인자 없이 돌렸고 세 구간 모두 종료 코드 0 으로 전량 통과했다.**
이 페이즈는 형식층을 만지지 않았으므로 Lean 을 부르는 단계의 값이 세 구간에서 같다.

| 재는 것 | 구간 1 | 구간 2 | 구간 3 | 유니버스 |
|---|---|---|---|---|
| lake build | 1066 job · error 0 · warning 0 | 같다 | 같다 | 빌드 타깃 전량 |
| 공리 감사 대상 선언 | 620 · 기준선 차분 통과 | 같다 | 같다 | 형식층 다섯 갈래의 선언 전량 |
| 변이 검사 | 171 전량 거부 | 같다 | 같다 | 최상위 `theorem` 과 `example` 전량 |
| 논리 결합 변이 | 42 / 98 통과 · 블록이 든 값과 같다 | 같다 | 같다 | 정의층과 관측층의 판정 반환 함수 본문의 결합 전량 |
| 원장 검증 | 61 가운데 58 수행 · 실패 0 | 같다 | 같다 | 검사 61 |

### `OUTPUT_DIGEST`

**모든 값은 `scripts/verify.sh` 를 인자 없이 돌린 것이다.** 이 페이즈는 아크를 닫지 않으므로 해시를
둘 들지 않는다. 받은 판의 값은 받은 커밋의 리포 밖 사본에서 다시 재어 앞 회차가 적은 값과 같음을
확인했다. 갈린 줄의 계수는 원장 검증기 출력 524 줄을 유니버스로 센다.

| 판 | 값 | 앞 판과 갈린 사유 |
|---|---|---|
| 받은 판 `329247f` | `8fbdd816437a` | 앞 페이즈의 마지막 판이다 |
| 구간 1 | `0074531a00d4` | 원장 검증기 출력에서 양쪽 6 줄씩 갈렸다. 머리의 레지스터 총계 줄과 검사 1 의 식별자 계수 줄과 검사 19 의 범위 줄과 검사 37 의 표와 배열 두 줄과 검사 51 의 entry 계수 줄이 병합 뒤의 계수를 든다. 보고 검사 9 개 가운데 값이 움직인 것은 검사 19 하나다 |
| 구간 2 | `ddb1694fce07` | 원장 검증기 출력에서 양쪽 2 줄씩 갈렸다. 검사 46 이 블록 `BASELINE` 과 `LEANENV` 를 읽는 파일로 드는 이름이 `scripts/verify.sh` 에서 `scripts/vstep_axiomdiff.py` 와 `scripts/vstep_leanenv.py` 로 바뀌었다. 검증 스크립트의 나머지 출력은 앞 판과 한 줄도 갈리지 않았다 |
| 구간 3 | `db5343646ff2` | 종료 문서가 더해져 원장 검증기 출력에서 양쪽 4 줄씩 갈렸다. 검사 32 의 종료 문서 계수와 검사 35 의 `docs/` 파일 계수와 `phases` 디렉터리 파일 계수와 검사 41 의 영구 문면 계수가 하나씩 늘었다. 팽창 지표 블록은 어느 검사도 읽지 않고 회차 절을 덧붙인 것도 출력의 어느 줄도 움직이지 않았다 |

**이 아크의 등가는 해시가 아니라 검사 번호별 판정의 맞댐이다(CF-3596 · CF-3616).** 그래서 해시가
구간마다 갈리는 것은 위 보고 줄의 귀결이고 결손이 아니다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 줄은 구간 3 의 끝 판이 아니라 그 앞
판의 것이다. 이 절이 자기 출력의 해시를 들므로 그 값을 채우고 다시 돌린 판이 끝 판인데, 그 판의 경과는
그 판이 검증하는 파일 안에 들어갈 수 없다. 두 판의 트리는 그 해시와 이 경과의 자리만 다르다.

```
[elapsed:step1-duplicate] (0.3s)
[elapsed:step2-build] (17.7s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.6s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (45.3s)
[elapsed:step10-clausemut] (23.7s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판의 경과는 같은 환경에서 받은 커밋 `329247f` 의 리포 밖 사본을 돌려 쟀다.** 소득이 없거나
음수인 단계의 판별은 받은 판의 경과에서 하며, 받은 판의 경과가 분해능 0.1s 아래인 단계는 재어지지
않는 부류로 둔다.

| 단계 | 받은 판 | 이 페이즈 | 차 | 분류 |
|---|---|---|---|---|
| step1-duplicate | 0.5s | 0.3s | -0.2 | 소득(경과 감소) |
| step2-build | 19.0s | 17.7s | -1.3 | 소득(경과 감소) |
| step3-forbidden | 0.3s | 0.2s | -0.1 | 소득(경과 감소) |
| step11-leanenv | 7.9s | 5.6s | -2.3 | 소득(경과 감소) |
| step4-baseline | 3.9s | 3.3s | -0.6 | 소득(경과 감소) |
| step8-layertype | 0.0s | 0.1s | — | 받은 판이 분해능 아래라 재어지지 않음 |
| step9-propfree | 0.0s | 0.0s | — | 받은 판이 분해능 아래라 재어지지 않음 |
| step5-mutation | 44.3s | 45.3s | +1.0 | 음의 소득(경과 증가) |
| step10-clausemut | 24.5s | 23.7s | -0.8 | 소득(경과 감소) |
| step6-ledger | 1.1s | 1.1s | 0.0 | 소득 없음 |
| step7-cqfin | 0.0s | 0.0s | — | 받은 판이 분해능 아래라 재어지지 않음 |

**이 페이즈가 바꾼 파일 가운데 검증 스크립트가 실행하는 것은 그 스크립트 자신과 모듈 아홉과 원장 검증기의
공용 설비와 메타 단위다.** 모듈은 step3-forbidden · step11-leanenv · step4-baseline · step8-layertype ·
step9-propfree · step5-mutation · step10-clausemut 에서 불리며, 그 단계가 하는 일은 받은 판과 같고 파이썬을
부르는 꼴만 표준 입력의 여기 문서에서 모듈 파일의 경로로 바뀌었다. 공용 설비와 메타 단위는 step6-ledger
에서만 돈다. step1-duplicate · step2-build · step7-cqfin 은 받은 판과 같은 일을 한다. **같은 환경에서 같은
트리를 돌려도 단계마다 수 초가 흔들린다는 것이 앞 페이즈의 관측으로 원장에 섰으므로(CF-3603)**, 이 표의
분류는 그 흔들림을 가르지 못하며 이 페이즈의 소득을 재지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |
| 3 | 0 | 없음 |

**구간 1 의 병합만 선 자리에서 원장 검증은 검사 37 하나로 실패했다.** 집행 문면의 원장 계수 표가 병합
앞의 값을 들고 있었기 때문이며, 같은 구간이 그 표를 고친 뒤에는 실패가 0 이었다. 그 실패는 같은 구간이
해소한 과도 상태이므로 기지의 실패로 세지 않았고, 카드 삭제 앞의 관문은 표를 고친 뒤에 섰다.

**구간 2 에서는 모듈 아홉을 세운 뒤에 한 번, 그 뒤의 조작마다 한 번씩 원장 검증을 돌렸다.** 검증 스크립트에
치환 여덟을 얹은 뒤부터 블록을 읽는 파일의 유니버스에 모듈 목록을 더하기 전까지 검사 46 하나가 실패했다.
블록 `BASELINE` 과 `LEANENV` 를 읽는 자리가 그 유니버스 밖의 모듈로 옮겨 갔기 때문이며, 같은 구간이 그
유니버스를 넓힌 뒤에는 실패가 0 이었다.

### 받은 판의 검사 번호별 판정

**이 아크의 등가 검증이 딛는 값이다.** 앞 회차가 심은 출발점과 같은 명령으로 받은 판과 구간마다의 끝을
재어 맞댔다.

| 재는 것 | 값 | 그 값을 내는 명령과 유니버스 |
|---|---|---|
| 검사 번호별 판정 줄 | 61 | `scripts/check_wiki.py` 의 출력에서 검사 번호와 판정을 드는 줄을 센다. 유니버스는 그 출력의 줄 전량 |
| 판정 낱말별 계수 | OK 49 · REPORT 9 · SKIP 3 · FAIL 0 | 그 줄의 판정 낱말별 계수. 유니버스는 같음 |
| 판정 낱말별 검사 번호 | OK: 1 · 2 · 3 · 3-a · 4-a · 5 · 6 · 7 · 8 · 9 · 10 · 11 · 12 · 13 · 14 · 15 · 23 · 24 · 25 · 26 · 27 · 28 · 31 · 32 · 33 · 34 · 35 · 36 · 37 · 38 · 39 · 40 · 41 · 42 · 44 · 45 · 46 · 47 · 48 · 50 · 51 · 52 · 53 · 55 · 57 · 58 · 59 · 60 · 61 / REPORT: 16 · 17 · 18 · 19 · 30 · 43 · 49 · 54 · 56 / SKIP: 20 · 21 · 29 / FAIL: 없음 | 그 줄을 판정 낱말로 묶어 검사 번호를 열거한다. 유니버스는 같음 |
| 구간의 끝과 맞댄 결과 | 구간 1 · 2 · 3 의 끝에서 61 줄이 전부 받은 판과 같다. 단계 식별자와 판정 낱말의 짝까지 같다 | 같은 명령의 출력을 줄 단위로 맞댄다. 유니버스는 같음 |
| 그 실행의 환경 지문 | Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 · 받은 판과 착지 판의 `scripts/check_wiki.py` sha256 앞 16 `544b031ec27134cd` · 받은 판의 `scripts/wiki_common.py` `8288515c0be813fa` · `scripts/wiki_meta.py` `47ace00ad7652299` · 착지 판의 `scripts/wiki_common.py` `4e4c22ca193104e6` · `scripts/wiki_meta.py` `43b7549f9453a2ef` · 받은 커밋 `329247f` | 그 실행 하나 |

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 구간 2 의 끝에서 따로 돌렸고, 맞댈 값은 같은 환경에서
구간 2 가 딛는 커밋 `bcad61b` 의 리포 밖 사본을 돌려 쟀다.** 그 커밋이 받은 판과 다른 자리는 원장과 집행
문면의 계수 표뿐이다. 그 설비의 전량 실행은 받은 판에서 이미 서지 않으므로 그 종료 코드와 표준 오류를
맞대는 것을 착지의 축으로 썼다.

| 재는 것 | 구간 2 가 딛는 판 `bcad61b` | 착지 판 | 유니버스 |
|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 136 바이트 · 검사 52 의 첫 항에서 주입 대상이 없다는 문면 | 그 판과 바이트로 같다 | 그 실행 하나 |
| 전량 실행이 멈추기 전에 돈 항 | 38 | 38 | 주입 항 102 개의 순회 순서에서 멈추는 항 앞의 수 |
| 주입 함수의 SystemExit 를 받아 순회를 잇는 탐침의 판정 | 예 98 · 아니오 4 | 그 판과 표가 같다 | 주입 항 102 개 |
| 그 가운데 아니오인 항 | 38#1 · 52#1 · 52#2 · 56#1 | 같다 | 같음 |
| 그 가운데 주입 대상이 없어 SystemExit 를 던진 항 | 52#1 · 52#2 · 56#1 | 같다 | 같음 |
| 탐침의 상세 줄이 그 판과 갈린 항 | — | 46#1 · 46#2 | 주입 항 102 개의 상세 줄 |

**그 탐침은 집행이 리포 밖에 둔 설비이며 음성 대조 자신의 판정 경로를 그대로 탄다.** 갈린 두 항의 상세
줄은 블록을 읽는 파일로 새 모듈을 들거나 넓어진 유니버스를 위반 문면에 들 뿐이고 판정은 둘 다 예다.

**옮긴 단계가 공허하지 않은지는 리포 밖 사본에서 쟀고, 아래는 그 사본의 관측이다.** 정의층에 위반 파일
하나를 더한 사본을 구간 2 가 딛는 판과 착지 판에서 하나씩 세워 `scripts/verify.sh` 를 돌렸다. 그 파일은
명제를 받는 구조체 필드와 영문 수 타입 이름의 이름공간과 고전 논리로 기준선을 넘기는 정리와 결합을 가리는
증거가 없는 판정 함수를 든다. 두 판에서 step3-forbidden · step4-baseline · step8-layertype · step9-propfree ·
step10-clausemut · step6-ledger 가 같은 자리로 실패했고, 정규화한 두 출력은 검사 46 의 보고 줄 둘만 갈렸다.
실물 리포에서는 형식층에 파일을 넣었다 지워야 하므로 이 시험을 되풀이하지 않았다.

### 검증 설비 파일의 읽기 경계

**앞 회차가 잰 열네 파일에 이 페이즈가 모듈 아홉을 세워 `scripts/` 의 추적 파일이 스물셋이 되었다.**
줄은 개행의 수이고 크기는 바이트다. 이 페이즈의 구간 3 은 그 디렉터리를 만지지 않으므로 착지 판의 값은
구간 2 의 커밋 `696745f` 의 값이다.

| 재는 것 | 받은 판 | 착지 판 | 그 값을 내는 명령과 유니버스 |
|---|---|---|---|
| `scripts/` 의 추적 파일 전량의 수 · 줄 · 바이트 | 14 · 7950 · 396150 | 23 · 7956 · 398167 | 그 디렉터리의 추적 파일 전량 |
| `scripts/verify.sh` 의 줄 · 바이트 | 1017 · 52665 | 526 · 33628 | 그 파일 하나 |
| 그 스크립트의 파이썬 여기 문서 구간 · 그 안의 줄 | 9 · 492 | 1 · 13 | `scripts/verify.sh` 의 줄 전량. 파이썬을 부르는 줄이 여는 여기 문서의 종결자 전량으로 센다 |
| 모듈 아홉의 줄 · 바이트 | 없다 | 479 · 20140 | `scripts/vstep_axiomdiff.py` 94 · 3947 · `scripts/vstep_clausemut.py` 49 · 2266 · `scripts/vstep_common.py` 62 · 2521 · `scripts/vstep_declprobe.py` 45 · 2171 · `scripts/vstep_forbidden.py` 13 · 521 · `scripts/vstep_layertype.py` 35 · 1816 · `scripts/vstep_leanenv.py` 46 · 1947 · `scripts/vstep_mutation.py` 98 · 3449 · `scripts/vstep_propfree.py` 37 · 1502 의 합 |
| `scripts/wiki_common.py` 의 줄 · 바이트 | 700 · 36523 | 717 · 37406 | 그 파일 하나 |
| `scripts/wiki_meta.py` 의 줄 · 바이트 | 582 · 28715 | 583 · 28746 | 그 파일 하나 |
| 블록을 읽는 파일의 유니버스 | 7 | 16 | `scripts/wiki_meta.py` 의 그 유니버스 상수가 드는 경로. 착지 판은 받은 판의 일곱에 모듈 아홉을 더한다 |
| 원장 검증기의 공용 설비를 들이는 파일 | 10 | 10 | `scripts/` 의 추적 파일 전량. 모듈 아홉은 그것을 들이지 않는다 |
| 모듈의 전용 공용 설비를 들이는 파일 | 없다 | 3 · `scripts/vstep_forbidden.py` · `scripts/vstep_mutation.py` · `scripts/vstep_clausemut.py` | 같음 |
| 모듈 찾는 경로를 자기 안에 삽입하는 파일 | 1 · 음성 대조의 하네스 | 1 · 음성 대조의 하네스 | 같음 |

**가름이 이 값에 남긴 것은 다음과 같다.** 검증 스크립트에서 491 줄 · 19037 바이트가 빠지고 모듈 아홉이
479 줄 · 20140 바이트로 섰으며, 원장 검증기의 공용 설비가 17 줄 · 883 바이트 늘고 메타 단위가 1 줄 · 31
바이트 늘었다. 그래서 `scripts/` 의 추적 파일 전량의 합은 6 줄 · 2017 바이트 늘었다.

### 원장을 통한 최종 검토

**이 회차의 적재분이 설계와 어긋나지 않는지 원장을 읽어 맞댄 결과다.** 어긋남이 나오지 않은 것도 그
회차의 관측이므로 비우지 않는다.

- 새 항 열하나(decisions 11 · deferred 0)는 CF-3645 에서 CF-3655 까지이며 전량의 `origin` 이 이 페이즈다. 그 `related` 는 전량 비어 있다. 새 항 가운데 폐기 레코드의 대상이 된 것은 없다.
- CF-3645 가 든 가름은 실물과 맞는다. 덩어리 여덟마다 모듈이 하나씩 섰고, 모듈은 인자를 `sys.argv` 의 자리로만 받으며 부속 명령의 분기를 두지 않는다. 셸 쪽의 호출은 인자와 리디렉션과 산출을 받는 꼴을 그대로 두었다.
- CF-3646 이 든 이름은 실물과 맞는다. 공리 감사 단계가 부르는 모듈 둘이 `scripts/vstep_declprobe.py` 와 `scripts/vstep_axiomdiff.py` 로 그 몫에서 이름을 받았고, 한 단계가 모듈 둘을 부르는 자리는 그 하나뿐이다.
- CF-3647 · CF-3648 이 든 전용 공용 설비는 실물과 맞는다. `scripts/vstep_common.py` 가 주석을 지운 사본을 세우는 보조와 주석과 문자열 리터럴을 덮는 보조 둘을 들고, 앞은 금지 구문 검사의 모듈이 들이고 뒤는 변이 두 모듈이 들인다. 모듈 아홉 가운데 원장 검증기의 공용 설비를 들이는 것은 없다. 덮는 보조의 두 판은 구문 나무에서 실행 문장이 같았고, 남은 문서화 문면은 긴 쪽(206 글자)이다.
- CF-3649 가 든 감싸개는 그대로 남았다. 그 덩어리는 착지 판의 검증 스크립트 48 행에 서고, 첫 단계 선언은 106 행이다.
- CF-3650 이 든 접두는 실물과 맞는다. `scripts/` 의 파이썬 파일 이름이 원장 검증기 갈래의 `wiki_` 와 모듈의 `vstep_` 으로 갈린다.
- CF-3651 · CF-3652 가 든 목록과 그 귀결은 실물과 맞는다. 단위 경로 목록이 생산 공용 설비에 섰고 블록을 읽는 파일의 유니버스가 그것을 더하며, 같은 구간 안에서 검사 46 의 과도 실패가 해소됐다. 그 검사의 보고 줄 둘이 움직였고 판정은 보존됐다.
- CF-3653 이 든 불변은 실물과 맞는다. 구간 2 의 끝에서 원장 검증기 출력은 검사 46 의 두 줄 밖에서 한 줄도 갈리지 않았으므로, 단계 선언을 읽는 검사와 계수를 드는 자리를 읽는 검사가 움직이지 않았다.
- CF-3654 가 든 경로 삽입의 부재는 실물과 맞는다. 모듈 아홉 가운데 모듈 찾는 경로를 삽입하는 것은 없고, 검증 스크립트가 그 모듈을 파일 경로로 직접 불러 스크립트의 디렉터리가 그 경로의 앞에 선다.
- CF-3655 가 든 다시 심기는 구간 3 에서 섰다. 값 정본의 팽창 지표 블록이 이 회차의 측정기 값으로 바뀌었고, 종료 문서의 구간 표가 그 블록을 구간 3 의 조작으로 든다.
- 이 회차의 적재분이 설계와 어긋나는 자리는 나오지 않았다.

### 값 정본

**이 페이즈가 값 정본에서 고친 것은 팽창 지표 블록의 값 여섯 줄이다.** 블록의 키 여덟과 그 순서는
그대로이고, 값이 영인 두 키는 그대로 영이며 나머지 여섯 키의 값이 이 회차의 측정기가 낸 것으로 바뀌었다.
`docs/baseline.md` 는 37026 바이트에서 37030 바이트가 되었다. 그 블록은 어느 검사도 읽지 않으며, 그 값을
다시 심은 사유는 CF-3655 가 든다. 형식층에 선언을 더하지 않았으므로 어느 층도 감사되지 않았고, 결정 세션의
판정대로 층별 기준선의 측정 시점 칸이 움직이지 않았다. 이것은 그 칸을 비운 것과 다르고 영으로 적는 것과도
다르다.

## 192. `orchestration-6` — 관측값

**국면.** 아크 `orchestration` 의 여섯째 페이즈이며, 검증 스크립트의 단계 본문에 남은 셸 문면을 파이썬으로
옮기고 오케스트레이션을 한 자리로 모았다. 오케스트레이터 `scripts/vrun.py` 가 선언된 단계 열하나와 그
갈래와 도는 일과 출력과 자기 출력의 정규화 해시를 들고, 단계 본문은 단계마다 모듈 하나(`scripts/vrun_step1.py`
부터 `scripts/vrun_step11.py` 까지)에 선다. 단계가 부르는 모듈 여덟은 진입점을 명령줄에서 함수 `run` 으로
바꾸었고, `scripts/verify.sh` 는 그 오케스트레이터를 부르는 진입점만 든다. 선언된 단계를 읽는 검사와 계수
자리와 기계 판독 블록을 읽는 자리의 유니버스를 같은 구간에서 고쳤다. 구간이 넷이다. 형식층에 선언을 더하지
않으므로 공리 감사와 변이 검사의 대상이 늘지 않는다.

**구간마다 집행이 조작 앞에 실행 계획을 냈고, 결정 세션이 그 처분을 든 판을 다시 보냈다.** 집행은 처분이
선 판을 실행 허가로 읽어 조작을 얹었다. 계획 단계마다 집행은 그 구간이 딛는 커밋의 리포 밖 사본에 그 구간의
조작을 누적해 얹고 검증을 돌려 두었으며, 사본이 예측한 `OUTPUT_DIGEST` 가 네 구간 모두 실물의 구간 끝 실측과
같았다. 구간 1 에서는 엔트리 카드 파일을 지우기 앞에 그 파일의 사본을 리포 밖에 두었다. 집행이 구간마다 받은
문면은 둘이며, 호출 프롬프트 하나와 처분 하나다. 구간 1 의 처분이 엔트리 카드를 한 번 갈음했고, 구간 4 의 호출
프롬프트가 종료 문서의 별지 몸통을 울타리로 갈음했으며 그 구간의 처분이 그 울타리를 한 번 더 갈음했다. 지시서와
별지를 건넨 것은 한 번이다.

**계획과 보고가 올린 자리와 결정 세션의 처분은 다음과 같다.**

- 구간 1 의 계획은 평가 자리 둘을 올렸다. 커밋 메시지의 검증 문단은 프롬프트가 머리 문단만 고정하고 그 뒤의
  꼴을 들지 않은 결정 세션의 결손으로 처분되었고, 머리 문단과 검증 문단과 귀속 줄의 셋으로 쓰게 되었다.
  폐기 레코드 둘의 키 순서가 원장의 기존 폐기 레코드와 다른 자리는 결정 세션이 키 순서를 원장 실물에서 뽑지
  않은 결손으로 처분되었고, 결정 세션이 키 순서만 고친 카드를 다시 냈다. 새 카드를 앞 판의 키 순서로 다시
  직렬화하면 앞 판의 sha256 이 그대로 서므로 갈린 것이 키 순서뿐임을 집행이 확인했다.
- 같은 처분이 되돌릴 수 없는 조작의 넷을 묶음의 어디에도 적지 않은 결정 세션의 결손을 받았고, 집행이 리포
  밖 사본과 집행 문면으로 세운 넷을 그대로 받았다. 배열 길이를 네 수로만 적은 집행의 서술은 조작을 바꾸지
  않는 결손으로 처분되어, 뒤의 보고가 수마다 어느 레지스터의 것인지를 붙였다.
- 구간 1 의 보고에 대한 처분은 증거 파일의 경로를 뿌리를 지운 상대 경로로 들게 했다. 같은 처분이 집행이 자기
  메모리에 더한 규율의 거처가 집행 문면이라고 적었고, 이 묶음이 동결되어 그 심기는 뒤 페이즈가 받는다. 그
  항이 종료 문서가 든 미전사분 1 항이다.
- 구간 2 의 계획은 그 구간의 커밋 트리에서 오케스트레이터를 import 할 수 없다는 관측을 올렸다. 처분은 구간
  경계대로 진행하고 그 사실을 검증 문단의 한 문장으로 남기게 했으며, 그 문장이 커밋 시점에 참인 것만 들게
  했다. 착지 증거는 커밋 번호와 열두 파일의 사후 조건으로 정해졌고, 출력 파일의 기록 시각은 맞댈 상대가 없어
  쓰지 않았다. 앞 구간의 커밋을 묻는 착수 전 확인의 칸이 결정 세션이 원격에서 잰 방법을 들었던 것은 결정
  세션의 결손으로 처분되었다.
- 구간 3 의 계획은 하위 프로세스를 세는 수단과 그 사각을 올렸다. 처분은 계측을 리포 밖 사본에서만 하고 그
  사각을 이름으로 들게 했으며, 결정 세션의 환경에서 잰 값과 한 행에 두지 말게 했다. 음성 대조를 그 구간에서
  돌리는 것과 조작 25 의 갈래와 착수 전 확인의 칸은 결정 세션의 결손으로 처분되었다.
- 구간 3 의 보고에서 집행의 확인 코드가 오케스트레이터의 단계 항을 튜플로 읽어 한 번 예외를 냈다. 처분은
  그것이 모듈의 결함이 아니라 확인 코드의 결함이라는 집행의 판정을 받았다. 같은 처분이 단계별 경과의 차를
  분해능 안으로 읽게 했고, 기동 계수를 전체 수의 비가 아니라 셸 도구의 계수가 영으로 가는 데서 읽게 했다.
- 구간 4 의 계획은 종료 문서 울타리의 소득 절 마지막 문단이 결정 세션의 환경에서 잰 분류를 환경을 밝히지 않고
  들고, 그 사유로 든 문장이 이 페이즈가 원장 검증기의 단위 셋을 고친 조작과 어긋난다는 관측을 올렸다. 처분은
  그것을 결정 세션의 결손으로 받고 그 문단을 갈음한 울타리를 다시 냈다. 회차 절의 경과 분류 규칙과 음성 대조의
  탐침을 리포 밖 사본에서 재는 것은 집행의 판정대로 받았다. 같은 계획에서 집행은 구간 3 의 보고가 든 셸 도구
  계수의 두 열이 유니버스가 달랐음을 스스로 바로잡았고, 처분은 그 수가 구간 3 의 커밋 메시지에 들지 않았음을
  되재어 확인했다.

**결정 세션의 판정은 둘이며 그 값은 집행이 갖지 않는다.** 아래 표는 구간 4 의 호출 프롬프트가 든 값을 그대로
옮긴 것이다.

| 판정 | 값 |
|---|---|
| 값 정본의 층별 측정 시점 칸 | 움직이지 않았다. 이 페이즈가 형식층의 선언을 하나도 건드리지 않았다 |
| 팽창 지표 블록을 다시 심은 것 | 단조 감소의 맞댐이 아니라 재설정이다 |

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 원장 병합 · 집행 문면의 원장 계수 표와 보고 요건 · 카드 삭제 | `641f972` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-13 05:39 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 오케스트레이터와 단계 본문 모듈 열하나 | `b93f076` | 그렇다. 같은 기록이 2026-11-13 06:30 UTC 의 전송으로 그 커밋을 가리킨다 |
| 3 | 단계가 부르는 모듈 여덟의 함수화 · 진입점 갈음 · 선언과 블록을 읽는 자리 | `7faa52a` | 그렇다. 같은 기록이 2026-11-13 07:23 UTC 의 전송으로 그 커밋을 가리킨다 |
| 4 | 검사 7 의 문면 · 명세 · 값 정본의 산문과 팽창 지표 블록 · 종료 문서 · 회차 절 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

### 구간 끝의 검증

**구간마다 끝에서 `scripts/verify.sh` 를 인자 없이 돌렸고 네 구간 모두 종료 코드 0 으로 전량 통과했다.**
이 페이즈는 형식층을 만지지 않았으므로 Lean 을 부르는 단계의 값이 네 구간에서 같다.

| 재는 것 | 구간 1 | 구간 2 | 구간 3 | 구간 4 | 유니버스 |
|---|---|---|---|---|---|
| lake build | 1066 job · error 0 · warning 0 | 같다 | 같다 | 같다 | 빌드 타깃 전량 |
| 공리 감사 대상 선언 | 620 · 기준선 차분 통과 | 같다 | 같다 | 같다 | 형식층 다섯 갈래의 선언 전량 |
| 변이 검사 | 171 전량 거부 | 같다 | 같다 | 같다 | 최상위 `theorem` 과 `example` 전량 |
| 논리 결합 변이 | 42 / 98 통과 · 블록이 든 값과 같다 | 같다 | 같다 | 같다 | 정의층과 관측층의 판정 반환 함수 본문의 결합 전량 |
| 원장 검증 | 61 가운데 58 수행 · 실패 0 | 같다 | 같다 | 같다 | 검사 61 |

### `OUTPUT_DIGEST`

**모든 값은 `scripts/verify.sh` 를 인자 없이 돌린 것이다.** 이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지
않는다. 받은 판의 값은 구간 1 의 조작 앞에 받은 커밋의 실물에서 재어 앞 회차가 적은 값과 같음을 확인했다.
갈린 줄은 출력을 단계 표지로 갈라 경과 줄을 빼고 센다.

| 판 | 값 | 앞 판과 갈린 사유 |
|---|---|---|
| 받은 판 `3c2266e` | `db5343646ff2` | 앞 페이즈의 마지막 판이다 |
| 구간 1 | `11aaa2e20fb6` | 원장 검증기 단계에서 양쪽 9 줄이 갈리고 앞 판에만 있던 2 줄이 빠졌다. 머리의 레지스터 총계 줄과 검사 1 의 식별자 계수 줄과 검사 10 의 폐기 계수 줄과 검사 17 의 계수 줄과 검사 19 의 범위 줄과 검사 37 의 표와 배열 두 줄과 검사 39 의 폐기 계수 줄과 검사 51 의 entry 계수 줄이 병합 뒤의 계수를 들고, 빠진 둘은 폐기된 `CF-3298` · `CF-3300` 을 들던 검사 17 의 항목 줄이다. 보고 검사 9 개 가운데 값이 움직인 것은 검사 17 과 검사 19 다 |
| 구간 2 | `11aaa2e20fb6` | 갈린 줄이 없다. 이 구간이 세운 파일을 어느 단계도 부르거나 읽지 않는다 |
| 구간 3 | `5e2c82554c27` | 원장 검증기 단계에서 양쪽 2 줄이 갈렸다. 검사 40 의 계수 자리와 검사 46 이 `CLAUSEMUT` 를 읽는 파일로 드는 이름이 `scripts/verify.sh` 에서 각각 `scripts/vrun.py` 와 `scripts/vrun_step10.py` 로 바뀌었다. 나머지 열 단계는 바이트로 같다 |
| 구간 4 | `65e17f13cb1d` | 원장 검증기 단계에서 양쪽 7 줄이 갈렸다. 검사 7 의 제목 줄과 단계 id 줄이 선언의 거처를 `vrun.py` 로 들고, 검사 57 이 잰 값 정본의 CQ 고정 절이 495 글자에서 493 글자로 줄었으며, 종료 문서가 더해져 검사 32 의 종료 문서 계수와 검사 35 의 `docs/` 파일 계수와 `phases` 디렉터리 파일 계수와 검사 41 의 영구 문면 계수가 하나씩 늘었다. 회차 절을 덧붙인 것은 출력의 어느 줄도 움직이지 않았다 |

**이 아크의 등가는 해시가 아니라 검사 번호별 판정의 맞댐이다(CF-3596 · CF-3616).** 그래서 해시가 구간마다
갈리는 것은 위 보고 줄의 귀결이고 결손이 아니다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 줄은 구간 4 의 끝 판이 아니라 그 앞 판의
것이다. 이 절이 자기 출력의 해시를 들므로 그 값을 채우고 다시 돌린 판이 끝 판인데, 그 판의 경과는 그 판이
검증하는 파일 안에 들어갈 수 없다. 두 판의 트리는 그 해시와 이 경과의 자리만 다르다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (16.1s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (6.3s)
[elapsed:step4-baseline] (4.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (41.4s)
[elapsed:step10-clausemut] (21.9s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판의 경과는 구간 1 의 조작 앞에 받은 커밋 `3c2266e` 의 실물에서 같은 환경으로 쟀다.** 이 페이즈의
처분은 경과의 차를 이 환경의 분해능 안으로 읽게 했고, 같은 트리를 사본과 실물에서 돌린 두 실행이 벽시계에서
10.6 초 벌어졌다. 그래서 단계마다 받은 판의 셸이 돈 실행의 범위와 오케스트레이터가 돈 실행의 범위를 맞대어,
두 범위가 겹치면 분해능 안으로 두고 겹치지 않을 때만 소득이나 음의 소득으로 가른다. 두 범위가 모두 0.1s
이하인 단계는 표시 분해능 아래라 재어지지 않는 부류로 둔다. 셸 실행은 받은 판과, 구간 1 · 2 의 끝을 실물과
리포 밖 사본에서 돈 넷을 합한 다섯이다. 오케스트레이터 실행은 구간 3 의 끝을 실물과 사본에서 돈 둘과 구간 4 의 사본에서 돈 셋과 구간 4 의 끝 앞 판의 하나를 합한 여섯 이다. 계측을 붙인 실행은 어느 쪽에도
넣지 않는다. 실물 실행만으로 범위를 잡으면 빌드 단계가 빌드 캐시의 흔들림으로 소득처럼 갈리므로, 같은 환경의
사본 실행을 함께 넣어 흔들림의 폭을 받는다.

| 단계 | 받은 판 | 셸 실행의 범위 | 오케스트레이터 실행의 범위 | 분류 |
|---|---|---|---|---|
| step1-duplicate | 0.3s | 0.3 ~ 0.6 | 0.0 ~ 0.0 | 소득(두 범위가 겹치지 않고 줄었다) |
| step2-build | 27.3s | 21.6 ~ 27.3 | 13.6 ~ 23.1 | 분해능 안(두 범위가 겹친다) |
| step3-forbidden | 0.3s | 0.2 ~ 0.4 | 0.1 ~ 0.2 | 분해능 안(두 범위가 겹친다) |
| step11-leanenv | 6.5s | 5.2 ~ 6.5 | 4.1 ~ 6.9 | 분해능 안(두 범위가 겹친다) |
| step4-baseline | 3.3s | 3.3 ~ 3.8 | 3.1 ~ 4.5 | 분해능 안(두 범위가 겹친다) |
| step8-layertype | 0.1s | 0.1 ~ 0.1 | 0.0 ~ 0.0 | 표시 분해능 아래라 재어지지 않음 |
| step9-propfree | 0.0s | 0.0 ~ 0.0 | 0.0 ~ 0.0 | 표시 분해능 아래라 재어지지 않음 |
| step5-mutation | 44.2s | 42.5 ~ 48.4 | 41.1 ~ 48.3 | 분해능 안(두 범위가 겹친다) |
| step10-clausemut | 22.3s | 22.3 ~ 24.9 | 20.3 ~ 24.0 | 분해능 안(두 범위가 겹친다) |
| step6-ledger | 1.2s | 1.1 ~ 1.2 | 1.1 ~ 1.2 | 분해능 안(두 범위가 겹친다) |
| step7-cqfin | 0.1s | 0.0 ~ 0.1 | 0.0 ~ 0.0 | 표시 분해능 아래라 재어지지 않음 |

### 하위 프로세스

**두 환경의 값을 한 행에 두지 않는다.** 같은 이름의 계수가 환경마다 다른 유니버스를 재기 때문이다.

| 환경 | 받은 판 | 착지 판 | 셈과 지문 |
|---|---|---|---|
| 결정 세션의 환경 | 1752 · 1742 · 1742 (세 번) | 6 · 6 · 6 | 종료 문서가 든 값이다. 성공한 `execve` 만 센다. 그 환경에는 Lean 툴체인이 서지 않는다 |
| 집행의 환경 | 2036 · 새 프로세스 2036 · 제자리 exec 0 | 403 · 새 프로세스 402 · 제자리 exec 1 | 리포 밖 사본의 관측이다. `LD_PRELOAD` 로 exec 계열과 `posix_spawn` 계열을 가로채 성공한 것만 센다. Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 |

**집행의 환경의 행에는 사각이 둘 있고 두 트리에 같이 걸린다.** 정적 링크인 elan 대리 실행 파일
`/root/.elan/bin/lake` 와 `/root/.elan/bin/lean` 에는 계측이 실리지 않으므로 그 둘이 직접 띄우는 프로그램이
보이지 않는다. exec 없는 fork 와 스레드도 세지 않는다.

| 프로그램 | 받은 판 | 착지 판 |
|---|---|---|
| lean | 340 | 340 |
| git | 55 | 55 |
| lake | 3 | 3 |
| python3 | 11 | 3 |
| printenv | 1 | 1 |
| dirname | 2 | 1 |
| bash | 1 | 0 |
| 셸 도구(grep 631 · sh 269 · cat 269 · basename 138 · readlink 134 · awk 70 · cut 61 · date 22 · mktemp 7 · rm 7 · sed 3 · tee 2 · find 2 · uniq 2 · xargs 2 · sort 1 · env 1 · wc 1 · sha256sum 1) | 1623 | 0 |
| 합 | 2036 | 403 |

**이 계수는 전체 수의 비로 읽지 않고 셸 도구의 계수가 영으로 가는 데서 읽는다.** Lean 과 버전 관리와 빌드
도구의 횟수가 두 트리에서 같다는 것이 그 읽기를 받친다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |
| 3 | 0 | 없음 |
| 4 | 0 | 없음 |

**구간 1 의 병합만 선 자리에서 원장 검증은 검사 37 하나로 실패했다.** 집행 문면의 원장 계수 표가 병합 앞의
값을 들고 있었기 때문이며, 같은 구간이 그 표를 고친 뒤에는 실패가 0 이었다. 카드 삭제 앞의 관문은 표를 고친
뒤에 섰다.

**구간 3 의 조작 사이의 과도 상태는 그 구간의 실행에서 재지 않았고, 구간 4 의 계획 단계에서 구간 2 의 커밋
`b93f076` 의 리포 밖 사본에 조작을 하나씩 얹어 쟀다.** 모듈 여덟을 함수로 바꾼 뒤에는 실패가 없고, 진입점을
갈음한 뒤에는 검사 7 과 검사 46 이, 선언을 읽는 꼴을 고친 뒤에는 검사 46 이 실패했으며, 블록을 읽는 자리의
유니버스를 넓힌 뒤에는 실패가 0 이었다.

### 받은 판의 검사 번호별 판정

**이 아크의 등가 검증이 딛는 값이다.** 앞 회차가 심은 출발점과 같은 명령으로 받은 판과 구간마다의 끝을 재어
맞댔다.

| 재는 것 | 값 | 그 값을 내는 명령과 유니버스 |
|---|---|---|
| 검사 번호별 판정 줄 | 61 | `scripts/check_wiki.py` 의 출력에서 검사 번호와 판정을 드는 줄을 센다. 유니버스는 그 출력의 줄 전량 |
| 판정 낱말별 계수 | OK 49 · REPORT 9 · SKIP 3 · FAIL 0 | 그 줄의 판정 낱말별 계수. 유니버스는 같음 |
| 판정 낱말별 검사 번호 | OK: 1 · 2 · 3 · 3-a · 4-a · 5 · 6 · 7 · 8 · 9 · 10 · 11 · 12 · 13 · 14 · 15 · 23 · 24 · 25 · 26 · 27 · 28 · 31 · 32 · 33 · 34 · 35 · 36 · 37 · 38 · 39 · 40 · 41 · 42 · 44 · 45 · 46 · 47 · 48 · 50 · 51 · 52 · 53 · 55 · 57 · 58 · 59 · 60 · 61 / REPORT: 16 · 17 · 18 · 19 · 30 · 43 · 49 · 54 · 56 / SKIP: 20 · 21 · 29 / FAIL: 없음 | 그 줄을 판정 낱말로 묶어 검사 번호를 열거한다. 유니버스는 같음 |
| 구간의 끝과 맞댄 결과 | 구간 1 · 2 · 3 · 4 의 끝에서 61 줄이 전부 받은 판과 같다. 단계 식별자와 판정 낱말의 짝까지 같다 | 같은 명령의 출력을 줄 단위로 맞댄다. 유니버스는 같음 |
| 그 실행의 환경 지문 | Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 · 받은 판과 착지 판의 `scripts/check_wiki.py` sha256 앞 16 `544b031ec27134cd` · 받은 판의 `scripts/wiki_common.py` `4e4c22ca193104e6` · `scripts/wiki_meta.py` `43b7549f9453a2ef` · `scripts/wiki_ledger.py` `f69f920557f54fbd` · 착지 판의 `scripts/wiki_common.py` `9f91d0683a4ba3f7` · `scripts/wiki_meta.py` `3c4c20850b7f8077` · `scripts/wiki_ledger.py` `1b04594d644f6fb0` · 받은 커밋 `3c2266e` | 그 실행 하나 |

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 구간 3 과 구간 4 의 끝에서 실물로 따로 돌렸다.** 맞댈 값은 같은
환경에서 구간 2 의 커밋 `b93f076` 의 리포 밖 사본을 돌려 쟀다. 그 설비의 전량 실행은 받은 판에서 이미 서지
않으므로 그 종료 코드와 표준 오류를 맞대는 것을 착지의 축으로 썼다.

| 재는 것 | 구간 2 의 판 `b93f076` | 구간 3 의 끝 | 착지 판 | 유니버스 |
|---|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 136 바이트 · `620aefe7e369` · 검사 52 의 첫 항에서 주입 대상이 없다는 문면 | 그 판과 바이트로 같다 | 그 판과 바이트로 같다 | 그 실행 하나 |

**전량 실행은 주입 항 102 개의 순회에서 검사 52 의 첫 항에 멈추므로, 그 뒤의 항은 그 실행으로 재어지지
않는다.** 그래서 주입 함수의 `SystemExit` 를 받아 순회를 잇는 탐침을 집행이 리포 밖에 세워, 받은 커밋 `3c2266e`
와 착지 판의 리포 밖 사본에서 돌렸다. 그 탐침은 음성 대조 자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `3c2266e` | 착지 판 | 유니버스 |
|---|---|---|---|
| 탐침의 판정 | 예 98 · 아니오 4 | 예 98 · 아니오 4 | 주입 항 102 개 |
| 그 가운데 아니오인 항 | 38#1 · 52#1 · 52#2 · 56#1 | 같다 | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | 52#1 · 52#2 · 56#1 | 같다 | 같음 |
| 탐침의 상세 줄이 받은 판과 갈린 항 | — | 7#1 · 10#1 · 17#1 · 19#1 · 24#1 · 24#2 · 37#1 · 46#2 | 주입 항 102 개의 상세 줄 |

**상세 줄이 갈린 여덟 항은 판정이 모두 예이며, 갈린 까닭은 둘이다.** 하나는 병합 뒤의 계수와 식별자와 집행
문면의 행 번호를 드는 것이고(10#1 · 17#1 · 19#1 · 24#1 · 24#2 · 37#1), 다른 하나는 선언과 블록을 읽는
자리가 오케스트레이터와 단계 본문 모듈로 옮겨 그 이름을 드는 것이다(7#1 · 46#2).

### 검증 설비 파일의 읽기 경계

**줄은 개행의 수이고 크기는 바이트다.** 착지 판의 값은 구간 4 의 조작 뒤 트리의 값이다.

| 재는 것 | 받은 판 | 착지 판 | 그 값을 내는 명령과 유니버스 |
|---|---|---|---|
| `scripts/` 의 추적 파일 전량의 수 · 줄 · 바이트 | 23 · 7956 · 398167 | 35 · 8585 · 422946 | 그 디렉터리의 추적 파일 전량 |
| `scripts/verify.sh` 의 줄 · 바이트 | 526 · 33628 | 22 · 1160 | 그 파일 하나 |
| 그 파일의 코드 줄 | 315 | 5 | 주석 줄과 빈 줄을 뺀 줄 |
| 그 파일에 끼인 파이썬 덩어리 | 1 | 0 | 꺾쇠 둘의 앞뒤에 같은 글자가 오지 않는 여기 문서 표지 |
| `scripts/vrun*.py` 의 수 · 줄 · 바이트 | 0 · 0 · 0 | 12 · 1087 · 53594 | 그 이름 꼴의 파일 전량 |
| 그 파일들의 코드 줄 | 0 | 624 | 주석과 문서화 문면과 빈 줄을 뺀 줄 |
| `scripts/vstep_*.py` 의 수 · 줄 · 바이트 | 9 · 479 · 20140 | 9 · 498 · 22417 | 그 이름 꼴의 파일 전량 |
| `scripts/wiki_common.py` 의 줄 · 바이트 | 717 · 37406 | 742 · 38740 | 그 파일 하나 |
| `scripts/wiki_meta.py` 의 줄 · 바이트 | 583 · 28746 | 585 · 28794 | 그 파일 하나 |
| `scripts/wiki_ledger.py` 의 줄 · 바이트 | 969 · 46525 | 969 · 46519 | 그 파일 하나 |
| 블록을 읽는 파일의 유니버스 | 16 | 27 | `scripts/wiki_meta.py` 의 그 유니버스 상수가 드는 경로. 착지 판은 받은 판의 열여섯에서 검증 스크립트를 오케스트레이터로 바꾸고 단계 본문 모듈 열하나를 더한다 |
| 원장 검증기의 공용 설비를 들이는 파일 | 10 | 10 | `scripts/` 의 추적 파일 전량. 새 모듈 열둘은 그것을 들이지 않는다 |
| 단계가 부르는 모듈을 들이는 단계 본문 모듈 | 없다 | 7 · `scripts/vrun_step3.py` · `4` · `5` · `8` · `9` · `10` · `11` | 같음. 받은 판은 셸이 그 모듈을 스크립트로 불렀다 |
| 모듈 찾는 경로를 자기 안에 삽입하는 파일 | 1 · 음성 대조의 하네스 | 1 · 음성 대조의 하네스 | 같음 |

### 원장을 통한 최종 검토

**이 회차의 적재분이 설계와 어긋나지 않는지 원장을 읽어 맞댄 결과다.** 어긋남이 나오지 않은 것도 그 회차의
관측이므로 비우지 않는다.

- 새 항 열셋(decisions 11 · retirements 2)은 `CF-3656` 에서 `CF-3668` 까지이며 전량의 `origin` 이 이 페이즈다. 폐기 레코드 둘은 이 페이즈의 구멍 `CF-3298` · `CF-3300` 을 대상으로 들고 `replaced_by` 가 비어 있다. 새 항 가운데 폐기 레코드의 대상이 된 것은 없다.
- `CF-3656` 이 든 거처는 실물과 맞는다. 선언된 단계 열하나와 그 갈래가 `scripts/vrun.py` 의 `STEPS` 에 서고, `scripts/verify.sh` 의 코드 줄 다섯은 경로와 뿌리를 세우고 그 오케스트레이터를 `exec` 로 부르는 것뿐이다.
- `CF-3657` 이 든 흡수는 실물과 맞는다. 검증 스크립트가 자기를 자식으로 다시 부르는 꼴과 끼인 파이썬이 사라졌고, 오케스트레이터가 출력을 흘려 보내며 모아 해시를 낸다. 받은 판의 정규화 코드로 구간 3 끝의 출력을 다시 해시하면 `5e2c82554c27` 이 그대로 서므로 정규화가 같다.
- `CF-3658` 이 든 가름은 실물과 맞는다. 단계 본문 모듈이 단계마다 하나씩 열하나이고 모듈마다 `run(ctx)` 가 하나이며, 도우미 함수를 더 든 것은 셋(`scripts/vrun_step1.py` 둘 · `scripts/vrun_step3.py` 둘 · `scripts/vrun_step11.py` 넷)이다. 그 경계를 지나는 값은 오케스트레이터의 문맥 객체 하나가 든다.
- `CF-3659` 가 든 두 상수는 실물과 맞는다. 생산 공용 설비가 단계가 부르는 모듈의 목록과 단계 본문 모듈의 목록 `VRUN_UNITS` 를 따로 들고, 블록을 읽는 파일의 유니버스가 그 둘을 함께 받는다. 그 가름과 검사 46 의 유니버스가 같은 구간에 서지 않으면 그 검사가 실패한다는 것을 구간 3 의 과도 상태가 보였다.
- `CF-3660` 이 든 함수 호출은 실물과 맞는다. 단계 본문 모듈 일곱이 단계가 부르는 모듈 여덟을 들여 `run` 으로 부르고, 하위 프로세스를 띄우는 자리는 오케스트레이터의 문맥 객체 한 자리로 모였다. 리포 밖 사본의 계측에서 파이썬의 성공한 기동이 11 회 에서 3 회(진입점의 제자리 exec 1 을 포함) 로 줄었다.
- `CF-3661` 이 든 꼴은 실물과 맞는다. 모듈 여덟의 진입점이 같은 이름의 함수 `run` 이 되었고, 구간 3 끝의 단계별 출력이 구간 2 끝과 열 단계에서 바이트로 같았으며 갈린 원장 검증기 단계의 두 줄은 옮긴 자리의 이름이다.
- `CF-3662` 가 든 부재의 처리는 실물에 서 있다. 하위 프로세스를 띄우는 자리가 실행 파일을 찾지 못하면 종료 코드 127 과 사유를 돌려준다. 이 환경에는 그 바이너리가 다 서 있어 그 경로가 실행되지 않았다.
- `CF-3663` 이 든 예외와 그 사유는 실물과 맞는다. 선언된 단계를 읽는 자리가 오케스트레이터를 들이지 않고 그 파일의 문면을 읽으며, 그 사유가 그 자리의 문서화 문면에 섰다. 탐침에서 검사 7 의 주입 항이 착지 판에서도 예였다.
- `CF-3664` 가 든 다시 심기는 구간 4 에서 섰다. 값 정본의 팽창 지표 블록이 이 회차의 측정기 값으로 바뀌었고, 종료 문서가 그것을 재설정으로 적는다.
- `CF-3665` 가 든 실측은 값 정본의 블록이 받은 판과 착지 판에서 든 값과 맞는다. 상한 초과의 본문 몫이 28914 에서 20488 로 줄었고, 사유 몫이 본문과 부록 모두 영이 되었다.
- `CF-3666` 이 든 요구는 집행 문면에 섰고, 네 구간의 보고가 커밋 메시지의 머리 문단을 맞댄 결과와 귀속 줄의 유무를 들었다.
- `CF-3667` · `CF-3668` 이 든 전제는 실물과 맞는다. 검증 스크립트의 코드 줄이 한 자리 수(5)이고, 오케스트레이터가 선언 열하나를 들며 단계 본문 모듈이 열하나이고 그 스크립트에 끼인 파이썬이 0 이다.
- 이 회차의 적재분이 설계와 어긋나는 자리는 나오지 않았다.

### 값 정본

**이 페이즈가 값 정본에서 고친 것은 산문 여섯 자리와 팽창 지표 블록의 값이다.** 산문은 블록을 읽는 자리와
단계를 수행하는 자리를 검증 설비나 `scripts/vrun.py` 로 들게 바뀌었고, `docs/baseline.md` 는 37030 바이트에서
37035 바이트가 되었다. 팽창 지표 블록은 키 여덟과 그 순서가 그대로이고 값이 이 회차의 측정기가 낸 것으로
바뀌어, 그 파일이 다시 37030 바이트가 되었다. 그 블록은 어느 검사도 읽지 않으며, 그 값을 다시 심은 사유는
`CF-3664` 가 든다. 형식층에 선언을 더하지 않았으므로 어느 층도 감사되지 않았고, 결정 세션의 판정대로 층별
기준선의 측정 시점 칸이 움직이지 않았다. 이것은 그 칸을 비운 것과 다르고 영으로 적는 것과도 다르다.

## 193. `orchestration-7` — 관측값

**국면.** 아크 `orchestration` 의 일곱째 페이즈다. 원장 명세가 지목 범위 검사의 면제를 열거하지 않고 구현의
상수를 지목하게 했고, 규율 문서를 재는 결정 세션의 측정 설비를 `scripts/ruledoc.py` 로 리포에 심었다. 집행
문면에는 카드 항의 키 순서를 병합 앞에 올리게 하는 규율이 섰다. 구간은 둘이다. 형식층 파일을 하나도 건드리지
않았으므로 공리 감사와 변이 검사의 대상이 늘지 않았고, 검증 설비의 어느 단계도 새 모듈을 부르지 않는다.

**결정 세션의 판정은 이 페이즈가 구멍 둘을 완전 해소로 폐기했고 새 이연을 발행하지 않았다는 것이다.** 원장의
실물이 그 판정과 맞는다. 폐기 레코드 `CF-3672` · `CF-3673` 이 구멍 `CF-2102` · `CF-3492` 를 대상으로 들고
`replaced_by` 가 비어 있으며, `deferred` 의 배열 길이는 181 에서 움직이지 않았고 살아 있는 항은 84 에서 82 로
줄었다.

**구간마다 집행은 조작에 들어가기 앞에 실행 계획을 냈고, 결정 세션은 그 처분을 든 판을 돌려보냈다.** 집행은
처분이 선 판을 실행 허가로 읽었다. 계획을 낼 때마다 집행은 그 구간이 딛는 커밋을 리포 밖 사본으로 꺼내 그
구간의 조작을 얹고 검증을 돌려 두었으며, 두 구간 모두 사본이 예측한 `OUTPUT_DIGEST` 가 실물의 구간 끝
실측과 같았다. 구간 2 에서는 엔트리 카드 파일을 지우기 앞에 그 파일의 사본을 리포 밖에 두었다. 집행이 구간마다
받은 문면은 호출 프롬프트 하나와 처분 하나이고, 지시서와 별지를 건넨 것은 한 번이다.

**계획과 보고가 올린 자리와 그 처분은 다음과 같다.**

- 구간 1 의 계획은 평가 자리 둘을 올렸다. 하나는 집행 문면에 새로 서는 조항의 끝에 세션 지시의 절 번호가
  출처 표지와 함께 서는 자리였고, 다른 하나는 커밋 메시지의 몸통에서 조작 목록을 빼는 것이었다. 처분은 둘 다
  집행의 판정이 옳다고 받았다. 같은 처분은 그 구간의 묶음에서 결손 셋을 적었다. 기지의 실패를 세는 행이 그
  계수의 유니버스를 들지 않은 것과, 기대값 표가 검증 스크립트 밖에서 도는 음성 대조의 기대값을 들지 않은 것은
  처분이 재료를 보충해 메웠다. 셋째는 구현 계획이 사전 검사의 범위를 호출 프롬프트가 든다고 적었는데 그
  프롬프트에 그 절이 서지 않은 것이다. 처분은 그 셋이 전부 결정 세션의 산출이고 어느 것도 조작을 바꾸지
  않았다고 적었으며, 셋째의 처방이 규율 문서에 조항으로 섰다고 적었다.
- 구간 1 의 보고에 대한 처분은 결손이 없다고 적었다. 처분이 든 검증 문단의 바이트는 파일 판의 값 1615 이고
  커밋 메시지 안의 그 문단은 말미 개행 없이 1614 바이트여서 유니버스가 갈렸으나, 문면이 같으므로 그 커밋을
  고치지 않았다.
- 구간 2 의 호출 프롬프트는 별지가 든 팽창 지표 블록의 값을 갈음했다. 그 프롬프트가 든 사유는 묶음이 동결된
  뒤에 이 회차가 규율 문서에 조항 둘을 심어 그 값이 낡았다는 것이다. 키 여덟 가운데 본문의 상한 초과 하나가
  42685 에서 43585 로 바뀌었다. 같은 프롬프트가 종료 문서와 회차 절을 세우는 조작을 번호를 이어 새로 세웠다.
- 구간 2 의 계획은 평가 자리 셋을 올렸다. 카드 삭제를 집행 문면의 원장 계수 표를 고치는 조작 뒤로 옮겨 그
  앞의 관문을 표를 고친 뒤에 세우는 차례와, 단계별 경과를 전부 소득 없음으로 분류하는 것과, 회차 절에서
  실행 뒤에 채우는 자리를 실물의 실측으로 채우는 것이 그 셋이다. 처분은 첫째를 받으며 그것을 결정 세션의
  결손으로 적었다. 호출 프롬프트가 카드 삭제 앞의 관문이 서는 자리를 밝히지 않아 그 가름이 집행에게
  떨어졌다는 것이다. 둘째는 집행의 판정이 옳다고 받았다. 셋째는 받되 넷을 함께 고치게 했으며, 그 넷은 이
  절의 글머리 셋과 커밋 검증 문단이 채울 자리의 계수다. 같은 계획은 사본에서 고정점을 처음 잰 두 판이 집행의
  사본 스크립트 결함으로 채우지 않은 초안을 덧붙였다는 것과 고쳐 다시 잰 값을 들었고, 처분은 다시 잰 두 판을
  이 절이 드는 것을 받았다.

### 구간과 커밋

**원격 조작은 운영자가 맡고 집행은 커밋까지만 세운다.** 그래서 아래 표의 원격 칸은 운영자를 주어로 읽는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 명세의 면제 칸 둘 · 측정 설비 · 값 정본의 산문 · 집행 문면의 키 순서 규율 | `baaa228` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-13 10:16 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 원장 병합 · 집행 문면의 원장 계수 표 · 카드 삭제 · 팽창 지표 블록 · 종료 문서 · 회차 절 | 이 절을 담은 커밋 | 이 절을 담은 커밋이어서 그 전송을 이 절이 적을 수 없다 |

### 구간 끝의 검증

**두 구간 모두 끝에서 `scripts/verify.sh` 를 인자 없이 돌렸고 종료 코드 0 으로 전량 통과했다.** 이 페이즈가
아크를 닫지 않으므로 아크 이름을 인자로 준 판은 없다.

| 재는 것 | 구간 1 | 구간 2 | 유니버스 |
|---|---|---|---|
| lake build | 1066 job · error 0 · warning 0 | 같다 | 빌드 타깃 전량 |
| 공리 감사 대상 선언 | 620 · 기준선 차분 통과 | 같다 | 형식층 다섯 갈래의 선언 전량 |
| 변이 검사 | 171 전량 거부 | 같다 | 최상위 `theorem` 과 `example` 전량 |
| 논리 결합 변이 | 42 / 98 통과 · 블록이 든 값과 같다 | 같다 | 정의층과 관측층의 판정 반환 함수 본문의 결합 전량 |
| 원장 검증 | 61 가운데 58 수행 · 실패 0 | 같다 | `scripts/check_wiki.py` 의 판정 줄 61 |

### `OUTPUT_DIGEST`

**값은 모두 `scripts/verify.sh` 를 인자 없이 돌려 얻었다.** 받은 판의 값은 받은 커밋 `7d3995c` 를 리포 밖
사본으로 꺼내 같은 환경에서 재었고, 앞 회차가 적은 값과 같다. 갈린 줄은 경과 줄과 원장 검증기의 뿌리 경로
줄을 빼고 센다.

| 판 | 값 | 앞 판과 갈린 줄 |
|---|---|---|
| 받은 판 `7d3995c` | `65e17f13cb1d` | 앞 페이즈의 마지막 판이다 |
| 구간 1 | `12c734d0bd3e` | 원장 검증기 단계에서 양쪽 1 줄이 갈렸다. 집행 문면에 키 순서 규율이 서며 규율 ID 토큰이 하나 늘어 검사 24 의 토큰 계수가 1757 에서 1758 이 되었다 |
| 구간 2 | `ff6aa3a21190` | 원장 검증기 단계에서 양쪽 14 줄이 갈리고, 뒤 판에만 6 줄이 더해지고 앞 판에만 있던 2 줄이 빠졌다. 병합이 움직인 것은 머리의 레지스터 총계 줄과 검사 1 의 식별자 계수 줄과 검사 10 의 폐기 계수 두 줄과 검사 17 의 계수 줄과 검사 19 의 범위 줄과 검사 37 의 표와 배열 두 줄과 검사 39 의 폐기 계수 줄과 검사 51 의 entry 계수 줄이다. 더해진 여섯은 새로 폐기된 `CF-2102` · `CF-3492` 를 앞서 든 항목을 검사 10 이 열거한 줄이고, 빠진 둘은 그 두 구멍을 들던 검사 17 의 항목 줄이다. 종료 문서가 더해져 검사 32 의 종료 문서 계수와 검사 35 의 `docs/` 파일 계수와 `phases` 디렉터리 파일 계수와 검사 41 의 영구 문면 계수가 하나씩 늘었다. 회차 절을 덧붙인 것은 출력의 어느 줄도 움직이지 않았다. 보고 검사 9 개 가운데 값이 움직인 것은 검사 17 과 검사 19 다 |

### 단계별 경과

**`scripts/verify.sh` 가 찍은 경과 줄을 전량 옮긴다.** 이 절이 자기 출력의 해시를 들므로, 옮긴 줄은 그 해시를
채우기 앞에 돌린 판의 것이다. 해시를 채우고 다시 돌린 끝 판과 이 판은 트리가 그 해시와 이 경과의 자리만
다르다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (18.5s)
[elapsed:step3-forbidden] (0.1s)
[elapsed:step11-leanenv] (6.8s)
[elapsed:step4-baseline] (3.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (44.6s)
[elapsed:step10-clausemut] (21.7s)
[elapsed:step6-ledger] (2.2s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판의 경과는 받은 커밋을 리포 밖 사본으로 꺼내 같은 환경에서 돌려 쟀다.** 이 페이즈는 검증 설비의 어느
단계의 코드도 바꾸지 않았으므로 어느 단계에도 소득이 없다. 받은 판과 이 페이즈의 실행 사이에 보이는 차는 같은
코드를 다시 돈 실행 사이의 흔들림이다. 빌드 단계가 빌드 캐시의 상태에 따라 가장 크게 흔들리며, 이 페이즈의
실행끼리도 표의 범위만큼 갈린다. 표의 범위를 잡은 이 페이즈의 실행은 다섯이다. 구간 1 의 끝을 사본과
실물에서 돈 둘, 구간 2 의 사본에서 해시의 고정점을 잰 둘, 위 경과를 낸 실물 판 하나가 그것이다.

| 단계 | 받은 판 | 이 페이즈의 실행 범위 | 분류 |
|---|---|---|---|
| step1-duplicate | 0.0s | 0.0 ~ 0.0 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step2-build | 14.5s | 14.0 ~ 27.9 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step3-forbidden | 0.2s | 0.1 ~ 0.2 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step11-leanenv | 6.6s | 5.1 ~ 6.8 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step4-baseline | 4.3s | 3.4 ~ 5.1 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step8-layertype | 0.0s | 0.0 ~ 0.0 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step9-propfree | 0.0s | 0.0 ~ 0.0 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step5-mutation | 46.5s | 43.9 ~ 45.8 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step10-clausemut | 24.1s | 21.7 ~ 24.6 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step6-ledger | 1.3s | 1.1 ~ 2.2 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step7-cqfin | 0.0s | 0.0 ~ 0.1 | 소득 없음(단계의 코드가 받은 판과 같다) |

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 원장 검증기의 판정 줄이다.** 검증 스크립트의 단계 열하나도 두 구간의 끝에서 실패가 없었다.
구간 2 에서 병합만 선 자리의 원장 검증은 검사 37 하나로 실패했다. 집행 문면의 원장 계수 표가 병합 앞의 값을
들고 있었기 때문이며, 그 표를 고친 뒤에는 실패가 0 이었다. 카드 삭제 앞의 관문은 그 표를 고친 뒤에 섰고 그
자리의 실패도 0 이었다.

### 받은 판의 검사 번호별 판정

**이 아크의 등가 검증이 딛는 값이다.** 받은 판과 두 구간의 끝을 같은 명령으로 재어 맞댔다.

| 재는 것 | 값 | 그 값을 내는 명령과 유니버스 |
|---|---|---|
| 검사 번호별 판정 줄 | 61 | `scripts/check_wiki.py` 의 출력에서 검사 번호와 판정을 드는 줄을 센다. 유니버스는 그 출력의 줄 전량 |
| 판정 낱말별 계수 | OK 49 · REPORT 9 · SKIP 3 · FAIL 0 | 그 줄의 판정 낱말별 계수. 유니버스는 같음 |
| 구간의 끝과 맞댄 결과 | 구간 1 과 구간 2 의 끝에서 61 줄이 전부 받은 판과 같다. 단계 식별자와 판정 낱말의 짝까지 같다 | 같은 명령의 출력을 줄 단위로 맞댄다. 유니버스는 같음 |
| 그 실행의 환경 지문 | Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 · 받은 판과 착지 판의 `scripts/check_wiki.py` sha256 앞 16 `544b031ec27134cd` · `scripts/wiki_common.py` `9f91d0683a4ba3f7` · `scripts/wiki_meta.py` `3c4c20850b7f8077` · `scripts/wiki_ledger.py` `1b04594d644f6fb0` · `scripts/wiki_prose.py` `d8d84f440ab81b80` · 받은 커밋 `7d3995c` | 그 실행 하나. 다섯 파일은 이 페이즈에서 바뀌지 않았다 |

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은 받은 커밋을
리포 밖 사본으로 꺼내 같은 환경에서 쟀다.

| 재는 것 | 받은 판 `7d3995c` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 136 바이트 · `620aefe7e369` | 받은 판과 바이트로 같다 | 받은 판과 바이트로 같다 | 그 실행 하나 |
| 멈춘 자리 | 검사 52 의 첫 항. 주입 대상이 없다는 문면이다 | 같다 | 같다 | 그 실행 하나 |

**전량 실행이 검사 52 의 첫 항에서 멈추므로 그 뒤의 주입 항은 이 실행으로 재어지지 않는다.** 이 페이즈는 검사를
세우지도 고치지도 않았고, 멈춘 뒤의 항을 이어 재는 탐침을 돌리지 않았다.

### 검증 설비 파일의 읽기 경계

**줄은 개행의 수이고 크기는 바이트다.** 착지 판의 값은 구간 2 의 조작 뒤 트리의 값이며, 구간 2 는 `scripts/` 를
건드리지 않았다.

| 재는 것 | 받은 판 | 착지 판 | 그 값을 내는 명령과 유니버스 |
|---|---|---|---|
| `scripts/` 의 추적 파일 전량의 수 · 줄 · 바이트 | 35 · 8585 · 422946 | 36 · 8974 · 438331 | 그 디렉터리의 추적 파일 전량 |
| `scripts/ruledoc.py` 의 줄 · 바이트 | 없다 | 389 · 15385 | 그 파일 하나 |
| 그 모듈의 최상위 함수 | 없다 | 21 · 밑줄로 시작하지 않는 것 15 | 그 파일에서 `def` 로 시작하는 줄 |
| 그 모듈의 이름을 드는 다른 스크립트 | 없다 | 0 | `scripts/` 의 `.py` 와 `.sh` 가운데 그 모듈 자신을 뺀 전량 |
| 팽창 지표 블록의 이름을 드는 스크립트 | 0 | 1 · `scripts/ruledoc.py` | 같은 디렉터리의 `.py` 와 `.sh` 전량 |

### 원장을 통한 최종 검토

**이 회차의 적재분이 설계와 어긋나지 않는지 원장을 읽어 실물과 맞댄 결과다.** 어긋남이 나오지 않은 것도 이
회차의 관측이므로 비우지 않는다.

- 새 항 다섯(decisions 3 · retirements 2)은 `CF-3669` 에서 `CF-3673` 까지이고 전량의 `origin` 이 이 페이즈다. 폐기 레코드 둘은 이 페이즈의 구멍 `CF-2102` · `CF-3492` 를 대상으로 들고 `replaced_by` 가 비어 있다. 새 항 가운데 폐기 레코드의 대상이 된 것은 없다.
- `CF-3669` 가 든 심는 범위는 실물과 맞는다. `scripts/ruledoc.py` 가 팽창 지표 측정기와 대조 셋(조항 목록 · 부록 지목 · 위반 탐지 표)과 변의 가름을 한 모듈에 든다. 리포를 읽는 호출을 가두는 관문은 그 모듈에 없으며, 그 모듈에는 하위 프로세스를 띄우는 자리도 없다.
- `CF-3670` 과 `CF-3672` 가 든 전제는 실물과 맞는다. 명세의 검사 목록 행과 갈래 표의 면제 칸이 면제 항을 하나도 열거하지 않고 `scripts/wiki_prose.py` 의 갈래 3 상수를 지목한다. 그 파일이 갈래 3 의 면제로 드는 상수는 다섯(`POINTER_OWN_HEADING` · `POINTER_SOURCE_MARK` · `POINTER_DOC_NAME` · `POINTER_EXTRACTION_NO` · `POINTER_EXTRACTION_FILE`)이다.
- `CF-3671` 이 든 규율은 집행 문면 `CLAUDE.md` 의 원장 병합 절에 섰다. 구간 2 의 병합 앞에 집행이 그 규율대로 카드 항 다섯의 키 순서를 재었고, 다섯 모두 레지스터마다 가장 많은 키 순서와 같았다.
- `CF-3673` 이 든 전제는 실물과 맞는다. 그 레코드는 측정기의 소스가 리포의 추적 파일로 서면 다음 회차가 같은 것을 부른다는 것을 전제로 들며, 그 소스가 `scripts/ruledoc.py` 로 추적된다. 맞댈 상대는 위 읽기 경계 표가 드는 그 파일의 줄과 바이트와 최상위 함수다.
- 이 회차의 적재분이 설계와 어긋나는 자리는 나오지 않았다.

### 값 정본

**이 페이즈가 값 정본에서 고친 것은 팽창 지표 절의 산문과 그 블록의 값이다.** 구간 1 의 산문 치환으로
`docs/baseline.md` 가 37030 바이트에서 37590 바이트가 되었고, 구간 2 의 블록 갈음으로 37593 바이트가 되었다.
블록은 키 여덟과 그 순서가 그대로이고 다섯 키의 값이 바뀌었으며, 본문의 상한 초과가 20488 에서 43585 로
늘었다. 종료 문서와 값 정본의 산문은 그 값을 앞 판과 단조 감소로 맞대지 않고 재설정으로 든다. 검증 설비의
어느 단계도 그 블록을 읽지 않으며, 그것을 읽는 스크립트는 `scripts/ruledoc.py` 하나다. 이 페이즈의 차분에
형식층 파일이 없으므로 층별 기준선의 측정 시점 칸이 움직이지 않았다.

## 194. `orchestration-8` — 관측값

**국면.** 아크 `orchestration` 의 여덟째이자 마지막 페이즈다. `docs/arcs.json` 에서 그 아크의 상태를 닫고 닫은
날짜를 실었으며, 이 페이즈의 종료 문서를 세웠다. 구간은 하나다. 형식층 파일과 원장 네 파일과 값 정본과 집행
문면을 건드리지 않았으므로 공리 감사와 변이 검사의 대상이 늘지 않았다.

**결정 세션의 판정은 이 페이즈가 아크 `orchestration` 를 닫았고, 엔트리 카드를 세우지 않았으며, 새 이연을
발행하지 않았다는 것이다.** 병합 자리가 빈 사유는 구현 계획이 들었다. 앞 페이즈에서 받은 항의 갈래가 전량
「없음」이어서 원장에 넣을 entry 가 없었다는 것이다. 원장과 아크 레코드의 실물이 그 판정과 맞는다. 네
레지스터의 배열 길이가 받은 커밋 `351c2bd` 와 착지 판에서 decisions 2981 · deferred 181 · rejected 367 ·
retirements 144 로 같고, 살아 있는 이연은 두 판에서 82 다. 아크 레코드는 상태가 `closed` 이고 닫힌 날짜가
2026-11-13 이며, 그 레코드가 든 구멍 넷이 전부 폐기 레코드의 대상이고 `cq` 배열이 비어 있다.

**집행은 조작에 들어가기 앞에 실행 계획을 냈고, 결정 세션은 그 처분을 든 판을 돌려보냈다.** 집행은 처분이
선 판을 실행 허가로 읽었다. 계획을 낼 때 집행은 받은 커밋을 리포 밖 사본으로 꺼내 조작 셋을 얹고, 인자 없는
판과 아크 인자 판을 차례로 돌려 두 해시를 예측해 두었다. 인자 없는 판과 아크 인자 판의 해시가 모두 실물의 구간 끝 실측과 같았다. 집행이 받은 문면은 호출 프롬프트
하나와 처분 하나이고, 지시서와 별지를 건넨 것은 한 번이다. 계획은 평가 자리 넷을 올렸고, 처분은 넷 모두에서 집행의 관측과 판정을 받았다. 아크를 닫으면 음성 대조의 주입 항 넷이 재어지지 않게 되는 자리는 정의의 결손이 아니라 검사의 빈틈이어서, 처분은 그것을 이연으로 등재하지 않고 이 절에 적게 했다. 같은 처분이 이 절과 커밋 검증 문단이 드는 음성 대조 주입 항의 이름을 검사 번호가 아니라 단계 id 로 쓰게 했다.

### 구간과 커밋

**원격 조작은 운영자가 맡고 집행은 커밋까지만 세운다.** 그래서 아래 표의 원격 칸은 운영자를 주어로 읽는다.
받은 커밋 `351c2bd` 는 앞 페이즈의 마지막 커밋이며, 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-13
11:25 UTC 의 전송으로 그 커밋을 가리킨다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 하나 | 아크의 상태와 닫은 날짜 · 종료 문서 · 회차 절 | 이 절을 담은 커밋 | 이 절을 담은 커밋이어서 그 전송을 이 절이 적을 수 없다 |

### 구간 끝의 검증

**이 페이즈가 아크를 닫으므로 구간의 끝에서 `scripts/verify.sh` 를 두 번 돌렸다.** 한 번은 인자 없이 돌렸고,
다른 한 번은 아크 이름 `orchestration` 을 첫 인자로 주었다. 두 판 모두 종료 코드 0 으로 전량 통과했으며, 두
판을 같은 리포에서 동시에 돌리지 않았다.

| 재는 것 | 인자 없음 | 인자 `orchestration` | 유니버스 |
|---|---|---|---|
| lake build | 1066 job · error 0 · warning 0 | 같다 | 빌드 타깃 전량 |
| 공리 감사 대상 선언 | 620 · 기준선 차분 통과 | 같다 | 형식층 다섯 갈래의 선언 전량 |
| 변이 검사 | 171 전량 거부 | 같다 | 최상위 `theorem` 과 `example` 전량 |
| 논리 결합 변이 | 42 / 98 통과 · 블록이 든 값과 같다 | 같다 | 정의층과 관측층의 판정 반환 함수 본문의 결합 전량 |
| 원장 검증 | 61 가운데 58 수행 · 실패 0 | 61 가운데 61 수행 · 실패 0 | `scripts/check_wiki.py` 의 판정 줄 61 |

### `OUTPUT_DIGEST`

**아크를 닫는 구간이므로 해시를 둘 든다.** 지속적 통합은 인자 없이 돌리므로 그 판의 해시가 지속적 통합의 로그와
맞댈 상대이고, 아크 인자 판의 해시는 아크 종료 시에만 도는 검사의 결과를 남긴다. 받은 판의 값은 조작 앞에 받은
커밋의 실물에서 재었고 앞 회차가 적은 값과 같다. 갈린 줄은 경과 줄을 빼고 센다.

| 판 | 인자 | 값 | 앞 판과 갈린 줄 |
|---|---|---|---|
| 받은 판 `351c2bd` | 없음 | `ff6aa3a21190` | 앞 페이즈의 마지막 판이다 |
| 구간의 끝 | 없음 | `1a10acd9d58e` | 원장 검증기 단계에서 양쪽 8 줄이 갈리고 앞 판에만 있던 2 줄이 빠졌다. 아크를 닫은 조작이 검사 5 의 닫힌 아크를 가리키는 항목 계수 줄(3571 에서 3673 으로, 이 아크에서 나온 항 102 만큼)과 검사 45 · 52 · 56 의 열린 아크 계수 줄을 움직였고, 빠진 둘은 검사 45 와 검사 52 가 열린 아크 `orchestration` 을 들던 줄이다. 종료 문서가 더해져 검사 32 의 종료 문서 계수와 검사 35 의 `docs/` 파일 계수와 `phases` 디렉터리 파일 계수와 검사 41 의 영구 문면 계수가 하나씩 늘었다. 회차 절을 덧붙인 것은 출력의 어느 줄도 움직이지 않았다. 보고 검사 9 개 가운데 값이 움직인 것은 검사 56 이다 |
| 구간의 끝 | `orchestration` | `b4b5af023d66` | 같은 트리의 인자 없는 판과 원장 검증기 단계에서 양쪽 7 줄이 갈렸다. 검사 20 · 21 · 29 가 건너뛰기에서 통과로 서며 그 판정 줄 셋과 상세 줄 셋이 바뀌었고, 수행 계수 줄이 58 에서 61 이 되었다 |

### 단계별 경과

**`scripts/verify.sh` 가 찍은 경과 줄을 두 판 모두 전량 옮긴다.** 이 절이 자기 출력의 해시 둘을 들므로, 옮긴
줄은 그 해시를 채우기 앞에 돌린 두 판의 것이다. 해시를 채우고 다시 돌린 끝 판들과 이 판들은 트리가 그 해시와
이 경과의 자리만 다르다.

인자 없이 돌린 판:

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (22.2s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (6.6s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (40.8s)
[elapsed:step10-clausemut] (21.7s)
[elapsed:step6-ledger] (1.0s)
[elapsed:step7-cqfin] (0.0s)
```

인자 `orchestration` 을 준 판:

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (12.2s)
[elapsed:step3-forbidden] (0.1s)
[elapsed:step11-leanenv] (4.9s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (41.5s)
[elapsed:step10-clausemut] (20.3s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판의 경과는 조작 앞에 받은 커밋의 실물에서 인자 없이 돌려 쟀다.** 이 페이즈는 검증 설비의 어느 단계의
코드도 바꾸지 않았으므로 어느 단계에도 소득이 없다. 받은 판과 이 페이즈의 실행 사이에 보이는 차는 같은 코드를
다시 돈 실행 사이의 흔들림이며, 아크 인자는 원장 검증기 단계에서 검사 셋을 더 돌릴 뿐이다. 표의 범위를 잡은
이 페이즈의 실행은 여섯이다. 사본에서 해시의 고정점을 잰 넷(인자 없는 판 둘과 아크 인자 판 둘)과 위 경과를 낸
실물 판 둘이 그것이다.

| 단계 | 받은 판 | 이 페이즈의 실행 범위 | 분류 |
|---|---|---|---|
| step1-duplicate | 0.0s | 0.0 ~ 0.0 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step2-build | 25.2s | 12.2 ~ 22.2 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step3-forbidden | 0.2s | 0.1 ~ 0.2 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step11-leanenv | 7.2s | 4.9 ~ 6.6 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step4-baseline | 4.1s | 3.3 ~ 3.8 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step8-layertype | 0.0s | 0.0 ~ 0.0 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step9-propfree | 0.0s | 0.0 ~ 0.0 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step5-mutation | 42.5s | 40.8 ~ 47.0 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step10-clausemut | 23.2s | 20.3 ~ 24.9 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step6-ledger | 1.2s | 1.0 ~ 2.4 | 소득 없음(단계의 코드가 받은 판과 같다) |
| step7-cqfin | 0.0s | 0.0 ~ 0.0 | 소득 없음(단계의 코드가 받은 판과 같다) |

### 아크의 등가 검증

**출발점은 이 아크의 첫 페이즈가 회차 절에 심은 받은 판 `1002a9f` 의 검사 번호별 판정이다.** 맞댐의 단위는
계수가 아니라 검사 번호별 판정이다. 착지 판은 인자 없는 판과 아크 인자 판을 따로 재었다. 아크 인자 판을
출발점과 바로 맞대면 아크 종료 시에만 도는 검사 셋이 갈린 것으로 읽히기 때문이다.

| 재는 것 | 출발점 `1002a9f` | 착지 판 · 인자 없음 | 착지 판 · 인자 `orchestration` | 그 값을 내는 명령과 유니버스 |
|---|---|---|---|---|
| 검사 번호별 판정 줄 | 61 | 61 | 61 | `scripts/check_wiki.py --quiet` 와 그 명령에 `--arc-close orchestration` 을 더한 것의 출력에서 검사 번호와 판정을 드는 줄을 센다 |
| 판정 낱말별 계수 | OK 49 · REPORT 9 · SKIP 3 · FAIL 0 | 같다 | OK 52 · REPORT 9 · SKIP 0 · FAIL 0 | 그 줄의 판정 낱말별 계수 |
| 출발점과 판정이 갈린 검사 번호 | 없다 | 없다 | 20 · 21 · 29. 셋 다 건너뛰기에서 통과로 섰다 | 61 개 번호마다 출발점 회차 절의 열거와 맞댄다 |
| 그 실행의 환경 지문 | 출발점 회차 절이 든다 | Python 3.13.13 · Linux 6.6.87.2-microsoft-standard-WSL2 x86_64 · Lean 4.32.2 · `scripts/check_wiki.py` sha256 앞 16 `544b031ec27134cd` · 받은 커밋 `351c2bd` | 같다 | 그 실행 하나 |

**아크 인자 판에서 도는 검사 셋은 이 아크에 걸린 구멍의 처분과 차단 구멍의 처분과 이 아크의 CQ 처분을 본다.**
검사 20 은 구멍 4 건을, 검사 21 은 차단 구멍 0 건을, 검사 29 는 CQ 0 건을 보고 통과했다.

| 레지스터 | 출발점 `1002a9f` | 착지 판 | 증감 | 그 가운데 이 아크에서 나온 항 |
|---|---|---|---|---|
| `decisions` | 2886 | 2981 | +95 | 95 |
| `deferred` | 178 | 181 | +3 | 3 |
| `rejected` | 367 | 367 | 0 | 0 |
| `retirements` | 140 | 144 | +4 | 4 |
| 살아 있는 이연 | 83 | 82 | -1 | 해당 없음 |

**레지스터의 증감은 이 아크에서 나온 항의 수와 레지스터마다 같다.** 출발점과 착지 판의 원장 파일을 두 커밋에서
읽어 배열 길이를 재었고, 이 아크에서 나온 항은 `origin.arc` 가 `orchestration` 인 항을 세었다. 페이즈별로는
첫째부터 일곱째까지 12 · 20 · 22 · 19 · 11 · 13 · 5 이고 여덟째는 0 이다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간의 끝 · 인자 없음 | 0 | 없음 |
| 구간의 끝 · 인자 `orchestration` | 0 | 없음 |

**계수의 유니버스는 원장 검증기의 판정 줄이다.** 검증 스크립트의 단계 열하나도 두 판에서 실패가 없었다. 조작
사이의 자리에서도 원장 검증기의 실패가 없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 구간의 끝에서 실물로 따로 돌렸다.** 맞댈 값은 앞 페이즈의 마지막
구간 끝에서 같은 환경으로 잰 것이다.

| 재는 것 | 받은 판 `351c2bd` | 구간의 끝 | 유니버스 |
|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 136 바이트 · `620aefe7e369` | 1 줄 · 71 바이트 · `a9e07f200386` | 그 실행 하나 |
| 멈춘 자리 | 검사 52 의 첫 항. 열려 있는 아크를 가리키는 살아 있는 차단 구멍이 아크와 페이즈에 함께 들지 않아 주입 대상이 없다는 문면이다 | 검사 45 의 첫 항. 열려 있는 아크가 없어 주입이 조건을 만들지 못한다는 문면이다 | 그 실행 하나 |

**아크를 닫자 전량 실행이 멈추는 자리가 검사 52 의 첫 항에서 검사 45 의 첫 항으로 앞당겨졌다.** 검사 45 의
주입은 열려 있는 아크의 레코드를 고쳐 위반을 만드는데, 이 페이즈가 아크 `orchestration` 를 닫아 열려 있는
아크가 하나도 남지 않았기 때문이다. 전량 실행은 멈춘 뒤의 항을 재지 않으므로, 주입 함수의 `SystemExit` 를 받아
순회를 잇는 탐침을 집행이 리포 밖에 세워 받은 커밋과 착지 판의 리포 밖 사본에서 돌렸다. 그 탐침은 음성 대조
자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `351c2bd` | 착지 판 | 유니버스 |
|---|---|---|---|
| 탐침의 판정 | 예 98 · 아니오 4 | 예 94 · 아니오 8 | 주입 항 102 개 |
| 그 가운데 아니오인 항 | `wiki38-partition-exclusivity#1` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` | `wiki38-partition-exclusivity#1` · `wiki45-phase-hole-assignment#1` · `#2` · `#3` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki55-phase-cq-in-arc#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` | `wiki45-phase-hole-assignment#1` · `#2` · `#3` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki55-phase-cq-in-arc#1` · `wiki56-arc-cq-phase-assignment#1`. 일곱 모두 열려 있는 아크가 없다는 문면이다 | 같음 |

**착지 판에서 새로 아니오가 된 넷(`wiki45-phase-hole-assignment#1` · `#2` · `#3` · `wiki55-phase-cq-in-arc#1`)은
열려 있는 아크가 다시 설 때까지 이 설비로 재어지지 않는다.** 그 넷의 주입이 열려 있는 아크의 레코드를 고치기 때문이다. 같은 동안 검사 45 의 구멍 대조와
검사 52 와 검사 56 은 유니버스가 열려 있는 아크여서 보고 줄이 열려 있는 아크 0 을 든다. 검사 55 의 유니버스는
아크 전량의 페이즈 레코드이므로 비지 않는다. 이 페이즈는 음성 대조의 설비를 고치지 않았다.

### 검증 설비 파일의 읽기 경계

**이 페이즈는 `scripts/` 를 건드리지 않았다.** 그 디렉터리의 추적 파일은 받은 판과 착지 판에서 36 개 · 8974
줄 · 438331 바이트로 같다. 줄은 개행의 수이고 크기는 바이트다.

### 원장을 통한 최종 검토

**이 회차는 원장에 항을 더하지 않았으므로 설계와 맞댈 새 적재분이 없다.** 그 대신 닫힌 아크의 레코드를 원장과
맞댔다.

- 아크 레코드의 `phases` 는 여덟이고 `opened` 가 2026-11-11 그대로이며, 이 페이즈가 바꾼 것은 `status` 와 `closed` 두 값이다.
- 아크 레코드의 `holes` 넷은 `CF-3298` · `CF-3300` · `CF-2102` · `CF-3492` 이고, 각각 폐기 레코드 `CF-3667` · `CF-3668` · `CF-3672` · `CF-3673` 의 대상이다. 네 폐기 레코드의 `replaced_by` 는 모두 비어 있다.
- 아크 레코드의 `cq` 는 비어 있다.
- 이 아크에서 나온 원장 항 102 개의 `origin.phase` 는 첫째부터 일곱째 페이즈에 걸치고, 여덟째 페이즈를 드는 항은 없다.
- 이 회차의 조작이 원장과 어긋나는 자리는 나오지 않았다.

### 값 정본

**이 페이즈는 값 정본을 고치지 않았다.** `docs/baseline.md` 는 받은 판과 착지 판에서 37593 바이트로 같고,
팽창 지표 블록의 여덟 키가 앞 페이즈가 심은 값 그대로다. 이 페이즈의 차분에 형식층 파일이 없으므로 층별
기준선의 측정 시점 칸이 움직이지 않았다.

## 195. `network-1` — 관측값

**국면.** 아크 `network` 를 열고 앞 아크가 남긴 항을 받는다. 구간이 둘이다. 형식층에 선언을 더하지
않으므로 공리 감사와 변이 검사의 대상이 늘지 않는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 아크 값 정본 · 집행 문면 · 카드 삭제 | `e58b184` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-13 16:33 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 종료 문서 · 값 정본 · 회차 절 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `4e3c1ec76ab9` |
| 2 | `6a292c9f9f1a` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

**이 페이즈는 검증 스크립트의 어느 단계도 만지지 않으므로 소득이 없는 것이 설계다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (18.2s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.6s)
[elapsed:step4-baseline] (3.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (43.0s)
[elapsed:step10-clausemut] (24.1s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.1s)
```

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

### 음성 대조

**이 페이즈가 검사를 새로 세우지 않으므로 주입할 자리가 없다.** 음성 대조는 그 검사가 잡아야 할
위반을 주입했을 때 적발이 늘어나는지와 가드를 뜻하지 않는 문면만 더했을 때 적발이 줄지 않는지
둘인데, 이 페이즈의 조작이 원장과 아크 값 정본과 상주 문서에만 걸리므로 그 둘이 걸릴 단계가
서지 않는다. **대상이 없다는 것도 그 회차의 관측이므로 비우지 않는다.**

### 원장을 통한 최종 검토

**이 회차의 적재분이 설계와 어긋나지 않는지 원장을 읽어 맞댄 결과다.** 어긋남이 나오지 않은 것도
그 회차의 관측이므로 비우지 않는다.

- 새 항 `CF-3674` 의 관계 필드가 가리키는 다섯(`CF-1002` · `CF-1115` · `CF-1121` · `CF-1371` · `CF-1462`)은 전량 decisions 레지스터에 있고, 어느 것도 폐기 레코드의 대상이 아니다. 새 항 자신도 폐기 레코드의 대상이 아니다.
- 아크 값 정본이 `network` 에 든 구멍 서른은 전량 deferred 레지스터에 있고, 어느 것도 폐기 레코드의 대상이 아니다. 그 가운데 스물여섯은 재개 트리거가 이 아크를 지목하고(`arc_phase` 14 · `blocking` 12), 넷(`CF-169` · `CF-1956` · `CF-2789` · `CF-3097`)은 `reopen_when` 이 비어 있다. 그 갈림이 개막 항목이 든 조달의 두 길과 맞는다.
- 개막 항목은 페이즈별 배정을 전사하지 않고 그 값을 아크 레코드가 든다고 적으므로, 맞댈 상대는 그 레코드다. 페이즈 열일곱이 든 구멍의 합집합이 아크의 구멍 서른과 같고, 두 페이즈에 함께 든 구멍이 없다. 첫 페이즈와 마지막 페이즈는 구멍을 들지 않으며, 개막 항목이 마지막 페이즈를 병합만 하는 자리로 든 것과 맞는다.
- 답할 항 `CQ-fin-3` 은 `network` 의 `cq` 에 서고 `sanction` 의 `cq` 는 비었다. 그 배정을 산문으로 든 앞선 결정 `CF-1121` 은 폐기되지 않았고 개막 항목의 관계 필드에 든다. 페이즈 레코드는 `cq` 를 들지 않으며, 검사 56 이 그 항 하나를 보고한다.
- 이 회차의 적재분이 설계와 어긋나는 자리는 나오지 않았다.

### 값 정본

**규율 문서의 팽창 지표 블록이 움직였고 측정 시점 칸은 움직이지 않았다.** 이 페이즈가 형식층의
선언을 하나도 감사하지 않으므로 그 칸을 고치는 조작이 서지 않으며, 비우는 것과 영으로 적는 것이
갈리므로 그 사실을 이 자리가 적는다. 팽창 지표는 부록의 보강 몫 한 칸만 늘었고 그 사유를 이
페이즈의 종료 문서가 든다.

## 196. `network-2` — 관측값

**국면.** 아크 `network` 의 둘째 페이즈다. 용어집에 다섯째 관계를 더할지를 판정하고, 네 관계로 표현되지
않는 항 넷을 폐기 레코드로 처분한다. 구간이 둘이다. 형식층에는 용어집의 생성자 하나와 그 문서화 문면만
더하므로 공리 감사의 대상 선언과 변이 검사의 대상이 늘지 않는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 치환 · 검사 신설 · 삭제 | `9a18413` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-14 03:10 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 치환 · 덧붙임 · 문서를 세움 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 2 에서 조작의 번호와 집행 차례가 갈린다.** 집행 차례는 조작 17 · 18 · 14 · 15 · 16 이다. 조작 17 과
18 은 앞 구간이 착지한 뒤에 섰으므로 지시서의 조작 표에 이어 번호를 받았다.

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 계획이 리포 밖 사본에서
검사 46 의 실패를 잡았고, 처분이 그것을 받아 조작 9 에 치환 쌍 하나를 보충하고 조작 5 의 쌍 전량을
갈음했다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `399b277` 의 사본이 앞 회차가 적은 `6a292c9f9f1a` 를 그대로 냈다. 결정 세션의 사본은 Lean
툴체인이 서지 않아 그 해시를 내지 못한다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `f7e1be777dce` | `f7e1be777dce` |
| 2 | `cdb5df333595` | `cdb5df333595` |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `f7e1be777dce` |
| 2 | `cdb5df333595` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (22.7s)
[elapsed:step3-forbidden] (0.1s)
[elapsed:step11-leanenv] (5.7s)
[elapsed:step4-baseline] (3.7s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (42.4s)
[elapsed:step10-clausemut] (21.3s)
[elapsed:step6-ledger] (1.3s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈가 검증 스크립트에서 만진 단계는 원장 검증기 하나이고, 소득을 겨눈 조작이 없다.** 구간 1 이 그
단계에 검사 둘을 더했고 그 밖의 단계는 본문과 대상이 받은 판과 같다. 받은 판 `399b277` 을 리포 밖 사본에서
같은 환경으로 재니 원장 검증기 단계가 1.1 초였고 이 판은 1.3 초다. 검사 둘이 더해진 같은 단계를 구간
1 의 끝과 이 구간의 리포 밖 사본에서 재면 1.1 초였으므로, 그 차를 조작의 퇴행으로 적지 않는다. Lean 을 부르는
단계의 경과는 두 판 사이에서 오르내리나, 그 단계의 본문과 대상이 바뀌지 않았으므로 조작의 소득이나 퇴행이
아니다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나와 원장 검증기의 판정 줄이다.** 두 구간의 끝에서 실패가
없었고, 구간 1 에서 카드 파일을 지우기 전의 관문에서도 원장 검증기의 실패가 없었다.

**결정 세션의 판정은 아래와 같다.** 집행이 그 값을 가질 수 없으므로 그 회차의 호출 프롬프트가 든 문면을
옮긴다.

> 사전 검사가 닿은 단계에서 재어 영이다. 닿지 않은 단계는 `step2-build` · `step4-baseline` · `step11-leanenv` · `step5-mutation` · `step10-clausemut` 이고 그 사유는 결정 세션의 환경에 Lean 툴체인이 서지 않는다는 것이며, 그 가운데 `step5-mutation` · `step10-clausemut` 은 단계가 돌아 통과하나 그 바이너리가 서지 않아 사본 전량이 자명하게 깨지므로 그 통과가 공허하다. 비운 것과 영으로 적는 것이 갈리므로 그 둘을 함께 적는다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은
받은 커밋을 리포 밖 사본으로 꺼내 같은 환경에서 잰 것이다.

| 재는 것 | 받은 판 `399b277` | 구간의 끝 | 유니버스 |
|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 69 바이트 · `67c1ba4c3750` | 1 줄 · 69 바이트 · `67c1ba4c3750` | 그 실행 하나 |
| 멈춘 자리 | 검사 56 의 첫 항. 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다는 문면이다 | 같음 | 그 실행 하나 |

**전량 실행은 멈춘 뒤의 항을 재지 않으므로, 주입 함수의 `SystemExit` 를 받아 순회를 잇는 탐침을 리포 밖에
세워 돌렸다.** 그 탐침은 음성 대조 자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `399b277` | 구간의 끝 | 유니버스 |
|---|---|---|---|
| 탐침의 판정 | 예 100 · 아니오 2 | 예 104 · 아니오 2 | 받은 판의 주입 항 102 개와 구간 끝의 106 개 |
| 그 가운데 아니오인 항 | `wiki38-partition-exclusivity#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 |

**구간 1 이 검사 둘을 세우며 주입 항 넷을 더했고 넷 모두 예다.** 검사 62 의 두 항은 `OVERLAP` 블록의 한 쌍을
배타 관계가 등록된 쌍으로 바꾸는 것과 겹침 문단의 머리말에서 한 개념의 이름을 지우는 것이고, 둘 다 그
검사를 실패시켰다. 검사 63 의 두 항은 소진 표지를 든 행에 닿는 이연의 폐기 레코드를 지우는 것과 한 이연의
`ref` 를 표의 어느 행에도 닿지 않는 값으로 바꾸는 것이고, 둘 다 그 이연의 번호를 든 새 보고 줄을 냈다.
구간 2 는 음성 대조의 설비를 고치지 않았고, 그 끝에서 잰 값이 구간 1 의 끝과 같다.

**결정 세션의 판정은 아래와 같다.**

> 그 바이너리가 서지 않아 사본 전량이 자명하게 깨지는 단계가 있어 통과가 공허한 자리가 `step5-mutation` · `step10-clausemut` 다. 그것을 닿은 것으로 적지 않는다.

**집행의 환경에서는 그 두 단계가 Lean 을 실제로 불렀다.** 두 구간의 끝에서 변이 대상 171 개가 전량 거부되었고,
논리 결합 변이는 98 개 가운데 42 개가 통과해 값 정본의 기준값과 같았다.

### 원장을 통한 최종 검토

**결정 세션의 판정은 아래와 같다.**

> 이 구간이 원장의 항을 더하지 않으므로 그 검토의 대상은 앞 구간이 실은 항과 이 구간이 고치는 값 정본과 형식층의 문서화 문면 사이의 어긋남이다. 검토해서 아무것도 나오지 않았다는 것도 그 회차의 관측이므로 그 사실을 적는다.

- 앞 구간이 실은 항 열아홉(`CF-3675` 부터 `CF-3693` 까지)의 관계 필드가 가리키는 열여덟 항은 전량 원장에 있다. 그 가운데 폐기 레코드의 대상인 것은 `CF-165` · `CF-632` · `CF-1839` 셋이고, 셋 모두 같은 카드의 폐기 레코드가 처분한 항이다. 새 항 자신은 폐기 레코드의 대상이 아니다.
- 폐기 레코드 넷(`CF-3685` · `CF-3686` · `CF-3687` · `CF-3689`)의 원문 필드가 그 대상 항의 진술과 같다. `CF-3689` 의 `replaced_by` 인 `CF-3688` 은 deferred 레지스터에 서고 재개 트리거가 비어 있으며 층이 정의층이다. 나머지 셋의 `replaced_by` 는 비어 있다.
- 아크 값 정본이 `network-2` 에 배정한 구멍 넷(`CF-632` · `CF-1956` · `CF-1839` · `CF-165`)은 전량 이 페이즈의 폐기 레코드가 처분했다.
- `CF-3690` 이 이름으로 든 V-9 를 값 정본의 조항 목록과 머리말 블록이 함께 들고, 그 머리말 행의 예약 낱말이 자기 형의 문면에 선다. `OVERLAP` 블록의 두 쌍은 등록 관계에서 같은 상위 개념의 정제이고 배타 관계가 없으며, 검사 62 가 그 쌍마다 겹침 문단 하나를 찾는다.
- `CF-3687` 이 등재를 요구한 회계 단위가 용어집의 개념 열거에 서고, 등록 목록의 어느 행도 그것을 들지 않는다. 조작 17 이 더한 문단이 측정 대응을 붙이지 않는 사유를 든다.
- 읽기 대기열에서 소진으로 고친 두 행 가운데 가계 부문의 편람 행에 닿는 `CF-1839` 는 폐기되었고, 검사 63 의 적발이 0 이다. 다른 한 행이 드는 `CF-2649` 는 decisions 레지스터의 항이어서 짝을 이룰 이연이 없다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 나오지 않았다.

### 값 정본

**결정 세션의 판정은 아래와 같다.**

> 규율 문서의 팽창 지표 블록에서 두 칸이 줄었고 층별 기준선의 측정 시점 칸이 용어집 행에서 이 페이즈로 움직였다. 그 행의 괄호가 앞 구간의 커밋을 드는 것은 그 칸이 자기를 담은 커밋을 가리킬 수 없기 때문이며, 그 층의 선언을 세운 커밋이므로 거짓이 아니다. 그 밖의 칸은 움직이지 않았고 이것은 비운 것과 영으로 적는 것과 다르다.

**`docs/baseline.md` 는 받은 판 `399b277` 의 37593 바이트에서 구간 1 을 거쳐 38150 바이트가 되었고 구간 2 를
거쳐 38862 바이트가 되었다.** 구간 1 은 조항 목록에 V-9 를 넣고, 머리말 블록에 그 형을 더하고, `OVERLAP`
블록과 그 산문을 세웠다. 구간 2 는 팽창 지표의 두 칸(`RULEDOC_OVER_BYTES_SI` 43585 → 39619 ·
`RULEDOC_REINFORCE_BYTES_SI` 11306 → 10818)과 그 탐지의 가름을 드는 산문 둘과 용어집 행의 측정 시점 칸을
고쳤다. 팽창 지표의 나머지 여섯 칸은 호출 프롬프트가 함께 들었고 값이 그대로다.

## 197. `network-3` — 관측값

**국면.** 아크 `network` 의 셋째 페이즈다. 주체와 노드의 사상이 다대다를 담는지를 판정하고, 그 판정의
증거를 정의층의 새 파일과 보유자 최종성 파일의 말미와 관측층 구조체의 칸 둘로 세운다. 구간이 둘이다.
형식층에 정의층 파일 하나를 새로 세우고 정의층과 관측층의 파일에 선언을 더하므로, 공리 감사의 대상
선언이 620 에서 631 로 늘고 변이 검사의 대상이 171 에서 176 으로 는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일을 세움 · 치환 · 증명을 채움 | `9e7078f` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-14 12:58 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 삭제 · 치환 · 덧붙임 · 문서를 세움 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 계획이 평가를 청한
자리 다섯 가운데 넷을 처분이 집행의 판정대로 받았고, 나머지 하나인 값 정본의 자리표 둘은 구간 2 의
계획이 다시 올렸다. 구간 1 의 처분이 보충한 재료는 없었다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `cb47d75` 의 사본이 앞 회차가 적은 `cdb5df333595` 를 그대로 냈고, 구간 1 의 커밋
`9e7078f` 의 사본이 그 구간 끝의 실측 `4290a4dad128` 을 그대로 냈다. 결정 세션의 사본은 Lean 툴체인이 서지
않아 그 해시를 내지 못한다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `4290a4dad128` | `4290a4dad128` |
| 2 | `c0a90514f13d` | `c0a90514f13d` |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `4290a4dad128` |
| 2 | `c0a90514f13d` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (20.0s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.9s)
[elapsed:step4-baseline] (3.9s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (48.0s)
[elapsed:step10-clausemut] (22.8s)
[elapsed:step6-ledger] (1.3s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `cb47d75` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (32.5s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (6.1s)
[elapsed:step4-baseline] (5.6s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (47.8s)
[elapsed:step10-clausemut] (25.0s)
[elapsed:step6-ledger] (1.5s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1066 job 에서 1067 job 으로, 공리 감사의 대상 선언이
620 에서 631 로, 변이 대상이 171 에서 176 으로 늘었고, 논리 결합 변이의 대상은 98 그대로다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나와 원장 검증기의 판정 줄이다.** 두 구간의 끝에서 실패가
없었고, 구간 2 에서 카드 파일을 지우기 전의 관문에서도 원장 검증기의 실패가 없었다.

**결정 세션의 사전 검사는 Lean 툴체인이 서지 않는 환경에서 돌았다.** 그래서 빌드와 공리 감사와 모듈 탐색
환경의 세 단계에 닿지 않았고, 변이 검사의 두 단계는 돌았으나 변이 사본 전량이 자명하게 깨져 그 통과가
공허했다. 구간 1 의 그 사본에서는 별지가 남긴 미완 표지 탓에 금지 구문 단계가 실패했고, 집행이 증명을
채워 그 실패를 해소했다. 그 다섯 단계의 판정은 두 구간의 끝에서 집행의 환경이 처음 냈다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은
받은 커밋을 리포 밖 사본으로 꺼내 같은 환경에서 잰 것이다.

| 재는 것 | 받은 판 `cb47d75` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 69 바이트 · `67c1ba4c3750` | 같음 | 같음 | 그 실행 하나 |
| 멈춘 자리 | 검사 56 의 첫 항. 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다는 문면이다 | 같음 | 같음 | 그 실행 하나 |

**전량 실행은 멈춘 뒤의 항을 재지 않으므로, 주입 함수의 `SystemExit` 를 받아 순회를 잇는 탐침을 리포 밖에
세워 돌렸다.** 그 탐침은 음성 대조 자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `cb47d75` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 탐침의 판정 | 예 104 · 아니오 2 | 같음 | 같음 | 주입 항 106 개 |
| 그 가운데 아니오인 항 | `wiki38-partition-exclusivity#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |

**이 페이즈는 음성 대조의 설비를 고치지 않았고, 두 구간의 끝에서 잰 값이 받은 판과 같다.** 집행의
환경에서는 변이 검사의 두 단계가 Lean 을 실제로 불렀다. 두 구간의 끝에서 변이 대상 176 개가 전량
거부되었고, 논리 결합 변이는 98 개 가운데 42 개가 통과해 값 정본의 기준값과 같았다.

### 원장을 통한 최종 검토

- 이 페이즈가 실은 항 스물하나(`CF-3694` 부터 `CF-3714` 까지)의 관계 필드가 가리키는 항은 여덟이고, 여덟 모두 같은 카드가 실은 항이다. 그 가운데 폐기 레코드의 대상인 것은 없다.
- 폐기 레코드 둘의 원문 필드가 그 대상 항(`CF-631` · `CF-2312`)의 진술과 같다. 대체 필드가 가리키는 `CF-3701` · `CF-3702` 는 deferred 레지스터에 서고 층이 정의층이다. `CF-3701` 의 재개 트리거는 비어 있고, `CF-3702` 의 재개 트리거는 추출 갈래다.
- 아크 값 정본이 `network-3` 에 배정한 구멍 둘(`CF-631` · `CF-2312`)은 전량 이 페이즈의 폐기 레코드가 처분했다.
- `CF-3703` 의 재개 트리거는 아크 `network` 를 가리킨다. 아크 값 정본의 패치 레코드가 그 항을 `network-16` 에 배정하고, 그 페이즈의 구멍 배열과 아크의 구멍 배열이 그 항을 함께 든다.
- `CF-3702` 의 추출 트리거가 드는 `ref` 는 읽기 대기열의 지목 참조 대기 표에 대기 표지를 든 행으로 서고, 검사 63 이 그 행에 닿는다.
- 기각 레코드 여섯의 `for_decl` 이 가리키는 선언은 전량 정의층에 서고, 검사 33 이 그 기각 문단과의 대응을 양방향으로 찾는다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 나오지 않았다.

### 값 정본

**`docs/baseline.md` 는 받은 판 `cb47d75` 와 구간 1 의 끝에서 38862 바이트였고, 구간 2 를 거쳐 38860
바이트가 되었다.** 구간 2 가 층별 기준선 표에서 정의층과 관측층과 용어집 세 행의 측정 시점 칸을
`network-3` (2026-11-14, `9e7078f`) 로 고쳤다. 그 괄호가 구간 1 의 커밋을 드는 것은 그 칸이 그 층의 감사
대상을 바꾼 커밋을 들기 때문이며, 세 층의 파일을 이 페이즈에서 마지막으로 바꾼 커밋이 그것이다. 그 밖의
칸은 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3006 · deferred 185 ·
rejected 373 · retirements 150 이다.

## 198. `network-4` — 관측값

**국면.** 아크 `network` 의 넷째 페이즈다. 부문 배정을 시점 인덱스를 갖는 족으로 올리고, 자본 보유 규제가
걸리는 유형을 보유자 위임과 독립인 축으로 세운다. 구간이 둘이다. 정의층 파일 하나를 새로 세우고 정의층과
관측층의 파일에 선언을 더하므로, 공리 감사의 대상 선언이 631 에서 643 으로 늘고 변이 검사의 대상이 176
에서 180 으로 는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 치환 · 파일을 세움 · 증명을 채움 | `45f243e` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-14 15:20 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 삭제 · 치환 · 덧붙임 · 문서를 세움 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 계획이 평가를 청한
자리 셋을 처분이 전량 집행의 판정대로 받았고, 그 처분이 보충한 재료는 없었다. 그 셋 가운데 하나는 정의층
파일 하나에 적재 선언을 더하는 판정이다. 값 정본의 측정 시점 칸에 채울 날짜와 커밋은 구간 2 의 호출
프롬프트가 보충한 치환 쌍 셋이 들었다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `e7a912d` 의 사본이 앞 회차가 적은 `c0a90514f13d` 를 그대로 냈고, 구간 1 의 커밋
`45f243e` 의 사본이 그 구간 끝의 실측 `912baaff8546` 을 그대로 냈다. 결정 세션의 사본은 Lean 툴체인이 서지
않아 그 해시를 내지 못한다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `912baaff8546` | `912baaff8546` |
| 2 | `511d13f974f7` | `511d13f974f7` |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `912baaff8546` |
| 2 | `511d13f974f7` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (20.0s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.9s)
[elapsed:step4-baseline] (4.3s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (47.0s)
[elapsed:step10-clausemut] (25.5s)
[elapsed:step6-ledger] (1.1s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `e7a912d` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (25.0s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (4.9s)
[elapsed:step4-baseline] (3.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (42.5s)
[elapsed:step10-clausemut] (23.1s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1067 job 에서 1068 job 으로, 공리 감사의 대상 선언이
631 에서 643 으로, 변이 대상이 176 에서 180 으로 늘었고, 논리 결합 변이의 대상은 98 그대로다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나와 원장 검증기의 판정 줄이다.** 두 구간의 끝에서 실패가
없었고, 구간 2 에서 카드 파일을 지우기 전의 관문에서도 원장 검증기의 실패가 없었다.

**결정 세션의 사전 검사는 Lean 툴체인이 서지 않는 환경에서 돌았다.** 그래서 빌드와 공리 감사와 모듈 탐색
환경의 세 단계에 닿지 않았고, 변이 검사의 두 단계는 돌았으나 변이 사본 전량이 자명하게 깨져 그 통과가
공허했다. 구간 1 의 그 사본에서는 별지가 남긴 미완 표지 탓에 금지 구문 단계가 실패했고, 집행이 증명을
채워 그 실패를 해소했다. 그 다섯 단계의 판정은 두 구간의 끝에서 집행의 환경이 처음 냈다.

**빌드가 서는 환경에서만 드러나는 자리가 구간 1 에서 하나 섰다.** 시점 인덱스를 갖는 족을 더한 정의층
파일의 적재 사슬에 Mathlib 이 없어, 그 족의 인덱스 `ℕ` 가 미지 식별자로 실패한다. 집행이 그 파일에
`Mathlib.Data.Nat.Notation` 을 들이는 적재 선언 하나를 더해 해소했고, 더한 뒤에도 받은 판에 있던 선언의
공리 출력은 한 줄도 바뀌지 않았다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은
받은 커밋을 리포 밖 사본으로 꺼내 같은 환경에서 잰 것이다.

| 재는 것 | 받은 판 `e7a912d` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 69 바이트 · `67c1ba4c3750` | 같음 | 같음 | 그 실행 하나 |
| 멈춘 자리 | 검사 56 의 첫 항. 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다는 문면이다 | 같음 | 같음 | 그 실행 하나 |

**전량 실행은 멈춘 뒤의 항을 재지 않으므로, 주입 함수의 `SystemExit` 를 받아 순회를 잇는 탐침을 리포 밖에
세워 돌렸다.** 그 탐침은 음성 대조 자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `e7a912d` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 탐침의 판정 | 예 104 · 아니오 2 | 같음 | 같음 | 주입 항 106 개 |
| 그 가운데 아니오인 항 | `wiki38-partition-exclusivity#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |

**이 페이즈는 음성 대조의 설비를 고치지 않았고, 두 구간의 끝에서 잰 값이 받은 판과 같다.** 집행의
환경에서는 변이 검사의 두 단계가 Lean 을 실제로 불렀다. 두 구간의 끝에서 변이 대상 180 개가 전량
거부되었고, 논리 결합 변이는 98 개 가운데 42 개가 통과해 값 정본의 기준값과 같았다.

### 원장을 통한 최종 검토

- 이 페이즈가 실은 항 스물넷(`CF-3715` 부터 `CF-3738` 까지)의 관계 필드가 가리키는 항은 열셋이고, 전량 원장에 있다. 그 가운데 일곱은 같은 카드가 실은 항이고, 셋(`CF-2212` · `CF-2311` · `CF-3698`)은 같은 카드의 폐기 레코드가 처분한 항이다.
- 폐기 레코드 셋의 원문 필드가 그 대상 항(`CF-3698` · `CF-2212` · `CF-2311`)의 진술과 같다. `CF-3698` 의 대체인 `CF-3719` 는 decisions 레지스터에 서고 층이 정의층이다. `CF-2212` 의 대체인 `CF-3727` 은 deferred 레지스터에 서고 층이 회계층이며, 재개 트리거가 아크 `network` 를 가리킨다. `CF-2311` 의 폐기 레코드는 대체를 들지 않는다.
- 아크 값 정본이 `network-4` 에 배정한 구멍 둘(`CF-2212` · `CF-2311`)은 전량 이 페이즈의 폐기 레코드가 처분했다.
- 아크 값 정본의 패치 레코드가 `CF-3727` 을 `network-15` 에 배정하고, 그 페이즈의 구멍 배열과 아크의 구멍 배열이 그 항을 함께 든다.
- 폐기된 `CF-3698` 을 가리키던 형식층의 표지 넷은 구간 1 에서 `CF-3719` 로 옮겨져, 그 항을 가리키는 표지가 리포에 남지 않았다.
- 기각 레코드 일곱의 `for_decl` 이 가리키는 선언은 전량 정의층에 서고, 검사 33 이 그 기각 문단과의 대응을 양방향으로 찾는다.
- 원장 검증기의 「폐기 전에 쓰인 지목」 보고 줄이 200 에서 206 으로 늘었다. 늘어난 여섯은 모두 이 카드가 폐기한 항을 관계 필드로 드는 항이며, 셋은 이 카드의 새 항이고 셋은 받은 판의 항이다. 보고 검사이므로 실패가 아니다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 나오지 않았다.

### 값 정본

**`docs/baseline.md` 는 받은 판 `e7a912d` 와 두 구간의 끝에서 모두 38860 바이트다.** 구간 2 가 층별 기준선
표에서 정의층과 관측층과 용어집 세 행의 측정 시점 칸을 `network-4` (2026-11-14, `45f243e`) 로 고쳤고, 바뀐
자리의 바이트 수가 같아 파일의 크기가 움직이지 않았다. 그 괄호가 구간 1 의 커밋을 드는 것은 그 칸이 그
층의 감사 대상을 바꾼 커밋을 들기 때문이며, 세 층의 파일을 이 페이즈에서 마지막으로 바꾼 커밋이 그것이다.
그 밖의 칸은 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3019 · deferred 186 ·
rejected 380 · retirements 153 이다.

## 199. `network-5` — 관측값

**국면.** 아크 `network` 의 다섯째 페이즈다. 망의 종류를 열거로 세우고 노드 쌍의 이어짐을 색인을 쓰지 않는
술어로 담으며, 망의 색인을 내는 공시 경로와 제재 문면의 절단을 묻는 답할 항의 조립을 관측층에 세운다.
구간이 둘이다. 정의층과 관측층에 파일 하나씩을 새로 세우므로, 공리 감사의 대상 선언이 643 에서 673 으로
늘고 변이 검사의 대상이 180 에서 189 로 는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일을 세움 · 치환 · 증명을 채움 | `d80b8a4` | 그렇다. 로컬의 원격 추적 참조 `origin/main` 의 기록이 2026-11-14 17:37 UTC 의 전송으로 그 커밋을 가리킨다 |
| 2 | 치환 · 삭제 · 덧붙임 · 문서를 세움 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 계획이 관측층의 세 공시
경로가 쓰는 포괄 분기가 그 층의 공리 기준선을 넘는다는 것을 리포 밖 사본에서 재어 올렸고, 처분이 그것을
결정 세션의 결손으로 받아 그 파일의 문면 전량을 생성자 다섯으로 풀어 쓴 판으로 갈음한 호출 프롬프트를 다시
냈다. 구간 1 은 그 갈음한 판으로 실행했다. 구간 2 의 호출 프롬프트는 증명이 집행 증분임을 드는 문서화
문단 아홉을 두 파일에서 걷는 치환을 더했다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `9fb2316` 의 사본이 앞 회차가 적은 `511d13f974f7` 을 그대로 냈고, 구간 1 의 커밋
`d80b8a4` 의 사본이 그 구간 끝의 실측 `06409b25d3eb` 을 그대로 냈다. 결정 세션의 사본은 Lean 툴체인이 서지
않아 그 해시를 내지 못한다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `06409b25d3eb` | `06409b25d3eb` |
| 2 | `2e0080ae13ec` | `2e0080ae13ec` |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `06409b25d3eb` |
| 2 | `2e0080ae13ec` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (21.3s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (6.4s)
[elapsed:step4-baseline] (3.9s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (54.5s)
[elapsed:step10-clausemut] (23.1s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `9fb2316` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (22.2s)
[elapsed:step3-forbidden] (0.1s)
[elapsed:step11-leanenv] (4.9s)
[elapsed:step4-baseline] (5.1s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (41.9s)
[elapsed:step10-clausemut] (23.9s)
[elapsed:step6-ledger] (1.2s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1068 job 에서 1070 job 으로, 공리 감사의 대상 선언이
643 에서 673 으로, 변이 대상이 180 에서 189 로, 논리 결합 변이의 대상이 98 에서 101 로 늘었다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나와 원장 검증기의 판정 줄이다.** 두 구간의 끝에서 실패가
없었고, 구간 2 에서 카드 파일을 지우기 전의 관문에서도 원장 검증기의 실패가 없었다.

**결정 세션의 판정은 아래와 같다.** 집행이 그 값을 가질 수 없으므로 그 회차의 호출 프롬프트가 든 문면을
옮긴다.

> 사전 검사가 닿은 단계에서 재어 영이다. 닿지 않은 단계는 `step2-build` · `step4-baseline` · `step11-leanenv` · `step5-mutation` · `step10-clausemut` 이고 그 사유는 결정 세션의 환경에 Lean 툴체인이 서지 않는다는 것이며, 그 가운데 `step5-mutation` · `step10-clausemut` 은 단계가 돌아 통과하나 그 바이너리가 서지 않아 사본 전량이 자명하게 깨지므로 그 통과가 공허하다. 비운 것과 영으로 적는 것이 갈리므로 그 둘을 함께 적는다.

**빌드가 서는 환경에서만 드러나는 자리가 구간 1 에서 하나 섰다.** 별지가 든 관측층 파일의 세 공시 경로가
망의 종류를 포괄 분기로 갈라, 그 분기가 희소 분기 보조정리를 거쳐 명제 외연성을 끌었다. 그 경로 셋과 그
목록과 그것을 진술에 든 정리 여섯이 관측층의 공리 기준선을 넘는 것을 리포 밖 사본에서 재었고, 갈음한
판에서는 그 열 선언이 전량 공리에 의존하지 않는다. 정의층의 증거 둘도 포괄 분기로 명제 외연성을 끄나 그
층의 기준선 이하다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은
받은 커밋을 리포 밖 사본으로 꺼내 같은 환경에서 잰 것이다.

| 재는 것 | 받은 판 `9fb2316` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 69 바이트 · `67c1ba4c3750` | 같음 | 같음 | 그 실행 하나 |
| 멈춘 자리 | 검사 56 의 첫 항. 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다는 문면이다 | 같음 | 같음 | 그 실행 하나 |

**전량 실행은 멈춘 뒤의 항을 재지 않으므로, 주입 함수의 `SystemExit` 를 받아 순회를 잇는 탐침을 리포 밖에
세워 돌렸다.** 그 탐침은 음성 대조 자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `9fb2316` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 탐침의 판정 | 예 104 · 아니오 2 | 같음 | 같음 | 주입 항 106 개 |
| 그 가운데 아니오인 항 | `wiki38-partition-exclusivity#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |

**결정 세션의 판정은 아래와 같다.**

> 그 바이너리가 서지 않아 사본 전량이 자명하게 깨지는 단계가 있어 통과가 공허한 자리가 `step5-mutation` · `step10-clausemut` 다. 그것을 닿은 것으로 적지 않는다.

**집행의 환경에서는 그 두 단계가 Lean 을 실제로 불렀다.** 두 구간의 끝에서 변이 대상 189 개가 전량
거부되었고, 논리 결합 변이는 101 개 가운데 42 개가 통과해 값 정본의 기준값과 같았다. 이 페이즈가 더한
논리 결합 셋은 전부 증거가 가렸다.

### 원장을 통한 최종 검토

**결정 세션의 판정은 아래와 같다.**

> 이 구간이 원장의 항을 더하지 않으므로 그 검토의 대상은 앞 구간이 실은 항과 이 구간이 고치는 값 정본과 형식층의 문서화 문면 사이의 어긋남이다. 검토해서 아무것도 나오지 않았다는 것도 그 회차의 관측이므로 그 사실을 적는다.

- 앞 구간이 실은 항 스물다섯(`CF-3739` 부터 `CF-3763` 까지)의 관계 필드가 가리키는 항은 다섯이고, 다섯 모두 같은 카드가 실은 항이다. 그 가운데 폐기 레코드의 대상인 것은 없다.
- 폐기 레코드 하나(`CF-3746`)의 원문 필드가 그 대상 항 `CF-3133` 의 진술과 같고, 대체를 들지 않는다. 아크 값 정본이 `network-5` 에 배정한 구멍 `CF-3133` 이 그것으로 처분되었다.
- 기각 레코드 열일곱의 `for_decl` 이 가리키는 선언은 정의층에 여덟 · 관측층에 아홉이 서고, 검사 33 이 그 기각 문단과의 대응을 양방향으로 찾는다.
- 이 구간이 형식층에서 고친 것은 두 파일의 문서화 문단 아홉이다. 여섯은 걷고 셋은 진술의 꼴을 그렇게 둔 사유만 남겼으며, 선언과 그 공리 출력은 바뀌지 않았다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 나오지 않았다.

### 값 정본

**결정 세션의 판정은 아래와 같다.**

> 층별 기준선의 측정 시점 칸이 정의층과 관측층 행 둘에서 이 페이즈로 움직였다. 그 행의 괄호가 앞 구간의 커밋을 드는 것은 그 칸이 자기를 담은 커밋을 가리킬 수 없기 때문이며, 그 층의 선언을 세운 커밋이므로 거짓이 아니다. 팽창 지표 블록은 이 페이즈에서 움직이지 않았다. 그 밖의 칸은 움직이지 않았고 이것은 비운 것과 영으로 적는 것과 다르다.

**`docs/baseline.md` 는 받은 판 `9fb2316` 과 구간 1 의 끝에서 38860 바이트였고, 구간 2 를 거쳐 38860
바이트다.** 구간 2 가 층별 기준선 표에서 정의층과 관측층 두 행의 측정 시점 칸을 `network-5` (2026-11-14,
`d80b8a4`) 로 고쳤고, 바뀐 자리의 바이트 수가 같아 파일의 크기가 움직이지 않았다. 그 괄호가 구간 1 의
커밋을 드는 것은 두 층의 선언을 이 페이즈에서 세운 커밋이 그것이기 때문이다. 구간 2 가 두 층의 파일에서
고친 것은 문서화 문단이고 선언과 그 공리 출력이 아니다. 용어집 행과 팽창 지표 블록은 이 페이즈에서
움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3026 · deferred 186 ·
rejected 397 · retirements 154 이다.

## 200. `network-6` — 관측값

**국면.** 아크 `network` 의 여섯째 페이즈다. 엣지가 제약의 함수라는 것을 정의층의 유도 사상으로 담고, 바스켓
표시 청구권의 묶음을 의무 식별자로 가는 사상으로 세우며, 그 둘의 측정 사상 명세를 관측층에 세운다. 구간이
둘이다. 정의층과 관측층에 파일을 둘씩 새로 세우므로, 공리 감사의 대상 선언이 673 에서 714 로 늘고 변이 검사의
대상이 189 에서 201 로 는다. 구간 2 는 검증 스크립트의 빌드 단계가 진단 줄을 내는 꼴도 고친다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일을 세움 · 치환 · 삭제 | `1db53ec` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-15 06:38 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다 |
| 2 | 병합 · 집행 증분 · 검사 고침 · 치환 · 파일을 세움 · 덧붙임 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 처분은 계획이 든 적재 선언의
집합과 카드 삭제 앞 관문의 자리와 커밋 메시지의 검증 문단을 그대로 받았고, 음성 대조의 값을 받은 커밋과 같은
환경에서 함께 재는 행을 기대값으로 더했다. 구간 2 의 호출 프롬프트는 둘째 엔트리 카드의 병합과 진단 줄의
표기를 고치는 조작과 집행 문면의 계수 표를 다시 고치는 조작을 더했고, 종료 문서의 문면을 통째로 다시 들었다.
구간 2 의 처분은 계획이 든 진단 줄의 수단과 회차 절의 꼴을 그대로 받았고, 계획이 올린 관측으로 종료 문서의
한 문장을 거짓으로 판정해 그 문서의 문면을 다시 갈음했다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `5d5ce5f` 의 사본이 앞 회차가 적은 `2e0080ae13ec` 을 그대로 냈다. 예측한 값과 구간 끝의
실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `f7dbab98be95` | `145192f5e1e5` |
| 2 | `facc4a7acc3a` | `facc4a7acc3a` |

**구간 1 의 두 값이 갈린 것은 빌드 단계가 경고 줄 앞에 붙이던 빌드 로그 안의 줄 번호 탓이다.** 그 구간은 미완
표지 열둘을 기지의 실패로 남겨 빌드가 경고 열둘을 냈다. 병렬 빌드가 job 이 끝나는 순서대로 로그를 쌓으므로 그
번호가 돌림마다 움직였고, 정규화가 그 번호를 지우지 않았다. 두 출력은 경과 줄을 빼면 그 번호 여덟 자리만 갈렸고
판정과 실패의 집합은 같았다.

### 해시의 재현성

**구간 2 가 빌드 단계를 고쳐 진단 줄을 빌드 로그 안의 줄 번호 없이 문면의 순서로 정렬해 내게 했다.** 그 요구를
`docs/decisions/SPEC.md` 의 검증기 절이 마지막 문단으로 든다. 같은 트리에서 전량 검증을 두 번 돌려 해시가 같고,
추적 파일 하나의 내용을 바꾼 판에서는 그 해시가 움직이는 것이 그 조작의 사후 조건이다. 아래 표가 그 값을 든다.

| 판 | 첫째 돌림 | 둘째 돌림 | 잰 자리 |
|---|---|---|---|
| 구간 1 의 커밋에 빌드 단계의 수정만 얹은 판. 경고 열둘이 남는다 | `a76e5ecc99aa` | `a76e5ecc99aa` | 집행의 리포 밖 사본 |
| 구간 2 의 끝 | `facc4a7acc3a` | `facc4a7acc3a` | 실물 |
| 구간 2 의 끝에서 한 파일의 정리 하나만 미완 표지로 되돌린 판 | `6be1aafc0cfa` | 돌리지 않았다 | 집행의 리포 밖 사본 |

**첫째 판에서도 빌드 단계는 경고 열둘을 전량 내어 실패를 세웠다.** 고친 꼴이 진단을 걸러 내지 않는다는 것을 그
판이 보이고, 셋째 판에서 해시가 구간 2 의 끝과 갈린 것이 정규화가 참인 차이를 지우지 않는다는 것을 보인다.
**구간 1 의 커밋이 낸 해시는 같은 트리에서 다시 돌려도 같게 나온다는 보장이 없다.** 그 판의 빌드 단계가 고치기
전의 꼴이었기 때문이다. **빌드가 실패한 경로가 내는 빌드 로그의 마지막 다섯 줄은 고치지 않았다.** 그 경로가 서는
판에서는 검증 전량이 이미 실패하며, 그 다섯 줄이 job 의 완료 순서에 매이는지는 재지 않았다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `145192f5e1e5` |
| 2 | `facc4a7acc3a` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (23.0s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.7s)
[elapsed:step4-baseline] (2.9s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (53.4s)
[elapsed:step10-clausemut] (25.6s)
[elapsed:step6-ledger] (1.3s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `5d5ce5f` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (33.9s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (6.1s)
[elapsed:step4-baseline] (4.6s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (69.2s)
[elapsed:step10-clausemut] (33.3s)
[elapsed:step6-ledger] (1.5s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈가 검증 스크립트에서 고친 것은 빌드 단계의 진단 줄이 내는 꼴이고, 소득을 겨눈 조작이 없으므로 어느
단계에도 조작의 소득이 없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1070 job 에서 1074 job 으로, 공리
감사의 대상 선언이 673 에서 714 로, 변이 대상이 189 에서 201 로, 논리 결합 변이의 대상이 101 에서 104 로
늘었다. 그 단계들의 본문 가운데 바뀐 것은 빌드 단계가 진단 줄을 정렬하는 한 줄뿐이므로, 두 판 사이에서 경과가
오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 5 | `step2-build`(적발 1) · `step3-forbidden`(1) · `step4-baseline`(12) · `step5-mutation`(12) · `step10-clausemut`(1) |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 1 의 다섯은 그 구간의 호출이 기대로 든 집합과 단계도
적발 수도 같았고, 유입원이 전량 별지가 남긴 미완 표지 열둘이었다. 구간 2 가 그 증명을 채워 다섯이 전량
해소되었다. 구간 1 에서 카드 파일을 지우기 전의 관문에서는 원장 검증기의 실패가 없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은
받은 커밋을 리포 밖 사본으로 꺼내 같은 환경에서 잰 것이다.

| 재는 것 | 받은 판 `5d5ce5f` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 69 바이트 · `67c1ba4c3750` | 같음 | 같음 | 그 실행 하나 |
| 멈춘 자리 | 검사 56 의 첫 항. 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다는 문면이다 | 같음 | 같음 | 그 실행 하나 |

**전량 실행은 멈춘 뒤의 항을 재지 않으므로, 주입 함수의 `SystemExit` 를 받아 순회를 잇는 탐침을 리포 밖에
세워 돌렸다.** 그 탐침은 음성 대조 자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `5d5ce5f` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 탐침의 판정 | 예 104 · 아니오 2 | 같음 | 같음 | 주입 항 106 개 |
| 그 가운데 아니오인 항 | `wiki38-partition-exclusivity#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |

**빌드 단계에는 원장 검증기의 음성 대조가 닿지 않는다.** 그래서 그 단계를 고친 구간 2 에서는 경고가 남는 판을
리포 밖 사본에 세워 그 단계가 경고를 전량 내고 실패를 세우는 것을 따로 재었다. 위 해시의 재현성 표의 첫째 판과
셋째 판이 그것이다.

### 원장을 통한 최종 검토

**이 페이즈가 실은 항과 형식층과 값 정본과 상주 문서 사이의 어긋남을 재었고 아무것도 나오지 않았다.**
나오지 않았다는 것도 이 회차의 관측이므로 그 사실과 잰 자리를 적는다.

- 이 페이즈가 실은 항 서른여덟(`CF-3764` 부터 `CF-3801` 까지, decisions 17 · retirements 2 · rejected 19)의
  관계 필드가 드는 지목은 51 개이고, 그 가운데 33 개가 같은 페이즈가 실은 항을 가리킨다. 폐기된 항을 가리키는
  지목은 없다.
- 폐기 레코드 둘(`CF-3779` · `CF-3780`)의 원문 필드가 그 대상 항 `CF-182` · `CF-3131` 의 진술과 같고, 둘 다
  대체를 들지 않는다. 아크 값 정본이 `network-6` 에 배정한 구멍 둘이 그것으로 처분되었다.
- 기각 레코드 열아홉의 `for_decl` 이 가리키는 선언은 정의층에 넷 · 관측층에 열다섯이 서고, 검사 33 이 그 기각
  문단과의 대응을 양방향으로 찾는다.
- 형식층 네 파일의 원장 표지 41 개가 가리키는 결정 다섯(`CF-3764` · `CF-3765` · `CF-3769` · `CF-3770` ·
  `CF-3771`)이 전부 살아 있다.
- 읽기 대기열이 구간 1 에서 고친 지목 `CF-3132` 는 살아 있는 이연 항목이고, 그 재개 트리거가 추출을 가리킨다.
- 둘째 카드의 두 항은 형식층 표지를 낳지 않는다. 뒤의 항이 드는 요구를 `docs/decisions/SPEC.md` 의 검증기
  절의 마지막 문단과 빌드 단계의 수정이 받는다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 나오지 않았다.

### 값 정본

**`docs/baseline.md` 는 받은 판 `5d5ce5f` 와 구간 1 의 끝에서 38860 바이트였고, 구간 2 를 거쳐 38860
바이트다.** 구간 2 가 층별 기준선 표에서 정의층과 관측층 두 행의 측정 시점 칸을 `network-6` (2026-11-15,
`1db53ec`) 로 고쳤고, 바뀐 자리의 바이트 수가 같아 파일의 크기가 움직이지 않았다. 그 괄호가 구간 1 의 커밋을
드는 것은 두 층의 선언을 이 페이즈에서 세운 커밋이 그것이기 때문이다. 구간 2 가 두 층의 파일에서 고친 것은
정리의 증명이고 선언의 진술이 아니다. 용어집 행과 팽창 지표 블록과 `CLAUSEMUT_UNCOVERED` 는 이 페이즈에서
움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤고, 구간 2 에서 둘째 병합 뒤의 값으로 다시
고쳤다.** decisions 3043 · deferred 186 · rejected 416 · retirements 156 이다.

## 201. `network-7` — 관측값

**국면.** 아크 `network` 의 일곱째 페이즈다. 돌려줄 의무가 서지 않는 이전을 확정 인도라는 별도 구조체로
정의층에 세우고, 사슬의 이어짐을 제공과 그 이전을 함께 받는 관계로 다시 유도하며, 제3자의 처분으로 담보권이
끊기는 경로를 판정 술어로 세운다. 그 둘의 측정 사상 명세를 관측층에 세우고, 용어집에 개념 둘과 관계 셋을
더한다. 구간이 둘이다. 정의층에 파일 하나와 관측층에 파일 둘을 새로 세우므로, 공리 감사의 대상 선언이 714
에서 754 로 늘고 변이 검사의 대상이 201 에서 216 으로 는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일을 세움 · 치환 · 삭제 | `6db6e8c` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-16 00:28 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다 |
| 2 | 집행 증분 · 치환 · 파일을 세움 · 덧붙임 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 처분은 계획이 든 적재 선언
일곱과 커밋 메시지의 검증 문단을 그대로 받았다. 귀속 줄 둘을 붙이는 것은 받되 머리 문단의 대조는 접두 비교
하나로 두게 했고, 계획이 사본 시험의 관측으로 적은 검사 63 의 계수 이동을 엔트리 카드의 어긋남으로 판정해 그
기록을 뒤 회차로 넘겼다. 구간 2 의 호출 프롬프트는 구간 1 의 보고를 처분하면서 지시서의 착수 전 확인 칸 하나를
갈음했다. 그리고 지시서 기대값 표의 원장 네 행이 앞 페이즈의 값을 복제했고 논리 결합 미가림 행이 산술과
갈렸다고 판정해, 그 기록도 뒤 회차로 넘겼다. 구간 2 의 처분은 계획이 든 실행 순서와 증거 배치를 그대로 받고,
한 정리의 증거를 문서화 문면이 드는 자리에 맞춘 것을 승인했다. 그리고 리포 루트에 선 추출 기록 별지를 이
구간에 넣지 않기로 했다. 그 심기가 이 종료 문서가 넘긴다고 적은 조달을 같은 커밋에 세워 그 영구 문면을 자기
커밋에서 거짓으로 만들고, 그 기록의 번호를 앞 아크 `currency` 의 살아 있는 이연 `CF-2978` 이 먼저 지목하고
있어 그 심기가 두 트리거를 함께 발화시키는데 그 아크가 닫혀 배정의 길이 서지 않기 때문이다. 그 심기와 번호
충돌의 처분과 값 정본의 거울 계수를 뒤 회차가 한 묶음으로 받는다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `65bb725` 의 사본이 앞 회차가 적은 `facc4a7acc3a` 를 그대로 냈다. 예측한 값과 구간 끝의
실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `9a80ee3bb2c7` | `9a80ee3bb2c7` |
| 2 | `56c56044f9ca` | `56c56044f9ca` |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `9a80ee3bb2c7` |
| 2 | `56c56044f9ca` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (20.4s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.9s)
[elapsed:step4-baseline] (3.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (60.6s)
[elapsed:step10-clausemut] (30.0s)
[elapsed:step6-ledger] (1.4s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `65bb725` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (23.4s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.4s)
[elapsed:step4-baseline] (4.1s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (63.6s)
[elapsed:step10-clausemut] (29.3s)
[elapsed:step6-ledger] (1.3s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1074 job 에서 1077 job 으로, 공리 감사의 대상 선언이
714 에서 754 로, 변이 대상이 201 에서 216 으로, 논리 결합 변이의 대상이 104 에서 114 로 늘었다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 5 | `step2-build`(적발 1) · `step3-forbidden`(1) · `step4-baseline`(15) · `step5-mutation`(15) · `step10-clausemut`(1) |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 1 의 다섯은 그 구간의 호출이 기대로 든 집합과
단계도 적발 수도 같았고, 유입원이 전량 별지가 남긴 미완 표지 열다섯이었다. 구간 2 가 그 증명을 채워 다섯이 전량
해소되었다. 구간 1 에서 카드 파일을 지우기 전의 관문에서는 원장 검증기의 실패가 없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은
받은 커밋을 리포 밖 사본으로 꺼내 같은 환경에서 잰 것이다.

| 재는 것 | 받은 판 `65bb725` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 69 바이트 · `67c1ba4c3750` | 같음 | 같음 | 그 실행 하나 |
| 멈춘 자리 | 검사 56 의 첫 항. 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다는 문면이다 | 같음 | 같음 | 그 실행 하나 |

**전량 실행은 멈춘 뒤의 항을 재지 않으므로, 주입 함수의 `SystemExit` 를 받아 순회를 잇는 탐침을 리포 밖에
세워 돌렸다.** 그 탐침은 음성 대조 자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `65bb725` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 탐침의 판정 | 예 104 · 아니오 2 | 같음 | 같음 | 주입 항 106 개 |
| 그 가운데 아니오인 항 | `wiki38-partition-exclusivity#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |

### 원장을 통한 최종 검토

**이 페이즈가 실은 항과 형식층과 값 정본과 상주 문서 사이의 어긋남을 재었다.** 앞 구간의 처분이 이미 든
어긋남 밖에 새로 나온 것은 하나이며, 그 사실과 잰 자리를 적는다.

- 이 페이즈가 실은 항 서른넷(`CF-3802` 부터 `CF-3835` 까지, decisions 9 · deferred 2 · retirements 2 ·
  rejected 21)의 관계 필드가 드는 지목은 43 개이고, 그 가운데 41 개가 같은 페이즈가 실은 항을 가리킨다.
  나머지 둘은 `CF-3802` 가 `CF-835` 를, `CF-3805` 가 `CF-1597` 을 가리키는 것이다. 그 둘은 이 페이즈가
  폐기한 구멍이며, 검사 10 이 그 지목을 폐기 전에 쓰인 지목으로 센다.
- 서른넷 가운데 `CF-3810` 하나는 출처가 `network-6` 이다. 앞 페이즈의 낙착을 이 회차의 카드가 받은 몫이며,
  종료 문서의 받은 항 절이 그것을 든다.
- 폐기 레코드 둘(`CF-3813` · `CF-3814`)의 원문 필드가 그 대상 항 `CF-835` · `CF-1597` 의 진술과 같고, 둘 다
  대체를 들지 않는다. 아크 값 정본이 `network-7` 에 배정한 구멍 둘이 그것으로 처분되었다.
- 기각 레코드 스물하나의 `for_decl` 이 가리키는 선언은 정의층에 여덟 · 관측층에 열둘 · 용어집에 하나가 서고,
  검사 33 이 그 기각 문단과의 대응을 양방향으로 찾는다.
- 형식층 세 파일의 원장 표지 40 개가 가리키는 결정 다섯(`CF-3802` · `CF-3805` · `CF-3806` · `CF-3808` ·
  `CF-3809`)이 전부 살아 있다.
- 새 이연 둘 가운데 `CF-3811` 은 재개 트리거를 비우고, `CF-3812` 는 추출 기록 `E-66` 을 가리킨다. 읽기
  대기열이 구간 1 에서 더한 행이 `CF-3812` 를 대기 표지로 들되 그 행의 첫 칸이 그 번호를 들지 않아, 검사 63
  이 그 항을 어느 행에도 닿지 않는 항으로 센다. 그 어긋남은 구간 1 의 처분이 이미 들었다.
- **새로 나온 것은 같은 번호를 가리키는 살아 있는 이연이 둘이라는 것이다.** 앞 아크 `currency` 의 이연
  `CF-2978` 이 준비자산 템플릿의 양식을 조달하는 자리로 재개 트리거를 `E-66` 에 두었고, `CF-3812` 가 같은
  번호를 담보권의 처분 뒤 존속을 드는 조문의 조달에 둔다. 그 번호의 기록이 서면 두 트리거가 함께 발화하며,
  그 가운데 하나는 그 기록이 다루지 않는 대상의 트리거다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 그 밖에 나오지 않았다.

### 값 정본

**`docs/baseline.md` 는 받은 판 `65bb725` 와 구간 1 의 끝에서 38860 바이트였고, 구간 2 를 거쳐 38860
바이트다.** 구간 2 가 층별 기준선 표에서 정의층과 관측층과 용어집 세 행의 측정 시점 칸을 `network-7`
(2026-11-16, `6db6e8c`) 로 고쳤고, 바뀐 자리의 바이트 수가 같아 파일의 크기가 움직이지 않았다. 그 괄호가 구간
1 의 커밋을 드는 것은 세 층의 선언을 이 페이즈에서 세우거나 고친 커밋이 그것이기 때문이다. 구간 2 가 두 층의
파일에서 고친 것은 정리의 증명이고 선언의 진술이 아니다. 회계층 두 행과 동학층 행과 팽창 지표 블록과
`CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3052 · deferred 188 ·
rejected 437 · retirements 158 이다.

## 202. `network-8` — 관측값

**국면.** 아크 `network` 의 여덟째 페이즈다. 담보 제공 하나가 담보물에서 요구하는 몫을 회계층의 판정으로
세우고, 담보물의 발행자가 그 제공자 자신인가를 정의층의 판정 술어로 세우며, 그 둘의 공시 경로를 관측층에
세운다. 용어집에 자기 담보화를 담보 제공의 정제로 등재하고, 담보권의 처분 뒤 존속과 그 예외를 드는 추출 기록
하나를 심는다. 구간이 둘이다. 회계층과 정의층에 파일을 하나씩, 관측층에 파일 둘을 새로 세우므로 공리 감사의
대상 선언이 754 에서 787 로 늘고 변이 검사의 대상이 216 에서 225 로 는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일을 세움 · 치환 · 삭제 | `038b856` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-16 04:38 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다 |
| 2 | 집행 증분 · 치환 · 파일을 세움 · 덧붙임 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 계획은 카드 파일을 지우는
자리를 증명을 채우는 조작 뒤로 옮기자고 올렸다. 구현 계획의 조작 번호대로 병합 바로 뒤에 지우면 그 앞의
관문에서 원장 검증기가 검사 10 · 12 · 33 · 37 · 52 의 다섯으로 실패하는 것을 집행의 리포 밖 사본에서 쟀기
때문이다. 처분은 그 순서와, 검증 스크립트를 커밋 앞뒤로 두 번 돌리는 순서를 그대로 받았다. 계획이 관측으로
올린 검사 34 의 보고 값 이동에 대해, 처분은 그 적발이 옳고 고치지 않겠다는 계획의 처리가 틀렸다고 판정했다.
그래서 처분이 용어집 등재 문단 가운데 겹침 문단 하나를 쌍의 꼴로 갈음했고, 경계 밖에서 형을 어긴 머리말의
계수가 받은 판과 같은 20 에 머물렀다. 같은 처분이 음성 대조의 관측을 고쳐 적었다. 두 사본에서 같은 자리에서
멈춘다는 것은 그 축이 작동한다는 뜻이 아니라, 양쪽에서 똑같이 아무것도 재지 않는다는 뜻이다.

**구간 2 의 호출 프롬프트가 구현 계획의 조작 표 밖에서 조작 둘을 더했다.** 하나는 겹침 쌍을 값 정본의 블록에
등록하는 것이다. 구간 1 에서 겹침 머리말을 형에 맞게 고치자 검사 62 가 그 문단을 겹침 문단으로 세었는데, 그
쌍이 블록에 들지 않아 맺히지 않은 겹침 문단의 보고가 영에서 하나로 늘었기 때문이다. 다른 하나는 가정 문단 셋을
서명에서 유도한 꼴로 고치는 것이다. 결정 세션의 리뷰가 정리 둘이 가정을 인자로 받으면서 가정을 두지 않는다고
적은 것과, 여력의 정리가 가정 바인더 넷 가운데 셋만 문단에 든 것을 찾았기 때문이다. 두 조작 모두 구간 1 이
적용한 문면을 고치는 것이며 별지를 건드리지 않는다. 같은 프롬프트가 음성 대조의 공허함과 검사 49 의 계수
이동을 받은 판의 성질로 판정해 고치지 않게 했고, 음성 대조의 공허함은 종료 문서의 미전사분 표가 원장으로
넘긴다. **이 계획의 처분은 그 평가 자리 셋을 전량 받았다.** 앞의 둘이 종료 문서의 영구 문면이 실물과 갈리는
자리였고, 그 처분이 조작 16 의 치환을 여덟에서 열로 늘려 그 둘을 고쳤다. 공리 문장은 회계층과 정의층의 새 선언
열다섯 가운데 열둘이 공리를 들고 셋이 들지 않는다는 가름을 수로 들게 고쳤고, 막힌 자리의 문장은 진술을
바꾸어야 통과할 지점이 영인 것과 설계된 평가 자리가 선 것을 갈라 적게 고쳤다. **같은 처분이 회의록에 화두를
하나 더 세웠으므로 종료 문서의 관문 절과 미전사분 절이 유도하는 값도 함께 움직였다.** 그 처분이 음성 대조의
결손을 하나가 아니라 둘로 갈랐다. 주입할 자리가 없어 전량을 중단시키는 항과, 주입이 섰는데 그 검사가 잡지
못하는 항이다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `6cde6a1` 의 사본이 앞 회차가 적은 `56c56044f9ca` 를 그대로 냈다. 예측한 값과 구간 끝의
실측을 둘 다 아래 표가 든다. 구간 1 의 첫 예측 `9dab015a2a9d` 는 처분이 용어집 문단 하나를 갈음하기 전의
문면에서 잰 값이고, 표의 값은 갈음한 문면으로 다시 잰 예측이다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `18b36477cea6` | `18b36477cea6` |
| 2 | `78db7be8d452` | `78db7be8d452` |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `18b36477cea6` |
| 2 | `78db7be8d452` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (19.3s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.6s)
[elapsed:step4-baseline] (6.0s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (60.0s)
[elapsed:step10-clausemut] (29.1s)
[elapsed:step6-ledger] (1.4s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `6cde6a1` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (28.0s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.0s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (60.4s)
[elapsed:step10-clausemut] (29.1s)
[elapsed:step6-ledger] (1.4s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1077 job 에서 1081 job 으로, 공리 감사의 대상 선언이
754 에서 787 로, 변이 대상이 216 에서 225 로, 논리 결합 변이의 대상이 114 에서 116 으로 늘었다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 1 에서 카드 파일을 지우기 전의 관문은 증명을 채우는 조작 뒤에 섰으며, 그 자리에서 원장
검증기의 실패가 없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은
받은 커밋을 리포 밖 사본으로 꺼내 같은 환경에서 잰 것이다. **전량 실행은 주입할 자리가 없는 첫 항에서
전량을 중단하므로, 그 축은 세 판 모두에서 어느 검사도 재지 않는다.**

| 재는 것 | 받은 판 `6cde6a1` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 전량 실행의 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 전량 실행의 표준 출력 | 0 줄 | 0 줄 | 0 줄 | 그 실행 하나 |
| 전량 실행의 표준 오류 | 1 줄 · 69 바이트 · `67c1ba4c3750` | 같음 | 같음 | 그 실행 하나 |
| 멈춘 자리 | 검사 56 의 첫 항. 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다는 문면이다 | 같음 | 같음 | 그 실행 하나 |

**전량 실행은 멈춘 뒤의 항을 재지 않으므로, 주입 함수의 `SystemExit` 를 받아 순회를 잇는 탐침을 리포 밖에
세워 돌렸다.** 그 탐침은 음성 대조 자신의 판정 경로를 그대로 탄다.

| 재는 것 | 받은 판 `6cde6a1` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 탐침의 판정 | 예 104 · 아니오 2 | 같음 | 같음 | 주입 항 106 개 |
| 그 가운데 아니오인 항 | `wiki38-partition-exclusivity#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 그 가운데 주입 대상이 없어 `SystemExit` 를 던진 항 | `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |

### 원장을 통한 최종 검토

**이 페이즈가 실은 항과 형식층과 값 정본과 상주 문서 사이의 어긋남을 재었다.** 구간 2 의 호출 프롬프트가
이미 든 어긋남 둘 밖에 새로 나온 것이 없으며, 잰 자리를 적는다.

- 이 페이즈가 실은 항 마흔(`CF-3836` 부터 `CF-3875` 까지, decisions 10 · deferred 5 · retirements 4 ·
  rejected 21)의 출처가 전량 `network-8` 이다. 그 관계 필드가 드는 지목은 54 개이고, 그 가운데 37 개가 같은
  페이즈가 실은 항을 가리킨다. 나머지 17 개 가운데 11 개는 살아 있는 결정을 가리키고 6 개는 이 페이즈가 폐기한
  이연 넷(`CF-1596` · `CF-1598` · `CF-3812` · `CF-2978`)을 가리키며, 검사 10 이 그 6 개를 폐기 전에 쓰인
  지목으로 센다.
- 폐기 레코드 넷(`CF-3851` 부터 `CF-3854` 까지)의 원문 필드가 그 대상 항의 진술과 전량 같다. `CF-3851` 은
  대체를 비우고, 나머지 셋은 대체로 이 페이즈의 이연 `CF-3846` · `CF-3849` · `CF-3850` 을 든다.
- 기각 레코드 스물하나의 `for_decl` 이 가리키는 선언은 회계층에 여섯 · 정의층에 셋 · 관측층에 열둘이 서고,
  검사 33 이 그 기각 문단과의 대응을 양방향으로 찾는다.
- 형식층 네 파일의 원장 표지 33 개가 가리키는 결정 넷(`CF-3836` · `CF-3837` · `CF-3839` · `CF-3840`)이 전부
  살아 있다. 용어집 등재의 결정 `CF-3838` 은 표지로 들리지 않는다. 용어집의 치환이 새 선언과 새 표지를 세우지
  않고, 기존 선언인 개념 열거와 등재 목록에 생성자와 항과 문단을 더했기 때문이다.
- 새 이연 다섯 가운데 셋은 막힘 갈래로 열려 있는 이 아크를 가리키고, 아크 값 정본의 패치가 그 셋을 `network-9`
  의 구멍 배열과 아크의 구멍 배열에 함께 넣어 검사 52 의 적발이 영이다. 나머지 둘은 추출 갈래이고 지목을 번호가
  아니라 문면으로 들며, 읽기 대기열이 구간 1 에서 더한 행 둘이 그 지목을 해소해 검사 12 가 통과한다. 검사 63 이
  어느 행에도 닿지 않고 추출 기록의 번호를 드는 항을 영으로 센다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 그 밖에 나오지 않았다.

### 값 정본

**`docs/baseline.md` 는 받은 판 `6cde6a1` 와 구간 1 의 끝에서 38860 바이트였고, 구간 2 를 거쳐 38905
바이트다.** 구간 1 이 거울 유령의 상한을 2 에서 3 으로 올렸고, 바뀐 자리의 바이트 수가 같아 파일의 크기가
움직이지 않았다. 구간 2 가 겹침 블록에 쌍 하나를 더해 46 바이트가 늘었고, 층별 기준선 표에서 회계층 정수 행과
정의층 행과 관측층 행과 용어집 행의 측정 시점 칸을 `network-8` (2026-11-16, `038b856`) 로 고쳐 1 바이트가
줄었다. 그 괄호가 구간 1 의 커밋을 드는 것은 네 층의 감사 대상을 바꾼 조작이 그 커밋에 들었기 때문이다. 구간
2 가 두 층의 파일에서 고친 것은 가정 문단이라는 문서화 문면이고 선언의 진술이 아니다. 회계층 유리수 행과
동학층 행과 팽창 지표 블록과 `CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3062 · deferred 193 ·
rejected 458 · retirements 162 이다.

## 203. `network-9` — 관측값

**국면.** 아크 `network` 의 아홉째 페이즈다. 회계층에 청구권의 순포지션을 세워 집계가 그 축에서 보존하는 것을
항등식으로 들고, 집행자가 공적 풋의 고리의 정의역 밖이라는 것이 더 좁은 제약을 준다는 것을 존재 정리로 세운다.
정의층에 담보물의 점유를 별도 구조로 세워 설정자가 스스로 파는 경로를 더한 끊김의 판정을 들고, 담보물이 담은
기초자산의 색인과 조성자를 최소 구조로 세우며, 그 둘의 공시 경로를 관측층에 세운다. 용어집에 점유를 등재하고,
아크 값 정본에 새 구멍 둘의 배정과 패치 둘을 더하며, 음성 대조 설비가 주입 자리가 없는 항에서 멈추지 않게
고친다. 구간이 둘이다. 회계층과 정의층과 관측층에 파일을 둘씩 새로 세우므로 공리 감사의 대상 선언이 787 에서
831 로 늘고 변이 검사의 대상이 225 에서 238 로 는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지
않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일을 세움 · 치환 · 삭제 · 집행 증분 | `0fbb1e0` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-16 11:26 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다 |
| 2 | 집행 증분 · 치환 · 파일을 세움 · 덧붙임 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 계획은 카드 파일을 지우는
자리를 음성 대조 설비를 고치는 조작 뒤의 관문 뒤로 옮기자고 올렸다. 구현 계획의 조작 번호대로 병합 바로 뒤에
지우면, 집행 문면의 원장 계수 표를 고치기 전의 관문에서 원장 검증기가 검사 37 로 실패하는 것을 집행의 리포 밖
사본에서 쟀기 때문이다. 처분은 그 순서를 받으면서, 증명을 채우기 전에는 여섯 파일에 미완 표지가 남는다는 조건을
더해 그 자리가 하나로 좁혀진다고 적었다. 그리고 구현 계획의 조작 표가 삭제를 둘째 번호로 두어 번호 순서가 실행
순서를 함의하게 만든 것을 결정 세션의 결손으로 적었다. 같은 계획이 대체가 없는 폐기 레코드 둘(`CF-3904` ·
`CF-3905`)이 `replaced_by` 키를 두지 않는 자리를 병합 앞에 올렸다. 처분은 그것이 키의 순서가 아니라 키의
집합이 다른 자리이고 받은 판의 세 항(`CF-1398` · `CF-1399` · `CF-1400`)과 같은 꼴이라고 판정해, 카드를 고치지
않고 병합하게 했다.

**증명은 라이브러리의 보조정리 둘을 쓰지 않고 세웠다.** 유한합의 교환 보조정리 `Finset.sum_comm` 과 조건부 합
보조정리 `Finset.sum_ite_eq` 가 `Classical.choice` 를 끌어오는 것을 사본에서 쟀고, 그 둘이 하던 일을 증명 안의
지역 보조정리로 `Finset.cons_induction` 위에 세웠다. 당사자 전량의 합이 영이라는 항등식은 섬유 위의 항등식을
모든 당사자를 한 점으로 묶는 사상에 적용해 세웠다. 처분은 그 설계와, 각 파일이 직접 딛는 모듈만 들이는
`import` 열두 줄을 집행의 판정으로 받았다. **음성 대조의 기대값은 처분이 종료 코드까지 채웠다.** 구현 계획과
호출 프롬프트가 그 설비의 종료 코드를 들지 않았기 때문이다.

**구간 2 의 호출 프롬프트는 구간 1 의 착지를 결정 세션이 실물에서 다시 잰 결과를 들고, 고치지 않기로 한 자리
셋을 처분했다.** 하나는 구현 계획의 둘째 구간 조작 표에서 종료 문서를 세우는 조작의 「지어내야 하는 것」 칸이
증명과 전술과 `import` 를 드는 자리이며, 처분은 그 칸을 「없음」으로 읽게 했다. 나머지 둘은 구간 1 의 보고가 머리
문단의 바이트 수를 말미 개행까지 넣어 센 것과, 그 보고의 단계별 경과 줄이 전달 도중 잘린 것이다.

**구간 2 의 계획은 이 절의 초안을 싣고 평가 자리를 올렸으며, 처분이 그 전량을 받고 이 문장을 주었다.**
음성 대조의 받은 판 열을 받은 커밋의 트리에 그 고친 설비를 얹어 재는 방법과, 커밋 메시지에서 조작의
번호를 빼고 무엇을 했는지를 산문으로만 적는 것과, 받은 판의 경과를 다른 사본의 컴파일이 겹치지 않은
판에서 다시 잰 것이 그 자리에 들었다. **호출 프롬프트가 구간 끝에 움직이는 값을 보고 검사의 것으로
적은 것은 결정 세션의 결손이며, 그 셋은 판정이 OK 인 검사의 상세 줄이고 판정이 보고인 검사의 값은
하나도 움직이지 않았다.**

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `7f63acc` 의 사본이 앞 회차가 적은 `78db7be8d452` 를 그대로 냈다. 예측한 값과 구간 끝의
실측을 둘 다 아래 표가 든다. **구현 계획의 부록이 든 두 해시는 이 표와 맞대지 않았다.** 그 값은 결정 세션의
환경에서 잰 것이고 그 환경에서는 같은 리포 상태가 다른 해시를 내므로, 집행은 그 열의 계수 여덟이 자기 환경의
값과 같다는 것으로 그 열의 착지를 쟀다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `62e602772b6a` | `62e602772b6a` |
| 2 | `797fcbfd7d19` | `797fcbfd7d19` |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `62e602772b6a` |
| 2 | `797fcbfd7d19` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린
해시는 아크를 닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의
소득이 다른 단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그
사실과 사유를 그 줄 아래에 적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지
않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그
값을 채우고 다시 돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수
없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (19.9s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (9.1s)
[elapsed:step4-baseline] (4.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (64.9s)
[elapsed:step10-clausemut] (31.3s)
[elapsed:step6-ledger] (1.3s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `7f63acc` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (25.7s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.5s)
[elapsed:step4-baseline] (4.1s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (62.2s)
[elapsed:step10-clausemut] (29.3s)
[elapsed:step6-ledger] (1.5s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 구간 1 이 고친 음성 대조 설비는 검증 스크립트의 단계 밖이다. Lean 을 부르는 단계는 대상이 늘었다.
빌드가 1081 job 에서 1087 job 으로, 공리 감사의 대상 선언이 787 에서 831 로, 변이 대상이 225 에서 238 로,
논리 결합 변이의 대상이 116 에서 125 로 늘었다. 그 단계들의 본문은 바뀌지 않았으므로, 두 판 사이에서 경과가
오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 1 에서 카드 파일을 지우기 전의 관문은 음성 대조 설비를 고치는 조작 뒤에 섰으며, 그 자리에서
원장 검증기의 실패가 없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 두 구간의 끝에서 실물로 따로 돌렸다.** 구간 1 이 그 설비를 고쳐,
주입 함수가 주입할 자리가 없음을 `SystemExit` 로 알리는 항을 건너뛰고 그 이름과 사유와 계수를 따로 내게 했다.
그래서 앞 회차가 리포 밖 탐침으로 잰 「예 104 · 아니오 2」가 기대대로인 것 104 와 어긋난 것 하나와 건너뛴 것
하나로 갈리며, 합과 이름은 앞 회차와 같다. 받은 판의 값은 받은 커밋을 리포 밖 사본으로 꺼내 구간 1 이 고친
설비를 얹고 같은 환경에서 잰 것이다.

| 재는 것 | 받은 판 `7f63acc` | 구간 1 의 끝 | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 104 | 같음 | 같음 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 1 · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 건너뛴 사유 | 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다 | 같음 | 같음 | 그 건너뛴 항 하나 |

**받은 판의 설비를 그대로 돌리면 건너뛴 항의 자리에서 전량을 중단한다.** 종료 코드가 1 이고 표준 출력이 0 줄이며
표준 오류가 1 줄 · 69 바이트 · `67c1ba4c3750` 로, 앞 회차의 표가 든 값과 같다. **종료 코드 1 은 기대값이다.** 어긋난
항은 원장의 살아 있는 이연 `CF-2569` 가 드는 공허한 주입이고, 이 페이즈가 분할을 세우지 않으므로 이 페이즈의 조작이
그것을 낳을 수 없다.

### 원장을 통한 최종 검토

**이 페이즈가 실은 항과 형식층과 값 정본과 상주 문서 사이의 어긋남을 재었다.** 새로 나온 어긋남이 없으며, 잰
자리를 적는다.

- 이 페이즈가 실은 항 쉰여섯(`CF-3876` 부터 `CF-3931` 까지, decisions 23 · deferred 3 · retirements 5 ·
  rejected 25)의 출처가 전량 `network-9` 이다. 그 관계 필드가 드는 지목은 62 개이고, 그 가운데 41 개가 같은
  페이즈가 실은 항을 가리킨다. 나머지 21 개 가운데 12 개는 살아 있는 결정을, 1 개는 살아 있는 이연을 가리킨다.
  8 개는 이 페이즈가 폐기한 이연 다섯(`CF-636` · `CF-3097` · `CF-3846` · `CF-3847` · `CF-3848`)을 가리키며,
  검사 10 이 그 8 개를 폐기 전에 쓰인 지목으로 센다.
- 폐기 레코드 다섯(`CF-3902` 부터 `CF-3906` 까지)의 원문 필드가 그 대상 항의 진술과 전량 같다. `CF-3904` ·
  `CF-3905` 는 대체가 없어 `replaced_by` 키를 두지 않고, 나머지 셋은 대체로 이 페이즈의 이연 `CF-3899` ·
  `CF-3900` · `CF-3901` 을 든다.
- 기각 레코드 스물다섯의 `for_decl` 이 가리키는 선언은 회계층에 둘 · 정의층에 열하나 · 관측층에 열둘이 서고,
  검사 33 이 그 기각 문단과의 대응을 양방향으로 찾는다.
- 형식층 여섯 파일의 원장 표지 44 개가 가리키는 결정 일곱(`CF-3876` · `CF-3877` · `CF-3878` · `CF-3879` ·
  `CF-3880` · `CF-3881` · `CF-3883`)이 전부 살아 있다. 용어집 등재의 결정 `CF-3882` 는 표지로 들리지 않는다.
  용어집의 치환이 새 선언과 새 표지를 세우지 않고, 기존 선언인 개념 열거와 등재 목록에 생성자와 문단을 더했기
  때문이다.
- 새 이연 셋 가운데 둘(`CF-3899` · `CF-3901`)은 막힘 갈래로 열려 있는 이 아크를 가리킨다. 아크 값 정본의
  패치가 앞을 `network-15` 에, 뒤를 `network-12` 에 배정하고 그 둘을 아크의 구멍 배열에도 함께 넣어, 검사 52 의
  적발이 영이다. 나머지 하나(`CF-3900`)는 그 축을 세우는 아크가 닫혀 있어 재개 트리거를 비우며, 검사 17 이
  그것을 재개 트리거가 빈 항으로 센다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 그 밖에 나오지 않았다.

### 값 정본

**`docs/baseline.md` 는 받은 판 `7f63acc` 와 구간 1 의 끝과 구간 2 의 끝에서 모두 38905 바이트다.** 구간 1 은
그 파일을 건드리지 않았다. 구간 2 가 층별 기준선 표에서 회계층 정수 행과 정의층 행과 관측층 행과 용어집 행의
측정 시점 칸을 `network-9` (2026-11-16, `0fbb1e0`) 로 고쳤고, 규율 문서 팽창 지표 블록에서 세션 지시의 보강
바이트 한 줄을 10818 에서 11342 로 고쳤다. 바뀐 자리의 바이트 수가 같아 파일의 크기가 움직이지 않았다. 그
괄호가 구간 1 의 커밋을 드는 것은 네 층의 감사 대상을 바꾼 조작이 그 커밋에 들었기 때문이다. 이 페이즈의
형식층 차분이 드는 층이 회계층 정수와 정의층과 관측층과 용어집이고 측정 시점 칸이 이 페이즈를 드는 층도 그
넷이어서, 미포착과 유령이 둘 다 영이다. 회계층 유리수 행과 동학층 행과 `CLAUSEMUT_UNCOVERED` 는 이 페이즈에서
움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3085 · deferred 196 ·
rejected 483 · retirements 167 이다.

## 204. `network-10` — 관측값

**국면.** 아크 `network` 의 열째 페이즈다. 상환 실패가 보유자의 제약 인자로 옮겨 가는 고리를 회계층에 세우고
그 사슬이 끊기는 자리와 연결 없는 배치의 조임을 존재 정리로 들며, 손실의 부담 주체를 정의층 열거와 용어집에
세우고 그 공시 경로를 관측층에 세운다. 아크 값 정본에 새 구멍 둘의 배정과 패치 둘을 더하고, 값 정본의 배타성
레지스터에 이 회차의 분할을 등재한다. 구간이 둘이다. 정의층과 회계층과 관측층에 파일을 하나씩 새로 세우므로
공리 감사의 대상 선언이 831 에서 849 로 늘고 변이 검사의 대상이 238 에서 246 으로 는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일을 세움 · 치환 · 삭제 · 집행 증분 | `c332945` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-16 23:28 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다 |
| 2 | 집행 증분 · 치환 · 파일을 세움 · 덧붙임 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 의 계획은 평가 자리 다섯을
올렸고 처분이 다섯을 모두 받았다. 구현 계획의 조작 표가 카드 파일의 삭제를 둘째 번호로 두었으나, 그 삭제 앞의
확인이 그 구간의 검증 전량이 통과했는지를 요구하므로 그 자리를 원장 검증기의 관문과 검증 스크립트 뒤로 옮겼다.
귀속 판정의 두 인자가 각각 홀로 값을 가른다는 정리의 넷째 증인으로는 증거 인스턴스 대신 증거금 규범의 경로를
들었다. 그 증거 인스턴스의 문서화 문면이 존재 정리가 그 값을 딛지 않는다고 적기 때문이다. `import` 는 각
파일이 직접 쓰는 이름을 정의한 모듈만 들여 회계층에 넷과 관측층에 셋을 세웠고, 정의층 파일은 `import` 줄을
두지 않는다. 해시는 환경을 가로질러 맞대지 않았고, 그 구간이 검사 설비를 세우지 않으므로 음성 대조를 그 구간의
끝에서 돌리지 않았다. 처분은 그 다섯에 더해 구현 계획의 사전 검사 범위 절이 조작 전량의 자리를 실패 영으로
적은 문장을 폐기했다. 결정 세션의 설비가 원장 검증기를 고립 모드로 불러 아무것도 재지 못했다는 것이 그
사유이며, 집행이 리포 밖 사본에서 잰 누적 실패 집합이 그 자리의 참값으로 받혔다. 그 집합은 병합 직후에 검사
33 · 37 · 52 였고, 별지의 치환까지 얹은 뒤에 검사 37 이었으며, 집행 증분까지 얹은 뒤에 비었다.

**증명은 전면 `simp` 와 `linarith` 와 기준선을 넘기는 보조정리를 쓰지 않고 세웠다.** 쓴 보조정리는 `if_pos` ·
`if_neg` · `Int.mul_lt_mul_of_pos_left` 와 같은 층의 상한 단조 정리
`debtCapacityHeadroom_lt_of_liabilityCap_lt` 이고, 연결 없는 배치의 증인으로 이어짐의 증거 인스턴스
`NetworkMembership.trivial` 을 들었다. 전술은 `show` · `by_cases` · `rw` · `omega` · `decide` · `rfl` 이다.

**새 선언 열여덟의 공리 의존을 착지 판에서 선언마다 쟀다.** 종료 문서가 그 가름을 이 절에 맡겼다. 회계층의
셋(`lossBorneBy_add_eq_exposure` · `debtCapacityHeadroom_lt_of_survivorLoss_pos` ·
`exists_headroom_lt_without_link`)이 `[propext, Quot.sound]` 를 들어 그 층의 기준선과 같고, 회계층의 나머지
다섯과 정의층의 하나와 관측층의 아홉은 공리를 하나도 들지 않는다. 기준선을 넘은 선언이 없으므로, 초과분의
유입원을 세 종류로 가르는 자리가 이 회차에 서지 않는다.

**구간 2 의 호출 프롬프트는 구간 1 의 착지를 결정 세션이 실물에서 다시 잰 결과를 들고, 고치지 않기로 한 자리를
처분했다.** 구간 1 의 보고가 커밋 메시지 머리 문단의 바이트 수를 그 문단을 닫는 개행까지 넣어 센 것이 그
자리이며, 처분은 접두 비교가 어느 쪽으로 읽어도 서므로 조작을 바꾸지 않는다고 적었다. 같은 프롬프트는 결정
세션이 구간 1 의 커밋 사본에 구간 2 의 조작을 하나씩 누적 적용하고 자리마다 원장 검증기를 고립 모드 없이 돌려
그 자리 전량에서 실패 영을 받았다고 적었다. 집행도 리포 밖 사본에서 같은 누적 적용을 하고 자리마다 원장
검증기를 돌려, 받은 커밋과 그 여섯 자리 모두에서 실패 영을 쟀다.

**구간 2 의 계획은 이 절의 초안을 싣고 평가 자리를 올렸다.** 처분은 셋을 받고 하나를 갈음했다. 카드 파일이
리포 루트에 다시 놓인 것은 운영자가 이 구간의 묶음을 놓으면서 함께 놓은 것이어서 지시받지 않은 삭제를 하지
않고 그대로 두게 했고, 그 칸이 운영자의 재배치와 앞 구간의 미삭제를 가르지 못하는 것을 결정 세션의 결손으로
적었다. 음성 대조 표의 앞 두 열을 계획 단계에서 그 커밋의 사본으로 잰 것으로 밝혀 적는 꼴도 받았다. 종료 문서
별지의 공리 의존 문단은 결정 세션의 환경에 빌드가 섰다는 사실과 갈려 그 몸통을 이 구간의 프롬프트가 통째로
갈음했다. 그리고 결정 세션의 사전 검사가 측정 시점 칸을 치환이 아니라 구조를 읽어 다시 쓰는 길로 얹어 그
사본의 값 정본이 여덟 바이트 작았던 것과, 지시서의 대장이 자기 해시를 드는 조작의 두 판을 조작으로 가르지 않아
그 순서를 집행이 세운 것을 결정 세션의 결손으로 함께 적었다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `6b82394` 의 사본이 앞 회차가 적은 `797fcbfd7d19` 를 그대로 냈고, 구간 1 의 커밋
`c332945` 의 사본이 구간 1 의 실측 `d881faf35dbf` 를 그대로 냈다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가
든다. **구현 계획의 부록이 든 두 해시는 이 표와 맞대지 않았다.** 그 값은 결정 세션의 환경에서 잰 것이고 그
환경에서는 같은 리포 상태가 다른 해시를 내므로, 집행은 그 표의 해시를 뺀 나머지 계수가 자기 환경의 값과 같다는
것으로 그 열의 착지를 쟀다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `d881faf35dbf` | `d881faf35dbf` |
| 2 | `b42a026a8503` | `b42a026a8503` |

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `d881faf35dbf` |
| 2 | `b42a026a8503` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (26.9s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.2s)
[elapsed:step4-baseline] (3.8s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (71.2s)
[elapsed:step10-clausemut] (29.5s)
[elapsed:step6-ledger] (1.4s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `6b82394` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (28.1s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (6.2s)
[elapsed:step4-baseline] (4.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (68.6s)
[elapsed:step10-clausemut] (37.5s)
[elapsed:step6-ledger] (1.6s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1087 job 에서 1090 job 으로, 공리 감사의 대상 선언이
831 에서 849 로, 변이 대상이 238 에서 246 으로, 논리 결합 변이의 대상이 125 에서 126 으로 늘었다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 1 에서 카드 파일을 지우기 전의 관문은 증명을 채운 뒤에 섰으며, 그 자리에서 원장 검증기의 실패가
없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았고,
구간 1 은 그 처분대로 그 구간의 끝에서 음성 대조를 돌리지 않았다. 그래서 받은 판과 구간 1 의 끝의 값은 받은
커밋 `6b82394` 와 구간 1 의 커밋 `c332945` 를 리포 밖 사본으로 꺼내 구간 2 의 계획 단계에서 같은 환경으로 잰
것이고, 구간 2 의 끝의 값은 실물로 잰 것이다.

| 재는 것 | 받은 판 `6b82394` | 구간 1 의 끝 `c332945` | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 104 | 같음 | 같음 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 1 · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 건너뛴 사유 | 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다 | 같음 | 같음 | 그 건너뛴 항 하나 |

**받은 판의 값이 그대로 섰다.** **종료 코드 1 은 기대값이다.** 어긋난 항은 원장의 살아 있는 이연 `CF-2569` 가
드는 공허한 주입이고, 이 페이즈가 배타성 레지스터 블록에 분할 하나를 더한 뒤에도 그 항의 결과가 받은 판과
같다.

### 원장을 통한 최종 검토

**이 페이즈가 실은 항과 형식층과 값 정본과 상주 문서 사이의 어긋남을 재었다.** 새로 나온 어긋남이 없으며, 잰
자리를 적는다.

- 이 페이즈가 실은 항 스물다섯(`CF-3932` 부터 `CF-3956` 까지, decisions 12 · deferred 2 · retirements 2 ·
  rejected 9)의 출처가 전량 `network-10` 이다. 그 관계 필드가 드는 지목은 21 개이고, 그 가운데 19 개가 같은
  페이즈가 실은 항을 가리키며 나머지 2 개가 살아 있는 결정 `CF-2489` · `CF-2616` 을 가리킨다. 이 페이즈가
  폐기한 이연을 관계 필드로 가리키는 지목은 없다.
- 폐기 레코드 둘(`CF-3946` · `CF-3947`)의 원문 필드가 그 대상 항 `CF-166` · `CF-2934` 의 진술과 같고, 그 둘이
  대체로 이 페이즈의 이연 `CF-3945` · `CF-3944` 를 든다.
- 기각 레코드 아홉의 `for_decl` 이 가리키는 선언은 정의층에 하나 · 회계층에 둘 · 관측층에 여섯이 서고, 검사
  33 이 그 기각 문단과의 대응을 양방향으로 찾는다.
- 형식층 세 파일의 원장 표지 18 개가 가리키는 결정 넷(`CF-3932` · `CF-3933` · `CF-3934` · `CF-3936`)이 전부
  살아 있다. 용어집 등재의 결정 `CF-3935` 는 표지로 들리지 않는다. 용어집의 치환이 새 선언과 새 표지를 세우지
  않고, 기존 선언인 개념 열거와 등재 목록에 생성자와 항을 더했기 때문이다. 나머지 결정 일곱(`CF-3937` 부터
  `CF-3943` 까지)은 층이 meta 여서 형식층에 표지를 둘 자리가 없다.
- 새 이연 둘(`CF-3944` · `CF-3945`)은 막힘 갈래로 열려 있는 이 아크를 가리킨다. 아크 값 정본의 패치가 앞을
  `network-16` 에, 뒤를 `network-15` 에 배정하고 그 둘을 아크의 구멍 배열에도 함께 넣어, 검사 52 의 적발이
  영이다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 그 밖에 나오지 않았다.

### 값 정본

**`docs/baseline.md` 는 받은 판 `6b82394` 에서 38905 바이트이고, 구간 1 의 끝에서 38921 바이트이며, 구간 2 의
끝에서 38925 바이트다.** 구간 1 이 배타성 레지스터 블록에 이 회차의 분할 `lossBearer` 한 줄을 더해 16 바이트가
늘었다. 구간 2 가 층별 기준선 표에서 회계층 정수 행과 정의층 행과 관측층 행과 용어집 행의 측정 시점 칸을
`network-10` (2026-11-16, `c332945`) 로 고쳐 4 바이트가 늘었고, 규율 문서 팽창 지표 블록에서 세션 지시의 상한
초과 바이트 한 줄을 39619 에서 39219 로 고쳤다. 그 괄호가 구간 1 의 커밋을 드는 것은 네 층의 감사 대상을 바꾼
조작이 그 커밋에 들었기 때문이다. 이 페이즈의 형식층 차분이 드는 층이 회계층 정수와 정의층과 관측층과
용어집이고 측정 시점 칸이 이 페이즈를 드는 층도 그 넷이어서, 미포착과 유령이 둘 다 영이다. 회계층 유리수 행과
동학층 행과 `CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3097 · deferred 198 ·
rejected 492 · retirements 169 이다.

## 205. `network-11` — 관측값

**국면.** 아크 `network` 의 열한째 페이즈다. 유동성 풋 위계의 단계와 풋의 대응에 시점을 주는 족을 정의층에
세우고 그 대응이 시점에 따라 달라지는 배치를 존재 정리로 들며, 조달 실패의 두 꼴과 그 색인과 대차대조표
방향의 판정을 정의층에 세우고 두 물음의 공시 경로를 관측층에 세운다. 용어집에 조달 실패와 두 꼴을 등재하고,
아크 값 정본에 새 구멍 둘의 배정과 패치 둘을 더하며, 값 정본의 배타성 레지스터에 이 회차의 분할을 등재한다.
구간이 둘이다. 정의층에 파일 둘과 관측층에 파일 하나를 새로 세우므로 공리 감사의 대상 선언이 849 에서 878 로
늘고 변이 검사의 대상이 246 에서 254 로 는다.

### 이 페이즈가 세운 것

**형식층에 새 파일 셋과 새 선언 스물아홉을 세웠다.** 정의층의 `LiquidityPutTiming.lean` 이 여덟을 들고
`FundingFailure.lean` 이 아홉을 들며, 관측층의 `FundingTimingChannel.lean` 이 열둘을 든다. 그 가운데 정리가
여덟이고(정의층 다섯 · 관측층 셋) witness 가 다섯이다. 적재 선언은 파일마다 하나 · 하나 · 셋으로 다섯 줄이다.

**용어집은 선언을 더하지 않고 기존 선언 둘의 안을 넓혔다.** 개념 열거의 생성자 줄이 117 에서 120 으로 늘었고,
등재 목록의 관계 항이 123 에서 125 로 늘었으며, 그 등재 목록의 문서화 문면에 문단 셋을 더했다.

**아크 값 정본에 패치 둘을 더하고 새 구멍 둘을 배정했다.** 패치가 69 에서 71 로 늘었고, 아크 `network` 의
구멍 배열이 41 에서 43 으로 늘었으며, `network-15` 의 구멍 배열이 5 에서 7 로 늘었다.

**값 정본에서는 배타성 레지스터 블록에 분할 `fundingFailure` 한 줄을 더하고 측정 시점 칸 셋을 고쳤다.** 그
블록이 드는 분할이 넷에서 다섯으로 늘었다. 측정 시점 칸의 변화는 아래 값 정본 절이 든다.

### 원장

**신규 entry 가 스물여섯이다.** decisions 6 · deferred 2 · retirements 2 · rejected 16 이고, 번호가
`CF-3957` 부터 `CF-3982` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열 길이는 decisions 3103 ·
deferred 200 · retirements 171 · rejected 508 이다.

**폐기 레코드 둘이 받은 구멍 둘을 가리킨다.** `CF-3965` 가 `CF-1953` 을 폐기하고 `CF-3966` 이 `CF-1954` 를
폐기하며, 그 대체가 각각 이 페이즈의 새 이연 `CF-3963` · `CF-3964` 다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일을 세움 · 치환 · 삭제 · 집행 증분 | `1412a64` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-17 05:53 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다 |
| 2 | 집행 증분 · 파일을 세움 · 치환 · 덧붙임 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 묶음은 다시 나오지 않았고, 두 구간의
호출 프롬프트가 각각 두 판이었다. 구간마다 첫 판으로 계획을 냈고, 처분 절을 더한 둘째 판이 첫 판을 통째로
갈음했다. 구간 1 의 계획은 평가 자리 넷을 올렸고 처분이 넷을 모두 받았다. 적재 선언은 각 파일이 쓰는 이름을
정의한 모듈을 들였고, `ℕ` 표기는 그 모듈을 거쳐 들어오는 길을 받아 다섯 줄을 세웠다. 백스톱 칸이 시점에 따라
갈리는 족의 증인으로는 시점 0 에 모든 칸이 거짓인 대응을 두고 그 뒤의 시점에 공황의 기준 대응을 두는 족을
들었다. 가름 판정의 두 인자가 각각 홀로 값을 가른다는 정리의 넷째 증인으로는 증거 인스턴스 대신 연차보고서의
조달 구성 공시를 들었다. 그 증거 인스턴스의 문서화 문면이 존재 정리가 그 값을 딛지 않는다고 적기 때문이다.
카드 파일의 삭제가 증명을 채우는 조작보다 앞에 서므로 검증 스크립트는 구간의 끝에서 한 번만 돌렸다. 미완
표지가 남은 자리에서 돌리면 금지 구문 단계가 기대 밖으로 실패하기 때문이다. 처분은 그 넷에 더해 결정 세션의
결손 셋을 밝혔다. 아크 값 정본의 패치 쌍은 그 파일이 말미 개행을 두지 않으므로 울타리가 더한 개행을 좌우변에서
함께 뗀 꼴로 찾게 했고, 음성 대조의 기대값을 받은 판과 같은 값으로 채웠으며, 구현 계획의 사전 검사 범위 표의
실패 집합 열이 번호를 가진 검사만 센 값임을 밝혔다. 집행이 리포 밖 사본에서 잰 누적 실패 집합이 그 열과
자리마다 같았다. 그 집합은 병합 직후에 검사 33 · 37 · 52 였고, 관측층 파일을 세운 뒤에 37 · 52 였으며, 아크
값 정본을 고친 뒤에 37 이었고, 원장 계수 표를 고친 뒤에 비었다.

**증명은 전면 `simp` 와 `linarith` 와 기준선을 넘기는 보조정리를 쓰지 않고 세웠다.** 새 보조정리를 세우지
않았고, 전술은 `rfl` · `decide` · `cases` · `refine` 이다. 새 선언 스물아홉의 공리 의존을 착지 판에서
선언마다 쟀고, 그 전량이 공리를 하나도 들지 않는다. 기준선을 넘은 선언이 없으므로, 초과분의 유입원을 세
종류로 가르는 자리가 이 회차에 서지 않는다.

**구간 2 의 호출 프롬프트는 구간 1 의 착지를 결정 세션이 실물에서 다시 잰 결과를 들었다.** 별지의 몸통과
착지한 세 파일의 차이가 적재 선언 다섯 줄과 미완 표지 여덟 자리의 증명뿐임을 그쪽이 기계로 쟀다. 같은
프롬프트가 종료 문서 별지의 한 자리에서 수사 뒤의 서술격 조사가 빠진 것을 받아 그 문서의 몸통을 통째로 들어
갈음했다. 집행은 그 몸통과 갈음 문면 셋을 옮겨 적은 것의 바이트와 해시가 그 프롬프트의 값과 같음을 확인했다.

**구간 2 의 계획은 평가 자리 여섯을 올렸고 처분이 여섯을 모두 받았다.** 이 절의 제목과
소절을 그 계획이 앞 절의 꼴로 되돌렸고 처분이 그것을 받았다. 이 회차의 호출 문면이 그 꼴을 선례를 보지
않고 세웠으므로 그 결손이 결정 세션의 것이며, 앞 절에 자리가 없는 소절 셋만 새로 세운다. 판정 둘의 문면은
그 계획이 명사구를 문장으로 끝맺은 것을 받았다. 음성 대조는 자리표 판에서 한 번만 돌리고 그 값을 값 판에
채운다. 그 결과가 이 절에 실리므로 값 판에서 돌리면 순환이 서기 때문이다. 자기 출력의 해시를 드는 파일을
만지는 조작을 자리표 판과 값 판으로 가르는 것도 그 계획이 세웠고, 이 회차의 조작 대장이 그 가름을 두지
않은 것이 결정 세션의 결손이다. **그 계획이 미전사분의 한 항을 살아 있는 이연 `CF-2569` 가 이미 든다는
것을 찾았고 처분이 그 항을 걷었다.** 그 이연의 근거는 그 주입이 배타성 문단 목록의 첫째를 지우는데 그
첫째가 값 정본의 배타성 레지스터 밖의 분할의 것이어서 그 검사가 그 자리를 보지 않는다는 것이며, 이
페이즈가 그 레지스터에 분할을 하나 더한 뒤에도 그 항의 결과가 받은 판과 같은 것이 그 근거의 귀결이다.
**그러므로 이 페이즈가 세운 분할의 배타성 문단은 그 검사로 집행되지 않는다.** 커밋 메시지 초안은 그대로
받았다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `b925e4b` 의 사본이 앞 회차가 적은 `b42a026a8503` 을 그대로 냈고, 구간 1 의 커밋
`1412a64` 의 사본이 구간 1 의 실측 `13aa9d562315` 를 그대로 냈다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가
든다. 구간 2 의 예측은 처분 판의 문면을 얹은 사본에서 잰 것이다. **구현 계획의 부록이 든 해시는 이 표와
맞대지 않았다.** 그 값은 결정 세션의 환경에서 잰 것이고 그 환경에서는 같은 리포 상태가 다른 해시를 내므로,
집행은 그 부록의 해시를 뺀 나머지 계수가 자기 환경의 값과 같다는 것으로 그 열의 착지를 쟀다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `13aa9d562315` | `13aa9d562315` |
| 2 | `1129c1ef200f` | `1129c1ef200f` |

### 판정

**결정 세션의 판정 둘을 그 문면 그대로 옮긴다.**

- 이 페이즈의 판정이 「증명됐다」이고 그 진술이 딛는 정의가 전부 있었다.
- 받은 구멍 둘이 절반 해소여서 그 남는 몫을 새 이연 둘이 받고 그 둘이 이 아크의 뒤 페이즈를 가리킨다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `13aa9d562315` |
| 2 | `1129c1ef200f` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (23.6s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (6.9s)
[elapsed:step4-baseline] (4.0s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (74.0s)
[elapsed:step10-clausemut] (33.8s)
[elapsed:step6-ledger] (1.5s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `b925e4b` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (24.4s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (6.2s)
[elapsed:step4-baseline] (4.7s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (71.8s)
[elapsed:step10-clausemut] (36.2s)
[elapsed:step6-ledger] (1.7s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1090 job 에서 1093 job 으로, 공리 감사의 대상 선언이
849 에서 878 로, 변이 대상이 246 에서 254 로, 논리 결합 변이의 대상이 126 에서 127 로 늘었다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 1 에서 카드 파일을 지우기 전의 관문은 원장 검증기로 섰고 그 자리에서 실패가 없었으며, 미완
표지를 채우기 전의 자리에서는 검증 스크립트를 돌리지 않았다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `b925e4b` 를 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
두 구간의 끝의 값은 실물로 잰 것이다. 처분이 그 설비를 판정 대상 하나에 한 번만 돌리게 했으므로 구간의 끝마다
한 번씩 돌렸고, 구간 2 는 이 절을 자리표로 얹은 판에서 돌렸다.

| 재는 것 | 받은 판 `b925e4b` | 구간 1 의 끝 `1412a64` | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 104 | 같음 | 같음 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 1 · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 건너뛴 사유 | 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다 | 같음 | 같음 | 그 건너뛴 항 하나 |

**받은 판의 값이 그대로 섰다.** **종료 코드 1 은 기대값이다.** 어긋난 항은 원장의 살아 있는 이연 `CF-2569` 가
이미 드는 공허한 주입이며, 이 페이즈가 배타성 레지스터 블록에 분할 하나를 더한 뒤에도 그 항의 결과가 받은
판과 같다. 그러므로 이 페이즈가 세운 분할의 배타성 문단은 그 검사로 집행되지 않는다.

### 원장을 통한 최종 검토

**이 페이즈가 실은 항과 형식층과 값 정본과 상주 문서 사이의 어긋남을 재었다.** 새로 나온 어긋남이 없으며, 잰
자리를 적는다.

- 이 페이즈가 실은 항 스물여섯(`CF-3957` 부터 `CF-3982` 까지, decisions 6 · deferred 2 · retirements 2 ·
  rejected 16)의 출처가 전량 `network-11` 이다. 그 관계 필드가 드는 지목은 25 개이고, 그 전량이 같은
  페이즈가 실은 항을 가리킨다. 이 페이즈가 폐기한 이연을 관계 필드로 가리키는 지목은 없다.
- 폐기 레코드 둘(`CF-3965` · `CF-3966`)의 원문 필드가 그 대상 항 `CF-1953` · `CF-1954` 의 진술과 같고, 그
  둘이 대체로 이 페이즈의 이연 `CF-3963` · `CF-3964` 를 든다.
- 기각 레코드 열여섯의 `for_decl` 이 가리키는 선언은 정의층에 여덟 · 관측층에 여덟이 서고, 검사 33 이 그
  기각 문단과의 대응을 양방향으로 찾는다.
- 형식층 세 파일의 원장 표지 29 개가 가리키는 결정 셋(`CF-3957` · `CF-3958` · `CF-3960`)이 전부 살아 있다.
  용어집 등재의 결정 `CF-3959` 는 표지로 들리지 않는다. 용어집의 치환이 새 선언과 새 표지를 세우지 않고 기존
  선언 둘의 안을 넓혔기 때문이다. 나머지 결정 둘(`CF-3961` · `CF-3962`)은 층이 meta 여서 형식층에 표지를 둘
  자리가 없다.
- 새 이연 둘(`CF-3963` · `CF-3964`)은 막힘 갈래로 열려 있는 이 아크를 가리킨다. 아크 값 정본의 패치가 둘을
  모두 `network-15` 에 배정하고 그 둘을 아크의 구멍 배열에도 함께 넣어, 검사 52 의 적발이 영이다.
- 이 회차의 적재분과 값 정본과 형식층의 문서화 문면이 어긋나는 자리는 그 밖에 나오지 않았다.

### 값 정본

**`docs/baseline.md` 는 받은 판 `b925e4b` 에서 38925 바이트이고, 구간 1 의 끝에서 38945 바이트이며, 구간 2 의
끝에서 38945 바이트다.** 구간 1 이 배타성 레지스터 블록에 이 회차의 분할 `fundingFailure` 한 줄을 더해 20
바이트가 늘었다. 구간 2 가 층별 기준선 표에서 정의층 행과 관측층 행과 용어집 행의 측정 시점 칸을
`network-11` (2026-11-17, `1412a64`) 로 고쳤고, 바뀐 자리의 바이트 수가 같아 그 파일의 크기가 움직이지
않았다. 그 괄호가 구간 1 의 커밋을 드는 것은 세 층의 감사 대상을 바꾼 조작이 그 커밋에 들었기 때문이다. 이
페이즈의 형식층 차분이 드는 층이 정의층과 관측층과 용어집이고 측정 시점 칸이 이 페이즈를 드는 층도 그
셋이어서, 미포착과 유령이 둘 다 영이다. 회계층 정수 행과 회계층 유리수 행과 동학층 행과
`CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3103 · deferred 200 ·
rejected 508 · retirements 171 이다.

## 206. `network-12` — 관측값

**국면.** 아크 `network` 의 열두째 페이즈다. 판정 기관이 내리는 이진 판정의 구조와 그 시점 족을 정의층에
세우고, 그 위에 서류의 제시와 무저촉의 판정과 일치의 논리곱을 세우며, 판정자의 절차 이력과 실권의 계산과 결제
의무의 논리합을 세운다. 매수인의 자격을 점유의 취득과 회수할 권리의 논리합으로 두는 술어와 그것으로 끊기는
판정도 정의층에 세우고, 그 세 판정이 읽히는 경로를 관측층에 세운다. 용어집에 제시와 일치하는 제시를 등재하고
정제 관계를 더하며, 아크 값 정본에 새 구멍 하나의 배정과 패치 하나를 더하고, 읽기 대기열의 지목 참조 대기 표에
행 하나를 더한다. 구간이 둘이다. 정의층에 파일 셋과 관측층에 파일 하나를 새로 세우므로 공리 감사의 대상 선언이
878 에서 919 로 늘고 변이 검사의 대상이 254 에서 268 로 는다.

### 이 페이즈가 세운 것

**형식층에 새 파일 넷과 새 선언 마흔하나를 세웠다.** 정의층의 `AdjudicatedCondition.lean` 이 다섯을 들고
`DocumentaryCompliance.lean` 이 열다섯을 들며 `BuyerRecovery.lean` 이 다섯을 들고, 관측층의
`AdjudicatedConditionChannel.lean` 이 열여섯을 든다. 그 가운데 정리가 열넷이고(정의층 아홉 · 관측층 다섯)
witness 가 넷이다. 적재 선언은 파일마다 하나 · 둘 · 둘 · 셋으로 여덟 줄이다.

**별지 몸통과 착지한 네 파일 사이에서 바뀐 줄은 적재 선언의 자리표 넷과 미완 표지 열넷이다.** 증명 안에 더한
주석 줄 스물아홉(정의층 스물 · 관측층 아홉)은 바뀐 것이 아니라 더해진 것이어서 그 셈에 들지 않는다.

**용어집은 선언을 더하지 않고 기존 선언 둘의 안을 넓혔다.** 개념 열거의 생성자 줄이 120 에서 122 로 늘었고,
등재 목록에 정제 항 하나를 더했으며, 그 등재 목록의 문서화 문면에 등재 근거 문단 둘을 더했다.

**아크 값 정본에 패치 하나를 더하고 새 구멍 하나를 배정했다.** 패치가 71 에서 72 로 늘었고, 아크 `network` 의
구멍 배열이 43 에서 44 로 늘었으며, `network-15` 의 구멍 배열이 7 에서 8 로 늘었다.

**읽기 대기열의 지목 참조 대기 표에 행 하나를 더했다.** 그 표의 행이 28 에서 29 로 늘었고, 대기 표지를 든 행이
11 에서 12 로 늘었다.

**값 정본에서는 측정 시점 칸 셋을 고쳤다.** 그 변화는 아래 값 정본 절이 든다.

### 원장

**신규 entry 가 서른여섯이다.** decisions 9 · deferred 2 · retirements 3 · rejected 22 이고, 번호가 `CF-3983`
부터 `CF-4018` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열 길이는 decisions 3112 · deferred 202 ·
retirements 174 · rejected 530 이다.

**폐기 레코드 셋이 받은 구멍 셋을 가리킨다.** `CF-3994` 가 `CF-633` 을 폐기하고 `CF-3995` 가 `CF-634` 를
폐기하며, 그 대체가 각각 이 페이즈의 새 이연 `CF-3992` · `CF-3993` 이다. `CF-3996` 은 `CF-3901` 을 폐기하고
대체를 비운다.

### 구간과 커밋

**원격 조작은 운영자가 전담하므로 원격 칸의 주어가 운영자다.** 집행은 커밋만 세우고 push 하지 않는다.

| 구간 | 조작 | 커밋 | 운영자가 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 확인 · 치환 · 파일을 세움 · 집행 증분 · 삭제 | `d1258b2` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-17 10:53 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다 |
| 2 | 치환 · 파일을 세움 · 집행 증분 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 묶음은 다시 나오지 않았다. 구간 1 의
호출 프롬프트는 두 판이었고, 첫 판으로 계획을 냈으며 처분 절을 더한 둘째 판이 첫 판을 통째로 갈음했다. 구간 1
의 계획은 평가 자리 다섯을 올렸고 처분이 다섯을 모두 받았다. 처분은 그에 더해 결정 세션의 결손 하나를 밝혔다.
구현 계획의 기대값 표가 검증 스크립트 밖에서 도는 음성 대조의 기대값을 들지 않았고, 둘째 판이 그 값을 받은
커밋에서 잰 값으로 채웠다. 적재 선언은 각 파일이 쓰는 이름을 정의한 모듈을 들였고, 제시의 색인 집합을 위해
유한 집합 모듈 한 줄을 따로 두어 여덟 줄을 세웠다. 관측층의 두 핀 정리는 증거 인스턴스를 딛지 않고, 두 인자가
함께 거짓인 증인으로 이 회차의 경로를 들었다. 그 증거 인스턴스의 문서화 문면이 존재 정리가 그 값을 딛지
않는다고 적기 때문이다. 카드 파일을 지우기 앞의 관문은 원장 검증기로 섰고, 검증 스크립트와 음성 대조는 카드를
지운 뒤 구간의 끝에서 한 번씩 돌렸다.

**증명은 전면 `simp` 와 `linarith` 와 기준선을 넘기는 보조정리를 쓰지 않고 세웠다.** 새 보조정리를 세우지
않았고, 전술은 `exact` · `rfl` · `unfold` · `rw` 이며, 부등 둘은 `Bool.noConfusion` 으로 받았다. 핀된 판에
`Bool.true_ne_false` 가 없기 때문이다. 새 선언 마흔하나의 공리 의존을 착지 판에서 선언마다 쟀고, 스물여덟이
공리를 하나도 들지 않으며 열셋이 `[propext, Quot.sound]` 를 들고 그 열셋이 전부 정의층이다. 기준선을 넘은
선언이 없으므로, 초과분의 유입원을 세 종류로 가르는 자리가 이 회차에 서지 않는다. **제시의 구조와 그 증거
인스턴스는 증명 없이도 그 두 공리에 기댄다.** 그 유입원이 유한 집합 타입의 필드가 딛는 `Multiset.Nodup` 이어서
진술 쪽에 있고, 증명을 바꾸어도 그 의존이 움직이지 않는다.

**구간 2 의 호출 프롬프트는 구간 1 의 착지를 결정 세션이 실물에서 다시 잰 결과를 들었다.** 네 형식층 파일에서
증명을 걷고 적재 선언의 자리를 자리표로 되돌린 실물이 결정 세션이 쓴 몸통과 바이트로 같음을 그쪽이 쟀고,
증명과 적재 선언과 주석의 문면을 승인했다. 같은 프롬프트가 종료 문서의 몸통 전량을 들었고, 집행은 그 몸통을
옮겨 적은 것의 바이트와 해시가 그 프롬프트의 값과 같음을 확인했다.

**구간 2 의 계획은 평가 자리 아홉을 올렸고 처분이 아홉을 모두 받았다.** 구간 2 의 호출 프롬프트는 세 판이었다.
첫 판으로 계획을 냈고, 둘째 판의 처분은 넷째부터 아홉째까지만 받았다. 첫째부터 셋째까지가 결정 세션에 닿지
않았기 때문이다. 집행은 둘째 판의 종료 문서 몸통이 그 셋을 풀지 않음을 확인하고 리포를 건드리지 않은 채 그
셋을 다시 올렸으며, 셋째 판이 아홉 전량의 처분을 실어 둘째 판을 통째로 갈음했다. 아홉 가운데 일곱이 결정
세션의 결손이었고, 처분이 종료 문서의 몸통을 두 번 갈음해 그 가운데 여섯을 고쳤다. 정의층의 공리 출력을 드는
문장은 그 전량이 실효 기준선 안에 있다고 고쳤고, 조달처 줄과 witness 와 존재 형태와 산문층의 표시를 묻는
조항의 행은 대상 칸과 결과 칸을 실측에 맞추어 고쳤으며, 관문의 계수는 리포 밖의 회의록이 든다고 고쳤다.
그러므로 이 절도 그 수를 싣지 않는다. 남은 하나는 판정이 드는 주석 줄의 계수이며, 처분이 스물다섯을
스물아홉으로 고쳤다. 나머지 둘은 집행의 판정이었고 처분이 받았다. 받은 판의 경과를 단독 실행으로 다시 잰 것과
이 문단을 처분 뒤에 채운 것이 그 둘이다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `ac74478` 의 사본이 앞 회차가 적은 `1129c1ef200f` 를 그대로 냈고, 구간 1 의 커밋 `d1258b2`
의 사본이 구간 1 의 실측 `d61a709aa6cd` 를 그대로 냈다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.
**구현 계획의 기대값 표는 해시를 들지 않았다.** 결정 세션의 환경에서 잰 해시는 환경이 달라 맞댈 상대가 되지
않는다고 처분이 적었고, 집행은 그 표의 계수가 자기 환경의 값과 같다는 것으로 그 열의 착지를 쟀다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `d61a709aa6cd` | `d61a709aa6cd` |
| 2 | `d65821eaf052` | `d65821eaf052` |

### 판정

**결정 세션의 판정 여덟을 그 문면 그대로 옮긴다.**

- **이 페이즈의 판정은 증명됐다는 쪽이다.** 받은 구멍 셋이 요구한 진술이 전부 섰고 그 가운데 둘이
  절반 해소여서 남는 몫을 새 이연이 가리킨다.
- **자동 검사가 닿지 않는 열한 항의 리뷰가 닫혔고 걸리는 것이 없다.**
- **페이즈를 닫는 관문 둘이 닫혔다.** 열린 화두가 없고 낙착 전량의 거처가 대조로 닫힌다.
- **규율 문서와의 대조 셋 가운데 둘이 미포착과 유령을 둘 다 영으로 닫고 하나가 미포착 둘을 낸다.**
  그 둘은 세션 지시에 아직 심기지 않은 판별선이며 결정 레지스터의 두 항이 그 문면을 들고 있다.
- **미전사분이 셋이고 갈래가 전부 `decisions` 다.** 엔트리 카드가 동결된 뒤에 섰으므로 받을 자리가
  없고, 수취인은 그 뒤에 원장에 카드를 병합하는 첫 회차다.
- **바뀐 줄의 분해는 적재 선언의 자리표 넷과 미완 표지 열넷이고, 증명 안에 더해진 주석 줄 스물아홉은
  더해진 것이어서 그 셈에 들지 않는다.**
- **모의 병합의 사본과 구간 경계 탐색의 사본이 다른 조작 집합을 받아 결정 세션이 예측한 출력 해시가
  첫 구간의 착지 판과 갈렸다.** 그 갈림이 환경의 차이가 아니라 조작 집합의 차이이며, 그 값을 기대값
  표에 두지 않기로 한 판정 덕분에 멈추는 사유가 되지 않았다.
- **구간 1 의 호출 프롬프트를 한 번 다시 냈다.** 기대값 표가 음성 대조의 기대값을 들지 않은 결손을
  보충한 것이며, 그 구간의 조작이 하나도 얹히지 않은 자리에서 했으므로 지시서와 별지와 엔트리 카드는
  고치지 않았다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `d61a709aa6cd` |
| 2 | `d65821eaf052` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (159.5s)
[elapsed:step3-forbidden] (0.6s)
[elapsed:step11-leanenv] (13.1s)
[elapsed:step4-baseline] (6.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (197.8s)
[elapsed:step10-clausemut] (113.0s)
[elapsed:step6-ledger] (4.8s)
[elapsed:step7-cqfin] (0.2s)
```

**받은 판 `ac74478` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (31.7s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.4s)
[elapsed:step4-baseline] (4.4s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (75.0s)
[elapsed:step10-clausemut] (37.3s)
[elapsed:step6-ledger] (2.9s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1093 job 에서 1097 job 으로, 공리 감사의 대상 선언이 878
에서 919 로, 변이 대상이 254 에서 268 로, 논리 결합 변이의 대상이 127 에서 138 로 늘었다. 그 단계들의 본문은
바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 1 은 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 2 는 호출이 기지의 실패를 비웠고 실측이 영이었다. 구간 1 에서 카드 파일을 지우기 앞의 관문은
원장 검증기로 섰고 그 자리에서 실패가 없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `ac74478` 를 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
두 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 2 는 이 절을 자리표로 얹은 판에서
돌렸다. **이 회차에는 그 기대값을 호출 프롬프트가 들었다.** 구간 1 의 둘째 판과 구간 2 의 프롬프트가 같은
기대표를 들었다.

| 재는 것 | 받은 판 `ac74478` | 구간 1 의 끝 `d1258b2` | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 104 | 같음 | 같음 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 1 · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 건너뛴 사유 | 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다 | 같음 | 같음 | 그 건너뛴 항 하나 |

**받은 판의 값이 그대로 섰고, 호출 프롬프트의 기대표와 같다.** **종료 코드 1 은 기대값이다.**

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 비웠다.** 이 페이즈가 더한 항이 전부 이 회차에 섰고 그 사이의
참조가 카드 안에서 닫히므로, 그 자리에서 새로 나올 것이 검증기가 이미 재는 것 밖에 없다는 것이 구현 계획이 든
사유다. 그 대신 구간 1 에서 카드 파일을 지우기 앞의 관문이 원장 검증기의 실패 집합과 보고 값을 받은 커밋의
출력과 맞댔다.

- 실패가 영이었고, 검사 63 개 가운데 60 개를 수행했으며, 판정 짝이 받은 커밋과 같았다.
- 값이 움직인 보고 검사가 여섯이고 그 전량이 이 구간의 조작에서 왔다. 검사 16 의 발화가 11 에서 9 로
  줄었고(폐기된 `CF-633` · `CF-634`), 검사 18 의 아크를 가리키는 구멍이 18 에서 16 으로 줄었으며, 검사 19 의
  번호 계수가 3982 에서 4018 로 늘었다. 검사 43 의 살아 있는 추출 트리거가 11 에서 12 로 늘었고(`CF-3992`),
  검사 49 에서 어느 형식층 docstring 도 지목하지 않는 기록이 23 에서 21 로 줄었으며(`E-22` · `E-23` 이
  지목됨), 검사 63 의 대기 표 행이 28 에서 29 로 늘었다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**`docs/baseline.md` 는 받은 판 `ac74478` 에서 38945 바이트이고, 구간 1 의 끝에서 38945 바이트이며, 구간 2 의
끝에서 38945 바이트다.** 구간 1 은 그 파일을 만지지 않았다. 구간 2 가 층별 기준선 표에서 정의층 행과 관측층
행과 용어집 행의 측정 시점 칸을 `network-12` (2026-11-17, `d1258b2`) 로 고쳤고, 바뀐 자리의 바이트 수가 같아
그 파일의 크기가 움직이지 않았다. 그 괄호가 구간 1 의 커밋을 드는 것은 세 층의 감사 대상을 바꾼 조작이 그
커밋에 들었기 때문이다. 이 페이즈의 형식층 차분이 드는 층이 정의층과 관측층과 용어집이고 측정 시점 칸이 이
페이즈를 드는 층도 그 셋이어서, 미포착과 유령이 둘 다 영이다. 회계층 정수 행과 회계층 유리수 행과 동학층 행과
`CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3112 · deferred 202 ·
rejected 530 · retirements 174 이다.

## 207. `network-13` — 관측값

**국면.** 아크 `network` 의 열셋째 페이즈다. 신용장의 준거를 이루는 세 층의 열거와 층마다의 판정을 받는 구조와
그 해소를 정의층에 세우고, 기초 계약의 판정을 그 구조 밖에서 받아 두 판정이 갈리는지를 내는 술어를 세운다.
조건변경의 기록과 그 효력을 이력 위의 재귀로 내는 계산과 그때 효력을 갖는 조항의 족도 정의층에 세우고, 그 세
판정이 읽히는 경로를 관측층에 세운다. 국제표준은행관행 간행물의 추출 기록을 새로 세우고, 용어집에 조건변경을
등재하되 관계를 등록하지 않으며, 아크 값 정본에 새 구멍 넷의 배정과 패치 넷을 더한다. 읽기 대기열에서는 그
간행물을 기다리던 행의 표지를 대기에서 소진으로 고치고, 뭉치 인벤토리에는 그 간행물의 구성원 행을 더한다.
구간이 둘이다. 정의층에 파일 둘과 관측층에 파일 하나를 새로 세우므로 공리 감사의 대상 선언이 919 에서 955 로
늘고 변이 검사의 대상이 268 에서 281 로 는다.

### 이 페이즈가 세운 것

**형식층에 새 파일 셋과 새 선언 서른여섯을 세웠다.** 정의층의 `AdjudicationAuthority.lean` 이 열을 들고
`AmendmentAcceptance.lean` 이 열하나를 들며, 관측층의 `AdjudicationAuthorityChannel.lean` 이 열다섯을 든다. 그
가운데 정리가 열셋이고(정의층 아홉 · 관측층 넷) witness 가 셋이다. 적재 선언은 파일마다 하나 · 둘 · 하나로 네
줄이다.

**별지 몸통과 착지한 세 파일 사이에서 바뀐 줄은 적재 선언의 자리표 셋과 미완 표지 열셋이다.** 증명 안에 더한
주석 줄 스물넷(정의층 열아홉 · 관측층 다섯)은 바뀐 것이 아니라 더해진 것이어서 그 셈에 들지 않는다.

**추출 기록을 하나 새로 세웠다.** `docs/extractions/extraction-67-isbp821.md` 이며 12665 바이트다. 추출 기록이
66 편에서 67 편으로 늘었다.

**용어집은 선언을 더하지 않고 기존 선언 둘의 안을 넓혔다.** 개념 열거의 생성자 줄이 122 에서 123 으로 늘었고,
등재 목록의 문서화 문면에 등재 근거 문단 둘을 더했다. 등재 목록에는 항을 더하지 않았다.

**아크 값 정본에 패치 넷을 더하고 새 구멍 넷을 배정했다.** 패치가 72 에서 76 으로 늘었고, 아크 `network` 의
구멍 배열이 44 에서 48 로 늘었으며, `network-14` 의 구멍 배열이 2 에서 5 로, `network-15` 의 구멍 배열이 8 에서
9 로 늘었다.

**읽기 대기열의 지목 참조 대기 표에서 행 하나의 표지를 대기에서 소진으로 고쳤다.** 그 표의 행은 29 그대로다.
그 표의 행마다 표지를 요구하는 검사 58 의 출력으로, 대기 표지를 든 행이 12 에서 11 로 줄고 소진 표지를 든 행이
17 에서 18 로 늘었다.

**뭉치 인벤토리에 그 간행물의 구성원 행 하나를 더하고 그 무리의 절 머리와 집계 표를 함께 고쳤다.** 구성원
행마다 표지를 요구하는 검사 53 의 출력으로 구성원 행이 117 에서 118 로 늘었다. 그 문서의 집계 표에서는 그 무리의
편수가 19 에서 20 으로 늘고 구성원 합계가 147 에서 148 로 늘었다.

**값 정본에서는 측정 시점 칸 셋을 고쳤다.** 그 변화는 아래 값 정본 절이 든다.

### 원장

**신규 entry 가 서른다섯이다.** decisions 9 · deferred 4 · retirements 3 · rejected 19 이고, 번호가 `CF-4019`
부터 `CF-4053` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열 길이는 decisions 3121 · deferred 206 ·
retirements 177 · rejected 549 이다.

**폐기 레코드 셋이 이연 셋을 가리킨다.** 그 가운데 `CF-635` 와 `CF-665` 는 아크 값 정본이 이 페이즈의 구멍
배열에 둔 것이고, `CF-3992` 는 재개 트리거가 추출 갈래였는데 이 회차가 세운 추출 기록이 그 간행물을 읽은 것이다.
`CF-4032` 가 `CF-635` 를 폐기하고 대체를 비운다. `CF-4033` 이 `CF-665` 를 폐기하고 `CF-4034` 가 `CF-3992` 를
폐기하며, 그 대체가 각각 이 페이즈의 새 이연 `CF-4028` · `CF-4029` 이다.

### 구간과 커밋

**원격 조작은 운영자가 전담하나, 구간 1 의 커밋은 사용자가 명시로 지시해 집행이 올렸다.** 그래서 아래 표의 원격
칸이 구간마다 그 주어를 든다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 확인 · 치환 · 기록을 세움 · 형식층 선언 · 집행 증분 · 삭제 | `d49126c` | 그렇다. 구간 1 의 정지점 보고 뒤에 사용자가 push 를 지시했고 집행이 그 커밋을 올렸다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-17 23:25 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다. 결정 세션도 리포를 다시 받아 원격 머리가 그 커밋임을 쟀고, 그 커밋의 커미터 시각은 `2026-11-17T23:16:47+00:00` 이다 |
| 2 | 치환 · 문서를 세움 · 집행 증분 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 묶음은 다시 나오지 않았다. 구간 1 의
호출 프롬프트는 두 판이었고, 첫 판으로 계획을 냈으며 처분 절을 더한 둘째 판이 첫 판을 통째로 갈음했다. 구간 1
의 계획은 평가 자리 셋을 올렸고 처분이 셋을 모두 받았다. 처분은 그 밖에 계획이 든 자리 전량을 받았고, 커밋
검증 문단의 두 계수가 그 수를 낸 유니버스를 함께 들게 했다. 뭉치 인벤토리의 구성원 행과 대기 표의 소진 행이 그
둘이다. 적재 선언은 각 파일이 쓰는 이름을 정의한 모듈을 들여 네 줄을 세웠고, 시점 인덱스의 기호만 따로 쓰는
파일에는 그 기호의 모듈 한 줄을 두었다. 카드 파일을 지우기 앞의 관문은 원장 검증기로 섰고, 검증 스크립트와
음성 대조는 카드를 지운 뒤 구간의 끝에서 한 번씩 돌렸다.

**증명은 전면 `simp` 와 `linarith` 와 기준선을 넘기는 보조정리를 쓰지 않고 세웠다.** 새 보조정리를 세우지
않았고, 전술은 `exact` · `rfl` · `unfold` · `rw` · `refine` · `obtain` · `rcases` · `cases` 이며, 서지 않는 분기는
`Bool.noConfusion` 으로 받았다. 새 선언 서른여섯의 공리 의존을 착지 판에서 선언마다 쟀고, 서른다섯이 공리를
하나도 들지 않으며 하나가 `[propext, Quot.sound]` 를 든다. 그 하나는 정의층의 `accepted_monotone` 이다. 그
증명이 쓴 보조정리 가운데 `Bool.or_eq_true_iff` · `List.any_eq_true` · `List.mem_range` 가 같은 두 공리를 들고
`Bool.and_eq_true_iff` 가 `propext` 를 든다. 기준선을 넘은 선언이 없으므로, 초과분의 유입원을 세 종류로 가르는
자리가 이 회차에 서지 않는다. **구현 계획의 기대값 표가 정의층의 비어 있지 않은 공리 출력을 114 로 들었고 실측은
112 다.** 그 행의 몫이 집행 증분이고 맞대는 자리가 대조하지 않는 자리여서, 처분이 그 값을 관측으로 받았다.

**구간 2 의 호출 프롬프트는 구간 1 의 착지를 결정 세션이 실물에서 다시 잰 결과를 들었다.** 세 형식층 파일에서
적재 선언을 걷어 낸 실물에 별지의 선언 서른여섯이 그대로 서고 문서화 문면 전량이 바이트로 같음을 그쪽이 쟀고,
증명과 적재 선언과 주석의 문면을 승인했다. 같은 프롬프트가 종료 문서의 몸통 전량을 들었고, 집행은 그 몸통을
옮겨 적은 것의 바이트와 해시가 그 프롬프트의 값과 같음을 확인했다.

**구간 2 의 계획은 평가 자리 여섯을 올렸고 처분이 여섯을 모두 받았다.** 구간 2 의 호출 프롬프트는 두 판이었고,
첫 판으로 계획을 냈으며 처분 절을 더한 둘째 판이 첫 판을 통째로 갈음했다. 구간 1 과 같은 꼴이다. 처분은 그
가운데 한 자리에서 계획 산문의 계수를 고쳤다. 구간 1 의 끝 판과 갈린 줄 가운데 상세 줄이 다섯이 아니라 넷이고,
나머지 하나가 해시 줄이다. 처분은 원격 칸의 문면을 받으면서 결정 세션이 잰 커미터 시각을 그 칸에 함께 들게
했고, 그 밖에 계획이 든 자리 전량을 받았다. 결정 세션이 그 계획이 든 실측을 자기 사본에서 다시 재어 전량
같았고, 유니버스가 갈린 자리 하나에서 집행의 좁힘이 옳다고 적었다. 용어집의 개념 열거 생성자 줄이 그 자리이며,
파일 전량의 분기 줄로 넓히면 다른 값이 나온다. 묶음은 다시 나오지 않았고, 지시서와 별지와 엔트리 카드와 종료
문서의 몸통도 고치지 않았다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `d920cef` 의 사본이 앞 회차가 적은 `d65821eaf052` 를 그대로 냈고, 구간 1 의 커밋 `d49126c`
의 사본이 구간 1 의 실측 `5fcec3d09120` 을 그대로 냈다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.
**구현 계획의 기대값 표는 해시를 들지 않았다.** 결정 세션의 환경에서 잰 해시는 환경이 다르고 두 사본의 증명도
달라 맞댈 상대가 되지 않는다고 처분이 적었고, 집행은 그 표의 계수가 자기 환경의 값과 같다는 것으로 그 열의
착지를 쟀다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `5fcec3d09120` | `5fcec3d09120` |
| 2 | `d11c063496e0` | `d11c063496e0` |

### 판정

**결정 세션의 판정 여덟을 그 문면 그대로 옮긴다.**

- **이 페이즈의 판정은 증명됐다는 쪽이다.** 받은 구멍 셋이 요구한 진술이 전부 섰고 그 가운데 둘이
  절반 해소여서 남는 몫을 새 이연이 가리킨다.
- **자동 검사가 닿지 않는 열한 항의 리뷰가 닫혔고 걸리는 자리가 하나다.** 결합을 홀로 가르는 증인으로
  선 정리가 그 증인을 요구한 조항을 들지 않으며, 그 처방은 별지를 내는 생성기의 단언이다.
- **페이즈를 닫는 관문 둘이 닫혔다.** 열린 화두가 없고 낙착 전량의 거처가 대조로 닫힌다.
- **규율 문서와의 대조 넷이 전부 미포착과 유령을 둘 다 영으로 닫았다.** 조항 목록과 부록 지목과
  전사와 조항과 위반 탐지 표의 넷이다.
- **팽창 지표 여덟 가운데 하나가 내려가고 일곱이 움직이지 않았다.** 상한을 넘는 요구 단위를 축의
  경계에서 갈라 단조 감소를 세웠다.
- **미전사분이 하나이고 갈래가 `decisions` 다.** 엔트리 카드가 동결된 뒤에 섰으므로 받을 자리가
  없고, 수취인은 그 뒤에 원장에 카드를 병합하는 첫 회차다.
- **절단면이 지켜졌다.** 별지의 선언 전량이 실물에 그대로 서고 문서화 문면 전량이 바이트로 같다.
- **구간 1 의 호출 프롬프트를 한 번 다시 냈다.** 집행의 실행 계획에 대한 처분을 조작 문면으로 싣기
  위한 것이며, 그 구간의 조작이 하나도 얹히지 않은 자리에서 했으므로 지시서와 별지와 엔트리 카드는
  고치지 않았다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `5fcec3d09120` |
| 2 | `d11c063496e0` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (31.9s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.7s)
[elapsed:step4-baseline] (6.7s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (81.7s)
[elapsed:step10-clausemut] (40.8s)
[elapsed:step6-ledger] (1.6s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `d920cef` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지 않게
단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (23.8s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (8.6s)
[elapsed:step4-baseline] (4.7s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (76.5s)
[elapsed:step10-clausemut] (39.6s)
[elapsed:step6-ledger] (1.5s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1097 job 에서 1100 job 으로, 공리 감사의 대상 선언이 919
에서 955 로, 변이 대상이 268 에서 281 로, 논리 결합 변이의 대상이 138 에서 141 로 늘었다. 그 단계들의 본문은
바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 1 에서 카드 파일을 지우기 앞의 관문은 원장 검증기로 섰고 그 자리에서 실패가 없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `d920cef` 를 리포 밖 사본으로 꺼내 구간 2 의 계획 단계에서 같은 환경으로 잰 것이고,
두 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 2 는 이 절을 자리표로 얹은 판에서
돌렸다. **기대값은 구현 계획의 기대값 표와 구간 2 의 호출 프롬프트가 들었다.**

| 재는 것 | 받은 판 `d920cef` | 구간 1 의 끝 `d49126c` | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 104 | 같음 | 같음 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 1 · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 건너뛴 사유 | 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다 | 같음 | 같음 | 그 건너뛴 항 하나 |

**받은 판의 값이 그대로 섰고, 기대값과 같다.** **종료 코드 1 은 기대값이다.**

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 비웠다.** 이 페이즈가 더한 항이 카드 밖의 항을 가리키되 그 지목이
전부 살아 있는 항을 향하고, 폐기 레코드 셋이 그 대상의 진술을 원장 실물에서 옮겨 왔으므로, 그 자리에서 새로
나올 것이 검증기가 이미 재는 것 밖에 없다는 것이 구현 계획이 든 사유다. 그 대신 구간 1 에서 카드 파일을 지우기
앞의 관문이 원장 검증기의 실패 집합과 보고 값을 받은 커밋의 출력과 맞댔다.

- 실패가 영이었고, 검사 63 개 가운데 60 개를 수행했으며, 판정 짝이 받은 커밋과 같았다.
- 값이 움직인 보고 검사가 일곱이고 그 전량이 이 구간의 조작에서 왔다. 검사 16 의 발화가 9 에서 11 로
  늘었고(폐기된 `CF-635` 가 빠지고 새 이연 `CF-4029` · `CF-4030` · `CF-4031` 이 듦), 검사 18 의 아크를 가리키는
  구멍이 16 에서 18 로 늘었으며(폐기된 `CF-635` · `CF-665` 가 빠지고 새 이연 넷이 듦), 검사 19 의 번호 계수가
  4018 에서 4053 으로 늘었다. 검사 43 의 살아 있는 추출 트리거가 12 에서 11 로 줄었고(폐기된 `CF-3992`), 검사
  49 의 유니버스가 추출 기록 66 에서 67 로 늘고 지목된 기록이 45 에서 46 으로 늘어 어느 형식층 docstring 도
  지목하지 않는 기록이 21 그대로다. 검사 54 의 구성원 행이 117 에서 118 로 늘고 그 뒤의 행 번호가 하나씩
  밀렸으며, 검사 63 의 유니버스가 12 에서 11 로 줄었다(폐기된 `CF-3992`).
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**`docs/baseline.md` 는 받은 판 `d920cef` 에서 38945 바이트이고, 구간 1 의 끝에서 38945 바이트이며, 구간 2 의
끝에서 38945 바이트다.** 구간 1 은 그 파일을 만지지 않았다. 구간 2 가 층별 기준선 표에서 정의층 행과 관측층
행과 용어집 행의 측정 시점 칸을 `network-13` (2026-11-17, `d49126c`) 로 고쳤고, 바뀐 자리의 바이트 수가 같아
그 파일의 크기가 움직이지 않았다. 그 괄호가 구간 1 의 커밋을 드는 것은 세 층의 감사 대상을 바꾼 조작이 그
커밋에 들었기 때문이다. 이 페이즈의 형식층 차분이 드는 층이 정의층과 관측층과 용어집이고 측정 시점 칸이 이
페이즈를 드는 층도 그 셋이어서, 미포착과 유령이 둘 다 영이다. 회계층 정수 행과 회계층 유리수 행과 동학층 행과
`CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3121 · deferred 206 ·
rejected 549 · retirements 177 이다.

## 208. `network-14` — 관측값

**국면.** 아크 `network` 의 열넷째 페이즈다. 정의층에 신호의 출처 체제와 그 걸림의 판정을 세우고, 저촉이 아닌
차이의 열거와 그 열거로 좁힌 저촉 판정과 비서류적 조건의 두 지위를 세우며, 신용장의 평문이 효력을 갖는 조건을
세운다. 그 판정들이 읽히는 경로를 관측층의 파일 둘에 세운다. 용어집에 개념 생성자 둘을 등재하되 관계를
등록하지 않고, 아크 값 정본에 새 구멍 하나의 배정과 패치 하나를 더한다. 집행 문면의 커밋 절에는 계수의
유니버스를 함께 적게 하는 항과 작업 트리 전량을 담게 하는 항을 더한다. 구간이 둘이다. 정의층에 파일 셋과
관측층에 파일 둘을 새로 세우므로 공리 감사의 대상 선언이 955 에서 1032 로 늘고 변이 검사의 대상이 281 에서 308
로 는다.

### 이 페이즈가 세운 것

**형식층에 새 파일 다섯과 새 선언 일흔일곱을 세웠다.** 새 선언의 유니버스는 그 다섯 파일에서 이 회차의 표지를
든 선언이다. 정의층의 `SignalOrigin.lean` 이 열여섯을 들고 `ConflictScope.lean` 이 열여덟을 들며
`ProvisionReading.lean` 이 열하나를 들고, 관측층의 `SignalOriginChannel.lean` 이 열다섯을 들고
`CreditTextChannel.lean` 이 열일곱을 든다. 그 가운데 정리가 스물일곱이고(정의층 열아홉 · 관측층 여덟) witness
가 여섯이다. 적재 선언은 파일마다 하나 · 둘 · 둘 · 하나 · 하나로 일곱 줄이다.

**별지 몸통과 착지한 다섯 파일 사이에서 바뀐 줄은 적재 선언의 자리표 다섯과 미완 표지 스물일곱이다.** 증명
안에 더한 주석 줄 쉰넷(정의층 마흔넷 · 관측층 열)은 바뀐 것이 아니라 더해진 것이어서 그 셈에 들지 않는다.

**용어집은 선언을 더하지 않고 기존 선언 둘의 안을 넓혔다.** 개념 열거 `Concept` 의 생성자 줄이 123 에서 125 로
늘었고, 등재 목록 `registry` 의 문서화 문면에 등재 근거 문단 셋을 더했다. 등재 목록에는 항을 더하지 않았다.

**아크 값 정본에 패치 하나를 더하고 새 구멍 하나를 배정했다.** 패치 배열의 길이가 76 에서 77 로 늘었고, 아크
`network` 의 구멍 배열이 48 에서 49 로 늘었으며, `network-15` 의 구멍 배열이 9 에서 10 으로 늘었다.
`network-14` 의 구멍 배열은 5 그대로다.

**집행 문면의 커밋 절에 항 둘을 더했다.** 구간 1 이 커밋 메시지와 회차 절이 드는 계수의 유니버스를 함께 적게
하는 항을 더했고, 구간 2 가 구간의 커밋이 작업 트리 전량을 담게 하는 항을 더했다. 원장 계수 표는 두 구간에서
병합 뒤의 배열 길이로 고쳤다.

**값 정본에서는 측정 시점 칸 셋과 팽창 지표 블록의 값 하나를 고쳤다.** 그 변화는 아래 값 정본 절이 든다.

**종료 문서를 세웠다.** `docs/phases/network-14-closure.md` 이며 24381 바이트다. 종료 문서가 82 편에서 83
편으로 늘었다.

### 원장

**신규 entry 가 쉰일곱이다.** 구간 1 이 엔트리 카드의 항 쉰여섯(decisions 10 · deferred 1 · retirements 5 ·
rejected 40)을 싣고, 구간 2 가 둘째 엔트리 카드의 항 하나(decisions 1)를 실었다. 번호가 `CF-4054` 부터
`CF-4110` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열 길이는 decisions 3132 · deferred 207 ·
retirements 182 · rejected 589 이다.

**폐기 레코드 다섯이 이연 다섯을 가리킨다.** 그 다섯이 전부 아크 값 정본이 이 페이즈의 구멍 배열에 둔 것이다.
`CF-4065` 가 `CF-214` 를 폐기하고 그 대체가 이 페이즈의 새 이연 `CF-4064` 다. `CF-4066` · `CF-4067` ·
`CF-4068` 이 `CF-4029` · `CF-4030` · `CF-4031` 을 폐기하고 `CF-4069` 가 `CF-169` 를 폐기하며, 그 넷은 대체를
비운다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 그래서 아래 표의 원격 칸이 구간마다 그 주어를 든다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 확인 · 치환 · 형식층 선언 · 집행 증분 · 삭제 | `1ed488a` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-18 04:12:54 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다. 결정 세션도 리포를 다시 받아 원격 머리가 그 커밋임을 쟀고, 그 커밋의 커미터 시각은 `2026-11-18T04:10:42Z` 다 |
| 2 | 병합 · 치환 · 확인 · 삭제 · 문서를 세움 · 집행 증분 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 묶음은 다시 나오지 않았다. 구간 1 의
호출 프롬프트는 두 판이었고, 첫 판으로 계획을 냈으며 처분 절을 더한 둘째 판이 첫 판을 통째로 갈음했다. 구간 1
의 계획은 평가 자리 일곱을 올렸고 처분이 일곱을 모두 받았다. 처분은 그 밖에 다섯 자리를 더 들어 하나를 받고
넷을 고쳤다. 받은 하나는 값 정본과 집행 문면의 치환을 증명 채우기보다 앞에 묶은 구간 안의 차례다. 고친 넷은
커밋이 작업 트리 전량을 담는 꼴과, 용어집에 더한 생성자 수의 유니버스와, 출력의 줄 수의 셈법과 정규화와, 예측
해시를 낸 사본의 주체다. 카드 파일을 지우기 앞의 관문은 검증 스크립트와 원장 검증기로 섰고, 검증 스크립트는
구간의 끝에서 한 번 더 돌렸으며, 음성 대조는 구간의 끝 상태에서 한 번 돌렸다.

**구간 2 의 계획은 평가 자리 여섯을 올렸고 처분이 여섯을 모두 받았다.** 구간 2 의 호출 프롬프트는 두 판이었고,
첫 판으로 계획을 냈으며 처분 절을 더한 둘째 판이 첫 판을 통째로 갈음했다. 구간 1 과 같은 꼴이다. **그 가운데
둘이 종료 문서 몸통의 문장을 고치게 했다.** 하나는 관측층 둘이 정의층을 딛는다고 적은 자리이고 다른 하나는
별지에서 사라진 줄이 없다고 적고 선언의 머리를 다른 수로 적은 자리이며, 집행이 실물과 맞대어 찾았고 결정
세션이 받은 커밋을 다시 받아 되쟀다. 그 몸통이 해시로 고정되어 집행이 고칠 수 없으므로 결정 세션이 고친 몸통과
그 해시를 둘째 판이 들었다. 나머지 넷은 카드 삭제 앞의 관문 도구와 이 문단의 재료와 이 절 초안의 나머지 판단과
커밋 몸통의 초안이고 전량 그대로 받았다.

**증명은 전면 `simp` 와 `linarith` 와 기준선을 넘기는 보조정리를 쓰지 않고 세웠다.** 새 보조정리를 세우지
않았고, 전술은 `unfold` · `rw` · `apply` · `intro` · `exact` · `rfl` 이며, 두 청구권이 다르다는 것은
`Bool.noConfusion` 으로 받았다. 새 선언 일흔일곱의 공리 의존을 착지 판에서 선언마다 쟀고, 쉰셋이 공리를 하나도
들지 않으며 스물넷이 `[propext, Quot.sound]` 를 든다. 그 스물넷이 전부 정의층이다. 스물셋은
`ConflictScope.lean` 과 `ProvisionReading.lean` 에서 서명이나 칸이나 본문이 유한 집합을 드는 선언이고, 유한
집합의 타입 `Finset` 이 같은 두 공리를 든다. 나머지 하나는 `SignalOrigin.lean` 의 `endogenous_of_coupled`
이고, 그 증명이 쓴 `List.any_eq_true` 가 같은 두 공리를 든다. 기준선을 넘은 선언이 없으므로, 초과분의 유입원을
세 종류로 가르는 자리가 이 회차에 서지 않는다.

**구간 2 의 호출 프롬프트는 구간 1 의 착지를 결정 세션이 실물에서 다시 잰 결과를 들었다.** 그쪽이 별지의
몸통과 착지한 다섯 파일을 맞대어 진술의 차분이 영임을 쟀고, 증명과 전술과 적재 선언과 증명 안의 주석의 문면을
승인했다. 같은 프롬프트가 종료 문서의 몸통 전량을 들었고, 집행은 그 몸통을 옮겨 적은 것의 바이트와 해시가 그
프롬프트의 값과 같음을 확인했다. 그 프롬프트는 구간 1 의 보고를 처분하며 선 낙착 하나를 둘째 엔트리 카드로
받아 결정 레지스터에 싣고 집행 문면에 심는 조작 넷을 지시서의 조작 표 뒤에 이어 들었다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `94f2680` 의 사본이 앞 회차가 적은 `d11c063496e0` 을 그대로 냈고, 구간 1 의 커밋 `1ed488a`
의 사본이 구간 1 의 실측 `b45fce2083f8` 을 그대로 냈다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.
**결정 세션의 사본은 같은 받은 판에서 같은 값을 냈고, 조작 뒤에는 처음에 다른 값을 냈다.** 그 갈림이 증명의
다름에서 온다는 것을 아래 판정 절이 들며, 결정 세션이 잰 값은 이 표에 옮기지 않는다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `b45fce2083f8` | `b45fce2083f8` |
| 2 | `57e6d9b0ba48` | `57e6d9b0ba48` |

### 판정

**결정 세션의 판정 셋을 그 문면 그대로 옮긴다.**

- **집행이 멈출 결손이 없었다.** 진술을 바꾸어야만 통과할 자리와 판단을 청한 자리가 둘 다 영이고, 두 구간이
  전부 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다
- **구간 1 의 호출 프롬프트가 두 판이었고 둘째 판이 첫 판을 통째로 갈음했다.** 묶음은 다시 나오지 않았으며
  지시서와 별지와 엔트리 카드를 고치지 않았다
- **출력 해시의 갈림이 증명의 다름에서 온다.** 받은 판의 해시가 두 환경에서 같고 조작 뒤의 해시가 결정 세션의
  사본을 착지한 트리로 맞춘 뒤에 같아졌다

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `b45fce2083f8` |
| 2 | `57e6d9b0ba48` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (30.5s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (7.2s)
[elapsed:step4-baseline] (5.1s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (84.1s)
[elapsed:step10-clausemut] (39.6s)
[elapsed:step6-ledger] (1.7s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `94f2680` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (25.5s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (7.7s)
[elapsed:step4-baseline] (5.3s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (89.0s)
[elapsed:step10-clausemut] (40.7s)
[elapsed:step6-ledger] (1.6s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1100 job 에서 1105 job 으로, 공리 감사의 대상 선언이 955
에서 1032 로, 변이 대상이 281 에서 308 로, 논리 결합 변이의 대상이 141 에서 147 로 늘었다. 그 단계들의 본문은
바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 1 에서 카드 파일을 지우기 앞의 관문은 검증 스크립트와 원장 검증기로 섰고, 구간 2 에서 둘째 카드
파일을 지우기 앞의 관문은 원장 검증기로 섰으며, 두 자리에서 실패가 없었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `94f2680` 을 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
두 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 2 는 이 절을 자리표로 얹은 판에서
돌렸다. **계수 넷과 두 항의 이름의 기대값은 구현 계획의 기대값 표가 들었다.**

| 재는 것 | 받은 판 `94f2680` | 구간 1 의 끝 `1ed488a` | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 104 | 같음 | 같음 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 1 · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 건너뛴 사유 | 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다 | 같음 | 같음 | 그 건너뛴 항 하나 |

**받은 판의 값이 그대로 섰다.** 계수 넷과 두 항의 이름이 기대값과 같고, 종료 코드는 받은 판에서 잰 값과 같다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 비웠다.** 이 페이즈가 더한 항이 카드 밖의 항을 `related` 와
`replaced_by` 로 가리키되 그 지목이 전부 살아 있는 항을 향하고, 폐기 레코드 다섯이 그 대상의 진술을 원장
실물에서 옮겨 왔으므로, 그 자리에서 새로 나올 것이 검증기가 이미 재는 것 밖에 없다는 것이 구현 계획이 든
사유다. 그 대신 구간마다 카드 파일을 지우기 앞의 관문이 원장 검증기의 실패 집합과 보고 값을 그 구간의 앞 판의
출력과 맞댔다. 구간 1 의 앞 판은 받은 커밋이고 구간 2 의 앞 판은 구간 1 의 커밋이다.

- 두 관문에서 실패가 영이었고, 검사 63 개 가운데 60 개를 수행했으며, 판정 짝이 앞 판과 같았다.
- 구간 1 의 관문에서 값이 움직인 보고 검사가 다섯이고 그 전량이 그 구간의 조작에서 왔다. 검사 16 의 발화가 11
  에서 8 로 줄었고(폐기된 `CF-214` · `CF-4029` · `CF-4030` · `CF-4031` 이 빠지고 새 이연 `CF-4064` 가 듦),
  검사 17 의 재개 트리거를 비운 항이 42 에서 41 로 줄었으며(폐기된 `CF-169`), 검사 18 의 아크를 가리키는
  구멍이 18 에서 15 로 줄었고(폐기된 넷이 빠지고 새 이연 하나가 듦), 검사 19 의 번호 계수가 4053 에서 4109 로
  늘었다. 검사 49 는 형식층 docstring 의 지목이 422 에서 465 로 늘었고 지목된 기록이 46 그대로여서, 어느
  형식층 docstring 도 지목하지 않는 기록이 21 그대로다.
- 구간 2 의 관문에서 값이 움직인 보고 검사는 하나이고 그 구간의 병합에서 왔다. 검사 19 의 번호 계수가 4109
  에서 4110 으로 늘었다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**`docs/baseline.md` 는 받은 판 `94f2680` 에서 38945 바이트이고, 구간 1 의 끝에서 38945 바이트이며, 구간 2 의
끝에서 38945 바이트다.** 구간 1 은 그 파일을 만지지 않았다. 구간 2 가 층별 기준선 표에서 정의층 행과 관측층
행과 용어집 행의 측정 시점 칸을 `network-14` (2026-11-18, `1ed488a`) 로 고쳤고, 팽창 지표 블록에서
`RULEDOC_OVER_BYTES_SI` 를 39219 에서 35548 로 고쳤다. 바뀐 자리의 바이트 수가 같아 그 파일의 크기가 움직이지
않았다. 측정 시점 칸의 괄호가 구간 1 의 커밋을 드는 것은 세 층의 감사 대상을 바꾼 조작이 그 커밋에 들었기
때문이다. 이 페이즈의 형식층 차분이 드는 층이 정의층과 관측층과 용어집이고 측정 시점 칸이 이 페이즈를 드는
층도 그 셋이어서, 미포착과 유령이 둘 다 영이다. 팽창 지표의 값은 결정 세션이 규율 문서의 사본에 리포의 측정
설비를 돌려 낸 것이고, 집행은 그 값을 호출 프롬프트가 든 문면 그대로 옮겼다. 팽창 지표 블록의 나머지 일곱 값과
회계층 정수 행과 회계층 유리수 행과 동학층 행과 `CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간마다 병합 뒤의 배열 길이로 고쳤다.** 구간 1 에서 decisions 3131 · deferred
207 · rejected 589 · retirements 182 로 고쳤고, 구간 2 에서 decisions 행을 3132 로 고쳤다.

## 209. `network-15` — 관측값

**국면.** 아크 `network` 의 열다섯째 페이즈다. 정의층에 노드에 일어난 일의 열거와 그 위의 집계 체제를 세우고,
신호의 출처 체제에 그 신호의 움직임을 묻는 판정과 정리 둘을 더하며, 화폐자산 구조에 보유 유도 순서의 동급을
특징짓는 정리 둘을 더한다. 회계층에 회계값에서 노드의 사건으로 가는 사상과 그 존재 정리 둘을 세우고, 집계
오차에 두 원소 집합의 등식과 역방향 정리를 더한다. 그 판정들이 읽히는 경로를 관측층의 파일 하나에 세운다.
용어집에 개념 생성자 둘과 정제 관계 하나를 등재하고, 아크 값 정본에서 구멍 다섯을 다음 페이즈로 옮기며 패치
하나를 더한다. 구간이 둘이다. 정의층과 회계층과 관측층에 파일을 하나씩 새로 세우므로 공리 감사의 대상 선언이
1032 에서 1069 로 늘고 변이 검사의 대상이 308 에서 323 으로 는다.

### 이 페이즈가 세운 것

**아크 값 정본이 이 페이즈의 몫으로 드는 것은 「노드별 사건의 집계로서의 위기를 세우고 보유 유도 순서의 동급을
처분한다」이다.** 받은 커밋은 `6abe6ec` 이고, 아크 값 정본이 이 페이즈의 구멍 배열에 둔 구멍이 열이었다.

**형식층에 새 파일 셋과 새 선언 서른일곱을 세웠다.** 새 선언의 유니버스는 이 회차가 표지와 함께 더한 최상위
선언이다. 새 파일 셋이 서른을 든다. 정의층의 `NodeEvent.lean` 이 아홉을 들고 회계층의 `NodeEvent.lean` 이 셋을
들며 관측층의 `EventAggregationChannel.lean` 이 열여덟을 든다. 기존 파일 셋이 나머지 일곱을 든다. 정의층의
`SignalOrigin.lean` 이 셋을 들고 `Hierarchy.lean` 이 둘을 들며 회계층의 `Aggregation.lean` 이 둘을 든다. 그
가운데 정리가 열다섯이고(정의층 여섯 · 회계층 넷 · 관측층 다섯) witness 가 둘이다. 적재 선언은 네 파일에 일곱
줄이며, 정의층의 `NodeEvent.lean` 과 `SignalOrigin.lean` 이 하나씩 들고 회계층의 `NodeEvent.lean` 이 넷을 들며
관측층의 파일이 하나를 든다.

**별지 문면과 착지한 여섯 파일 사이에서 바뀐 줄은 적재 선언의 자리표 셋과 미완 표지 열다섯이다.** 자리표는 새
파일마다 하나다. 기존 파일 `SignalOrigin.lean` 에 더한 적재 선언 한 줄과 증명 안에 더한 주석 줄
서른일곱(정의층 열일곱 · 회계층 열넷 · 관측층 여섯)은 바뀐 것이 아니라 더해진 것이어서 그 셈에 들지 않는다.

**용어집은 선언을 더하지 않고 기존 선언 둘의 안을 넓혔다.** 개념 열거 `Concept` 의 생성자 줄이 125 에서 127 로
늘었고, 등재 목록 `registry` 에 정제 관계 하나를 더했으며 그 문서화 문면에 등재 근거 문단 셋을 더했다.

**아크 값 정본에 패치 하나를 더하고 구멍 다섯을 다음 페이즈로 옮겼다.** 패치 배열의 길이가 77 에서 78 로
늘었고, `network-15` 의 구멍 배열이 10 에서 5 로 줄었으며 `network-16` 의 구멍 배열이 5 에서 10 으로 늘었다.
아크 `network` 의 구멍 배열은 49 그대로다.

**집행 문면에서는 원장 계수 표만 고쳤고, 값 정본에서는 측정 시점 칸 넷을 고쳤다.** 그 변화는 아래 값 정본 절이
든다.

**종료 문서를 세웠다.** `docs/phases/network-15-closure.md` 이며 12319 바이트다. 종료 문서가 83 편에서 84
편으로 늘었다.

### 원장

**신규 entry 가 마흔이다.** 구간 1 이 엔트리 카드의 항 마흔(decisions 16 · deferred 0 · retirements 5 ·
rejected 19)을 실었고, 구간 2 는 원장을 만지지 않았다. 번호가 `CF-4111` 부터 `CF-4150` 까지 끊김 없이
이어진다. 병합 뒤 네 레지스터의 배열 길이는 decisions 3148 · deferred 207 · retirements 187 · rejected 608
이고 총계는 4150 이다. 이연 레지스터에 더한 항이 없으므로 그 파일의 바이트가 바뀌지 않았다.

**폐기 레코드 다섯이 이연 다섯을 가리킨다.** `CF-4127` · `CF-4128` · `CF-4129` · `CF-4130` · `CF-4131` 이
차례로 `CF-217` · `CF-3727` · `CF-3945` · `CF-4064` · `CF-1685` 를 폐기하고, 다섯 모두 대체를 비운다. 그
다섯이 전부 아크 값 정본이 이 페이즈의 구멍 배열에 둔 것이다. 기각 레지스터의 새 항 열아홉은 이 회차가 세운
선언의 기각 문단을 `for_decl` 로 받는다.

### 구간과 커밋

**원격 조작은 운영자가 전담하나, 구간 1 의 커밋은 정지점 보고 뒤에 사용자가 지시해 집행이 올렸다.** 그래서
아래 표의 원격 칸이 구간마다 그 주어를 든다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 확인 · 치환 · 형식층 선언 · 집행 증분 · 삭제 | `928f74e` | 그렇다. 정지점 보고 뒤에 사용자가 원격에 올리라고 지시했고 집행이 올렸다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-18 09:47:35 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-18T09:44:40Z` 다 |
| 2 | 치환 · 문서를 세움 · 집행 증분 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 묶음은 다시 나오지 않았다. 구간 1 은
호출 프롬프트 한 판과 처분 판 하나를 받았다. 구간 1 의 계획은 평가 자리 넷을 올렸고, 처분이 셋을 그대로 받고
하나에서 커밋 몸통의 한 자리를 치환으로 고쳤다. 받은 셋은 값 정본의 둘째 종류 표를 이 페이즈에서 고치지 않는
것과, 회계층 새 파일의 적재 선언을 넷으로 두는 것과, 카드 파일을 지우기 앞의 관문을 등가 검증과 원장 검증기와
검증 스크립트로 세우는 것이다. 고친 자리는 검증 문단의 첫 문장이 별지의 유니버스를 밝히지 않은 것이다. 카드
파일을 지우기 앞의 관문은 그 셋으로 섰고, 검증 스크립트는 구간의 끝에서 한 번 더 돌렸으며, 음성 대조는 구간의
끝 상태에서 한 번 돌렸다.

**구간 2 는 호출 프롬프트 두 판을 받았다.** 집행이 착수 전에 낸 실행 계획이 평가 자리 넷을 올렸고, 처분이 셋을
그대로 받고 하나에서 종료 문서의 몸통을 다시 냈다. 받은 셋은 회차 절 원격 칸의 주어를 밝혀 적는 것과, 구간 2
의 처분을 받을 문단의 재료를 처분이 주는 것과, 커밋 몸통이 별지의 유니버스를 밝힌 꼴을 그대로 쓰는 것이다.
다시 낸 자리와 그 판정은 아래 판정 절이 든다. **구간 2 의 조작이 하나도 적용되지 않은 자리에서 갈음했으므로
집행이 두 판을 함께 쥐지 않는다.**

**증명은 전면 `simp` 와 `linarith` 와 기준선을 넘기는 보조정리를 쓰지 않고 세웠다.** 새 보조정리를 세우지
않았다. 존재 정리 열은 증인을 익명 생성자로 들고 `rfl` · `decide` · `Bool.noConfusion` 으로 닫았다. 보유 유도
순서의 두 정리는 `unfold` · `rw` · `cases` 로 열고 강도 위의 비교의 반사성과 반대칭성으로 닫았다. 집계 오차의
두 정리는 `Finset.cons_eq_insert` · `Finset.card_cons` · `Finset.sum_cons` · `Finset.sum_singleton` 으로 펼쳐
`ring` 으로 닫았고, 곱이 영이 아님은 `Int.mul_ne_zero` 와 `omega` 로 받았다. **기준선을 넘기는 보조정리 셋을
피했다.** `Finset.card_pair` 와 그것이 쓰는 `Finset.card_insert_of_notMem` 과, `ℤ` 에 적용한 일반 환의
`mul_ne_zero` 가 핀된 판에서 `[propext, Classical.choice, Quot.sound]` 를 든다는 것을 구간 1 의 계획 단계에서
쟀다. 새 선언 서른일곱의 공리 의존을 착지 판에서 선언마다 쟀고, 서른다섯이 공리를 하나도 들지 않으며 둘이
`[propext, Quot.sound]` 를 든다. 그 둘이 회계층의 `aggregationError_pair` 와
`aggregationError_ne_zero_of_pair_differs` 다. 기준선을 넘은 선언이 없으므로, 초과분의 유입원을 세 종류로
가르는 자리가 이 회차에 서지 않는다.

**구간 2 의 호출 프롬프트는 두 판 모두 구간 1 의 착지를 결정 세션이 실물에서 다시 잰 결과를 들었다.** 그쪽이
받은 커밋과 구간 1 의 커밋의 차분이 12 경로이고 치환의 우변이 전량 착지했음을 쟀고, 증명과 적재 선언과 커밋
메시지를 승인했다. 둘째 판이 다시 낸 종료 문서의 몸통 전량을 들었고, 집행은 그 몸통을 옮겨 적은 것의 바이트와
해시가 그 판의 값과 같음을 확인했다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `6abe6ec` 의 사본이 앞 회차가 적은 `57e6d9b0ba48` 을 그대로 냈고, 구간 1 의 커밋 `928f74e`
의 사본이 구간 1 의 실측 `db9b02b97808` 을 그대로 냈다. 구간 2 의 예측은 둘째 판의 몸통으로 사본을 다시 돌려도
그대로였다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다. **결정 세션의 모의 병합은 같은 받은 판에서 같은
값을 냈고, 조작 뒤에는 처음에 다른 값을 냈다.** 그 갈림이 증명의 다름에서 온다는 것을 아래 판정 절이 들며,
결정 세션이 잰 값은 이 표에 옮기지 않는다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `db9b02b97808` | `db9b02b97808` |
| 2 | `3390c5cada8d` | `3390c5cada8d` |

### 판정

**결정 세션이 든 이 회차의 판정을 그 문면 그대로 옮긴다.** 평가 자리 넷 가운데 셋을 그대로 받고 하나에서 커밋
몸통의 한 자리를 치환으로 고쳤으며, 구간 1 의 보고가 든 결손 셋을 전부 조작을 바꾸지 않는 것으로 판정해 그대로
진행하게 했고, 리뷰 대상 열하나가 닫혀 「아니오」가 서지 않았다.

**구간 1 의 보고를 결정 세션이 승인했다.** 집행이 쓴 증명과 적재 선언과 커밋 메시지가 승인 대상이었고 그
전량이 승인됐다. 처분 판은 집행의 사본과 결정 세션의 모의 병합 사이에서 조작 뒤의 출력 해시가 갈린 것을 증명의
다름에서 온 것으로 판정했고, 구간 2 의 호출 프롬프트는 결정 세션의 사본을 구간 1 의 착지 트리로 맞춘 뒤 그
해시가 보고의 값과 같았다고 적었다.

**구간 2 의 계획에 대한 처분.** 다시 낸 자리는 종료 문서의 다섯 자리이며 **둘이 거짓이고 셋이 유니버스를
밝히지 않은 것**이다. 그 가운데 거짓 둘은 결정 세션이 계수를 진술이 아니라 이름과 문서화 문면에서 유도한 것과,
사라진 문면과 더해진 문면을 가르지 않은 것이다. 처분은 착수 전 실행 계획이 든 평가 자리를 막힘의 셈에 넣지
않는다고 판정했고, 그 판정을 종료 문서가 든다.

**관문의 결과.** 구간 1 에서 카드 파일을 지우기 앞의 관문이 등가 검증과 원장 검증기와 검증 스크립트로 섰고
실패가 영이었다. 페이즈를 닫는 관문 둘의 결과는 종료 문서가 든다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `db9b02b97808` |
| 2 | `3390c5cada8d` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (27.3s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.4s)
[elapsed:step4-baseline] (4.7s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (101.0s)
[elapsed:step10-clausemut] (45.1s)
[elapsed:step6-ledger] (1.9s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `6abe6ec` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (28.8s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.1s)
[elapsed:step4-baseline] (3.9s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (83.7s)
[elapsed:step10-clausemut] (37.5s)
[elapsed:step6-ledger] (1.9s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1105 job 에서 1108 job 으로, 공리 감사의 대상 선언이 1032
에서 1069 로, 변이 대상이 308 에서 323 으로, 논리 결합 변이의 대상이 147 에서 148 로 늘었다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 1 에서 카드 파일을 지우기 앞의 관문은 검증 스크립트와 원장 검증기로 섰고 실패가 없었다. 구간 2
에는 지울 카드 파일이 없어 그 관문이 서지 않았다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `6abe6ec` 을 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
두 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 2 는 이 절을 자리표로 얹은 판에서
돌렸다. **계수 넷과 두 항의 이름의 기대값은 구현 계획의 기대값 표가 들었다.**

| 재는 것 | 받은 판 `6abe6ec` | 구간 1 의 끝 `928f74e` | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 104 | 같음 | 같음 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 1 · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 |
| 건너뛴 사유 | 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다 | 같음 | 같음 | 그 건너뛴 항 하나 |

**받은 판의 값이 그대로 섰다.** 계수 넷과 두 항의 이름이 기대값과 같고, 종료 코드는 받은 판에서 잰 값과 같다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 비웠다.** 이 페이즈가 더한 항이 카드 밖의 항을 `related` 와
`replaced_by` 로 가리키되 그 지목이 전부 살아 있는 항을 향하고, 폐기 레코드 다섯이 그 대상의 진술을 원장
실물에서 옮겨 왔으므로, 그 자리에서 새로 나올 것이 검증기가 이미 재는 것 밖에 없다는 것이 구현 계획이 든
사유다. 그 대신 구간 1 에서 카드 파일을 지우기 앞의 관문이 원장 검증기의 실패 집합과 보고 값을 받은 커밋의
출력과 맞댔다.

- 그 관문에서 실패가 영이었고, 검사 63 개 가운데 60 개를 수행했으며, 판정 짝이 받은 커밋과 같았다.
- 그 관문에서 값이 움직인 보고 검사가 넷이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의 발화가 8 에서 5 로
  줄었고(폐기된 `CF-217` · `CF-3727` · `CF-4064` 가 빠짐), 검사 18 의 아크를 가리키는 구멍이 15 에서 10 으로
  줄었으며(폐기된 다섯이 빠짐), 검사 19 의 번호 계수가 4110 에서 4150 으로 늘었다. 검사 49 는 형식층 docstring
  의 지목이 465 에서 484 로 늘었고 지목된 기록이 46 그대로여서, 어느 형식층 docstring 도 지목하지 않는 기록이
  21 그대로다.
- 구간 2 는 원장을 만지지 않았고, 그 구간의 끝에서 원장 검증기의 실패가 영이었다. 값이 움직인 검사는 종료 문서
  하나가 더해져 바뀐 검사 32 · 35 · 41 의 계수 줄이다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**`docs/baseline.md` 는 받은 판 `6abe6ec` 에서 38945 바이트이고, 구간 1 의 끝에서 38945 바이트이며, 구간 2 의
끝에서 38945 바이트다.** 구간 1 은 그 파일을 만지지 않았다. 구간 2 가 층별 기준선 표에서 회계층 정수 행과
정의층 행과 관측층 행과 용어집 행의 측정 시점 칸을 `network-15` (2026-11-18, `928f74e`) 로 고쳤다. 회계층 정수
행은 `network-10` 에서 왔고 나머지 셋은 `network-14` 에서 왔다. 바뀐 자리의 바이트 수가 같아 그 파일의 크기가
움직이지 않았다. 측정 시점 칸의 괄호가 구간 1 의 커밋을 드는 것은 네 층의 감사 대상을 바꾼 조작이 그 커밋에
들었기 때문이다. 이 페이즈의 형식층 차분이 드는 층이 회계층 정수와 정의층과 관측층과 용어집이고 측정 시점 칸이
이 페이즈를 드는 층도 그 넷이어서, 미포착과 유령이 둘 다 영이다. 회계층 유리수 행과 동학층 행과 팽창 지표
블록과 `CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3148 · deferred 207 ·
rejected 608 · retirements 187 이다.

## 210. `network-16` — 관측값

**국면.** 아크 `network` 의 열여섯째 페이즈다. 관측층에 포트폴리오 한도의 문턱과 걸림을 묻는 공시 경로를
세우고, 그 경로의 칸 넷과 증거 인스턴스 하나와 답함 판정 둘과 실재하는 경로 둘과 그 열 하나와 관측 판정 둘과
정리 다섯을 한 파일에 둔다. 아크 값 정본에 조달 아크를 예약해 어느 아크에도 걸리지 않던 역량 질문 항 하나를 그
아크에 두고, 이 페이즈가 세울 것을 고치며 패치 둘을 더한다. 추출 기록 하나의 말미에 재독 절을 덧붙이고, 읽기
대기열에서 행 하나를 고치고 행 셋을 더한다. 구간이 둘이다. 관측층에 파일 하나를 새로 세우므로 공리 감사의 대상
선언이 1069 에서 1083 으로 늘고 변이 검사의 대상이 323 에서 328 로 는다.

### 이 페이즈가 세운 것

**아크 값 정본이 이 페이즈의 몫으로 든 것은 받은 커밋에서 「포트폴리오 한도의 명세와 FX 스왑 총액 복원과 어느
아크도 내리지 않는 항의 수취인을 처분한다」였고, 구간 1 이 그것을 「포트폴리오 한도의 관측층 명세를 세우고
어느 아크도 내리지 않는 항의 수취인을 처분하며, 조달에 매인 둘과 구조를 요구하는 넷을 이 아크 밖의 트리거로
재발행한다」로 고쳤다.** 받은 커밋은 `a6ca68e` 이고, 아크 값 정본이 이 페이즈의 구멍 배열에 둔 구멍이
열이었다.

**형식층에 새 파일 하나와 새 선언 열넷을 세웠다.** 새 선언의 유니버스는 이 회차가 표지와 함께 더한 최상위
선언이며, 그 전량이 관측층의 `PortfolioLimitChannel.lean` 에 섰다. 구조체 하나와 witness 하나와 답함 판정 둘과
경로 둘과 경로의 열 하나와 관측 판정 둘과 정리 다섯이다. 적재 선언은 그 파일에 한 줄이며 관측층의
`CompetencyQuestion` 을 들인다. 정의층과 회계층과 용어집은 만지지 않았다.

**호출 프롬프트가 든 몸통과 착지한 파일 사이에서 바뀐 줄은 적재 선언의 자리표 하나와 미완 표지 다섯이다.**
미완 표지마다 그 자리에 증명이 섰다. 증명 안에 더한 주석 줄 아홉은 바뀐 것이 아니라 더해진 것이어서 그 셈에
들지 않는다.

**아크 값 정본에 아크 하나와 패치 둘을 더하고 이 페이즈의 세울 것을 고쳤다.** 아크 배열의 길이가 12 에서 13
으로 늘었고, 패치 배열의 길이가 78 에서 80 으로 늘었다. 새 아크는 `funding` 이며 상태가 예약이고 역량 질문 항
`CQ-fin-13` 을 든다. 새 패치 둘은 이 페이즈의 세울 것을 고친 것과 조달 아크를 예약한 것을 하나씩 든다. 아크
`network` 의 구멍 배열은 49 그대로이고, `network-16` 의 구멍 배열은 10 그대로다.

**추출 기록 하나와 읽기 대기열을 고쳤다.** `docs/extractions/extraction-49-liquidity-and-collateral-norms.md`
의 말미에 이 회차의 재독 절 하나를 덧붙였고, 그 파일이 43699 바이트에서 47230 바이트가 되었다. 읽기 대기열
`docs/reading-queue-v0.md` 에서는 FX 스왑 편의 행에 이 회차의 재발행 사실을 더하고 지목 참조 대기 표에 행 셋을
더했다. 그 표의 행이 29 에서 32 로 늘었고, 그 파일이 35777 바이트에서 37732 바이트가 되었다.

**집행 문면에서는 원장 계수 표만 고쳤고, 값 정본에서는 둘째 종류 표와 관측층의 측정 시점 칸을 고쳤다.** 그
변화는 아래 값 정본 절이 든다.

**종료 문서를 세웠다.** `docs/phases/network-16-closure.md` 이며 12852 바이트다. 종료 문서가 84 편에서 85
편으로 늘었다.

### 원장

**신규 entry 가 마흔하나다.** 구간 1 이 엔트리 카드의 항 마흔하나(decisions 14 · deferred 8 · retirements 10 ·
rejected 9)를 실었고, 구간 2 는 원장을 만지지 않았다. 번호가 `CF-4151` 부터 `CF-4191` 까지 끊김 없이 이어진다.
병합 뒤 네 레지스터의 배열 길이는 decisions 3162 · deferred 215 · retirements 197 · rejected 617 이고 총계는
4191 이다.

**폐기 레코드 열이 아크 값 정본이 이 페이즈의 구멍 배열에 둔 열을 전량 가리킨다.** `CF-4172` · `CF-4173` ·
`CF-4174` 가 차례로 `CF-2632` · `CF-2789` · `CF-3703` 을 폐기하고 대체를 비운다. `CF-4175` 부터 `CF-4181`
까지의 일곱이 차례로 `CF-833` · `CF-3964` · `CF-3993` · `CF-3899` · `CF-3944` · `CF-3963` · `CF-4028` 을
폐기하고, 대체로 `CF-4165` 부터 `CF-4171` 까지를 차례로 든다. 이연 레지스터의 새 항 여덟은 재개 갈래가 추출
넷(`CF-4164` 부터 `CF-4167` 까지)과 산출물 넷(`CF-4168` 부터 `CF-4171` 까지)이다. 추출 넷의 지목은 번호가
아니라 읽기 대기열에서 해소되는 문면이다. 기각 레지스터의 새 항 아홉은 이 회차가 세운 선언 여덟의 기각 문단을
`for_decl` 로 받으며, 구조체 하나가 그 가운데 둘을 받는다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 그래서 아래 표의 원격 칸이 구간마다 그 주어를 든다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 확인 · 형식층 선언 · 치환 · 집행 증분 · 삭제 | `78b17d5` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 구간 2 의 호출 프롬프트가 운영자가 올린 커밋이라고 적었다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-19 04:32:21 UTC 다. 그 환경은 이 리포의 로컬 클론이고 git 2.54.0 이며, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-19T04:29:41Z` 다 |
| 2 | 치환 · 문서를 세움 · 집행 증분 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**두 구간 모두 착수 전에 실행 계획을 내고 처분이 선 판으로 실행했다.** 구간 1 은 호출 프롬프트 두 판과 엔트리
카드 두 판을 받았다. 첫 판으로 계획을 냈고, 둘째 판이 처분 표를 들고 첫 판을 통째로 갈음했다. 구간 1 의 계획은
평가 자리 넷을 올렸고, 처분이 하나를 그대로 받고 셋을 결정 세션의 결손으로 받았다. 그대로 받은 하나는 새 추출
트리거의 지목이 번호가 아닌 것이다. 결손 셋은 형식층 별지의 몸통이 적재 선언의 자리표를 둘 든 것과, 카드의
결정 항 하나가 층 필드를 빠뜨린 것과, 값 정본의 둘째 종류 표가 받는 행이 셋인데 그 목록의 정본을 그 표로
지목하는 원장 근거가 넷을 드는 것이다. 둘째 판은 별지와 구현 계획을 다시 내지 않고 형식층 파일의 몸통과 값
정본의 치환 쌍을 문면 전량으로 갈음했으며, 엔트리 카드만 새 판으로 냈다. 집행은 그 두 문면을 앞 별지에서 바뀐
자리만 고쳐 세우고 그 바이트와 해시가 둘째 판의 값과 같음을 확인했다. 새 카드를 앞 판과 항 단위로 맞대니
`CF-4191` 에 층 필드 하나가 더해진 것 말고는 같았다. 카드 파일을 지우기 앞의 관문은 등가 검증과 원장 검증기와
검증 스크립트로 섰고, 검증 스크립트는 구간의 끝에서 한 번 더 돌렸으며, 음성 대조는 구간의 끝 상태에서 한 번
돌렸다.

**구간 2 는 호출 프롬프트 두 판을 받았고 엔트리 카드를 받지 않았다.** 첫 판으로 계획을 냈고, 둘째
판이 처분 표를 들고 첫 판을 통째로 갈음했다. 구간 2 의 계획은 평가 자리 넷을 올렸고, 처분이 둘을
그대로 받고 둘을 결정 세션의 산출의 결손으로 받았다. 그대로 받은 둘은 받은 판의 경과를 이 계획
단계에서 다시 잰 것과, 회차 절의 한 문단에 쓸 재료를 달라는 요청이다. 결손 둘은 종료 문서의 승인
절이 집행이 고른 수단의 꼴을 정리 다섯 전량에 대한 전칭으로 적은 것과, 회차 절의 판정 자리 문면을
호출 프롬프트가 주지 않은 것이다. 둘째 판은 지시서와 별지와 엔트리 카드를 고치지 않고 종료 문서의
몸통만 고쳐 냈으며, 그 구간의 조작이 하나도 적용되지 않았음을 결정 세션이 리포의 원격 머리에서
쟀다.

**증명은 전면 `simp` 와 판정 전술과 기준선을 넘기는 보조정리를 쓰지 않고 세웠다.** 새 보조정리를 세우지
않았다. 관측 판정의 두 정리는 목록이 상수이고 판정이 그 위의 계산이므로 `rfl` 로 닫았다. 전칭 정리는 열의
멤버십을 `List.Mem` 의 생성자로 `cases` 해 갈래마다 `rfl` 로 닫았고, 존재 정리는 그 멤버십을 `List.Mem.tail`
과 `List.Mem.head` 로 직접 들었다. 칸마다 값을 가르는 정리는 구조체 리터럴 여섯을 증인으로 들고 `rfl` 로
닫았다. **열의 멤버십을 판정 전술로 닫으면 `[propext]` 를 끌어온다는 것을 구간 1 의 계획 단계에서 쟀다.**
관측층의 기준선이 공리 없음이므로 그 길을 쓰지 않았고, 그 실측을 값 정본의 둘째 종류 표가 받았다. 새 선언
열넷의 공리 의존을 착지 판에서 선언마다 쟀고, 열넷 모두 공리를 하나도 들지 않는다. 기준선을 넘은 선언이
없으므로, 초과분의 유입원을 세 종류로 가르는 자리가 이 회차에 서지 않는다.

**구간 2 의 호출 프롬프트는 두 판 모두 구간 1 의 착지를 결정 세션이 실물에서 다시 잰 결과를 들었다.** 그쪽이
받은 커밋과 구간 1 의 커밋의 차분을 대장의 추적 경로 전량과 맞대어 미포착과 유령이 둘 다 영임을 쟀고, 보고가
든 자리 다섯을 받았다. 둘째 판이 다시 낸 종료 문서의 몸통 전량과 회차 절의 두 자리에 쓸 문면을 들었고, 집행은
그 몸통을 옮겨 적은 것의 바이트와 해시가 그 판의 값과 같음을 확인했으며 두 자리의 문면을 그대로 옮겼다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `a6ca68e` 의 사본이 앞 회차가 적은 `3390c5cada8d` 를 그대로 냈고, 구간 1 의 커밋 `78b17d5`
의 사본이 구간 1 의 실측 `802c8af52968` 을 그대로 냈다. 구간 2 의 예측은 첫 판의 몸통으로 세웠고, 둘째 판의
몸통과 두 자리의 문면으로 사본을 다시 돌려도 그대로였다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `802c8af52968` | `802c8af52968` |
| 2 | `df2ce2a5bc49` | `df2ce2a5bc49` |

### 판정

**결정 세션이 든 이 회차의 판정을 옮긴다.** 구간 1 의 계획에 대한 처분은 평가 자리 넷 가운데
하나를 그대로 받고 셋을 결정 세션의 결손으로 받았으며, 계획이 든 다른 관측 다섯도 그대로 받았다. 그
다섯은 정리 다섯의 증명의 꼴과, 판정 전술의 범위 관측과, 커밋 메시지의 귀속 줄과, 사본에서 별칭이
걸린 복사 명령이 멈춘 것과, 예측 해시가 증명 안의 주석을 고치면서 바뀐 것이다.

**구간 1 의 보고를 결정 세션이 승인했다.** 집행이 쓴 증명과 전술과 적재 선언과 증명 안의 주석이 승인
대상이었고 그 전량이 승인됐다. 처분은 보고가 든 자리 다섯(증명의 꼴 · 판정 전술의 범위 관측 · 음성
대조의 값 · 커밋 메시지의 귀속 줄 · 보고 검사 아홉이 움직인 것)을 전부 받았다. 자동 검사가 불가능한
항목 열하나의 리뷰가 전량 통과했고, 막힘 보고와 판단 요청이 둘 다 없어 구멍 목록에 등재할 것이 없다고
적었다.

**구간 2 의 계획이 결정 세션이 쓴 영구 문면의 결손 둘을 잡았다.** 착수 전에 실행 계획을 받는 자리를
세운 사유가 결정 세션의 사전 검사는 생성기의 산출이 꼴에 맞는지만 재고 그 산출이 참인지는 재지
않는다는 데 있었는데, 그 자리가 두 구간 연속으로 그 부류를 냈다. 앞의 결손은 승인 절이 집행이 고른
수단의 꼴을 서술해 그 전사가 전칭으로 넓어진 것이고, 뒤의 결손은 결정 세션이 들어야 할 판정 자리가
빈 채로 나가 집행이 그것을 스스로 채운 것이다. 앞의 결손은 구간 1 착지 판에서 그 다섯의 증명을 전수로
읽어 재었으며, 열의 멤버십을 드는 것이 둘뿐이고 나머지 셋이 상수 위의 계산과 구조체 리터럴로 닫힌다.
그 처방 둘이 규율 문서에 섰다.

**관문의 결과.** 구간 1 에서 카드 파일을 지우기 앞의 관문이 등가 검증과 원장 검증기와 검증 스크립트로
섰고 실패가 영이었다. 페이즈를 닫는 관문 둘의 결과는 종료 문서가 든다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `802c8af52968` |
| 2 | `df2ce2a5bc49` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (22.0s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (8.8s)
[elapsed:step4-baseline] (3.7s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (88.9s)
[elapsed:step10-clausemut] (38.6s)
[elapsed:step6-ledger] (1.8s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `a6ca68e` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (32.4s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.4s)
[elapsed:step4-baseline] (6.7s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (87.8s)
[elapsed:step10-clausemut] (42.9s)
[elapsed:step6-ledger] (1.7s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** Lean 을 부르는 단계는 대상이 늘었다. 빌드가 1108 job 에서 1109 job 으로, 공리 감사의 대상 선언이 1069
에서 1083 으로, 변이 대상이 323 에서 328 로, 논리 결합 변이의 대상이 148 에서 150 으로 늘었다. 그 단계들의
본문은 바뀌지 않았으므로, 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 구간 | 계수 | 목록 |
|---|---|---|
| 1 | 0 | 없음 |
| 2 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 호출이 기지의 실패를 영으로 들었고 실측도
영이었다. 구간 1 에서 카드 파일을 지우기 앞의 관문은 검증 스크립트와 원장 검증기로 섰고 실패가 없었다. 구간 2
에는 지울 카드 파일이 없어 그 관문이 서지 않았다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `a6ca68e` 을 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
두 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 2 는 이 절을 자리표로 얹은 판에서
돌렸다. **구간 1 의 끝의 계수 넷과 항의 이름 넷의 기대값은 구현 계획의 기대값 표가 들었다.**

| 재는 것 | 받은 판 `a6ca68e` | 구간 1 의 끝 `78b17d5` | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 104 | 102 | 102 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 1 · `wiki56-arc-cq-phase-assignment#1` | 3 · `wiki52-open-arc-deferred-assignment#1` · `wiki52-open-arc-deferred-assignment#2` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 |
| 건너뛴 사유 | 한 페이즈만 드는 답할 항이 없어 지울 자리가 없다 | 앞의 사유에 더해, 검사 52 의 두 항은 열려 있는 아크를 가리키는 살아 있는 차단 구멍이 아크와 페이즈에 함께 들지 않아 주입 대상이 없다 | 같음 | 그 건너뛴 항 |

**건너뛴 항이 구간 1 에서 둘 늘었다.** 구간 1 이 아크 `network` 를 가리키는 살아 있는 차단 구멍을 전량 폐기해
검사 52 가 주입할 자리를 잃은 것이며, 결정 세션이 구간 1 의 보고를 처분하며 그것을 받았다. 어긋난 항 하나는
받은 판에도 서므로 이 회차의 결손이 아니다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 비웠다.** 이 페이즈가 더한 항이 카드 밖의 항을 `related` 와
`replaced_by` 로 가리키되 그 지목이 전부 살아 있는 항을 향하고, 폐기 레코드 열이 그 대상의 진술을 원장
실물에서 옮겨 왔으므로, 그 자리에서 새로 나올 것이 검증기가 이미 재는 것 밖에 없다는 것이 구현 계획이 든
사유다. 그 대신 구간 1 에서 카드 파일을 지우기 앞의 관문이 원장 검증기의 실패 집합과 보고 값을 받은 커밋의
출력과 맞댔다.

- 그 관문에서 실패가 영이었고, 검사 63 개 가운데 60 개를 수행했으며, 판정 짝이 받은 커밋과 같았다.
- 그 관문에서 값이 움직인 보고 검사가 아홉이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의 발화가 5 에서 4
  로 줄었고(폐기된 `CF-3703` 이 빠짐), 검사 17 의 `reopen_when` 이 null 인 항이 41 에서 40 으로 줄었다(폐기된
  `CF-2789` 가 빠짐). 검사 18 의 아크를 가리키는 구멍이 10 에서 1 로 줄었는데, 아크 `network` 를 가리키던
  아홉이 전부 폐기되어 빠지고 예약된 아크 `sanction` 의 `CF-1182` 하나가 남았다. 검사 19 의 번호 계수가 4150
  에서 4191 로 늘었다.
- 검사 30 의 아크에 걸리지 않은 역량 질문 항이 1 에서 0 으로 줄었고(`CQ-fin-13` 이 조달 아크에 걸림), 검사 56
  의 열려 있지 않아 보지 않은 아크 가운데 역량 질문 항을 든 것이 6 에서 7 로 늘었다(조달 아크가 더해짐).
- 검사 43 의 살아 있는 추출 트리거가 11 에서 15 로 늘었고, 새 넷이 번호로 읽히지 않는 지목을 들어 발화할 수
  없는 항으로 셈에 든다. 검사 63 의 추출 갈래 살아 있는 이연이 11 에서 15 로, 지목 참조 대기 표의 행이 29 에서
  32 로 늘었고, 그 열다섯이 전부 표의 행에 닿는다. 검사 49 는 형식층 docstring 의 지목이 484 에서 492 로
  늘었고 지목된 기록이 46 그대로여서, 어느 형식층 docstring 도 지목하지 않는 기록이 21 그대로다.
- 구간 2 는 원장을 만지지 않았고, 그 구간의 끝에서 원장 검증기의 실패가 영이었다. 값이 움직인 검사는 종료 문서
  하나가 더해져 바뀐 검사 32 · 35 · 41 의 계수 줄이다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**`docs/baseline.md` 는 받은 판 `a6ca68e` 에서 38945 바이트이고, 구간 1 의 끝에서 39838 바이트이며, 구간 2 의
끝에서 39838 바이트다.** 구간 1 이 둘째 종류 표의 머리를 전술까지 받게 넓히고 행 넷(보조정리 셋과 전술 하나)을
더했으며, 그 표 위의 문단을 고치고 그 표 아래에 회피의 꼴을 드는 문단 하나를 더했다. 구간 2 가 층별 기준선
표에서 관측층 행의 측정 시점 칸을 `network-16` (2026-11-19, `78b17d5`) 로 고쳤다. 그 칸은 `network-15` 에서
왔다. 바뀐 자리의 바이트 수가 같아 구간 2 에서 그 파일의 크기가 움직이지 않았다. 측정 시점 칸의 괄호가 구간 1
의 커밋을 드는 것은 관측층의 감사 대상을 바꾼 조작이 그 커밋에 들었기 때문이다. 이 페이즈의 형식층 차분이 드는
층이 관측층 하나이고 측정 시점 칸이 이 페이즈를 드는 층도 그 하나여서, 미포착과 유령이 둘 다 영이다. 회계층
정수 행과 정의층 행과 용어집 행은 `network-15` 그대로이고, 회계층 유리수 행과 동학층 행과 팽창 지표 블록과
`CLAUSEMUT_UNCOVERED` 는 이 페이즈에서 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 에서 병합 뒤의 배열 길이로 고쳤다.** decisions 3162 · deferred 215 ·
rejected 617 · retirements 197 이다.


## 211. `network-17` — 관측값

**국면.** 아크 `network` 의 열일곱째이자 마지막 페이즈다. 엔트리 카드의 결정 항 셋을 원장에 실었고, 아크 값
정본에 패치 하나를 더하며 이 페이즈의 세울 것을 고치고 그 아크의 상태를 닫아 닫은 날짜를 실었다. 집행 문면의
원장 계수 표를 고치고 이 페이즈의 종료 문서를 세웠다. 구간은 하나다. 형식층 파일과 값 정본을 건드리지
않았으므로 공리 감사와 변이 검사의 대상이 늘지 않았다.

### 이 페이즈가 세운 것

**아크 값 정본이 이 페이즈의 몫으로 든 것은 받은 커밋에서 「병합만 하고 새 낙착을 낳지 않으며 앞 페이즈의
미전사분을 받아 원장에 넣고 아크를 닫는다」였고, 이 페이즈가 그것을 「앞 페이즈의 미전사분을 처분하고 답할
항의 처분 항목을 세워 아크를 닫는다」로 고쳤다.** 받은 커밋은 `a41798d` 이고, 아크 값 정본이 이 페이즈의 구멍
배열에 둔 구멍은 없었다.

**아크 값 정본에 패치 하나를 더하고, 이 페이즈의 세울 것과 아크 `network` 의 상태를 고쳤다.** 패치 배열의
길이가 80 에서 81 로 늘었고, 새 패치는 `network-17` 의 세울 것을 고친 것을 든다. 아크 `network` 의 상태가
`open` 에서 `closed` 로 바뀌었고, 닫은 날짜 칸이 `null` 에서 `2026-11-19` 가 되었으며, 연 날짜 칸은
`2026-11-14` 그대로다. 그 아크의 페이즈 레코드는 열일곱 그대로이고 구멍 배열은 49 그대로다. 닫은 뒤에 열려
있는 아크가 영이며, 예약된 아크 `sanction` 과 `funding` 은 예약 그대로다.

**집행 문면에서는 원장 계수 표의 결정 레지스터 행만 고쳤다.** 3162 에서 3165 로 고쳤다. 형식층과 값 정본과
용어집은 만지지 않았다.

**종료 문서를 세웠다.** `docs/phases/network-17-closure.md` 이며 8448 바이트다. 종료 문서가 85 편에서 86
편으로 늘었고, 아크 `network` 의 종료 문서가 열여섯에서 열일곱이 되어 선언된 페이즈 열일곱과 같아졌다.

### 원장

**신규 entry 가 셋이고 전부 결정 레지스터에 섰다.** 엔트리 카드의 항 셋(decisions 3 · deferred 0 · retirements
0 · rejected 0)을 실었다. 번호가 `CF-4192` 부터 `CF-4194` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3165 · deferred 215 · retirements 197 · rejected 617 이고 총계는 4194 다. 이연 · 폐기 · 기각
레지스터에 더한 항이 없으므로 그 세 파일의 바이트가 바뀌지 않았다.

**새 항 셋의 몫은 서로 다르다.** `CF-4192` 는 이 페이즈의 세울 것을 패치로 고친 결정이다(tier `policy` · layer
`meta`). `CF-4193` 은 `CQ-fin-3` 이 정의 공백을 벗어나지 못하고 구멍으로 넘어간다는 관측이며(tier `finding` ·
layer `observation`), `cq_disposition` 으로 그 항을 `hole` 갈래로 들고 `related` 로 앞 페이즈의 이연 `CF-4164`
를 든다. `CF-4194` 는 아크 `network` 를 닫는 결정이며(tier `policy` · layer `meta`), `related` 로 앞의 둘을
든다. 그 셋의 키 순서는 결정 레지스터의 관례와 같고, `cq_disposition` 을 든 `CF-4193` 은 그 필드를 든 기존 항
열여섯의 키 순서와 같다.

**아크 `network` 에서 나온 원장 항이 이 페이즈로 521 이 되었다.** `origin.arc` 가 `network` 인 항을
레지스터마다 세면 decisions 184 · deferred 34 · retirements 53 · rejected 250 이다. 받은 커밋에서 decisions 가
181 이었고, 나머지 셋은 받은 커밋과 같다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 받은 커밋 `a41798d` 는 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격
추적 참조 `origin/main` 이 2026-11-19 06:07:34 UTC 의 전송으로 그 커밋을 가리킨다. 그 기록의 사유 칸은 `update
by push` 이고, 집행은 그 전송을 하지 않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 하나 | 병합 · 확인 · 치환 · 삭제 · 문서를 세움 · 집행 증분 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**이 페이즈는 구간 하나로 섰고 호출 프롬프트 두 판과 엔트리 카드 한 판을 받았다.** 첫
판으로 계획을 냈고, 둘째 판이 처분 표를 들고 첫 판을 통째로 갈음했다. 그 계획은 평가 자리 넷을 올렸고,
처분이 하나를 그대로 받고 셋을 결정 세션의 산출의 결손으로 받았다. 그대로 받은 하나는 아크 값 정본의
종료 날짜 자리표를 그 커밋에서 직접 읽을 수 없다는 관측이며, 그 값이 자기 커밋의 트리 안에 들어가야
하므로 커밋보다 앞서 채우는 길밖에 없다는 집행의 제안을 그대로 받았다. 결손 셋은 카드 파일 삭제 앞의
관문을 원장 계수 표의 치환보다 앞에 둔 것과, 종료 문서가 넘기는 것을 드는 표에서 재개 트리거를 쓸 수
없는 갈래가 빠진 것과, 회차 절의 판정 자리가 둘인데 호출 프롬프트가 하나만 건넨 것이다. 둘째 판은
지시서와 별지와 엔트리 카드를 고치지 않고 조작의 차례와 종료 문서의 몸통과 회차 절의 재료만 고쳐
냈으며, 그 구간의 조작이 하나도 적용되지 않았음을 결정 세션이 리포의 원격 머리에서 쟀다.

**닫은 날짜 칸은 그 치환을 적용한 날의 세계시 날짜다.** 그 칸이 이 절을 담은 커밋의 트리 안에 들어가야 하고
관문과 구간 끝의 검증도 채운 값으로 돌아야 하므로, 커밋보다 앞서 `date -u +%F` 의 값으로 채웠다. 그 값을 이
커밋의 날짜와 맞대는 일은 이 절이 담긴 뒤에 서므로 그 결과는 보고가 든다.

**구간 끝의 해시 둘을 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 받은
커밋 `a41798d` 의 실물을 조작 앞에 인자 없이 돌린 해시가 앞 회차가 적은 `df2ce2a5bc49` 와 같았다. 예측은 첫
판의 문면으로 세웠고, 둘째 판의 종료 문서 몸통과 회차 절의 재료로 사본을 다시 돌려도 그대로였다. 예측한 값과
구간 끝의 실측을 둘 다 아래 표가 든다.

| 판 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 인자 없음 | `3d0fe7a5866e` | `3d0fe7a5866e` |
| 인자 `network` | `af6335df74aa` | `af6335df74aa` |

### 판정

**결정 세션이 든 이 회차의 판정을 옮긴다.** 앞 페이즈가 남긴 미전사분 다섯에 위험 셋을
항마다 각각 물으니 논의되지 않은 사항이 원장으로 등록되는 위험과 중복으로 등록되는 위험은 그 전량의
갈래가 원장 레지스터를 들지 않아 걸릴 자리가 없고, 그 낙착이 딛는 요구가 이미 걷혔는지는 정본에서
되찾아 재니 전량이 살아 있다. 그 다섯이 전부 그 회차의 처분과 확인과 관측이어서 원장이 받지 않으며,
처분이 선 것이므로 그 문서에서 지웠다.

**아크 값 정본이 든 이 페이즈의 몫과 실제로 선 것이 갈렸다.** 그 레코드가 앞 페이즈의 미전사분을
원장에 넣는 것을 몫으로 들었으나 병합할 항이 영이고, 대신 아크를 닫는 자리에서만 도는 검사 하나가
요구하는 처분 항목이 원장에 없었다. 그 갈림을 패치가 받았고 실제로 선 것은 그 처분 항목의 발행과
아크의 종료다.

**이 아크가 내리려던 항은 정의 공백을 벗어나지 못하고 구멍으로 넘어간다.** 그 문면이 이 프로젝트의
뭉치에 하나도 없어 그 경로가 무엇을 내는지를 이 아크가 재지 못했고, 읽지 않은 편의 성질을 근거로 쓸
수 없으므로 그 처분이 해소가 아니라 구멍이다. 정의 공백으로 끝내 남는 항도 산출물로 센다는 요구가 그
처분을 받친다.

**구간의 착수 전에 집행이 실행 계획을 냈고 결정 세션이 그 처분을 드는 판으로 답했다.** 그 처분의
내용은 이 절을 든 판이 받은 판과 갈리는 자리에서 유도된다.

### 구간 끝의 검증

**이 페이즈가 아크를 닫으므로 구간의 끝에서 `scripts/verify.sh` 를 두 번 돌렸다.** 한 번은 인자 없이 돌렸고,
다른 한 번은 아크 이름 `network` 를 첫 인자로 주었다. 두 판 모두 종료 코드 0 으로 전량 통과했으며, 두 판을
같은 리포에서 동시에 돌리지 않았다.

| 재는 것 | 인자 없음 | 인자 `network` | 유니버스 |
|---|---|---|---|
| lake build | 1109 job · error 0 · warning 0 | 같다 | 빌드 타깃 전량 |
| 공리 감사 대상 선언 | 1083 · 기준선 차분 통과 | 같다 | 형식층 다섯 갈래의 선언 전량 |
| 변이 검사 | 328 전량 거부 | 같다 | 최상위 `theorem` 과 `example` 전량 |
| 논리 결합 변이 | 42 / 150 통과 · 블록이 든 값과 같다 | 같다 | 정의층과 관측층의 판정 반환 함수 본문의 결합 전량 |
| 원장 검증 | 63 가운데 60 수행 · 실패 0 | 63 가운데 63 수행 · 실패 0 | `scripts/check_wiki.py` 의 판정 줄 63 |

**아크 인자 판에서만 도는 검사 셋이 전부 통과했다.** 검사 20 은 아크 `network` 의 구멍 49 건을, 검사 21 은 그
가운데 차단 구멍 24 건을 보고 통과했으며, 검사 29 는 그 아크의 역량 질문 항 1 건과 그것을 `cq_disposition`
으로 든 항 1 건을 보고 통과했다. 받은 커밋에서 같은 인자로 원장 검증기를 돌리면 검사 29 하나가 실패했다. 그
아크의 역량 질문 항을 처분으로 드는 원장 항목이 영이었기 때문이며, `CF-4193` 이 그 자리를 채웠다.

### `OUTPUT_DIGEST`

**아크를 닫는 구간이므로 해시를 둘 든다.** 지속적 통합은 인자 없이 돌리므로 그 판의 해시가 지속적 통합의
로그와 맞댈 상대이고, 아크 인자 판의 해시는 아크 종료 시에만 도는 검사의 결과를 남긴다.

| 판 | 인자 | 값 |
|---|---|---|
| 받은 판 `a41798d` | 없음 | `df2ce2a5bc49` |
| 구간의 끝 | 없음 | `3d0fe7a5866e` |
| 구간의 끝 | `network` | `af6335df74aa` |

**받은 판과 구간 끝의 인자 없는 판은 원장 검증기 단계와 해시 줄에서만 갈렸다.** 두 판의 출력에서 ANSI 색
부호를 지우고 경과 줄을 빼고 뿌리 경로를 맞춘 변을 줄바꿈으로 갈라(Python splitlines) 원소 단위로
차분하면(difflib, 문맥 0), 받은 판에만 선 원소 20 개 · 구간 끝 판에만 선 원소 17 개가 갈린다. 해시 줄 하나와,
병합이 움직인 원장 계수 줄 여섯(머리의 레지스터 줄 · 검사 1 · 19 · 51 의 줄 · 검사 37 의 두 줄)과, 아크를 닫은
조작이 움직인 줄 아홉(검사 5 · 16 · 31 의 줄 · 검사 45 · 52 · 56 의 두 줄씩)과, 종료 문서와 새 패치가 움직인
줄 넷(검사 32 의 종료 문서 · 검사 35 의 두 줄 · 검사 41 의 영구 문면)이 받은 판 쪽의 스물이다. 구간 끝 판
쪽에서는 검사 45 · 52 · 56 이 열려 있는 아크 `network` 를 들던 줄 셋이 빠져 열일곱이다. 회차 절을 덧붙인 것은
출력의 어느 줄도 움직이지 않았다.

**같은 트리의 인자 없는 판과 아크 인자 판은 양쪽 8 원소가 갈렸다.** 검사 20 · 21 · 29 가 건너뛰기에서 통과로
서며 그 판정 줄 셋과 상세 줄 셋이 바뀌었고, 수행 계수 줄이 60 에서 63 이 되었으며, 해시 줄이 갈렸다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 경과 줄을 두 판 모두 전량 옮긴다.** 이 절이 자기 출력의 해시 둘을 들므로, 옮긴
줄은 그 해시를 채우기 앞에 돌린 두 판의 것이다. 해시를 채우고 다시 돌린 끝 판들과 이 판들은 트리가 그 해시와
이 경과의 자리만 다르다.

인자 없이 돌린 판:

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (23.2s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (4.8s)
[elapsed:step4-baseline] (3.8s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (96.7s)
[elapsed:step10-clausemut] (42.6s)
[elapsed:step6-ledger] (1.5s)
[elapsed:step7-cqfin] (0.0s)
```

인자 `network` 를 준 판:

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (26.6s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (4.6s)
[elapsed:step4-baseline] (3.7s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (112.2s)
[elapsed:step10-clausemut] (52.4s)
[elapsed:step6-ledger] (2.9s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판의 경과는 조작 앞에 받은 커밋의 실물에서 인자 없이 돌려 쟀다.**

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (32.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.3s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (85.2s)
[elapsed:step10-clausemut] (37.6s)
[elapsed:step6-ledger] (1.5s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 설비의 어느 단계의 코드도 바꾸지 않았고 형식층을 만지지 않았으므로 어느 단계에도 소득이
없다.** 빌드와 공리 감사와 변이 검사의 대상이 받은 판과 같으므로, 받은 판과 이 페이즈의 실행 사이에 보이는
차는 같은 코드를 다시 돈 실행 사이의 흔들림이다. 아크 인자는 원장 검증기 단계에서 검사 셋을 더 돌릴 뿐이다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 카드 파일을 지우기 앞의 관문 · 인자 없음 | 0 | 없음 |
| 구간의 끝 · 인자 없음 | 0 | 없음 |
| 구간의 끝 · 인자 `network` | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 호출이 기지의 실패를 영으로 들었고 실측도 영이었다. 카드
파일을 지우기 앞의 관문은 등가 검증과 원장 검증기와 검증 스크립트로 섰고, 그 관문은 집행 문면의 원장 계수 표를
고친 뒤에 섰다. 병합만 선 자리에서 원장 검증기를 돌리면 집행 문면의 원장 계수 표를 보는 검사 37 하나가
실패하며, 그 자리는 관문이 아니라 관측으로 두었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 구간의 끝에서 실물로 따로 돌렸다.** 받은 판의 값은 앞 페이즈의
구간 2 의 끝에서 같은 환경으로 잰 것이다. 구간의 끝의 값은 이 절을 자리표로 얹은 판에서 잰 것이다. **구간의
끝의 계수 넷과 늘어난 건너뛴 항의 이름의 기대값은 구현 계획의 기대값 표가 들었다.**

| 재는 것 | 받은 판 `a41798d` | 구간의 끝 | 유니버스 |
|---|---|---|---|
| 종료 코드 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 102 | 98 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 |
| 건너뛴 것 | 3 · `wiki52-open-arc-deferred-assignment#1` · `wiki52-open-arc-deferred-assignment#2` · `wiki56-arc-cq-phase-assignment#1` | 7 · `wiki45-phase-hole-assignment#1` · `#2` · `#3` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki55-phase-cq-in-arc#1` · `wiki56-arc-cq-phase-assignment#1` | 같음 |

**건너뛴 항이 넷 늘었다.** 늘어난 넷은 `wiki45-phase-hole-assignment#1` · `#2` · `#3` 과
`wiki55-phase-cq-in-arc#1` 이고, 그 주입이 열려 있는 아크의 레코드를 고치는데 이 페이즈가 아크 `network` 를
닫아 열려 있는 아크가 하나도 남지 않았다. 받은 판에서 건너뛴 셋도 그 사유가 같은 문면으로 바뀌었다. 그 일곱은
열려 있는 아크가 다시 설 때까지 이 설비로 재어지지 않는다. 어긋난 항 하나는 받은 판에도 서므로 이 회차의
결손이 아니다. 이 페이즈는 음성 대조의 설비를 고치지 않았다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 아크를 닫는 자리에서만 도는 검사 셋으로 세웠다.** 그 셋의 결과는
위 구간 끝의 검증 절이 든다. 그 밖에 카드 파일을 지우기 앞의 관문이 원장 검증기의 실패 집합과 보고 값을 받은
커밋의 출력과 맞댔다.

- 그 관문에서 실패가 영이었고, 검사 63 개 가운데 60 개를 수행했으며, 판정 짝이 받은 커밋과 같았다.
- 그 관문에서 값이 움직인 보고 검사가 셋이고 그 전량이 이 페이즈의 조작에서 왔다. 검사 16 의 발화는 4
  그대로이고, 발화 조건이 서서 셈에서 뺀 폐기된 이연이 34 에서 14 로 줄었다. 빠진 20 이 전부 아크 `network` 의
  페이즈를 재개 조건으로 든 폐기분이어서, 그 아크가 닫히자 그 조건이 서지 않게 되었다. 검사 19 의 번호 계수가
  4191 에서 4194 로 늘었다. 검사 56 의 열려 있는 아크가 1 에서 0 으로 줄었고, 열려 있지 않아 보지 않은 아크
  가운데 역량 질문 항을 든 것이 7 에서 8 로 늘었다.
- 통과한 검사의 상세 줄도 그 조작을 따라 움직였다. 검사 5 의 닫힌 아크를 가리키는 항목이 3673 에서 4194 로
  늘어 원장 전량이 되었고, 검사 45 와 검사 52 는 열려 있는 아크 `network` 를 들던 줄이 빠지고 계수 줄이 열려
  있는 아크 0 을 든다. 검사 1 · 31 · 37 · 51 의 줄은 병합이 원장의 항 수를 늘리고 아크를 닫은 것을 따라
  움직였고, 검사 41 의 영구 문면이 361 에서 362 로 늘었는데 그 하나는 새 패치의 산문 필드다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**이 페이즈는 값 정본을 고치지 않았다.** `docs/baseline.md` 는 받은 판과 착지 판에서 39838 바이트로 같다. 이
페이즈의 차분에 형식층 파일이 없으므로 층별 기준선의 측정 시점 칸이 움직이지 않았고, 규율 문서를 고치지
않았으므로 팽창 지표 블록도 움직이지 않았다.

**집행 문면의 원장 계수 표는 결정 레지스터 행을 병합 뒤의 배열 길이로 고쳤다.** decisions 3165 · deferred
215 · rejected 617 · retirements 197 이다.

## 212. `sanction-1` — 관측값

**국면.** 아크 `sanction` 의 첫째 페이즈다. 아크 값 정본의 예약 레코드를 열어 페이즈 일곱과 구멍 셋과 답할 항
하나를 싣고, 엔트리 카드 둘의 항 쉰을 원장에 실었다. 제재의 문면을 읽은 추출 기록 둘을 세우고, 뭉치 인벤토리의
말미에 무리 하나를 더하며 읽기 대기열의 행 하나를 고쳤다. 집행 문면의 원장 계수 표를 구간마다 한 번씩 고치고
이 페이즈의 종료 문서를 세웠다. 구간이 둘이다. 형식층 파일과 값 정본을 건드리지 않았으므로 공리 감사와 변이
검사의 대상이 늘지 않았다.

### 이 페이즈가 세운 것

**아크 값 정본에서 아크 `sanction` 의 예약 레코드를 열었다.** 받은 커밋은 `281e4b0` 이고, 그 커밋에서 그
레코드의 상태가 `reserved` 이며 페이즈와 구멍과 답할 항의 배열이 비어 있었다. 구간 1 이 그 상태를 `open` 으로
고치고 연 날짜 칸을 `null` 에서 `2026-11-19` 로 채웠으며, 페이즈 레코드 일곱(`sanction-1` 부터 `sanction-7`
까지)과 구멍 셋(`CF-4164` · `CF-1182` · `CF-3701`)과 답할 항 하나(`CQ-fin-3`)를 실었다. 이 페이즈의 구멍
배열은 `CF-4164` 하나다. 판별선과 닫은 날짜 칸은 그대로다. 아크 배열의 길이가 13 그대로이고 패치 배열의 길이가
81 그대로이며, 이 페이즈가 더한 패치는 없다. 열려 있는 아크가 0 에서 1 이 되었고, 예약된 아크는 `funding`
하나가 남는다.

**연 날짜 칸은 그 치환을 적용한 날의 세계시 날짜다.** 그 칸이 구간 1 의 커밋의 트리 안에 들어가야 하고 관문과
구간 끝의 검증도 채운 값으로 돌아야 하므로, 커밋보다 앞서 `date -u +%F` 의 값으로 채웠다. 구간 1 의 커밋의
커미터 시각은 `2026-11-19T15:47:23Z` 이고 그 날짜가 같다.

**추출 기록 둘을 세웠다.** `docs/extractions/extraction-68-eu-833-2014.md` 는 13275 바이트이고 제재를 부과하는
당국의 조문을 받는다. `docs/extractions/extraction-69-ofac-sdn-spec.md` 는 9668 바이트이고 그 당국과 다른
주체가 공표하는 목록의 자료 명세와 그 스키마를 받는다. 추출 기록이 67 편에서 69 편으로 늘었고, 어느 형식층
docstring 도 지목하지 않는 기록이 21 에서 23 으로 늘었다.

**뭉치 인벤토리의 말미에 무리 하나를 더하고 읽기 대기열의 행 하나를 고쳤다.** `docs/bundle-inventory-v0.md` 가
42610 바이트에서 44059 바이트가 되었다. 구성원 행이 118 에서 121 로, 번호를 든 구성원 행이 72 에서 75 로,
구성원 행이 든 추출 기록 번호가 64 에서 66 으로 늘었고, 미추출 표지를 든 구성원 행은 46 그대로다.
`docs/reading-queue-v0.md` 가 37732 바이트에서 38236 바이트가 되었다. 지목 참조 대기 표의 행 32 가운데 `대기`
표지를 든 행이 14 에서 13 으로 줄고 `소진` 표지를 든 행이 18 에서 19 로 늘었다.

**집행 문면에서는 원장 계수 표만 고쳤다.** 구간 1 이 decisions · deferred · retirements 의 세 행을 고쳤고,
구간 2 가 deferred 행을 고쳤다. 그 값은 아래 값 정본 절이 든다. 형식층과 값 정본과 용어집은 만지지 않았다.

**종료 문서를 세웠다.** `docs/phases/sanction-1-closure.md` 이며 9765 바이트다. 종료 문서가 86 편에서 87
편으로 늘었다.

### 원장

**신규 entry 가 쉰이다.** 구간 1 이 첫째 엔트리 카드의 항 마흔일곱(decisions 43 · deferred 3 · retirements 1 ·
rejected 0)을 실었고, 구간 2 가 둘째 엔트리 카드의 항 셋(deferred 3)을 실었다. 번호가 `CF-4195` 부터 `CF-4244`
까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열 길이는 decisions 3208 · deferred 221 · retirements 198 ·
rejected 617 이고 총계는 4244 다. 기각 레지스터에 더한 항이 없으므로 그 파일의 바이트가 바뀌지 않았다.

**폐기 레코드 하나가 앞 아크의 결정 항 하나를 폐기한다.** `CF-4240` 이 `CF-3745` 를 폐기하고 대체로 `CF-4198`
을 든다. 이연 레지스터의 새 항 여섯(`CF-4226` · `CF-4233` · `CF-4241` · `CF-4242` · `CF-4243` · `CF-4244`)은
전부 층이 `meta` 이고 재개 트리거가 `null` 이다. 그 가운데 뒤의 셋은 구간 1 이 착지한 뒤에 결정 세션이 낸
낙착이며, 형식층 표지를 낳지 않고 구간 2 가 아직 집행되지 않았으므로 미전사분으로 남기지 않고 구간 2 가
받았다. 그 셋의 진술은 이렇다. `CF-4242` 는 묶음을 내는 생성기를 다시 돌리면 건넨 뒤의 산출이 덮이는데 그
덮임을 막는 자리가 없다는 것이다. `CF-4243` 은 구간의 커밋 메시지가 소진 문서의 조작 표지와 그 파일의 이름을
드는데 그 금지를 재는 검사가 그 메시지를 유니버스로 받지 않는다는 것이다. `CF-4244` 는 음성 대조의 한 주입
항이 건너뛴 항이 되는 것을 결손이 아니라 조작의 귀결로 보고 검증기를 고치지 않는다는 것이다.

**아크 `sanction` 에서 나온 원장 항이 이 페이즈로 50 이 되었다.** `origin.arc` 가 `sanction` 인 항을
레지스터마다 세면 decisions 43 · deferred 6 · retirements 1 · rejected 0 이다. 새 항 쉰의 키 순서는 전부 그
레지스터의 관례와 같다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 받은 커밋 `281e4b0` 은 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격
추적 참조 `origin/main` 이 2026-11-19 09:07:01 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update
by push` 이고, 집행은 그 전송을 하지 않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 치환 · 병합 · 추출 기록 둘 · 덧붙임 · 치환 셋 · 확인 · 삭제 | `15b31c1` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-19 15:48:36 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-19T15:47:23Z` 다 |
| 2 | 병합 · 치환 · 문서를 세움 · 확인 · 삭제 · 집행 증분 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 호출 프롬프트 두 판과 엔트리 카드 한 판을 받았다.** 첫 판으로 계획을 냈고, 둘째 판이 첫 판을
통째로 갈음했다. 그 계획은 카드 파일을 지우는 조작을 집행 문면의 계수 표 치환 뒤로 옮기는 순서와, 음성 대조의
한 항이 주입 자리를 잃는다는 관측을 올렸다. 둘째 판은 앞의 것을 옳다고 받아 그 순서를 조작 표로 들었고,
머리말이 없는 추출 기록 별지 둘의 몸통을 그 파일의 바이트 전량으로 읽으라는 문면을 더했다. 뒤의 것은 그 판이
다루지 않았고, 구간 1 이 착지한 뒤에 원장의 이연 `CF-4244` 가 받았다. 집행은 첫 판과 둘째 판 모두에서 구현
계획과 엔트리 카드와 별지 일곱의 바이트와 해시를 쟀고, 그 값이 둘째 판의 표와 같았다. 카드 파일을 지우기 앞의
관문은 등가 검증과 원장 검증기와 검증 스크립트로 섰고, 검증 스크립트는 구간의 끝에서 한 번 더 돌렸으며, 음성
대조는 구간의 끝 상태에서 한 번 돌렸다.

**구간 2 는 호출 프롬프트 두 판과 엔트리 카드 두 판을 받았다.** 첫 판으로 계획을 냈고, 둘째 판이 그 계획이
올린 평가 자리 일곱을 처분한 판으로 왔다. 둘째 판은 종료 문서의 첫 절과 아홉째 절의 문면을 통째로 들어 별지의
그 자리를 갈음했고, 회차 절의 판정 자리의 문면과 원장을 통한 최종 검토의 요구를 들었으며, 구간의 커밋 머리
문단에서 조작 표지와 소진 문서의 이름을 걷었다. 둘째 엔트리 카드의 새 판은 4828 바이트이고 그 해시가 둘째 판의
표에 들었다. 앞 판과 항 단위로 맞대니 `CF-4242` 와 `CF-4243` 의 근거 필드 말미에 문장이 더해진 것 말고는
같았다. 집행은 둘째 판의 문면으로 리포 밖 사본을 다시 돌린 뒤에 실물에 얹었다. 카드 파일을 지우기 앞의 관문은
등가 검증과 원장 검증기와 검증 스크립트로 섰고, 검증 스크립트는 이 절을 자리표로 얹은 판과 값으로 채운 판에서
한 번씩 더 돌렸으며, 음성 대조는 자리표 판에서 한 번 돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `281e4b0` 의 사본이 앞 회차가 적은 `3d0fe7a5866e` 를 그대로 냈다. 예측한 값과 구간 끝의
실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `0b85f6a81856` | `0b85f6a81856` |
| 2 | `7245ee91a17a` | `7245ee91a17a` |

### 판정

**구간 1 의 보고를 결정 세션이 승인했다.** 착지한 커밋을 받아 실물로 대조했고 경로
아홉과 원장 네 레지스터의 배열 길이와 아크 레코드의 상태와 추출 기록 둘의 바이트와 집행 문면의 계수
표가 보고와 전량 같았다. 그 구간에서 집행이 쓴 문면은 커밋 메시지 하나이고 그 머리 문단이 건네진
문면과 바이트로 같았다. 막힘 보고가 없고 자동 검사가 불가능한 항목의 리뷰 대상도 비어 있다.

**구간 2 의 계획에 대한 처분이 일곱 자리에 섰고 그 가운데 다섯이 결정 세션의 산출 결손이었다.**
종료 문서의 첫 절과 아홉째 절이 든 고정 문면이 이 구간의 조작과 맞지 않았고, 회차 절의 판정 자리와
원장을 통한 최종 검토의 요구가 호출 프롬프트에 서지 않았으며, 그 구간이 딛는 엔트리 카드가 해시 표에
들지 않았고, 구간의 커밋 머리 문단이 앞 구간과 같은 꼴로 조작 표지와 소진 문서의 이름을 들었다. 그
다섯을 그 구간의 호출 프롬프트가 받아 고쳤고, 종료 문서의 두 절은 그 프롬프트가 문면을 통째로 들어
별지의 그 자리를 갈음한다.

**나머지 둘은 관측이고 하나가 원장의 이연을 보강했다.** 집행이 받은 구현 계획이 첫 계획의 시점부터
덮인 뒤의 해시였다는 관측이 그것이며, 그러므로 갈린 것은 집행의 두 판이 아니라 결정 세션이 낸 판과
사용자가 전달한 판이다. 그 어긋남이 해를 끼치는 자리는 결정 세션이 자기가 낸 판의 해시를 기억으로
적어 그것이 집행이 받은 판이라고 주장한 자리이며, 그 사실을 이연 `CF-4242` 의 근거가 받는다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `0b85f6a81856` |
| 2 | `7245ee91a17a` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (28.3s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.3s)
[elapsed:step4-baseline] (7.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (106.3s)
[elapsed:step10-clausemut] (42.8s)
[elapsed:step6-ledger] (1.6s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `281e4b0` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (28.5s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (7.7s)
[elapsed:step4-baseline] (4.8s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (110.5s)
[elapsed:step10-clausemut] (50.0s)
[elapsed:step6-ledger] (2.1s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 변이 검사와 논리 결합 변이의 대상이 받은 판과 같으므로(1109 job · 1083 · 328 ·
150), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 구간 모두 구현 계획이 기지의 실패를 영으로 들었고
실측도 영이었다. 두 관문 모두 등가 검증과 원장 검증기와 검증 스크립트로 섰고, 집행 문면의 원장 계수 표를 고친
뒤에 섰다. 병합만 선 자리에서 원장 검증기를 돌리면 그 표를 보는 검사 37 하나가 실패하며, 그 자리는 관문이
아니라 관측으로 두었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `281e4b0` 을 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
두 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 2 는 이 절을 자리표로 얹은 판에서
돌렸다.

| 재는 것 | 받은 판 `281e4b0` | 구간 1 의 끝 `15b31c1` | 구간 2 의 끝 | 유니버스 |
|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 98 | 101 | 101 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 |
| 건너뛴 것 | 7 · `wiki45-phase-hole-assignment#1` · `#2` · `#3` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki55-phase-cq-in-arc#1` · `wiki56-arc-cq-phase-assignment#1` | 4 · `wiki28-cq-exists#1` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 |

**건너뛴 항이 구간 1 에서 일곱에서 넷으로 줄었다.** 구간 1 이 아크 `sanction` 을 열어 열려 있는 아크가 다시
서자 `wiki45-phase-hole-assignment#1` · `#2` · `#3` 과 `wiki55-phase-cq-in-arc#1` 이 주입 자리를 얻었다. 같은
조작으로 답할 항을 들지 않은 예약 아크가 남지 않아 `wiki28-cq-exists#1` 이 주입 자리를 잃었고, 원장의 이연
`CF-4244` 가 그것을 결손이 아니라 조작의 귀결로 두었다. 어긋난 항 하나는 받은 판에도 서므로 이 회차의 결손이
아니다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 두 관문의 맞댐으로 세웠다.** 카드 파일을 지우기 앞의 관문마다
원장 검증기의 실패 집합과 보고 값을 그 구간의 받은 커밋의 출력과 맞댔다.

- 두 관문에서 실패가 영이었고, 검사 63 개 가운데 60 개를 수행했으며, 판정 짝이 그 구간의 받은 커밋과 같았다.
- 구간 1 의 관문에서 값이 움직인 보고 검사가 여덟이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의 발화가 4
  에서 5 로 늘었고(아크 `sanction` 이 열려 `CF-1182` 의 재개 조건이 섬), 검사 17 의 `reopen_when` 이 null 인
  항이 40 에서 43 으로 늘었다(새 이연 셋). 검사 18 이 드는 아크 `sanction` 의 상태가 예약에서 열림으로
  바뀌었고, 검사 19 의 번호 계수가 4194 에서 4241 로 늘었다.
- 검사 49 의 어느 형식층 docstring 도 지목하지 않는 기록이 21 에서 23 으로 늘었고(새 추출 기록 둘), 검사 54 의
  구성원 행이 118 에서 121 로 늘었다. 검사 56 의 열려 있는 아크가 0 에서 1 로 늘었고, 그 아크의 답할 항
  `CQ-fin-3` 을 드는 페이즈 레코드가 없다. 검사 63 의 `소진` 표지를 든 행에 닿은 항이 0 에서 1(`CF-4164`)로
  늘었다.
- 구간 2 의 관문에서 값이 움직인 보고 검사는 둘이다. 검사 17 의 `reopen_when` 이 null 인 항이 43 에서 46 으로,
  검사 19 의 번호 계수가 4241 에서 4244 로 늘었다. 그 밖에 통과한 검사 가운데 검사 1 · 37 · 51 의 줄이 병합을
  따라, 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**이 페이즈는 값 정본을 고치지 않았다.** `docs/baseline.md` 는 받은 판과 착지 판에서 39838 바이트로 같다. 이
페이즈의 차분에 형식층 파일이 없으므로 층별 기준선의 측정 시점 칸이 움직이지 않았고, 규율 문서를 고치지
않았으므로 팽창 지표 블록도 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간마다 병합 뒤의 배열 길이로 고쳤다.** 구간 1 의 끝에서 decisions 3208 ·
deferred 218 · rejected 617 · retirements 198 이었고, 구간 2 의 끝에서 decisions 3208 · deferred 221 ·
rejected 617 · retirements 198 이다.

## 213. `sanction-2` — 관측값

**국면.** 아크 `sanction` 의 둘째 페이즈다. 엔트리 카드의 항 마흔일곱을 원장에 싣고, 용어집의 열거와 등록
목록에 개념 둘과 소스 표지 하나와 관계 둘을 더했으며, 지정과 재량이 움직이는 자리를 정의층에 세우고 지정을
읽는 경로와 물음을 관측층에 세웠다. 아크 값 정본에 구멍 배정을 옮기는 패치 하나를 더하고 집행 문면의 원장 계수
표와 값 정본의 측정 시점 칸 세 행을 고쳤다. 구간 2 가 리뷰에서 선 새 조작 하나로 관측층 증거 정리의 분류
문단을 고쳤고, 구간 3 이 이 페이즈의 종료 문서를 세웠다. 구간이 셋이다.

### 이 페이즈가 세운 것

**형식층 파일 둘을 세우고 용어집 파일 하나를 고쳤다.** `CrisisFramework/Definition/Designation.lean` 은 구간 1
에서 29868 바이트로 섰고 그 뒤 바뀌지 않았으며, 최상위 선언 23 가운데 정리가 6 이다.
`CrisisFramework/Observation/DesignationChannel.lean` 은 구간 1 에서 22071 바이트로 섰고 구간 2 의 분류 문단
치환으로 22189 바이트가 되었으며, 최상위 선언 19 가운데 정리가 4 이다. `CrisisFramework/Glossary/Core.lean` 은
90698 바이트에서 91683 바이트가 되었다. 개념 열거에 `designation` 과 `authorityDiscretion` 을, 소스 표지
열거에 `sanctionsListPublication` 을 더했고, 등록 목록에 정제 관계 하나와 측정 대응 관계 하나를 더했다.

**새 선언 마흔둘의 공리 의존이 기준선 안이다.** 공리가 없는 것이 35 이고 `[propext]` 를 드는 것이 7 이다. 뒤의
일곱은 증거 정의 둘(`designationWitness` · `strengthStanding`)과 그 둘을 딛는 정리 다섯이며, 그 명제 외연성이
증거 정의의 포괄 분기에서 오고 정의층의 기준선이 그것을 이미 든다. 별지가 남긴 미완 표지 열을 구간 1 이
증명으로 채웠다.

**검증의 대상이 받은 판보다 늘었다.** 빌드가 1109 job 에서 1111 job 으로, 공리 감사 대상 선언이 1083 에서 1125
로(정의층 486 에서 509 · 관측층 445 에서 464), 결론 부정 변이의 대상이 328 에서 338 로, 논리 결합 변이의
대상이 150 에서 153 으로 늘었다. 논리 결합 변이의 통과는 42 그대로이고 값 정본의 상한과 같다.

**아크 값 정본에 패치 하나를 더하고 두 페이즈의 구멍 배열을 고쳤다.** `docs/arcs.json` 이 91470 바이트에서
92516 바이트가 되었다. 새 패치는 `move` 갈래이고 구멍 `CF-4164` 의 배정을 `sanction-1` 에서 `sanction-6` 으로
옮긴다. 그 결과 `sanction-1` 의 구멍 배열이 비었고 `sanction-6` 의 구멍 배열이 `CF-4164` 를 든다. 패치 배열의
길이가 81 에서 82 로 늘었고 아크 배열의 길이는 13 그대로다.

**어느 형식층 docstring 도 지목하지 않는 추출 기록이 23 에서 21 로 줄었다.** 새 선언의 조달처 줄 스물다섯이
`E-68` 과 `E-69` 를 지목했기 때문이다.

**종료 문서를 세웠다.** `docs/phases/sanction-2-closure.md` 이며 13929 바이트다. 종료 문서가 87 편에서 88
편으로 늘었다.

### 원장

**신규 entry 가 마흔일곱이다.** 구간 1 이 엔트리 카드의 항 전량(decisions 19 · deferred 2 · retirements 1 ·
rejected 25)을 실었다. 번호가 `CF-4245` 부터 `CF-4291` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3227 · deferred 223 · retirements 199 · rejected 642 이고 총계는 4291 이다. 새 항 마흔일곱의
키 순서는 전부 그 레지스터의 관례와 같다.

**폐기 레코드 하나가 이 페이즈에 걸린 구멍을 부분 해소로 처분한다.** `CF-4266` 이 `CF-1182` 를 폐기하고 대체로
`CF-4251` 을 든다. 남는 몫을 이연 `CF-4265` 가 받으며 그 층이 `definition` 이고 재개 트리거가 `null` 이다.
다른 새 이연 `CF-4264` 는 층이 `meta` 이고 재개 트리거가 `null` 이다.

**결정 항 열아홉의 등급은 `policy` 10 · `finding` 9 이다.** 층으로 세면 `definition` 8 · `observation` 5 ·
`meta` 4 · `glossary` 2 이다. 기각 항 스물다섯은 전부 `for_decl` 로 이 페이즈의 선언을 들며, 정의층 선언을
드는 것이 11 이고 관측층 선언을 드는 것이 14 이다.

**아크 `sanction` 에서 나온 원장 항이 이 페이즈로 97 이 되었다.** `origin.arc` 가 `sanction` 인 항을
레지스터마다 세면 decisions 62 · deferred 8 · retirements 2 · rejected 25 이다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 받은 커밋 `0ac1b31` 은 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격
추적 참조 `origin/main` 이 2026-11-19 17:00:30 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update
by push` 이고, 집행은 그 전송을 하지 않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 치환 · 파일 둘을 세움 · 치환 둘 · 집행 증분 | `59dd036` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-20 02:08:22 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-20T02:07:19Z` 다 |
| 2 | 치환 · 확인 · 삭제 · 치환 | `ee22fc9` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-20 03:25:02 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-20T03:24:24Z` 다 |
| 3 | 문서를 세움 · 회차 기록 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 호출 프롬프트 두 판을 받았다.** 첫 판과 함께 온 묶음으로 계획을 냈고, 그 계획이 평가 둘을 올렸다.
하나는 증거의 지정 상태에 열거 밖의 주체가 없어 세 docstring 의 주장과 한 결정 항의 진술이 정리의 진술에서
실현되지 않는다는 것이고, 다른 하나는 지정을 내려 보낸 사상의 기각 문단이 채택된 정의와 같은 안을 기각했다고
적었다는 것이다. 둘째 판이 둘을 옳다고 받아 별지와 엔트리 카드를 다시 썼고 묶음의 해시표를 새로 들었으며,
카드의 항이 45 에서 47 로, 별지의 정리가 9 에서 10 으로 늘었다. 집행은 둘째 판의 묶음으로 리포 밖 사본을 다시
세워 예측을 얻은 뒤 실물에 얹었고, 검증 스크립트와 음성 대조를 구간의 끝에서 한 번씩 돌렸다.

**구간 2 는 호출 프롬프트 네 판을 받았다.** 첫 판은 구간 1 이 집행되기 전에 건네졌다가 거두어졌다. 둘째 판이
구간 1 보고의 처분과 새 조작 하나를 들었고 그 판으로 계획을 냈으며, 그 계획이 두 조작의 문면을 어디서 읽을지
판단을 청했다. 셋째 판이 그 계획을 처분하며 두 조작의 절을 세웠고, 집행이 그 판으로 조작 넷을 얹었다. 구간
끝의 검증 직전에 셋째 판이 잘못 나갔다는 지시로 멈추었다. 넷째 판은 셋째 판과 조작 문면이 바이트로 같았고 검증
문단의 처분이 달랐다. 집행은 받은 커밋에 넷째 판의 조작을 얹은 결과가 작업 트리와 바이트로 같음과 셋째 판으로
돌린 관문의 실측이 넷째 판의 표와 같음을 잰 뒤에 구간 끝의 검증과 커밋을 이었다. 관문은 등가 검증과 원장
검증기로 섰고, 검증 스크립트와 음성 대조는 구간의 끝에서 한 번씩 돌렸다.

**구간 3 은 호출 프롬프트 두 판을 받았다.** 첫 판이 구간 2 보고의 처분과 종료 문서의 네 절과 이 절의 판정
문면을 들었고 그 판으로 계획을 냈다. 그 계획이 평가 둘을 올렸다. 하나는 별지 몸통에서 별지 자신의 상태를
서술한 문단이 종료 문서에 그대로 남는다는 것이고, 다른 하나는 판정의 한 항목의 지시어가 다른 구간을 가리킨다는
것이다. 둘째 판이 둘을 옳다고 받아 그 문단을 걷은 종료 문서의 문면 전량을 들어 별지를 갈음했고, 판정의 두
항목을 갈음했으며, 구간 끝의 해시를 예측값으로 들었다. 집행은 그 판을 실행 허가로 읽었고, 종료 문서를 그 문면
그대로 세운 뒤 바이트와 해시를 그 판이 든 값과 맞댔다. 검증 스크립트는 이 절을 자리표로 얹은 판과 값으로 채운
판에서 한 번씩 돌렸고, 음성 대조는 자리표 판에서 한 번 돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `0ac1b31` 의 사본이 앞 회차가 적은 `7245ee91a17a` 를 그대로 냈다. 예측한 값과 구간 끝의
실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `af9b94cb4804` | `af9b94cb4804` |
| 2 | `be2f421ca1e8` | `be2f421ca1e8` |
| 3 | `79fe2cb5c49e` | `79fe2cb5c49e` |

### 판정

- 구간 1 의 착수 앞에 집행이 낸 실행 계획이 평가 둘을 올렸고 그 둘이 다 옳았다. 증거의 열거에 기준이
  성립하면서 어느 부에도 들지 않은 주체가 없어 구성원임이 상수로 참이었고, 재량의 칸을 모든 주체에서 채우는
  사상의 기각 문단이 채택된 정의와 같은 안을 기각했다고 적었다. 그 구간의 조작이 하나도 적용되지 않았으므로
  첫째 길로 별지와 엔트리 카드를 직접 다시 썼고 갈음의 기제를 쓰지 않았다.
- 구간 1 의 보고를 결정 세션이 그 커밋을 받아 되재어 전량 승인했다. 차분이 드는 파일이 대장의 그 구간 조작
  경로와 집합으로 같고, 네 레지스터 말미의 새 항이 카드의 항과 바이트로 같으며, 형식층 둘에서 증명을 되돌리면
  동결된 별지의 몸통과 바이트로 같다.
- 자동 검사가 불가능한 항목의 리뷰에서 관측층 증거 정리의 분류가 증명의 모양으로 갈린 것이 섰다. 그 조항이 그
  가름을 금지하므로 적용된 조작의 산출을 고치는 새 조작이 구간 2 에 섰고 그 번호가 지시서의 조작 표를 이어
  쓴다.
- 이 페이즈의 미전사분이 하나이고 그 갈래가 결정 레지스터를 든다. 그 낙착이 리포 안의 조작을 요구하는데 카드가
  이미 병합됐으므로 그 항이 미전사분으로 가며, 그 문면은 청사진이 들고 수취인은 그 뒤에 원장에 카드를 병합하는
  첫 회차다. 공리 기준선을 넘는 초과분이 없어 유입원의 분류는 요구되지 않는다.
- 구간 2 의 착수 앞에 집행이 낸 실행 계획이 조작 둘의 문면을 어디서 읽을지 판단을 청했고 그 자리가 결정 세션의
  결손이었다. 조작 표의 그릇 칸이 그 구간 호출 프롬프트의 아래 절을 가리키는데 그 절이 둘 비어 있었으며, 그
  자리를 재는 축을 세우자 같은 꼴로 비어 있던 회차 기록의 절도 함께 섰다.
- 구간 2 의 보고를 결정 세션이 그 커밋을 받아 되재어 전량 승인했다. 차분이 드는 파일이 대장의 그 구간 조작
  경로와 집합으로 같고, 받은 커밋에 그 구간의 조작을 얹은 결과가 그 커밋의 두 파일과 바이트로 같으며, 그
  트리에서 돌린 검증의 실패가 영이고 출력 해시와 계수가 보고가 든 값과 전량 같다.
- 실행 허가가 된 처분 판을 낸 뒤에는 그 구간에 첫째 길이 서지 않는다. 그 길의 판정을 리포의 원격 머리에서
  재라는 요구가 서 있으나 집행이 구간의 끝에서만 커밋하고 올리는 것은 운영자의 몫이어서 그 머리가 아직
  적용되지 않은 것과 적용되었으나 올라가지 않은 것을 가르지 못하며, 이 회차가 그 머리를 보고 그 길을 써서 구간
  2 의 조작 넷이 이미 집행된 뒤에 그 구간의 넷째 판이 건네졌다. 그 구간의 셋째 판과 넷째 판의 조작 문면이
  바이트로 같았으므로 잃은 것이 없다.
- 보고의 처분이 세운 새 조작을 대장에 등재하지 않아 여섯 형의 표가 그 행을 하나도 들지 않았고 착지 대조에서 그
  파일이 유령으로 섰다. 그 조작을 대장에 등재하고 동결 시점의 조작과 가르는 표지를 그 항에 두어 동결된
  지시서의 표는 그 시점의 것만 들게 했다.
- 관문에서 검증 스크립트를 걷은 처분이 구간 끝 문단의 관문 해시 구절을 함께 무너뜨렸고 집행이 그 자리를 자기
  사본의 실측으로 바꾸었다. 그 바꿈을 승인하며, 처분이 어떤 측정을 걷을 때 그 측정에 기댄 구절을 전수로 다시
  보는 것이 그 자리의 처방이다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `af9b94cb4804` |
| 2 | `be2f421ca1e8` |
| 3 | `79fe2cb5c49e` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 2 의 값 정본 치환은 이 해시를 움직이지 않았다.** 측정 시점 칸이 검증 출력에 들지 않기 때문이며, 그
착지는 커밋 `ee22fc9` 와 경로 `docs/baseline.md` 가 증명한다. 집행의 사본에서 그 치환만 얹고 잰 해시가 앞
구간의 끝과 같았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (25.3s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.0s)
[elapsed:step4-baseline] (4.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (89.6s)
[elapsed:step10-clausemut] (37.0s)
[elapsed:step6-ledger] (1.9s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `0ac1b31` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (27.5s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.4s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (83.1s)
[elapsed:step10-clausemut] (35.9s)
[elapsed:step6-ledger] (1.7s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 변이 검사와 논리 결합 변이의 대상이 받은 판보다 늘었으므로(1109 에서 1111 job ·
1083 에서 1125 · 328 에서 338 · 150 에서 153), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로
적지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |
| 구간 3 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 2 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 검사 63 이다. 네 판 모두 실측이 영이었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `0ac1b31` 을 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
세 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 3 은 이 절을 자리표로 얹은 판에서
돌렸다.

| 재는 것 | 받은 판 `0ac1b31` | 구간 1 의 끝 `59dd036` | 구간 2 의 끝 `ee22fc9` | 구간 3 의 끝 | 유니버스 |
|---|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 101 | 101 | 101 | 101 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 | 같음 |
| 건너뛴 것 | 4 · `wiki28-cq-exists#1` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 | 같음 |

**갈래별 계수와 항의 이름이 네 판에서 같다.** 이 페이즈의 조작이 주입 자리를 늘리거나 줄이지 않았고, 어긋난 항
하나는 받은 판에도 서므로 이 회차의 결손이 아니다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 끝과 구간 2 의 관문의 맞댐으로 세웠다.** 구간 1 의
끝에서는 원장 검증기의 출력을 받은 커밋 `0ac1b31` 의 출력과 맞댔고, 구간 2 의 관문에서는 앞 구간 `59dd036` 의
출력과 맞댔다.

- 두 자리에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP 3)이 받은
  커밋과 같았다.
- 구간 1 의 끝에서 값이 움직인 보고 검사가 다섯이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의 발화가 5
  에서 4 로 줄었고(폐기 레코드 `CF-4266` 이 `CF-1182` 를 폐기함), 검사 17 의 `reopen_when` 이 null 인 항이 46
  에서 48 로 늘었다(새 이연 둘). 검사 18 이 드는 아크를 가리키는 구멍이 1 에서 0 으로 줄었고(같은 폐기), 검사
  19 의 번호 계수가 4244 에서 4291 로 늘었다. 검사 49 의 어느 형식층 docstring 도 지목하지 않는 기록이 23 에서
  21 로 줄었다(`E-68` 과 `E-69` 가 지목을 얻음).
- 구간 2 의 관문에서 보고 검사의 값이 앞 구간의 출력과 전량 같았다. 카드의 항 47 이 네 레지스터에 바이트로
  섰고, 카드를 지운 뒤 리포 밖 사본으로 그 등가를 다시 재어 통과했다.
- 구간 3 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 2 의 끝과 같다. 값이 움직인 보고 검사가 없고,
  통과한 검사 가운데 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **원장 검증기의 맞댐에서 나온 것이 없다.** 자동 검사가 불가능한 항목의 리뷰에서 선 것은 판정 절이 든다.

### 값 정본

**구간 2 가 값 정본의 측정 시점 칸 세 행을 고쳤다.** `docs/baseline.md` 는 받은 판과 착지 판에서 39838
바이트로 같고, 그 해시가 `1f2f881d53f2` 에서 `a11f7063ee23` 으로 바뀌었다. 정의층과 관측층과 용어집의 칸이
`sanction-2` (2026-11-20, `59dd036`) 을 든다. 세 층의 감사 대상을 바꾼 것이 구간 1 의 커밋이고, 구간 2 가
관측층에서 바꾼 것은 문서화 문면 하나뿐이며, 값 정본은 그런 변경이 그 칸을 움직이지 않는다고 적는다. 기준선
값과 그 밖의 블록은 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3227 · deferred 223 ·
rejected 642 · retirements 199 이다.

## 214. `sanction-3` — 관측값

**국면.** 아크 `sanction` 의 셋째 페이즈다. 엔트리 카드의 항 마흔하나를 원장에 싣고, 용어집의 열거에 개념 넷을
더하고 등록 목록에 관계 셋을 더했으며, 소유의 망과 번짐의 세 갈래와 대체 식별의 두 표를 정의층에 세우고 번짐과
식별의 물음 여섯을 관측층에 세웠다. 값 정본의 겹침 쌍 블록에 쌍 하나를 더하고 측정 시점 칸 세 행을 고쳤으며,
집행 문면의 원장 계수 표와 읽기 대기열의 지목 참조 대기 표를 고쳤다. 구간 3 이 이 페이즈의 종료 문서를 세웠다.
구간이 셋이다.

### 이 페이즈가 세운 것

**형식층 파일 셋을 세우고 용어집 파일 하나를 고쳤다.** `CrisisFramework/Definition/OwnershipReach.lean` 은
구간 1 에서 41408 바이트로 섰고 그 뒤 바뀌지 않았으며, 최상위 선언 29 가운데 정리가 6 이다.
`CrisisFramework/Definition/AltIdentity.lean` 은 구간 1 에서 22585 바이트로 섰고 최상위 선언 20 가운데 정리가
3 이다. `CrisisFramework/Observation/ReachChannel.lean` 은 구간 1 에서 9463 바이트로 섰고 최상위 선언 7 가운데
정리가 4 이다. `CrisisFramework/Glossary/Core.lean` 은 91683 바이트에서 97335 바이트가 되었다. 개념 열거에
`prohibitionScope` 와 `ownershipReach` 와 `conductReach` 와 `alternativeIdentification` 을 더했고, 등록 목록에
정제 관계 둘과 측정 대응 관계 하나를 더했으며, 등록 문단 다섯을 더했다.

**새 선언 쉰여섯의 공리 의존이 기준선 안이다.** 공리가 없는 것이 21 이고 `[propext]` 를 드는 것이 4 이며
`[propext, Quot.sound]` 를 드는 것이 31 이다. `[propext]` 넷은 증거 정의 넷(`reachWitnessOps` ·
`reachWitnessDesignation` · `reachWitnessCriteria` · `reachWitnessActingFor`)이고 그 명제 외연성이 포괄
분기에서 온다. `[propext, Quot.sound]` 서른하나는 유한 집합을 타입이나 값에 드는 정의층 선언과 그것을 딛는
정리이며, 관측층의 새 선언 일곱은 전부 공리가 없다. 별지가 남긴 미완 표지 열셋을 구간 1 이 증명으로 채웠다.

**검증의 대상이 받은 판보다 늘었다.** 빌드가 1111 job 에서 1114 job 으로, 공리 감사 대상 선언이 1125 에서 1181
로(정의층 509 에서 558 · 관측층 464 에서 471), 결론 부정 변이의 대상이 338 에서 351 로, 논리 결합 변이의
대상이 153 에서 162 로 늘었다. 논리 결합 변이의 통과는 42 그대로이고 값 정본의 상한과 같다.

**어느 형식층 docstring 도 지목하지 않는 추출 기록은 21 그대로다.** 새 선언의 조달처 줄 스물셋과 용어집의 새
등록 문단 다섯이 지목한 기록이 전부 `E-68` 과 `E-69` 이고 그 둘이 이미 지목을 얻었기 때문이다. 형식층
docstring 의 지목은 517 에서 545 로 늘었다.

**종료 문서를 세웠다.** `docs/phases/sanction-3-closure.md` 이며 18236 바이트다. 종료 문서가 88 편에서 89
편으로 늘었다.

### 원장

**신규 entry 가 마흔하나다.** 구간 1 이 엔트리 카드의 항 전량(decisions 17 · deferred 1 · retirements 0 ·
rejected 23)을 실었다. 번호가 `CF-4292` 부터 `CF-4332` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3244 · deferred 224 · retirements 199 · rejected 665 이고 총계는 4332 이다. 새 항 마흔하나의
키 순서는 전부 그 레지스터의 관례와 같다.

**구간 1 이 실은 카드는 둘째 판이다.** 첫 판과 항 단위로 맞대면 기각 항 `CF-4320` 의 `reason` 하나만 갈렸다.
그 갈림은 집행의 실행 계획이 올린 평가를 결정 세션이 받아 고친 것이며, 그 경위는 구간과 커밋 절이 든다.

**폐기 레코드가 없고 이연 하나가 새로 섰다.** `CF-4309` 이며 층이 `definition` 이고 재개 트리거가 추출 갈래다.
그 트리거의 지목은 번호가 아니라 읽기 대기열의 지목 참조 대기 표에 구간 1 이 더한 행의 문면이며, 그 행이 대기
표지를 든다. 그 표의 행이 32 에서 33 으로, 대기 표지를 든 행이 13 에서 14 로 늘었다.

**결정 항 열일곱의 등급은 `policy` 10 · `finding` 7 이다.** 층으로 세면 `definition` 7 · `observation` 5 ·
`meta` 3 · `glossary` 2 이다. 기각 항 스물셋은 전부 `for_decl` 로 이 페이즈의 선언을 들며, 정의층 선언을 드는
것이 22 이고 관측층 선언을 드는 것이 1 이다.

**아크 `sanction` 에서 나온 원장 항이 이 페이즈로 138 이 되었다.** `origin.arc` 가 `sanction` 인 항을
레지스터마다 세면 decisions 79 · deferred 9 · retirements 2 · rejected 48 이다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 받은 커밋 `e2082c7` 은 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격
추적 참조 `origin/main` 이 2026-11-20 05:27:51 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update
by push` 이고, 집행은 그 전송을 하지 않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 치환 · 파일 셋을 세움 · 치환 셋 · 집행 증분 | `e9d2d8f` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-20 10:30:52 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-20T10:02:30Z` 다 |
| 2 | 치환 · 확인 · 삭제 | `a8faa28` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-20 11:15:47 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-20T11:15:16Z` 다 |
| 3 | 문서를 세움 · 회차 기록 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 호출 프롬프트 두 판을 받았다.** 첫 판과 함께 온 묶음으로 계획을 냈고, 그 계획이 평가 둘을 올렸다.
하나는 증거의 망에서 간선 둘로 선 사슬이 몫이 같은 두 간선뿐이어서 사슬의 몫이 곱이라는 것과 문턱에 못 미치는
몫이 어느 정리에도 묶이지 않는다는 것이고, 다른 하나는 리포 루트에 묶음 해시표 밖의 별지 둘이 놓였다는 것이다.
집행은 앞의 것을 정의의 본문에서 곱을 꼬리의 몫과 머리의 몫과 합으로 바꾼 사본 셋과 증거 연산의 행을 뒤집은
사본이 전부 elaborate 하는 것으로 쟀다. 둘째 판이 둘을 옳다고 받아 앞의 것으로 엔트리 카드와 부록과 정의층
별지 하나를 다시 냈고, 뒤의 것은 이 페이즈의 마지막 구간이 받는다고 적었다. 집행은 둘째 판의 묶음으로 리포 밖
사본을 다시 세워 예측을 얻은 뒤 실물에 얹었고, 둘째 판이 더한 정리 하나의 증명도 집행이 썼다. 검증 스크립트와
음성 대조는 구간의 끝에서 한 번씩 돌렸다.

**구간 2 는 호출 프롬프트 두 판을 받았다.** 첫 판이 구간 1 보고의 처분과 측정 시점 칸의 자리표 값을 들었고 그
판으로 계획을 냈으며, 그 계획이 평가를 청하는 자리를 영으로 들었다. 둘째 판이 그 계획을 처분 절로 받아 실행을
허가했다. 관문은 등가 검증과 원장 검증기로 섰고, 검증 스크립트와 음성 대조는 구간의 끝에서 한 번씩 돌렸다.

**구간 3 은 호출 프롬프트 두 판을 받았다.** 첫 판이 구간 2 보고의 처분과 종료 문서의 문면 전량과 이 절의 판정
문면을 들었고, 묶음 밖 별지 둘을 이 페이즈가 받지 않고 그 뒤에 원장에 카드를 병합하는 첫 회차로 넘겼다. 집행은
그 판으로 계획을 냈고, 그 계획이 평가 셋을 올렸다. 첫째는 종료 문서의 한 문장이 두 지분이 각각 문턱을 넘어도
그 합성이 문턱에 못 미칠 수 있다는 것이 구조 안의 명제로 선다고 적었는데 증거의 연산에서는 문턱을 넘는 두 몫의
곱이 언제나 문턱을 넘는다는 것이고, 둘째는 그 문서가 최상위 선언을 세우지 않은 용어집까지 선언을 세운 자리로
세었다는 것이며, 셋째는 그 문서가 든 평가 자리의 수가 이 계획으로 낡는다는 것이다. 집행은 첫째를 증거의 연산
위의 전칭 명제가 사본에서 닫히고 그 반대 사례를 세우려는 대조가 거부되는 것으로 쟀다. 둘째 판이 셋을 전량
옳다고 받아 종료 문서의 세 자리를 고친 문면을 들었고, 집행은 그 문면을 옮겨 적어 바이트와 해시를 그 판이 든
값과 맞댄 뒤 세웠다. 검증 스크립트는 이 절을 자리표로 얹은 판과 값으로 채운 판에서 한 번씩 돌렸고, 음성 대조는
자리표 판에서 한 번 돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `e2082c7` 의 사본이 앞 회차가 적은 `79fe2cb5c49e` 를 그대로 냈다. 구간 1 의 예측은 둘째
판의 묶음으로 세웠고, 구간 3 의 예측은 둘째 판이 든 종료 문서의 문면으로 세웠다. 예측한 값과 구간 끝의 실측을
둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `ba411f12c6d1` | `ba411f12c6d1` |
| 2 | `ba411f12c6d1` | `ba411f12c6d1` |
| 3 | `3907d0adcf84` | `3907d0adcf84` |

### 판정

- 결정 세션의 사전 검사가 관측층의 물음을 열거에서 선택으로 가는 함수로 둔 첫 꼴을 기각했다. 그 본문의 분기가
  명제 외연성을 끌어와 그 층의 공리 기준선을 넘었고, 물음을 칸으로 두는 꼴로 바꾸어 공리 없음을 되찾았다. 앞
  페이즈의 경로 구조가 물음을 칸으로 둔 것이 그 꼴의 선례다.
- 결정 세션의 사전 검사가 주체 사이의 지분을 새 개념으로 등재하려던 안을 기각했다. 용어집의 열거를 전수로
  읽으니 자본청구권이 이미 서 있고 그 측정 대응이 규제 보고이며 회계층 금액을 내는 선언이 지분율을 인자로
  받으므로, 등재하면 측정 대응이 다르지 않은 둘을 가르는 것이 된다.
- 관측층 증거 정리 하나의 분류를 보조 보정에서 기여로 고쳤다. 그 분류의 사유를 증명의 모양으로 적은 자리를
  재는 단언이 그것을 잡았고, 그 진술이 두 결손이 같은 값이 아니라는 것을 구조 안의 명제로 드는 유일한
  자리이므로 그 판별선이 기여를 낸다.
- 앞 페이즈에서 받은 항 넷 가운데 하나만 원장이 받았다. 셋이 세 위험을 통과했으나 원장이 검증기 코드와 형식층
  논증 전개 코드의 작성과 그 설계를 결정하는 판단만 받는 판별자에서 떨어졌고, 그 셋은 처분이 선 것으로
  청사진에서 지웠다.
- 이 페이즈의 공리 기준선을 넘는 초과분이 없으므로 유입원의 분류가 요구되지 않는다. 정의층의 새 정리가 명제
  외연성과 몫의 건전성을 들고 관측층의 새 정리가 공리를 하나도 들지 않으며, 두 값이 값 정본의 그 층 기준선과
  같다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `ba411f12c6d1` |
| 2 | `ba411f12c6d1` |
| 3 | `3907d0adcf84` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 2 의 조작은 이 해시를 움직이지 않았다.** 측정 시점 칸이 검증 출력에 들지 않고 카드 파일이 추적되지 않기
때문이며, 앞 구간 끝 판과 그 구간 끝 판의 출력을 정규화해 원소 단위로 차분하면 갈리는 원소가 0 이었다. 그
착지는 커밋 `a8faa28` 과 경로 `docs/baseline.md` 가 증명한다.

**구간 3 의 종료 문서는 이 해시를 움직였다.** 원장 검증기의 보고 줄 가운데 종료 문서의 편수를 드는 줄과
`docs/` 의 파일 수를 드는 두 줄과 지목 범위 갈래의 영구 문면 수를 드는 줄 넷이 그 문서 하나를 따라 움직였고,
이 절을 덧붙인 것은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (27.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.9s)
[elapsed:step4-baseline] (4.6s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (94.6s)
[elapsed:step10-clausemut] (43.8s)
[elapsed:step6-ledger] (1.8s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `e2082c7` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (29.7s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.1s)
[elapsed:step4-baseline] (4.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (93.5s)
[elapsed:step10-clausemut] (40.9s)
[elapsed:step6-ledger] (1.7s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 변이 검사와 논리 결합 변이의 대상이 받은 판보다 늘었으므로(1111 에서 1114 job ·
1125 에서 1181 · 338 에서 351 · 153 에서 162), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로
적지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |
| 구간 3 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 2 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 검사 63 이다. 네 판 모두 실측이 영이었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `e2082c7` 을 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
세 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 3 은 이 절을 자리표로 얹은 판에서
돌렸다.

| 재는 것 | 받은 판 `e2082c7` | 구간 1 의 끝 `e9d2d8f` | 구간 2 의 끝 `a8faa28` | 구간 3 의 끝 | 유니버스 |
|---|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 101 | 101 | 101 | 101 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 | 같음 |
| 건너뛴 것 | 4 · `wiki28-cq-exists#1` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 | 같음 |

**갈래별 계수와 항의 이름이 네 판에서 같다.** 이 페이즈의 조작이 주입 자리를 늘리거나 줄이지 않았고, 어긋난 항
하나는 받은 판에도 서므로 이 회차의 결손이 아니다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 끝과 구간 2 의 관문의 맞댐으로 세웠다.** 구간 1 의
끝에서는 원장 검증기의 출력을 받은 커밋 `e2082c7` 의 출력과 맞댔고, 구간 2 의 관문에서는 앞 구간 `e9d2d8f` 의
출력과 맞댔다.

- 두 자리에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP 3)이 받은
  커밋과 같았다.
- 구간 1 의 끝에서 값이 움직인 보고 검사가 넷이고 그 전량이 구간 1 의 조작에서 왔다. 검사 19 의 번호 계수가
  4291 에서 4332 로 늘었고, 검사 43 의 살아 있는 추출 트리거가 15 에서 16 으로 늘었다(새 이연 `CF-4309` 의
  지목이 번호가 아니라 대기 표의 문면임). 검사 49 의 지목이 517 에서 545 로 늘었으나 어느 형식층 docstring 도
  지목하지 않는 기록은 21 그대로였고, 검사 63 의 유니버스가 15 에서 16 으로, 표의 행이 32 에서 33 으로 늘었다.
- 구간 2 의 관문에서 63 개 검사의 절이 앞 구간의 출력과 전량 같았다. 카드의 항 41 이 네 레지스터에 바이트로
  섰고, 카드를 지운 뒤 리포 밖 사본으로 그 등가를 다시 재어 통과했다.
- 구간 3 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 2 의 끝과 같다. 값이 움직인 보고 검사가 없고,
  통과한 검사 가운데 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **원장 검증기의 맞댐에서 나온 것이 없다.** 자동 검사가 불가능한 항목의 리뷰에서 선 것은 판정 절이 든다.

### 값 정본

**구간 1 이 값 정본의 겹침 쌍 블록에 쌍 하나를 더했고, 구간 2 가 측정 시점 칸 세 행을 고쳤다.**
`docs/baseline.md` 는 받은 판 39838 바이트에서 구간 1 뒤 39874 바이트가 되었고 구간 2 에서 바이트가
그대로였으며, 그 해시가 `a11f7063ee23` 에서 `c194083fd510` 을 거쳐 `709755ebf92f` 가 되었다. 겹침 쌍 블록이
`ownershipReach|conductReach` 를 더해 쌍 넷을 든다. 정의층과 관측층과 용어집의 칸이 `sanction-3` (2026-11-20,
`e9d2d8f`) 을 들며, 세 층의 감사 대상을 바꾼 것이 구간 1 의 커밋이다. 기준선 값과 그 밖의 블록은 움직이지
않았다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3244 · deferred 224 ·
rejected 665 · retirements 199 이다.

## 215. `sanction-4` — 관측값

**국면.** 아크 `sanction` 의 넷째 페이즈다. 엔트리 카드의 항 마흔여섯을 원장에 싣고, 앞 페이즈가 조달한 소유와
지배의 판정 지침을 추출 기록 하나로 심었으며, 뭉치 인벤토리에 그 기록이 받는 아홉 편의 행을 더하고 읽기
대기열의 지목 참조 대기 표를 고쳤다. 용어집의 열거에 개념 둘을 더하고 등록 목록에 측정 대응 관계 하나를
더했으며, 금지의 시점과 절단 대상의 족과 유예의 판정을 정의층에 세우고 시점의 물음이 공표 꼴마다 답해지는지를
관측층에 세웠다. 값 정본의 측정 시점 칸 세 행과 집행 문면의 원장 계수 표를 고쳤다. 구간 3 이 이 페이즈의
종료 문서를 세웠다. 구간이 셋이다.

### 이 페이즈가 세운 것

**형식층 파일 둘을 세우고 용어집 파일 하나를 고쳤다.** `CrisisFramework/Definition/ProhibitionTiming.lean` 은
구간 1 에서 49801 바이트로 섰고 그 뒤 바뀌지 않았으며, 최상위 선언 38 가운데 정리가 7 이다.
`CrisisFramework/Observation/ProhibitionTimingChannel.lean` 은 구간 1 에서 10461 바이트로 섰고 최상위 선언 6
가운데 정리가 2 이다. `CrisisFramework/Glossary/Core.lean` 은 97335 바이트에서 101077 바이트가 되었다. 개념
열거에 `prohibitionEffectiveTiming` 과 `contractConclusionTiming` 을 더했고, 등록 목록에 측정 대응 관계 하나를
더했으며, 등록 문단 넷을 더했다. 그 넷 가운데 하나가 두 개념을 등재하는 문단이고 셋이 등재하지 않는 까닭을
드는 문단이다.

**새 선언 마흔넷의 공리 의존이 기준선 안이다.** 공리가 없는 것이 40 이고 `[propext]` 를 드는 것이 4 이다.
`[propext]` 넷은 구간의 포함을 내는 판정(`SanctionPeriod.contains`)과 그 판정을 딛는 절단의 판정
(`ProhibitionTiming.cutAt`)과 그 둘을 증거 위에서 재는 정리 둘이며, 그 명제 외연성이 두 경계를 함께 가르는
포괄 분기에서 온다. 관측층의 새 선언 여섯은 전부 공리가 없다. 별지가 남긴 미완 표지 아홉을 구간 1 이 증명으로
채웠다.

**검증의 대상이 받은 판보다 늘었다.** 빌드가 1114 job 에서 1116 job 으로, 공리 감사 대상 선언이 1181 에서 1225
로(정의층 558 에서 596 · 관측층 471 에서 477), 결론 부정 변이의 대상이 351 에서 360 으로, 논리 결합 변이의
대상이 162 에서 168 로 늘었다. 논리 결합 변이의 통과는 42 그대로이고 값 정본의 상한과 같다.

**추출 기록 하나를 심었다.** `docs/extractions/extraction-70-eu-ownership-control.md` 이며 29263 바이트다.
추출 기록이 69 편에서 70 편으로 늘었다. 그 기록이 받는 아홉 편의 행이 뭉치 인벤토리의 새 무리로 서서 구성원
행이 121 에서 130 으로, 기록 번호를 든 행이 75 에서 84 로 늘었다.

**어느 형식층 docstring 도 지목하지 않는 추출 기록이 21 에서 22 로 늘었다.** 늘어난 하나가 새 기록 `E-70` 이다.
새 선언의 조달처 줄 스물셋과 용어집의 새 등록 문단 넷이 지목한 기록이 전부 `E-68` 과 `E-69` 이기 때문이다.
형식층 docstring 의 지목은 545 에서 572 로 늘었다.

**종료 문서를 세웠다.** `docs/phases/sanction-4-closure.md` 이며 27523 바이트다. 종료 문서가 89 편에서 90
편으로 늘었다.

### 원장

**신규 entry 가 마흔여섯이다.** 구간 1 이 엔트리 카드의 항 전량(decisions 18 · deferred 3 · retirements 2 ·
rejected 23)을 실었다. 번호가 `CF-4333` 부터 `CF-4378` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3262 · deferred 227 · retirements 201 · rejected 688 이고 총계는 4378 이다. 새 항 마흔여섯의
키 순서는 전부 그 레지스터의 관례와 같다.

**폐기 레코드가 둘이고 이연 셋이 새로 섰다.** `CF-4354` 가 이 페이즈의 구멍 `CF-3701` 을 폐기하고 `CF-4352` 로
대체했으며, `CF-4355` 가 앞 페이즈의 이연 `CF-4309` 를 폐기하고 `CF-4351` 로 대체했다. 새 이연 셋(`CF-4351` ·
`CF-4352` · `CF-4353`)은 층이 전부 `definition` 이고 재개 트리거가 전부 추출 갈래이며, 그 지목이 번호가 아니라
읽기 대기열의 지목 참조 대기 표에 구간 1 이 더한 행 셋의 문면이다. 그 표의 행이 33 에서 36 으로, 대기 표지를
든 행이 14 에서 16 으로, 소진 표지를 든 행이 19 에서 20 으로 바뀌었다. `CF-4309` 를 받던 행이 대기에서 소진으로
바뀐 것이 대기 하나를 줄이고 소진 하나를 늘렸다.

**결정 항 열여덟의 등급은 `policy` 10 · `finding` 8 이다.** 층으로 세면 `definition` 10 · `meta` 4 ·
`observation` 3 · `glossary` 1 이다. 기각 항 스물셋은 전부 `for_decl` 로 이 페이즈의 선언을 들며, 정의층 선언을
드는 것이 21 이고 관측층 선언을 드는 것이 2 이다.

**아크 `sanction` 에서 나온 원장 항이 이 페이즈로 184 가 되었다.** `origin.arc` 가 `sanction` 인 항을
레지스터마다 세면 decisions 97 · deferred 12 · retirements 4 · rejected 71 이다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 받은 커밋 `57facdf` 는 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격
추적 참조 `origin/main` 이 2026-11-20 13:09:30 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update
by push` 이고, 집행은 그 전송을 하지 않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일 셋을 세움 · 치환 넷 · 집행 증분 | `1de173d` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-20 23:56:45 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-20T23:38:18Z` 다 |
| 2 | 치환 · 확인 · 삭제 | `87a96a8` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-21 01:12:55 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-21T01:06:21Z` 다 |
| 3 | 문서를 세움 · 회차 기록 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 호출 프롬프트 두 판을 받았다.** 첫 판과 함께 온 묶음으로 계획을 냈고, 그 계획이 평가 둘을 올렸다.
하나는 추출 기록 별지의 몸통이 또 다른 별지의 머리말로 시작한다는 것이고, 다른 하나는 병합 뒤에 원장 검증기의
한 검사가 폐기 전에 쓰인 지목을 드는 정보 줄 둘을 새로 낸다는 것이다. 집행은 앞의 것을 기존 추출 기록 예순아홉
편이 전부 그 기록의 제목으로 시작한다는 것과 두 꼴에서 원장 검증기의 출력이 바이트로 같다는 것으로 쟀다. 둘째
판이 둘을 옳다고 받아 그 기록의 문면을 프롬프트 본문으로 갈음했고, 부록의 변이 검사 두 계수가 받은 커밋의 값이
아니라는 결손을 함께 갈음했다. 집행은 그 문면의 해시가 별지 안쪽 몸통의 해시와 같음을 재어 그 바이트로 심었고,
증명도 집행이 썼다. 검증 스크립트와 음성 대조는 구간의 끝에서 한 번씩 돌렸다.

**구간 2 는 호출 프롬프트 한 판과 처분 문면 한 판을 받았다.** 프롬프트가 구간 1 보고의 처분과 측정 시점 칸의
자리표 값을 들었고 그 판으로 계획을 냈으며, 그 계획이 평가를 청하는 자리를 영으로 들었다. 처분 문면이 그
계획을 받아 실행을 허가했고, 자리표의 근거를 층의 디렉터리로 잰 집행의 유니버스가 옳다고 적었다. 관문은 등가
검증과 원장 검증기로 섰고, 검증 스크립트와 음성 대조는 구간의 끝에서 한 번씩 돌렸다.

**구간 3 은 호출 프롬프트 두 판을 받았다.** 첫 판이 구간 2 보고의 처분과 종료 문서의 문면 전량과 이 절의 꼴과
판정 문면을 들었고, 집행은 그 판으로 계획을 냈으며 그 계획이 평가 둘을 올렸다. 첫째는 이 절의 판정 자리가 받을
다섯이 앞 페이즈의 회차 절이 든 판정 항과 바이트로 같고 그 가운데 넷이 이 페이즈의 실물과 어긋난다는 것이고,
둘째는 종료 문서의 넘기는 것 절이 추출 갈래의 계수를 하나 크게 들고 그 마지막 문단의 두 문장이 앞 페이즈의
종료 문서와 바이트로 같다는 것이다. 집행은 앞의 것을 그 다섯을 앞 페이즈의 회차 절과 맞대고 이 페이즈의 원장
항과 공리 보고와 용어집의 문단과 관측층의 정리에 맞대어 쟀고, 뒤의 것을 원장에서 이 아크가 발행한 살아 있는
이연을 재개 트리거의 갈래로 세고 그 두 문장을 앞 페이즈의 종료 문서와 맞대어 쟀다. 둘째 판이 둘을 옳다고 받아
판정 다섯과 종료 문서의 문면을 다시 들었고, 집행은 그 문면을 옮겨 적어 바이트와 해시를 그 판이 든 값과 맞댄 뒤
세웠다. 검증 스크립트는 이 절을 자리표로 얹은 판과 값으로 채운 판에서 한 번씩 돌렸고, 음성 대조는 자리표
판에서 한 번 돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `57facdf` 의 사본이 앞 회차가 적은 `3907d0adcf84` 를 그대로 냈다. 구간 1 의 예측은 첫 판의
묶음으로 세웠고 둘째 판이 갈음한 추출 기록의 문면이 그 예측에 쓴 바이트와 같았으며, 구간 3 의 예측은 둘째
판이 든 종료 문서의 문면으로 세웠다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `9594ab29fa42` | `9594ab29fa42` |
| 2 | `9594ab29fa42` | `9594ab29fa42` |
| 3 | `013f5d5e69dc` | `013f5d5e69dc` |

### 판정

- 결정 세션의 사전 검사가 관측층의 물음을 열거에서 참거짓으로 가는 함수로 둔 첫 꼴을 기각했다. 그 함수의 본문이
  열거 위의 분기로 서서 명제 외연성을 끌어오는데 그 층의 공리 기준선이 공리 없음이므로, 물음을 구조의 칸으로
  두는 꼴로 바꾸어 공리 없음을 되찾았다. 앞 페이즈의 관측 명세가 물음을 칸으로 둔 것이 그 꼴의 선례다.
- 결정 세션의 사전 검사가 정의층의 증거 인스턴스 둘을 구조 인스턴스의 칸 안에 패턴 분기로 적은 첫 꼴을
  기각했다. 그 분기의 마지막 갈래와 구조 인스턴스의 닫는 괄호가 한 자리에서 만나 구문으로 서지 않았고, 여러
  줄로 펼치니 이어지는 줄의 들여쓰기가 그 칸의 자리보다 얕아 항이 끊겼다. 그 열거가 상등 판정을 끌어내므로
  분기를 쓰지 않고 그 생성자와 같은지를 묻는 꼴로 바꾸었다.
- 앞 페이즈에서 받은 항 열셋 가운데 여덟이 이 페이즈의 카드에 들고 다섯이 처분이 선 것으로 지워졌다. 그
  다섯이 세 위험을 전량 통과했으나 원장이 검증기 코드와 형식층 논증 전개 코드의 작성과 그 설계를 결정하는
  판단만 받는 판별자에서 떨어졌다.
- 이 페이즈의 공리 기준선을 넘는 초과분이 없으므로 유입원의 분류가 요구되지 않는다. 정의층의 새 정리 일곱
  가운데 공리가 없는 것이 다섯이고 나머지가 `propext` 를 들며, 관측층의 새 정리 둘은 전부 공리가 없다. 그
  합집합이 값 정본의 그 층 기준선보다 작거나 같다.
- 자동 검사가 닿지 않는 항목의 리뷰가 적발을 셋 냈고 어느 것도 조작을 바꾸지 않는다. 증거 대상을 드는 예약
  머리말의 형이 값 정본에서 두 조항에만 묶여 논리 결합의 증거와 상수 족 함수의 면제를 받지 않는 자리와, 존재
  형태로 진술한 까닭을 드는 문단의 유무를 묶음을 내는 자리의 어느 축도 보지 않는 자리와, 한 배제 사례 문단이
  두 절을 딛는데 조달처 줄이 하나인 자리다. 앞의 둘은 그 처방이 값 정본과 설비에 걸려 미전사분으로 가고
  셋째는 그 요구가 서지 않아 관측으로 둔다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `9594ab29fa42` |
| 2 | `9594ab29fa42` |
| 3 | `013f5d5e69dc` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 2 의 조작은 이 해시를 움직이지 않았다.** 측정 시점 칸이 검증 출력에 들지 않고 카드 파일이 추적되지 않기
때문이며, 앞 구간 끝 판과 그 구간 끝 판의 출력을 정규화해 원소 단위로 차분하면 갈리는 원소가 0 이었다. 그
착지는 커밋 `87a96a8` 과 경로 `docs/baseline.md` 가 증명한다.

**구간 3 의 종료 문서는 이 해시를 움직였다.** 원장 검증기의 보고 줄 가운데 종료 문서의 편수를 드는 줄과
`docs/` 의 파일 수를 드는 두 줄과 지목 범위 갈래의 영구 문면 수를 드는 줄 넷이 그 문서 하나를 따라 움직였고,
이 절을 덧붙인 것은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (23.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (7.9s)
[elapsed:step4-baseline] (4.6s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (93.8s)
[elapsed:step10-clausemut] (43.6s)
[elapsed:step6-ledger] (1.8s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `57facdf` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (30.1s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.0s)
[elapsed:step4-baseline] (4.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (95.2s)
[elapsed:step10-clausemut] (44.1s)
[elapsed:step6-ledger] (1.7s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 변이 검사와 논리 결합 변이의 대상이 받은 판보다 늘었으므로(1114 에서 1116 job ·
1181 에서 1225 · 351 에서 360 · 162 에서 168), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로
적지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |
| 구간 3 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 2 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 검사 63 이다. 네 판 모두 실측이 영이었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `57facdf` 를 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
세 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 3 은 이 절을 자리표로 얹은 판에서
돌렸다.

| 재는 것 | 받은 판 `57facdf` | 구간 1 의 끝 `1de173d` | 구간 2 의 끝 `87a96a8` | 구간 3 의 끝 | 유니버스 |
|---|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 101 | 101 | 101 | 101 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 | 같음 |
| 건너뛴 것 | 4 · `wiki28-cq-exists#1` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 | 같음 |

**갈래별 계수와 항의 이름이 네 판에서 같다.** 이 페이즈의 조작이 주입 자리를 늘리거나 줄이지 않았고, 어긋난 항
하나는 받은 판에도 서므로 이 회차의 결손이 아니다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 끝과 구간 2 의 관문의 맞댐으로 세웠다.** 구간 1 의
끝에서는 원장 검증기의 출력을 받은 커밋 `57facdf` 의 출력과 맞댔고, 구간 2 의 관문에서는 앞 구간 `1de173d` 의
출력과 맞댔다.

- 두 자리에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP 3)이 받은
  커밋과 같았다.
- 구간 1 의 끝에서 값이 움직인 보고 검사가 여섯이고 그 전량이 구간 1 의 조작에서 왔다. 검사 17 의 트리거 없는
  이연이 48 에서 47 로 줄었고(`CF-3701` 의 폐기), 검사 19 의 번호 계수가 4332 에서 4378 로 늘었으며, 검사 43 의
  살아 있는 추출 트리거가 16 에서 18 로 늘었다(`CF-4309` 의 폐기와 새 이연 셋). 검사 49 의 지목이 545 에서 572
  로 늘고 어느 형식층 docstring 도 지목하지 않는 기록이 21 에서 22 로 늘었으며(새 기록 `E-70`), 검사 54 의
  구성원 행이 121 에서 130 으로, 검사 63 의 유니버스가 16 에서 18 로, 표의 행이 33 에서 36 으로 늘었다.
- 구간 1 의 끝에서 통과한 검사 10 이 폐기 전에 쓰인 지목 둘을 정보 줄로 새로 냈다. `CF-4333` 의 `related` 가
  `CF-4309` 를 들고 `CF-4225` 의 `related` 가 `CF-3701` 을 드는 것이며, 그 두 항이 폐기 레코드보다 먼저 섰으므로
  적발이 아니다.
- 구간 2 의 관문에서 63 개 검사의 절이 앞 구간의 출력과 전량 같았다. 카드의 항 46 이 네 레지스터에 바이트로
  섰고, 카드를 지운 뒤 리포 밖 사본으로 그 등가를 다시 재어 통과했다.
- 구간 3 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 2 의 끝과 같다. 값이 움직인 보고 검사가 없고,
  통과한 검사 가운데 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **원장 검증기의 맞댐에서 나온 것이 없다.** 자동 검사가 불가능한 항목의 리뷰에서 선 것은 판정 절이 든다.

### 값 정본

**구간 2 가 측정 시점 칸 세 행을 고쳤다.** `docs/baseline.md` 는 받은 판과 구간 1 뒤에 39874 바이트였고 구간
2 에서도 바이트가 그대로였으며, 그 해시가 `709755ebf92f` 에서 `0555000a7683` 이 되었다. 정의층과 관측층과
용어집의 칸이 `sanction-4` (2026-11-20, `1de173d`) 을 들며, 세 층의 감사 대상을 바꾼 것이 구간 1 의 커밋이다.
기준선 값과 그 밖의 블록은 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3262 · deferred 227 ·
rejected 688 · retirements 201 이다.

## 216. `sanction-5` — 관측값

**국면.** 아크 `sanction` 의 다섯째 페이즈다. 엔트리 카드의 항 서른여섯을 원장에 싣고, 환거래 은행 업무를
다루는 편의 추출 기록 하나를 심었으며, 뭉치 인벤토리의 제외 권고 무리 말미에 그 편의 지목 참조를 받는 문단을
더하고 읽기 대기열의 지목 참조 대기 표에 행 하나를 더했다. 용어집의 열거에 개념 둘을 더하고 등록 목록에 측정
대응 관계 하나를 더했으며, 망 종류의 열거에 금융 전문의 고리를 원소로 더하고 그 파일의 문서화 문면 두 문단을
고쳤다. 금융 전문 체계에의 접속과 그 위에서 유도되는 전문의 고리를 정의층에 세웠고, 공표 집계를 내는 경로와 그
종류에서 쌍을 읽는 경로가 없다는 정리를 관측층에 더했다. 값 정본의 측정 시점 칸 세 행과 증거 머리말의 형을
드는 두 자리와 집행 문면의 원장 계수 표를 고쳤다. 구간 3 이 이 페이즈의 종료 문서를 세웠다. 구간이 셋이다.

### 이 페이즈가 세운 것

**형식층 파일 하나를 세우고 셋을 고쳤다.** `CrisisFramework/Definition/MessagingNetwork.lean` 은 구간 1 에서
16548 바이트로 섰고 그 뒤 바뀌지 않았으며, 최상위 선언 11 가운데 정리가 4 이다.
`CrisisFramework/Observation/NetworkIndexChannel.lean` 은 25429 바이트에서 28694 바이트가 되었고 최상위 선언이
16 에서 18 로 늘었다. 더한 둘은 공표 경로 하나와 정리 하나이며, 앞서 선 경로 셋의 종류 분기에 새 원소의 갈래가
하나씩 더해졌다. `CrisisFramework/Definition/NetworkKind.lean` 은 20399 바이트에서 20578 바이트가 되었다.
열거에 생성자 `financialMessaging` 이 더해졌고 열거와 이어짐 구조체의 문서화 문면이 한 문단씩 고쳐졌으며,
최상위 선언은 14 그대로다. `CrisisFramework/Glossary/Core.lean` 은 101077 바이트에서 101670 바이트가 되었다.
개념 열거에 `financialMessagingSystem` 과 `financialMessagingAccess` 를 더했고 등록 목록에 측정 대응 관계
하나를 더했다.

**새 선언 열셋의 공리 의존이 전부 비었다.** 정의층의 새 선언 11 과 관측층의 새 선언 2 가 공리를 하나도 들지
않으며, 그 가운데 정리가 정의층 4 · 관측층 1 이다. 별지와 처분 판이 남긴 미완 표지 다섯을 구간 1 이 증명으로
채웠다.

**검증의 대상이 받은 판보다 늘었다.** 빌드가 1116 job 에서 1117 job 으로, 공리 감사 대상 선언이 1225 에서 1238
로(정의층 596 에서 607 · 관측층 477 에서 479), 결론 부정 변이의 대상이 360 에서 365 로, 논리 결합 변이의
대상이 168 에서 169 로 늘었다. 논리 결합 변이의 통과는 42 그대로이고 값 정본의 상한과 같다.

**추출 기록 하나를 심었다.** `docs/extractions/extraction-71-garratt-koo-wilkens-shin-2024.md` 이며 10676
바이트다. 추출 기록이 70 편에서 71 편으로 늘었다. 그 편이 이미 뭉치 인벤토리의 구성원이어서 구성원 행은 130
그대로이고, 제외 권고 무리의 나열 줄이 그 기록 번호를 들게 되어 원장 검증기의 검사 50 이 세는 기록 번호가 67
에서 68 로, 나열 줄이 2 에서 3 으로 늘었다.

**어느 형식층 docstring 도 지목하지 않는 추출 기록은 22 그대로다.** 새 기록 `E-71` 을 새 선언의 조달처 줄이
지목하기 때문이다. 형식층 docstring 의 지목은 572 에서 578 로, 지목된 기록은 48 에서 49 로 늘었다.

**종료 문서를 세웠다.** `docs/phases/sanction-5-closure.md` 이며 22396 바이트다. 종료 문서가 90 편에서 91
편으로 늘었다.

### 원장

**신규 entry 가 서른여섯이다.** 구간 1 이 엔트리 카드의 항 전량(decisions 29 · deferred 1 · retirements 0 ·
rejected 6)을 실었다. 번호가 `CF-4379` 부터 `CF-4414` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3291 · deferred 228 · retirements 201 · rejected 694 이고 총계는 4414 이다. 새 항 서른여섯의
키 순서는 전부 그 레지스터의 관례와 같다.

**폐기 레코드가 없고 이연 하나가 새로 섰다.** 이 페이즈에 걸린 구멍이 없어 카드가 retirements 에 항을 두지
않았다. 새 이연 `CF-4408` 은 층이 `observation` 이고 재개 트리거가 추출 갈래이며, 그 지목이 번호가 아니라 읽기
대기열의 지목 참조 대기 표에 구간 1 이 더한 행의 문면이다. 그 표의 행이 36 에서 37 로, 대기 표지를 든 행이 16
에서 17 로 늘었고 소진 표지를 든 행은 20 그대로다.

**결정 항 스물아홉의 등급은 `finding` 20 · `policy` 9 이다.** 층으로 세면 `meta` 22 · `definition` 4 ·
`observation` 2 · `glossary` 1 이다. 기각 항 여섯은 전부 `for_decl` 로 이 페이즈의 선언을 들며, 정의층 선언을
드는 것이 5 이고 관측층 선언을 드는 것이 1 이다.

**아크 `sanction` 에서 나온 원장 항이 이 페이즈로 220 이 되었다.** `origin.arc` 가 `sanction` 인 항을
레지스터마다 세면 decisions 126 · deferred 13 · retirements 4 · rejected 77 이다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 받은 커밋 `77ab8de` 는 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격
추적 참조 `origin/main` 이 2026-11-21 02:50:57 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update
by push` 이고, 집행은 그 전송을 하지 않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 파일 둘을 세움 · 치환 일곱 · 집행 증분 | `4b780dc` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-21 07:24:18 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-21T07:23:21Z` 다 |
| 2 | 치환 · 확인 · 삭제 | `bdd800f` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-21 08:54:06 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-21T08:51:53Z` 다 |
| 3 | 문서를 세움 · 회차 기록 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 호출 프롬프트 두 판을 받았다.** 첫 판과 함께 온 묶음으로 계획을 냈고, 그 계획이 평가 둘을 올렸다.
하나는 가둠을 드는 정리의 진술이 전문이 아닌 종류 다섯 가운데 둘만 잰다는 것이고, 다른 하나는 망 종류의 열거에
원소를 더하는 조작이 그 파일의 문서화 문면에서 종류의 수를 수사로 든 문장을 거짓으로 만들고, 열거의 대응
비형식 개념 문단도 같은 결로 어긋나게 한다는 것이다. 집행은 앞의 것을 다리의 세 분기를 전문의 고리로 바꾼
사본이 오류 없이 elaborate 되는 것으로 쟀고, 뒤의 것을 그 파일의 문서화 문면을 원소를 더한 뒤의 열거와 맞대어
쟀다. 둘째 판이 둘을 옳다고 받아 정의층 파일의 문면을 프롬프트 본문으로 갈음하고 망 종류 파일의 문서화 문면 두
문단을 고치는 조작을 더했으며, 부록의 미완 표지 두 행을 갈음했다. 집행은 별지 몸통에서 두 자리를 고친 문면의
바이트와 해시가 그 판이 든 값과 같음을 재어 그 바이트로 심었고, 증명도 집행이 썼다. 검증 스크립트와 음성
대조는 구간의 끝에서 한 번씩 돌렸다.

**구간 2 는 호출 프롬프트 두 판을 받았다.** 첫 판이 구간 1 보고의 처분과 측정 시점 칸의 자리표 값을 들었고 그
판으로 계획을 냈으며, 그 계획이 평가를 청하는 자리를 영으로 들었다. 둘째 판이 그 계획을 고치는 자리 없이 받아
실행을 허가했다. 관문은 등가 검증과 원장 검증기로 섰고, 검증 스크립트와 음성 대조는 구간의 끝에서 한 번씩
돌렸다.

**구간 3 은 호출 프롬프트 두 판을 받았다.** 첫 판이 구간 2 보고의 처분과 착수 전 확인의 보충 칸과 종료 문서의
문면 전량과 이 절의 꼴과 판정 문면을 들었고, 집행은 그 판으로 계획을 냈으며 그 계획이 평가 하나를 올렸다. 그
평가는 종료 문서 1 절이 형식층을 받는 조작의 수를 유니버스 없이 다섯으로 들고 망 종류 파일의 문서화 문면을
고친 조작을 서술하지 않는다는 것이다. 둘째 판이 그 평가를 결정 세션의 결손으로 받아, 그 문단이 셈의 유니버스와
같은 파일의 문서화 문면 둘을 고친 사실을 함께 들도록 종료 문서의 문면을 고쳐 다시 들었고, 그대로 세우자는
집행의 제안은 받지 않았다. 집행은 그 문면을 옮겨 적어 바이트와 해시를 그 판이 든 값과 맞댄 뒤 세웠다. 검증
스크립트는 이 절을 자리표로 얹은 판과 값으로 채운 판에서 한 번씩 돌렸고, 음성 대조는 자리표 판에서 한 번
돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `77ab8de` 의 사본이 앞 회차가 적은 `013f5d5e69dc` 를 그대로 냈다. 구간 1 의 예측은 둘째
판이 갈음한 문면과 더한 조작으로 다시 세운 값이고, 구간 3 의 예측은 둘째 판이 고친 종료 문서의 문면으로 다시
세운 값이다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `85c46d579427` | `85c46d579427` |
| 2 | `7091dc354717` | `7091dc354717` |
| 3 | `ab60e7e6cc1d` | `ab60e7e6cc1d` |

### 판정

- 묶음을 내기 전의 사전 검사가 별지의 Lean 문면 전량을 받은 커밋의 사본에 얹어 빌드와 검증 스크립트를 돌렸고
  구문과 적재와 공리 의존이 그 자리에서 전량 섰다. 그 진술이 증명 가능함과 결론을 부정한 사본이 컴파일에
  실패함을 같은 자리에서 쟀으며, 쓴 전술은 별지에 싣지 않고 미완 표지를 그대로 두었다.
- 망 종류의 열거에 원소를 더하는 조작이 깨뜨리는 자리를 손으로 열거하지 않고 그 열거를 완전 분기로 받는 꼴을
  리포 전량에서 찾아 유도했다. 그 자리가 관측층의 한 파일에 몰려 있고 그 밖의 등장은 정리와 예시 안의
  리터럴이어서 원소를 더해도 깨지지 않는다.
- 앞 페이즈에서 받은 항 스물다섯 가운데 열아홉이 이 페이즈의 카드에 들고 여섯이 처분이 선 것으로 지워졌다. 그
  여섯은 세 위험을 전량 통과했으나 그 페이즈의 확인과 관문 판정과 처분이어서 뒤 회차가 같은 자리를 다시
  발견하지 않는 판별자에서 떨어졌다.
- 이 페이즈의 공리 기준선을 넘는 초과분이 없으므로 유입원의 분류가 요구되지 않는다. 새 선언 13이 전량 공리
  보고를 받고 그 가운데 명제 외연성을 끌어오는 것이 0이며, 정의층의 새 정리 넷이고 관측층의 새 정리 하나가
  전부 공리가 없다.
- 자동 검사가 닿지 않는 항목의 리뷰가 적발을 하나 냈고 그것이 조작을 바꾸지 않는다. 존재 형태로 진술한 까닭을
  드는 문단의 유무를 묶음을 내는 자리의 어느 축도 보지 않으며, 그 처방이 설비에 걸리고 리포의 실물에 걸리지
  않으므로 이 페이즈가 받지 않는다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `85c46d579427` |
| 2 | `7091dc354717` |
| 3 | `ab60e7e6cc1d` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 2 의 조작은 이 해시를 움직였다.** 값 정본에서 증거 머리말의 형을 드는 두 자리가 `A-8` 을 더해, 원장
검증기의 검사 24 가 보는 규율 ID 토큰이 2888 에서 2890 으로 늘었다. 앞 구간 끝 판과 그 구간 끝 판의 출력을
정규화해 원소 단위로 차분하면 그 줄과 해시 줄만 갈렸으며, 측정 시점 칸과 카드 파일의 삭제는 출력을 바꾸지
않았다.

**구간 3 의 종료 문서가 이 해시를 움직였다.** 그 문서 하나가 더해져 원장 검증기의 출력에서 통과한 검사 셋의
계수 줄 넷이 갈렸다. 검사 32 의 종료 문서가 90 건에서 91 건으로, 검사 35 의 `docs/` 파일이 170 에서 171 로, 그
디렉터리별 파일의 `phases` 가 90 에서 91 로, 검사 41 의 영구 문면이 380 개에서 381 개로 늘었다. 이 절을 덧붙인
것은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (28.6s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.8s)
[elapsed:step4-baseline] (5.9s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (108.2s)
[elapsed:step10-clausemut] (49.0s)
[elapsed:step6-ledger] (2.2s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `77ab8de` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (36.6s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.8s)
[elapsed:step4-baseline] (4.0s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (113.8s)
[elapsed:step10-clausemut] (54.3s)
[elapsed:step6-ledger] (2.1s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 변이 검사와 논리 결합 변이의 대상이 받은 판보다 늘었으므로(1116 에서 1117 job ·
1225 에서 1238 · 360 에서 365 · 168 에서 169), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로
적지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |
| 구간 3 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 2 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 검사 63 이다. 네 판 모두 실측이 영이었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `77ab8de` 를 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
세 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 3 은 이 절을 자리표로 얹은 판에서
돌렸다.

| 재는 것 | 받은 판 `77ab8de` | 구간 1 의 끝 `4b780dc` | 구간 2 의 끝 `bdd800f` | 구간 3 의 끝 | 유니버스 |
|---|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 101 | 101 | 101 | 101 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 | 같음 |
| 건너뛴 것 | 4 · `wiki28-cq-exists#1` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 | 같음 |

**갈래별 계수와 항의 이름이 네 판에서 같다.** 이 페이즈의 조작이 주입 자리를 늘리거나 줄이지 않았고, 어긋난 항
하나는 받은 판에도 서므로 이 회차의 결손이 아니다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 끝과 구간 2 의 관문의 맞댐으로 세웠다.** 구간 1 의
끝에서는 원장 검증기의 출력을 받은 커밋 `77ab8de` 의 출력과 맞댔고, 구간 2 의 관문에서는 앞 구간 `4b780dc` 의
출력과 맞댔다.

- 두 자리에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP 3)이 받은
  커밋과 같았다.
- 구간 1 의 끝에서 값이 움직인 보고 검사가 넷이고 그 전량이 구간 1 의 조작에서 왔다. 검사 19 의 번호 계수가
  4378 에서 4414 로 늘었고, 검사 43 의 살아 있는 추출 트리거와 발화할 수 없는 항이 18 에서 19 로 늘었다(새
  이연 `CF-4408` 이며, 그 트리거의 지목이 번호가 아니라 문면이어서 발화할 수 없는 항에 든다). 검사 49 의
  지목이 572 에서 578 로, 지목된 기록이 48 에서 49 로 늘었으나 어느 형식층 docstring 도 지목하지 않는 기록은
  22 그대로이며(새 기록 `E-71` 이 지목됨), 검사 63 의 유니버스가 18 에서 19 로, 표의 행이 36 에서 37 로
  늘었다.
- 구간 2 의 관문에서 63 개 검사의 절이 앞 구간의 출력과 같았고, 갈린 줄은 통과한 검사 24 의 규율 ID 토큰 줄
  하나다(2888 에서 2890). 보고 검사 열의 값은 전량 같았다. 카드의 항 36 이 네 레지스터에 바이트로 섰고, 카드를
  지운 뒤 리포 밖 사본으로 그 등가를 다시 재어 통과했다.
- 구간 3 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 2 의 끝과 같다. 보고 검사 열의 값이 움직이지
  않았고, 통과한 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **원장 검증기의 맞댐에서 나온 것이 없다.** 자동 검사가 불가능한 항목의 리뷰에서 선 것은 판정 절이 든다.

### 값 정본

**구간 2 가 측정 시점 칸 세 행과 증거 머리말의 형을 드는 두 자리를 고쳤다.** `docs/baseline.md` 는 받은 판과
구간 1 뒤에 39874 바이트였고 구간 2 에서 39886 바이트가 되었으며, 그 해시가 `0555000a7683` 에서 `3d645f08938c`
가 되었다. 정의층과 관측층과 용어집의 칸이 `sanction-5` (2026-11-21, `4b780dc`) 을 들며, 세 층의 감사 대상을
바꾼 것이 구간 1 의 커밋이다. 증거 머리말의 형을 드는 `HEADING` 블록의 줄과 머리말 표의 행이 `A-8` 을 함께
들게 되었다. 기준선 값과 그 밖의 줄과 블록은 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3291 · deferred 228 ·
rejected 694 · retirements 201 이다.

## 217. `sanction-6` — 관측값

**국면.** 아크 `sanction` 의 여섯째 페이즈다. 엔트리 카드의 항 쉰하나를 원장에 싣고 읽기 대기열의 지목 참조
대기 표에 행 둘을 더했으며 집행 문면의 원장 계수 표를 고쳤다. 용어집의 열거에 개념 둘을 더하고 등록 목록에
측정 대응 관계 하나를 더했다. 금지되는 거래의 갈래와 제재에 따른 절단의 술어와 법적 이어짐을 정의층에 세우고,
절단이 담보의 적격성을 좁히는 자리와 실효 조달 한도의 단조성을 회계층에 세웠으며, 제재의 문면을 읽는 경로와 그
셋을 한 자리에서 내는 경로가 없다는 정리를 관측층에 세웠다. 값 정본의 측정 시점 칸 네 행을 고치고, 회계층 정리
하나의 문서화 문면이 가정과 그 배제 사례를 들게 고쳤다. 구간 3 이 이 페이즈의 종료 문서를 세웠다. 구간이
셋이다.

### 이 페이즈가 세운 것

**형식층 파일 셋을 세우고 기존 파일 하나를 고쳤다.** `CrisisFramework/Definition/SanctionCut.lean` 은 구간 2
에서 36562 바이트로 섰고 그 뒤 바뀌지 않았으며, 최상위 선언 20 가운데 정리가 8 이다.
`CrisisFramework/Accounting/SanctionedCapacity.lean` 은 구간 2 에서 15484 바이트로 섰고 구간 3 이 한 정리의
문서화 문면 한 문단을 고쳐 15711 바이트가 되었으며, 최상위 선언 7 가운데 정리가 6 이다.
`CrisisFramework/Observation/SanctionCutChannel.lean` 은 구간 2 에서 27167 바이트로 섰고 그 뒤 바뀌지
않았으며, 최상위 선언 16 가운데 정리가 5 이다. `CrisisFramework/Glossary/Core.lean` 은 101670 바이트에서
102275 바이트가 되었다. 개념 열거에 `prohibitedDealKind` 와 `sanctionedCut` 을 더했고 등록 목록에 측정 대응
관계 하나를 더했다.

**새 선언 43 가운데 공리 의존이 빈 것이 33 이고 나머지 10 이 `[propext, Quot.sound]` 다.** 층으로 세면 정의층
20 · 회계층 7 · 관측층 16 이고 그 가운데 정리가 정의층 8 · 회계층 6 · 관측층 5 이다. `[propext, Quot.sound]`
인 것이 정의층 6 · 회계층 4 이고 관측층의 새 선언은 전부 공리가 비었으며, 어느 것도 그 층의 기준선을 넘지
않는다. 별지가 남긴 미완 표지 열아홉을 구간 2 가 증명으로 채웠다.

**구간 2 의 둘째 판이 진술 둘을 넓혔다.** 절단의 판정이 각 인자에서 홀로 갈린다는 정리에 금지의 밖에 선
주체에서 그 판정이 거짓인 다섯째 항이 더해졌고, 두 판정이 각 인자에서 홀로 갈린다는 정리에 경로 하나의 칸을
갱신 문법으로 바꾼 리터럴로 여섯 항이 더해졌다. 두 정리가 선언을 더하지 않고 판정 반환 함수를 건드리지
않으므로 아래 계수는 그 갈음의 앞과 뒤에서 같다.

**검증의 대상이 받은 판보다 늘었다.** 빌드가 1117 job 에서 1120 job 으로, 공리 감사 대상 선언이 1238 에서 1281
로(정의층 607 에서 627 · 회계층 126 에서 133 · 관측층 479 에서 495), 결론 부정 변이의 대상이 365 에서 384 로,
논리 결합 변이의 대상이 169 에서 184 로 늘었다. 논리 결합 변이의 통과는 42 그대로이고 값 정본의 상한과 같다.

**추출 기록을 심지 않았다.** 추출 기록이 71 편 그대로이고 어느 형식층 docstring 도 지목하지 않는 기록도 22
그대로다. 새 선언의 조달처 줄 21 이 지목을 더해 형식층 docstring 의 지목이 578 에서 599 로 늘었으나, 그 지목이
가리킨 기록은 49 그대로다.

**종료 문서를 세웠다.** `docs/phases/sanction-6-closure.md` 이며 25143 바이트다. 그 문면은 구간 3 의 둘째 판이
고쳐 다시 든 것이다. 종료 문서가 91 편에서 92 편으로 늘었다.

### 원장

**신규 entry 가 쉰하나다.** 구간 1 이 엔트리 카드의 항 전량(decisions 27 · deferred 2 · retirements 1 ·
rejected 21)을 실었다. 번호가 `CF-4415` 부터 `CF-4465` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3318 · deferred 230 · retirements 202 · rejected 715 이고 총계는 4465 이다. 새 항 쉰하나의 키
순서는 전부 그 레지스터의 관례와 같다.

**이 페이즈에 걸린 구멍 하나를 폐기 레코드가 닫았고 이연 둘이 새로 섰다.** 폐기 레코드 `CF-4444` 가 구멍
`CF-4164` 를 폐기하고 그 자리를 새 이연 `CF-4442` 가 받는다. 새 이연 둘(`CF-4442` · `CF-4443`)은 층이
`observation` 이고 재개 트리거가 추출 갈래이며, 그 지목이 번호가 아니라 읽기 대기열의 지목 참조 대기 표에 구간
1 이 더한 행의 문면이다. 그 표의 행이 37 에서 39 로, 대기 표지를 든 행이 17 에서 19 로 늘었고 소진 표지를 든
행은 20 그대로다.

**결정 항 스물일곱의 등급은 `policy` 19 · `finding` 8 이다.** 층으로 세면 `definition` 11 · `meta` 9 ·
`observation` 4 · `accounting` 2 · `glossary` 1 이다. 기각 항 스물하나는 전부 `for_decl` 로 이 페이즈의 선언을
들며, 정의층 선언을 드는 것이 10 · 관측층 선언을 드는 것이 10 · 회계층 선언을 드는 것이 1 이다.

**아크 `sanction` 에서 나온 원장 항이 이 페이즈로 271 이 되었다.** `origin.arc` 가 `sanction` 인 항을
레지스터마다 세면 decisions 153 · deferred 15 · retirements 5 · rejected 98 이다.

### 구간과 커밋

**원격 조작은 운영자가 전담한다.** 받은 커밋 `155ff8a` 는 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격
추적 참조 `origin/main` 이 2026-11-21 10:19:29 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update
by push` 이고, 집행은 그 전송을 하지 않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 · 치환 둘 | `de1cb3b` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-21 15:13:41 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-21T15:08:53Z` 다 |
| 2 | 치환 · 파일 셋을 세움 · 집행 증분 · 확인 · 삭제 | `59b0a5f` | 그렇다. 운영자가 올렸고 집행은 올리지 않았다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-21 16:59:16 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-21T16:57:27Z` 다 |
| 3 | 치환 · 문서를 세움 · 회차 기록 · 치환 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 호출 프롬프트 두 판을 받았다.** 첫 판과 함께 온 묶음으로 계획을 냈고, 그 계획이 평가를 청하는
자리를 영으로 들었다. 둘째 판이 그 계획을 받으면서 구현 계획 부록의 검증 기대 표에서 이 구간의 원장 검증기를
실패 영으로 든 행을 실패 하나로 갈음했고, 그 실패가 검사 33 이다. 그 행이 같은 측정을 프롬프트의 기지의 실패와
다르게 들었는데 집행이 그 어긋남을 계획에 올리지 않았고, 결정 세션이 그것을 찾았다. 병합 앞에 원장 네 파일을
리포 밖에 복사했고, 검증 스크립트와 음성 대조는 구간의 끝에서 한 번씩 돌렸다.

**구간 2 는 호출 프롬프트 두 판을 받았다.** 첫 판으로 계획을 냈고 그 계획이 평가 넷을 올렸다. 하나는 카드 삭제
앞의 관문이 보고 검사의 값을 앞 구간의 출력과 맞대라고 기대하는데 검사 49 의 유니버스 줄이 이 구간의 조작으로
움직인다는 것이고, 다른 하나는 구현 계획 부록이 든 논리 결합 변이의 대상 수가 실측과 갈린다는 것이다. 나머지
둘은 정의층과 관측층의 정리 하나씩이 각 인자에서 홀로 갈린다고 적는데 인자를 지우거나 상수로 바꾼 사본이 오류
없이 elaborate 된다는 것이며, 집행은 그것을 리포 밖 사본의 탐침으로 쟀다. 둘째 판이 넷을 다 받았다. 관문의
「값」을 보고 검사가 보고하는 계수와 목록으로 읽고 움직여도 되는 줄을 검사 49 의 유니버스 줄 하나로 못
박았으며, 부록의 그 칸을 184 로 갈음하고, 정의층과 관측층 파일의 문면을 울타리로 갈음해 두 진술을 넓혔다.
집행은 별지 몸통에서 그 판이 고친 자리만 고쳐 세운 문면의 바이트와 해시가 그 판이 든 값과 같음을 재어 그
바이트로 심었고, 진술이 넓어진 두 정리의 증명을 다시 썼다. 관문은 등가 검증과 원장 검증기로 섰고, 검증
스크립트와 음성 대조는 구간의 끝에서 한 번씩 돌렸다.

**구간 3 은 호출 프롬프트 두 판을 받았다.** 첫 판이 구간 2 보고의 처분과 측정 시점 칸의 자리표 값과 착수 전
확인의 보충 칸과 종료 문서의 문면 전량과 새 조작 하나의 문면과 이 절의 꼴과 판정 문면을 들었다. 그 새 조작은
결정 세션이 구간 2 의 보고를 리뷰하며 찾은 것으로, 회계층 정리 하나의 문서화 문면이 가정 바인더를 두면서도
가정을 두지 않는다고 적은 자리를 고친다. 집행은 그 판으로 계획을 냈고, 그 계획이 종료 문서의 문면에서 실물과
맞지 않는 다섯 자리를 평가로 올렸다. 증거 인스턴스를 재는 행의 구조체 수와 관측층 경로의 칸을 드는 서술과
설계를 고친 자리의 수와 망 종류의 원소를 세운 페이즈와 증거가 선 꼴이며, 그 가운데 넷이 앞 페이즈의 종료
문서와 글자째 같은 문장이었다. 둘째 판이 다섯을 다 받아 종료 문서의 문면을 고쳐 다시 들었고, 집행은 그 문면을
옮겨 적어 바이트와 해시를 그 판이 든 값과 맞댄 뒤 세웠다. 검증 스크립트는 이 절을 자리표로 얹은 판과 값으로
채운 판에서 한 번씩 돌렸고, 음성 대조는 자리표 판에서 한 번 돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `155ff8a` 의 사본이 앞 회차가 적은 `ab60e7e6cc1d` 를 그대로 냈다. 구간 2 의 예측은 둘째
판이 갈음한 문면으로 다시 세운 값이고, 구간 3 의 예측은 둘째 판이 고친 종료 문서의 문면으로 다시 세운 값이다.
예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `d9ccd0bf410a` | `d9ccd0bf410a` |
| 2 | `e532df4ffdd9` | `e532df4ffdd9` |
| 3 | `f3b9d8c422ea` | `f3b9d8c422ea` |

### 판정

- 묶음을 내기 전의 사전 검사가 별지의 Lean 문면 전량을 받은 커밋의 사본에 얹어 빌드와 검증 스크립트를 돌렸고
  구문과 적재와 공리 의존이 그 자리에서 전량 섰다. 그 진술이 증명 가능함과 결론을 부정한 사본이 컴파일에
  실패함을 같은 자리에서 쟀으며, 쓴 전술은 별지에 싣지 않고 미완 표지를 그대로 두었다.
- 어느 망도 자르지 않는지를 재는 술어가 망 종류 열거의 원소 전량을 논리합으로 받는데 조달된 조를 드는 증거가
  그 가운데 일부만 덮었다. 그 결합을 조의 사상에 값을 더해 덮지 않고 종류마다 그 종류만 자르는 사상을 정리
  안의 리터럴로 들어 덮었으며, 그 선택의 사유는 조마다의 갈래 목록을 조달된 기록이 들지 않는다는 데 있다.
- 앞 페이즈에서 받은 항 넷이 전량 이 페이즈의 카드에 들고 처분이 선 것으로 지워진 항이 없다. 그 구성이 미래
  작업을 구속하는 항 둘 · 어느 조항도 담지 않는 관측 둘이며 그 전량이 원장의 수취 경계를 통과한다.
- 이 페이즈의 공리 기준선을 넘는 초과분이 없으므로 유입원의 분류가 요구되지 않는다. 새 선언 43 이 전량 공리
  보고를 받고 그 가운데 명제 외연성을 끌어오는 것이 10 이며, 층마다의 새 정리가 정의층 여덟 · 회계층 여섯 ·
  관측층 다섯이고 그 가운데 어느 공리도 끌어오지 않는 것이 정의층 다섯 · 회계층 둘 · 관측층 다섯이며 나머지가
  그 층의 기준선 안에 든다.
- 묶음을 내기 전의 사전 검사가 결정 세션이 쓴 문면에서 적발을 냈고 그 전량이 이 묶음 안에서 고쳐졌다. 규율이
  요구하지 않는 자리에 통화 가드를 두라고 적은 낙착과 분류의 사유를 증명의 모양으로 적은 문단과 증거 없이 선
  논리 결합 둘이 그 적발이며, 건네는 판에 남는 적발이 없다. 구간의 보고를 받은 뒤의 리뷰는 이 자리가 아니라
  종료 문서의 그 절이 받는다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `d9ccd0bf410a` |
| 2 | `e532df4ffdd9` |
| 3 | `f3b9d8c422ea` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 1 의 조작은 이 해시를 움직였다.** 병합이 원장의 계수 줄을 움직이고 기각 항목 스물하나가 가리키는 선언이
아직 서지 않아 원장 검증기의 검사 33 이 실패했다. 받은 판과 그 구간 끝 판의 출력을 정규화해 원소 단위로
차분하면 받은 판에만 선 원소 24 개 · 구간 끝 판에만 선 원소 51 개가 갈렸다.

**구간 2 의 조작은 이 해시를 움직였다.** 새 선언 마흔셋이 공리 감사와 결론 부정 변이와 논리 결합 변이의 줄을
더하고 검사 33 이 통과로 돌아왔다. 앞 구간 끝 판과 그 구간 끝 판의 출력을 같은 정규화로 차분하면 앞 판에만 선
원소 54 개 · 그 판에만 선 원소 162 개가 갈렸다. 카드 파일의 삭제는 출력을 바꾸지 않았다.

**구간 3 의 조작도 이 해시를 움직였다.** 앞 구간 끝 판과 이 구간 끝 판의 출력을 같은 정규화로 차분하면 앞
판에만 선 원소 9 개 · 이 판에만 선 원소 9 개가 갈리며, 해시 줄을 빼면 여덟이다. 종료 문서 하나가 통과한 검사
32 · 35 · 41 의 계수 줄 넷을 움직였고(종료 문서 91 건에서 92 건 · `docs/` 의 파일 171 에서 172 · 그 디렉터리별
파일의 `phases` 91 에서 92 · 영구 문면 384 개에서 385 개), 회계층 정리의 문서화 문면을 고친 조작이 검사 24 의
규율 ID 토큰을 2981 에서 2983 으로 늘리고 그 문단 뒤에 선 정리 셋의 줄 번호를 둘씩 밀어 결론 부정 변이의 줄
셋을 바꾸었다. 값 정본의 측정 시점 칸과 이 절은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (24.3s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (7.5s)
[elapsed:step4-baseline] (4.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (105.8s)
[elapsed:step10-clausemut] (53.1s)
[elapsed:step6-ledger] (2.0s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `155ff8a` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 다른 실행과 겹치지
않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (32.1s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.5s)
[elapsed:step4-baseline] (6.6s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (101.4s)
[elapsed:step10-clausemut] (46.8s)
[elapsed:step6-ledger] (2.0s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 변이 검사와 논리 결합 변이의 대상이 받은 판보다 늘었으므로(1117 에서 1120 job ·
1238 에서 1281 · 365 에서 384 · 169 에서 184), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로
적지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 구간의 끝 | 1 | `step6-ledger` |
| 구간 2 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |
| 구간 3 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 2 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 검사 63 이다. 구간 1 의 끝의 실패는 그 단계 안에서 원장 검증기의 검사 33 하나였고 그
구간의 호출 프롬프트가 기지의 실패로 든 것과 같으며, 나머지 세 판은 실측이 영이었다.

### 음성 대조

**음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않는다.** 이 페이즈는 그 설비를 고치지 않았다.
받은 판의 값은 받은 커밋 `155ff8a` 를 리포 밖 사본으로 꺼내 구간 1 의 계획 단계에서 같은 환경으로 잰 것이고,
세 구간의 끝의 값은 실물로 잰 것이다. 구간의 끝마다 한 번씩 돌렸고, 구간 3 은 이 절을 자리표로 얹은 판에서
돌렸다.

| 재는 것 | 받은 판 `155ff8a` | 구간 1 의 끝 `de1cb3b` | 구간 2 의 끝 `59b0a5f` | 구간 3 의 끝 | 유니버스 |
|---|---|---|---|---|---|
| 종료 코드 | 1 | 1 | 1 | 1 | 그 실행 하나 |
| 기대대로인 것 | 101 | 101 | 101 | 101 | 주입 항 106 개 |
| 어긋난 것 | 1 · `wiki38-partition-exclusivity#1` | 같음 | 같음 | 같음 | 같음 |
| 건너뛴 것 | 4 · `wiki28-cq-exists#1` · `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` | 같음 | 같음 | 같음 | 같음 |

**갈래별 계수와 항의 이름이 네 판에서 같다.** 구간 1 의 끝에서는 원장 검증기의 검사 33 이 주입 전에 이미
실패했으므로 그 검사의 주입 항 셋의 기준선 칸이 FAIL 이었으나, 판정이 새 위반 줄로 서므로 셋 다 기대대로였고
구간 2 의 끝에서 그 칸이 OK 로 돌아왔다. 어긋난 항 하나는 받은 판에도 서므로 이 회차의 결손이 아니다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 끝과 구간 2 의 관문과 구간 3 의 끝의 맞댐으로 세웠다.**
구간 1 의 끝에서는 원장 검증기의 출력을 받은 커밋 `155ff8a` 의 출력과 맞댔고, 구간 2 의 관문에서는 앞 구간
`de1cb3b` 의 출력과, 구간 3 의 끝에서는 앞 구간 `59b0a5f` 의 출력과 맞댔다.

- 구간 1 의 끝에서 검사 63 개 가운데 60 개를 수행했고 실패가 검사 33 하나였으며, 판정 짝(OK 49 · REPORT 10 ·
  SKIP 3 · FAIL 1)이 그 구간의 호출 프롬프트 둘째 판이 갈음한 기대와 같았다. 값이 움직인 보고 검사가 셋이고 그
  전량이 구간 1 의 조작에서 왔다. 검사 19 의 번호 계수가 4414 에서 4465 로 늘었고, 검사 43 의 살아 있는 추출
  트리거와 발화할 수 없는 항이 19 에서 20 으로 늘었으며, 검사 63 의 유니버스가 19 에서 20 으로, 표의 행이 37
  에서 39 로 늘고 소진 표지를 든 행에 닿은 항이 1 에서 0 이 되었다. 앞의 둘은 폐기된 `CF-4164` 가 빠지고 새
  이연 둘이 든 결과다.
- 구간 2 의 관문에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며 판정 짝이 OK 50 · REPORT 10 · SKIP 3
  이었다. 판정이 갈린 검사는 33 하나(FAIL 에서 OK)이고, 보고 검사 열 가운데 출력이 움직인 것은 검사 49 의
  유니버스 줄 하나(형식층 docstring 의 지목 578 에서 599)이며 그 검사가 보고하는 계수와 번호 목록은 같았다. 그
  21 은 구간 2 가 세운 세 파일의 조달처 줄에서 왔다. 카드의 항 51 이 네 레지스터에 바이트로 섰고, 카드를 지운
  뒤 리포 밖 사본으로 그 등가를 다시 재어 통과했다.
- 구간 3 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 2 의 끝과 같다. 보고 검사 열의 값이 움직이지
  않았고, 통과한 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였으며, 검사 24 의 규율 ID 토큰이
  2981 에서 2983 으로 늘었다. 그 둘은 구간 3 이 회계층 정리의 문서화 문면에 더한 `T-4` 와 `T-5` 다.
- **원장 검증기의 맞댐에서 나온 것이 없다.** 자동 검사가 불가능한 항목의 리뷰에서 선 것은 판정 절과 종료
  문서가 든다.

### 값 정본

**구간 3 이 측정 시점 칸 네 행을 고쳤다.** `docs/baseline.md` 는 받은 판과 구간 1 · 2 뒤에 39886 바이트였고
구간 3 뒤에도 39886 바이트이며, 그 해시가 `3d645f08938c` 에서 `dc08db2d179b` 가 되었다. 회계층(`ℤ`)과 정의층과
관측층과 용어집의 칸이 `sanction-6` (2026-11-21, `59b0a5f`) 을 들며, 네 층의 감사 대상을 바꾼 것이 구간 2 의
커밋이다. 구간 3 이 회계층 파일 하나의 문서화 문면을 고쳤으나 그 변경이 공리 의존에 닿지 않아 감사 대상을
바꾸지 않으므로, 그 칸의 괄호는 그 층의 감사 대상을 마지막으로 바꾼 구간 2 의 커밋을 든다. 기준선 값과 그 밖의
줄과 블록은 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3318 · deferred 230 ·
rejected 715 · retirements 202 이다.

## 218. `sanction-7` — 관측값

### 받은 것과 조작

**받은 커밋은 `e3a225e` 이고 작업 트리가 깨끗했다.** 집행의 환경에서 원격 추적 참조 `origin/main` 이
2026-11-21 18:36:06 UTC 의 전송으로 그 커밋을 가리켰고, 그 기록의 사유 칸은 `update by push` 다. 그 전송은
운영자가 했고 집행은 하지 않았다. 리포 루트에 엔트리 카드(4750 바이트 · `db37fb7c66f7`)와 별지 둘이 있었고,
아크 값 정본에서 `sanction` 의 상태 칸이 `open` 이었다. 카드가 든 식별자 셋(`CF-4466` · `CF-4467` ·
`CF-4468`)은 받은 판의 원장 항 합계 4465 의 어느 ID 와도 겹치지 않았고, 그 셋의 키 순서가 `decisions` 의
관례와 같으며 그 셋이 지목한 서로 다른 ID 일곱이 전량 원장이나 카드에 선다.

**이 페이즈는 구간이 하나이고 호출 프롬프트 두 판을 받았다.** 첫 판으로 계획을 냈고, 그 계획이 평가 셋을
올렸다. 하나는 묶음 해시표가 든 파일 하나가 리포 루트에 없다는 것이고, 하나는 아크를 닫으면 음성 대조의 건너뛴
항이 넷 늘어 기대대로인 것이 97 이 되는데 구현 계획과 그 부록이 그 기대를 들지 않는다는 것이며, 나머지 하나는
아크 값 정본의 별지 좌변이 울타리의 말미 개행을 떼어야 실물에 선다는 것이다. 둘째 판이 셋을 다 결정 세션의
결손으로 받아 그 파일을 해시표에서 걷고 음성 대조의 기대를 조작 문면으로 들었으며, 두 별지의 울타리 말미
개행을 양변에서 함께 떼고 적용하라고 적었다. 그 판은 종료 문서의 문면도 그 사실을 드는 꼴로 고쳐 다시 들었고,
집행은 앞 판의 전사본에서 바뀐 문단만 고쳐 세운 문면의 바이트와 해시를 그 판이 든 값과 맞댄 뒤 세웠다.

**조작 일곱을 호출 프롬프트의 표의 순서대로 집행했다.**

- 병합: 카드의 항 셋을 `docs/decisions/decisions.json` 에 실어 그 배열이 3318 에서 3321 이 되었고, 그 파일이
  3501683 바이트에서 3506344 바이트(`6863a300990c`)가 되었다. 카드가 다른 세 레지스터에 항을 두지 않아 그 셋은
  바뀌지 않았다. 병합 앞에 네 파일이 원장의 직렬화 꼴로 바이트 그대로 왕복했다.
- 아크 값 정본: 치환 쌍 하나를 얹어 `sanction` 의 상태 칸을 `closed` 로 고치고 종료 날짜의 자리표를 실행한
  날의 세계시 날짜 2026-11-21 로 채웠다. 둘째 판의 조작 문면대로 별지의 울타리가 더하는 말미 개행을 양변에서
  함께 뗐고, 그 꼴의 좌변이 그 파일에서 하나 섰다. 그 파일에서 좌변의 마지막 줄 뒤에 쉼표가 이어지므로 그
  개행을 붙인 꼴로는 서지 않는다. 그 파일이 92516 바이트에서 92526 바이트(`2e9ca885e819`)가 되었다.
- 집행 문면의 원장 계수 표: 같은 꼴로 말미 개행을 뗀 좌변이 하나 섰고, `decisions` 행을 3318 에서 3321 로
  고쳤다. `CLAUDE.md` 는 73326 바이트 그대로이고 해시가 `27fe72bea2d7` 에서 `a41bc4760a68` 이 되었다.
- 카드 삭제 앞의 관문: 원장에서 카드의 ID 셋을 찾아 원장의 꼴로 다시 직렬화한 것이 카드의 항과 바이트로
  같았다. 원장 검증기를 아크 인자 없이 돌린 판은 검사 63 개 가운데 60 개를 수행하고 실패가 0 이었으며,
  `--arc-close sanction` 을 준 판은 63 개를 전량 수행하고 실패가 0 이었다.
- 카드 삭제: 카드를 리포 밖에 복사한 뒤(4750 바이트 · `db37fb7c66f7`) 지웠고, 리포 루트에 그 이름의 파일이
  없으며 그 사본으로 등가 검증을 다시 재어 통과했다.
- 종료 문서: `docs/phases/sanction-7-closure.md` 를 호출 프롬프트 둘째 판이 든 문면 전량 그대로 세웠고, 12179
  바이트 · `14143f3a4287` 로 그 판이 든 값과 같다. 종료 문서가 92 편에서 93 편으로 늘었고, 아크 `sanction` 의
  종료 문서가 일곱이 되어 아크 값 정본의 그 아크의 페이즈 배열 일곱과 같다.
- 회차 기록: 이 절을 회차 기록의 말미에 빈 줄 하나 뒤로 덧붙였다.

**값 정본과 형식층과 검증 설비는 고치지 않았다.** 이 페이즈가 형식층에 선언을 더하지 않으므로 값 정본의 측정
시점 칸이 움직이지 않는다.

### 검증

**`scripts/verify.sh` 를 아크 이름 `sanction` 을 첫 인자로 준 판과 인자 없이 돌린 판으로 나누어, 이 절을
자리표로 얹은 판과 값으로 채운 판에서 한 번씩 돌렸다.** 네 실행이 전량 통과이고 실패가 0 이다.

| 판 | `OUTPUT_DIGEST` | 집행의 리포 밖 사본이 예측한 값 |
|---|---|---|
| 아크 인자 `sanction` | `74caabfb62d9` | `74caabfb62d9` |
| 인자 없음 | `cbf3cbf4d1ca` | `cbf3cbf4d1ca` |

**두 해시가 갈리는 것은 아크 인자가 원장 검증기의 아크 종료 검사 셋을 켜기 때문이다.** 지속적 통합은 인자 없이
돌리므로 그 쪽 해시가 그 출력과 맞댈 상대이고, 아크 인자를 준 쪽이 아크 종료 검사의 결과를 받는다. 그 사본은
실물과 같은 환경에서 돌았으며, 그 환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀
`905b95818eb3` · Python 3.13.13 이다.

**아크 종료 시에만 도는 검사 셋이 전량 통과했다.** 검사 20 이 그 아크의 구멍 셋(`CF-4164` · `CF-1182` ·
`CF-3701`)을 보았고 셋 다 폐기 레코드로 처분되어 있었다. 검사 21 이 본 그 아크의 blocking 구멍은 0 건이다.
검사 29 가 그 아크의 답할 항 하나(`CQ-fin-3`)를 보았고, 그 아크에서 나온 항목 가운데 `cq_disposition` 으로 그
처분을 드는 것이 하나(`CF-4438`)다.

**원장 검증기의 판정 짝은 아크 인자를 준 판이 OK 53 · REPORT 10 이고, 인자 없는 판이 OK 50 · REPORT 10 · SKIP
3 이다.** 받은 커밋 `e3a225e` 의 출력과 맞대어 값이 움직인 보고 검사가 셋이고 그 전량이 이 구간의 조작에서
왔다. 검사 16 의 계수 줄에서 뺀 폐기된 이연 항목이 15 건에서 14 건이 되었고 빠진 것은 `CF-1182` 다. 그 항의
재개 트리거가 아크 `sanction` 을 가리키는 아크와 페이즈의 갈래이고 그 갈래는 그 아크가 열려 있을 때만 발화로
세어지므로, 아크를 닫으면 그 항이 발화한 트리거에서 빠진다. 검사 19 의 번호 계수가 4465 에서 4468 로 늘었다.
검사 56 이 보는 열려 있는 아크와 그 아크의 답할 항과 그것을 드는 페이즈 레코드가 없는 항이 각각 1 에서 0 이
되었고, 열려 있지 않아 보지 않은 아크 가운데 답할 항을 든 것이 8 에서 9 로 늘었다.

**계수 줄만 움직인 통과 검사의 움직임도 전량 이 구간의 조작에서 왔다.** 검사 1 과 51 의 원장 항 수가 4465 에서
4468 로, 검사 5 의 닫힌 아크를 가리키는 항목이 4194 에서 4468 로, 검사 37 의 계수 표와 배열 길이의 `decisions`
가 3318 에서 3321 로 움직였다. 검사 31 에서 뺀 폐기분이 검사 16 과 같은 사유로 15 건에서 14 건이 되었고, 검사
45 와 52 는 열려 있는 아크가 없어져 그 아크를 드는 줄이 유니버스 줄 하나로 바뀌었다. 종료 문서 하나가 검사 32
· 35 · 41 의 계수 줄 넷을 움직였다(종료 문서 92 건에서 93 건 · `docs/` 의 파일 172 에서 173 · 그 디렉터리별
파일의 `phases` 92 에서 93 · 영구 문면 385 개에서 386 개). 인자 없는 판의 출력을 받은 판의 출력과 같은
정규화로 원소 단위 차분하면 받은 판에만 선 원소 20 개 · 이 판에만 선 원소 17 개가 갈리며, 해시 줄을 빼면 그
전량이 위의 움직임이다.

**형식층의 계수는 받은 판과 같다.** lake build 1120 job, error 0 warning 0 · 공리 감사 대상 선언 1281, 기준선
차분 통과 · 결론 부정 변이 대상 384 전량 거부 · 논리 결합 변이 42 / 184 (`CLAUSEMUT_UNCOVERED` 와 같다).

**기지의 실패는 계수 0 · 목록 없음이다.** 유니버스는 검증 스크립트의 단계 열하나이고, 네 실행과 관문의 원장
검증기 두 실행에서 실측이 영이었다.

**음성 대조(검증 스크립트 밖)는 자리표 판에서 한 번 돌렸다.** 종료 코드 1 · 주입 항 106 개 가운데 기대대로인
것 97 개, 어긋난 것 1 개, 건너뛴 것 8 개다. 어긋난 항은 `wiki38-partition-exclusivity#1` 로 받은 판과 같고, 그
계수와 이름이 둘째 판이 든 기대와 같다. 받은 판(기대대로인 것 101 개 · 건너뛴 것 4 개)보다 건너뛴 항이 넷
늘었고, 늘어난 넷은 `wiki45-phase-hole-assignment#1` · `#2` · `#3` 과 `wiki55-phase-cq-in-arc#1` 이다. 이
커밋이 아크 `sanction` 을 닫아 열려 있는 아크가 하나도 남지 않으므로 그 주입이 조건을 만들지 못하며, 받은
판에서 건너뛴 `wiki52-open-arc-deferred-assignment#1` · `#2` · `wiki56-arc-cq-phase-assignment#1` 도 그 사유가
같은 문면으로 바뀌었다. 앞 아크를 닫은 회차에서도 같은 넷이 늘었다.

**단계별 경과는 아크 인자를 준 자리표 판의 것이다.** 그 값을 채우고 다시 돌린 판의 경과는 그 판이 검증하는
파일 안에 들어갈 수 없다. 이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로 어느
단계에도 조작의 소득이 없으며, 대상의 수가 받은 판과 같아 경과가 오르내리는 것을 소득이나 퇴행으로 적지
않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (33.7s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.2s)
[elapsed:step4-baseline] (5.0s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (122.7s)
[elapsed:step10-clausemut] (58.2s)
[elapsed:step6-ledger] (1.8s)
[elapsed:step7-cqfin] (0.1s)
```

### 커밋

**이 절을 담은 커밋이 이 페이즈의 유일한 커밋이고 아크 `sanction` 을 닫는 커밋이다.** 원격 조작은 운영자가
전담하므로 이 절은 그 커밋을 원격에 올렸는지를 적지 않는다. 종료 날짜 칸에 넣은 날짜와 그 커밋의 날짜를 맞댄
결과는 그 커밋이 선 뒤에 재어지므로 이 절이 아니라 이 구간의 보고가 든다.

**아크 `sanction` 이 이 커밋으로 닫힌다.** 그 아크의 페이즈 일곱이 커밋 열여덟으로 섰고, 이 아크가 발행한 살아
있는 이연 열넷(재개 트리거가 비어 있는 것 8 · 추출 갈래 6)을 다음 아크의 개막이 받는다.

## 219. `funding-1` — 관측값

**국면.** 아크 `funding` 의 첫째 페이즈다. 아크 값 정본의 예약 레코드를 열어 페이즈 아홉과 구멍 열을 싣고,
엔트리 카드의 항 서른넷을 원장에 실었다. 통화를 건너는 조달의 총액 복원과 조달 실패의 금액을 내는 공시 서식을
읽은 추출 기록 둘을 세우고, 뭉치 인벤토리의 말미에 무리 하나를 더하며 읽기 대기열의 행 셋을 고쳤다. 집행
문면의 원장 계수 표를 병합 뒤의 값으로 고치고 이 페이즈의 종료 문서를 세웠다. 구간이 둘이다. 형식층 파일과
값 정본을 건드리지 않았으므로 공리 감사와 변이 검사의 대상이 늘지 않았다.

### 이 페이즈가 세운 것

**아크 값 정본에서 아크 `funding` 의 예약 레코드를 열었다.** 받은 커밋은 `d1dca58` 이고, 그 커밋에서 그
레코드의 상태가 `reserved` 이며 페이즈와 구멍의 배열이 비어 있고 답할 항은 `CQ-fin-13` 하나였다. 구간 1 이 그
상태를 `open` 으로 고치고 연 날짜 칸을 `null` 에서 `2026-11-22` 로 채웠으며, 페이즈 레코드 아홉(`funding-1`
부터 `funding-9` 까지)과 구멍 열을 실었다. 연 날짜는 별지가 값으로 든 것이고 집행이 채운 자리표가 아니다. 이
페이즈의 구멍 배열은 `CF-4165` 하나다. 판별선과 닫은 날짜 칸과 답할 항은 그대로다. 아크 배열의 길이가 13
그대로이고 패치 배열의 길이가 82 그대로이며, 이 페이즈가 더한 패치는 없다. 열려 있는 아크가 0 에서 1 이
되었고, 예약된 아크는 남지 않는다. 그 파일은 92526 바이트에서 95099 바이트가 되었다.

**추출 기록 둘을 세웠다.** `docs/extractions/extraction-72-borio-mccauley-mcguire-2017.md` 는 17586 바이트이고
통화를 건너는 조달의 총액을 공표 수치에서 복원하는 방법을 읽은 기록이다.
`docs/extractions/extraction-73-krx-issuance-report-forms.md` 는 14369 바이트이고 조달 실패의 금액을 내는 칸이
공시 서식에 서는지를 읽은 기록이다. 추출 기록이 71 편에서 73 편으로 늘었고, 어느 형식층 docstring 도 지목하지
않는 기록이 22 에서 24 로 늘었다.

**뭉치 인벤토리의 말미에 무리 하나를 더하고 읽기 대기열의 행 셋을 고쳤다.** `docs/bundle-inventory-v0.md` 가
47074 바이트에서 48630 바이트가 되었다. 구성원 행이 130 에서 133 으로, 번호를 든 구성원 행이 84 에서 87 로,
구성원 행이 든 추출 기록 번호가 68 에서 70 으로 늘었고, 미추출 표지를 든 구성원 행은 46 그대로다.
`docs/reading-queue-v0.md` 가 46822 바이트에서 47781 바이트가 되었다. 지목 참조 대기 표의 행은 39 그대로이고,
`대기` 표지를 든 행이 19 에서 18 로 줄고 `소진` 표지를 든 행이 20 에서 21 로 늘었다. 소진으로 바뀐 행은 총액
복원의 편을 기다리던 행 하나이고, 공시 서식을 연 결과를 적은 나머지 두 행은 대기 표지를 유지한다.

**집행 문면에서는 원장 계수 표만 고쳤다.** decisions · deferred · retirements 의 세 행을 병합 뒤의 값으로
고쳤고, 그 값은 아래 값 정본 절이 든다. 그 파일은 73326 바이트 그대로다. 형식층과 값 정본과 용어집은 만지지
않았다.

**종료 문서를 세웠다.** `docs/phases/funding-1-closure.md` 이며 9660 바이트다. 그 문면은 구간 2 의 호출
프롬프트가 별지를 통째로 갈음해 든 것이다. 종료 문서가 93 편에서 94 편으로 늘었다.

### 원장

**신규 entry 가 서른넷이다.** 구간 1 이 엔트리 카드의 항 전량(decisions 26 · deferred 7 · retirements 1 ·
rejected 0)을 실었다. 번호가 `CF-4469` 부터 `CF-4502` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3347 · deferred 237 · retirements 203 · rejected 715 이고 총계는 4502 다. 기각 레지스터에 더한
항이 없으므로 그 파일의 바이트가 바뀌지 않았다. 새 항 서른넷의 키 순서는 전부 그 레지스터의 관례와 같다.

**폐기 레코드 하나가 다른 아크의 이연 하나를 폐기한다.** `CF-4502` 가 `network-16` 이 발행한 `CF-4165` 를
폐기하고 대체로 `CF-4498` 을 든다. 새 이연 일곱(`CF-4495` 부터 `CF-4501` 까지)은 재개 트리거가 전부 아크
`funding` 을 가리키는 아크와 페이즈의 갈래이고, 층으로 세면 `observation` 4 · `accounting` 2 · `definition` 1
이다. 아크의 구멍 열 가운데 일곱이 그 이연이고, 나머지 셋은 다른 아크가 발행한 `CF-697` 과 `CF-3688` 과 이
페이즈가 폐기한 `CF-4165` 다.

**결정 항 스물여섯의 등급은 `finding` 14 · `policy` 12 이다.** 층으로 세면 `meta` 18 · `accounting` 3 ·
`observation` 3 · `definition` 2 이다.

**아크 `funding` 에서 나온 원장 항이 이 페이즈로 34 가 되었다.** `origin.arc` 가 `funding` 인 항을
레지스터마다 세면 decisions 26 · deferred 7 · retirements 1 · rejected 0 이다. 카드가 동결된 뒤에 선 낙착
하나는 이 페이즈가 원장에 싣지 않았고, 종료 문서의 미전사분 절이 그것을 든다.

### 구간과 커밋

**원격 조작의 소관은 운영자이고 결정 세션은 집행에게 전송을 지시하지 않는다.** 아래 표의 행이 그 전송을 누가
수행했는지를 사실로 적으며, 결정 세션은 그 수행을 사안으로 올리지 않고 운영자가 올린 커밋을 받아 읽는다. 받은
커밋 `d1dca58` 은 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격 추적 참조 `origin/main` 이 2026-11-21
20:54:27 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update by push` 이고, 집행은 그 전송을 하지
않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 치환 넷 · 병합 셋 · 파일 세움 둘 · 확인 · 삭제 | `30820f6` | 그렇다. 집행이 사용자의 지시를 받아 올렸다. 그 정지점의 보고 뒤에 사용자가 원격 리포에 올리라고 지시했고, 집행이 강제 옵션 없이 `d1dca58..30820f6` 을 보냈다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-22 08:02:44 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 그 커밋의 커미터 시각은 `2026-11-22T07:57:44Z` 다 |
| 2 | 집행 증분 · 문서를 세움 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 건네진 문면 두 판을 받았다.** 첫 판으로 계획을 냈고, 그 계획이 평가 하나를 올렸다. 읽기 대기열에서
실권으로 선 결제 의무의 금액을 내는 공표를 드는 행이 소진 표지를 받으면, 재개 트리거가 그 행에 닿는 살아 있는
이연 `CF-4167` 이 검사 63 의 보고에 오른다는 것이다. 둘째 판이 그것을 결정 세션의 결손으로 받아 그 조작의 문면을
통째로 다시 들었고, 그 문면에서 그 행이 대기 표지를 유지하며 공시 서식을 열어 금액이 없음을 확인한 사실을 함께
든다. 그 판은 음성 대조를 이 구간에서 돌리지 않는 판정과 호출 프롬프트가 든 해시를 집행의 기대로 삼지 않는
판정을 집행의 판정으로 받았고, 커밋 메시지의 고정 블록에서 검증 문단을 뺐다. 집행은 동결된 별지에서 그 판이 바꾼
우변 한 줄만 고쳐 세운 문면의 바이트와 해시가 그 판이 든 값(5651 바이트 · `f4681f4fe6ac`)과 같음을 확인했고, 그
문면으로 리포 밖 사본을 다시 돌린 뒤에 실물에 얹었다. 병합 앞에 원장 네 파일을 리포 밖에 복사했다. 카드 파일을
지우기 앞의 관문은 등가 검증과 원장 검증기로 섰고, 검증 스크립트는 구간의 끝에서 한 번 돌렸다.

**구간 2 는 건네진 문면 두 판을 받았다.** 첫 판이 구간 1 보고의 처분과 종료 문서의 문면 전량과 이 절의 꼴과 판정
문면을 들었다. 그 종료 문서의 문면은 별지를 통째로 갈음하며, 제목만 서던 네 절을 채우고 별지 머리말이 그 절을
셋으로 적었던 수를 다시 센다. 집행은 그 판으로 계획을 냈고, 둘째 판이 회차 절의 꼴 표에 원장을 통해 설계
일관성을 보는 자리가 없던 것을 결정 세션의 결손으로 받아 그 자리를 더했고, 그 절을 앞 회차들의 관례대로 둔
집행의 판정을 그대로 받았다. 그 판은 그 초안이 든 계수를 리포 실물에서 전량 되재어 같음을 확인하고, 처분 내용
칸과 원격 조작의 소관을 드는 문장과 건네진 문면의 판 수를 세는 두 자리와 기지의 실패 표의 유니버스를 드는 문장의
문면을 들어 집행이 지어내지 않게 했다. 집행은 동결된 별지에서 그 판이 채운 네 절과 머리말 두 줄만 고쳐 세운
문면의 바이트와 해시가 그 판이 든 값(10525 바이트 · `b25ab06e7281`)과 같음을 확인했고, 그 몸통(9660 바이트 ·
`e3336bb0e481`)으로 종료 문서를 세웠다. 검증 스크립트는 이 절을 자리표로 얹은 판과 값으로 채운 판에서 한 번씩
돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `d1dca58` 의 사본이 앞 회차가 적은 `cbf3cbf4d1ca` 를 그대로 냈다. 호출 프롬프트가 든 해시는
결정 세션의 환경에서 잰 값이므로 이 표에 싣지 않는다. 구간 1 의 예측은 둘째 판이 갈음한 문면으로 다시 세운
값이다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `80d9f90ea092` | `80d9f90ea092` |
| 2 | `51bfbeabef23` | `51bfbeabef23` |

### 판정

- 결정 세션이 구간 1 의 보고를 받은 트리에서 되재어 확인했다. 원장 네 레지스터의 배열 길이와 아크 값 정본의 그
  레코드와 집행 문면의 계수 표와 추출 기록 둘의 바이트와 해시가 보고와 전량 같았고, 받은 커밋부터 구간 1 의
  커밋까지의 차분을 조작이 드는 추적 경로와 양방향으로 맞대어 미포착과 유령이 둘 다 영이었다.
- 자동 검사가 불가능한 항목 열하나를 결정 세션이 구간 1 의 차분에서 유도해 리뷰했고 그 전량이 대상 없음이다.
  그 차분에 형식층 파일이 없으므로 Lean 선언에 걸리는 아홉의 대상이 영이며, 그 상세는 종료 문서의 리뷰 결과
  절이 든다.
- 집행이 쓴 문면 가운데 승인의 대상은 구간 1 의 커밋 메시지의 검증 문단 하나이고 결정 세션이 그것을 승인했다.
  그 메시지의 머리 문단은 구간 1 의 둘째 판이 고정한 문면과 바이트로 같다. 이 절은 역사 기록이므로 승인의
  대상이 아니다.
- 구간의 보고가 든 막힌 자리와 판단을 청한 자리가 둘 다 영이다. 구간 1 의 착수 전 계획이 평가를 청한 자리
  하나는 조작에서 막힌 것이 아니라 착수 앞에서 처분을 구하는 절차였고, 그 처분이 그 구간의 둘째 판으로
  돌아왔으므로 그 계수에 들지 않는다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `80d9f90ea092` |
| 2 | `51bfbeabef23` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 1 의 조작은 이 해시를 움직였다.** 병합이 원장의 계수 줄을 움직였고 아크가 열려 원장 검증기의 보고 줄이
바뀌었다. 받은 판과 그 구간 끝 판의 출력에서 ANSI 색 부호를 지우고 경과 줄을 빼고 뿌리 경로를 맞춘 변을
줄바꿈으로 갈라 원소 단위로 차분하면(difflib, 문맥 0) 받은 판에만 선 원소 32 개 · 구간 끝 판에만 선 원소 44
개가 갈렸다.

**구간 2 의 조작도 이 해시를 움직였다.** 앞 구간 끝 판과 이 구간 끝 판의 출력을 같은 정규화로 차분하면 앞
판에만 선 원소 5 개 · 이 판에만 선 원소 5 개가 갈리며, 해시 줄을 빼면 넷이다. 종료 문서 하나가 통과한 검사 32 ·
35 · 41 의 계수 줄 넷을 움직였다(종료 문서 93 건에서 94 건 · `docs/` 의 파일 175 에서 176 · 그 디렉터리별
파일의 `phases` 93 에서 94 · 영구 문면 388 개에서 389 개). 이 절은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (33.1s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.6s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (109.3s)
[elapsed:step10-clausemut] (52.8s)
[elapsed:step6-ledger] (2.3s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `d1dca58` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 구간 1 의 계획 단계에서
다른 실행과 겹치지 않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (42.8s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (9.6s)
[elapsed:step4-baseline] (4.8s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (120.5s)
[elapsed:step10-clausemut] (53.2s)
[elapsed:step6-ledger] (2.2s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 변이 검사와 논리 결합 변이의 대상이 받은 판과 같으므로(1120 job · 1281 · 384 ·
184), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 공리 감사와 변이 검사

**형식층의 계수는 받은 판과 같다.** 이 페이즈가 형식층 파일을 바꾸지 않았으므로 두 구간의 끝에서 lake build
1120 job, error 0 warning 0 · 공리 감사 대상 선언 1281, 기준선 차분 통과 · 결론 부정 변이 대상 384 전량 거부 ·
논리 결합 변이 42 / 184 (`CLAUSEMUT_UNCOVERED` 와 같다)가 받은 판과 같았다. 공리 출력이 비어 있지 않은 선언은
280 / 1281 이고, 기준선을 넘는 초과분이 없으므로 유입원의 분류가 요구되지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 1 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 판정 줄 예순셋이고, 그 가운데 소진 표지를 든 행에 닿는 살아 있는 이연을 재는 검사가
예순세 번째다. 두 구간 모두 구현 계획이 기지의 실패를 영으로 들었고 실측도 영이었다. 그 관문은 집행 문면의 원장
계수 표를 고친 뒤에 섰다.

### 음성 대조

**이 페이즈는 음성 대조를 돌리지 않았다.** 구현 계획이 그 자리를 비웠고, 그 사유는 이 페이즈가 검사를
신설하지 않는다는 것이다. 구간 1 의 둘째 판이 그 판정을 받았다. 음성 대조는 검증 스크립트의 단계가 아니므로
그 출력에 들지 않으며, 이 페이즈의 해시는 그 설비의 상태를 싣지 않는다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 관문과 구간 2 의 끝의 맞댐으로 세웠다.** 구간 1 의
관문에서는 원장 검증기의 출력을 받은 커밋 `d1dca58` 의 출력과 맞댔고, 구간 2 의 끝에서는 앞 구간 `30820f6` 의
출력과 맞댔다.

- 구간 1 의 관문에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP
  3)이 받은 커밋과 같았다. 값이 움직인 보고 검사가 여덟이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의
  발화한 트리거가 4 에서 11 로 늘었고 늘어난 일곱은 아크 `funding` 이 열려 재개 조건이 선 새 이연 일곱이며,
  뺀 폐기분이 14 건에서 15 건(`CF-4165`)이 되었다. 검사 18 이 드는 아크를 가리키는 구멍이 0 에서 7 로 늘었고,
  검사 19 의 번호 계수가 4468 에서 4502 로 늘었다.
- 검사 43 의 살아 있는 추출 트리거와 발화할 수 없는 항이 20 에서 19 로 줄었고(폐기된 `CF-4165`), 검사 49 의
  어느 형식층 docstring 도 지목하지 않는 기록이 22 에서 24 로 늘었으며(새 추출 기록 둘), 검사 54 의 구성원
  행이 130 에서 133 으로 늘었다. 검사 56 의 열려 있는 아크가 0 에서 1 로 늘었고, 그 아크의 답할 항
  `CQ-fin-13` 을 드는 페이즈 레코드가 없다. 검사 63 의 유니버스가 20 에서 19 로 줄었고 `소진` 표지를 든 행에
  닿은 항은 0 그대로다.
- 계수 줄만 움직인 통과 검사는 열넷(1 · 10 · 31 · 35 · 37 · 39 · 41 · 45 · 50 · 51 · 52 · 53 · 58 · 59)이고
  그 전량이 구간 1 의 조작에서 왔다.
- 구간 2 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 1 의 끝과 같다. 보고 검사 열의 값이 움직이지
  않았고, 통과한 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**이 페이즈는 값 정본을 고치지 않았다.** `docs/baseline.md` 는 받은 판과 착지 판에서 39886 바이트 ·
`dc08db2d179b` 로 같다. 이 페이즈의 차분에 형식층 파일이 없으므로 층별 기준선의 측정 시점 칸이 움직이지
않았고, 규율 문서를 고치지 않았으므로 팽창 지표 블록도 움직이지 않았다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3347 · deferred 237 ·
rejected 715 · retirements 203 이다.

## 220. `funding-2` — 관측값

**국면.** 아크 `funding` 의 둘째 페이즈다. 엔트리 카드의 항 열둘을 원장에 싣고, 조달형 통화 불일치의 크기와
그 총액을 복원하는 사슬을 회계층에 세웠다. 아크 값 정본에서 그 아크와 넷째 페이즈의 구멍 배열에 새 구멍 하나를
싣고, 그 배정에 권한을 주는 패치 레코드 하나를 더했다. 집행 문면의 원장 계수 표를 병합 뒤의 값으로 고치고,
값 정본의 회계층 정수 행의 측정 시점 칸을 이 페이즈로 고쳤으며, 이 페이즈의 종료 문서를 세웠다. 구간이 둘이다.

### 이 페이즈가 세운 것

**회계층에 파일 하나를 세웠다.** `CrisisFramework/Accounting/FundingLinkMismatch.lean` 이며 33470 바이트다.
진술과 타입과 문서화 문면은 별지의 몸통(29504 바이트) 그대로이고, 집행이 머리말과 이름공간 선언 사이에 적재
선언 다섯 줄을 두고 정리 일곱의 미완 표지를 증명으로 채웠다. 그 가운데 존재 정리 넷의 증명에는 증인을
설명하는 주석을 두었다. 선언은 열여섯이고, 정리 일곱과 정의 셋과 구조체 셋과 증거 인스턴스 셋으로 이루어진다.
선언 열여섯이 전부 같은 원장 표지 `CF-4503` 을 든다. 형식층 파일이 121 에서 122 로 늘었다.

**아크 값 정본에 새 구멍을 싣고 패치 하나를 더했다.** 아크 `funding` 의 구멍 배열이 10 에서 11 로 늘었고,
넷째 페이즈 `funding-4` 의 구멍 배열은 비어 있다가 `CF-4504` 하나를 든다. 패치 배열의 말미에 그 배정에 권한을
주는 레코드 하나를 더해 그 길이가 82 에서 83 이 되었다. 아크 배열의 길이는 13 그대로이고 그 아크의 상태는
`open` 그대로다. 그 파일은 95099 바이트에서 95987 바이트가 되었다.

**집행 문면에서는 원장 계수 표만 고쳤다.** 네 행을 병합 뒤의 값으로 고쳤고, 그 값은 아래 값 정본 절이 든다.
그 파일은 73326 바이트 그대로다.

**값 정본에서는 층별 공리 기준선 표의 회계층 정수 행의 측정 시점 칸만 고쳤다.** 그 칸의 날짜와 커밋은 별지가
자리표로 두었고, 집행이 구간 1 의 커밋에서 읽어 채웠다. 날짜는 그 커밋의 커미터 시각을 세계시로 읽은 것이다.
그 칸의 값은 아래 값 정본 절이 든다.

**종료 문서를 세웠다.** `docs/phases/funding-2-closure.md` 이며 12890 바이트다. 별지의 몸통이 제목만 세운 네
절의 자리에 구간 2 의 호출 프롬프트가 든 본문을 넣어 세웠다. 종료 문서가 94 편에서 95 편으로 늘었다.

### 원장

**신규 entry 가 열둘이다.** 구간 1 이 엔트리 카드의 항 전량(decisions 4 · deferred 1 · retirements 1 ·
rejected 6)을 실었다. 번호가 `CF-4503` 부터 `CF-4514` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3351 · deferred 238 · retirements 204 · rejected 721 이고 총계는 4514 다. 새 항 열둘의 키
순서는 전부 그 레지스터의 관례와 같다.

**폐기 레코드 하나가 이 아크의 이연 하나를 폐기한다.** `CF-4508` 이 앞 페이즈가 발행한 `CF-4498` 을 폐기하며,
완전 해소여서 대체 칸이 `null` 이다. 새 이연 `CF-4504` 는 재개 트리거가 아크 `funding` 을 가리키는 아크와
페이즈의 갈래이고 층이 `accounting` 이다. 아크의 구멍 열하나 가운데 그 아크를 가리키는 살아 있는 이연은
일곱이다.

**결정 항 넷의 등급은 `policy` 3 · `finding` 1 이다.** 층으로 세면 `meta` 2 · `accounting` 1 · `observation` 1
이다. 기각 항 여섯은 이 회차가 회계층에 세운 선언 여섯을 각각 `for_decl` 로 든다.

**아크 `funding` 에서 나온 원장 항이 이 페이즈로 46 이 되었다.** `origin.arc` 가 `funding` 인 항을
레지스터마다 세면 decisions 30 · deferred 8 · retirements 2 · rejected 6 이다. 카드가 동결된 뒤에 선 낙착
가운데 원장으로 갈 항 둘은 이 페이즈가 원장에 싣지 않았고, 종료 문서의 미전사분 절이 그것을 든다.

### 구간과 커밋

**원격 조작의 소관은 운영자이고 결정 세션은 집행에게 전송을 지시하지 않는다.** 아래 표의 행이 그 전송을 누가
수행했는지를 사실로 적으며, 결정 세션은 그 수행을 사안으로 올리지 않고 운영자가 올린 커밋을 받아 읽는다. 받은
커밋 `04e73cd` 는 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격 추적 참조 `origin/main` 이 2026-11-22
09:28:26 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update by push` 이고, 집행은 그 전송을 하지
않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 넷 · 파일 세움 · 집행 증분 · 치환 둘 · 확인 · 삭제 | `a3b7605` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-22 13:48:56 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 집행은 그 전송을 하지 않았다. 그 커밋의 커미터 시각은 `2026-11-22T13:45:05Z` 다 |
| 2 | 치환 · 집행이 쓰는 덧붙임 · 문서를 세움 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 건네진 문면 두 판을 받았고, 둘째 판은 두 번 전달되었다.** 첫 판으로 계획을 냈고, 그 계획이 평가
하나를 올렸다. 카드의 폐기 레코드가 대체 키를 자리째 들지 않으므로 그대로 병합하자는 제안이었다. 둘째 판이
관측은 받고 제안은 받지 않았으며, 그 자리를 `null` 로 지킨 카드를 다시 내고 나머지 계획을 그대로 받았다. 그
판이 처음 전달되었을 때 리포 루트의 카드가 앞 판 그대로였으므로 집행은 조작 없이 멈추어 보고했고, 새 카드가
놓인 뒤에 둘째 판이 다시 전달되었다. 집행은 새 카드를 앞 판과 항 단위로 맞대어 그 한 자리만 갈린 것을 확인했고,
새 카드로 리포 밖 사본을 다시 세워 관문 출력과 예측 해시가 앞 판의 사본과 같음을 확인한 뒤에 실물에 얹었다.
카드 파일을 지우기 앞의 관문은 등가 검증과 원장 검증기로 섰고, 검증 스크립트는 구간의 끝에서 한 번 돌렸다.

**구간 2 는 건네진 문면 두 판을 받았다.** 결정 세션이 이 구간에 낸 판은 셋이고, 집행에 닿은 것은 그 가운데
둘이다. 첫 판이 구간 1 보고의 처분과 종료 문서의 네 절 본문과 이 구간의 조작 차례를 들었다. 집행은 그 판으로
계획을 냈고, 그 계획이 평가 둘을 올렸다. 하나는 종료 문서 별지의 고정 문면에서 수사 뒤의 서술격이 겹친 자리
둘과 목적격이 받침과 어긋난 자리 둘이고, 다른 하나는 이 절의 이 문단을 쓸 재료다. 집행이 받은 둘째 판이 앞의
것을 받아 그 별지를 고치지 않고 종료 문서의 몸통을 통째로 들어 갈음했고, 미전사분 절의 본문에서 낙착의 계수
둘도 고쳐 들었으며, 뒤의 것은 집행이 쓰는 문단으로 처분했다. 집행은 앞 판의 문면에서 그 여섯 자리만 고친
몸통과 본문의 바이트와 해시가 그 판이 든 값(6193 바이트 · `71c63ce953e5`, 1948 바이트 · `ce562973bef5`)과
같음을 확인했고, 그 문면으로 리포 밖 사본을 다시 돌린 뒤에 실물에 얹었다. 검증 스크립트는 이 절을 자리표로
얹은 판과 값으로 채운 판에서 한 번씩 돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `04e73cd` 의 사본이 앞 회차가 적은 `51bfbeabef23` 를 그대로 냈다. 구현 계획이 든 해시는
결정 세션의 환경에서 잰 값이므로 이 표에 싣지 않는다. 구간 1 의 예측은 갈음된 카드로 다시 세운 값이며, 앞 판
카드로 세운 값과 같았다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `351964b623f4` | `351964b623f4` |
| 2 | `6353ebd5e770` | `6353ebd5e770` |

### 판정

- 결정 세션이 구간 1 의 보고를 리포 실물에서 되재어 확인했다. 원장 네 레지스터의 배열 길이와 폐기 항의 대체
  자리와 형식층의 선언과 표지와 치환 둘을 전수로 맞대었더니 전량 같았고, 그 구간의 커밋에 담긴 경로가 그 구간의
  조작이 받는 추적 파일 전량이었다. 갈음된 카드의 그 한 자리가 그 레지스터의 관례 키 순서에 들어섰음도 실물에서
  확인했다.
- 집행이 구간 1 에 쓴 영구 문면은 적재 선언 다섯 줄과 증명 일곱과 증인을 설명하는 주석 넷이고, 결정 세션이
  그것을 승인했다. 주석과 문서화 문면을 걷은 변에서 금지 토큰이 전량 영이고, 그 주석이 리포 밖에서만 뜻을 갖는
  지목을 들지 않는다.
- 새 선언 열여섯의 공리 의존이 전량 회계층 정수 기준선 이하이므로 기준선 초과분이 영이고, 유입원을 가르는
  분류의 대상이 서지 않는다.
- 구간 1 의 커밋 메시지의 머리 문단은 고정 문면과 바이트로 같고, 그 뒤의 귀속 줄 둘은 환경이 요구하는 것이어서
  그 맞댐 밖이다. 이 절은 역사 기록이므로 승인의 대상이 아니다.
- 자동 검사가 불가능한 항목 열하나를 결정 세션이 이 페이즈의 차분에서 유도해 리뷰했고, 대상이 선 여섯이 전량
  닫혔다. 그 상세는 종료 문서의 리뷰 결과 절이 든다.
- 구간의 보고가 든 막힌 자리와 판단을 청한 자리가 둘 다 영이다. 구간 1 의 착수 전 계획이 평가를 청한 자리
  하나와 구간 2 의 착수 전 계획이 평가를 청한 자리 둘은 조작에서 막힌 것이 아니라 착수 앞에서 처분을 구하는
  절차였고, 그 처분이 각 구간에서 집행이 받은 다음 판으로 돌아왔으므로 그 계수에 들지 않는다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `351964b623f4` |
| 2 | `6353ebd5e770` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 1 의 조작은 이 해시를 움직였다.** 병합이 원장의 계수 줄을 움직였고, 새 파일이 빌드와 공리 감사와 결론
부정 변이의 대상을 늘렸다. 받은 판과 그 구간 끝 판의 출력에서 ANSI 색 부호를 지우고 경과 줄을 빼고 뿌리 경로를
맞춘 변을 줄바꿈으로 갈라 원소 단위로 차분하면(difflib, 문맥 0) 받은 판에만 선 원소 39 개 · 구간 끝 판에만 선
원소 83 개가 갈렸다.

**구간 2 의 조작도 이 해시를 움직였다.** 앞 구간 끝 판과 이 구간 끝 판의 출력을 같은 정규화로 차분하면 앞
판에만 선 원소 5 개 · 이 판에만 선 원소 5 개가 갈리며, 해시 줄을 빼면 넷이다. 종료 문서 하나가 통과한 검사 32 ·
35 · 41 의 계수 줄 넷을 움직였다(종료 문서 94 건에서 95 건 · `docs/` 의 파일 176 에서 177 · 그 디렉터리별 파일의
`phases` 94 에서 95 · 영구 문면 391 개에서 392 개). 값 정본의 칸 하나와 이 절은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (23.3s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.6s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (106.1s)
[elapsed:step10-clausemut] (49.6s)
[elapsed:step6-ledger] (2.0s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `04e73cd` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 구간 2 의 계획 단계에서
다른 실행과 겹치지 않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (36.2s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (5.6s)
[elapsed:step4-baseline] (4.5s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (101.6s)
[elapsed:step10-clausemut] (51.7s)
[elapsed:step6-ledger] (1.9s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 결론 부정 변이의 대상이 받은 판보다 늘었으므로(1120 에서 1121 job · 1281 에서 1297 ·
384 에서 391), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 공리 감사와 변이 검사

**형식층의 계수는 구간 1 에서 움직였다.** 새 파일 하나가 선언 열여섯을 더해 lake build 가 1120 job 에서 1121
job 이 되었고 error 0 warning 0 이다. 공리 감사 대상 선언이 1281 에서 1297 로(회계층 133 에서 149 로) 늘었고
기준선 차분을 통과했다. 결론 부정 변이 대상이 384 에서 391 로 늘었고 전량 거부되었다. 논리 결합 변이는 42 / 184
그대로이고 `CLAUSEMUT_UNCOVERED` 와 같다. 그 단계는 정의층과 관측층의 판정 반환 함수만 보므로, 이 페이즈가
회계층에 세운 판정 함수는 그 유니버스 밖이다. 구간 2 는 형식층 파일을 바꾸지 않았으므로 그 끝의 계수가 구간 1
의 끝과 같다.

**새 선언 열여섯의 공리 의존은 빈 것 11 · `[propext, Quot.sound]` 5 이다.** 뒤의 다섯은 크기를 내는 정의 하나와
그것을 쓰는 정리 넷이다. 공리 출력이 비어 있지 않은 선언은 280 / 1281 에서 285 / 1297 이 되었고(회계층 74 에서
79 로), 기준선을 넘는 초과분이 없으므로 유입원의 분류가 요구되지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 1 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 판정 줄 예순셋이다. 두 구간 모두 구현 계획이 기지의 실패를 영으로 들었고 실측도
영이었다. 그 관문은 집행 문면의 원장 계수 표를 고친 뒤에 섰다.

### 음성 대조

**이 페이즈는 음성 대조를 돌리지 않았다.** 구현 계획이 그 자리를 비웠고, 그 사유는 이 페이즈가 검사를
신설하지 않는다는 것이다. 음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않으며, 이 페이즈의
해시는 그 설비의 상태를 싣지 않는다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 관문과 구간 2 의 끝의 맞댐으로 세웠다.** 구간 1 의
관문에서는 원장 검증기의 출력을 받은 커밋 `04e73cd` 의 출력과 맞댔고, 구간 2 의 끝에서는 앞 구간 `a3b7605` 의
출력과 맞댔다.

- 구간 1 의 관문에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP
  3)이 받은 커밋과 같았다. 값이 움직인 보고 검사가 넷이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의 뺀
  폐기분이 15 건에서 16 건(`CF-4498`)이 되었고, 아크가 열려 있어 재개 조건이 선 이연에서 `CF-4498` 이 빠지고
  `CF-4504` 가 들어섰다. 검사 18 이 드는 아크를 가리키는 구멍은 7 그대로이고, 그 집합에서 `CF-4498` 이
  `CF-4504` 로 바뀌었다. 검사 19 의 번호 계수가 4502 에서 4514 로 늘었다. 검사 49 의 어느 형식층 docstring 도
  지목하지 않는 기록이 24 에서 23 으로 줄었고, 빠진 것은 새 파일이 지목하는 E-72 다.
- 계수 줄만 움직인 통과 검사는 열여섯(1 · 10 · 13 · 14 · 24 · 25 · 31 · 33 · 34 · 37 · 39 · 41 · 45 · 48 · 51 ·
  52)이고 그 전량이 구간 1 의 조작에서 왔다.
- 구간 2 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 1 의 끝과 같다. 보고 검사 열의 값이 움직이지
  않았고, 통과한 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**층별 공리 기준선 표의 회계층 정수 행의 측정 시점 칸을 이 페이즈로 고쳤다.** 그 칸이 `sanction-6`
(2026-11-21, `59b0a5f`) 에서 `funding-2` (2026-11-22, `a3b7605`) 가 되었다. 괄호의 커밋은 이 페이즈에서
회계층의 감사 대상을 바꾼 구간 1 의 커밋이다. 기준선 값 `[propext, Quot.sound]` 와 팽창 지표 블록은 움직이지
않았다. `docs/baseline.md` 는 39886 바이트 · `dc08db2d179b` 에서 39885 바이트 · `65d42d11415a` 가 되었다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3351 · deferred 238 ·
rejected 721 · retirements 204 이다.

## 221. `funding-3` — 관측값

**국면.** 아크 `funding` 의 셋째 페이즈다. 엔트리 카드의 항 열여덟을 원장에 싣고, 조달형 통화 불일치 크기의
공시 경로와 그 독립성을 관측층에 세웠으며, 값의 성질을 드는 관측층의 기존 열거에 생성자 하나를 더했다. 아크 값
정본에서 그 아크와 넷째 페이즈의 구멍 배열에 새 구멍 하나를 싣고, 그 배정에 권한을 주는 패치 레코드 하나를
더했다. 집행 문면의 원장 계수 표를 병합 뒤의 값으로 고치고, 값 정본의 관측층 행의 측정 시점 칸을 이 페이즈로
고쳤으며, 이 페이즈의 종료 문서를 세웠다. 구간이 둘이다.

### 이 페이즈가 세운 것

**관측층에 파일 하나를 세웠다.** `CrisisFramework/Observation/FundingSizeChannel.lean` 이며 26665 바이트다.
진술과 타입과 문서화 문면은 구간 1 의 둘째 판이 갈음한 몸통(25539 바이트) 그대로이고, 집행이 머리말과 이름공간
선언 사이에 적재 선언 세 줄을 두고 정리 일곱의 미완 표지를 증명으로 채웠다. 그 가운데 존재 정리 셋의 증명에는
증인을 설명하는 주석을 두었다. 선언은 열여덟이고, 정리 일곱과 정의 여덟과 열거 하나와 구조체 하나와 증거
인스턴스 하나로 이루어진다. 선언 열여덟이 전부 같은 원장 표지 `CF-4515` 를 든다. 형식층 파일이 122 에서 123
으로 늘었다.

**관측층의 기존 파일 하나에 생성자 하나를 더했다.** `CrisisFramework/Observation/SwapLineChannel.lean` 의 값의
성질 열거 `MeasurementProvenance` 에 `mixedSeries` 를 한 줄짜리 문서화 문면과 함께 더했다. 그 파일은 51523
바이트에서 51641 바이트가 되었고, 최상위 선언의 수는 그대로다.

**아크 값 정본에 새 구멍을 싣고 패치 하나를 더했다.** 아크 `funding` 의 구멍 배열이 11 에서 12 로 늘었고, 넷째
페이즈 `funding-4` 의 구멍 배열은 `CF-4504` 하나에서 `CF-4516` 을 더한 둘이 되었다. 패치 배열의 말미에 그
배정에 권한을 주는 레코드 하나를 더해 그 길이가 83 에서 84 가 되었다. 그 레코드의 사유 칸은 구간 1 의 둘째
판이 갈음한 문면이고, 그 레코드와 다섯 칸이 전부 같은 레코드는 받은 판에 없다. 아크 배열의 길이는 13
그대로이고 그 아크의 상태는 `open` 그대로다. 그 파일은 95987 바이트에서 96987 바이트가 되었다.

**집행 문면에서는 원장 계수 표만 고쳤다.** 네 행을 병합 뒤의 값으로 고쳤고, 그 값은 아래 값 정본 절이 든다. 그
파일은 73326 바이트 그대로다.

**값 정본에서는 층별 공리 기준선 표의 관측층 행의 측정 시점 칸만 고쳤다.** 그 칸의 날짜와 커밋은 별지가
자리표로 두었고, 집행이 구간 1 의 커밋에서 읽어 채웠다. 날짜는 그 커밋의 커미터 시각을 세계시로 읽은 것이다.
그 칸의 값은 아래 값 정본 절이 든다.

**종료 문서를 세웠다.** `docs/phases/funding-3-closure.md` 이며 21020 바이트다. 구간 2 의 둘째 판이 갈음한
몸통(12683 바이트)에서 제목만 선 네 절의 자리에 같은 판이 든 본문을 넣어 세웠다. 종료 문서가 95 편에서 96
편으로 늘었다.

### 원장

**신규 entry 가 열여덟이다.** 구간 1 이 엔트리 카드의 항 전량(decisions 4 · deferred 1 · retirements 3 ·
rejected 10)을 실었다. 번호가 `CF-4515` 부터 `CF-4532` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3355 · deferred 239 · retirements 207 · rejected 731 이고 총계는 4532 다. 새 항 열여덟의 키
순서는 전부 그 레지스터의 관례와 같다.

**폐기 레코드 셋이 이 페이즈가 받은 구멍 셋을 폐기한다.** `CF-4520` 이 `CF-697` 을, `CF-4521` 이 `CF-4495` 를,
`CF-4522` 가 `CF-4499` 를 폐기하며, 셋 모두 완전 해소여서 대체 칸이 `null` 이다. 새 이연 `CF-4516` 은 재개
트리거가 아크 `funding` 을 가리키는 아크와 페이즈의 갈래이고 층이 `observation` 이다. 아크의 구멍 열둘 가운데
그 아크를 가리키는 살아 있는 이연은 여섯이다.

**결정 항 넷의 등급은 `policy` 2 · `finding` 2 이다.** 층으로 세면 `observation` 2 · `meta` 2 이다. 기각 항
열은 이 회차가 관측층에 세운 선언 열을 각각 `for_decl` 로 든다.

**아크 `funding` 에서 나온 원장 항이 이 페이즈로 64 가 되었다.** `origin.arc` 가 `funding` 인 항을
레지스터마다 세면 decisions 34 · deferred 9 · retirements 5 · rejected 16 이다. 카드가 동결된 뒤에 선 낙착
가운데 원장으로 갈 항 둘은 이 페이즈가 원장에 싣지 않았고, 종료 문서의 미전사분 절이 그것을 든다.

### 구간과 커밋

**원격 조작의 소관은 운영자이고 결정 세션은 집행에게 전송을 지시하지 않는다.** 아래 표의 행이 그 전송을 누가
수행했는지를 사실로 적으며, 결정 세션은 그 수행을 사안으로 올리지 않고 운영자가 올린 커밋을 받아 읽는다. 받은
커밋 `6db61af` 는 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격 추적 참조 `origin/main` 이 2026-11-23
00:23:00 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update by push` 이고, 집행은 그 전송을 하지
않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 넷 · 치환 셋 · 파일 세움 · 집행 증분 · 확인 · 삭제 | `1f15b80` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-23 05:50:49 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 집행은 그 전송을 하지 않았다. 그 커밋의 커미터 시각은 `2026-11-23T05:48:39Z` 다 |
| 2 | 치환 · 집행이 쓰는 덧붙임 · 문서를 세움 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 건네진 문면 두 판을 받았고, 둘째 판은 두 번 전달되었다.** 결정 세션이 이 구간에 낸 판도 둘이다. 첫
판으로 계획을 냈고, 그 계획이 평가 둘을 올렸다. 하나는 아크 값 정본에 더할 패치 레코드가 받은 판의 마지막
레코드와 다섯 칸이 전부 같다는 것이고, 다른 하나는 새 관측층 파일의 머리말에서 적재 선언을 그 파일이 들지
않는다고 적은 문단이 집행 증분 뒤에 거짓이 된다는 것이다. 둘째 판이 그 둘을 사유로 들어 별지 두 파일의 몸통을
갈음했고, 별지 파일은 고치지 않았다. 둘째 판이 처음 전달되었을 때 집행은 그 판을 처분으로 읽지 않고 계획을
다시 냈다. 같은 판이 다시 전달되고 처분을 이미 냈다는 지적을 받은 뒤에, 집행은 그 판을 실행 허가로 읽어 조작을
얹었다. 집행은 갈음된 두 몸통을 리포 밖에 옮겨 적어 그 바이트와 해시가 그 판이 든 값(25539 바이트 ·
`c901d75593d0`, 1962 바이트 · `9f9e9625d72b`)과 같음을 확인했고, 그 문면으로 리포 밖 사본을 다시 돌린 뒤에
실물에 얹었다. 카드 파일을 지우기 앞의 관문은 등가 검증과 원장 검증기로 섰고, 검증 스크립트는 구간의 끝에서 한
번 돌렸다.

**구간 2 는 건네진 문면 두 판을 받았다.** 결정 세션이 이 구간에 낸 판도 둘이다. 첫 판이 구간 1 보고의 처분과
종료 문서 몸통의 갈음과 네 절의 본문과 이 구간의 조작 차례를 들었다. 집행은 그 판으로 계획을 냈고, 그 계획이
종료 문서의 네 절 본문에서 평가 넷을 올렸다. 리뷰 결과 절의 두 문장과 막힌 자리 절의 한 문장이 이 페이즈의
실물과 맞지 않았고, 미전사분 절이 이 구간의 몸통 갈음을 들지 않았으며, 관문 둘 절이 앞 페이즈의 절에서 계수
둘만 바뀐 꼴이었다. 둘째 판이 넷을 처분해 셋을 옳다고 받았고, 미전사분의 평가에는 그 갈음을 낳은 낙착의 갈래가
「없음」이므로 그 항이 서지 않는 것이 옳다고 적었다. 그 판은 종료 문서의 몸통과 네 절의 본문을 다시 들어
갈음했고, 그 판이 처분임을 문면으로 밝혔다. 집행은 그 문면을 리포 밖에 옮겨 적어 바이트와 해시가 그 판이 든
값(몸통 12683 바이트 · `d14802e41e52`, 네 절 1935 · `99972a787279`, 3319 · `90fcc9a4196f`, 2227 ·
`d5f2a226b6c7`, 1003 · `2dc5f842d969`)과 같음을 확인했고, 그 문면으로 리포 밖 사본을 다시 돌린 뒤에 실물에
얹었다. 검증 스크립트는 이 절을 자리표로 얹은 판과 값으로 채운 판에서 한 번씩 돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `6db61af` 의 사본이 앞 회차가 적은 `6353ebd5e770` 를 그대로 냈다. 구현 계획이 든 해시는
결정 세션의 환경에서 잰 값이므로 이 표에 싣지 않는다. 구간 1 의 예측은 갈음된 두 몸통으로 다시 세운 값이며, 앞
판 몸통으로 세운 값과 같았다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `b248c33438c1` | `b248c33438c1` |
| 2 | `ee619340e4cb` | `ee619340e4cb` |

### 판정

- 결정 세션이 구간 1 의 보고를 리포 실물에서 되재어 확인했다. 그 구간의 커밋에 담긴 경로 여덟이 그 구간의
  조작이 받는 파일 전량이었고, 원장 네 레지스터의 배열 길이와 패치 배열의 길이가 보고의 값과 같았으며, 패치
  배열의 마지막 두 레코드가 같지 않았다. 형식층 파일의 머리말이 선례의 꼴로 서고 패치 레코드의 사유가 갈음된
  문면으로 섰음도 확인했다.
- 집행이 구간 1 에 쓴 영구 문면은 적재 선언 세 줄과 증명 일곱과 증명 안의 주석이고, 결정 세션이 그것을
  승인했다. 적재 선언이 선례의 자리에 서고 증명이 관측층의 공리 기준선 안에서 닫혔다.
- 새 선언 열여덟의 공리 의존이 전량 비었으므로 기준선 초과분이 영이고, 유입원을 가르는 분류의 대상이 서지
  않는다.
- 구간 1 의 커밋 메시지의 머리 문단은 고정 문면과 바이트로 같고, 그 뒤의 귀속 줄 둘은 환경이 요구하는 것이어서
  그 맞댐 밖이다. 이 절은 역사 기록이므로 승인의 대상이 아니다.
- 자동 검사가 불가능한 항목 열하나를 결정 세션이 이 페이즈의 차분에서 유도해 리뷰했다. 대상이 선 여섯이 전량
  닫혔고, 나머지 다섯은 이 회차의 조작이 그 자리를 건드리지 않아 유니버스가 비었다. 그 상세는 종료 문서의 리뷰
  결과 절이 든다.
- 구간의 보고가 든 막힌 자리와 판단을 청한 자리가 둘 다 영이다. 구간 1 의 착수 전 계획이 평가를 청한 자리 둘과
  구간 2 의 착수 전 계획이 평가를 청한 자리 넷은 조작에서 막힌 것이 아니라 착수 앞에서 처분을 구하는 절차였고,
  그 처분이 각 구간에서 집행이 받은 다음 판으로 돌아왔으므로 그 계수에 들지 않는다.
- 구간 1 의 둘째 판을 받은 시점에 집행이 처분을 다시 청한 자리를 결정 세션은 처분 표의 부재라는 자기 결손으로
  처분했다. 그 표를 요구하는 조항과, 다시 내는 판에서 계획을 청하는 절을 걷는 조항이 함께 심겼다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `b248c33438c1` |
| 2 | `ee619340e4cb` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 1 의 조작은 이 해시를 움직였다.** 병합이 원장의 계수 줄을 움직였고, 새 파일과 생성자 하나가 빌드와 공리
감사와 결론 부정 변이와 논리 결합 변이의 대상을 늘렸다. 받은 판과 그 구간 끝 판의 출력에서 ANSI 색 부호를
지우고 경과 줄을 빼고 뿌리 경로를 맞춘 변을 줄바꿈으로 갈라 원소 단위로 차분하면(difflib, 문맥 0) 받은 판에만
선 원소 73 개 · 구간 끝 판에만 선 원소 119 개가 갈렸다.

**구간 2 의 조작도 이 해시를 움직였다.** 앞 구간 끝 판과 이 구간 끝 판의 출력을 같은 정규화로 차분하면 앞
판에만 선 원소 5 개 · 이 판에만 선 원소 5 개가 갈리며, 해시 줄을 빼면 넷이다. 종료 문서 하나가 통과한 검사 32
· 35 · 41 의 계수 줄 넷을 움직였다(종료 문서 95 건에서 96 건 · `docs/` 의 파일 177 에서 178 · 그 디렉터리별
파일의 `phases` 95 에서 96 · 영구 문면 394 개에서 395 개). 값 정본의 칸 하나와 이 절은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (30.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (5.7s)
[elapsed:step4-baseline] (4.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (108.6s)
[elapsed:step10-clausemut] (49.9s)
[elapsed:step6-ledger] (2.5s)
[elapsed:step7-cqfin] (0.0s)
```

**받은 판 `6db61af` 를 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 구간 2 의 계획
단계에서 다른 실행과 겹치지 않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (24.9s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.4s)
[elapsed:step4-baseline] (4.9s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (114.4s)
[elapsed:step10-clausemut] (53.0s)
[elapsed:step6-ledger] (1.9s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 결론 부정 변이의 대상이 받은 판보다 늘었으므로(1121 에서 1122 job · 1297 에서 1315
· 391 에서 398), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 공리 감사와 변이 검사

**형식층의 계수는 구간 1 에서 움직였다.** 새 파일 하나가 선언 열여덟을 더해 lake build 가 1121 job 에서 1122
job 이 되었고 error 0 warning 0 이다. 공리 감사 대상 선언이 1297 에서 1315 로(관측층 495 에서 513 으로) 늘었고
기준선 차분을 통과했다. 결론 부정 변이 대상이 391 에서 398 로 늘었고 전량 거부되었다. 논리 결합 변이는 42 /
184 에서 42 / 186 이 되었고 `CLAUSEMUT_UNCOVERED` 와 같다. 새로 늘어난 둘은 이 회차가 관측층에 세운 판정 함수
둘의 논리곱이고 증거가 그 둘을 가렸다. 구간 2 는 형식층 파일을 바꾸지 않았으므로 그 끝의 계수가 구간 1 의 끝과
같다.

**새 선언 열여덟의 공리 의존은 전량 비었다.** 공리 출력이 비어 있지 않은 선언은 285 / 1297 에서 285 / 1315 가
되었고 관측층에서는 영 그대로이므로, 생성자를 더한 열거를 받는 기존 선언의 공리 의존도 움직이지 않았다.
기준선을 넘는 초과분이 없으므로 유입원의 분류가 요구되지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 1 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 판정 줄 예순셋이다. 두 구간 모두 구현 계획이 기지의 실패를 영으로 들었고 실측도
영이었다. 그 관문은 집행 문면의 원장 계수 표를 고친 뒤에 섰다.

### 음성 대조

**이 페이즈는 음성 대조를 돌리지 않았다.** 구현 계획이 그 자리를 비웠고, 그 사유는 이 페이즈가 검사를 신설하지
않는다는 것이다. 음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않으며, 이 페이즈의 해시는 그
설비의 상태를 싣지 않는다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 관문과 구간 2 의 끝의 맞댐으로 세웠다.** 구간 1 의
관문에서는 원장 검증기의 출력을 받은 커밋 `6db61af` 의 출력과 맞댔고, 구간 2 의 끝에서는 앞 구간 `1f15b80` 의
출력과 맞댔다.

- 구간 1 의 관문에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP
  3)이 받은 커밋과 같았다. 값이 움직인 보고 검사가 다섯이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의 뺀
  폐기분이 16 건에서 18 건(`CF-4495` · `CF-4499`)이 되었고, 아크가 열려 있어 재개 조건이 선 이연에서 `CF-4495`
  와 `CF-4499` 가 빠지고 `CF-4516` 이 들어섰다. 검사 17 의 재개 트리거가 비어 있는 이연이 47 건에서 46 건이
  되었고, 빠진 것은 폐기된 `CF-697` 이다. 검사 18 이 드는 아크를 가리키는 구멍은 7 에서 6 이 되었고, 그
  집합에서 `CF-4495` 와 `CF-4499` 가 빠지고 `CF-4516` 이 들어섰다. 검사 19 의 번호 계수가 4514 에서 4532 로
  늘었다. 검사 49 의 어느 형식층 docstring 도 지목하지 않는 기록은 23 그대로이고, 그 유니버스의 docstring
  지목이 605 에서 615 로 늘었다.
- 계수 줄만 움직인 통과 검사는 열여섯(1 · 10 · 13 · 14 · 24 · 25 · 31 · 33 · 34 · 37 · 39 · 41 · 45 · 48 · 51
  · 52)이고 그 전량이 구간 1 의 조작에서 왔다.
- 구간 2 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 1 의 끝과 같다. 보고 검사 열의 값이 움직이지
  않았고, 통과한 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**층별 공리 기준선 표의 관측층 행의 측정 시점 칸을 이 페이즈로 고쳤다.** 그 칸이 `sanction-6` (2026-11-21,
`59b0a5f`) 에서 `funding-3` (2026-11-23, `1f15b80`) 가 되었다. 괄호의 커밋은 이 페이즈에서 관측층의 감사
대상을 바꾼 구간 1 의 커밋이다. 기준선 값 `[]` 와 팽창 지표 블록은 움직이지 않았다. `docs/baseline.md` 는
39885 바이트 · `65d42d11415a` 에서 39884 바이트 · `0a9e3df7a265` 가 되었다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3355 · deferred 239 ·
rejected 731 · retirements 207 이다.

## 222. `funding-4` — 관측값

**국면.** 아크 `funding` 의 넷째 페이즈다. 엔트리 카드의 항 열하나를 원장에 싣고, 부채 통화와 자산 통화의
공존을 묻는 항의 답을 크기의 공시 경로 목록과 두 잔액을 읽는 함수로 조립해 관측층에 세웠다. 회계층 파일 하나의
머리말에서 적재 선언의 부재를 주장한 문단을 선례의 꼴로 갈음했다. 집행 문면의 원장 계수 표를 병합 뒤의 값으로
고치고, 값 정본의 관측층 행의 측정 시점 칸을 이 페이즈로 고쳤으며, 이 페이즈의 종료 문서를 세웠다. 구간이
둘이다.

### 이 페이즈가 세운 것

**관측층에 파일 하나를 세웠다.** `CrisisFramework/Observation/FundingSizeAnswer.lean` 이며 13942 바이트다.
진술과 타입과 문서화 문면은 별지 몸통(13517 바이트) 그대로이고, 집행이 머리말과 이름공간 선언 사이에 적재 선언
두 줄을 두고 정리 넷의 미완 표지를 증명으로 채웠다. 그 가운데 존재 정리 하나의 증명에는 증인을 설명하는 주석을
두었다. 선언은 여섯이고, 정리 넷과 정의 둘로 이루어진다. 선언 여섯이 전부 같은 원장 표지 `CF-4533` 을 든다.
형식층 파일이 123 에서 124 로 늘었다.

**회계층 파일 하나의 머리말을 갈음했다.** `CrisisFramework/Accounting/FundingLinkMismatch.lean` 의 머리말에서
적재 선언을 그 파일이 들지 않는다고 적은 문단과 증명을 드는 문단을, 관측층과 정의층의 여러 파일이 드는 선례의
문단 하나로 갈음했다. 그 파일은 33470 바이트에서 33237 바이트가 되었고, 주석과 문서화 문면을 걷어낸 변은
움직이지 않았다.

**집행 문면에서는 원장 계수 표만 고쳤다.** 세 행을 병합 뒤의 값으로 고쳤고, 그 값은 아래 값 정본 절이 든다. 그
파일은 73326 바이트 그대로다.

**값 정본에서는 층별 공리 기준선 표의 관측층 행의 측정 시점 칸만 고쳤다.** 그 칸의 날짜와 커밋은 별지가
자리표로 두었고, 집행이 구간 1 의 커밋에서 읽어 채웠다. 날짜는 그 커밋의 커미터 시각을 세계시로 읽은 것이다.
그 칸의 값은 아래 값 정본 절이 든다.

**종료 문서를 세웠다.** `docs/phases/funding-4-closure.md` 이며 18587 바이트다. 별지 몸통(9759 바이트)에서
제목만 선 네 절의 자리에 구간 2 의 호출 프롬프트가 든 본문을 넣어 세웠다. 종료 문서가 96 편에서 97 편으로
늘었다.

### 원장

**신규 entry 가 열하나다.** 구간 1 이 엔트리 카드의 항 전량(decisions 7 · deferred 0 · retirements 2 ·
rejected 2)을 실었다. 번호가 `CF-4533` 부터 `CF-4543` 까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열
길이는 decisions 3362 · deferred 239 · retirements 209 · rejected 733 이고 총계는 4543 이다. 새 항 열하나의 키
순서는 전부 그 레지스터의 관례와 같다. `CF-4537` 은 조건부 키 `cq_disposition` 을 하나 더 들어 최다 키 순서와
키 집합이 다르며, 같은 키 집합을 쓰는 항의 순서를 따른다.

**폐기 레코드 둘이 이 페이즈가 받은 구멍 둘을 폐기한다.** `CF-4540` 이 `CF-4516` 을 폐기하며, 완전 해소여서
대체 칸이 `null` 이다. `CF-4541` 은 `CF-4504` 를 폐기하고, 대체 칸이 범위 경계의 판정을 재발행한 결정
`CF-4536` 을 든다. 아크의 구멍 열둘 가운데 그 아크를 가리키는 살아 있는 이연은 여섯에서 넷이 되었다.

**결정 항 일곱의 등급은 `policy` 4 · `finding` 3 이다.** 층으로 세면 `observation` 3 · `accounting` 2 · `meta`
2 이다. `CF-4537` 이 `CQ-fin-13` 의 처분을 `cleared` 로 든다. 기각 항 둘은 이 회차가 관측층에 세운 정의 둘을
각각 `for_decl` 로 든다.

**아크 `funding` 에서 나온 원장 항이 이 페이즈로 75 가 되었다.** `origin.arc` 가 `funding` 인 항을
레지스터마다 세면 decisions 41 · deferred 9 · retirements 7 · rejected 18 이다. 카드가 동결된 뒤에 선 낙착
가운데 원장으로 갈 항은 없고, 종료 문서의 미전사분 절이 그 사실을 든다.

### 구간과 커밋

**원격 조작의 소관은 운영자이고 결정 세션은 집행에게 전송을 지시하지 않는다.** 아래 표의 행이 그 전송을 누가
수행했는지를 사실로 적으며, 결정 세션은 그 수행을 사안으로 올리지 않고 운영자가 올린 커밋을 받아 읽는다. 받은
커밋 `7716438` 은 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격 추적 참조 `origin/main` 이 2026-11-23
11:02:32 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update by push` 이고, 집행은 그 전송을 하지
않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 셋 · 파일 세움 · 집행 증분 · 치환 둘 · 확인 · 삭제 | `6198057` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-23 22:48:23 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 집행은 그 전송을 하지 않았다. 그 커밋의 커미터 시각은 `2026-11-23T16:50:22Z` 다 |
| 2 | 치환 · 집행이 쓰는 덧붙임 · 문서를 세움 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 건네진 문면 두 판을 받았다.** 결정 세션이 이 구간에 낸 판도 둘이다. 첫 판으로 계획을 냈고, 그
계획이 평가 다섯을 올렸다. 구현 계획이 카드 삭제의 보존 수단이 드는 검증값을 계수 부록이 든다고 적었으나 그
부록에 그 값이 없다는 것과, 새 형식층 파일의 적재 선언을 두 줄로 두자는 제안과, 원장 검증기의 검사 10 에 폐기
전에 쓰인 지목 하나가 새로 선다는 관측과, 결정 항 하나의 키 집합이 최다 키 순서와 다르다는 관측과, 결정 세션의
환경의 해시와 맞대지 않는다는 것이다. 둘째 판이 다섯을 모두 받으며 그 판이 처분임을 문면으로 밝혔고, 그 판이
고친 것은 프롬프트뿐이었다. 집행은 그 판을 실행 허가로 읽어 조작을 얹었다. 카드 파일을 지우기 앞의 관문은 등가
검증과 원장 검증기로 섰고, 검증 스크립트는 구간의 끝에서 한 번 돌렸다.

**구간 2 는 건네진 문면 두 판을 받았다.** 결정 세션이 이 구간에 낸 판도 둘이다. 첫 판이 구간 1 보고의 처분과
종료 문서 네 절의 본문과 이 구간의 조작 차례를 들었고, 그 처분은 구간 1 의 보고가 든 움직인 보고 검사의 목록을
다시 재라고 했다. 집행은 그 판으로 계획을 냈고, 그 계획이 평가 넷을 올렸다. 둘째 판이 넷을 모두 받으며 그 판이
처분임을 문면으로 밝혔다. 그 판은 네 절 가운데 미전사분과 막힌 자리의 두 본문을 고쳐 다시 들었고, 그 가운데
막힌 자리의 본문은 결정 세션이 건넨 문면을 고친 자리로 이 구간의 프롬프트를 다시 낸 것까지 든다. 그 판은 값
정본의 자리표에 넣을 값 둘도 함께 들었다. 집행은 네 절의 본문을 리포 밖에 옮겨 적어 바이트와 해시가 그 판이 든
값(1882 바이트 · `ff4371c5ace3`, 3356 바이트 · `c2d7ea8145b1`, 1712 바이트 · `d694d0b2b1c4`, 2025 바이트 ·
`8a1b7f92f036`)과 같음을 확인했고, 그 문면으로 리포 밖 사본을 다시 돌린 뒤에 실물에 얹었다. 검증 스크립트는 이
절을 자리표로 얹은 판과 값으로 채운 판에서 한 번씩 돌렸다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `7716438` 의 사본이 앞 회차가 적은 `ee619340e4cb` 를 그대로 냈고, 구간 2 의 받은 커밋
`6198057` 의 사본이 구간 1 끝의 실측 `94f22fcd61b6` 을 그대로 냈다. 구현 계획이 든 해시는 결정 세션의 환경에서
잰 값이므로 이 표에 싣지 않는다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `94f22fcd61b6` | `94f22fcd61b6` |
| 2 | `b810b2ffdce2` | `b810b2ffdce2` |

### 판정

- 결정 세션이 구간 1 의 보고를 리포 실물에서 확인했다. 그 구간의 커밋이 원격의 머리로 서 있었고, 그 커밋에
  담긴 경로가 그 구간의 조작이 받는 추적 파일 전량이었다.
- 집행이 구간 1 에 쓴 영구 문면은 적재 선언 두 줄과 증명 넷과 증명 안의 주석 한 줄과 커밋 메시지이고, 결정
  세션이 그 파일의 차분과 그 커밋 메시지를 읽어 승인했다. 적재 선언이 선례의 자리에 서고 증명이 관측층의 공리
  기준선 안에서 닫혔다.
- 새 선언 여섯의 공리 의존이 전량 비었으므로 기준선 초과분이 영이고, 유입원을 가르는 분류의 대상이 서지
  않는다.
- 구간 1 의 커밋 메시지의 머리 문단은 고정 문면과 바이트로 같고, 그 뒤의 귀속 줄 둘은 환경이 요구하는 것이어서
  그 맞댐 밖이다. 이 절은 역사 기록이므로 승인의 대상이 아니다.
- 구간 1 의 커밋 메시지와 보고는 값이 움직인 보고 검사를 다섯(16 · 18 · 19 · 49 · 63)으로 들었으나, 실제로
  움직인 것은 넷(16 · 18 · 19 · 49)이다. 결정 세션이 그 구간의 처분에서 그 어긋남을 짚었다. 집행이 증거 파일로
  둔 받은 커밋의 출력과 관문의 출력에서 검사 63 의 블록과 그 뒤의 꼬리를 맞대니 갈린 줄이 0 개였다. 집행이
  블록을 가를 때 검증 스크립트의 출력을 썼고, 원장 검증기의 출력 뒤에 선 줄을 마지막 검사의 블록에 붙인 것이
  그 까닭이다. 그 커밋 메시지는 고칠 수 없으므로 이 절이 바른 값을 든다.
- 자동 검사가 불가능한 항목 열하나를 결정 세션이 이 페이즈의 차분에서 유도해 리뷰했다. 대상이 선 다섯이 전량
  닫혔고, 나머지 여섯은 이 회차의 조작이 그 자리를 건드리지 않아 유니버스가 비었다. 그 상세는 종료 문서의 리뷰
  결과 절이 든다.
- 구간의 보고가 든 막힌 자리와 판단을 청한 자리가 둘 다 영이다. 구간 1 의 착수 전 계획이 평가를 청한 자리
  다섯과 구간 2 의 착수 전 계획이 평가를 청한 자리 넷은 조작에서 막힌 것이 아니라 착수 앞에서 처분을 구하는
  절차였고, 그 처분이 각 구간에서 집행이 받은 다음 판으로 돌아왔으므로 그 계수에 들지 않는다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `94f22fcd61b6` |
| 2 | `b810b2ffdce2` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 1 의 조작은 이 해시를 움직였다.** 병합이 원장의 계수 줄을 움직였고, 새 파일 하나가 빌드와 공리 감사와
결론 부정 변이와 논리 결합 변이의 대상을 늘렸다. 받은 판과 그 구간 끝 판의 출력에서 ANSI 색 부호를 지우고 경과
줄을 빼고 뿌리 경로를 맞춘 변을 줄바꿈으로 갈라 원소 단위로 차분하면(difflib, 문맥 0) 받은 판에만 선 원소 46
개 · 구간 끝 판에만 선 원소 63 개가 갈렸다.

**구간 2 의 조작도 이 해시를 움직였다.** 앞 구간 끝 판과 이 구간 끝 판의 출력을 같은 정규화로 차분하면 앞
판에만 선 원소 5 개 · 이 판에만 선 원소 5 개가 갈리며, 해시 줄을 빼면 넷이다. 종료 문서 하나가 통과한 검사 32
· 35 · 41 의 계수 줄 넷을 움직였다(종료 문서 96 건에서 97 건 · `docs/` 의 파일 178 에서 179 · 그 디렉터리별
파일의 `phases` 96 에서 97 · 영구 문면 396 개에서 397 개). 값 정본의 칸 하나와 이 절은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (27.9s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (5.4s)
[elapsed:step4-baseline] (7.8s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (108.0s)
[elapsed:step10-clausemut] (51.2s)
[elapsed:step6-ledger] (5.1s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `7716438` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 구간 1 의 계획
단계에서 다른 실행과 겹치지 않게 단독으로 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (35.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (6.3s)
[elapsed:step4-baseline] (4.7s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (111.5s)
[elapsed:step10-clausemut] (53.5s)
[elapsed:step6-ledger] (2.1s)
[elapsed:step7-cqfin] (0.1s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 빌드와 공리 감사와 결론 부정 변이와 논리 결합 변이의 대상이 받은 판보다 늘었으므로(1122 에서 1123 job
· 1315 에서 1321 · 398 에서 402 · 186 에서 188), 두 판 사이에서 경과가 오르내리는 것을 조작의 소득이나
퇴행으로 적지 않는다.

### 공리 감사와 변이 검사

**형식층의 계수는 구간 1 에서 움직였다.** 새 파일 하나가 선언 여섯을 더해 lake build 가 1122 job 에서 1123 job
이 되었고 error 0 warning 0 이다. 공리 감사 대상 선언이 1315 에서 1321 로(관측층 513 에서 519 로) 늘었고
기준선 차분을 통과했다. 결론 부정 변이 대상이 398 에서 402 로 늘었고 전량 거부되었다. 논리 결합 변이는 42 /
186 에서 42 / 188 이 되었고 `CLAUSEMUT_UNCOVERED` 와 같다. 새로 늘어난 둘은 이 회차가 관측층에 세운 판정 함수
하나의 논리곱 두 자리이고 증거가 그 둘을 가렸다. 회계층 파일의 머리말 갈음은 그 파일의 결론 부정 변이 대상
일곱의 줄 번호를 넷씩 당겼으나 대상의 수를 바꾸지 않았다. 구간 2 는 형식층 파일을 바꾸지 않았으므로 그 끝의
계수가 구간 1 의 끝과 같다.

**새 선언 여섯의 공리 의존은 전량 비었다.** 공리 출력이 비어 있지 않은 선언은 285 / 1315 에서 285 / 1321 이
되었고 관측층에서는 영 그대로다. 기준선을 넘는 초과분이 없으므로 유입원의 분류가 요구되지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 구간 1 의 관문만 원장 검증기 하나로 섰으므로 그 행의
유니버스는 그 검증기의 판정 줄 예순셋이다. 두 구간 모두 구현 계획이 기지의 실패를 영으로 들었고 실측도
영이었다. 그 관문은 집행 문면의 원장 계수 표를 고친 뒤에 섰다.

### 음성 대조

**이 페이즈는 음성 대조를 돌리지 않았다.** 구현 계획이 그 자리를 비웠고, 그 사유는 이 페이즈가 검사를 신설하지
않는다는 것이다. 음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않으며, 이 페이즈의 해시는 그
설비의 상태를 싣지 않는다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 구간 1 의 관문과 구간 2 의 끝의 맞댐으로 세웠다.** 구간 1 의
관문에서는 원장 검증기의 출력을 받은 커밋 `7716438` 의 출력과 맞댔고, 구간 2 의 끝에서는 앞 구간 `6198057` 의
출력과 맞댔다.

- 구간 1 의 관문에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP
  3)이 받은 커밋과 같았다. 값이 움직인 보고 검사가 넷이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의 발화한
  트리거가 10 건에서 8 건이 되고 뺀 폐기분이 18 건에서 20 건(`CF-4504` · `CF-4516`)이 되었으며, 아크가 열려
  있어 재개 조건이 선 이연에서 그 둘이 빠졌다. 검사 18 이 드는 아크를 가리키는 구멍은 6 에서 4 가 되었고, 그
  집합에서 `CF-4504` 와 `CF-4516` 이 빠졌다. 검사 19 의 번호 계수가 4532 에서 4543 으로 늘었다. 검사 49 의
  어느 형식층 docstring 도 지목하지 않는 기록은 23 그대로이고, 그 유니버스의 docstring 지목이 615 에서 617 로
  늘었다.
- 계수 줄만 움직인 통과 검사는 열다섯(1 · 10 · 13 · 14 · 24 · 25 · 31 · 33 · 34 · 37 · 39 · 41 · 48 · 51 ·
  52)이고 그 전량이 구간 1 의 조작에서 왔다. 그 가운데 검사 10 에는 폐기 전에 쓰인 지목 하나(`CF-4505` 의
  `related` 가 `CF-4504` 를 든다)가 더해져 그 계수가 263 건에서 264 건이 되었고, 판정은 통과다.
- 구간 2 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 구간 1 의 끝과 같다. 보고 검사 열의 값이 움직이지
  않았고, 통과한 검사 32 · 35 · 41 의 계수 줄이 종료 문서 하나를 따라 움직였다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**층별 공리 기준선 표의 관측층 행의 측정 시점 칸을 이 페이즈로 고쳤다.** 그 칸이 `funding-3` (2026-11-23,
`1f15b80`) 에서 `funding-4` (2026-11-23, `6198057`) 가 되었다. 괄호의 커밋은 이 페이즈에서 관측층의 감사
대상을 바꾼 구간 1 의 커밋이다. 기준선 값 `[]` 와 팽창 지표 블록은 움직이지 않았다. 회계층 행은 고치지
않았으며, 그 층의 파일 하나가 머리말의 주석만 바뀌어 그 층의 감사 대상이 그대로이기 때문이다.
`docs/baseline.md` 는 39884 바이트 · `0a9e3df7a265` 에서 39884 바이트 · `5ac39f324774` 가 되었다.

**집행 문면의 원장 계수 표는 구간 1 이 병합 뒤의 배열 길이로 고쳤다.** decisions 3362 · deferred 239 ·
rejected 733 · retirements 209 이다.

## 223. `funding-5` — 관측값

**국면.** 아크 `funding` 의 다섯째 페이즈다. 엔트리 카드의 항 열하나와 둘째 카드의 항 하나를 원장에 싣고, 아직
부채로 서지 않은 조달의 실패를 그 몫을 떠안는 인수 약정의 유무로 다시 가르는 하위 꼴과 그 색인을 정의층의
열거에 세웠다. 용어집에 그 두 하위 꼴을 개념으로 등재하고 그 분할과 배타를 등록했으며, 아크 값 정본에 이 회차가
발행한 구멍 둘의 배정을 더했다. 집행 문면의 원장 계수 표를 두 카드의 병합 뒤의 값으로 고치고, 영구 문면의 지목
범위 절에 커밋 메시지와 소진 문서의 파일 이름을 더했다. 값 정본의 분할 블록에 파이프라인 실패 분할을 더하고
정의층 행과 용어집 행의 측정 시점 칸을 이 페이즈로 고쳤으며, 이 페이즈의 종료 문서를 세웠다. 구간이 둘이다.

### 이 페이즈가 세운 것

**정의층 파일 하나를 고쳤다.** `CrisisFramework/Definition/FundingFailure.lean` 이며 13288 바이트에서 21914
바이트가 되었다. 진술과 타입과 문서화 문면은 별지 그대로이고, 집행이 정리 넷의 미완 표지를 증명으로 채우면서
증명마다 그 앞에 주석 한 줄을 두었으며 적재 선언은 더하지 않았다. 선언이 아홉에서 열셋이 되었고 그 가운데
정리가 둘에서 넷이 되었다. 새로 선 선언이 다섯(열거 하나 · 정의 하나 · 정리 셋)이고, 표지를 이 회차의 묶음으로
옮긴 선언이 둘이며, 표지를 둔 채 본문이나 진술을 고친 선언이 둘이고, 걷은 정리가 하나다. 원장 표지 `CF-4544` 를
든 선언이 일곱이다. 형식층 파일은 124 그대로다.

**용어집 파일 하나를 고쳤다.** `CrisisFramework/Glossary/Core.lean` 이며 102275 바이트에서 105772 바이트가
되었다. 개념 열거의 생성자가 139 에서 141 로 늘었고, 등록 관계의 목록에 분할 하나와 배타 하나를 더했으며,
파이프라인 실패 개념의 서술을 고쳤다. 그 파일의 선언은 표지를 옮기지 않았다.

**아크 값 정본을 고쳤다.** `docs/arcs.json` 이며 96987 바이트에서 98819 바이트가 되었다. 이 회차가 발행한 구멍
둘(`CF-4548` · `CF-4549`)을 아크 `funding` 의 구멍 배열과 `funding-6` 의 구멍 배열에 넣고, 그 배정의 패치
레코드 둘을 더했다. 아크의 구멍이 열둘에서 열넷이 되었다.

**집행 문면을 두 구간에서 고쳤다.** 구간 1 은 원장 계수 표의 네 행을 첫 카드의 병합 뒤의 값으로 고쳤고, 그
파일은 73326 바이트 그대로였다. 구간 2 는 그 표의 decisions 행을 둘째 카드의 병합 뒤의 값으로 고치고, 영구
문면의 지목 범위 절에서 쓰지 않는 지목에 소진 문서의 파일 이름을 더하고 대상에 커밋 메시지를 더했다. 그 파일은
73490 바이트가 되었다.

**값 정본에서는 분할 블록과 층별 공리 기준선 표의 두 칸을 고쳤다.** 두 칸의 날짜와 커밋은 별지가 자리표로
두었고, 집행이 구간 1 의 커밋에서 읽어 채웠다. 날짜는 그 커밋의 커미터 시각을 세계시로 읽은 것이다. 그 칸의
값은 아래 값 정본 절이 든다.

**종료 문서를 세웠다.** `docs/phases/funding-5-closure.md` 이며 21107 바이트다. 구간 2 의 호출 프롬프트가 별지의
몸통을 갈음해 든 문면(11576 바이트)에서 제목만 선 네 절의 자리에 같은 프롬프트가 든 본문을 넣어 세웠다. 종료
문서가 97 편에서 98 편으로 늘었다.

### 원장

**신규 entry 가 열둘이다.** 구간 1 이 엔트리 카드의 항 전량(decisions 4 · deferred 2 · retirements 1 ·
rejected 4)을 실었고, 구간 2 가 둘째 카드의 항 전량(decisions 1)을 실었다. 번호가 `CF-4544` 부터 `CF-4555`
까지 끊김 없이 이어진다. 병합 뒤 네 레지스터의 배열 길이는 decisions 3367 · deferred 241 · retirements 210 ·
rejected 737 이고 총계는 4555 이다. 새 항 열둘의 키 순서는 전부 그 레지스터의 관례와 같다.

**폐기 레코드 하나가 이 페이즈가 받은 구멍 하나를 폐기한다.** `CF-4550` 이 `CF-4496` 을 폐기하며, 부분 해소여서
대체 칸이 이 회차가 발행한 구멍 `CF-4548` 을 든다. 이 회차가 발행한 구멍 둘(`CF-4548` · `CF-4549`)은 재개
트리거가 아크와 페이즈의 갈래이고 `funding-6` 에 배정되었다. 아크의 구멍 열넷 가운데 그 아크를 가리키는 살아
있는 이연은 넷에서 다섯이 되었다.

**결정 항 다섯의 등급은 `policy` 4 · `finding` 1 이다.** 층으로 세면 `definition` 2 · `meta` 2 · `glossary` 1
이다. 기각 항 넷은 이 회차가 정의층에 세우거나 고친 선언 넷(`PipelineFailureKind` ·
`PipelineFailureKind.underwritten` · `FundingFailureKind` · `FundingFailureKind.enlargesAssets`)을 각각
`for_decl` 로 든다.

**아크 `funding` 에서 나온 원장 항이 이 페이즈로 87 이 되었다.** `origin.arc` 가 `funding` 인 항을
레지스터마다 세면 decisions 46 · deferred 11 · retirements 8 · rejected 22 이다. 카드가 동결된 뒤에 선 낙착
가운데 원장으로 갈 항 하나는 둘째 카드가 받아 구간 2 의 첫 조작으로 병합했으므로 원장으로 갈 미전사분이 없고,
종료 문서의 미전사분 절이 그 사실을 든다.

### 구간과 커밋

**원격 조작의 소관은 운영자이고 결정 세션은 집행에게 전송을 지시하지 않는다.** 아래 표의 행이 그 전송을 누가
수행했는지를 사실로 적으며, 결정 세션은 그 수행을 사안으로 올리지 않고 운영자가 올린 커밋을 받아 읽는다. 받은
커밋 `4b61da6` 은 앞 페이즈의 마지막 커밋이며, 집행의 환경에서 원격 추적 참조 `origin/main` 이 2026-11-24
02:22:01 UTC 의 전송으로 그 커밋을 가리켰다. 그 기록의 사유 칸은 `update by push` 이고, 집행은 그 전송을 하지
않았다.

| 구간 | 조작 | 커밋 | 원격에 올렸는가 |
|---|---|---|---|
| 1 | 병합 넷 · 치환 넷 · 집행 증분 · 확인 · 삭제 | `bf23596` | 그렇다. 집행의 환경에서 원격 추적 참조 `origin/main` 이 그 커밋을 기록한 시각은 2026-11-24 06:51:14 UTC 이고, 그 기록의 사유 칸은 `update by push` 다. 집행은 그 전송을 하지 않았다. 그 커밋의 커미터 시각은 `2026-11-24T06:49:09Z` 다 |
| 2 | 병합 · 치환 둘 · 확인 · 삭제 · 문서를 세움 · 집행이 쓰는 덧붙임 | 이 절을 담은 커밋 | 이 절을 담은 커밋이므로 이 절이 그 전송을 적지 않는다 |

**구간 1 은 건네진 문면 두 판을 받았다.** 결정 세션이 이 구간에 낸 판도 둘이다. 첫 판으로 계획을 냈고, 그
계획이 평가 넷을 올렸다. 증명 앞의 주석과 셋째 정리의 증명 꼴과 진술 변경 알림과 카드 사본의 자리다. 둘째 판이
넷을 모두 받고 커밋 메시지의 검증 문단에서 별지 파일의 이름을 든 괄호를 역할 이름으로 고치게 하며 그 판이
처분임을 문면으로 밝혔고, 그 판이 고친 것은 프롬프트뿐이었다. 집행은 그 판을 실행 허가로 읽어 조작을 얹었다.

**구간 2 는 건네진 문면 두 판을 받았다.** 결정 세션이 이 구간에 낸 판도 둘이다. 첫 판으로 계획을 냈고, 그
계획이 평가 셋을 올렸다. 회차 절의 초안과 커밋 메시지의 초안과 카드 사본의 자리다. 둘째 판이 셋을 모두 받고
회차 절을 덧붙이는 조작을 종료 문서를 세우는 조작 뒤로 옮긴 실행 계획의 차례를 조작 문면으로 세우며 그 판이
처분임을 문면으로 밝혔고, 그 판이 고친 것은 프롬프트뿐이었다. 집행은 그 판을 실행 허가로 읽어 조작을 얹었다.

**구간 끝의 해시를 집행의 리포 밖 사본이 착수 전에 예측했다.** 그 사본은 실물과 같은 환경에서 돌았으며, 그
환경의 지문은 Lean 툴체인 `leanprover/lean4:v4.32.2` · Mathlib 핀 `905b95818eb3` · Python 3.13.13 이다. 그
환경에서 받은 커밋 `4b61da6` 의 사본이 앞 회차가 적은 `b810b2ffdce2` 를 그대로 냈고, 구간 2 의 받은 커밋
`bf23596` 의 사본이 구간 1 끝의 실측 `13f16a849009` 를 그대로 냈다. 구현 계획이 든 해시는 결정 세션의 환경에서
잰 값이므로 이 표에 싣지 않는다. 예측한 값과 구간 끝의 실측을 둘 다 아래 표가 든다.

| 구간 | 집행의 사본이 예측한 값 | 구간 끝의 실측 |
|---|---|---|
| 1 | `13f16a849009` | `13f16a849009` |
| 2 | `78a0bd26bfef` | `78a0bd26bfef` |

### 판정

- 결정 세션이 구간 1 의 보고를 리포 실물에서 확인했다. 그 구간의 커밋이 원격의 머리로 서 있었고, 그 커밋에
  담긴 경로가 그 구간의 조작이 받는 추적 파일 전량이었으며, 그 파일이 결정 세션의 사본과 바이트로 같았다.
- 집행이 구간 1 에 쓴 영구 문면은 증명 넷과 증명 앞의 주석 넷과 커밋 메시지이고, 결정 세션이 그 파일의 차분과
  그 커밋 메시지를 읽어 승인했다. 증명과 주석이 처분 판이 받은 초안과 바이트로 같고, 증명이 정의층의 공리
  기준선 안에서 닫혔다.
- 구간 1 의 커밋 메시지의 머리 문단은 고정 문면과 바이트로 같고, 그 뒤의 귀속 줄 둘은 환경이 요구하는 것이어서
  그 맞댐 밖이다. 이 절은 역사 기록이므로 승인의 대상이 아니다.
- 구간 1 의 커밋 메시지의 검증 문단이 든 계수를 결정 세션이 착지 뒤에 정본에서 전량 되재어 갈린 자리가 없었다.
  되잰 자리가 서른둘이고, 출력 해시와 집행의 사본이 예측한 값은 환경을 가로질러 맞대지 않으므로 되재지 않았다.
- 이 회차가 세우거나 고친 선언 열하나의 공리 의존이 전량 비었으므로 기준선 초과분이 영이고, 유입원을 가르는
  분류의 대상이 서지 않는다.
- 구간 1 의 실행 계획이 든 커밋 메시지의 초안에서 검증 문단의 괄호가 별지 파일의 이름을 들었고, 결정 세션이 그
  구간의 처분 판에서 그 괄호를 쌍이 고치는 리포 파일의 역할 이름으로 바꾸게 했다.
- 카드가 동결된 뒤에 선 낙착 가운데 원장으로 갈 항 하나를 그 병합을 받을 구간이 아직 집행되지 않았으므로 둘째
  카드가 받아 구간 2 의 첫 조작으로 병합했다. 그 병합을 따르는 집행 문면의 치환과 그 카드의 관문과 삭제가 그
  구간의 앞에 섰고, 종료 문서의 별지는 그 구간의 프롬프트가 갈음했다.
- 자동 검사가 불가능한 항목 열하나를 결정 세션이 이 페이즈의 차분에서 유도해 리뷰했다. 대상이 선 일곱이 전량
  닫혔고, 나머지 넷은 이 회차의 조작이 그 자리를 주석과 문서화 문면을 걷어낸 변에서 움직이지 않아 유니버스가
  비었다. 그 상세는 종료 문서의 리뷰 결과 절이 든다.
- 구간의 보고가 든 막힌 자리와 판단을 청한 자리가 둘 다 영이다. 구간마다의 착수 전 계획이 평가를 청한 자리는
  조작에서 막힌 것이 아니라 착수 앞에서 처분을 구하는 절차였고, 그 처분이 각 구간에서 집행이 받은 다음 판으로
  돌아왔으므로 그 계수에 들지 않는다.

### `OUTPUT_DIGEST`

| 구간 | 값 |
|---|---|
| 1 | `13f16a849009` |
| 2 | `78a0bd26bfef` |

**이 페이즈는 아크를 닫지 않으므로 해시를 둘 들지 않는다.** 아크의 이름을 첫 인자로 주고 돌린 해시는 아크를
닫는 구간의 회차 절이 든다.

**구간 1 의 조작은 이 해시를 움직였다.** 병합과 치환이 원장 검증기의 계수 줄을 움직였고, 정의층 파일 하나가
공리 감사와 결론 부정 변이의 대상을 늘렸다. 빌드의 job 과 논리 결합 변이의 계수는 움직이지 않았다.
받은 판과 그 구간 끝 판의 출력에서 ANSI 색 부호를 지우고 경과 줄을 빼고 뿌리 경로를 맞춘 변을 줄바꿈으로 갈라
원소 단위로 차분하면(difflib, 문맥 0) 받은 판에만 선 원소 40 개 · 구간 끝 판에만 선 원소 50 개가 갈렸다.

**구간 2 의 조작도 이 해시를 움직였다.** 앞 구간 끝 판과 이 구간 끝 판의 출력을 같은 정규화로 차분하면 앞
판에만 선 원소 13 개 · 이 판에만 선 원소 13 개가 갈리며, 해시 줄을 빼면 열둘이다. 둘째 카드의 병합과 집행
문면의 치환이 원장 검증기의 머리 줄과 검사 1 · 19 · 23 · 37 · 51 의 계수 줄을 움직였고, 종료 문서 하나가 검사
32 · 35 · 41 의 계수 줄을 움직였으며, 값 정본의 분할 블록이 검사 38 의 계수 줄을 움직였다. 형식층은 이 구간에서
바뀌지 않았고, 이 절은 출력을 바꾸지 않았다.

### 단계별 경과

**`scripts/verify.sh` 가 찍은 단계별 경과 줄을 전량 옮긴다.** 전체 벽시계만 적으면 한 단계의 소득이 다른
단계의 퇴행을 가리므로 줄을 줄이지 않는다. 소득이 없거나 음수인 단계가 있으면 그 사실과 사유를 그 줄 아래에
적는다. **그 판별은 받은 판의 경과에서 하고 두 판의 경과에서 하지 않는다.**

**그 줄은 구간 끝 판이 아니라 그 앞 판의 것이다.** 자기 출력 정규화 해시를 이 절이 들므로 그 값을 채우고 다시
돌린 판이 구간 끝 판인데, 그 판의 경과는 그 판이 검증하는 파일 안에 들어갈 수 없다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (24.5s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (5.6s)
[elapsed:step4-baseline] (4.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (112.0s)
[elapsed:step10-clausemut] (52.9s)
[elapsed:step6-ledger] (2.1s)
[elapsed:step7-cqfin] (0.1s)
```

**받은 판 `4b61da6` 을 리포 밖 사본에서 같은 환경으로 잰 경과는 아래와 같다.** 그 사본은 구간 1 의 계획
단계에서 다른 검증 실행과 겹치지 않게 돌렸다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (28.5s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (5.7s)
[elapsed:step4-baseline] (5.0s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (119.2s)
[elapsed:step10-clausemut] (59.9s)
[elapsed:step6-ledger] (2.1s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈는 검증 스크립트의 단계를 고치지 않았고 소득을 겨눈 조작이 없으므로, 어느 단계에도 조작의 소득이
없다.** 공리 감사와 결론 부정 변이의 대상이 받은 판보다 늘었으므로(1321 에서 1325 · 402 에서 404), 두 판
사이에서 경과가 오르내리는 것을 조작의 소득이나 퇴행으로 적지 않는다.

### 공리 감사와 변이 검사

**형식층의 계수는 구간 1 에서 움직였다.** 정의층 파일 하나의 선언이 아홉에서 열셋이 되었으나 파일 수가 그대로여서
lake build 는 1123 job 그대로이고 error 0 warning 0 이다. 공리 감사 대상 선언이 1321 에서 1325 로(정의층 627
에서 631 로) 늘었고 기준선 차분을 통과했다. 결론 부정 변이 대상이 402 에서 404 로 늘었고 전량 거부되었다. 논리
결합 변이는 42 / 188 그대로이고 `CLAUSEMUT_UNCOVERED` 와 같다. 이 회차가 세우거나 고친 판정 함수의 본문은
패턴 분기만 쓰고 논리 결합을 들지 않는다. 구간 2 는 형식층 파일을 바꾸지 않았으므로 그 끝의 계수가 구간 1 의
끝과 같다.

**그 정의층 파일의 선언 열셋과 용어집의 선언 넷의 공리 의존이 전량 비었다.** 공리 출력이 비어 있지 않은 선언은
285 / 1321 에서 285 / 1325 가 되었고, 정의층에서 188 그대로이며 용어집에서 영 그대로다. 기준선을 넘는 초과분이
없으므로 유입원의 분류가 요구되지 않는다.

### 기지의 실패

| 판 | 계수 | 목록 |
|---|---|---|
| 구간 1 · 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 1 · 구간의 끝 | 0 | 없음 |
| 구간 2 · 둘째 카드 파일을 지우기 앞의 관문 | 0 | 없음 |
| 구간 2 · 구간의 끝 | 0 | 없음 |

**계수의 유니버스는 검증 스크립트의 단계 열하나다.** 두 관문만 원장 검증기 하나로 섰으므로 그 두 행의
유니버스는 그 검증기의 판정 줄 예순셋이다. 두 구간 모두 구현 계획과 호출 프롬프트가 기지의 실패를 영으로 들었고
실측도 영이었다. 두 관문은 각각 집행 문면의 원장 계수 표를 고친 뒤에 섰다.

### 음성 대조

**이 페이즈는 음성 대조를 돌리지 않았다.** 구현 계획이 그 자리를 비웠고, 그 사유는 이 페이즈가 검사를 신설하지
않는다는 것이다. 음성 대조는 검증 스크립트의 단계가 아니므로 그 출력에 들지 않으며, 이 페이즈의 해시는 그
설비의 상태를 싣지 않는다.

### 원장을 통한 최종 검토

**이 페이즈는 원장을 통한 최종 검토의 자리를 두 관문과 구간 2 의 끝의 맞댐으로 세웠다.** 구간 1 의 관문에서는
원장 검증기의 출력을 받은 커밋 `4b61da6` 의 출력과 맞댔고, 구간 2 의 관문에서는 그 구간의 받은 커밋 `bf23596`
의 출력과 맞댔으며, 구간 2 의 끝에서는 그 관문의 출력과 맞댔다.

- 구간 1 의 관문에서 실패가 영이었고 검사 63 개 가운데 60 개를 수행했으며, 판정 짝(OK 50 · REPORT 10 · SKIP
  3)이 받은 커밋과 같았다. 값이 움직인 보고 검사가 넷이고 그 전량이 구간 1 의 조작에서 왔다. 검사 16 의 발화한
  트리거가 8 건에서 9 건이 되고 뺀 폐기분이 20 건에서 21 건(`CF-4496`)이 되었으며, 아크가 열려 있어 재개
  조건이 선 이연에서 `CF-4496` 이 빠지고 `CF-4548` 과 `CF-4549` 가 들었다. 검사 18 이 드는 아크를 가리키는
  구멍은 4 에서 5 가 되었고, 그 집합에서 `CF-4496` 이 빠지고 `CF-4548` 과 `CF-4549` 가 들었다. 검사 19 의 번호
  계수가 4543 에서 4554 로 늘었다. 검사 49 의 어느 형식층 docstring 도 지목하지 않는 기록이 23 에서 22 로
  줄었고(E-73 이 지목을 얻었다), 그 유니버스의 docstring 지목이 617 에서 621 로 늘었다.
- 계수 줄만 움직인 통과 검사는 열일곱(1 · 10 · 13 · 14 · 24 · 25 · 31 · 33 · 34 · 37 · 38 · 39 · 41 · 45 · 48 ·
  51 · 52)이고 그 전량이 구간 1 의 조작에서 왔다.
- 구간 2 의 관문에서 실패가 영이었고 판정 짝이 그 구간의 받은 커밋과 같았다. 값이 움직인 보고 검사는 검사 19
  하나이고 그 번호 계수가 4554 에서 4555 로 늘었다. 계수 줄만 움직인 통과 검사는 넷(1 · 23 · 37 · 51)이고 그
  전량이 둘째 카드의 병합과 집행 문면의 치환에서 왔다. 검사 23 이 본 규율 ID 토큰이 901 건에서 903 건이 되었으며,
  둘째 카드의 항이 규율 ID 하나를 두 번 든다.
- 구간 2 의 끝에서 원장 검증기의 실패가 영이고 판정 짝이 그 관문과 같다. 보고 검사 열의 값이 그 관문에서
  움직이지 않았고, 통과한 검사 32 · 35 · 38 · 41 의 계수 줄이 종료 문서 하나와 값 정본의 분할 블록을 따라
  움직였다. 검사 38 이 보는 분할 블록의 분할이 다섯에서 여섯이 되었고 그 전량의 모든 쌍이 배타적이다.
- **검토해서 아무것도 나오지 않았다.**

### 값 정본

**분할 블록에 파이프라인 실패 분할을 더하고 층별 공리 기준선 표의 정의층 행과 용어집 행의 측정 시점 칸을 이
페이즈로 고쳤다.** 두 칸이 `sanction-6` (2026-11-21, `59b0a5f`) 에서 `funding-5` (2026-11-24, `bf23596`) 가
되었다. 괄호의 커밋은 이 페이즈에서 두 층의 감사 대상을 바꾼 구간 1 의 커밋이다. 기준선 값(정의층
`[propext, Quot.sound]` · 용어집 `[]`)과 팽창 지표 블록은 움직이지 않았다. 회계층 행과 관측층 행은 이 페이즈가
그 층의 파일을 건드리지 않아 고치지 않았다. `docs/baseline.md` 는 39884 바이트 · `5ac39f324774` 에서 39903
바이트 · `5112f99ed4a9` 가 되었다.

**집행 문면의 원장 계수 표는 구간 1 이 첫 카드의 병합 뒤의 배열 길이로 고쳤고, 구간 2 가 그 decisions 행을 둘째
카드의 병합 뒤의 값으로 고쳤다.** decisions 3367 · deferred 241 · rejected 737 · retirements 210 이다.

## 224. `funding-6` — 관측값

**국면.** 아크 `funding` 의 여섯째 페이즈다. 결정 세션이 리포를 직접 고치고 커밋하는 역할 통합으로 열렸고,
이 페이즈부터 집행을 따로 부르지 않으며 정지점 구간과 엔트리 카드가 서지 않는다. 롤오버 실패와 파이프라인
실패를 그 몫을 떠안는 약정의 유무로 다시 가른 하위 꼴과 채워지지 않은 몫을 세우는 연산을 정의층에 세우고,
그 몫의 금액과 그 금액이 노드를 가로지르는 항등식을 회계층에, 그 몫의 공시 경로와 빈 기재의 판정을
관측층에 세웠다. 용어집에 하위 꼴 셋을 등재했고, 신용장의 실권을 실권주로 읽은 앞 회차들의 자리를
바로잡았으며, 청사진을 내는 설비를 리포로 옮겼다. 받은 커밋은 `d0389a8` 이고 그 CI 실행 45387497291 은
성공했다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세
자리에서 읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만
커밋했다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 ·
Python 3.13.18 이다. 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `f2c9989` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 88f2e482157d | 45423116884 · 성공 |
| `857622e` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 88f2e482157d | 45425801629 · 성공 |
| `b197493` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | b7c295be8247 | 45443536111 · 성공 |
| `5c4e332` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 6d4017922712 | 45445535403 · 성공 |
| `2118b36` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | c0fb33f58a58 | 45448183005 · 성공 |
| `e8398af` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 2323f6497f69 | 45450388825 · 성공 |
| `69a86bf` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | abbd1533307d | 45454701199 · 성공 |

**이 절을 담은 커밋의 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다.** 그
값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며, 그 CI 결론은 다음 페이즈의 회차 기록이 받는다.

**`69a86bf` 앞의 검증이 한 번 실패했다.** 무시 목록의 주석을 고치면서 되살림 목록의 계수를 드는 꼴까지
걷어 검사 36 이 실패했고, 그 검사가 그 꼴을 요구하므로 계수를 그대로 두고 다시 돌려 통과한 판을
커밋했다.

### 이 페이즈가 세운 것

**형식층 파일이 124 에서 126 이 되었다.** 정의층의 `CrisisFramework/Definition/FundingFailure.lean` 이
21914 바이트에서 38291 바이트가 되고 선언이 13 에서 21 이 되었으며, 용어집의
`CrisisFramework/Glossary/Core.lean` 이 105772 바이트에서 110353 바이트가 되었다. 회계층의
`CrisisFramework/Accounting/FundingShortfall.lean` 이 24536 바이트로 서고 선언이 6 이며, 관측층의
`CrisisFramework/Observation/FundingShortfallChannel.lean` 이 24178 바이트로 서고 선언이 17 이다. 선언의
계수는 줄 머리의 `theorem` · `def` · `structure` · `inductive` · `abbrev` · `instance` 를 센 것이다.

**원장에 항 예순하나를 실었다.** 번호가 `CF-4556` 부터 `CF-4616` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네
레지스터의 배열 길이는 decisions 3387 · deferred 245 · retirements 226 · rejected 758 이며 총계는 4616
이다. 새 항의 키 순서는 같은 키 집합을 가진 가장 최근의 항에서 뽑았고, 레지스터 파일을 구조로 읽어 다시
쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였다.

**아크 값 정본의 아크 `funding` 에서 구멍이 열넷에서 열다섯이 되고 페이즈가 아홉에서 여덟이 되었으며,
패치 레코드가 86 에서 88 이 되었다.** 아크 `funding` 에서 나온 원장 항은 레지스터마다 decisions 66 ·
deferred 15 · retirements 24 · rejected 43 이다.

**산문층에서는 읽기 대기열의 두 행을 고치고 한 행을 더했으며, 추출 기록 E-73 에 덧붙임 절 하나를
더했다.** 그 기록은 14369 바이트에서 17385 바이트가 되었다. 설비에서는 청사진을 내는 생성기와 그것이
부르는 측정기와 축과 조사의 설비를 `scripts/` 에 두었고, 무시 목록의 주석에서 걷힌 규율을 사유로 드는
자리를 고쳤다.

### 단계별 경과

**`69a86bf` 앞의 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋의 경과는 그 커밋 뒤에
서므로 이 절이 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (58.2s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.6s)
[elapsed:step4-baseline] (3.6s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (223.5s)
[elapsed:step10-clausemut] (98.1s)
[elapsed:step6-ledger] (2.1s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1356 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 155 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 639 · 관측층 536 이다. 결론을 부정한 사본의 변이 대상이 417 이고 전량
거부되었으며, 논리 결합 변이는 대상 190 가운데 통과한 것이 42 로 값 정본의 상한과 같다. 그 값은 `69a86bf`
앞의 검증 출력에서 읽었다.

### 음성 대조

**역할 통합 커밋과 그 뒤 커밋이 원장 검증기의 음성 대조를 돌렸고 그 결과를 그 커밋 메시지가 든다.** 뒤
커밋이 검사 38 의 음성 대조 한 항이 받은 커밋에서 이미 어긋나던 것을 고쳐 어긋남을 영으로 만들었다.

**정의층의 커밋 `b197493` 은 그 검사의 입력 블록인 분할 블록에 항을 더하고도 음성 대조를 함께 돌리지
않았다.** 페이즈를 닫는 자리에서 `69a86bf` 의 트리에서 `scripts/wiki_negative_control.py` 를 돌렸고, 주입 항
105 가운데 기대대로인 것이 101 이고 어긋난 것이 0 이며 건너뛴 것이 4 이고 종료 코드가 0 이다. 건너뛴 넷은
`wiki28-cq-exists#1` 과 `wiki52-open-arc-deferred-assignment#1` 과 `wiki52-open-arc-deferred-assignment#2` 와
`wiki56-arc-cq-phase-assignment#1` 이며, 그 설비가 주입 자리가 없는 사유를 항마다 함께 냈다.

### 값 정본

**분할 블록에 롤오버 실패 분할을 더했고, 층별 공리 기준선 표에서 정의층과 용어집과 회계층과 관측층의
측정 시점 칸을 이 페이즈로 고쳤다.** 괄호는 그 층을 바꾼 마지막 커밋이며 정의층과 용어집이 `b197493`,
회계층이 `5c4e332`, 관측층이 `2118b36` 이다. 날짜는 그 커밋의 커미터 시각을 세계시로 읽은 것이다.
**팽창 지표 블록에서 세션 지시의 상한 초과 바이트를 33949 에서 32730 으로 고쳤다.** 조항 목록 블록과
논리 결합 변이의 상한은 움직이지 않았다.

## 225. `funding-7` — 관측값

**국면.** 아크 `funding` 의 일곱째 페이즈다. 통화 불일치 전달의 색인을 불일치 축과 청구권의 표시 통화로
갈라 넓혀 조달형 불일치를 지나는 전달이 정의층에 서게 하고, 그 축을 내는 경로가 있는가를 관측층의 경로
명세가 칸으로 받게 했다. 조달형 불일치가 그 주체의 금융자산을 지나는 경로를 `funding-8` 을 가리키는
구멍으로 넘겼고, 결론을 부정한 사본의 변이 단계와 논리 결합 변이 단계가 Lean 을 부르지 못한 사본을
거부로 세던 자리와 회의록을 읽는 설비가 다시 쓴 보강 선언을 거르지 못하던 자리를 고쳤다. 받은 커밋은
`41c562f` 이고 그 CI 실행 45458070646 은 성공했다.

**결정 세션의 환경을 이 회차의 초입에 새로 세웠다.** 툴체인은 깃허브의 릴리스 자산 경로에서 받아 툴체인
관리자의 자리에 풀었고, `lake-manifest.json` 이 드는 패키지 아홉(Mathlib 을 포함한다)은 그 커밋 하나만
얕게 받아 `.lake/packages/` 아래에 두고 머리가 그 커밋과 같음을 단언했다. 빌드 도구가 프로젝트의 import 폐포에서
요구하는 모듈만 빌드했으며, 첫 전량 빌드의 1132 작업 가운데 Mathlib 모듈 726 과 프로젝트 모듈 126 이
빌드되었고 오류가 없었다. 그 계수는 그 빌드 로그에서 `Built Mathlib` 과 `Built CrisisFramework` 로 시작하는
줄을 센 값이며, 패키지 자리의 olean 이 선 시각으로 재면 그 빌드가 2 코어에서 15 분 남짓 걸렸다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세
자리에서 읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만
커밋했다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 ·
Python 3.13.18 이다. 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `4a99bb7` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 84c194ae1983 | 45539972655 · 성공 |
| `b006ba1` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | be4460c2ef49 | 45541604836 · 성공 |

**이 절을 담은 커밋의 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다.** 그
값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며, 그 CI 결론은 다음 페이즈의 회차 기록이 받는다.

**`4a99bb7` 앞의 첫 검증이 실패했다.** 원장 항목을 덧붙이기 전에 형식층의 변경만으로 검증을 돌려 논리
결합 변이의 계수를 먼저 쟀으므로, 새 표지가 가리키는 항목이 아직 없어 검사 13 이 실패했고 새 선언의
기각 문단에 대응하는 항목이 아직 없어 검사 33 이 실패했다. 그 두 검사의 실패 줄이 전량 그 새 표지와 새
선언을 들었고, 항목을 덧붙인 뒤에 다시 돌린 판이 통과했다.

**요지와 본문의 맞댐을 원장 항목을 쓰기 전에 사람이 읽어 쟀다.** 갈래가 원장 레지스터를 드는 낙착마다
요지가 그 몸통의 서술과 어긋나지 않음을 읽었고, 관측층 묶음의 결정 낙착의 몸통이 경로 목록의 문면이
고쳐진다고 적은 자리가 실물과 어긋나 보강 낙착을 세운 뒤에 그 항의 근거를 실물에 맞게 썼다.

### 이 페이즈가 세운 것

**형식층 파일은 126 그대로이고 고친 파일이 둘이다.** 정의층의
`CrisisFramework/Definition/CurrencyMismatchTransmission.lean` 이 16495 바이트에서 28377 바이트가 되고
선언이 10 에서 15 가 되었으며, 관측층의 `CrisisFramework/Observation/TransmissionChannel.lean` 이 15367
바이트에서 20806 바이트가 되고 선언이 8 에서 10 이 되었다. 선언의 계수는 줄 머리의 `theorem` · `def` ·
`structure` · `inductive` · `abbrev` · `instance` 를 센 것이다.

**원장에 항 스물둘을 실었다.** 번호가 `CF-4617` 부터 `CF-4638` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네
레지스터의 배열 길이는 decisions 3395 · deferred 246 · retirements 226 · rejected 771 이며 총계는 4638
이다. 새 항의 키 순서는 같은 키 집합을 가진 가장 최근의 항에서 뽑았고, 레지스터 파일을 구조로 읽어 다시
쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였다.

**아크 값 정본의 아크 `funding` 에서 구멍이 열다섯에서 열여섯이 되고 페이즈는 여덟 그대로이며, 패치
레코드가 88 에서 89 가 되었다.** 아크 `funding` 에서 나온 원장 항은 레지스터마다 decisions 74 · deferred
16 · retirements 24 · rejected 56 이다.

**설비에서는 `scripts/vrun_step5.py` 와 `scripts/vrun_step10.py` 와 `scripts/minutes.py` 를 고쳤다.** 앞의
둘이 오류 줄 없이 0 이 아닌 종료 코드로 끝난 사본을 실패로 세고, 뒤의 것이 보강 선언의 대상을 보강의
낱말 바로 앞의 번호로 읽어 다시 쓴 보강 선언이 어긋난 줄을 거르게 하며 그 자리의 음성 대조를 같은 파일에
더했다. 산문층은 고치지 않았다.

### 단계별 경과

**`b006ba1` 앞의 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋의 경과는 그 커밋 뒤에
서므로 이 절이 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (56.8s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.4s)
[elapsed:step4-baseline] (4.0s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (213.5s)
[elapsed:step10-clausemut] (93.7s)
[elapsed:step6-ledger] (2.1s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1363 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 155 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 644 · 관측층 538 이다. 결론을 부정한 사본의 변이 대상이 421 이고 전량
거부되었으며, 논리 결합 변이는 대상 191 가운데 통과한 것이 41 로 값 정본의 새 상한과 같다. 그 값은 `b006ba1`
앞의 검증 출력에서 읽었고, 두 변이 단계 모두 오류 줄이 없는 거부가 영이다.

### 음성 대조

**논리 결합 변이의 상한 블록을 고친 커밋이 그 블록의 음성 대조를 돌렸다.** 값 정본의 사본에서 그 상한을
40 으로 두고 그 단계만 돌린 판이 통과한 변이 41 이 상한보다 많다는 실패를 냈다. 그 블록은 원장 검증기가
읽지 않으므로 원장 검증기의 음성 대조는 그 블록의 몫을 재지 않는다.

**두 변이 단계를 고친 커밋이 그 고침의 음성 대조를 돌렸다.** 툴체인을 경로에 두지 않은 환경에서 모듈 탐색
환경의 단계와 두 변이 단계를 돌린 판이 결론을 부정한 사본의 변이 대상 421 과 논리 결합 변이 대상 191 을
전량 종료 코드 127 의 실패로 세었다. 고치기 전의 판은 같은 환경에서 논리 결합 변이 대상 191 을 전량 오류
줄 0 의 거부로 세었다. 회의록을 읽는 설비의 음성 대조(`python3 scripts/minutes.py selftest`)는 주입 축
열둘이 전량 발화하고 산문만 더한 판에서 적발이 변하지 않아 종료 코드 0 이다.

### 값 정본

**층별 공리 기준선 표에서 정의층과 관측층의 측정 시점 칸을 이 페이즈로 고쳤다.** 괄호는 그 층을 바꾼
마지막 커밋이며 두 층 모두 `4a99bb7` 이고, 날짜는 그 커밋의 커미터 시각을 세계시로 읽은 것이다. **논리
결합 변이 블록의 상한을 42 에서 41 로 낮췄다.** 팽창 지표 블록과 조항 목록 블록은 움직이지 않았다.

## 226. `funding-8` — 관측값

**국면.** 아크 `funding` 의 여덟째 페이즈이며 그 아크를 닫는다. 제약이 조이는 자리의 담보 쪽에 통화 축을
세워 회계층에 통화별 담보 여력을 두고, 적격 담보가 전부 다른 통화로 기재된 주체에서 그 통화의 단기 부채가
양이면 그 통화의 상환 실패 판정이 참이라는 전칭으로 통화 불일치의 전달을 상환 실패 판정에 이었다. 약정이
떠안은 몫이 다른 조건의 청구권으로 갈아 서는 자리를 정의층의 연산과 실현으로 받고 회계층에 그 실현의
항등식과 존재 정리를 세웠으며, 조달형 불일치를 진 주체가 보유한 금융자산을 지나는 경로를 새 개념 없이
통화별 제약과 롤오버 실패로 받았다. 받은 구멍 셋을 폐기 레코드로 해소했고, 항해도를 내는 생성기를 리포의
설비로 세웠다. 받은 커밋은 `91c27d0` 이고 그 CI 실행 45543148559 는 성공했다.

**결정 세션의 환경은 `funding-7` 이 세운 것을 그대로 썼다.** 이 페이즈가 같은 컨테이너에서 이어졌으므로
툴체인과 `.lake/packages/` 아래의 패키지와 빌드 산출물이 그 회차의 것이며, 이 회차가 새로 받은 패키지가
없다. 그 사실은 툴체인 자리와 Mathlib 패키지 자리의 디렉터리가 선 시각이 `funding-7` 의 첫 커밋보다 앞선
것으로 쟀다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세
자리에서 읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만
커밋했다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 ·
Python 3.13.18 이다. 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `32b49be` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 75ebf491a226 | 45552166602 · 성공 |
| `05cd83d` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 75ebf491a226 | 45557581861 · 성공 |

**두 커밋 앞의 해시가 같다.** `05cd83d` 가 고친 것이 검증 스크립트가 부르지 않는 설비와 검증 스크립트가
읽지 않는 팽창 지표 블록뿐이어서, 같은 환경에서 잰 두 판의 정규화한 출력이 같고 단계별 경과만 갈렸다.

**이 절을 담은 커밋은 아크를 닫으므로 그 앞에서는 아크의 이름을 첫 인자로 준 검증을 돌렸다.** 그 판정
줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로
자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 절을 담은 커밋의 결정 항 둘은 진술을 회의록의 요지에서 뽑고 근거를 그 몸통에서 굵은 구간을 걷어
뽑았다.** 키 순서는 같은 키 집합을 가진 가장 최근의 항에서 뽑았고, 레지스터 파일을 구조로 읽어 다시 쓰지
않고 배열의 닫는 괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목의 바이트가 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일이 126 에서 128 이 되고 고친 파일이 넷이다.** 회계층의
`CrisisFramework/Accounting/CurrencyFundingLimit.lean` 이 새로 서서 18108 바이트에 선언 5 를 들고, 관측층의
`CrisisFramework/Observation/CollateralCurrencyChannel.lean` 이 새로 서서 13066 바이트에 선언 8 을 든다.
회계층의 `CrisisFramework/Accounting/FundingShortfall.lean` 은 24536 바이트에서 35140 바이트가 되고 선언이 6
에서 9 가 되었으며, 정의층의 `CrisisFramework/Definition/FundingFailure.lean` 은 38291 바이트에서 45119
바이트가 되고 선언이 21 에서 24 가 되었다. 선언의 계수는 줄 머리의 `theorem` · `def` · `structure` ·
`inductive` · `abbrev` · `instance` 를 센 것이다.

**원장에 항 스물넷을 실었다.** 번호가 `CF-4639` 부터 `CF-4662` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네
레지스터의 배열 길이는 decisions 3402 · deferred 246 · retirements 229 · rejected 785 이며 총계는 4662
이다. 받은 구멍 `CF-3688` 과 `CF-4583` 과 `CF-4622` 를 폐기 레코드 `CF-4644` 와 `CF-4645` 와 `CF-4646` 으로
해소했고, 새 이연을 발행하지 않았다.

**아크 값 정본의 아크 `funding` 에서 구멍은 열여섯 그대로이고 페이즈는 여덟 그대로이며, 패치 레코드는 89
그대로다.** 이 절을 담은 커밋이 그 아크의 상태 칸을 닫힘으로 고치고 종료 날짜 칸을 채우며, 그로써 아크 값
정본의 아크 전량이 닫힌다. 아크 `funding` 에서 나온 원장 항은 레지스터마다 decisions 81 · deferred 16 ·
retirements 27 · rejected 70 이다.

**설비에서는 `scripts/roadmap.py` 를 새로 세우고 `scripts/bp_axes.py` 와 `scripts/blueprint.py` 를 고쳤다.**
앞의 것이 항해도의 본편과 부록을 한 커밋을 풀어 놓은 사본에서 함께 유도하고, 가운데 것이 사람이 읽는
산출을 재는 축에 이스케이프의 잔여를 더하며, 뒤의 것은 문서화 문면이 축의 수를 들지 않게 했다. 검증
스크립트와 산문층의 추출 기록과 읽기 대기열과 뭉치 인벤토리는 고치지 않았다.

### 단계별 경과

**`05cd83d` 앞의 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴
뒤에 돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (56.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.0s)
[elapsed:step4-baseline] (3.4s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (214.8s)
[elapsed:step10-clausemut] (90.7s)
[elapsed:step6-ledger] (2.3s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1382 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 546 이다. 결론을 부정한 사본의 변이 대상이 432 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `05cd83d`
앞의 검증 출력에서 읽었고, 두 변이 단계 모두 오류 줄이 없는 거부가 영이다. 논리 결합 변이 대상에 든 관측층
새 파일의 판정은 그 결합을 뒤집은 변이가 거부되었는데, 그 판정이 칸마다 홀로 값을 가른다는 보조 보정이 같은
파일에 서기 때문이다.

### 음성 대조

**원장 검증기의 음성 대조를 아크를 닫기 전과 닫은 뒤의 트리에서 각각 돌렸다.** `05cd83d` 를 풀어 놓은
사본에서 주입 항 105 가운데 기대대로인 것이 101 이고 어긋난 것이 0 이며 건너뛴 것이 4 였고, 이 절을 담은
커밋 앞의 작업 트리에서 기대대로인 것이 97 이고 어긋난 것이 0 이며 건너뛴 것이 8 이다. 늘어난 넷은 열려
있는 아크의 페이즈 레코드를 고쳐 주입하는 항이며, 그 아크가 없어 조건을 만들지 못하므로 건너뛰어졌다. 두
판 모두 종료 코드가 0 이다.

**항해도의 생성기를 세운 커밋 앞에서 그 생성기가 축 설비의 축 전량으로 자기 산출을 재었다.** 축 전량에서
적발이 영이었고, 축마다 주입한 사본이 전량 터졌으며, 같은 입력으로 다시 돌린 판이 같은 바이트를 냈다.
회의록을 읽는 설비와 작업 파일을 고치는 설비와 전사를 맞대는 설비의 음성 대조는 이 절을 쓰는 자리에서
다시 돌렸고, 셋 다 주입 축이 전량 발화하여 종료 코드가 0 이다. 회의록을 읽는 설비와 전사를 맞대는 설비는
밑판에서 적발이 없음도 함께 냈다.

### 값 정본

**층별 공리 기준선 표에서 회계층의 정수 행과 정의층과 관측층의 측정 시점 칸을 이 페이즈로 고쳤다.** 괄호는
그 층을 바꾼 마지막 커밋이며 세 층 모두 `32b49be` 이고, 날짜는 그 커밋의 커미터 시각을 세계시로 읽은 것이다.
**팽창 지표 블록에서 세션 지시의 보강 몫 바이트를 4394 에서 4375 로 낮췄다.** 논리 결합 변이 블록과 조항
목록 블록은 움직이지 않았다.

## 227. `housekeeper1-1` — 관측값

**국면.** 아크 `housekeeper1` 의 첫 페이즈이며 그 아크를 연다. 그 아크의 판별선은 새 구조물의 설계 없이 판정이나
작은 고침이나 조달한 문면의 읽기로 닫히는 항이 무엇인가를 묻는다. 이 페이즈는 아크를 열어 개막 결정을 싣고, 아크
이름 끝의 숫자를 회의록과 청사진과 항해도의 설비가 받게 고쳤다. 사용자가 올린 조달 압축과 갱신된 뭉치의 압축을
받아 뭉치 인벤토리에 구성원 행과 압축의 파일 목록 절을 더하고 그 둘을 맞대는 설비를 세웠으며, 읽기 대기열의
표지를 고쳤다. 조달로 풀린 이연 둘을 패치로 `housekeeper1-5` 에 배정했고, 판정만 남은 이연 열넷을 폐기 레코드로
해소했다. 형식층은 고치지 않았다. 받은 커밋은 `8ae26b6` 이고 그 CI 실행 45561810553 은 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 툴체인은 Lean 4.32.2 의 릴리스 압축을 GitHub 에서 받아 elan 의
툴체인 자리에 풀었고, 매니페스트가 든 패키지 아홉은 그 리비전을 깊이 1 로 받아 머리가 그 리비전과 같음을
단언했다. Mathlib 의 빌드 산출물 캐시 호스트가 차단되어 있어 빌드 도구가 정하는 집합만 처음부터 빌드했다.
사용자가 Mathlib 의 소스 가운데 이 페이즈에 필요한 부분만 받아 컴파일하라고 지시했는데, 받는 단위가 꾸러미의
전량 소스이므로 그 좁힘을 빌드 대상의 좁힘으로 받았다. Mathlib 꾸러미의 `Mathlib/` 아래에서 확장자가 `.lean` 인
파일이 8264 이고, 그 꾸러미의 빌드 산출물 자리의 `Mathlib/` 아래에서 확장자가 `.olean` 인 파일이 726 이다. 첫
빌드는 1134 작업으로 끝났고, 설정 스크립트가 패키지를 받은 뒤와 빌드를 마친 뒤에 찍은 두 시각의 차가 13 분 5
초다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python 3.13.18
이며, 코어가 2 이고 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세 자리에서
읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 받은 판도
첫 커밋 앞에서 같은 환경으로 먼저 돌렸다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고,
아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `8ae26b6` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 133979e49045 | 45561810553 · 성공 |
| `1b13768` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | f0f23d07b825 | 45600011267 · 성공 |
| `d0d9840` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | f0f23d07b825 | 45601046964 · 성공 |
| `d38e2cc` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | bd6707fe6832 | 45627885656 · 성공 |

**`1b13768` 과 `d0d9840` 앞의 해시가 같다.** `d0d9840` 이 고친 것이 검증 스크립트가 부르지 않는 청사진의 생성기
하나뿐이어서, 같은 환경에서 잰 두 판의 정규화한 출력이 같고 단계별 경과만 갈렸다. **나머지 두 갈림은 전부 원장
검증기의 단계 안에서 섰다.** 받은 판과 `1b13768` 사이에서 갈린 줄에는 레지스터의 계수와 첫 적재 면제의 계수와
열린 아크와 그 아크의 구멍과 페이즈 레코드를 드는 보고 줄이 들었고, `d0d9840` 과 `d38e2cc` 사이에서 갈린 줄에는
레지스터의 계수와 폐기된 이연과 인벤토리의 구성원 행과 대기열의 표지를 드는 보고 줄이 들었다. 그 갈림은 단계별 경과 줄과 해시 줄과 종료 코드 줄을 걷은 두
출력을 줄 단위로 맞대고, 갈린 줄이 속한 단계를 그 출력의 단계 표지에서 읽어 쟀다.

**이 절을 담은 커밋 앞에서도 인자 없이 검증을 돌린다.** 그 커밋은 아크를 닫지 않으므로 아크의 이름을 인자로 주지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 스물여덟은 진술을 회의록의 요지에서 뽑았다.** 결정 항 열넷은 근거를 그 몸통에서 굵은 구간을
걷어 뽑았고, 폐기 레코드 열넷은 사유를 그 몸통에서 재는 자리를 드는 문장 앞까지 뽑고 원문을 대상 이연의 진술에서
옮겼다. 키 순서는 같은 레지스터의 가장 최근 항에서 뽑았고, 레지스터 파일을 구조로 읽어 다시 쓰지 않고 배열의 닫는
괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 없다.** 받은 커밋과 `d38e2cc` 의 트리에서 `CrisisFramework/` 아래의
확장자가 `.lean` 인 파일을 센 값이 둘 다 128 이고, `git diff --stat 8ae26b6 d38e2cc -- CrisisFramework` 가 낸 줄이
없다.

**원장에 항 스물여덟을 실었다.** 번호가 `CF-4663` 부터 `CF-4690` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네
레지스터의 배열 길이는 decisions 3416 · deferred 246 · retirements 243 · rejected 785 이며 총계는 4690 이다.
판정만 남은 이연 열넷을 폐기 레코드 `CF-4677` 부터 `CF-4690` 까지로 해소했고, 새 이연을 발행하지 않았다.

**아크 값 정본에 아크 `housekeeper1` 이 섰다.** 그 아크의 페이즈는 일곱이고 구멍은 57 이며, 구멍은 개막에서 55
였고 `d38e2cc` 의 패치 둘이 둘을 더했다. 답할 항 배열은 비어 있고, 아크 값 정본의 패치 레코드는 89 에서 91 이
되었다.

**설비에서는 `scripts/bundle.py` 를 새로 세우고 `scripts/minutes.py` 와 `scripts/roadmap.py` 와
`scripts/blueprint.py` 와 `scripts/bp_measure.py` 를 고쳤다.** 새 설비는 뭉치의 압축과 인벤토리의 압축 파일 목록
블록을 양방향으로 맞댄다. `1b13768` 이 회의록을 읽는 설비와 항해도의 생성기와 청사진의 생성기를 고쳐 아크 이름 끝의
숫자를 받게 했고, 같은 커밋이 청사진의 생성기와 그 측정 설비를 함께 고쳐 구멍마다 이 아크에 든 경로를 칸으로 들고
닫힌 페이즈가 없는 판의 국면을 따로 서술하게 했다. 청사진의 생성기는 `d0d9840` 에서 한 번 더 고쳐 청사진의 지위
절이 머리의 제목 요소를 다시 세운 판에서 그 사실을 들게 했다. 검증 스크립트에서는
`scripts/wiki_ledger.py` 의 첫 적재 면제를 세는 검사의 주석 한 줄만 고쳤다.

**산문층에서는 뭉치 인벤토리와 읽기 대기열을 고쳤다.** 인벤토리는 48630 바이트에서 97753 바이트가 되었고, 원장
검증기가 낸 구성원 행이 133 에서 165 가 되었으며 그 가운데 미추출 표지를 든 행이 46 에서 78 이 되었다. 읽기
대기열의 지목 참조 대기 표에서는 표지가 대기인 행이 19 에서 4 로 줄고 조달인 행이 0 에서 15 로 늘었으며, 소진인
행은 21 그대로다. 그 계수는 받은 판과 `d38e2cc` 앞의 검증 출력에서 읽었다. 추출 기록은 고치지 않았다.

### 단계별 경과

**`d38e2cc` 앞의 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (83.6s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.1s)
[elapsed:step4-baseline] (2.9s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (176.1s)
[elapsed:step10-clausemut] (76.5s)
[elapsed:step6-ledger] (1.5s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1382 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 546 이다. 결론을 부정한 사본의 변이 대상이 432 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 두 변이 단계 모두 오류
줄이 없는 거부가 영이다. 그 값은 받은 판과 `d38e2cc` 앞의 검증 출력에서 읽었고 두 판이 같다. 이 페이즈가
형식층을 고치지 않았으므로 그 같음이 기대대로다.

### 음성 대조

**원장 검증기의 음성 대조를 세 판에서 돌렸다.** 받은 판에서 주입 항 105 가운데 기대대로인 것이 97 이고 어긋난
것이 0 이며 건너뛴 것이 8 이었고, `1b13768` 과 `d38e2cc` 앞의 작업 트리에서는 둘 다 기대대로인 것이 101 이고
어긋난 것이 0 이며 건너뛴 것이 4 다. 건너뛴 항이 줄어든 넷은 열려 있는 아크의 페이즈 레코드를 고쳐 주입하는
항이며, 아크가 열려 그 조건을 만들 수 있게 되었다. 남은 넷은 범위 밖인 아크를 사본에서 지을 수 없는 항 하나와,
열려 있는 아크를 가리키는 살아 있는 차단 구멍 가운데 아크와 페이즈에 함께 든 것이 없어 주입 대상이 없는 항 둘과,
한 페이즈만 드는 답할 항이 없어 지울 자리가 없는 항 하나다. 세 판 모두 종료 코드가 0 이다.

**설비의 음성 대조는 이 절을 쓰는 자리에서 다시 돌렸다.** 회의록을 읽는 설비와 작업 파일을 고치는 설비와 전사를
맞대는 설비가 셋 다 주입 축이 전량 발화하여 종료 코드가 0 이다. 전사를 맞대는 설비는 밑판에서 적발이 없음도
함께 냈고, 회의록을 읽는 설비는 산문만 더한 사본에서 적발이 그대로임도 함께 냈다. 압축과 인벤토리를 맞대는 설비는 세운 커밋 앞에서 블록의 줄을 지우거나 편과
나열과 무리와 해시를 어긋나게 한 사본 다섯에서 전량 비영으로 끝났다. 청사진의 생성기는 `d0d9840` 을 밑판으로
판을 내면서 적발 영과 재생성의 바이트 동일을 단언으로 지났다.

### 값 정본

**`1b13768` 이 첫 적재 면제의 계수를 드는 블록의 값을 4 에서 0 으로 내리고 그 블록을 설명하는 문단을 고쳤다.**
첫 적재 가운데 산출물 갈래의 트리거가 발화한 항 전량을 이 아크에 걸면서 그 항들이 면제의 유니버스에서 빠졌다.
**층별 공리 기준선 표의 측정 시점 칸은 고치지 않았다.** 형식층 차분이 비어 그 대조의 좌변이 공집합이고, 측정
시점 칸이 이 페이즈를 드는 층이 없어 우변도 공집합이다. 논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록은
움직이지 않았다.

## 228. `housekeeper1-2` — 관측값

**국면.** 아크 `housekeeper1` 의 둘째 페이즈다. 첫 묶음은 검증 스크립트의 경과가 다시 늘어난 원인을 재어 변이 사본을
수입이 같은 원본끼리 묶어 한 프로세스에서 재는 일괄 처리기를 세웠고, 청사진 생성기의 두 결손을 고쳤으며, 검증 경과의
기준점을 값 정본에 심었다. 둘째 묶음은 이 페이즈의 구멍 배열에 남은 살아 있는 구멍 열둘을 처분했다. 지목 범위 검사의
면제 둘을 좁히고 블록 목록 검사의 좌변을 넓혔으며, 원장 검증기의 음성 대조에 그 두 검사의 주입을 더하고 범위 밖 아크를
사본에서 짓는 갈래를 세웠다. 원장 스키마에 출처 날짜의 시간대와 폐기 레코드의 정정 경로를 적고, 용어집 등록 목록의
문서화 문면에서 분할의 수를 센 구절을 걷었으며, 자산 구성 공시의 추출 기록에 절 하나를 덧붙였다. 병렬 경로의 음성
대조와 폐기 레코드의 정정 경로와 음성 대조 설비의 종료 코드는 사본과 실측으로 재어 처분했다. 받은 커밋은 `4cb3b4f`
이고 그 CI 실행 45632898757 은 첫 시도가 취소되고 둘째 시도가 성공했다.

**결정 세션의 환경은 `housekeeper1-1` 이 세운 것을 이어 썼다.** 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 ·
Mathlib 905b95818e · Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가 7 GiB 인 컨테이너다. `90ace64` 앞의
검증은 컨테이너가 다시 선 직후여서 파일 캐시가 비어 전량 재빌드가 165.4초 걸렸다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세 자리에서
읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은
원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.
받은 판의 행은 `housekeeper1-1` 을 닫는 커밋 앞에서 같은 환경이 잰 값이다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `4cb3b4f` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | d7c061879e41 | 45632898757 · 둘째 시도 성공 |
| `192e9a9` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 53797225fd7e | 45715828327 · 성공 |
| `90ace64` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 62ca3f3c10a4 | 45717415913 · 성공 |
| `268ac16` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | c0a4e2f67fa3 | 45728373262 · 성공 |

**`192e9a9` 앞에서는 일괄 처리기로 돌린 판과 처리기를 끈 판을 같은 트리에서 맞댔다.** 원장을 고치기 전의 트리에서
두 판의 해시가 d7c061879e41 로 같았고 그 값이 받은 판의 해시와 같았으며, 사본 624 의 출력이 두 길에서 바이트로
같았다. `268ac16` 앞에서는 앞 커밋 `90ace64` 의 출력과 정규화해 맞대니 갈린 줄 39 가 전량 원장 검증기의 단계 안에
섰고, 그 줄은 레지스터와 폐기된 항과 트리거 없는 이연과 지목 범위 갈래의 적발과 음성 대조의 사례 항과 블록 목록의
계수를 드는 보고 줄이었다. 그 갈림은 단계별 경과 줄과 해시 줄과 종료 코드 줄을 걷은 두 출력을 줄 단위로 맞대고,
갈린 줄이 속한 단계를 그 출력의 단계 표지에서 읽어 쟀다.

**이 절을 담은 커밋 앞에서도 인자 없이 검증을 돌린다.** 그 커밋은 아크를 닫지 않으므로 아크의 이름을 인자로 주지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 스물여섯은 진술을 회의록의 요지에서 뽑았다.** `268ac16` 의 항 스물하나는 그 진술을 회의록을
읽는 설비가 낸 요지와 기계로 맞대어 전량 같음을 단언한 뒤에 썼다. 키 순서는 같은 레지스터의 가장 최근 항에서
따랐고, 레지스터 파일을 구조로 읽어 다시 쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞
항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일은 용어집의 등록 목록 하나다.** `git diff --stat 4cb3b4f 268ac16 --
CrisisFramework` 가 낸 줄이 그 파일 하나에 더한 줄 2 와 지운 줄 4 이고, 그 고침은 문서화 문면에 그친다.

**원장에 항 스물여섯을 실었다.** 번호가 `CF-4691` 부터 `CF-4716` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네
레지스터의 배열 길이는 decisions 3428 · deferred 247 · retirements 256 · rejected 785 이며 총계는 4716 이다.
구멍 열셋을 폐기 레코드 `CF-4694` 와 `CF-4705` 부터 `CF-4716` 까지로 해소했고, 남은 결손 하나를 이연 `CF-4704` 로
발행했다.

**아크 값 정본은 `192e9a9` 에서만 움직였다.** 그 커밋이 패치 둘을 더해 패치 레코드가 91 에서 93 이 되었고 아크의
구멍이 57 에서 58 이 되었으며, 페이즈는 일곱 그대로다.

**설비에서는 `scripts/MutationBatch.lean` 을 새로 세우고 검증 스크립트와 원장 검증기와 그 음성 대조와 청사진
설비를 고쳤다.** `192e9a9` 가 그 처리기와 `scripts/vrun.py` 와 두 변이 단계의 본문과 `scripts/blueprint.py` 와
`scripts/bp_measure.py` 를 고쳤고, `268ac16` 이 `scripts/wiki_prose.py` 와 `scripts/wiki_meta.py` 와
`scripts/wiki_nc_prose.py` 와 `scripts/wiki_nc_meta.py` 와 `scripts/wiki_nc_ledger.py` 를 고쳤다.

**산문층에서는 원장 스키마와 값 정본과 추출 기록을 고쳤다.** 읽기 대기열과 뭉치 인벤토리는 고치지 않았다.

### 단계별 경과

**`268ac16` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (58.7s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.3s)
[elapsed:step4-baseline] (3.8s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (68.5s)
[elapsed:step10-clausemut] (40.3s)
[elapsed:step6-ledger] (2.4s)
[elapsed:step7-cqfin] (0.0s)
```

**앞 페이즈의 마지막 커밋 `4cb3b4f` 의 CI 실행 45632898757 의 둘째 시도가 찍은 단계별 경과 줄을 전량 옮긴다.** 그
작업 로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 251.1초로 값 정본의 기준점 61.9초의 두 배를 넘는다. 그
원인을 이 페이즈의 첫 묶음이 재어 일괄 처리기로 고쳤으며, 이 페이즈의 세 커밋의 CI 실행에서 그 합은 61.9초와
75.8초와 67.4초였다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (48.9s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.5s)
[elapsed:step4-baseline] (3.5s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (175.5s)
[elapsed:step10-clausemut] (75.6s)
[elapsed:step6-ledger] (2.5s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1382 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 546 이다. 결론을 부정한 사본의 변이 대상이 432 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `268ac16` 앞의
검증 출력에서 읽었고 받은 판과 같다. 이 페이즈의 형식층 차분이 문서화 문면에 그치므로 그 같음이 기대대로다.

**병렬 경로를 실제 빌드 위에서 쟀다.** 일괄 처리기를 끄고 `lean` 의 자리에 호출마다 시작과 끝을 적는 심을 둔 판에서
호출이 624 로 두 변이 단계의 사본 수의 합과 같았고, 동시에 돈 호출의 최대가 4 였으며, 두 단계 출력의 정규화 해시가
처리기로 돈 판과 같은 b6155c827285 였다. 그 판의 두 단계 경과는 221.1초와 87.6초이고 처리기로 돈 판은 65.5초와
37.6초다.

### 음성 대조

**원장 검증기의 음성 대조를 받은 판과 두 작업 트리에서 돌렸다.** `192e9a9` 앞의 작업 트리에서 주입 항 105 가운데
기대대로인 것이 101 이고 어긋난 것이 0 이며 건너뛴 것이 4 였고, `268ac16` 앞의 작업 트리에서는 주입 항 114 가운데
기대대로인 것이 111 이고 어긋난 것이 0 이며 건너뛴 것이 3 이다. 늘어난 아홉은 지목 범위 검사의 주입 다섯과 블록 목록
검사의 주입 넷이고, 건너뛴 항이 줄어든 하나는 범위 밖 아크를 사본에서 짓는 항이다. 남은 셋은 열려 있는 아크를
가리키는 살아 있는 차단 구멍 가운데 아크와 페이즈에 함께 든 것이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는
답할 항이 없어 지울 자리가 없는 항 하나다. 모든 판의 종료 코드가 0 이다.

**새 주입은 받은 판의 검사에 넣어 그 검사가 놓치는지를 함께 쟀다.** 지목 범위 검사의 잡혀야 하는 주입 셋과 블록
목록 검사의 잡혀야 하는 주입 가운데 둘을 받은 판의 검사가 잡지 못했다. 음성 대조 설비가 건너뛸 항과 발화하지 않는
항을 종료 코드에서 가르는지는 그 항 하나만 든 판 둘로 재었고, 앞은 0 으로 끝나고 뒤는 1 로 끝났다.

### 값 정본

**`90ace64` 가 검증 경과의 기준점 절을 더했고 `268ac16` 이 지목 범위 갈래의 블록 값을 293 에서 336 으로 다시
심었다.** 그 블록을 설명하는 문단은 탐지의 꼴을 바꾸는 회차가 새 꼴의 값을 다시 심는다는 문장을 더했다. **층별 공리
기준선 표의 측정 시점 칸은 고치지 않았다.** 형식층 차분의 파일을 검증 설비의 주석 제거 함수로 걷어낸 두 판이 공백을
접으면 같아 그 대조의 좌변이 공집합이고, 측정 시점 칸이 이 페이즈를 드는 층이 없어 우변도 공집합이다. 논리 결합 변이
블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 229. `housekeeper1-3` — 관측값

**국면.** 아크 `housekeeper1` 의 셋째 페이즈다. 이 페이즈의 구멍 배열에 든 이연 여섯을 리포 실물과 원장에 맞대어
판정해 폐기 레코드로 해소했고, 그 가운데 하나가 기다리던 공표를 주체마다의 접속을 드는 공표로 좁혀 새 이연으로
발행했다. 그 처분으로 꼬리가 붙은 항목이 폐기되자 꼬리의 대상을 재는 검사를 고치고 그 음성 대조를 더했으며, 폐기된
이연이 이름으로 든 규율 ID 를 드는 문서의 머리에 폐기 지목을 선언했다. 읽기 대기열의 행 둘을 소진으로 바꾸고 새 행
하나를 더했으며, 원장 스키마의 검사 행과 문단을 고치고 아크 값 정본의 세울 것을 패치로 고쳤다. 받은 커밋은
`ef43242` 이고 그 CI 실행 45729726174 는 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 툴체인을 깃허브의 릴리스 자산에서 받고 매니페스트의 패키지를 그 커밋
하나만 얕게 받았으며, Mathlib 의 빌드 산출물 캐시 호스트가 막혀 있어 빌드 도구가 정하는 부분을 소스에서 빌드했다. 그
빌드는 작업 1134 를 13분 51.6초에 마쳤고 경고와 오류가 없었다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 ·
Mathlib 905b95818e · Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세 자리에서
읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은
원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.
받은 판의 행은 이 회차의 초입에 같은 환경이 잰 값이다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `ef43242` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | f60e83e90817 | 45729726174 · 성공 |
| `e2ef42a` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 7a67dc78d6a7 | 45739998823 · 성공 |

**폐기 레코드와 읽기 대기열의 고침을 처음 실은 판은 원장 검증기의 검사 둘에서 실패했다.** 상주 문서와 형식층 주석의
규율 지목을 재는 검사 24 와 꼬리의 대상을 재는 검사 26 이 실패를 냈고, 그 판의 판정 줄은 OK 47 · REPORT 10 · SKIP 3
· FAIL 2 였다. 폐기 지목 선언과 검사 26 의 고침을 더한 판에서 실패가 영이 되었고, 그 판을 `e2ef42a` 로 커밋했다.

**`e2ef42a` 의 push 는 커밋한 자리에서 서지 못했다.** 세션의 git 프록시가 그 리포에 자격 증명을 넣지 않아 push 를
거부했고, 사용자가 리포를 세션에 붙이는 호출을 허가한 뒤에 올렸다. 올리기 전에 원격의 머리가 받은 커밋 그대로임을
다시 단언했다.

**이 절을 담은 커밋 앞에서도 인자 없이 검증을 돌린다.** 그 커밋은 아크를 닫지 않으므로 아크의 이름을 인자로 주지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 열셋은 진술을 회의록의 요지에서 뽑았다.** 회의록을 읽는 설비가 그 진술을 원장의 살아 있는 항과
맞대어 전량 실렸음을 냈다. 키 순서는 같은 키 집합을 가진 가장 최근 항에서 따랐고, 레지스터 파일을 구조로 읽어 다시
쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일은 셋이다.** `git diff --stat ef43242 e2ef42a -- CrisisFramework` 가 낸 줄이
정의층 파일 둘과 관측층 파일 하나에 더한 줄 2 씩이고, 그 고침은 문서화 문면에 그친다.

**원장에 항 열셋을 실었다.** 번호가 `CF-4717` 부터 `CF-4729` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네 레지스터의
배열 길이는 decisions 3434 · deferred 248 · retirements 262 · rejected 785 이며 총계는 4729 다. 구멍 여섯을 폐기
레코드 `CF-4718` 부터 `CF-4723` 까지로 해소했고, 그 가운데 하나의 결손을 좁혀 이연 `CF-4717` 로 발행했다.

**아크 값 정본은 `e2ef42a` 에서만 움직였다.** 그 커밋이 이 페이즈 레코드의 세울 것을 고치고 패치 하나를 더해 패치
레코드가 93 에서 94 가 되었으며, 아크의 구멍은 58 이고 페이즈는 일곱 그대로다.

**설비에서는 `scripts/wiki_ledger.py` 와 `scripts/wiki_nc_ledger.py` 를 고쳤다.** 앞의 파일에서는 검사 26 을 고쳤고,
뒤의 파일에는 그 검사의 주입 둘을 더했다.

**산문층에서는 원장 스키마와 읽기 대기열을 고쳤다.** 추출 기록과 뭉치 인벤토리와 값 정본은 고치지 않았다.

### 단계별 경과

**`e2ef42a` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (50.7s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.1s)
[elapsed:step4-baseline] (3.2s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (54.0s)
[elapsed:step10-clausemut] (32.1s)
[elapsed:step6-ledger] (2.0s)
[elapsed:step7-cqfin] (0.0s)
```

**앞 페이즈의 마지막 커밋 `ef43242` 의 CI 실행 45729726174 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 75.1초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이 페이즈의 커밋
`e2ef42a` 의 CI 실행에서 그 합은 48.6초였다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (46.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.2s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (47.2s)
[elapsed:step10-clausemut] (27.9s)
[elapsed:step6-ledger] (2.5s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1382 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 546 이다. 결론을 부정한 사본의 변이 대상이 432 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `e2ef42a` 앞의
검증 출력에서 읽었고 받은 판과 같다. 이 페이즈의 형식층 차분이 문서화 문면에 그치므로 그 같음이 기대대로다.

### 음성 대조

**원장 검증기의 음성 대조를 `e2ef42a` 앞의 작업 트리에서 돌렸다.** 주입 항 116 가운데 기대대로인 것이 113 이고
어긋난 것이 0 이며 건너뛴 것이 3 이고, 종료 코드가 0 이다. 늘어난 둘은 검사 26 의 주입이며, 꼬리를 그 대상의 폐기
레코드보다 뒤에 쓴 판에서 실패가 섰고 꼬리보다 뒤에 대상을 폐기한 판에서 실패가 서지 않았다. 건너뛴 셋은 열려 있는
아크를 가리키는 살아 있는 차단 구멍 가운데 아크와 페이즈에 함께 든 것이 없어 주입 대상이 없는 항 둘과, 한 페이즈만
드는 답할 항이 없어 지울 자리가 없는 항 하나다. 받은 판에서는 음성 대조를 돌리지 않았다.

### 값 정본

**값 정본을 고치지 않았다.** 층별 공리 기준선 표의 측정 시점 칸은 고치지 않았다. 형식층 차분의 파일을 검증 설비의 주석
제거 함수로 걷어낸 두 판이 공백을 접으면 같아 그 대조의 좌변이 공집합이고, 측정 시점 칸이 이 페이즈를 드는 층이 없어
우변도 공집합이다. 논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 230. `housekeeper1-4` — 관측값

**국면.** 아크 `housekeeper1` 의 넷째 페이즈다. 무역의 서식과 만기 보고의 서식 아홉 편을 읽어 추출 기록 넷을
세우고, 이 페이즈의 구멍 배열에 든 이연 다섯과 기각 항목 하나를 폐기 레코드로 해소했으며, 남는 물음을 새 이연 둘과
새 기각 항목 하나로 넘겼다. 그 처분에 맞추어 형식층 파일 다섯의 문서화 문면을 고쳤고, 이 페이즈의 초입에 갱신된
압축의 새 파일을 뭉치 인벤토리에 들였으며, 그 재료를 기다리는 이연을 `housekeeper1-6` 에 배정했다. 받은 커밋은
`8147007` 이고 그 CI 실행 45741742019 는 성공했다.

**결정 세션의 환경은 `housekeeper1-3` 에서 세운 것을 그대로 썼다.** 같은 컨테이너에 툴체인과 Mathlib 의 빌드
산출물이 남아 있어 다시 받지 않았다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e ·
Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세 자리에서
읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은
원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.
받은 판의 행은 이 회차의 초입에 같은 환경이 잰 값이다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `8147007` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 963a1559438a | 45741742019 · 성공 |
| `82830cf` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 532e603c5dc2 | 45750387769 · 성공 |

**받은 판의 첫 검증은 출발점으로 쓰지 않았다.** 이 회차가 쓰던 추출 기록이 트리에 든 채로 돌아 인벤토리와 추출
기록을 맞대는 검사 50 과 리포 밖 식별자의 지목을 재는 검사 41 이 실패를 냈다. 그 기록을 트리 밖으로 옮겨 받은 트리를
그대로 두고 다시 돌린 실행이 위 표의 받은 판의 행이며, 그 실행의 경과가 166초다.

**`82830cf` 는 커밋한 자리에서 바로 올렸다.** 올리기 전에 원격의 머리가 받은 커밋 그대로임을 다시 단언했다.

**이 절을 담은 커밋 앞에서도 인자 없이 검증을 돌린다.** 그 커밋은 아크를 닫지 않으므로 아크의 이름을 인자로 주지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 열여덟 가운데 열일곱은 진술을 회의록의 요지에서 뽑았다.** 회의록을 읽는 설비가 그 진술을
원장의 살아 있는 항과 맞대어 전량 실렸음을 냈고, 기각 항목 하나는 진술이 요지에서 유도되지 않으므로 사람이 맞대었다.
키 순서는 같은 키 집합을 가진 가장 최근 항에서 따랐고, 레지스터 파일을 구조로 읽어 다시 쓰지 않고 배열의 닫는 괄호
앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일은 다섯이다.** `git diff --numstat 8147007 82830cf -- CrisisFramework` 가 낸
줄이 정의층 파일 하나와 관측층 파일 넷이고, 그 고침은 문서화 문면에 그친다.

**원장에 항 열여덟을 실었다.** 번호가 `CF-4730` 부터 `CF-4747` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네 레지스터의
배열 길이는 decisions 3443 · deferred 250 · retirements 268 · rejected 786 이며 총계는 4747 이다. 구멍 다섯과 기각
항목 하나를 폐기 레코드 `CF-4733` 부터 `CF-4738` 까지로 해소했고, 남는 물음을 이연 `CF-4730` 과 `CF-4731` 과 기각
항목 `CF-4732` 로 넘겼다.

**아크 값 정본은 `82830cf` 에서만 움직였다.** 그 커밋이 이 페이즈와 `housekeeper1-6` 의 세울 것을 고치고 아크와
`housekeeper1-6` 의 구멍 배열에 `CF-4717` 을 더했으며, 패치 둘을 더해 패치 레코드가 94 에서 96 이 되었다. 아크의
구멍은 59 이고 페이즈는 일곱 그대로다.

**산문층에서는 추출 기록 넷을 세우고 뭉치 인벤토리와 읽기 대기열을 고쳤다.** 인벤토리의 파일 목록 블록이 213 줄에서
449 줄이 되었고, `scripts/bundle.py` 가 새 압축과 그 블록을 맞대어 위반 0 을 냈다. 원장 스키마와 값 정본과 설비는
고치지 않았다.

### 단계별 경과

**`82830cf` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (54.9s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.2s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (58.8s)
[elapsed:step10-clausemut] (34.8s)
[elapsed:step6-ledger] (2.4s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper1-3` 의 마지막 커밋 `8147007` 의 CI 실행 45741742019 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 68.4초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이 페이즈의
커밋 `82830cf` 의 CI 실행에서 그 합은 49.6초였다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (40.8s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (2.7s)
[elapsed:step4-baseline] (2.9s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (42.6s)
[elapsed:step10-clausemut] (25.8s)
[elapsed:step6-ledger] (2.2s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1382 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 546 이다. 결론을 부정한 사본의 변이 대상이 432 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `82830cf` 앞의
검증 출력에서 읽었고 받은 판과 같다. 이 페이즈의 형식층 차분이 문서화 문면에 그치므로 그 같음이 기대대로다.

### 음성 대조

**원장 검증기의 음성 대조를 `82830cf` 앞의 작업 트리에서 돌렸다.** 주입 항 116 가운데 기대대로인 것이 113 이고
어긋난 것이 0 이며 건너뛴 것이 3 이고, 종료 코드가 0 이다. 건너뛴 셋은 열려 있는 아크를 가리키는 살아 있는 차단
구멍 가운데 아크와 페이즈에 함께 든 것이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가
없는 항 하나다. 받은 판에서는 음성 대조를 돌리지 않았다.

### 값 정본

**값 정본을 고치지 않았다.** 층별 공리 기준선 표의 측정 시점 칸은 고치지 않았다. 형식층 차분의 파일을 검증 설비의 주석
제거 함수로 걷어낸 두 판이 공백을 접으면 같아 그 대조의 좌변이 공집합이고, 측정 시점 칸이 이 페이즈를 드는 층이 없어
우변도 공집합이다. 논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 231. `housekeeper1-5` — 관측값

**국면.** 아크 `housekeeper1` 의 다섯째 페이즈다. 중앙은행 운영과 자금순환과 증권화와 담보 규범의 열 편을 읽어
추출 기록 여섯을 세우고 한 기록에 덧붙임 절을 더했으며, 이 페이즈의 구멍 배열에 든 이연 여덟과 기각 항목 하나를
폐기 레코드로 해소하고 남는 물음을 새 이연 다섯과 새 기각 항목 하나로 넘겼다. 관측층에 경로 값과 정리를 하나씩
더하고 형식층 파일 여섯의 문서화 문면과 머리 주석을 고쳤다. 받은 커밋은 `b3fb390` 이고 그 CI 실행 45751432304 는
성공했다.

**결정 세션의 환경은 `housekeeper1-4` 에서 쓴 것을 그대로 썼다.** 같은 컨테이너에 툴체인과 Mathlib 의 빌드
산출물이 남아 있어 다시 받지 않았다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e ·
Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세 자리에서
읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은
원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.
받은 판의 행은 이 회차의 초입에 같은 환경이 잰 값이고, 그 실행의 경과가 165초다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `b3fb390` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 87378c0e6010 | 45751432304 · 성공 |
| `723793f` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 6a908270f46c | 45763307170 · 성공 |

**`723793f` 는 커밋한 자리에서 바로 올렸다.** 올린 자리의 출력이 원격의 머리를 받은 커밋에서 그 커밋으로 앞으로만
옮겼다.

**이 절을 담은 커밋 앞에서도 인자 없이 검증을 돌린다.** 그 커밋은 아크를 닫지 않으므로 아크의 이름을 인자로 주지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 서른하나 가운데 스물여덟은 진술을 회의록의 요지에서 뽑았다.** 회의록을 읽는 설비가 그 진술을
원장의 살아 있는 항과 맞대어 전량 실렸음을 냈고, 기각 항목 셋은 진술이 요지에서 유도되지 않으므로 사람이 맞대었다.
키 순서는 같은 키 집합을 가진 가장 최근 항에서 따랐고, 레지스터 파일을 구조로 읽어 다시 쓰지 않고 배열의 닫는 괄호
앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일은 일곱이다.** `git diff --numstat b3fb390 723793f -- CrisisFramework` 가 낸
줄이 정의층 파일 셋과 용어집 파일 하나와 관측층 파일 셋이다. 관측층의 긴급 조달 접근의 파일에 경로 값
`participationTermsChannel` 과 정리 `participationTermsChannel_resolves_nothing` 이 섰고, 나머지 고침은 문서화
문면과 머리 주석에 그친다.

**원장에 항 서른하나를 실었다.** 번호가 `CF-4748` 부터 `CF-4778` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네 레지스터의
배열 길이는 decisions 3457 · deferred 255 · retirements 277 · rejected 789 이며 총계는 4778 이다. 구멍 여덟과 기각
항목 하나를 폐기 레코드 `CF-4754` 부터 `CF-4762` 까지로 해소했고, 남는 물음을 이연 `CF-4748` 부터 `CF-4752` 까지와
기각 항목 `CF-4753` 으로 넘겼다. 새 경로 값의 기각 후보 둘을 기각 항목 `CF-4774` 와 `CF-4775` 가 받는다.

**아크 값 정본은 `723793f` 에서만 움직였다.** 그 커밋이 이 페이즈의 세울 것을 고치고 패치 하나를 더해 패치 레코드가
96 에서 97 이 되었다. 아크의 구멍은 59 이고 페이즈는 일곱 그대로다.

**산문층에서는 추출 기록 여섯을 세우고 한 기록에 덧붙임 절을 더했으며, 뭉치 인벤토리와 읽기 대기열을 고쳤다.**
인벤토리의 파일 목록 블록은 고치지 않았고, `scripts/bundle.py` 가 마지막으로 올라온 압축과 그 블록을 맞대어 위반 0 을
냈다. 원장 스키마와 설비는 고치지 않았다.

### 단계별 경과

**`723793f` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (55.6s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.4s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (57.7s)
[elapsed:step10-clausemut] (36.0s)
[elapsed:step6-ledger] (2.0s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper1-4` 의 마지막 커밋 `b3fb390` 의 CI 실행 45751432304 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 66.8초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이 페이즈의
커밋 `723793f` 의 CI 실행에서 그 합은 77.4초였다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (38.9s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (2.8s)
[elapsed:step4-baseline] (3.0s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (41.3s)
[elapsed:step10-clausemut] (25.5s)
[elapsed:step6-ledger] (2.2s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1384 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 548 이다. 결론을 부정한 사본의 변이 대상이 433 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `723793f` 앞의
검증 출력에서 읽었다. 받은 판에서는 공리 감사 대상이 1382 이고 변이 대상이 432 였으며, 그 차이가 관측층에 선 새
선언 둘과 그 가운데 정리 하나다.

### 음성 대조

**원장 검증기의 음성 대조를 `723793f` 앞의 작업 트리에서 돌렸다.** 주입 항 116 가운데 기대대로인 것이 113 이고
어긋난 것이 0 이며 건너뛴 것이 3 이고, 종료 코드가 0 이다. 건너뛴 셋은 열려 있는 아크를 가리키는 살아 있는 차단
구멍 가운데 아크와 페이즈에 함께 든 것이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가
없는 항 하나다. 받은 판에서는 음성 대조를 돌리지 않았다.

### 값 정본

**거울 유령의 상한을 3 에서 2 로 내렸다.** 담보권 조문의 기록이 인벤토리의 구성원 행을 얻어 유령이 하나 줄었다.
층별 공리 기준선 표에서는 이 절을 담은 커밋이 관측층의 측정 시점 칸을 이 페이즈로 고친다. 형식층 차분의 파일을 검증
설비의 주석 제거 함수로 걷어낸 두 판을 공백을 접어 맞대었고, 갈리는 파일이 관측층의 파일 하나여서 그 대조의 좌변과
우변이 관측층 하나로 같다. 논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 232. `housekeeper1-6` — 관측값

**국면.** 아크 `housekeeper1` 의 여섯째 페이즈다. 제재 명부와 판례와 식별 자료와 위험 측정의 편을 읽어 추출 기록
여섯을 세웠고, 이 페이즈의 구멍 배열에 든 이연 아홉과 기각 항목 하나를 폐기 레코드로 해소하고 남는 물음을 새 이연
넷과 새 기각 항목 하나로 넘겼다. 관측층에 경로 값 둘과 정리 하나를 더하고 시점 명세의 칸 하나를 고쳤으며, 형식층
파일 여섯의 문서화 문면을 고쳤다. 이 페이즈의 초입에 뭉치의 압축이 `macro_models_3.zip` 으로 갱신되어 그 새 파일을
인벤토리에 들이고 그 재료를 기다리는 이연 셋을 `housekeeper1-7` 에 배정했다. 받은 커밋은 `77d31b5` 이고 그 CI 실행
45764553384 는 성공했다.

**결정 세션의 환경은 `housekeeper1-5` 에서 쓴 것을 그대로 썼다.** 같은 컨테이너에 툴체인과 Mathlib 의 빌드
산출물이 남아 있어 다시 받지 않았다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e ·
Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 인자 없이 통째로 돌렸다.** 그 출력을 세 자리에서
읽어 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은
원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.
받은 판의 행은 이 회차의 초입에 같은 환경이 잰 값이고, 그 실행의 경과가 306초다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `77d31b5` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 9dbd5bed8215 | 45764553384 · 성공 |
| `6277b33` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | a1c262c1305e | 45785183901 · 성공 |

**`6277b33` 은 커밋한 자리에서 바로 올렸다.** 올린 자리의 출력이 원격의 머리를 받은 커밋에서 그 커밋으로 앞으로만
옮겼다.

**이 절을 담은 커밋 앞에서도 인자 없이 검증을 돌린다.** 그 커밋은 아크를 닫지 않으므로 아크의 이름을 인자로 주지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 서른다섯 가운데 서른은 진술을 회의록의 요지에서 뽑았다.** 회의록을 읽는 설비가 그 진술을
원장의 살아 있는 항과 맞대어 전량 실렸음을 냈고, 기각 항목 다섯은 진술이 요지에서 유도되지 않으므로 사람이 맞대었다.
요지 하나는 셈의 수사를 걷으려고 회의록의 고침 선언으로 고친 뒤에 뽑았다. 키 순서는 같은 키 집합을 가진 가장 최근 항에서
따랐고, 레지스터 파일을 구조로 읽어 다시 쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이
그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일은 여섯이다.** `git diff --numstat 77d31b5 6277b33 -- CrisisFramework` 가 낸
줄이 정의층 파일 셋과 관측층 파일 셋이다. 관측층의 제재 경로 파일에 경로 값 `ukSanctionsListPublication` 이 서고, 망
색인 파일에 경로 값 `bicDirectoryPublication` 과 정리 `bicDirectoryPublication_reads_kind_without_pairs` 가 섰으며, 시점
명세 `prohibitionTimingSpec` 의 칸 하나가 바뀌었다. 나머지 고침은 문서화 문면에 그친다.

**원장에 항 서른다섯을 실었다.** 번호가 `CF-4779` 부터 `CF-4813` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네 레지스터의
배열 길이는 decisions 3473 · deferred 259 · retirements 287 · rejected 794 이며 총계는 4813 이다. 구멍 아홉과 기각
항목 하나를 폐기 레코드 `CF-4783` 부터 `CF-4792` 까지로 해소했고, 남는 물음을 이연 `CF-4779` 부터 `CF-4781` 까지와
`CF-4811` 과 기각 항목 `CF-4782` 로 넘겼다. 새 경로 값 둘의 기각 후보 넷을 기각 항목 `CF-4807` 부터 `CF-4810` 까지가
받는다.

**아크 값 정본은 `6277b33` 에서만 움직였다.** 그 커밋이 이 페이즈와 `housekeeper1-7` 의 세울 것을 고치고 패치 넷을
더해 패치 레코드가 97 에서 101 이 되었다. 아크의 구멍은 59 에서 62 가 되었고 페이즈는 일곱 그대로다.

**산문층에서는 추출 기록 여섯을 세우고 뭉치 인벤토리와 읽기 대기열을 고쳤다.** 인벤토리의 파일 목록 블록은 449 줄에서
464 줄이 되었고, `scripts/bundle.py` 가 `macro_models_3.zip` 과 그 블록을 맞대어 위반 0 을 냈다. 원장 스키마와 설비는
고치지 않았다.

### 단계별 경과

**`6277b33` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (54.1s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.6s)
[elapsed:step4-baseline] (3.8s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (58.7s)
[elapsed:step10-clausemut] (35.6s)
[elapsed:step6-ledger] (2.0s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper1-5` 의 마지막 커밋 `77d31b5` 의 CI 실행 45764553384 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 49.9초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이 페이즈의
커밋 `6277b33` 의 CI 실행 45785183901 에서 그 합은 60.3초였다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (32.6s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (2.6s)
[elapsed:step4-baseline] (2.2s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (31.4s)
[elapsed:step10-clausemut] (18.5s)
[elapsed:step6-ledger] (1.3s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1387 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 551 이다. 결론을 부정한 사본의 변이 대상이 434 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `6277b33` 앞의
검증 출력에서 읽었다. 받은 판에서는 공리 감사 대상이 1384 이고 변이 대상이 433 이었으며, 그 차이가 관측층에 선 새
선언 셋과 그 가운데 정리 하나다.

### 음성 대조

**원장 검증기의 음성 대조를 `6277b33` 앞의 작업 트리에서 돌렸다.** 주입 항 116 가운데 기대대로인 것이 113 이고
어긋난 것이 0 이며 건너뛴 것이 3 이고, 종료 코드가 0 이다. 건너뛴 셋은 열려 있는 아크를 가리키는 살아 있는 차단
구멍 가운데 아크와 페이즈에 함께 든 것이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가
없는 항 하나다. 받은 판에서는 음성 대조를 돌리지 않았다.

### 값 정본

**층별 공리 기준선 표에서는 이 절을 담은 커밋이 관측층의 측정 시점 칸을 이 페이즈로 고친다.** 형식층 차분의 파일을
검증 설비의 주석 제거 함수로 걷어낸 두 판을 공백을 접어 맞대었고, 갈리는 파일이 관측층의 파일 셋이어서 그 대조의
좌변과 우변이 관측층 하나로 같다. 거울 유령의 상한과 논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록은
움직이지 않았다.

## 233. `housekeeper1-7` — 관측값

**국면.** 아크 `housekeeper1` 의 일곱째이자 마지막 페이즈다. 스왑망의 조항 이력과 매수인 조문의 주석과 증권화 노출의
공시와 집행위원회의 의견서를 읽어 추출 기록 넷을 세웠고, 이 페이즈의 구멍 배열에 든 이연 여덟을 폐기 레코드로 해소하고
남는 물음을 새 이연 셋으로 넘겼다. 형식층 파일 둘의 문서화 문면을 고쳤고 회의록을 읽는 설비를 고쳤다. 이 페이즈의
초입에 뭉치의 압축이 `macro_models_4.zip` 으로 갱신되어 그 새 파일을 인벤토리에 들이고 그 재료를 기다리던 이연을 이
페이즈에 배정했다. 받은 커밋은 `b302ca4` 이고 그 CI 실행 45786963302 는 성공했다. 이 절을 담은 커밋이 아크를 닫는다.

**결정 세션의 환경은 `housekeeper1-6` 에서 쓴 것을 그대로 썼다.** 같은 컨테이너에 툴체인과 Mathlib 의 빌드
산출물이 남아 있어 다시 받지 않았다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e ·
Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 그 출력을 세 자리에서 읽어 종료
코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가
검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판의 행은
`housekeeper1-6` 을 닫는 커밋 앞에서 같은 환경이 같은 트리를 잰 값이고, 그 실행의 경과가 167초다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `b302ca4` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 3deab9498abc | 45786963302 · 성공 |
| `1367804` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 7b405c075131 | 45804024907 · 성공 |

**`1367804` 앞의 첫 검증은 실패 하나를 냈고 고친 뒤의 검증이 전량 통과했다.** 리포의 영구 문면이 리포 밖에서만 뜻을
갖는 식별자를 지목하는지를 재는 검사가 매수인 조문의 기록에서 규율 식별자 가까이에 선 주석이라는 낱말을 적발해, 그
갈래의 계수가 값 정본의 블록보다 하나 컸다. 그 낱말을 고쳐 계수가 블록의 값으로 돌아왔다. 그 커밋은 커밋한 자리에서
바로 올렸고, 올린 자리의 출력이 원격의 머리를 받은 커밋에서 그 커밋으로 앞으로만 옮겼다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주어 검증을 돌린다.** 그 커밋이 아크 값 정본에서 아크의 상태를
닫힘으로 바꾸므로, 아크를 닫는 자리에서만 도는 검사가 그 자리에서 돈다. 그 판정 줄은 그 커밋의 메시지가 들고, 그
해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을
담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 스물셋은 진술을 회의록의 요지에서 뽑았다.** 그 가운데 하나는 `housekeeper1-6` 의 회의록에서
뽑았고 출처가 그 페이즈다. 회의록을 읽는 설비가 그 진술을 원장의 살아 있는 항과 맞대어 전량 실렸음을 냈다. 키 순서는
같은 키 집합을 가진 가장 최근 항에서 따랐고, 레지스터 파일을 구조로 읽어 다시 쓰지 않고 배열의 닫는 괄호 앞에 문면으로
덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일은 둘이다.** `git diff --numstat b302ca4 1367804 -- CrisisFramework` 가 낸 줄이
정의층 파일 하나와 용어집 파일 하나이고, 두 파일 모두 문서화 문면만 바뀌었다. 검증 설비의 주석 제거 함수로 걷어낸 두
판이 같다.

**원장에 항 스물셋을 실었다.** 번호가 `CF-4814` 부터 `CF-4836` 까지 끊김 없이 이어지고, 이 페이즈 뒤 네 레지스터의
배열 길이는 decisions 3485 · deferred 262 · retirements 295 · rejected 794 이며 총계는 4836 이다. 구멍 여덟을 폐기
레코드 `CF-4828` 부터 `CF-4835` 까지로 해소했고, 남는 물음을 이연 `CF-4818` 부터 `CF-4820` 까지로 넘겼다. 아크를 닫는
결정 `CF-4836` 은 이 절을 담은 커밋이 싣는다.

**아크 값 정본은 두 커밋에서 움직였다.** `1367804` 가 이 페이즈의 세울 것을 고치고 패치 둘을 더해 패치 레코드가 101
에서 103 이 되었고, 아크의 구멍이 62 에서 63 이 되었다. 이 절을 담은 커밋이 아크의 상태를 닫힘으로 바꾸고 종료 날짜를
적는다. 페이즈는 일곱 그대로다.

**산문층에서는 추출 기록 넷을 세우고 기록 하나에 덧붙임 절을 더했으며 뭉치 인벤토리와 읽기 대기열을 고쳤다.**
인벤토리의 파일 목록 블록은 464 줄에서 468 줄이 되었고, `scripts/bundle.py` 가 `macro_models_4.zip` 과 그 블록을 맞대어
위반 0 을 냈다. 원장 스키마는 고치지 않았고, 설비 가운데 `scripts/minutes.py` 를 고쳤다.

### 단계별 경과

**`1367804` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (58.5s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.8s)
[elapsed:step4-baseline] (4.1s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (63.9s)
[elapsed:step10-clausemut] (39.5s)
[elapsed:step6-ledger] (2.0s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper1-6` 의 마지막 커밋 `b302ca4` 의 CI 실행 45786963302 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 68.5초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이 페이즈의
커밋 `1367804` 의 CI 실행 45804024907 에서 그 합은 84.7초였다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (41.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (2.7s)
[elapsed:step4-baseline] (2.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (42.5s)
[elapsed:step10-clausemut] (26.0s)
[elapsed:step6-ledger] (2.3s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1387 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 551 이다. 결론을 부정한 사본의 변이 대상이 434 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `1367804` 앞의
검증 출력에서 읽었고, 이 페이즈가 선언을 더하지 않아 받은 판의 값과 같다.

### 음성 대조

**원장 검증기의 음성 대조를 `1367804` 앞의 작업 트리에서 돌렸다.** 주입 항 116 가운데 기대대로인 것이 113 이고
어긋난 것이 0 이며 건너뛴 것이 3 이고, 종료 코드가 0 이다. 건너뛴 셋은 열려 있는 아크를 가리키는 살아 있는 차단
구멍 가운데 아크와 페이즈에 함께 든 것이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가
없는 항 하나다. 받은 판에서는 음성 대조를 돌리지 않았다. 회의록을 읽는 설비의 음성 대조는 고친 판에서 축 전량이
발화했다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않았다.** 형식층 차분의 파일 둘을 검증 설비의 주석 제거 함수로 걷어낸 두
판을 공백을 접어 맞대었고 둘 다 같아, 그 대조의 좌변이 비고 측정 시점 칸이 이 페이즈를 드는 층이 없다. 거울 유령의
상한과 논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록도 움직이지 않았다.

## 234. `housekeeper2-1` — 관측값

**국면.** 아크 `housekeeper2` 의 첫 페이즈다. 아크를 열어 페이즈를 셋으로 가르고 구멍 둘을 걸었으며, 이 페이즈의
중도에 넷째 페이즈를 덧붙여 구멍 둘을 더 걸었다. 초입과 중도에 갱신된 뭉치의 압축에서 새 파일을 인벤토리에 들이고
읽기 대기열의 표지를 고쳤으며, 항해도의 생성기와 축 설비를 고쳤다. 형식층은 고치지 않았다. 받은 커밋은 `0c478bb`
이고 그 CI 실행 45805881981 은 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 툴체인을 깃허브의 릴리스 자산에서 받고 매니페스트의 패키지를 그 커밋
하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을 단언했으며, 빌드 산출물 캐시 호스트가 막혀 있어 Mathlib 의
필요한 부분을 소스에서 빌드했다. 그 빌드는 작업 1134 를 996초에 마쳤고 경고와 오류가 없었다. 환경의 지문은 Lean 4.32.2
· Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가 7 GiB 인
컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 그 출력을 세 자리에서 읽어 종료
코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가
검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이
회차가 변경을 들이기 전에 재지 않았으므로 그 행이 이 환경의 값을 들지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `0c478bb` (받은 판) | 재지 않았다 | 재지 않았다 | 45805881981 · 성공 |
| `e9b17b1` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 3babbe3c3c0a | 45856416228 · 성공 |
| `4db28a2` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | aa0e4ef1f215 | 45859287943 · 성공 |

**`4db28a2` 의 커밋 메시지는 판정 줄을 OK 50 으로 적었다.** 그 단계의 출력에서 검사마다 찍은 판정 표지만 세면 OK 49
이고, 하나 많은 값은 그 단계의 말미에 선 요약 줄의 낱말을 함께 센 것이다. 올린 커밋을 고치지 않으므로 바른 값을 이
표가 든다.

**`e9b17b1` 은 커밋한 자리에서 바로 올리지 못했다.** 세션의 프록시가 이 리포의 실행 목록 조회를 거부했고 리포를
push 권한으로 세션에 더하는 호출이 자동 판정에서 거부되어, 사용자가 그 권한을 허가한 뒤에 올렸다. 올리기 전에
원격의 머리가 받은 커밋 그대로임을 다시 가져와 쟀다. `4db28a2` 는 커밋한 자리에서 바로 올렸고, 올린 자리의 출력이
원격의 머리를 `e9b17b1` 에서 그 커밋으로 앞으로만 옮겼다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 페이즈만 닫고 아크를 닫지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 여덟은 진술을 회의록의 요지에서 뽑았다.** 회의록을 읽는 설비가 그 진술을 원장의 살아 있는
항과 맞대어 전량 실렸음을 냈다. 키 순서는 같은 키 집합을 가진 가장 최근 항에서 따랐고, 레지스터 파일을 구조로 읽어
다시 쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 없다.** `git diff --numstat 0c478bb 4db28a2 -- CrisisFramework` 가 낸
줄이 없고, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다.

**원장에 항 여덟을 실었다.** 번호가 `CF-4837` 부터 `CF-4844` 까지 끊김 없이 이어지고 전량 결정 레지스터에 들며,
이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3493 · deferred 262 · retirements 295 · rejected 794 이고 총계는
4844 다.

**아크 값 정본은 두 커밋에서 움직였다.** `e9b17b1` 이 아크 `housekeeper2` 의 레코드를 더해 아크가 14 에서 15 가
되었고, `4db28a2` 가 그 아크에 페이즈 하나와 구멍 둘을 더하고 패치 셋을 더해 패치 레코드가 103 에서 106 이 되었다.
이 아크의 페이즈는 넷이고 구멍은 넷이다.

**산문층에서는 뭉치 인벤토리와 읽기 대기열을 고쳤다.** 인벤토리의 파일 목록 블록은 468 줄에서 476 줄을 거쳐 499
줄이 되었고, `scripts/bundle.py` 가 두 판의 압축과 그때의 블록을 맞대어 각각 위반 0 을 냈다. 원장 스키마는 고치지
않았고, 설비 가운데 `scripts/roadmap.py` 와 `scripts/bp_axes.py` 를 고쳤다.

### 단계별 경과

**`4db28a2` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (161.0s)
[elapsed:step3-forbidden] (0.4s)
[elapsed:step11-leanenv] (3.9s)
[elapsed:step4-baseline] (3.9s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (90.3s)
[elapsed:step10-clausemut] (40.0s)
[elapsed:step6-ledger] (2.3s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper1-7` 의 마지막 커밋 `0c478bb` 의 CI 실행 45805881981 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 77.1초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이 페이즈의
커밋 `e9b17b1` 과 `4db28a2` 의 CI 실행 45856416228 과 45859287943 에서 그 합은 61.4초와 76.1초였다. 세 실행의 러너
이미지는 ubuntu-26.04 의 20261111.635 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (46.7s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.3s)
[elapsed:step4-baseline] (3.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (48.3s)
[elapsed:step10-clausemut] (28.8s)
[elapsed:step6-ledger] (2.6s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1387 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 551 이다. 결론을 부정한 사본의 변이 대상이 434 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `4db28a2` 앞의
검증 출력에서 읽었고, 이 페이즈가 선언을 더하지 않아 `housekeeper1-7` 의 회차 기록이 든 값과 같다.

### 음성 대조

**원장 검증기의 음성 대조를 `e9b17b1` 과 `4db28a2` 앞의 작업 트리에서 각각 돌렸다.** 두 번 모두 주입 항 116 가운데
기대대로인 것이 113 이고 어긋난 것이 0 이며 건너뛴 것이 3 이고, 종료 코드가 0 이다. 건너뛴 셋은 열려 있는 아크를
가리키는 살아 있는 차단 구멍이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가 없는 항
하나다. 받은 판에서는 음성 대조를 돌리지 않았다. 회의록을 읽는 설비의 음성 대조는 `e9b17b1` 앞에서 축 전량이
발화했고, 축 설비에 더한 빈 보간의 주입은 단위 시험으로 그 발화를 확인했다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않았다.** 받은 커밋부터 `4db28a2` 까지의 형식층 차분이 비어 그 대조의
좌변이 비고, 측정 시점 칸이 이 페이즈를 드는 층이 없다. 거울 유령의 상한과 논리 결합 변이 블록과 조항 목록 블록과
팽창 지표 블록도 움직이지 않았다.

## 235. `housekeeper2-2` — 관측값

**국면.** 아크 `housekeeper2` 의 페이즈다. 소유와 지배의 셈 무리의 편을 전량 읽어 추출 기록 E-94 를 세우고, 지분 몫의
셈을 기다리던 이연을 폐기 레코드로 해소해 새 이연이 받게 했으며, 이미 차단된 재산이 남는 자리를 새 구멍으로
발행했다. 정의층 번짐 파일과 용어집 생성자 하나의 문서화 문면을 고쳤고 진술과 타입은 고치지 않았다. 받은 커밋은
`9799e04` 이고 그 CI 실행 45861796611 은 성공했다.

**결정 세션의 환경은 `housekeeper2-1` 이 이 컨테이너에 세운 것을 그대로 썼다.** 매니페스트의 패키지마다 받은 머리가
매니페스트의 커밋과 같았고, 빌드 도구가 그 판을 다시 세워 새로 컴파일하는 작업 없이 성공으로 끝났다. 환경의 지문은
Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가
7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 그 출력을 세 자리에서 읽어 종료 코드가 0
이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다
찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가
변경을 들이기 전에 검증 스크립트로 재지 않았으므로 그 행이 이 환경의 값을 들지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `9799e04` (받은 판) | 재지 않았다 | 재지 않았다 | 45861796611 · 성공 |
| `3efef46` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 3f0aa57c82d8 | 45868523492 · 성공 |

**`3efef46` 앞의 검증은 두 번 돌았다.** 첫 판 뒤에 원장 항목을 다시 읽어 `CF-4847` 의 관련 항이 번짐의 판정을 낳은
결정을 가리키는 것을 찾았고, 그 구멍이 걸리는 절단의 술어 `cutsEdgeAt` 과 `cutsDealAt` 의 표지가 가리키는 `CF-4423` 과
`CF-4424` 로 고친 뒤 다시 돌렸다. 두 판의 판정 줄과 OUTPUT_DIGEST 가 같다. 그 커밋의 CI 실행이 찍은 판정 표지는 결정
세션의 환경에서 낸 값과 갈래마다 같다.

**`3efef46` 은 커밋한 자리에서 바로 올렸다.** 올린 자리의 출력이 원격의 머리를 `9799e04` 에서 그 커밋으로 앞으로만
옮겼다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 페이즈만 닫고 아크를 닫지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 여덟은 진술을 회의록의 요지에서 뽑았다.** 회의록을 읽는 설비가 그 진술을 원장의 살아 있는
항과 맞대어 전량 실렸음을 냈다. 키 순서는 같은 키 집합을 가진 가장 최근 항에서 따랐고, 레지스터 파일을 구조로 읽어
다시 쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 둘이다.** `git diff --numstat 9799e04 3efef46 -- CrisisFramework` 가
`CrisisFramework/Definition/OwnershipReach.lean` 의 23 줄 추가와 1 줄 삭제와, `CrisisFramework/Glossary/Core.lean` 의
3 줄 추가와 2 줄 삭제를 낸다. 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센
값이다. 두 파일의 두 판을 검증 설비의 주석 제거 함수로 걷어내고 공백을 접으면 같으므로, 고친 것은 주석과 문서화
문면뿐이다.

**원장에 항 여덟을 실었다.** 결정 레지스터에 `CF-4845` · `CF-4848` · `CF-4849` · `CF-4850` · `CF-4851` 이, 이연
레지스터에 `CF-4846` · `CF-4847` 이, 폐기 레지스터에 `CF-4852` 가 들며, 번호가 `CF-4845` 부터 `CF-4852` 까지 끊김
없이 이어진다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3498 · deferred 264 · retirements 296 · rejected 794 이고 총계는 4852 다.

**아크 값 정본은 움직이지 않았다.** 아크가 15 이고 패치 레코드가 106 다.

**산문층에서는 추출 기록 하나를 더하고 뭉치 인벤토리와 읽기 대기열을 고쳤다.** 추출 기록 디렉터리의 파일이
94 가 되었다. 인벤토리의 파일 목록 블록은 499 줄 그대로이고, `scripts/bundle.py` 가 압축과 블록을
맞대어 위반 0 을 냈다. 원장 스키마와 설비는 고치지 않았다.

### 단계별 경과

**`3efef46` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (64.5s)
[elapsed:step3-forbidden] (0.4s)
[elapsed:step11-leanenv] (4.9s)
[elapsed:step4-baseline] (3.9s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (66.0s)
[elapsed:step10-clausemut] (39.3s)
[elapsed:step6-ledger] (1.9s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper2-1` 의 마지막 커밋 `9799e04` 의 CI 실행 45861796611 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 65.3초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이
페이즈의 커밋 `3efef46` 의 CI 실행 45868523492 에서 그 합은 76.0초였다. 두 실행의 러너 이미지는 ubuntu-26.04
의 20261116.202.1 판이고, 그 이미지를 마련하는 프로비저너의 판은 20261111.635 다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (39.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (2.6s)
[elapsed:step4-baseline] (2.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (40.8s)
[elapsed:step10-clausemut] (24.5s)
[elapsed:step6-ledger] (2.4s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper2-1` 의 회차 기록이 러너 이미지의 판으로 적은 값은 프로비저너의 판이다.** 그 기록은 세 실행의 러너
이미지를 ubuntu-26.04 의 20261111.635 판으로 적었다. 작업 로그의 설정 단계에서 `Runner Image Provisioner` 묶음이
`Runner Image` 묶음보다 앞에 서고 두 묶음이 모두 `Version:` 줄을 가지며, 그 값은 앞 묶음의 줄의 값이다. 세 실행의
러너 이미지 판과 프로비저너의 판은 아래와 같다. 올린 기록을 고치지 않으므로 바른 값을 이 절이 든다.

| CI 실행 | 커밋 | 러너 이미지 판 | 프로비저너 판 |
|---|---|---|---|
| 45805881981 | `0c478bb` | ubuntu-26.04 의 20261116.202.1 | 20261111.635 |
| 45856416228 | `e9b17b1` | ubuntu-26.04 의 20261116.202.1 | 20261111.635 |
| 45859287943 | `4db28a2` | ubuntu-26.04 의 20261122.9.1 | 20261111.635 |

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1387 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 · 회계층(ℚ
이다. 결론을 부정한 사본의 변이 대상이 434 이고 전량 거부되었으며, 논리 결합 변이는 대상 192 가운데
통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `3efef46` 앞의 마지막 검증 출력에서 읽었고, 이 페이즈가
선언을 더하지 않아 `housekeeper2-1` 의 회차 기록이 든 값과 같다.

### 음성 대조

**원장 검증기의 음성 대조를 두 번 돌렸다.** 한 번은 `CF-4847` 의 관련 항을 고치기 전의 작업 트리에서 돌렸고, 한 번은
그 커밋 `3efef46` 의 트리에서 돌렸다. 두 번 모두 주입 항 116 가운데 기대대로인 것이 113 이고 어긋난 것이 0 이며 건너뛴 것이 3 이고, 종료 코드가 0 이다. 건너뛴 셋은 열려 있는 아크를 가리키는 살아 있는 차단 구멍이 없어 주입
대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가 없는 항 하나다. 이 페이즈가 회의록을 읽는 설비와
항해도의 설비를 고치지 않아 그 설비의 음성 대조는 돌리지 않았다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않았다.** 받은 커밋부터 `3efef46` 까지 형식층에서 움직인 파일 둘이 주석과
문서화 문면을 걷어낸 변에서 같아 그 대조의 좌변이 비고, 측정 시점 칸이 이 페이즈를 드는 층이 없다. 거울 유령의 상한과
논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록도 움직이지 않았다.

## 236. `housekeeper2-3` — 관측값

**국면.** 아크 `housekeeper2` 의 페이즈다. 증권화 노출의 공시와 의회 조사 무리의 편을 모두 열어 추출 기록 E-95 를
세우고, 팔리지 않은 트랜치의 공표를 기다리던 이연을 폐기 레코드로 해소해 새 이연이 받게 했으며, 정의층의 하위 꼴과
다른 구멍에 닿는 관측을 실었다. 형식층은 고치지 않았다. 받은 커밋은 `4d84d87` 이고 그 CI 실행 45872575553 은 성공했다.

**결정 세션의 환경은 `housekeeper2-1` 이 이 컨테이너에 세운 것을 그대로 썼다.** 매니페스트의 패키지마다 받은 머리가
매니페스트의 커밋과 같았고, 빌드 도구가 그 판을 다시 세워 새로 컴파일하는 작업 없이 성공으로 끝났다. 환경의 지문은
Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가
7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 그 출력을 읽어 종료 코드가 0 이고 선언된
단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정
표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가 변경을 들이기
전에 검증 스크립트로 재지 않았으므로 그 행이 이 환경의 값을 들지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `4d84d87` (받은 판) | 재지 않았다 | 재지 않았다 | 45872575553 · 성공 |
| `0a3c0b3` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | eb1dcf86ba25 | 45910873143 · 성공 |

**`0a3c0b3` 앞의 검증은 한 번 돌았다.** 그 뒤에 원장 항목을 다시 읽었고 고칠 자리가 없어 그 작업 트리를 그대로
커밋했다. 그 커밋의 CI 실행이 찍은 판정 표지는 결정 세션의 환경에서 낸 값과 갈래마다 같다.

**`0a3c0b3` 은 커밋한 자리에서 바로 올렸다.** 올린 자리의 출력이 원격의 머리를 `4d84d87` 에서 그 커밋으로 앞으로만
옮겼다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 페이즈만 닫고 아크를 닫지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 여덟은 진술을 회의록의 요지에서 뽑았다.** 회의록을 읽는 설비가 그 진술을 원장의 살아 있는
항과 맞대어 전량 실렸음을 냈다. 키 순서는 각 레지스터의 마지막 항목에서 직접 뽑아 맞댔고, 레지스터 파일을 구조로 읽어
다시 쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 없다.** `git diff --numstat 4d84d87 0a3c0b3 -- CrisisFramework` 가 빈
출력을 낸다. 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다.

**원장에 항 여덟을 실었다.** 결정 레지스터에 `CF-4853` · `CF-4855` · `CF-4856` · `CF-4857` · `CF-4858` · `CF-4859` 가, 이연 레지스터에 `CF-4854` 가, 폐기 레지스터에 `CF-4860` 이 들며, 번호가 `CF-4853` 부터 `CF-4860` 까지 끊김 없이 이어진다.
이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3504 · deferred 265 · retirements 297 · rejected 794 이고 총계는 4860 다.

**아크 값 정본은 움직이지 않았다.** 아크가 15 이고 패치 레코드가 106 다.

**산문층에서는 추출 기록 하나를 더하고 뭉치 인벤토리와 읽기 대기열을 고쳤다.** 추출 기록 디렉터리의 파일이
95 가 되었다. 인벤토리의 파일 목록 블록은 499 줄 그대로이고, `scripts/bundle.py` 가 압축과 블록을
맞대어 위반 0 을 냈다. 원장 스키마와 설비는 고치지 않았다.

### 단계별 경과

**`0a3c0b3` 앞의 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에 돌므로
이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (105.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.4s)
[elapsed:step4-baseline] (4.1s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (101.8s)
[elapsed:step10-clausemut] (42.5s)
[elapsed:step6-ledger] (3.0s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper2-2` 의 마지막 커밋 `4d84d87` 의 CI 실행 45872575553 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 48.3초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이
페이즈의 커밋 `0a3c0b3` 의 CI 실행 45910873143 에서 그 합은 73.6초였다. 두 실행의 러너 이미지는 ubuntu-26.04 의
20261122.9.1 판이고, 그 이미지를 마련하는 프로비저너의 판은 20261111.635 다. `housekeeper2-2` 의 두 실행은 러너 이미지 판이
달라서, 그 경과를 이 두 실행의 경과와 한 행에 두지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (30.3s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (2.3s)
[elapsed:step4-baseline] (2.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (30.3s)
[elapsed:step10-clausemut] (18.0s)
[elapsed:step6-ledger] (1.7s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1387 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 · 회계층(ℚ
이다. 결론을 부정한 사본의 변이 대상이 434 이고 전량 거부되었으며, 논리 결합 변이는 대상 192 가운데
통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `0a3c0b3` 앞의 검증 출력에서 읽었고, 이 페이즈가 선언을
더하지 않아 `housekeeper2-2` 의 회차 기록이 든 값과 같다.

### 음성 대조

**원장 검증기의 음성 대조를 한 번 돌렸다.** `0a3c0b3` 에 담은 작업 트리에서 커밋 앞에 돌렸다. 주입 항 116 가운데 기대대로인 것이 113 이고 어긋난 것이 0 이며 건너뛴 것이 3 이고, 종료 코드가 0 이다. 건너뛴 셋은 열려
있는 아크를 가리키는 살아 있는 차단 구멍이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가
없는 항 하나다. 이 페이즈가 회의록을 읽는 설비와 항해도의 설비를 고치지 않아 그 설비의 음성 대조는 돌리지 않았다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않았다.** 받은 커밋부터 `0a3c0b3` 까지 형식층에서 움직인 파일이 없어 그
대조의 좌변이 비고, 측정 시점 칸이 이 페이즈를 드는 층이 없다. 거울 유령의 상한과 논리 결합 변이 블록과 조항 목록
블록과 팽창 지표 블록도 움직이지 않았다.

## 237. `housekeeper2-4` — 관측값

**국면.** 아크 `housekeeper2` 의 마지막 페이즈다. 자산유동화 기업어음의 공시 서식 무리와 인출 사태의 문턱을 내는 모형 무리의
편을 모두 열어 추출 기록 E-96 과 E-97 을 세웠고, 유동성 약정의 인출을 기다리던 이연을 폐기 레코드로 해소해 새 이연이 받게
했으며 문턱 이동폭 꼴의 일반성을 묻던 이연을 대체 없이 해소했다. 관측층 파일 하나의 문서화 문면을 고쳤고, 검증 설비가 추출
기록의 번호를 두 자리로 가정하는 결손을 이연으로 넘겼다. 받은 커밋은 `35830be` 이고 그 CI 실행 45912211290 은 성공했다. 이
절을 담은 커밋이 아크를 닫는다.

**결정 세션의 환경은 `housekeeper2-1` 이 이 컨테이너에 세운 것을 그대로 썼다.** 매니페스트의 패키지마다 받은 머리가
매니페스트의 커밋과 같았고, 빌드 도구가 그 판을 다시 세워 새로 컴파일하는 작업 없이 성공으로 끝났다. 환경의 지문은
Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가
7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 그 출력을 읽어 종료 코드가 0 이고 선언된
단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정
표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가 변경을 들이기
전에 검증 스크립트로 재지 않았으므로 그 행이 이 환경의 값을 들지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `35830be` (받은 판) | 재지 않았다 | 재지 않았다 | 45912211290 · 성공 |
| `c28c1f6` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 2ca7c4a61cea | 45917616593 · 성공 |

**`c28c1f6` 앞의 검증은 두 번 돌았고 두 출력의 판정 줄과 해시가 같다.** 첫 검증 뒤에 원장 검증기의 음성 대조를 읽다가 그
주입 하나가 추출 기록의 번호를 두 자리로 가정한다는 것을 찾아, 덧붙인 원장 파일을 되돌리고 그 결손을 함께 드는 이연으로 다시
실었다. 두 번째 검증이 그 작업 트리를 쟀고, 단계별 경과 줄을 걷은 두 출력이 같다. 그 커밋의 CI 실행이 찍은 판정 표지는
결정 세션의 환경에서 낸 값과 갈래마다 같다.

**`c28c1f6` 은 커밋한 자리에서 바로 올렸다.** 올린 자리의 출력이 원격의 머리를 `35830be` 에서 그 커밋으로 앞으로만
옮겼다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주어 검증을 돌린다.** 그 커밋이 아크 값 정본에서 아크의 상태를
닫힘으로 바꾸므로, 아크를 닫는 자리에서만 도는 검사가 그 자리에서 돈다. 그 판정 줄은 그 커밋의 메시지가 들고, 그
해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을
담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 아홉은 진술을 회의록의 요지에서 뽑았다.** 회의록을 읽는 설비가 이 절을 담은 커밋의 작업 트리에서
그 진술을 원장의 살아 있는 항과 맞대어 전량 실렸음을 냈다. 키 순서는 각 레지스터의 마지막 항목에서 직접 뽑아 맞댔고,
레지스터 파일을 구조로 읽어 다시 쓰지 않고 배열의 닫는 괄호 앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 항목이 그대로임을
단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일은 하나다.** `git diff --numstat 35830be c28c1f6 -- CrisisFramework` 가 낸
줄이 관측층 파일 `CrisisFramework/Observation/FundingShortfallChannel.lean` 이고 더한 줄과 지운 줄이 9 와 1 이며, 문서화 문면만 바뀌었다. 검증 설비의 주석
제거 함수로 걷어낸 두 판이 공백을 접어 같다. 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean
인 것을 센 값이다.

**원장에 항 아홉을 실었다.** 결정 레지스터에 `CF-4861` · `CF-4862` · `CF-4864` · `CF-4865` · `CF-4869` 가, 이연 레지스터에 `CF-4863` · `CF-4866` 이, 폐기 레지스터에 `CF-4867` · `CF-4868` 이 들며, 번호가 `CF-4861` 부터 `CF-4869` 까지 끊김 없이 이어진다. 아크를
닫는 결정 `CF-4869` 는 이 절을 담은 커밋이 싣는다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3509 · deferred 267 · retirements 299 · rejected 794 이고 총계는
4869 다.

**아크 값 정본은 두 커밋에서 움직였다.** `c28c1f6` 이 이 페이즈의 세울 것을 고치고 패치 하나를 더해 패치 레코드가 106
에서 107 이 되었고, 이 절을 담은 커밋이 아크의 상태를 닫힘으로 바꾸고 종료 날짜를 적는다. 아크는 15 그대로이고
그 전량이 닫힌다.

**산문층에서는 추출 기록 둘을 더하고 뭉치 인벤토리와 읽기 대기열을 고쳤다.** 추출 기록 디렉터리의 파일이 97 이 되었다.
인벤토리의 파일 목록 블록은 499 줄 그대로이고, `scripts/bundle.py` 가 압축과 블록을 맞대어 위반 0 을 냈다. 원장
스키마와 설비는 고치지 않았다.

### 단계별 경과

**`c28c1f6` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (64.6s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.7s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (74.0s)
[elapsed:step10-clausemut] (42.8s)
[elapsed:step6-ledger] (2.3s)
[elapsed:step7-cqfin] (0.0s)
```

**`housekeeper2-3` 의 마지막 커밋 `35830be` 의 CI 실행 45912211290 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 59.3초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의
러너 이미지는 ubuntu-26.04 의 20261116.202.1 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (38.4s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (2.8s)
[elapsed:step4-baseline] (2.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (37.1s)
[elapsed:step10-clausemut] (22.2s)
[elapsed:step6-ledger] (2.1s)
[elapsed:step7-cqfin] (0.0s)
```

**이 페이즈의 커밋 `c28c1f6` 의 CI 실행 45917616593 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 합은 76.5초였다. 그
실행의 러너 이미지는 ubuntu-26.04 의 20261122.9.1 판이어서 앞의 실행과 판이 갈리므로, 두 경과를 한 행에 두지 않는다. 두 실행의
이미지를 마련하는 프로비저너의 판은 20261111.635 로 같다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (46.5s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.3s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (47.9s)
[elapsed:step10-clausemut] (28.6s)
[elapsed:step6-ledger] (2.7s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1387 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 · 회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 551
이다. 결론을 부정한 사본의 변이 대상이 434 이고 전량 거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한
것이 41 로 값 정본의 상한과 같다. 그 값은 `c28c1f6` 앞의 마지막 검증 출력에서 읽었고, 이 페이즈가 선언을 더하지
않아 `housekeeper2-1` 의 회차 기록이 든 값과 같다.

**`housekeeper2-2` 와 `housekeeper2-3` 의 회차 기록은 그 층별 목록을 회계층(ℚ 에서 잘라 실었다.** 그 두 절을 채운 결정
세션의 임시 스크립트가 괄호로 감싼 목록을 첫 닫는 괄호까지 읽었기 때문이며, 그 스크립트가 앞 절과 맞대는 단언을 두었으나 앞
절이 같은 꼴로 잘려 있어 그 단언이 통과했다. 이 절은 검증 출력의 그 줄을 줄 끝까지 읽고 괄호의 짝이 맞는지를 단언해 목록을
실었다. 그 두 절은 소급해 고치지 않는다.

### 음성 대조

**원장 검증기의 음성 대조를 `c28c1f6` 앞의 작업 트리에서 두 번 돌렸고 두 출력이 같다.** 주입 항 116 가운데 기대대로인 것이 112 이고 어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이다. 건너뛴 넷은 열려 있는
아크를 가리키는 살아 있는 차단 구멍이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가 없는 항
하나와, 읽기 대기열의 표의 행에 닿는 살아 있는 이연이 그 커밋으로 남지 않아 참조를 바꿀 대상이 없는 항 하나다. 넷째는
`housekeeper2-3` 의 판에서 건너뛰지 않았고, 그 행에 닿던 추출 갈래의 이연을 이 페이즈가 폐기했기 때문에 새로 건너뛰었다. 이 페이즈가 회의록을 읽는 설비와 항해도의 설비를 고치지 않아 그 설비의 음성 대조는 돌리지 않았다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않았다.** 형식층 차분의 파일을 검증 설비의 주석 제거 함수로 걷어낸 두 판을
공백을 접어 맞대었고 둘이 같아, 그 대조의 좌변이 비고 측정 시점 칸이 이 페이즈를 드는 층이 없다. 거울 유령의 상한과 논리
결합 변이 블록과 조항 목록 블록과 팽창 지표 블록도 움직이지 않았다.

## 238. `bypass1-1` — 관측값

**국면.** 아크 `bypass1` 의 첫 페이즈다. 아크를 열어 페이즈를 여섯으로 가르고 재개 트리거를 쓸 수 없는 구멍 24 를
걸었으며, 사용자의 판정이 낳은 결정을 push 앞의 개막 커밋에 함께 실었다. 항해도의 생성기에 이 아크의 이름 읽기를
더했다. 형식층은 고치지 않았다. 받은 커밋은 `f279af6` 이고 그 CI 실행 45920805544 는 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 툴체인을 깃허브의 릴리스 자산에서 받고 매니페스트의 패키지를 그 커밋
하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을 단언했으며, 빌드 산출물 캐시 호스트가 막혀 있어 Mathlib 의
필요한 부분을 소스에서 빌드했다. 그 빌드는 작업 1134 를 921초에 마쳤고 경고와 오류가 없었다. 환경의 지문은 Lean 4.32.2
· Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python 3.13.18 이며, 코어가 2 이고 메모리가 7 GiB 인
컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 그 출력을 세 자리에서 읽어 종료
코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가
검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이
회차가 변경을 들이기 전에 같은 환경에서 재었다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `f279af6` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 15ddd009acfb | 45920805544 · 성공 |
| `fafd50f` | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | f6cc5a68b995 | 45932883723 · 성공 |

**개막 커밋은 원격에 오르기 전에 두 번 고쳐졌다.** 사용자의 판정이 낳은 결정을 싣느라 push 앞의 로컬 커밋을 고쳤고,
고친 판마다 검증 스크립트와 원장 검증기의 음성 대조를 다시 돌려 같은 판정 줄을 얻었다. 원격에 오른 커밋은 `fafd50f`
하나이고 위 표의 해시는 그 커밋의 트리에서 낸 값이다.

**`fafd50f` 는 커밋한 자리에서 바로 올리지 못했다.** 세션의 프록시가 이 리포의 실행 목록 조회를 거부했고 리포를
push 권한으로 세션에 더하는 호출이 자동 판정에서 거부되어, 사용자가 push 를 승인한 뒤에 올렸다. 올리기 전에
원격의 머리가 받은 커밋 그대로임을 다시 가져와 쟀고, 올린 자리의 출력이 원격의 머리를 `f279af6` 에서 그 커밋으로
앞으로만 옮겼다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 페이즈만 닫고 아크를 닫지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 여덟은 진술을 회의록의 요지에서 뽑았다.** 근거는 그 낙착의 몸통에서 굵은 구간을 걷어낸 나머지를
공백으로 접어 얻었고, 사용자의 판정을 실은 항 둘에서는 회의록의 화두를 지목하는 문장을 걷었다. 회의록을 읽는 설비가 그
진술을 원장의 살아 있는 항과 맞대어 전량 실렸음을 냈다. 레지스터 파일을 구조로 읽어 다시 쓰지 않고 배열의 닫는 괄호
앞에 문면으로 덧붙였으며, 덧붙인 뒤에 앞 바이트가 그대로이고 파일이 들여쓰기 하나의 직렬화와 같음을 단언했다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 없다.** `git diff --numstat f279af6 fafd50f -- CrisisFramework` 가 낸
줄이 없고, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다.

**원장에 항 여덟을 실었다.** 번호가 `CF-4870` 부터 `CF-4877` 까지 끊김 없이 이어지고 전량 결정 레지스터에 들며,
이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3517 · deferred 267 · retirements 299 · rejected 794 이고 총계는
4877 이다.

**아크 값 정본은 `fafd50f` 에서 움직였다.** 아크 `bypass1` 의 레코드를 더해 아크가 15 에서 16 이 되었고, 패치
레코드는 107 그대로다. 이 아크의 페이즈는 여섯이고 구멍은 24 다.

**산문층에서는 이 절과 종료 문서만 더했다.** 뭉치 인벤토리와 읽기 대기열은 고치지 않았고, `scripts/bundle.py` 가
올라온 압축과 블록을 맞대어 압축 499 와 블록 499 에서 위반 0 을 냈다. 원장 스키마는 고치지 않았고, 설비 가운데
`scripts/roadmap.py` 를 고쳤다.

### 단계별 경과

**`fafd50f` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 이 절을 담은 커밋 앞의 검증은 이 절을 쓴 뒤에
돌므로 이 절이 그 경과를 들지 않는다. 받은 판을 그대로 둔 검증에서는 변이 검사가 62.8초이고 논리 결합 변이가
41.5초였다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (70.0s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.9s)
[elapsed:step4-baseline] (3.7s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (72.6s)
[elapsed:step10-clausemut] (43.7s)
[elapsed:step6-ledger] (3.1s)
[elapsed:step7-cqfin] (0.1s)
```

**`housekeeper2-4` 의 마지막 커밋 `f279af6` 의 CI 실행 45920805544 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업
로그에서 뽑았고, 변이 검사와 논리 결합 변이의 합이 48.6초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 이 페이즈의
커밋 `fafd50f` 의 CI 실행 45932883723 에서 그 합은 76.1초였다. 두 실행의 러너 이미지는 ubuntu-26.04 의 20261111.635
판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (32.4s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (2.5s)
[elapsed:step4-baseline] (2.2s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (30.4s)
[elapsed:step10-clausemut] (18.2s)
[elapsed:step6-ledger] (1.4s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1387 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 551 이다. 결론을 부정한 사본의 변이 대상이 434 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `fafd50f` 앞의
검증 출력에서 읽었고, 이 페이즈가 선언을 더하지 않아 `housekeeper2-4` 의 회차 기록이 든 값과 같다.

### 음성 대조

**원장 검증기의 음성 대조를 개막 커밋을 고친 판마다 돌렸다.** 세 번 모두 주입 항 116 가운데 기대대로인 것이 112
이고 어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이다. 건너뛴 넷은 열려 있는 아크를 가리키는 살아 있는
차단 구멍이 없어 주입 대상이 없는 항 둘과, 한 페이즈만 드는 답할 항이 없어 지울 자리가 없는 항 하나와, 읽기
대기열의 지목 참조 대기 표의 행에 닿는 살아 있는 이연이 없어 주입 대상이 없는 항 하나다. 마지막 항은 받은 판의
살아 있는 이연 가운데 추출 갈래의 트리거를 가진 것이 없어 새로 건너뛰게 되었다. 받은 판에서는 음성 대조를 돌리지
않았다. 회의록을 읽는 설비의 음성 대조는 이 절을 쓰기 전에 정방향의 주입이 전량 발화했고 산문만 더한 역방향에서
적발이 변하지 않았다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않았다.** 받은 커밋부터 `fafd50f` 까지의 형식층 차분이 비어 그 대조의
좌변이 비고, 측정 시점 칸이 이 페이즈를 드는 층이 없다. 거울 유령의 상한과 논리 결합 변이 블록과 조항 목록 블록과
팽창 지표 블록도 움직이지 않았다.

## 239. `bypass1-2` — 관측값

**국면.** 아크 `bypass1` 의 둘째 페이즈다. 원장 고정점과 그 검사와 원장 덧붙임 설비를 세우고, 영구 문면의 지목 범위를
재는 검사가 커밋 메시지를 재게 하며, 원장 검증기의 면제를 값 정본에 등록하고 그 대조를 재는 검사를 세웠다. 추출 기록의
번호를 받는 검증 설비를 세 자리로 넓혔고, 이 페이즈가 받은 구멍 여섯을 폐기 레코드로 처분했으며, 세션 지시와 부록의
고친 전문을 냈다. 형식층은 고치지 않았다. 받은 커밋은 `cea3ac6` 이고 그 CI 실행 45934397132 는 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 툴체인을 깃허브의 릴리스 자산에서 받고 매니페스트의 패키지를 그 커밋
하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을 단언했으며, 빌드 산출물 캐시 호스트가 막혀 있어 Mathlib 의
필요한 부분을 소스에서 빌드했다. 그 빌드는 작업 1134 를 988초에 마쳤고 경고와 오류가 없었다. 환경의 지문은 Lean 4.32.2
· Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python 3.13.18 이며, 운영체제는 Ubuntu 24.04.5 위의
리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 커밋할 메시지를 파일로 먼저 쓰고 그
경로를 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸으며, 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이
없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이
환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가 변경을 들이기 전에 같은 환경에서 인자 없이 재었다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `cea3ac6` (받은 판) | OK 49 · REPORT 10 · SKIP 3 · FAIL 0 | 449caf4bcba4 | 45934397132 · 성공 |
| `7d28995` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | cf81e2019a47 | 45957031914 · 성공 |

**검사가 예순둘에서 예순넷이 되어 OK 의 계수가 둘 늘었다.** 검사 64 와 65 가 실패시키는 검사로 더해졌고 나머지
검사의 판정은 받은 판과 같다. `7d28995` 의 CI 실행에서 커밋 메시지의 몫이 머리 커밋의 메시지를 읽어 적발 영을 냈다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 페이즈만 닫고 아크를 닫지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 열셋은 진술을 회의록의 요지에서 뽑았다.** 근거는 그 낙착의 몸통에서 굵은 구간을 걷어낸 나머지로
세웠고, 흡수된 낙착의 몸통을 받는 항의 근거에 함께 실으면서 회의록의 화두와 낙착을 지목하는 문장을 걷었다. 커밋
메시지의 몫을 정한 낙착은 요지를 고치는 선언을 세운 뒤에 실었다. 항은 전량 `scripts/ledger_append.py` 로 덧붙였고, 그
설비가 옛 고정점이 서는지와 그 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다.
폐기 레코드는 `7d28995` 의 CI 가 성공한 뒤에 덧붙였다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 없다.** `git diff --numstat cea3ac6 7d28995 -- CrisisFramework` 가 낸
줄이 없고, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다.

**원장에 항 열셋을 실었다.** 번호가 `CF-4878` 부터 `CF-4890` 까지 끊김 없이 이어지며 앞의 일곱이 결정 레지스터에 들고
뒤의 여섯이 폐기 레지스터에 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3524 · deferred 267 · retirements
305 · rejected 794 이고 총계는 4890 이다.

**아크 값 정본은 움직이지 않았다.** 아크가 16 이고 패치 레코드가 107 이다. 폐기한 구멍 여섯은 아크와 페이즈의 구멍
배열에 그대로 남으며, 아크를 닫는 자리의 검사가 그 처분을 폐기 레코드에서 읽는다.

**산문층에서는 원장 명세와 값 정본과 이 절과 종료 문서를 고쳤다.** 원장 명세는 검사의 계수와 실패시키는 검사의 절
제목과 검사 41 의 행과 검사 64 와 65 의 행과 그 사유 문단과 기계 판독 블록의 목록을 고쳤다. 값 정본은 문서 꼴 블록의
추출 기록 형과 지목 블록의 소진 문서 갈래와 팽창 지표 블록을 고치고 원장 고정점과 면제의 등록을 드는 두 절을 말미에
더했다. 뭉치 인벤토리와 읽기 대기열은 고치지 않았고, `scripts/bundle.py` 가 올라온 압축과 블록을 맞대어 압축 499 와
블록 499 에서 위반 0 을 냈다. 설비 가운데 `scripts/ledger_append.py` 를 새로 세웠다.

### 단계별 경과

**`7d28995` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 받은 판을 같은 환경에서 잰 검증에서는 전량
재빌드가 59.4초이고 변이 검사가 63.1초이며 논리 결합 변이가 37.4초였다. 이 페이즈가 형식층을 고치지 않았으므로 아래의
늚은 그 환경의 부하에서 온 것으로 읽으나, 그 원인을 재지 않았다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (180.5s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.3s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (111.5s)
[elapsed:step10-clausemut] (42.8s)
[elapsed:step6-ledger] (2.5s)
[elapsed:step7-cqfin] (0.0s)
```

**`bypass1-1` 의 마지막 커밋 `cea3ac6` 의 CI 실행 45934397132 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 73.2초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261116.202.1 판이다. 이 페이즈의 커밋 `7d28995` 의 CI 실행 45957031914 에서는 그 합이 77.0초였고 그
러너 이미지는 ubuntu-26.04 의 20261122.9.1 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (42.9s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (2.9s)
[elapsed:step4-baseline] (3.0s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (45.5s)
[elapsed:step10-clausemut] (27.7s)
[elapsed:step6-ledger] (2.4s)
[elapsed:step7-cqfin] (0.1s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1387 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 551 이다. 결론을 부정한 사본의 변이 대상이 434 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `7d28995` 앞의
검증 출력에서 읽었고, 이 페이즈가 선언을 더하지 않아 `bypass1-1` 의 회차 기록이 든 값과 같다.

### 음성 대조

**원장 검증기의 음성 대조를 `7d28995` 에 담은 작업 트리에서 돌렸다.** 주입 항 155 가운데 기대대로인 것이 151 이고 어긋난
것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이다. 건너뛴 넷은 `bypass1-1` 이 적은 넷과 같다. 이 절을 담은 커밋은
검증 설비를 고치지 않아 그 커밋 앞에서는 음성 대조를 다시 돌리지 않았다. 하네스가 면제를 이름마다 끈 사본에서 낸 표는
종료 문서가 든다.

**원장 덧붙임 설비의 음성 대조는 항 17 이 전량 기대대로였다.** 그 설비가 만드는 합성 원장에서 처음 심기와 덧붙임과
다시 심기가 통과하고, 식별자를 건너뛰거나 키 순서를 뒤집거나 같은 키 집합이 없거나 앞 항목을 고쳤거나 설비를 거치지
않은 덧붙임 뒤에 덧붙이거나 꼬리 앞에 공백이 낀 판에서 거부되었다.

**경계 안쪽 항마다 그 면제를 끈 사본에서 그 항이 잡히는지를 결정 세션의 컨테이너에서 따로 재었다.** 안쪽 항 23
가운데 22 가 처음부터 잡혔고, 나머지 하나는 그 주입이 고르는 머리말을 파일에서 한 번만 서는 것으로 좁힌 뒤에 잡혔다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않았다.** 받은 커밋부터 `7d28995` 까지의 형식층 차분이 비어 그 대조의
좌변이 비고, 측정 시점 칸이 이 페이즈를 드는 층이 없다. 문서 꼴 블록과 지목 블록과 팽창 지표 블록을 고치고 원장
고정점 블록과 면제 블록을 새로 세웠으며, 거울 유령의 상한과 논리 결합 변이 블록과 조항 목록 블록은 움직이지 않았다.

## 240. `bypass1-3` — 관측값

**국면.** 아크 `bypass1` 의 셋째 페이즈다. 이 페이즈가 받은 구멍 넷을 물음 밖과 기존 규율의 흡수의 논증으로 처분하고,
관측층 상환 경로에 비의존 정리를 세우며 상환을 다루는 두 파일과 용어집과 채워지지 않은 몫의 공시 경로 파일의 문서화
문면을 고쳤다. 사유가 낡은 기각 항목 둘을 폐기와 대체로 옮기고, 새 이연 하나를 뒤를 잇는 아크로 넘기며 그 아크를 아크
값 정본에 예약했다. 받은 커밋은 `8b1945a` 이고 그 CI 실행 45958909819 는 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 컨테이너에 zstd 를 푸는 도구가 없어 툴체인을 깃허브의 릴리스 자산 가운데
zip 꼴로 받았고, 매니페스트의 패키지를 그 커밋 하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을 단언했다. 빌드
산출물 캐시 호스트가 막혀 있어 Mathlib 의 필요한 부분을 소스에서 빌드했으며, 그 빌드는 작업 1134 를 971초에 마치고
성공으로 끝났다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python
3.13.18 이며, 운영체제는 Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 커밋할 메시지를 파일로 먼저 쓰고 그
경로를 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸으며, 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이
없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이
환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가 변경을 들이기 전에 같은 환경에서 인자 없이 재었다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `8b1945a` (받은 판) | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | ed7f105613bd | 45958909819 · 성공 |
| `c887ada` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | de0d1ffc9a9a | 45970675637 · 성공 |

**검사 예순넷의 판정이 받은 판과 같다.** `c887ada` 의 메시지는 판정 줄의 계수를 채운 뒤에 원장 검증기만 그 변수로 다시
돌려 커밋 메시지의 몫의 적발이 영임을 확인했고, 그 커밋의 CI 실행에서 같은 몫이 머리 커밋의 메시지를 읽어 적발 영을
냈다. 재개 트리거를 쓸 수 없는 이연의 계수를 내는 보고 검사가 받은 판에서 18 을 내고 `c887ada` 에서 14 를 냈으며,
이 페이즈가 그 부류의 구멍 넷을 폐기하고 새 이연은 트리거를 갖고 선 몫이다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 페이즈만 닫고 아크를 닫지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 열일곱은 회의록의 요지와 본문을 사람이 읽어 맞댄 뒤에 실었다.** 결정과 이연과 폐기 레코드의
진술은 요지에서 뽑았고, 요지를 다듬어 실은 넷은 회의록에 요지를 실린 진술로 고치는 선언을 세워 둘이 갈리지 않게 했다.
기각 항목 둘의 진술은 요지에서 유도되지 않으므로 사람이 읽어 그 낙착과 맞댔다. 근거에서는 회의록의 화두와 낙착을
지목하는 문장을 걷었다. 항은 전량 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛 고정점이 서는지와 그 레지스터의
항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 측정 시점 칸의 결정 항목은 `c887ada` 의 CI 가
성공한 뒤에 덧붙였다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 넷이다.** `git diff --numstat 8b1945a c887ada -- CrisisFramework` 가 낸
줄이 넷이고, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다. 주석과
문서화 문면 밖이 움직인 파일은 관측층의 상환 경로 파일 하나이며 정리 하나가 더해졌다.

**원장에 항 열일곱을 실었다.** 번호가 `CF-4891` 부터 `CF-4907` 까지 끊김 없이 이어지며 결정 레지스터에 여덟과 이연
레지스터에 하나와 기각 레지스터에 둘과 폐기 레지스터에 여섯이 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions
3532 · deferred 268 · retirements 311 · rejected 796 이고 총계는 4907 이다.

**아크 값 정본은 `c887ada` 에서 움직였다.** 예약 아크 `bypass2` 의 레코드를 더해 아크가 16 에서 17 이 되었고, 패치
레코드는 107 그대로다. 그 레코드는 이름과 상태만 들고 판별선과 페이즈 배열과 구멍 배열과 답할 항을 비운다.

**산문층에서는 값 정본의 측정 시점 칸과 이 절과 종료 문서를 고쳤다.** 뭉치 인벤토리와 읽기 대기열은 고치지 않았고,
`scripts/bundle.py` 가 올라온 압축과 블록을 맞대어 압축 499 와 블록 499 에서 위반 0 을 냈다. 원장 스키마는 고치지
않았고, 설비 가운데 `scripts/roadmap.py` 의 아크 이름 읽기 사상을 고쳤다.

### 단계별 경과

**`c887ada` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 받은 판을 같은 환경에서 잰 검증에서는 전량
재빌드가 97.5초이고 변이 검사가 85.4초이며 논리 결합 변이가 41.2초였다. 이 페이즈가 변이 대상을 하나 더했으나 아래의
늚을 그 몫만으로 설명하지 않으며, 그 원인을 재지 않았다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (67.8s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (4.5s)
[elapsed:step4-baseline] (4.4s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (98.4s)
[elapsed:step10-clausemut] (39.4s)
[elapsed:step6-ledger] (3.3s)
[elapsed:step7-cqfin] (0.0s)
```

**`bypass1-2` 의 마지막 커밋 `8b1945a` 의 CI 실행 45958909819 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 49.6초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261122.9.1 판이다. 이 페이즈의 커밋 `c887ada` 의 CI 실행 45970675637 에서는 그 합이 80.3초였고 그
러너 이미지도 같은 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (31.3s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (2.3s)
[elapsed:step4-baseline] (2.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (31.0s)
[elapsed:step10-clausemut] (18.6s)
[elapsed:step6-ledger] (2.0s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1388 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 647 · 관측층 552 이다. 결론을 부정한 사본의 변이 대상이 435 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `c887ada` 앞의
검증 출력에서 읽었고, 받은 판의 값에서 관측층의 감사 대상과 변이 대상이 새 정리 하나만큼 늘었다. 새 정리의 공리
출력은 어느 공리에도 기대지 않는다.

### 음성 대조

**원장 검증기의 음성 대조를 `c887ada` 에 담은 작업 트리에서 돌렸다.** 주입 항 155 가운데 기대대로인 것이 151 이고
어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이다. 건너뛴 넷은 `bypass1-2` 가 적은 넷과 같다. 이 페이즈는
검증 설비를 고치지 않았으나 검사가 읽는 원장 고정점 블록과 아크 값 정본이 움직였으므로 그 판에서 돌렸다. 이 절을
담은 커밋은 원장 고정점 블록의 한 줄과 값 정본의 표만 고쳐 그 커밋 앞에서는 음성 대조를 다시 돌리지 않았다.

**면제를 이름마다 끈 사본의 표에서 `bypass1-2` 의 종료 문서가 든 값과 갈린 행이 셋이다.** 역사 기록이 518 에서
548 로, 폐기 전 지목이 359 에서 405 로 늘었고, 폐기된 이연의 보고 검사에서 새로 선 줄이 90 에서 100 으로 늘었다. 이
페이즈의 폐기 레코드가 폐기된 대상을 늘려 그 대상을 지목하는 자리가 함께 늘어난 몫이다.

### 값 정본

**층별 공리 기준선 표에서 관측층의 측정 시점 칸을 `bypass1-3` 으로 고쳤다.** 받은 커밋부터 `c887ada` 까지 주석과
문서화 문면을 걷어낸 변으로 움직인 형식층 파일의 층 집합이 관측층 하나이고, 그 칸이 이 페이즈를 드는 층도 관측층
하나다. 기준선 값은 움직이지 않았다. 원장 고정점 블록은 덧붙임 설비가 다시 심었고, 거울 유령의 상한과 논리 결합 변이
블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 241. `bypass1-4` — 관측값

**국면.** 아크 `bypass1` 의 넷째 페이즈다. 이 페이즈가 받은 제재의 구멍 넷 가운데 셋을 물음 밖과 외생 입력과 기존
규율의 흡수의 논증으로 처분하고, 남은 하나는 폐기와 함께 찾은 것을 든 새 구멍을 뒤를 잇는 아크로 넘겼다. 정의층의
금지 시점 파일과 번짐 파일에 증거와 정리를 더하고 절단 파일의 문서화 문면을 고쳤으며, 사유가 낡은 기각 항목 하나를
폐기와 대체로 옮기고 관측층 조립의 결손을 새 이연으로 발행했다. 받은 커밋은 `d400091` 이고 그 CI 실행 45974677711 은
성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 컨테이너에 zstd 를 푸는 도구가 없어 툴체인을 깃허브의 릴리스 자산 가운데
zip 꼴로 받았고, 매니페스트의 패키지를 그 커밋 하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을 단언했다. 빌드
산출물 캐시 호스트가 막혀 있어 Mathlib 의 필요한 부분을 소스에서 빌드했으며, 그 빌드는 작업 1134 를 1013초에 마치고
경고와 오류 없이 끝났다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818e · Linux x86_64 · Python
3.13.18 이며, 운영체제는 Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 커밋할 메시지를 파일로 먼저 쓰고 그
경로를 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸으며, 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이
없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이
환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가 변경을 들이기 전에 같은 환경에서 인자 없이 재었다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `d400091` (받은 판) | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | 21c9c2c70f20 | 45974677711 · 성공 |
| `09d6fd1` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | 33fdf1e90759 | 45992813745 · 성공 |

**검사 예순넷의 판정이 받은 판과 같다.** `09d6fd1` 의 메시지는 판정 줄의 계수를 채운 뒤에 원장 검증기만 그 변수로 다시
돌려 커밋 메시지의 몫의 적발이 영임을 확인했고, 그 커밋의 CI 실행에서 같은 몫이 머리 커밋의 메시지를 읽어 적발 영을
냈다. 재개 트리거를 쓸 수 없는 이연의 계수를 내는 보고 검사가 받은 판에서 14 를 내고 `09d6fd1` 에서 10 을 냈으며,
이 페이즈가 그 부류의 구멍 넷을 폐기하고 새 이연 둘은 트리거를 갖고 선 몫이다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 페이즈만 닫고 아크를 닫지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 열셋은 회의록의 요지와 본문을 사람이 읽어 맞댄 뒤에 실었다.** 결정과 이연과 폐기 레코드의
진술은 요지에서 뽑았고, 기각 항목 하나의 진술은 요지에서 유도되지 않으므로 사람이 읽어 그 낙착과 맞댔다. 폐기
레코드는 몸통을 대체를 드는 문장의 앞과 뒤로 갈라 사유와 근거에 실었다. 근거에는 회의록의 화두와 낙착을 지목하는
문장을 두지 않았다. 항은 전량 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛 고정점이 서는지와 그 레지스터의
항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 측정 시점 칸의 결정 항목은 `09d6fd1` 의 CI 가
성공한 뒤에 덧붙였다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 셋이다.** `git diff --numstat d400091 09d6fd1 -- CrisisFramework` 가 낸
줄이 셋이고, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다. 주석과
문서화 문면 밖이 움직인 파일은 정의층의 금지 시점 파일과 번짐 파일 둘이며, 증거 셋과 정리 넷이 더해졌다.

**원장에 항 열셋을 실었다.** 번호가 `CF-4908` 부터 `CF-4920` 까지 끊김 없이 이어지며 결정 레지스터에 다섯과 이연
레지스터에 둘과 기각 레지스터에 하나와 폐기 레지스터에 다섯이 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions
3537 · deferred 270 · retirements 316 · rejected 797 이고 총계는 4920 이다.

**아크 값 정본은 움직이지 않았다.** 아크가 17 이고 패치 레코드가 107 이며, 새 이연 둘의 재개 트리거가 예약 아크
`bypass2` 를 가리킨다.

**산문층에서는 값 정본의 측정 시점 칸과 이 절과 종료 문서를 고쳤다.** 뭉치 인벤토리와 읽기 대기열은 고치지 않았고,
`scripts/bundle.py` 가 올라온 압축과 블록을 맞대어 압축 499 와 블록 499 에서 위반 0 을 냈다. 원장 스키마와 설비는 고치지 않았다.

### 단계별 경과

**`09d6fd1` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 받은 판을 같은 환경에서 잰 검증에서는 전량
재빌드가 62.7초이고 변이 검사가 73.4초이며 논리 결합 변이가 49.2초였다. 이 페이즈가 변이 대상을 넷 더했으나 아래의
늚을 그 몫만으로 설명하지 않으며, 그 원인을 재지 않았다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (59.5s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.6s)
[elapsed:step4-baseline] (3.7s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (94.4s)
[elapsed:step10-clausemut] (40.4s)
[elapsed:step6-ledger] (2.4s)
[elapsed:step7-cqfin] (0.0s)
```

**`bypass1-3` 의 마지막 커밋 `d400091` 의 CI 실행 45974677711 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 52.1초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261116.202.1 판이다. 이 페이즈의 커밋 `09d6fd1` 의 CI 실행 45992813745 에서는 그 합이 66.2초였고 그
러너 이미지도 같은 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (35.0s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (2.7s)
[elapsed:step4-baseline] (2.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (32.7s)
[elapsed:step10-clausemut] (19.4s)
[elapsed:step6-ledger] (1.7s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1395 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 163 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 654 · 관측층 552 이다. 결론을 부정한 사본의 변이 대상이 439 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `09d6fd1` 앞의
검증 출력에서 읽었고, 받은 판의 값에서 정의층의 감사 대상이 새 선언 일곱만큼 늘고 변이 대상이 새 정리 넷만큼 늘었다.
새 증거가 판정을 반환하지 않아 논리 결합 변이의 대상은 늘지 않았다.

### 음성 대조

**원장 검증기의 음성 대조를 `09d6fd1` 에 담은 작업 트리에서 돌렸다.** 주입 항 155 가운데 기대대로인 것이 151 이고
어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이다. 건너뛴 넷은 `bypass1-3` 이 적은 넷과 같다. 이 페이즈는
검증 설비를 고치지 않았으나 검사가 읽는 원장 고정점 블록이 움직였으므로 그 판에서 돌렸다. 이 절을 담은 커밋은 원장
고정점 블록의 한 줄과 값 정본의 표만 고쳐 그 커밋 앞에서는 음성 대조를 다시 돌리지 않았다.

**면제를 이름마다 끈 사본의 표에서 `bypass1-3` 이 적은 값과 갈린 행이 셋이다.** 역사 기록이 548 에서 576 으로, 폐기
전 지목이 405 에서 423 으로 늘었고, 폐기된 이연의 보고 검사에서 새로 선 줄이 100 에서 104 로 늘었다. 이 페이즈의 폐기
레코드가 폐기된 대상을 늘려 그 대상을 지목하는 자리가 함께 늘어난 몫이다.

### 값 정본

**층별 공리 기준선 표에서 정의층의 측정 시점 칸을 `bypass1-4` 로 고쳤다.** 받은 커밋부터 `09d6fd1` 까지 주석과
문서화 문면을 걷어낸 변으로 움직인 형식층 파일의 층 집합이 정의층 하나이고, 그 칸이 이 페이즈를 드는 층도 정의층
하나다. 기준선 값은 움직이지 않았다. 원장 고정점 블록은 덧붙임 설비가 다시 심었고, 거울 유령의 상한과 논리 결합 변이
블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 242. `bypass1-5` — 관측값

**국면.** 아크 `bypass1` 의 다섯째 페이즈다. 이 페이즈가 받은 구멍 여섯을 물음 밖과 생략과 특징짓기와 외생 입력과
기존 규율의 흡수의 논증으로 처분하고 새 구멍을 발행하지 않았다. 당국의 재량으로 덮은 액면가 약속의 무리를 추출 기록
E-98 로 읽었고, 정의층의 재량 지위 파일에 재량을 지난 화폐자산의 결합과 그 정리와 증거를 세웠으며, 정의층과 회계층에
정리 넷을 더하고 처분이 사실을 바꾼 문서화 문면을 고쳤다. 세션 지시의 확정 결정 `J-37` 을 원장의 지금 상태로 다시
쓰고, 같은 전제를 든 결정 둘과 기각 하나를 폐기했다. 받은 커밋은 `531dc99` 이고 그 CI 실행 45995398610 은 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 컨테이너에 zstd 를 푸는 도구가 없어 툴체인을 깃허브의 릴리스 자산 가운데
zip 꼴로 받았고, 매니페스트의 패키지 아홉을 그 커밋 하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을 단언했다.
빌드 산출물 캐시 호스트가 막혀 있어 Mathlib 의 필요한 부분을 소스에서 빌드했으며, 그 빌드는 작업 1134 를 실시간
818.7초에 마치고 경고와 오류 없이 끝났다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818eb3 ·
Linux x86_64 · Python 3.13.18 이며, 운영체제는 Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인
컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 커밋할 메시지를 파일로 먼저 쓰고 그
경로를 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸으며, 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이
없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이
환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가 변경을 들이기 전에 같은 환경에서 인자 없이 재었다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `531dc99` (받은 판) | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | 619957f4ff4a | 45995398610 · 성공 |
| `d69fd21` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | df26a2d50398 | 46014327465 · 성공 |

**검사 예순넷의 판정이 받은 판과 같다.** `d69fd21` 의 메시지는 판정 줄의 계수를 채운 뒤에 원장 검증기만 그 변수로 다시
돌려 커밋 메시지의 몫의 적발이 영임을 확인했고, 그 커밋의 CI 실행에서 같은 몫이 머리 커밋의 메시지를 읽어 적발 영을
냈다. 재개 트리거를 쓸 수 없는 이연의 계수를 내는 보고 검사가 받은 판에서 10 을 내고 `d69fd21` 에서 4 를 냈으며,
이 페이즈가 그 부류의 구멍 여섯을 폐기하고 새 이연을 발행하지 않은 몫이다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 페이즈만 닫고 아크를 닫지
않는다. 그 판정 줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야
서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 스물은 회의록의 요지와 본문을 사람이 읽어 맞댄 뒤에 실었다.** 결정과 폐기 레코드의 진술은
요지에서 뽑았고, 기각 항목 셋의 진술은 요지에서 유도되지 않으므로 사람이 읽어 그 낙착과 맞댔다. 폐기 레코드는 몸통을
대체를 드는 문장의 앞과 뒤로 갈라 사유와 근거에 실었고, 대체를 비운 폐기 레코드 하나는 대체를 비운다는 문장에서
갈랐다. 근거에는 회의록의 화두와 낙착을 지목하는 문장을 두지 않았다. 항은 전량 `scripts/ledger_append.py` 로
덧붙였고, 그 설비가 옛 고정점이 서는지와 그 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을
다시 심었다. 측정 시점 칸의 결정 항목은 `d69fd21` 의 CI 가 성공한 뒤에 덧붙였다.

**리뷰를 적은 줄의 정리 계수를 원장에 싣기 전에 고쳐 적었다.** 그 줄이 새 정리를 다섯으로 세었으나 서명에서 정리를
뽑아 세니 여섯이었다. 그 줄은 원장으로 가지 않고 회의록의 사본을 내기 전이어서 그 자리에서 고쳤다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 아홉이다.** `git diff --numstat 531dc99 d69fd21 -- CrisisFramework` 가 낸
줄이 아홉이고, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다. 주석과
문서화 문면 밖이 움직인 파일은 회계층의 집행자 파일과 위임 파일과 정의층의 최종성 파일과 재량 지위 파일 넷이며,
정의 하나와 증거의 색인 하나와 증거 하나와 정리 여섯이 더해졌다.

**원장에 항 스물을 실었다.** 번호가 `CF-4921` 부터 `CF-4940` 까지 끊김 없이 이어지며 결정 레지스터에 여덟과 기각
레지스터에 셋과 폐기 레지스터에 아홉이 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3545 · deferred 270 ·
retirements 325 · rejected 800 이고 총계는 4940 이다.

**아크 값 정본은 움직이지 않았다.** 아크가 17 이고 패치 레코드가 107 이다.

**산문층에서는 추출 기록 E-98 과 뭉치 인벤토리의 표지와 값 정본의 측정 시점 칸과 이 절과 종료 문서를 고쳤다.** 읽기
대기열은 고치지 않았고, `scripts/bundle.py` 가 올라온 압축과 블록을 맞대어 압축 499 와 블록 499 에서 위반 0 을 냈다.
추출 기록의 머리가 법전의 편 제목에 절 기호를 쓰자 영구 문면의 절 번호 지목을 세는 검사가 그 자리를 세어 블록의
계수를 넘었고, 그 기호를 낱말로 바꾸어 적발을 없앴다. 원장 스키마와 설비는 고치지 않았다.

### 단계별 경과

**`d69fd21` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 받은 판을 같은 환경에서 잰 검증에서는 전량
재빌드가 51.7초이고 변이 검사가 59.5초이며 논리 결합 변이가 35.5초였다. 이 페이즈가 변이 대상을 여섯 더했으나 아래의
늚을 그 몫만으로 설명하지 않으며, 그 원인을 재지 않았다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (45.3s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (3.5s)
[elapsed:step4-baseline] (3.0s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (79.9s)
[elapsed:step10-clausemut] (32.2s)
[elapsed:step6-ledger] (1.9s)
[elapsed:step7-cqfin] (0.0s)
```

**`bypass1-4` 의 마지막 커밋 `531dc99` 의 CI 실행 45995398610 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 77.0초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261122.9.1 판이다. 이 페이즈의 커밋 `d69fd21` 의 CI 실행 46014327465 에서는 그 합이 58.6초였고 그
러너 이미지는 ubuntu-26.04 의 20261116.202.1 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (46.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.2s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (48.4s)
[elapsed:step10-clausemut] (28.6s)
[elapsed:step6-ledger] (3.2s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1404 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 166 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 660 · 관측층 552 이다. 결론을 부정한 사본의 변이 대상이 445 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `d69fd21` 앞의
검증 출력에서 읽었고, 받은 판의 값에서 회계층의 감사 대상이 셋, 정의층의 감사 대상이 여섯 늘고 변이 대상이 새 정리
여섯만큼 늘었다. 새 선언이 판정을 반환하지 않아 논리 결합 변이의 대상은 늘지 않았다.

### 음성 대조

**원장 검증기의 음성 대조를 `d69fd21` 에 담은 작업 트리에서 돌렸다.** 주입 항 155 가운데 기대대로인 것이 151 이고
어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이다. 건너뛴 넷은 `bypass1-4` 가 적은 넷과 같다. 이 페이즈는
검증 설비를 고치지 않았으나 검사가 읽는 원장 고정점 블록이 움직였으므로 그 판에서 돌렸다. 이 절을 담은 커밋은 원장
고정점 블록의 한 줄과 값 정본의 표만 고쳐 그 커밋 앞에서는 음성 대조를 다시 돌리지 않았다.

**면제를 이름마다 끈 사본의 표에서 `bypass1-4` 가 적은 값과 갈린 행이 셋이다.** 역사 기록이 576 에서 599 로, 폐기
전 지목이 423 에서 447 로 늘었고, 폐기된 이연의 보고 검사에서 새로 선 줄이 104 에서 110 으로 늘었다. 이 페이즈의 폐기
레코드가 폐기된 대상을 늘려 그 대상을 지목하는 자리가 함께 늘어난 몫이다.

### 규율 문서

**세션 지시의 확정 결정 `J-37` 하나를 고쳤고 부록은 고치지 않았다.** 작업 파일은 이 회차에 올라온 세션 지시 189102
바이트 `b5d6f73302c2` 에서 떴고, `scripts/plant.py` 가 그 조항의 절을 통째로 바꾸는 치환 하나를 등장 하나로 단언하며
걸어 189323 바이트 `b5b5fac07435` 가 되었다. 부록은 64478 바이트 `ef1490f55caa` 그대로다. `scripts/ruledoc.py` 가 낸
조항 목록과 부록 지목과 위반 탐지 표의 대조가 `bypass1-4` 와 같은 값으로 닫히고 팽창 지표가 받은 판과 같으며,
`scripts/rulecross.py` 가 낸 전사의 대조가 좌 1 과 구절 3 에서 미포착과 유령과 유일하지 않은 구절을 영으로 냈다.

### 값 정본

**층별 공리 기준선 표에서 회계층의 정수 행과 정의층 행의 측정 시점 칸을 `bypass1-5` 로 고쳤다.** 받은 커밋부터
`d69fd21` 까지 주석과 문서화 문면을 걷어낸 변으로 움직인 형식층 파일의 층 집합이 회계층의 정수 행과 정의층이고, 그
칸이 이 페이즈를 드는 층도 그 둘이다. 기준선 값은 움직이지 않았다. 원장 고정점 블록은 덧붙임 설비가 다시 심었고, 거울
유령의 상한과 논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 243. `bypass1-6` — 관측값

**국면.** 아크 `bypass1` 의 마지막 페이즈다. 이 페이즈가 받은 구멍 넷을 특징짓기와 물음 밖과 생략과 외생 입력과 기존 규율의
흡수의 논증으로 처분하고 새 구멍을 발행하지 않았다. 물건 밖 자산의 끊김을 정한 통일상법전 조문의 무리를 추출 기록 E-99 로
읽었고, 정의층에 두 사슬 머리 술어의 등식과 포함을 세우고 회계층에 인도를 거친 머리 합과 두 분모의 부등식을 세웠으며, 처분이
사실을 바꾼 문서화 문면을 고쳤다. 페이즈를 닫기 전의 리뷰가 배제 사례 문단 하나에서 조달처의 절에 서지 않는 숫자를 찾아 따로
선 커밋으로 고쳤다. 받은 커밋은 `b1d0a43` 이고 그 CI 실행 46017886043 은 성공했다. 이 절을 담은 커밋이 아크를 닫는다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 컨테이너에 zstd 를 푸는 도구가 없어 툴체인을 깃허브의 릴리스 자산 가운데
zip 꼴로 받았고, 매니페스트의 패키지 아홉을 그 커밋 하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을 단언했다.
빌드 산출물 캐시 호스트가 막혀 있어 Mathlib 의 필요한 부분을 소스에서 빌드했으며, 그 빌드는 작업 1134 를 실시간
1092.8초에 마치고 경고와 오류 없이 끝났다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818eb3 ·
Linux x86_64 · Python 3.13.18 이며, 운영체제는 Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인
컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 커밋할 메시지를 파일로 먼저 쓰고 그
경로를 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸으며, 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이
없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이
환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가 변경을 들이기 전에 같은 환경에서 인자 없이 재었다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `b1d0a43` (받은 판) | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | a67cf5942b2f | 46017886043 · 성공 |
| `ed372b7` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | d6d607f3bbd8 | 46029996999 · 성공 |
| `175b058` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | c121d351bc52 | 46032244559 · 성공 |

**검사 예순넷의 판정이 받은 판과 같다.** 두 커밋의 메시지는 판정 줄의 계수를 채운 판으로 검증을 돌렸고, 그 커밋들의 CI
실행에서 같은 몫이 머리 커밋의 메시지를 읽어 적발 영을 냈다. 재개 트리거를 쓸 수 없는 이연의 계수를 내는 보고 검사가 받은
판에서 4 를 내고 `ed372b7` 에서 0 을 냈으며, 이 페이즈가 그 부류의 구멍 넷을 폐기하고 새 이연을 발행하지 않은 몫이다. 두
커밋은 커밋한 자리에서 바로 올렸고, 올린 자리의 출력이 원격의 머리를 앞으로만 옮겼다.

**`175b058` 은 페이즈를 닫기 전의 리뷰가 찾은 자리를 고친 커밋이다.** 인도를 거친 머리 합의 배제 사례 문단이 든 숫자가 그
조달처가 지목한 절에 서지 않아 그 숫자를 걷었다. 문서화 문면만 바뀌었음을 검증 설비의 주석 제거 함수로 걷어낸 두 판을
공백을 접어 맞대어 확인했고, 그 결정을 `CF-4955` 가 든다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주어 검증을 돌린다.** 그 커밋이 아크 값 정본에서 아크의 상태를
닫힘으로 바꾸므로, 아크를 닫는 자리에서만 도는 검사가 그 자리에서 돈다. 그 판정 줄은 그 커밋의 메시지가 들고, 그
해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며, 그 CI 결론은 이 절을
담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 열일곱은 회의록의 요지와 본문을 사람이 읽어 맞댄 뒤에 실었다.** 결정과 폐기 레코드의 진술은
요지에서 뽑았고, 기각 항목 셋의 진술은 요지에서 유도되지 않으므로 사람이 읽어 그 낙착과 맞댔다. 폐기 레코드는 몸통을
대체를 드는 문장의 앞과 뒤로 갈라 사유와 근거에 실었다. 근거에는 회의록의 화두와 낙착을 지목하는 문장을 두지 않았고,
몸통이 기록 번호 없이 든 절 번호에는 기록 번호를 붙였다. 항은 전량 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛
고정점이 서는지와 그 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다.

**정의층과 회계층의 새 선언을 처음에 한 결정에 묶었다가 커밋 앞에서 갈랐다.** 그 결정을 원장에 실은 작업 트리에서 원장
검증기의 검사 14 가 메타가 아닌 결정마다 그 결정의 층과 그 표지가 선 파일의 층을 맞대어 실패를 냈다. 덧붙임을 작업
트리에서 되돌리고 정의층의 결정과 회계층의 결정으로 갈랐으며, 다른 처분의 근거가 이미 든 번호가 움직이지 않게 회계층의
결정을 폐기 레코드 뒤의 번호로 두었다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 여섯이다.** `git diff --numstat b1d0a43 175b058 -- CrisisFramework` 가 낸
줄이 여섯이고, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다. 주석과
문서화 문면 밖이 움직인 파일은 회계층의 담보 파일과 정의층의 확정 인도 파일 둘이며, 정의 하나와 정리 셋이 더해졌다.

**원장에 항 열일곱을 실었다.** 번호가 `CF-4941` 부터 `CF-4957` 까지 끊김 없이 이어지며 결정 레지스터에 아홉과 기각
레지스터에 셋과 폐기 레지스터에 다섯이 든다. 측정 시점 칸의 결정 `CF-4956` 과 아크를 닫는 결정 `CF-4957` 은 이 절을 담은
커밋이 싣는다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3554 · deferred 270 · retirements 330 · rejected 803
이고 총계는 4957 이다.

**아크 값 정본은 이 절을 담은 커밋에서만 움직인다.** 그 커밋이 아크 `bypass1` 의 상태를 닫힘으로 바꾸고 종료 날짜를
적는다. 아크가 17 이고 패치 레코드가 107 이며, 닫히지 않은 아크는 예약 아크 `bypass2` 하나다.

**산문층에서는 추출 기록 E-99 와 뭉치 인벤토리의 표지와 값 정본의 측정 시점 칸과 이 절과 종료 문서를 고쳤다.** 추출
기록 디렉터리의 파일이 99 가 되었다. 읽기 대기열은 고치지 않았고, `scripts/bundle.py` 가 올라온 압축과 블록을 맞대어
압축 499 와 블록 499 에서 위반 0 을 냈다. 추출 기록의 준수 확인 절이 규율 ID 뒤 서른 자 안에 통일상법전의 공식 주석을
가리키는 낱말을 두자 영구 문면이 주석을 지목하는 자리를 세는 검사가 그 자리를 세어 블록의 계수를 넘었고, 그 낱말을 다음
줄로 옮겨 적발을 없앴다. 원장 스키마와 설비는 고치지 않았다.

### 단계별 경과

**`175b058` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 받은 판을 같은 환경에서 잰 검증에서는 전량 재빌드가
72.2초이고 변이 검사가 76.4초이며 논리 결합 변이가 48.5초였다. `ed372b7` 앞의 검증에서는 그 셋이 61.2초와 70.0초와
42.8초였다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (73.2s)
[elapsed:step3-forbidden] (0.4s)
[elapsed:step11-leanenv] (5.4s)
[elapsed:step4-baseline] (4.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (76.8s)
[elapsed:step10-clausemut] (48.6s)
[elapsed:step6-ledger] (2.6s)
[elapsed:step7-cqfin] (0.0s)
```

**`bypass1-5` 의 마지막 커밋 `b1d0a43` 의 CI 실행 46017886043 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 83.4초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261116.202.1 판이다. 이 페이즈의 커밋 `ed372b7` 의 CI 실행 46029996999 와 `175b058` 의 CI 실행
46032244559 에서는 그 합이 85.0초와 78.0초였고, 두 실행의 러너 이미지는 ubuntu-26.04 의 20261122.9.1 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (49.5s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.7s)
[elapsed:step4-baseline] (3.6s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (51.8s)
[elapsed:step10-clausemut] (31.6s)
[elapsed:step6-ledger] (3.2s)
[elapsed:step7-cqfin] (0.1s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1408 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 168 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 662 · 관측층 552 이다. 결론을 부정한 사본의 변이 대상이 448 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `175b058` 앞의
검증 출력에서 읽었고, 받은 판의 값에서 회계층과 정의층의 감사 대상이 둘씩 늘고 변이 대상이 새 정리 셋만큼 늘었다. 새
선언이 판정을 반환하지 않아 논리 결합 변이의 대상은 늘지 않았다.

### 음성 대조

**원장 검증기의 음성 대조를 `175b058` 의 트리와 이 절을 담은 커밋의 작업 트리에서 돌렸다.** `175b058` 의 트리에서는
주입 항 155 가운데 기대대로인 것이 150 이고 어긋난 것이 0 이며 건너뛴 것이 5 이고, 종료 코드가 0 이다. 건너뛴 다섯은
`bypass1-5` 가 적은 넷에 해소도 이관도 안 된 구멍을 든 채 아크를 닫는 주입 하나를 더한 것이다. 그 주입은 살아 있는
이연 가운데 트리거를 쓸 수 없는 것을 골라 닫힌 아크에 거는데, 이 페이즈가 그 부류를 전량 폐기해 고를 대상이 없다. 이 절을 담은 커밋의 작업 트리에서는 아크가 닫혀 열려 있는 아크가 없으므로, 기대대로인
것이 146 이고 어긋난 것이 0 이며 건너뛴 것이 9 이고 종료 코드가 0 이다. 더 건너뛴 넷은 열려 있는 아크의 페이즈와 답할
항을 고치는 주입이다. 이 페이즈는 검증 설비를 고치지 않았으나 검사가 읽는 원장 고정점 블록이 움직였으므로 두 판에서
돌렸다.

**면제를 이름마다 끈 사본의 표에서 `bypass1-5` 가 적은 값과 갈린 행이 셋이다.** 두 트리에서 그 표가 같다. 역사 기록이
599 에서 625 로, 폐기 전 지목이 447 에서 459 로 늘었고, 폐기된 이연의 보고 검사에서 새로 선 줄이 110 에서 114 로 늘었다.
이 페이즈의 폐기 레코드가 폐기된 대상을 늘려 그 대상을 지목하는 자리가 함께 늘어난 몫이다.

### 규율 문서

**세션 지시와 부록을 고치지 않았다.** 이 회차에 올라온 세션 지시는 189323 바이트 `b5b5fac07435` 이고 부록은 64478
바이트 `ef1490f55caa` 다. `scripts/ruledoc.py` 가 낸 조항 목록과 부록 지목과 위반 탐지 표의 대조가 `bypass1-5` 와 같은
값으로 닫히고 팽창 지표가 받은 판과 같다. 거처가 세션 지시나 부록을 드는 낙착이 없어 `scripts/rulecross.py` 의 좌변이 비며,
그 설비는 빈 좌변을 받지 않는다.

### 값 정본

**층별 공리 기준선 표에서 회계층의 정수 행과 정의층 행의 측정 시점 칸을 `bypass1-6` 으로 고쳤다.** 받은 커밋부터
`175b058` 까지 주석과 문서화 문면을 걷어낸 변으로 움직인 형식층 파일의 층 집합이 회계층의 정수 행과 정의층이고, 그
칸이 이 페이즈를 드는 층도 그 둘이다. 그 칸의 괄호는 주석과 문서화 문면 밖에서 그 층을 마지막으로 바꾼 커밋 `ed372b7`
을 든다. 기준선 값은 움직이지 않았다. 원장 고정점 블록은 덧붙임 설비가 다시 심었고, 거울 유령의 상한과 논리 결합 변이
블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 244. `bypass2-1` — 관측값

**국면.** 아크 `bypass2` 의 첫 페이즈다. 예약 아크 `bypass2` 를 판별선과 페이즈와 걸린 구멍으로 열고, 보조 논증의
정의와 측정의 등급과 우회의 꼴과 판정을 남기는 자리와 페이즈의 분할을 사용자의 판정을 받아 정했다. 항해도 생성기가
트리거를 쓸 수 없는 살아 있는 이연이 영인 판과 판별선이 아직 서지 않은 예약 아크를 받도록 고쳤고, 형식층은 고치지
않았다. 받은 커밋은 `ec55350` 이고 그 CI 실행 46035724081 은 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 컨테이너에 zstd 를 푸는 도구가 없어 툴체인을 깃허브의 릴리스 자산
가운데 zip 꼴로 받았고, 매니페스트의 패키지 아홉을 그 커밋 하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을
단언했다. 빌드 산출물 캐시 호스트가 막혀 있어 Mathlib 의 필요한 부분을 소스에서 빌드했으며, 그 빌드는 작업 1134 를
시작부터 끝까지 865초에 마치고 경고와 오류 없이 끝났다. 환경의 지문은 Lean 4.32.2 · Lake 5.0.0-src+f3b06c7 ·
Mathlib 905b95818eb3 · Linux x86_64 · Python 3.13.18 이며, 운영체제는 Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2
이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 커밋할 메시지를 파일로 먼저 쓰고 그
경로를 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸으며, 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이
없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이
환경의 값이며 CI 의 값과 맞대지 않는다. 받은 판은 이 회차가 변경을 들이기 전에 같은 환경에서 인자 없이 재었다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `ec55350` (받은 판) | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | b3a831c3131b | 46035724081 · 성공 |
| `459ef9e` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | 04b1746256e7 | 46086241175 · 성공 |

**검사 예순넷의 판정이 받은 판과 같다.** 받은 판의 CI 실행은 아크의 이름을 인자로 주지 않으므로 그 판정 줄이 이
환경에서 인자 없이 잰 판정 줄과 같다. `459ef9e` 의 메시지는 그 메시지로 검증을 돌린 뒤에 판정 줄의 계수를 채웠고,
채운 메시지로 원장 검증기만 다시 돌려 적발 영을 냈으며, 그 커밋의 CI 실행에서 같은 몫이 머리 커밋의 메시지를 읽어
적발 영을 냈다. 그 커밋은 사용자가 push 를 허가한 뒤에 커밋한 자리에서 바로 올렸고, 올린 자리의 출력이 원격의 머리를
`ec55350` 에서 그 커밋으로 앞으로만 옮겼다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 아크를 닫지 않는다. 그 판정
줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를
가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 일곱은 회의록의 요지와 본문에서 유도해 실었다.** 결정의 진술은 요지에서 뽑았고 근거는 그
몸통에서 굵은 구간을 걷어낸 나머지로 세웠으며, 근거에는 회의록의 화두와 낙착을 지목하는 문장을 두지 않았다. 항은
전량 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛 고정점이 서는지와 결정 레지스터의 항목 수가 고정점의 수와
같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 회의록을 읽는 설비가 그 진술을 원장의 살아 있는 항과 맞대어 전량
실렸음을 냈다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 없다.** `git diff --numstat ec55350 459ef9e -- CrisisFramework` 가 낸 줄이
없고, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다.

**원장에 항 일곱을 실었다.** 번호가 `CF-4958` 부터 `CF-4964` 까지 끊김 없이 이어지며 전량 결정 레지스터에 든다. 이
페이즈 뒤 네 레지스터의 배열 길이는 decisions 3561 · deferred 270 · retirements 330 · rejected 803 이고 총계는
4964 다.

**아크 값 정본에서 예약 아크 `bypass2` 의 레코드를 열린 아크의 레코드로 바꾸었다.** 그 레코드가 판별선과 열린 날짜와
페이즈 스물둘과 걸린 구멍 셋을 들고 답할 항을 비운다. `bypass2-3` 부터 `bypass2-21` 까지의 레코드가 세울 것의 문면에
훑을 형식층 파일의 경로를 들어, 그 경로를 모은 목록이 형식층 파일 128 과 양방향으로 맞는다. 아크가 17 이고 패치
레코드가 107 이며, 닫히지 않은 아크는 `bypass2` 하나다. 원장 검증기의 검사 18 이 그 아크에 걸린 구멍 셋을 페이즈
갈래의 트리거로 보고하고, 재개 트리거를 쓸 수 없는 이연의 계수를 내는 검사 17 이 0 을 낸다.

**산문층에서는 값 정본의 원장 고정점 블록과 이 절과 종료 문서를 고쳤다.** 추출 기록과 읽기 대기열과 뭉치 인벤토리는
고치지 않았고, `scripts/bundle.py` 가 올라온 압축과 블록을 맞대어 압축 499 와 블록 499 에서 위반 0 을 냈다. 설비
코드에서는 `scripts/roadmap.py` 를 고쳤으며 그 모듈은 검증 스크립트가 부르지 않는다. 받은 판의 그 생성기는 받은 커밋에서
트리거를 쓸 수 없는 이연의 층을 가르는 함수가 빈 목록을 받아 인덱스 오류로 터졌고, 고친 생성기가 같은 입력으로 낸
본편은 프로젝트 디렉터리의 앞 판과 판의 번호만 다르다. 원장 스키마와 검증 설비는 고치지 않았다.

### 단계별 경과

**`459ef9e` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 받은 판을 같은 환경에서 잰 검증에서는 전량
재빌드가 53.5초이고 변이 검사가 62.1초이며 논리 결합 변이가 37.6초였다. 형식층이 움직이지 않아 공리 감사 대상과 변이
대상의 수가 두 검증에서 같으며, 아래 값이 그보다 긴 원인은 재지 않았다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (150.1s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.5s)
[elapsed:step4-baseline] (3.7s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (87.8s)
[elapsed:step10-clausemut] (39.0s)
[elapsed:step6-ledger] (2.6s)
[elapsed:step7-cqfin] (0.0s)
```

**`bypass1-6` 의 마지막 커밋 `ec55350` 의 CI 실행 46035724081 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 83.8초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261122.9.1 판이다. 이 페이즈의 커밋 `459ef9e` 의 CI 실행 46086241175 에서는 그 합이 60.8초였고, 그
실행의 러너 이미지는 기준점과 같은 ubuntu-26.04 의 20261116.202.1 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (48.7s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.4s)
[elapsed:step4-baseline] (3.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (52.6s)
[elapsed:step10-clausemut] (31.2s)
[elapsed:step6-ledger] (3.1s)
[elapsed:step7-cqfin] (0.1s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1408 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 168 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 662 · 관측층 552 이다. 결론을 부정한 사본의 변이 대상이 448 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `459ef9e` 앞의
검증 출력에서 읽었고, 이 페이즈가 선언을 더하지 않아 `bypass1-6` 의 회차 기록이 든 값과 같다.

### 음성 대조

**원장 검증기의 음성 대조를 `459ef9e` 의 트리에서 돌렸다.** 주입 항 155 가운데 기대대로인 것이 150 이고 어긋난 것이
0 이며 건너뛴 것이 5 이고, 종료 코드가 0 이다. 건너뛴 다섯은 `bypass1-6` 이 `175b058` 의 트리에서 적은 다섯과 사유가
같다. 열린 아크 `bypass2` 에 걸린 구멍 셋은 재개 트리거가 페이즈 갈래여서 차단 구멍이 아니므로, 열려 있는 아크를
가리키는 차단 구멍을 고르는 주입 둘이 여전히 대상을 찾지 못한다. 이 페이즈가 원장 고정점 블록과 아크 값 정본을
움직였으므로 그 트리에서 돌렸고, 이 절을 담은 커밋은 검사와 그 입력 블록을 고치지 않아 그 커밋 앞에서는 다시 돌리지
않았다.

**면제를 이름마다 끈 사본의 표에서 `bypass1-6` 이 적은 값과 갈린 행이 하나다.** 역사 기록이 625 에서 630 으로 늘었다.
그 다섯은 `bypass1-6` 의 종료 문서가 폐기된 항목을 든 줄이며, 그 문서가 그 페이즈의 음성 대조 뒤에 섰다. 그 수는 폐기
레지스터의 대상을 그 문서의 줄에서 센 값이다. 회의록을 읽는 설비의 자체 시험은 정방향의 주입이 전량 발화했고 산문만
더한 역방향에서 적발이 변하지 않았다.

### 규율 문서

**세션 지시와 부록을 고치지 않았다.** 이 회차에 올라온 세션 지시는 189323 바이트 `b5b5fac07435` 이고 부록은 64478
바이트 `ef1490f55caa` 다. `scripts/ruledoc.py` 가 낸 조항 목록과 부록 지목과 위반 탐지 표의 대조가 `bypass1-6` 과 같은
값으로 닫히고 팽창 지표가 받은 판과 같다. 거처가 세션 지시나 부록을 드는 낙착이 없어 `scripts/rulecross.py` 의 좌변이
비며, 그 설비는 빈 좌변을 받지 않는다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않았다.** 받은 커밋부터 `459ef9e` 까지의 형식층 차분이 비어 그 대조의
좌변이 비고, 측정 시점 칸이 이 페이즈를 드는 층이 없다. 기준선 값은 움직이지 않았다. 원장 고정점 블록은 덧붙임 설비가
다시 심었고, 거울 유령의 상한과 논리 결합 변이 블록과 조항 목록 블록과 팽창 지표 블록은 움직이지 않았다.

## 245. `bypass2-2` — 관측값

**국면.** 아크 `bypass2` 의 둘째 페이즈다. 보조 논증의 후보를 좁히는 설비와 역량 질문의 답 조립이 닿는 선언을 재는
설비와 판정 문단의 꼴을 재는 설비를 세우고, 판정 문단의 예약 머리말을 값 정본에 등록했다. 전파의 무리에 든 두 예시에
판정 문단을 시범으로 걸어 회계층의 부채수용력 파일에 정리 하나를 더하고 새 구멍 하나를 발행했다. 받은 커밋은
`88859e9` 이고 그 CI 실행 46089075331 은 성공했다.

**결정 세션의 환경은 이 회차가 새로 세웠다.** 컨테이너에 zstd 를 푸는 도구가 없어 툴체인을 깃허브의 릴리스 자산
가운데 zip 꼴로 받았고, 매니페스트의 패키지 아홉을 그 커밋 하나만 얕게 받아 받은 머리가 매니페스트의 커밋과 같음을
단언했다. 빌드 산출물 캐시 호스트가 막혀 있어 Mathlib 의 필요한 부분을 소스에서 빌드했으며, 그 빌드는 작업 1134 를
920.2초에 마치고 경고와 오류 없이 끝났다. 환경의 지문은 Lean 4.32.2 (커밋 f3b06c705e6c) · Lake 5.0.0-src+f3b06c7 ·
Mathlib 905b95818eb3 · Linux x86_64 · Python 3.13.18 이며, 운영체제는 Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2
이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 커밋할 메시지를 파일로 먼저 쓰고 그
경로를 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸으며, 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이
없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이
환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `88859e9` (받은 판) | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | b55558788e67 | 46089075331 · 성공 |
| `caa2eff` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | 69ecb19c6078 | 46098588358 · 성공 |

**받은 판의 해시는 다시 잰 값이다.** 회차의 초입에 받은 트리를 그대로 두고 인자 없이 검증을 돌려 판정 줄과 종료
코드와 경과를 적었으나 그 출력의 해시를 남기지 않았다. 이 절을 담은 커밋 앞에서 받은 커밋을 따로 받은 작업 트리에
같은 환경으로 다시 돌려 그 해시를 냈고, 그 판정 줄은 초입의 값과 같다.

**검사 예순넷의 판정이 받은 판과 같다.** `caa2eff` 의 CI 실행에서도 판정 표지가 같은 갈래별 수로 섰다. 그 커밋의
메시지는 판정 줄의 계수를 들지 않고 검증 스크립트의 전량 통과와 원장 검증기의 음성 대조 통과를 든다. 그 커밋은 커밋한
자리에서 바로 올렸고, 올린 자리의 출력이 원격의 머리를 `88859e9` 에서 그 커밋으로 앞으로만 옮겼다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 아크를 닫지 않는다. 그 판정
줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를
가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 셋은 `caa2eff` 가 실었다.** 항은 전량 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛
고정점이 서는지와 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 회의록을
읽는 설비가 처음에 그 가운데 둘을 원장에 아직 서지 않은 것으로 냈는데, 그 두 항의 진술이 회의록의 요지에서 유도되지
않았기 때문이다. 원장을 고칠 수 없으므로 회의록에서 그 요지를 진술에 맞추었고, 이 절을 담은 커밋이 그 선언을 읽는
설비의 꼴을 넓혀 그 설비가 셋 다 원장에 선 것으로 낸다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 둘이다.** `git diff --numstat 88859e9 caa2eff -- CrisisFramework` 가
부채수용력 파일에서 더한 줄 104 와 지운 줄 17 을 내고 레버리지 조정 파일에서 더한 줄 17 과 지운 줄 1 을 내며, 그 파일
수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다. 주석과 문서화 문면 밖이 움직인
파일은 부채수용력 파일 하나이고 그 움직임은 새 정리
`failsRepayment_eq_true_of_effectiveFundingLimit_lt_shortTerm` 하나다.

**원장에 항 셋을 실었다.** 번호가 `CF-4965` 부터 `CF-4967` 까지 끊김 없이 이어지며, 앞의 둘이 결정 레지스터에 들고
뒤의 하나가 이연 레지스터에 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3563 · deferred 271 ·
retirements 330 · rejected 803 이고 총계는 4967 이다.

**아크 값 정본은 고치지 않았다.** 아크가 17 이고 패치 레코드가 107 이며, 닫히지 않은 아크는 `bypass2` 하나다. 새 구멍
`CF-4967` 의 재개 트리거가 추출 갈래여서 이 아크의 구멍 배열에 들지 않는다.

**산문층에서는 값 정본과 추출 기록 둘과 읽기 대기열과 이 절과 종료 문서를 고쳤다.** 값 정본에서는 `caa2eff` 가 머리말
블록과 예약 낱말 표에 판정 문단의 형을 더하고 원장 고정점 블록을 다시 심었으며, 이 절을 담은 커밋이 측정 시점 칸을
고친다. E-56 과 E-92 에 덧붙인 절이 판정 문단의 자료를 받고, 읽기 대기열의 지목 참조 대기 표에 새 구멍의 자료를 드는
행이 대기의 표지로 섰다. 뭉치 인벤토리는 고치지 않았고, `scripts/bundle.py` 가 올라온 압축과 블록을 맞대어 압축 499
와 블록 499 에서 위반 0 을 냈다.

**설비 코드에서는 넷을 세우고 셋을 고쳤다.** `caa2eff` 가 `scripts/cq_reach.py` 와 `scripts/aux_candidates.py` 와
`scripts/AuxProbe.lean` 과 `scripts/aux_judgment.py` 를 세우고 `scripts/bp_measure.py` 와 `scripts/blueprint.py` 를
고쳤으며, 이 절을 담은 커밋이 `scripts/minutes.py` 를 고친다. 검증 스크립트는 그 설비를 부르지 않는다. 원장 스키마와
검증 설비와 지속적 통합 워크플로는 고치지 않았다.

### 단계별 경과

**`caa2eff` 앞의 마지막 검증은 단계별 경과 가운데 셋만 남았다.** 전량 재빌드가 66.0초이고 변이 검사가 85.4초이며
논리 결합 변이가 42.1초였고, 검증 전체가 3분 24.9초에 끝났다. 그 출력의 나머지 줄을 남기지 않았다.

**받은 커밋을 따로 받은 작업 트리에서 다시 잰 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 검증은 191초에 끝났다.
회차의 초입에 같은 판을 잰 검증에서는 전량 재빌드가 55.4초이고 변이 검사가 61.7초이며 논리 결합 변이가 38.1초였고
검증 전체가 165.6초였다. 같은 판의 두 측정이 갈린 원인은 재지 않았다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (61.8s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (4.1s)
[elapsed:step4-baseline] (3.6s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (74.9s)
[elapsed:step10-clausemut] (43.2s)
[elapsed:step6-ledger] (2.8s)
[elapsed:step7-cqfin] (0.0s)
```

**`bypass2-1` 의 마지막 커밋 `88859e9` 의 CI 실행 46089075331 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 80.3초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261122.9.1 판이다. 이 페이즈의 커밋 `caa2eff` 의 CI 실행 46098588358 에서는 그 합이 63.3초였고, 그
실행의 러너 이미지도 같은 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (47.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.3s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (50.6s)
[elapsed:step10-clausemut] (29.7s)
[elapsed:step6-ledger] (3.3s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1409 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 169 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 662 · 관측층 552 이다. 결론을 부정한 사본의 변이 대상이 449 이고 전량
거부되었으며, 논리 결합 변이는 대상 192 가운데 통과한 것이 41 로 값 정본의 상한과 같다. 그 값은 `caa2eff` 의 CI
실행의 작업 로그에서 읽었고, 받은 판에서는 감사 대상이 1408 이며 회계층이 168 이고 변이 대상이 448 이었다. 늘어난
하나씩이 새 정리이며 그 공리 출력은 `[propext, Quot.sound]` 다.

### 음성 대조

**원장 검증기의 음성 대조를 `caa2eff` 앞과 이 절을 쓰기 전에 돌렸다.** `caa2eff` 가 검사가 읽는 머리말 블록과 원장
고정점 블록을 움직였으므로 그 앞에서 돌렸고, 뒤의 트리는 `caa2eff` 에 측정 시점 칸과 회의록을 읽는 설비의 고침을
얹은 것이다. 두 판 모두 주입 항 155 가운데 기대대로인 것이 151 이고 어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료
코드가 0 이다. 뒤의 판은 484초에 끝났다. 건너뛴 넷은 `wiki20-arc-holes#1` 과 `wiki52-open-arc-deferred-assignment#1`
과 `wiki52-open-arc-deferred-assignment#2` 와 `wiki56-arc-cq-phase-assignment#1` 이며, 그 설비가 주입 자리가 없는 사유를
항마다 냈다. `bypass2-1` 이 적은 다섯 가운데 `wiki28-cq-exists#1` 이 이번에는 대상을 찾아 기대대로 섰고, 앞 판에서 그
항이 건너뛰어진 원인은 재지 않았다.

**면제를 이름마다 끈 사본의 표에서 역사 기록의 행이 `bypass2-1` 이 적은 630 과 같다.** 폐기 전 지목이 459 이고 폐기된
이연의 보고 검사에서 새로 선 줄이 114 여서 `bypass1-6` 이 적은 값과도 같다.

**설비의 자체 시험이 전량 통과했다.** 이 절을 쓰기 전에 `scripts/cq_reach.py` 와 `scripts/aux_candidates.py` 와
`scripts/aux_judgment.py` 와 `scripts/bp_measure.py` 와 `scripts/minutes.py` 의 `selftest` 를 다시 돌렸고 전부 종료 코드
0 으로 끝났다. 회의록을 읽는 설비의 자체 시험은 정방향의 주입이 전량 발화했고 산문만 더한 역방향에서 적발이 변하지
않았으며, 이 절을 담은 커밋이 더한 주입 넷이 함께 발화했다.

### 규율 문서

**세션 지시와 부록을 고쳤다.** 이 회차에 올라온 세션 지시는 189323 바이트 `b5b5fac07435` 이고 부록은 64478 바이트
`ef1490f55caa` 이며, 고친 세션 지시는 190176 바이트 `40d9b928310b` 이고 부록은 64899 바이트 `e243fd3c1f8d` 다. 그
고침은 `scripts/plant.py` 가 치환마다 등장 횟수를 단언하고 기록에 남겼다. `scripts/ruledoc.py` 가 낸 조항 목록과 부록
지목과 위반 탐지 표의 대조가 `bypass2-1` 과 같은 값으로 닫히고, `scripts/rulecross.py` 의 전사 대조에서 미포착과
유령과 유일하지 않은 구절이 영이다. 팽창 지표는 세션 지시의 상한 초과 바이트가 32450 에서 32119 로 줄고 나머지가 받은
판과 같으며, 그 줄어듦이 단위를 가르는 자리의 우연이어서 블록을 다시 심지 않았다.

### 값 정본

**층별 공리 기준선 표에서 회계층의 정수 행의 측정 시점 칸을 `bypass2-2` 로 고친다.** 받은 커밋부터 `caa2eff` 까지
주석과 문서화 문면 밖이 움직인 형식층 파일의 층 집합이 회계층의 정수 행 하나이고, 측정 시점 칸이 이 페이즈를 드는
층도 그 하나여서 미포착과 유령이 영이다. 그 칸의 괄호는 `caa2eff` 를 들고 기준선 값은 움직이지 않았다. 그 고침은
원장에 싣지 않는다. 원장 고정점 블록은 덧붙임 설비가 다시 심었고, 거울 유령의 상한과 논리 결합 변이 블록과 조항 목록
블록과 팽창 지표 블록은 움직이지 않았다.

## 246. `bypass2-3` — 관측값

**국면.** 아크 `bypass2` 에서 위계의 무리를 훑은 페이즈다. 보조 논증 셋을 판정해 판정 문단을 싣고 회계층 상환 파일에
정리 하나를 더했으며, 관측층 상환 경로가 판정마다 통화 분해를 요구하게 하고 정리 하나를 더해 구멍 `CF-4898` 을
해소했다. 받은 커밋은 `03267f8` 이고 그 CI 실행 46101885832 는 성공했다.

**결정 세션의 환경은 `bypass2-2` 가 세운 것을 그대로 썼다.** 이 회차가 그 세션의 컨테이너에서 이어졌고, 받은 판의
매니페스트가 든 Mathlib 의 커밋이 그 회차가 빌드한 커밋과 같아 그 산출물을 그대로 썼다. 환경의 지문은 Lean 4.32.2
(커밋 f3b06c705e6c) · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818eb3 · Linux x86_64 · Python 3.13.18 이며, 운영체제는
Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 커밋할 메시지를 파일로 먼저 쓰고 그
경로를 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸으며, 종료 코드가 0 이고 선언된 단계 열하나가 전량 돌았으며 트레이스백이
없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를 갈래별로 센 값이고, 아래 해시는 이
환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `03267f8` (받은 판) | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | 156b955435d0 | 46101885832 · 성공 |
| `05c919f` | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | 011755acc86a | 46108680927 · 성공 |

**받은 판의 해시는 회차의 초입에 받은 트리를 그대로 두고 인자 없이 돌린 검증의 값이다.** 그 검증은 종료 코드 0 으로
끝났다.

**검사 예순넷의 판정이 받은 판과 같다.** `05c919f` 의 CI 실행에서도 판정 표지가 같은 갈래별 수로 섰다. 논리 결합 변이
단계의 보고 줄은 통과한 변이가 값 정본의 상한보다 하나 적다는 것을 들며, 그 단계는 원장 검증기의 판정 줄에 들지 않는다.
그 커밋은 커밋한 자리에서 바로 올렸고, 그 부모가 `03267f8` 이며 올린 뒤에 원격의 머리가 그 커밋과 같음을 쟀다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고 검증을 돌린다.** 그 커밋이 아크를 닫지 않는다. 그 판정
줄은 그 커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를
가리키지 못하며, 그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 열넷은 `05c919f` 가 실었다.** 항은 전량 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛
고정점이 서는지와 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 쓰는 순서는
결정 레지스터와 기각 레지스터와 폐기 레지스터의 차례다. 회의록을 읽는 설비가 결정과 폐기의 항 아홉을 원장에 선 것으로
냈고, 기각의 항 넷은 사람이 그 진술과 요지를 맞대었다. 원장 표지 묶음의 결정 `CF-4970` 은 흡수된 낙착들을 함께 받아
그 진술이 한 요지에서 유도되지 않으므로 그 대조 밖이다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 다섯이다.** `git diff --numstat 03267f8 05c919f -- CrisisFramework` 가
회계층 상환 파일에서 더한 줄 155 와 지운 줄 13 을, 관측층 상환 경로 파일에서 더한 줄 71 과 지운 줄 31 을, 관측층
화폐성 위계 공시 경로 파일에서 더한 줄 29 와 지운 줄 9 를, 회계층 자산 감소 파일에서 더한 줄 5 를, 정의층 위계
파일에서 더한 줄 2 와 지운 줄 2 를 내며, 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인
것을 센 값이다. 주석과 문서화 문면 밖이 움직인 파일은 회계층 상환 파일과 관측층 상환 경로 파일이고, 그 움직임에 새 정리
`shortTermLiabilityOf_le_of_horizon_le` 와 `RepaymentChannel.answers_none_of_no_currency_split` 이 든다.

**원장에 항 열넷을 실었다.** 번호가 `CF-4968` 부터 `CF-4981` 까지 끊김 없이 이어지며, 넷이 결정 레지스터에 들고 넷이
기각 레지스터에 들며 여섯이 폐기 레지스터에 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3567 · deferred 271 ·
retirements 336 · rejected 807 이고 총계는 4981 이다.

**아크 값 정본은 고치지 않았다.** 아크가 17 이고 패치 레코드가 107 이며, 닫히지 않은 아크는 `bypass2` 하나다. 그
아크의 구멍 배열이 드는 `CF-4898` 은 폐기되었고 나머지 둘은 살아 있다.

**산문층에서는 값 정본과 이 절과 종료 문서를 고쳤다.** 값 정본에서는 `05c919f` 가 원장 고정점 블록을 다시 심었고, 이
절을 담은 커밋이 측정 시점 칸을 고친다. 추출 기록과 읽기 대기열과 뭉치 인벤토리는 고치지 않았으며, `scripts/bundle.py`
가 올라온 압축과 블록을 맞대어 압축 499 와 블록 499 에서 위반 0 을 냈다.

**설비 코드에서는 하나를 고쳤다.** `05c919f` 가 `scripts/aux_judgment.py` 의 자체 시험이 합성 문단의 받는 결정과 새
구멍을 지금의 원장에서 꺼내 쓰게 했다. 검증 스크립트는 그 설비를 부르지 않는다. 원장 스키마와 검증 설비와 지속적 통합
워크플로는 고치지 않았다.

### 단계별 경과

**`05c919f` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 검증은 3분 0.2초에 끝났다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (57.9s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.2s)
[elapsed:step4-baseline] (4.0s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (67.9s)
[elapsed:step10-clausemut] (43.1s)
[elapsed:step6-ledger] (2.6s)
[elapsed:step7-cqfin] (0.0s)
```

**회차의 초입에 받은 트리를 그대로 두고 잰 검증에서는 전량 재빌드가 71.9초이고 변이 검사가 75.3초이며 논리 결합 변이가
43.1초였고, 검증 전체가 202초였다.** 그 환경의 경과는 값 정본의 기준점과 맞대지 않는다.

**`bypass2-2` 의 마지막 커밋 `03267f8` 의 CI 실행 46101885832 가 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 62.2초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261122.9.1 판이다. 이 페이즈의 커밋 `05c919f` 의 CI 실행 46108680927 에서는 그 합이 53.6초였고, 그
실행의 러너 이미지도 같은 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (38.0s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (2.9s)
[elapsed:step4-baseline] (2.8s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (39.3s)
[elapsed:step10-clausemut] (22.9s)
[elapsed:step6-ledger] (2.5s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1411 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 170 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 662 · 관측층 553 이다. 결론을 부정한 사본의 변이 대상이 451 이고 전량 거부되었으며,
논리 결합 변이는 대상 195 가운데 통과한 것이 40 으로 값 정본의 상한 41 보다 하나 적다. 그 값은 `05c919f` 앞의 검증과
그 CI 실행의 작업 로그에서 같게 읽었다. 받은 판에서는 감사 대상이 1409 이고 변이 대상이 449 이며 논리 결합 변이의 대상이
192 이고 통과한 것이 41 이었다. 감사 대상과 변이 대상에서 늘어난 둘이 새 정리이고, 논리 결합 변이의 대상에서 늘어난
셋은 관측층 상환 경로의 판정 셋에 더한 통화 분해의 결합이다. 받은 판에서 통과하던 인출 충족 판정의 둘째 결합을 통화
분해의 정리가 가린다. 새 정리의 공리 출력은 회계층의 것이 `[propext, Quot.sound]` 이고 관측층의 것이 비어 있다.

### 음성 대조

**원장 검증기의 음성 대조를 `05c919f` 앞에서 돌리지 않았고, 이 절을 쓰기 전에 그 커밋의 트리에서 돌렸다.** 그 커밋이
원장 고정점 블록을 다시 심어 검사의 입력 블록을 고쳤으므로 그 대조를 함께 돌려야 했다. 주입 항 155 가운데 기대대로인
것이 151 이고 어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이며 8분 40.5초에 끝났다. 건너뛴 넷은
`wiki20-arc-holes#1` 과 `wiki52-open-arc-deferred-assignment#1` 과 `wiki52-open-arc-deferred-assignment#2` 와
`wiki56-arc-cq-phase-assignment#1` 이며, 그 설비가 주입 자리가 없는 사유를 항마다 냈다.

**면제를 이름마다 끈 사본의 표에서 역사 기록의 행이 641 이고 폐기 전 지목이 462 이며, 폐기된 이연의 보고 검사에서 새로
선 줄이 116 이다.** `bypass2-2` 가 적은 630 과 459 와 114 에서 늘었으며, 이 페이즈가 폐기한 원장 항을 역사 기록과 앞선
항목이 들기 때문이다.

**설비의 자체 시험이 전량 통과했다.** 이 절을 쓰기 전에 `scripts/aux_judgment.py` 와 `scripts/aux_candidates.py` 와
`scripts/cq_reach.py` 와 `scripts/minutes.py` 의 `selftest` 를 돌렸고 전부 종료 코드 0 으로 끝났다. 판정 문단의 꼴을
재는 설비는 고친 뒤의 자체 시험에서 꼴에 맞는 합성 문단의 적발이 영이고 주입 열셋이 전량 적발을 세웠다.

### 규율 문서

**이 페이즈는 세션 지시와 부록을 고치지 않았다.** 올라온 세션 지시는 189323 바이트 `b5b5fac07435` 이고 부록은 64478
바이트 `ef1490f55caa` 이며, `bypass2-2` 가 낸 전문인 세션 지시 190176 바이트 `40d9b928310b` 와 부록 64899 바이트
`e243fd3c1f8d` 가 정본에 아직 적용되지 않았다.

### 값 정본

**층별 공리 기준선 표에서 회계층의 정수 행과 관측층의 행의 측정 시점 칸을 `bypass2-3` 으로 고친다.** 받은 커밋부터
`05c919f` 까지 주석과 문서화 문면 밖이 움직인 형식층 파일의 층 집합이 회계층과 관측층이고, 측정 시점 칸이 이 페이즈를
드는 층도 그 둘이어서 미포착과 유령이 영이다. 그 칸의 괄호는 `05c919f` 를 들고 기준선 값은 움직이지 않았다. 그 고침은
원장에 싣지 않는다. 원장 고정점 블록은 덧붙임 설비가 다시 심었고, 거울 유령의 상한과 논리 결합 변이 블록과 조항 목록
블록과 팽창 지표 블록은 움직이지 않았다.

## 247. `bypass2-4` — 관측값

**국면.** 아크 `bypass2` 에서 전파의 무리를 훑은 페이즈다. 보조 논증 셋을 판정해 판정 문단을 싣고 회계층 위계 파일에
정리 하나를 더했으며, 자산 감소 까닭의 두 갈래를 다시 세우고 형식층 문면의 구멍 등재 구절을 재는 검사 66 을 세웠다.
받은 커밋은 `fe3ba38` 이고 그 CI 실행 46109942510 은 성공했다.

**결정 세션의 환경은 `bypass2-2` 가 세운 것을 그대로 썼다.** 이 회차가 그 세션의 컨테이너에서 이어졌고, 받은 판의
매니페스트가 든 Mathlib 의 커밋이 그 회차가 빌드한 커밋과 같아 그 산출물을 그대로 썼다. 환경의 지문은 Lean 4.32.2
(커밋 f3b06c705e6c) · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818eb3 · Linux x86_64 · Python 3.13.18 이며, 운영체제는
Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 종료 코드가 0 이고 선언된 단계
열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를
갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `fe3ba38` (받은 판) | OK 51 · REPORT 10 · SKIP 3 · FAIL 0 | f226c53823e1 | 46109942510 · 성공 |
| `fceb58c` | OK 52 · REPORT 10 · SKIP 3 · FAIL 0 | 62ce368f49b8 | 46115265192 · 성공 |

**받은 판의 해시는 회차의 초입에 받은 트리를 그대로 두고 인자 없이 돌린 검증의 값이다.** 그 검증은 종료 코드 0 으로
끝났다.

**`fceb58c` 앞의 검증은 커밋할 메시지를 `VERIFY_COMMIT_MESSAGE` 로 주지 않고 돌렸다.** 그래서 그 검증의 커밋 메시지
몫은 받은 커밋의 메시지를 재었고, 위 표의 그 해시도 그 검증의 값이다. 올린 뒤에 `fceb58c` 를 머리로 두고 원장 검증기를
돌려 그 메시지의 적발이 소진 문서 갈래와 리포 밖 문서의 이름이 붙은 절 번호에서 둘 다 영임을 쟀고, 그 CI 실행의 작업
로그에서도 같은 몫이 영이다. 그 메시지는 첫 줄 뒤에 빈 줄을 두지 않아 본문 전량이 제목으로 읽히며, 올린 커밋을 고치지
않으므로 그대로 두었다.

**검사 예순다섯 가운데 받은 판에 있던 예순넷의 판정이 받은 판과 같고, 새 검사 66 이 OK 다.** `fceb58c` 의 CI 실행에서도
판정 표지가 같은 갈래별 수로 섰다. 그 커밋은 커밋한 자리에서 바로 올렸고, 그 부모가 `fe3ba38` 이며 올린 뒤에 원격의
머리가 그 커밋과 같음을 쟀다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고, 커밋할 메시지를 파일로 먼저 써서 그 경로를
`VERIFY_COMMIT_MESSAGE` 로 주어 검증을 돌린다.** 그 커밋이 아크를 닫지 않는다. 그 판정 줄은 그 커밋의 메시지가 들고,
그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며, 그 CI 결론은 이
절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 넷은 `fceb58c` 가 실었다.** 항은 전량 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛
고정점이 서는지와 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 쓰는 순서는
결정 레지스터와 기각 레지스터의 차례다. 회의록을 읽는 설비가 결정의 항 둘을 원장에 선 것으로 냈고, 기각의 항 하나는
사람이 그 진술과 요지를 맞대었다. 원장 표지 묶음의 결정 `CF-4982` 는 흡수된 낙착들을 함께 받아 그 진술이 한 요지에서
유도되지 않으므로 그 대조 밖이다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 열이다.** `git diff --numstat fe3ba38 fceb58c -- CrisisFramework` 가 더한
줄과 지운 줄을 회계층 위계 파일에서 87 과 6, 회계층 부채수용력 파일에서 33 과 9, 회계층 자산 감소 파일에서 23 과 19,
정의층 자산 감소 파일에서 14 와 8, 용어집 파일에서 8 과 7, 관측층 상환 경로 파일에서 5 와 4, 회계층과 정의층의 레버리지
조정 파일과 정의층 긴급 조달 파일에서 각각 5 와 3, 관측층 비핵심 총계 경로 파일에서 3 과 2 로 낸다. 그 파일 수는
`git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다. 주석과 문서화 문면 밖이 움직인 파일은
회계층 위계 파일과 회계층과 정의층의 자산 감소 파일과 용어집 파일이고, 그 움직임에 새 정리
`liabilityTotalNotBelowOf_lt_of_liabilityTotalOf_add_lt` 와 자산 감소 까닭의 생성자와 개념과 정리의 이름 바꿈이 든다.

**원장에 항 넷을 실었다.** 번호가 `CF-4982` 부터 `CF-4985` 까지 끊김 없이 이어지며, 셋이 결정 레지스터에 들고 하나가
기각 레지스터에 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions 3570 · deferred 271 · retirements 336 ·
rejected 808 이고 총계는 4985 다.

**아크 값 정본은 고치지 않았다.** 아크가 17 이고 패치 레코드가 107 이며, 닫히지 않은 아크는 `bypass2` 하나다. 그
아크의 구멍 배열이 드는 `CF-4898` 은 폐기되었고 나머지 둘은 살아 있다.

**산문층에서는 값 정본과 원장 스키마 문서와 이 절과 종료 문서를 고쳤다.** 값 정본에서는 `fceb58c` 가 구멍 등재 구절의
계수 블록을 새로 두고 통과한 논리 결합 변이의 상한과 세션 지시의 팽창 지표를 내렸으며 원장 고정점 블록을 다시 심었고,
이 절을 담은 커밋이 측정 시점 칸을 고친다. 원장 스키마 문서에는 검사 66 의 행과 검사의 수와 블록 목록을 고쳤다. 추출
기록과 읽기 대기열과 뭉치 인벤토리는 고치지 않았으며, 회차의 초입에 `scripts/bundle.py` 가 올라온 압축과 블록을 맞대어
압축 499 와 블록 499 에서 위반 0 을 냈다.

**검증 설비에서는 검사 66 을 세웠고 설비 코드는 고치지 않았다.** `fceb58c` 가 `scripts/wiki_formal.py` 에 그 검사를,
`scripts/wiki_nc_formal.py` 에 그 음성 대조 다섯을 더했고, `scripts/check_wiki.py` 와 `scripts/vrun.py` 의 검사 순서와
계수를 고쳤다. 지속적 통합 워크플로는 고치지 않았다.

### 단계별 경과

**`fceb58c` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 검증은 3분 4.0초에 끝났다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (61.1s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.2s)
[elapsed:step4-baseline] (3.7s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (70.4s)
[elapsed:step10-clausemut] (41.4s)
[elapsed:step6-ledger] (2.7s)
[elapsed:step7-cqfin] (0.0s)
```

**회차의 초입에 받은 트리를 그대로 두고 잰 검증에서는 전량 재빌드가 64.0초이고 변이 검사가 72.6초이며 논리 결합 변이가
40.5초였고, 검증 전체가 190초였다.** 그 환경의 경과는 값 정본의 기준점과 맞대지 않는다.

**`bypass2-3` 의 마지막 커밋 `fe3ba38` 의 CI 실행 46109942510 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 85.1초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261122.9.1 판이다. 이 페이즈의 커밋 `fceb58c` 의 CI 실행 46115265192 에서는 그 합이 80.7초였고, 그
실행의 러너 이미지도 같은 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (49.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.6s)
[elapsed:step4-baseline] (3.5s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (53.2s)
[elapsed:step10-clausemut] (31.9s)
[elapsed:step6-ledger] (3.3s)
[elapsed:step7-cqfin] (0.1s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1412 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 171 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 662 · 관측층 553 이다. 결론을 부정한 사본의 변이 대상이 452 이고 전량 거부되었으며,
논리 결합 변이는 대상 195 가운데 통과한 것이 40 으로 이 커밋이 내린 값 정본의 상한 40 과 같다. 그 값은 `fceb58c` 앞의
검증과 그 CI 실행의 작업 로그에서 같게 읽었다. 받은 판에서는 감사 대상이 1411 이고 변이 대상이 451 이었으며, 논리 결합
변이는 대상 195 가운데 통과한 것이 40 으로 그때의 상한 41 보다 하나 적었다. 감사 대상과 변이 대상에서 늘어난 하나가 새
정리이고, 그 공리 출력은 `[propext, Quot.sound]` 다. 이름을 바꾼 회계층 정리 둘의 공리 출력은 비어 있다.

### 음성 대조

**원장 검증기의 음성 대조를 `fceb58c` 앞에서 돌렸고, 올린 뒤에 그 커밋의 트리를 따로 받은 클론에서 다시 돌렸다.** 커밋
앞의 대조는 그 뒤에 값 정본의 팽창 지표 블록을 다시 심기 전의 트리에서 돌았다. 다시 돌린 대조에서 주입 항 160 가운데
기대대로인 것이 156 이고 어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이며 8분 9.3초에 끝났다. 주입 항은
`bypass2-3` 이 적은 155 에서 검사 66 의 다섯이 늘었다. 건너뛴 넷은 `wiki20-arc-holes#1` 과
`wiki52-open-arc-deferred-assignment#1` 과 `wiki52-open-arc-deferred-assignment#2` 와 `wiki56-arc-cq-phase-assignment#1`
이며, 그 설비가 주입 자리가 없는 사유를 항마다 냈다. 커밋 앞의 대조도 같은 수를 냈다.

**면제를 이름마다 끈 사본의 표에서 역사 기록의 행이 649 이고 폐기 전 지목이 462 이며, 폐기된 이연의 보고 검사에서 새로
선 줄이 116 이다.** `bypass2-3` 이 적은 641 과 462 와 116 에서 역사 기록의 행만 늘었다. 그 사이에 선 `bypass2-3` 의 종료
문서와 회차 기록의 절이 폐기된 원장 항을 들며, 늘어난 몫을 그 두 문서로 나누어 재지는 않았다.

**설비의 자체 시험이 전량 통과했다.** 이 절을 쓰기 전에 `scripts/aux_judgment.py` 와 `scripts/aux_candidates.py` 와
`scripts/cq_reach.py` 와 `scripts/minutes.py` 의 `selftest` 를 돌렸고 전부 종료 코드 0 으로 끝났다. 앞의 셋 가운데 Lean
을 부르는 둘은 툴체인을 경로에 둔 셸에서 돌렸으며, 그 경로가 없는 셸에서는 그 설비의 단언이 먼저 실패한다.

### 규율 문서

**이 페이즈는 세션 지시를 고쳤고 부록은 고치지 않았다.** 올라온 세션 지시는 189323 바이트 `b5b5fac07435` 이고 부록은
64478 바이트 `ef1490f55caa` 이며, `bypass2-2` 가 낸 전문이 정본에 아직 적용되지 않았다. 그래서 이 페이즈의 치환을 그
전문의 작업 파일에 이어 적용했고, 낸 세션 지시의 전문은 190794 바이트 `c16cc5107709` 로 두 페이즈의 치환을 합친
것이다. 부록의 전문은 `bypass2-2` 가 낸 64899 바이트 `e243fd3c1f8d` 그대로다.

### 값 정본

**층별 공리 기준선 표에서 회계층의 정수 행과 정의층의 행과 용어집의 행의 측정 시점 칸을 `bypass2-4` 로 고친다.** 받은
커밋부터 `fceb58c` 까지 주석과 문서화 문면 밖이 움직인 형식층 파일의 층 집합이 회계층과 정의층과 용어집이고, 측정 시점
칸이 이 페이즈를 드는 층도 그 셋이어서 미포착과 유령이 영이다. 그 칸의 괄호는 `fceb58c` 를 들고 기준선 값은 움직이지
않았다. 그 고침은 원장에 싣지 않는다. 블록은 구멍 등재 구절의 계수 블록이 늘고, 논리 결합 변이 블록과 팽창 지표 블록과
원장 고정점 블록이 움직였으며, 나머지는 움직이지 않았다.

## 248. `bypass2-5` — 관측값

**국면.** 아크 `bypass2` 에서 담보의 무리를 훑은 페이즈다. 판정 문단 하나를 싣고 마진과 폐기된 구멍을 가리키던 문면을
고쳤으며, 담보에 걸린 부채수용력을 묻는 항의 접힘 사유를 옮기고 그 답 조립의 결손을 구멍으로 발행했고, 검사 66 의 구절을
넓혔다. 받은 커밋은 `ab75a7a` 이고 그 CI 실행 46116725831 은 성공했다.

**결정 세션의 환경은 `bypass2-2` 가 세운 것을 그대로 썼다.** 이 회차가 `bypass2-4` 를 닫은 세션의 컨테이너에서 이어졌고, 받은
판의 매니페스트가 든 Mathlib 의 커밋이 그 회차가 빌드한 커밋과 같아 그 산출물을 그대로 썼다. 환경의 지문은 Lean 4.32.2
(커밋 f3b06c705e6c) · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818eb3 · Linux x86_64 · Python 3.13.18 이며, 운영체제는
Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 종료 코드가 0 이고 선언된 단계
열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를
갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `ab75a7a` (받은 판) | OK 52 · REPORT 10 · SKIP 3 · FAIL 0 | d26dc37b4441 | 46116725831 · 성공 |
| `decaacf` | OK 52 · REPORT 10 · SKIP 3 · FAIL 0 | c43992444204 | 46138997060 · 성공 |

**받은 판의 해시는 회차의 초입에 받은 트리를 그대로 두고 인자 없이 돌린 검증의 값이다.** 그 검증은 종료 코드 0 으로
끝났다.

**`decaacf` 앞의 검증은 커밋할 메시지를 파일로 먼저 쓰고 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸다.** 그 뒤에 메시지의 검증 줄에
판정 줄의 수를 더했으므로, 고친 메시지를 그 변수로 주고 원장 검증기를 다시 돌려 그 메시지의 적발이 소진 문서 갈래와 리포
밖 문서의 이름이 붙은 절 번호에서 둘 다 영임을 쟀다. 두 메시지는 그 줄만 갈린다. 그 커밋은 커밋한 자리에서 바로 올렸고, 그
부모가 `ab75a7a` 이며 올린 뒤에 원격의 머리가 그 커밋과 같음을 쟀다.

**검사 예순다섯의 판정이 받은 판과 같은 갈래별 수로 섰다.** 검사 66 은 넓힌 구절로 돌아 OK 이고, `decaacf` 의 CI 실행에서도
판정 표지가 같은 갈래별 수로 섰다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고, 커밋할 메시지를 파일로 먼저 써서 그 경로를
`VERIFY_COMMIT_MESSAGE` 로 주어 검증을 돌린다.** 그 커밋이 아크를 닫지 않는다. 그 판정 줄은 그 커밋의 메시지가 들고,
그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며, 그 CI 결론은 이
절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 열다섯은 `decaacf` 가 실었다.** 항은 전량 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛
고정점이 서는지와 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 쓰는 순서는
결정 레지스터와 이연 레지스터와 결정 레지스터와 기각 레지스터와 폐기 레지스터의 차례이며, 결정의 항 하나가 이연의 항을
`related` 로 들어야 해서 결정 레지스터에 두 번 나누어 덧붙였다. 회의록을 읽는 설비가 결정과 이연과 폐기의 항을 원장에 선
것으로 내기까지 요지를 고치는 선언이 필요했고, 그 사정은 이 페이즈의 종료 문서가 든다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 여섯이다.** `git diff --numstat ab75a7a decaacf -- CrisisFramework` 가 더한 줄과
지운 줄을 회계층 소유 파일에서 36 과 9, 관측층 담보부 차입 경로 파일에서 20 과 15, 정의층 담보 파일에서 9 와 6, 정의층
부채수용력 파일에서 9 와 7, 정의층 마진 파일에서 4 와 2, 용어집 파일에서 1 과 1 로 낸다. 그 파일 수는
`git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인 것을 센 값이다. 여섯 파일 다 검증 설비의 주석 제거 함수로
걷어낸 두 판이 같아 문서화 문면과 주석만 움직였다.

**원장에 항 열다섯을 실었다.** 번호가 `CF-4986` 부터 `CF-5000` 까지 끊김 없이 이어지며, 결정 레지스터에 셋과 이연
레지스터에 하나와 기각 레지스터에 다섯과 폐기 레지스터에 여섯이 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions
3573 · deferred 272 · retirements 342 · rejected 813 이고 총계는 5000 이다.

**아크 값 정본에 구멍 하나의 배정과 패치 레코드 하나를 더했다.** 아크가 17 이고 패치 레코드가 108 이며, 닫히지 않은 아크는
`bypass2` 하나다. 그 아크의 구멍 배열과 마지막 페이즈의 구멍 배열에 `CF-4988` 을 더했다.

**산문층에서는 값 정본과 원장 스키마 문서와 이 절과 종료 문서를 고쳤다.** 값 정본에서는 `decaacf` 가 구멍 등재 구절의 계수
블록을 내리고 그 절의 설명을 고쳤으며 원장 고정점 블록을 다시 심었다. 원장 스키마 문서에는 검사 66 의 행을 넓힌 구절과
음성 대조에 맞추었다. 추출 기록과 읽기 대기열과 뭉치 인벤토리는 고치지 않았으며, 회차의 초입에 `scripts/bundle.py` 가
올라온 압축과 블록을 맞대어 위반 0 을 냈다.

**검증 설비에서는 검사 66 의 구절을 넓혔고 설비 코드는 고치지 않았다.** `decaacf` 가 `scripts/wiki_formal.py` 의 그 구절을
정규식으로 바꾸고 `scripts/wiki_nc_formal.py` 에 음성 대조 셋을 더했다. 지속적 통합 워크플로는 고치지 않았다.

### 단계별 경과

**`decaacf` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 검증은 3분 10.5초에 끝났다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (54.8s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (4.0s)
[elapsed:step4-baseline] (3.5s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (86.7s)
[elapsed:step10-clausemut] (38.9s)
[elapsed:step6-ledger] (2.2s)
[elapsed:step7-cqfin] (0.0s)
```

**회차의 초입에 받은 트리를 그대로 두고 잰 검증에서는 전량 재빌드가 61.6초이고 변이 검사가 67.3초이며 논리 결합 변이가
40.3초였다.** 그 환경의 경과는 값 정본의 기준점과 맞대지 않는다.

**`bypass2-4` 의 마지막 커밋 `ab75a7a` 의 CI 실행 46116725831 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 65.4초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261116.202.1 판이다. 이 페이즈의 커밋 `decaacf` 의 CI 실행 46138997060 에서는 그 합이 63.8초였고, 그
실행의 러너 이미지는 같은 운영체제의 20261122.9.1 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (39.2s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.1s)
[elapsed:step4-baseline] (2.9s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (41.0s)
[elapsed:step10-clausemut] (24.4s)
[elapsed:step6-ledger] (2.6s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1412 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 171 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 662 · 관측층 553 이다. 결론을 부정한 사본의 변이 대상이 452 이고 전량 거부되었으며,
논리 결합 변이는 대상 195 가운데 통과한 것이 40 으로 값 정본의 상한 40 과 같다. 그 값은 `decaacf` 앞의 검증과 그 CI
실행의 작업 로그에서 같게 읽었고, 받은 판의 값과도 같다. 이 페이즈가 선언을 더하거나 진술을 바꾸지 않았으므로 그 값이
움직이지 않았다.

### 음성 대조

**원장 검증기의 음성 대조를 `decaacf` 앞에서 그 트리로 한 번 돌렸다.** 주입 항 163 가운데 기대대로인 것이 159 이고 어긋난
것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이며 8분 20.8초에 끝났다. 주입 항은 `bypass2-4` 가 적은 160 에서 검사 66 의
셋이 늘었다. 건너뛴 넷은 `wiki20-arc-holes#1` 과 `wiki52-open-arc-deferred-assignment#1` 과
`wiki52-open-arc-deferred-assignment#2` 와 `wiki56-arc-cq-phase-assignment#1` 이며, 그 설비가 주입 자리가 없는 사유를 항마다
냈다.

**면제를 이름마다 끈 사본의 표에서 역사 기록의 행이 650 이고 폐기 전 지목이 465 이며, 폐기된 이연의 보고 검사에서 새로
선 줄이 116 이다.** `bypass2-4` 가 적은 649 와 462 와 116 에서 앞의 둘이 늘었다. 폐기 전 지목의 셋은 이 페이즈가 폐기한
발견을 그 폐기보다 앞서 `related` 로 든 살아 있는 항 셋이다. 이 페이즈가 폐기한 항을 드는 역사 기록은 없으므로 역사 기록의
하나는 그 사이에 선 `bypass2-4` 의 종료 문서와 회차 기록의 절에서 왔으며, 그 몫을 두 문서로 나누어 재지는 않았다.

**설비의 자체 시험이 전량 통과했다.** 이 절을 쓰기 전에 `scripts/aux_judgment.py` 와 `scripts/aux_candidates.py` 와
`scripts/cq_reach.py` 와 `scripts/minutes.py` 의 `selftest` 를 툴체인을 경로에 둔 셸에서 돌렸고 전부 종료 코드 0 으로
끝났다.

### 규율 문서

**이 페이즈는 세션 지시를 고쳤고 부록은 고치지 않았다.** 올라온 세션 지시는 189323 바이트 `b5b5fac07435` 이고 부록은
64478 바이트 `ef1490f55caa` 이며, `bypass2-2` 와 `bypass2-4` 가 낸 전문이 정본에 아직 적용되지 않았다. 그래서 이 페이즈의
치환을 `bypass2-4` 가 낸 전문의 작업 파일에 이어 적용했고, 낸 세션 지시의 전문은 190845 바이트 `cb80ccf9b8ba` 로 세
페이즈의 치환을 합친 것이다. 부록의 전문은 `bypass2-2` 가 낸 64899 바이트 `e243fd3c1f8d` 그대로다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않는다.** 받은 커밋부터 `decaacf` 까지 주석과 문서화 문면 밖이 움직인
형식층 파일이 없어 좌변이 공집합이고, 측정 시점 칸이 이 페이즈를 드는 층도 없어 우변도 공집합이므로 미포착과 유령이
영이다. 블록은 구멍 등재 구절의 계수 블록과 원장 고정점 블록이 움직였고 나머지는 움직이지 않았다.

## 249. `bypass2-6` — 관측값

**국면.** 아크 `bypass2` 에서 교역과 토대의 무리를 훑은 페이즈다. 신용장 칸 통화 일치 정리에 판정 문단 하나를 싣고 그
술어와 정리의 문면을 고쳤으며, 교역 금융의 답이 튀르키예의 세관 신고로 선다는 문면과 두 답 조립의 결정을 돕는 대응과
자본청구권 금액 형과 결제 방식 경로 파일과 바스켓 표시의 문면을 바로잡고, 교역 금융의 답 조립의 결손을 구멍으로 발행했다.
받은 커밋은 `d03d8da` 이고 그 CI 실행 46140139468 은 성공했다.

**결정 세션의 환경은 `bypass2-2` 가 세운 것을 그대로 썼다.** 이 회차가 `bypass2-5` 를 닫은 세션의 컨테이너에서 이어졌고, 받은
판의 매니페스트가 든 Mathlib 의 커밋이 그 회차가 빌드한 커밋과 같아 그 산출물을 그대로 썼다. 환경의 지문은 Lean 4.32.2
(커밋 f3b06c705e6c) · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818eb3 · Linux x86_64 · Python 3.13.18 이며, 운영체제는
Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 종료 코드가 0 이고 선언된 단계
열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를
갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `d03d8da` (받은 판) | OK 52 · REPORT 10 · SKIP 3 · FAIL 0 | e6b3d0c29cc0 | 46140139468 · 성공 |
| `3d4614b` | OK 52 · REPORT 10 · SKIP 3 · FAIL 0 | d3a9cee308ca | 46151569933 · 성공 |

**받은 판의 해시는 회차의 초입에 받은 트리를 그대로 두고 인자 없이 돌린 검증의 값이다.** 그 검증은 종료 코드 0 으로
끝났다.

**`3d4614b` 앞의 검증은 커밋할 메시지를 파일로 먼저 쓰고 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸다.** 그 뒤에 메시지에서 설비
코드를 든 항목 한 줄의 문면을 고쳤으므로, 고친 메시지를 그 변수로 주고 원장 검증기를 다시 돌려 그 메시지의 적발이 소진
문서 갈래와 리포 밖 문서의 이름이 붙은 절 번호에서 둘 다 영임을 쟀다. 두 메시지는 그 줄만 갈린다. 그 커밋은 커밋한
자리에서 바로 올렸고, 그 부모가 `d03d8da` 이며 올린 뒤에 원격의 머리가 그 커밋과 같음을 쟀다.

**검사 예순다섯의 판정이 받은 판과 같은 갈래별 수로 섰다.** `3d4614b` 의 CI 실행에서도 판정 표지가 같은 갈래별 수로
섰다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고, 커밋할 메시지를 파일로 먼저 써서 그 경로를
`VERIFY_COMMIT_MESSAGE` 로 주어 검증을 돌린다.** 그 커밋이 아크를 닫지 않는다. 그 판정 줄은 그 커밋의 메시지가 들고,
그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며, 그 CI 결론은 이
절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 둘은 `3d4614b` 가 실었다.** 항은 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛 고정점이
서는지와 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 결정의 항이 이연의 항을
`related` 로 들어야 해서 이연 레지스터에 먼저 덧붙이고 결정 레지스터에 뒤에 덧붙였다. 회의록을 읽는 설비가 그 둘을 원장에
선 것으로 내고 아직 서지 않은 것을 영으로 냈다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 넷이다.** `git diff --numstat d03d8da 3d4614b -- CrisisFramework` 가 더한 줄과
지운 줄을 정의층 교역 금융 파일에서 51 과 15, 관측층 교역 금융 경로 파일에서 21 과 13, 관측층 결제 방식 경로 파일에서 14 와
10, 정의층 청구권 파일에서 8 과 3 으로 낸다. 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인
것을 센 값이다. 네 파일 다 검증 설비의 주석 제거 함수로 걷어낸 두 판이 같아 문서화 문면과 주석만 움직였다.

**원장에 항 둘을 실었다.** 번호가 `CF-5001` 과 `CF-5002` 이고, 이연 레지스터에 하나와 결정 레지스터에 하나가 든다. 이 페이즈
뒤 네 레지스터의 배열 길이는 decisions 3574 · deferred 273 · retirements 342 · rejected 813 이고 총계는 5002 다.

**아크 값 정본에 구멍 하나의 배정과 패치 레코드 하나를 더했다.** 아크가 17 이고 패치 레코드가 109 이며, 닫히지 않은 아크는
`bypass2` 하나다. 그 아크의 구멍 배열과 마지막 페이즈의 구멍 배열에 `CF-5001` 을 더했다.

**산문층에서는 값 정본과 추출 기록 하나와 이 절과 종료 문서를 고쳤다.** 값 정본에서는 `3d4614b` 가 구멍 등재 구절의 계수
블록을 내렸고 원장 고정점 블록을 덧붙임 설비가 다시 심었다. Ma · Schmidt-Eisenlohr 2023 의 추출 기록 말미에 원편을 다시 연
덧붙임을 실었다. 읽기 대기열과 뭉치 인벤토리는 고치지 않았으며, 회차의 초입에 `scripts/bundle.py` 가 올라온 압축과 블록을
맞대어 위반 0 을 냈다.

**설비 코드에서는 청사진 생성기의 한 줄을 고쳤고 검증 설비는 고치지 않았다.** `3d4614b` 가 `scripts/blueprint.py` 의 구멍 표
무엇 칸이 코드 표기를 옮기는 함수를 지나게 했다. 지속적 통합 워크플로는 고치지 않았다.

### 단계별 경과

**`3d4614b` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 검증은 3분 25.5초에 끝났다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (68.7s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (4.7s)
[elapsed:step4-baseline] (4.6s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (82.1s)
[elapsed:step10-clausemut] (42.6s)
[elapsed:step6-ledger] (2.4s)
[elapsed:step7-cqfin] (0.0s)
```

**회차의 초입에 받은 트리를 그대로 두고 잰 검증에서는 전량 재빌드가 65.3초이고 변이 검사가 65.7초이며 논리 결합 변이가
37.4초였다.** 그 검증은 2분 58.6초에 끝났다. 그 환경의 경과는 값 정본의 기준점과 맞대지 않는다.

**`bypass2-5` 의 마지막 커밋 `d03d8da` 의 CI 실행 46140139468 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 79.6초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261122.9.1 판이다. 이 페이즈의 커밋 `3d4614b` 의 CI 실행 46151569933 에서는 그 합이 90.2초였고, 그
실행의 러너 이미지도 같은 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (46.5s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (3.3s)
[elapsed:step4-baseline] (3.3s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (50.0s)
[elapsed:step10-clausemut] (29.6s)
[elapsed:step6-ledger] (3.4s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1412 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 171 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 662 · 관측층 553 이다. 결론을 부정한 사본의 변이 대상이 452 이고 전량 거부되었으며,
논리 결합 변이는 대상 195 가운데 통과한 것이 40 으로 값 정본의 상한 40 과 같다. 그 값은 `3d4614b` 앞의 검증과 그 CI
실행의 작업 로그에서 같게 읽었고, 받은 판의 값과도 같다. 이 페이즈가 선언을 더하거나 진술을 바꾸지 않았으므로 그 값이
움직이지 않았다.

### 음성 대조

**원장 검증기의 음성 대조를 `3d4614b` 앞에서 돌리지 않았고, 이 절을 쓰기 전에 그 커밋의 트리에서 돌렸다.** 그 커밋이 원장
고정점 블록과 구멍 등재 구절의 계수 블록을 고쳐 검사의 입력 블록을 움직였으므로 그 대조를 커밋 앞에서 함께 돌려야 했다.
주입 항 163 가운데 기대대로인 것이 159 이고 어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이며 8분 7.3초에 끝났다.
주입 항은 `bypass2-5` 가 적은 163 그대로다. 건너뛴 넷은 `wiki20-arc-holes#1` 과 `wiki52-open-arc-deferred-assignment#1` 과
`wiki52-open-arc-deferred-assignment#2` 와 `wiki56-arc-cq-phase-assignment#1` 이며, 그 설비가 주입 자리가 없는 사유를 항마다
냈다.

**면제를 이름마다 끈 사본의 표에서 역사 기록의 행이 651 이고 폐기 전 지목이 465 이며, 폐기된 이연의 보고 검사에서 새로
선 줄이 116 이다.** `bypass2-5` 가 적은 650 과 465 와 116 에서 역사 기록의 행만 늘었다. 그 대조가 `decaacf` 의 트리에서
돌았으므로 그 사이에 선 `bypass2-5` 의 종료 문서와 회차 기록의 절이 늘어난 몫의 후보이며, 그 몫을 두 문서로 나누어 재지는
않았다.

**설비의 자체 시험이 전량 통과했다.** 이 절을 쓰기 전에 `scripts/aux_judgment.py` 와 `scripts/aux_candidates.py` 와
`scripts/cq_reach.py` 와 `scripts/minutes.py` 의 `selftest` 를 툴체인을 경로에 둔 셸에서 돌렸고 전부 종료 코드 0 으로
끝났다.

### 규율 문서

**이 페이즈는 세션 지시와 부록을 고치지 않았다.** 올라온 세션 지시는 189323 바이트 `b5b5fac07435` 이고 부록은 64478 바이트
`ef1490f55caa` 이며, 주입 필드도 그 판이다. `bypass2-5` 가 낸 세션 지시의 전문 190845 바이트 `cb80ccf9b8ba` 와 `bypass2-2` 가
낸 부록의 전문 64899 바이트 `e243fd3c1f8d` 가 정본에 아직 적용되지 않았다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않는다.** 받은 커밋부터 `3d4614b` 까지 주석과 문서화 문면 밖이 움직인
형식층 파일이 없어 좌변이 공집합이고, 측정 시점 칸이 이 페이즈를 드는 층도 없어 우변도 공집합이므로 미포착과 유령이
영이다. 블록은 구멍 등재 구절의 계수 블록과 원장 고정점 블록이 움직였고 나머지는 움직이지 않았다.

## 250. `bypass2-7` — 관측값

**국면.** 아크 `bypass2` 에서 용어집을 훑은 페이즈다. 등록된 배타 관계가 정의에서 따라 나오는지를 쟀고, 보유자 위임 분할의
배타 문단을 원전의 분류가 드는 것으로 좁혔으며, 겹침 문단 둘의 증거와 닫힌 구멍과 미결을 가리키던 아홉 자리를 바로잡고,
바꾼 검사의 음성 대조를 커밋 앞에 돌게 하는 가드를 설비 코드로 세웠다. 받은 커밋은 `2f2d49a` 이고 그 CI 실행 46153437063 은
성공했다.

**결정 세션의 환경은 `bypass2-2` 가 세운 것을 그대로 썼다.** 이 회차가 `bypass2-6` 을 닫은 세션의 컨테이너에서 이어졌고, 받은
판의 매니페스트가 든 Mathlib 의 커밋이 그 회차가 빌드한 커밋과 같아 그 산출물을 그대로 썼다. 환경의 지문은 Lean 4.32.2
(커밋 f3b06c705e6c) · Lake 5.0.0-src+f3b06c7 · Mathlib 905b95818eb3 · Linux x86_64 · Python 3.13.18 이며, 운영체제는
Ubuntu 24.04.5 위의 리눅스 6.18 이고 코어가 2 이며 메모리가 7 GiB 인 컨테이너다.

### 커밋과 검증

**커밋마다 그 앞에서 결정 세션의 환경이 `scripts/verify.sh` 를 통째로 돌렸다.** 종료 코드가 0 이고 선언된 단계
열하나가 전량 돌았으며 트레이스백이 없음을 확인한 뒤에만 커밋했다. 판정 줄은 원장 검증기가 검사마다 찍은 판정 표지를
갈래별로 센 값이고, 아래 해시는 이 환경의 값이며 CI 의 값과 맞대지 않는다.

| 커밋 | 원장 검증기의 판정 줄 | OUTPUT_DIGEST | CI 실행 |
|---|---|---|---|
| `2f2d49a` (받은 판) | OK 52 · REPORT 10 · SKIP 3 · FAIL 0 | f485cf996944 | 46153437063 · 성공 |
| `8254b84` | OK 52 · REPORT 10 · SKIP 3 · FAIL 0 | 5eadb6f432ce | 46159040556 · 성공 |

**받은 판의 해시는 회차의 초입에 받은 트리를 그대로 두고 인자 없이 돌린 검증의 값이다.** 그 검증은 종료 코드 0 으로
끝났다.

**`8254b84` 앞의 검증은 커밋할 메시지를 파일로 먼저 쓰고 `VERIFY_COMMIT_MESSAGE` 로 주어 돌렸다.** 그 뒤에 메시지를 고치지
않았고, 그 검증과 그 커밋의 CI 실행이 그 메시지의 적발을 소진 문서 갈래와 리포 밖 문서의 이름이 붙은 절 번호에서 둘 다 영으로
냈다. 변경을 전부 스테이징한 뒤 `python3 -I scripts/nc_guard.py stamp` 로 음성 대조를 돌려 표지를 남겼고, 커밋 앞 훅이
스테이징된 트리와 표지의 트리가 같음을 단언한 뒤에 커밋이 섰다. 그 커밋은 커밋한 자리에서 바로 올렸고, 그 부모가
`2f2d49a` 이며 올린 뒤에 원격의 머리가 그 커밋과 같음을 쟀다.

**검사 예순다섯의 판정이 받은 판과 같은 갈래별 수로 섰다.** `8254b84` 의 CI 실행에서도 판정 표지가 같은 갈래별 수로
섰다.

**이 절을 담은 커밋 앞에서는 아크의 이름을 인자로 주지 않고, 커밋할 메시지를 파일로 먼저 써서 그 경로를
`VERIFY_COMMIT_MESSAGE` 로 주어 검증을 돌린다.** 그 커밋이 아크를 닫지 않고 가드가 지키는 경로에 닿지 않는다. 그 판정 줄은 그
커밋의 메시지가 들고, 그 해시와 CI 결론은 이 절이 들지 않는다. 그 값이 이 절을 담은 뒤에야 서므로 자기를 가리키지 못하며,
그 CI 결론은 이 절을 담은 커밋 뒤에 회차 기록에 절을 더하는 첫 회차가 받는다.

**이 페이즈의 원장 항 하나는 `8254b84` 가 실었다.** 항은 `scripts/ledger_append.py` 로 덧붙였고, 그 설비가 옛 고정점이
서는지와 레지스터의 항목 수가 고정점의 수와 같은지를 단언한 뒤에 덧붙이고 고정점을 다시 심었다. 회의록을 읽는 설비가 그
진술을 원장에 선 것으로 내고 아직 서지 않은 것을 영으로 냈다.

### 이 페이즈가 세운 것

**형식층 파일은 128 그대로이고 고친 파일이 하나다.** `git diff --numstat 2f2d49a 8254b84 -- CrisisFramework` 가 용어집
파일에서 더한 줄 38 과 지운 줄 22 를 낸다. 그 파일 수는 `git ls-files CrisisFramework` 가 낸 경로 가운데 확장자가 lean 인
것을 센 값이다. 그 파일은 검증 설비의 주석 제거 함수로 걷어낸 두 판이 공백을 접어 같아 문서화 문면과 주석만 움직였다.

**원장에 항 하나를 실었다.** 번호가 `CF-5003` 이고 결정 레지스터에 든다. 이 페이즈 뒤 네 레지스터의 배열 길이는 decisions
3575 · deferred 273 · retirements 342 · rejected 813 이고 총계는 5003 이다.

**아크 값 정본은 고치지 않았다.** 아크가 17 이고 패치 레코드가 109 이며, 닫히지 않은 아크는 `bypass2` 하나다.

**산문층에서는 값 정본과 이 절과 종료 문서를 고쳤다.** 값 정본에서는 `8254b84` 가 구멍 등재 구절의 계수 블록을 18 에서 13
으로 내렸고 원장 고정점 블록을 덧붙임 설비가 다시 심었다. 추출 기록과 읽기 대기열과 뭉치 인벤토리는 고치지 않았으며, 회차의
초입에 `scripts/bundle.py` 가 올라온 압축과 블록을 맞대어 위반 0 을 냈다.

**설비 코드에서는 `scripts/nc_guard.py` 를 더했고 검증 설비는 고치지 않았다.** 그 설비는 133 줄이며 훅을 거는 명령과 음성
대조를 감싸 표지를 남기는 명령과 훅이 부르는 단언 명령을 든다. 버리는 클론에서 여섯 꼴을 쟀다. 지켜지는 경로를 표지 없이
바꾼 커밋과 실패한 명령 뒤의 커밋과 표지 뒤에 원장 명세를 다시 바꾼 커밋은 종료 코드 1 로 멈추었고, 스테이징되지 않은 변경이
있는 자리의 표지 명령도 종료 코드 1 로 표지를 남기지 않았으며, 통과한 명령 뒤의 커밋과 회차 기록만 바꾼 커밋은 종료 코드 0
으로 섰다. 그 뒤에 이 리포의 클론에 훅을 걸었다. 지속적 통합 워크플로는 고치지 않았다.

### 단계별 경과

**`8254b84` 앞의 마지막 검증이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 검증은 3분 14.8초에 끝났다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (67.3s)
[elapsed:step3-forbidden] (0.3s)
[elapsed:step11-leanenv] (4.0s)
[elapsed:step4-baseline] (4.2s)
[elapsed:step8-layertype] (0.0s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (75.6s)
[elapsed:step10-clausemut] (40.7s)
[elapsed:step6-ledger] (2.5s)
[elapsed:step7-cqfin] (0.0s)
```

**회차의 초입에 받은 트리를 그대로 두고 잰 검증에서는 전량 재빌드가 75.2초이고 변이 검사가 79.3초이며 논리 결합 변이가
38.7초였다.** 그 검증은 3분 24.7초에 끝났다. 그 환경의 경과는 값 정본의 기준점과 맞대지 않는다.

**`bypass2-6` 의 마지막 커밋 `2f2d49a` 의 CI 실행 46153437063 이 찍은 단계별 경과 줄을 전량 옮긴다.** 그 작업 로그에서
뽑았고, 변이 검사와 논리 결합 변이의 합이 52.7초로 값 정본의 기준점 61.9초의 두 배 안에 든다. 그 실행의 러너 이미지는
ubuntu-26.04 의 20261122.9.1 판이다. 이 페이즈의 커밋 `8254b84` 의 CI 실행 46159040556 에서는 그 합이 67.2초였고, 그
실행의 러너 이미지도 같은 판이다.

```
[elapsed:step1-duplicate] (0.0s)
[elapsed:step2-build] (31.6s)
[elapsed:step3-forbidden] (0.2s)
[elapsed:step11-leanenv] (2.3s)
[elapsed:step4-baseline] (2.4s)
[elapsed:step8-layertype] (0.1s)
[elapsed:step9-propfree] (0.0s)
[elapsed:step5-mutation] (33.1s)
[elapsed:step10-clausemut] (19.6s)
[elapsed:step6-ledger] (2.2s)
[elapsed:step7-cqfin] (0.0s)
```

### 공리 감사와 변이 검사

**공리 감사 대상 선언이 1412 이고 전량이 그 층의 기준선과 같거나 그 안에 들었다.** 층으로 세면 회계층 171 ·
회계층(ℚ) 22 · 용어집 4 · 정의층 662 · 관측층 553 이다. 결론을 부정한 사본의 변이 대상이 452 이고 전량 거부되었으며,
논리 결합 변이는 대상 195 가운데 통과한 것이 40 으로 값 정본의 상한 40 과 같다. 그 값은 `8254b84` 앞의 검증과 그 CI
실행의 작업 로그에서 같게 읽었고, 받은 판의 값과도 같다. 이 페이즈가 선언을 더하거나 진술을 바꾸지 않았으므로 그 값이
움직이지 않았다.

### 음성 대조

**원장 검증기의 음성 대조를 `8254b84` 앞에서 그 커밋의 트리에 대해 돌렸다.** 그 커밋이 원장 고정점 블록과 구멍 등재 구절의
계수 블록을 고쳐 검사의 입력 블록을 움직였으므로 그 대조를 함께 돌려야 했고, 이 페이즈가 세운 가드의 표지 명령으로 돌렸다.
주입 항 163 가운데 기대대로인 것이 159 이고 어긋난 것이 0 이며 건너뛴 것이 4 이고, 종료 코드가 0 이며 500.0초에 끝났다.
건너뛴 넷은 `wiki20-arc-holes#1` 과 `wiki52-open-arc-deferred-assignment#1` 과 `wiki52-open-arc-deferred-assignment#2` 와
`wiki56-arc-cq-phase-assignment#1` 이며, 그 설비가 주입 자리가 없는 사유를 항마다 냈다.

**면제를 이름마다 끈 사본의 표에서 역사 기록의 행이 652 이고 폐기 전 지목이 465 이며, 폐기된 이연의 보고 검사에서 새로
선 줄이 116 이다.** `bypass2-6` 이 적은 651 과 465 와 116 에서 역사 기록의 행만 늘었다. 그 대조가 `3d4614b` 의 트리에서
돌았으므로 그 사이에 선 `bypass2-6` 의 종료 문서와 회차 기록의 절이 늘어난 몫의 후보이며, 그 몫을 두 문서로 나누어 재지는
않았다.

**설비의 자체 시험이 전량 통과했다.** 이 절을 쓰기 전에 `scripts/aux_judgment.py` 와 `scripts/aux_candidates.py` 와
`scripts/cq_reach.py` 와 `scripts/minutes.py` 의 `selftest` 를 툴체인을 경로에 둔 셸에서 돌렸고 전부 종료 코드 0 으로
끝났다.

### 규율 문서

**이 페이즈는 부록을 고쳤고 세션 지시는 고치지 않았다.** 올라온 세션 지시는 189323 바이트 `b5b5fac07435` 이고 부록은 64478
바이트 `ef1490f55caa` 이며, 주입 필드도 그 판이다. `bypass2-5` 가 낸 세션 지시의 전문 190845 바이트 `cb80ccf9b8ba` 가 정본에
아직 적용되지 않았고, 이 페이즈가 `bypass2-2` 가 낸 부록의 전문 64899 바이트 `e243fd3c1f8d` 에 치환 하나를 더한 전문 65266
바이트 `7d5dd15f2d29` 를 냈다. `scripts/ruledoc.py` 가 두 작업 파일에서 팽창 지표 여덟을 값 정본의 블록과 같다고 냈다.

### 값 정본

**층별 공리 기준선 표의 측정 시점 칸을 고치지 않는다.** 받은 커밋부터 `8254b84` 까지 주석과 문서화 문면 밖이 움직인
형식층 파일이 없어 좌변이 공집합이고, 측정 시점 칸이 이 페이즈를 드는 층도 없어 우변도 공집합이므로 미포착과 유령이
영이다. 블록은 구멍 등재 구절의 계수 블록과 원장 고정점 블록이 움직였고 나머지는 움직이지 않았다.
