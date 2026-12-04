# Report of task t07-paper-team-lead

This report records the work of the lead of the agent team that writes the paper in papers/. The lead works on the branch agent/t07-paper-team-lead, which it created from commit e5e15d95385dd448d27ba044031a7d42f39a4c83 of main. That commit is commit C in this report.

The lead updated this report after each merge, and the report is complete at the last commit of the branch. The section "Chapter tasks" gives the state of every chapter task, and one section for each task gives the review of the lead and the last report of the teammate. The sections after the task sections report chapters 1 and 13, the step "Harmonizing", the four joined lists of the teammates and the three lists of the lead.

## Chapter tasks

The table lists the eleven chapter tasks in the order in which the lead assigns them. The state of a task is one of four values. A task is waiting while no teammate holds it. A task is assigned while a teammate writes or revises its chapter. A task is merged after its chapter passed the review and the lead merged its branch. A task is failed after its chapter failed its third review.

| Order | Task | Chapter file | State | Reviews | Merge commit |
|---|---|---|---|---|---|
| 1 | t08-chapter-framework | papers/chapters/02-framework.tex | merged | 1 | dae84250e9445c071427db8b8d4761970b4e3743 |
| 2 | t11-chapter-collateral | papers/chapters/05-collateral.tex | merged | 1 | 7230987e39a9b3a60c6549b0459804bc19a1dd45 |
| 3 | t13-chapter-currency | papers/chapters/07-currency.tex | merged | 1 | 8247b8f433776238ab7c8241401345b17ca0313a |
| 4 | t16-chapter-sanctions | papers/chapters/10-sanctions.tex | merged | 1 | 51375bc1613ee6790c9aed134793656a6334adca |
| 5 | t09-chapter-nodes | papers/chapters/03-nodes.tex | merged | 1 | 404d1a006b8a98257c82ade34f7003d1186109f3 |
| 6 | t10-chapter-claims | papers/chapters/04-claims.tex | merged | 1 | e75c3a3a439fa258730621f6829a1a459df65103 |
| 7 | t12-chapter-hierarchy | papers/chapters/06-hierarchy.tex | merged | 1 | b2453cecc8a9e21e470ca23ecdb65cb6e46c8959 |
| 8 | t14-chapter-holders | papers/chapters/08-holders.tex | merged | 1 | 5743420b15f074b75569929ba41bc8f94397425e |
| 9 | t15-chapter-tradefinance | papers/chapters/09-tradefinance.tex | merged | 1 | 937baac030febb68dfa433a8ea00c69078697e12 |
| 10 | t17-chapter-auxiliary | papers/chapters/11-auxiliary.tex | merged | 1 | 60a88cbc3e1009cb6cb4d6c736e2e91221ef85d3 |
| 11 | t18-chapter-holes | papers/chapters/12-holes.tex | merged | 1 | ff7f4a49ea0f3aa10d1cc94dfe59d61c0d2dcbab |

## How the lead reviews a chapter

The lead checks the conditions of the section "Review" of its instructions with the procedure below. The procedure states the test that the lead applies where a condition leaves a case open, so that the decision session can judge each test.

- **Paths, assignment and build.** The lead runs `git diff --name-only C agent/<task-id>` in the main worktree, `python3 scripts/chapters.py` at the root of the worktree of the teammate, and `latexmk -lualatex -interaction=nonstopmode -outdir=build main.tex` in papers/ of that worktree. The lead reads build/main.log for TeX errors, undefined citations, undefined references and labels that are defined more than once. The lead also compares the head of the chapter file, up to the label of the chapter, with the skeleton at commit C.
- **Names.** The lead built the Lean library in the main worktree at commit C with `lake build`, imported every module under CrisisFramework/ in one Lean file outside the repository, and wrote each constant of those modules to a list with its kind, its module, its lines and its docstring. A name in `\lean{...}` passes when the list holds it.
- **Contributions.** A theorem counts as a contribution when the first sentence of the T-3 paragraph of its docstring contains 기여다, 보조 보정이 아니다, 기여로 센다 or 기여 목록에 든다, and as an auxiliary lemma when that sentence contains 보조 보정이다, 보조 보정이며 or 주 정리의 전개만으로 따라온다. At commit C this rule classifies 377 theorems as contributions and 140 as auxiliary lemmas, and it leaves no T-3 paragraph unclassified. A contribution passes when its label `decl:<full name>` stands inside a LaTeX environment `theorem`.
- **Holes.** The lead computes the holes of the assigned files from docs/decisions/deferred.json at commit C as papers/README.md defines them: the items whose field `layer` is not `meta` and whose ID stands in a docstring (`/-- ... -/`) of an assigned file, together with the items of the same layers whose field `related` contains an ID that a marker `-- DD:<ID>` of an assigned file names. A hole passes when its ID stands in the last section of the chapter.
- **Statements.** The lead reads each LaTeX environment `definition` and `theorem` next to the Lean source, without the docstrings, of every declaration that the optional argument of the LaTeX environment names, and compares the hypotheses, the quantifiers and the conclusion.
- **Wording.** A script lists each em dash, written as the character or as `---`, each word of the SPELLING block, and each pattern of the WATCHLIST block outside `leancode`. The lead rereads each sentence that the script lists. A watchlist word in its technical sense, such as leverage in finance, passes.
- **Verbs.** A script lists each sentence with a verb of evidence or of cause, and the lead compares the verb with the class of evidence of the claim. The first use of "hole" passes when it reads "definitional hole".
- **Translation.** A chapter passes when the reader can tell that an English rendering of a docstring or of a ledger entry is our translation. A statement at the head of the chapter that covers every such rendering of the chapter meets this test, and so does a statement at the rendering.
- **Numbers.** Test: a numeral or a number word is a number in the sense of papers/README.md when it gives a count, an amount, a share or another value of the ledger, the formalization or data that a reader cannot verify from the names that the same passage lists. A count of items that the same passage names one by one, a literal inside a Lean statement, the year of an event that a cited work reports and a value that a cited work states are outside this test. Each number inside the test passes when it is a placeholder `[N = ?]` or when the report of the teammate gives the notebook output or the command for it.

Each task section below lists the remarks of the lead that are not failing items. A remark names a divergence from the writing rules or from papers/README.md that no condition of the section "Review" covers, and the lead leaves it for the decision session.

## Task t08-chapter-framework

The lead merged the branch agent/t08-chapter-framework with the merge commit dae84250e9445c071427db8b8d4761970b4e3743. The chapter passed review 1 of 1. The merged head of the branch agent/t08-chapter-framework is 11358a6413a3137fd180b567e244714e6427c0a6.

### Review of the lead

Review 1 found no failing item. The chapter holds 33 LaTeX environments, 32 of the kind `definition` and one of the kind `theorem`, and each item of CQ-fin stands in a LaTeX environment `definition` with the label of its structure. The one contribution of the assigned files stands in a LaTeX environment `theorem`, the last section names all 5 holes of the assigned files, and the chapter uses `\leancommit` once. The lead compared all 33 English statements with their Lean statements. A script confirmed that the list of the 149 constructors of `CrisisFramework.Glossary.Concept` in the chapter equals the list of the Lean file in content and in order, and that the counts of the relations in `CrisisFramework.Glossary.registry` and the parts of its 15 partitions in the table of partitions equal those of the Lean file. The build ends with exit status 0, and its log reports no undefined citation, no undefined reference and no label that is defined more than once.

The lead decided one open case. The LaTeX environment of `CrisisFramework.Glossary.registry` states the type of the list and what the list holds, and it does not list the 140 elements. The lead accepted it, because the Lean statement of this definition is its type, and the chapter gives the composition of the value by counts with their commands and by the table of partitions.

Remarks that are not failing items:

- The names `\lean{CrisisFramework.Accounting.creditSupply}`, `\lean{CrisisFramework.Accounting.meetsLiabilityCapAmount}` and `\lean{CrisisFramework.Accounting.debtCapacityHeadroom}` stand in one place without a `\cref{ch:<name>}` in the same paragraph.
- The chapter omits the V-4 case of the partition of the pledgeable asset, because its docstring cites a press report that has no entry in papers/references.bib.
- The chapter states its witnesses in prose with `\lean{...}` and not in LaTeX environments, except `CrisisFramework.Observation.ConstraintInputChannel.noSource`.
- The build log reports 20 overfull boxes. The chapter sets `\sloppy` after its head and `\fussy` at its end.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
Chapter 2 is written and pushed on `agent/t08-chapter-framework` at commit 11358a6, and every check of "Done when" passes. I sent this report to the lead with SendMessage and repeat it here in full.

The branch starts from e5e15d95385dd448d27ba044031a7d42f39a4c83 in the worktree `/root/workspace/crisis_framework/.worktrees/t08-chapter-framework`. The chapter has five sections:
- the method: the layers, the heads of docstring paragraphs, the ledger, the definitional holes, and the one statement of `\leancommit`;
- the glossary layer;
- the constraint and the node state, with the disclosure channels for the inputs of the constraint liability cap;
- CQ-fin, with its answer types and its thirteen items;
- the holes of the assigned files.

**1. Files written or changed**
- `/root/workspace/crisis_framework/.worktrees/t08-chapter-framework/papers/chapters/02-framework.tex` is the only path that `git diff --name-only e5e15d9 agent/t08-chapter-framework` prints.
- The commits are 8b4cbd6, 7bc5e40, 6a83d62, e1eda2f, 660eb2c, f517325 and 11358a6.

**2. Checks run, with results**
- **`python3 scripts/chapters.py`** at the worktree root exits with 0. It reports 범위 153, 배정 줄 153, 미포착 0, 유령 0, 중복 0 and 어긋난 줄 0.
- **`latexmk -lualatex -outdir=build main.tex`** in `papers/`, run after `latexmk -C`, exits with 0. The log reports no undefined citation, no undefined reference and no label defined twice, and `main.blg` has no WARN or ERROR. The tools were Latexmk 4.88, LuaHBTeX 1.17.0 from TeX Live 2023 and biber 2.20.
- **`\lean` names:** a script reads every `.lean` file at e5e15d9 with `git show`, tracks the namespace and end lines, and collects the declaration names. All 46 distinct names in `\lean{...}` exist at that commit.
- **Labels:** each of the 33 Definition and Theorem environments carries a `decl:` label equal to its `\lean` name. Each CQ-fin item stands in a Definition with the label `decl:CrisisFramework.Observation.CQ.<Name>`.
- **Contributions:** the files of this chapter hold one theorem, `CrisisFramework.Observation.constraintInputs_split_across_channels`. Its T-3 classification calls it a contribution, and it stands in a Theorem with its label.
- **`\leancommit`:** the chapter uses the command exactly once.
- **Holes:** a script applies the definition of `papers/README.md` to `deferred.json` and `retirements.json`.
  - `Constraint.lean` has CF-5220.
  - `CompetencyQuestion.lean` has CF-697, CF-698, CF-5110 and CF-5154.
  - `Core.lean` and `ConstraintInputChannel.lean` have no hole.
  - K-8 (CF-151) has the layer `meta`, so it is no hole, and the chapter says so.
- **Style:**
  - The prose has no em dash and no en dash, and no word of the SPELLING block appears.
  - I reread each watchlist hit, rewrote "stands as" and "serves as", and replaced "reconciles". "Leverage" remains only in its sense in finance.
  - The first use of "hole" reads "definitional holes".
  - Each paragraph that renders a docstring, a ledger entry, `SPEC.md` or the Korean prose of `docs/baseline.md` says that the rendering is our translation.
- **Remote:** the branch on the git remote origin points at 11358a6, the same commit as the local HEAD.

**3. Not done, with reasons**
- I did not run lake or lean, because the lead's message forbids it. I checked the declarations by parsing the files at commit C.
- I could not look at the rendered PDF, because pdftoppm and pdftotext are not installed, so I checked only the log.
- About 15 overfull boxes remain. They come from long `\lean` names in the heads of the Definitions and the Theorem and from a few table cells. To reduce them, I set `\sloppy` after the chapter label and `\fussy` at the end of the chapter. The lead may move this setting to the preamble or remove it.
- The Definition of `registry` states its type and the counts of its elements. Table 2.3 lists all 15 partitions with their parts, but the chapter does not list the refinements, exclusions and measurement correspondences one by one. The lead should judge whether this statement meets the review condition on the conclusion of the Lean statement.
- The chapter names the witnesses with `\lean` in prose and does not state them in Definitions. The exception is `ConstraintInputChannel.noSource`, which the theorem uses.
- The optional argument of each CQ-fin Definition reads `\lean{...}, CQ-fin-n`.
- The chapter reports the V-4 cases only for the partitions of the constraint and of the signal.
- The chapter omits the V-4 case of the pledgeable-asset partition, because the docstring cites a Reuters report of June 2014 for it and that report has no bibliography entry.

**4. Terms that the chapter defines because the VOCAB block lacks them**
- **dynamics layer:** the layer that the value `dynamics` of the field `layer` names. It would hold the determination of prices and other values, and it has no file at the commit.
- **witness:** a declaration that constructs a value of a structure or an inductive type and so shows that the type is inhabited (A-3).
- **corresponding informal concept:** the concept of economics, law or accounting that a declaration models, as its docstring states it (D-2).
- **falsification condition:** the paragraph of the docstring of a theorem that states what must be observed for the theorem to be false (T-2).
- **V-4 case:** the real historical case that V-4 requires for each partition of the glossary layer.
- **ledger marker:** the comment `-- DD:CF-<n>` before a declaration, which names the entry that produced the declaration (R-6).
- **source tag:** a constructor of `SourceTag`, which names a kind of publication or data from which a concept can be measured.
- **disclosure channel:** a structure of the observation layer whose Boolean fields record what one disclosure norm or one system of publication gives for a concept, or a value of such a structure (공시 경로).
- **answer assembly:** a declaration of the observation layer that builds a value of the structure of a CQ-fin item (답 조립).
- **refinement, exclusion, partition, measurement correspondence:** the relations of V-2 (refines, excludes, partitions, measuredBy).
- **node state:** the structure `NodeState`; the term comes from its identifier.

**5. Works without an entry in `papers/references.bib`**
The chapter cites no work that lacks an entry. The chapter left out only the Reuters report of June 2014, as item 3 states. If the lead wants that V-4 case reported, the report needs an extraction record and a bibliography entry first.

**6. Numbers and the commands that give them**
I ran each command at the root of the worktree at commit e5e15d9, with GNU sed 4.9, GNU grep 3.11 and GNU Awk 5.3.1.
- **149 constructors of `Concept`:** `sed -n '/^inductive Concept where/,/deriving/p' CrisisFramework/Glossary/Core.lean | grep -cE '^\s*\| '`
- **13 constructors of `SourceTag`:** `sed -n '/^inductive SourceTag where/,/deriving/p' CrisisFramework/Glossary/Core.lean | grep -cE '^\s*\| '`
- **140 elements of `registry`:** `sed -n '/^def registry/,/^  \]/p' CrisisFramework/Glossary/Core.lean | grep -cE '^\s*[\[,] \.'`
- **51 refinements, 40 exclusions, 15 partitions and 34 measurement correspondences:** `sed -n '/^def registry/,/^  \]/p' CrisisFramework/Glossary/Core.lean | grep -oE '^\s*[\[,] \.(refines|excludes|partitions|measuredBy)' | awk '{print $2}' | sort | uniq -c`
- **13 items in the block CQFIN:** `grep -c '^CQFIN=' docs/baseline.md`

**7. Labels of other chapters that the chapter cites with `\cref`**
- The chapter cites ch:intro, ch:nodes, ch:claims, ch:collateral, ch:hierarchy, ch:currency, ch:holders, ch:tradefinance, ch:sanctions, ch:auxiliary, ch:holes, ch:conclusion and ch:ai.
- It cites no `decl:` label of another chapter. It names the declarations of other chapters with `\lean` and refers to their chapters with `\cref{ch:...}`:
  - the accounting definitions `creditSupply`, `meetsLiabilityCapAmount`, `debtCapacityHeadroom` and `collateralCapacityAmountOf`;
  - the answer assemblies `repaymentAndAdjustmentFrom` and `debtAssetCurrencyPairingVia`;
  - the type `MeasurementProvenance`.

I am waiting for the lead's answer.
````

## Task t11-chapter-collateral

The lead merged the branch agent/t11-chapter-collateral with the merge commit 7230987e39a9b3a60c6549b0459804bc19a1dd45. The chapter passed review 1 of 1. The merged head of the branch agent/t11-chapter-collateral is 36ae876f4b4fdc022005f71b78dcf58376c8dcc3.

### Review of the lead

Review 1 found no failing item. The chapter holds 201 LaTeX environments, 142 of the kind `definition` and 59 of the kind `theorem`, and 206 labels of declarations. All 52 contributions of the assigned files stand in a LaTeX environment `theorem`, and the last section names all 18 holes of the assigned files. The lead compared all 201 English statements with their Lean statements and found no divergence. The build ends with exit status 0, and its log reports no undefined citation, no undefined reference and no label that is defined more than once.

Remarks that are not failing items:

- The sentence on the first proposition of the cited work on debt capacity across investors ends with "so leverage begets leverage", and "begets" is a figurative verb (rule 1.4 (5)).
- The chapter writes "the author" for the author of a cited work in five places, in the paragraph on the source total via delivery and in the entries of the holes CF-823 and CF-3811. Rule 1.6 (7) uses "the author" for the author of the paper, so a reader can mistake the referent.
- The names `\lean{CrisisFramework.Definition.Term}` and `\lean{CrisisFramework.Definition.Ops}` stand without a `\cref{ch:claims}` in the same sentence. A reference to that chapter stands earlier in the same section in both cases.
- Six sentences say that a docstring cites a work that has no entry in papers/references.bib. The teammate lists those works in section 5 of its report.
- The chapter writes "environment" for the structure `CrisisFramework.Definition.Env` without a qualifier after its first use, and the VOCAB block asks for a qualifier.
- The build log reports 153 overfull boxes, which come from long names in `\lean{...}`. The chapter sets `\sloppy` after its head and `\fussy` at its end, because the command `\lean` of papers/main.tex does not break a name.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
I've written chapter 5 (Collateral and debt capacity) and it passes every check in "Done when". The branch `agent/t11-chapter-collateral` on origin holds the last commit, 36ae876, and the build reports no undefined citation.

The chapter opens with the question it answers, the three CQ-fin items its files answer (CQ-fin-4, CQ-fin-10 and CQ-fin-12) and the order of the sections. Eight concept sections follow, from pledges and collateral chains through to state-contingent capacity and continuation liquidity. The last section names the definitional holes of the assigned files.

## 1. Files written or changed
- `/root/workspace/crisis_framework/.worktrees/t11-chapter-collateral/papers/chapters/05-collateral.tex`

## 2. Checks run, with results
- **`git diff --name-only e5e15d9 agent/t11-chapter-collateral`:** it prints only `papers/chapters/05-collateral.tex`.
- **`python3 scripts/chapters.py` at the worktree root:** exits with 0. It reports 153 assignment lines with no misses, ghosts or duplicates, and 30 assigned files for 05-collateral.
- **`latexmk -lualatex -outdir=build main.tex` (Latexmk 4.88):** exits with 0. The log has no undefined citation, no undefined reference and no label defined twice. Biber gives no warning. Chapter 5 leaves 150 overfull-hbox warnings, all from long names in `\lean{}`.
- **Declaration check:** I parsed every Lean file at commit C with a script.
  - All 268 distinct names in `\lean{}` are full names of declarations at C.
  - All 30 assigned files are named at least once with `\lean`.
  - The 206 `decl:` labels have no duplicates, and each belongs to a declaration of an assigned file.
  - The script classifies 52 theorems as contributions under T-3, counting the wordings 기여다, 보조 보정이 아니다 and 기여로 센다. Each of the 52 stands in a `theorem` environment with its label.
  - No auxiliary lemma stands in an environment.
  - A token check confirms that every definition of the assigned files that appears in a contribution's statement is stated. That check added the two no-source channels, `CrisisFramework.Observation.ShareChannel.noSource` and `CrisisFramework.Observation.CollateralizedBorrowingChannel.noSource`.
- **Holes:** a script applying the definition in papers/README.md finds 18 holes, all through the field `related`. All 18 are retired, so the last section names each one with its retirement's `reason` and `replaced_by` and states no open reopen trigger.
- **Wording:**
  - There is no em dash and no word from the SPELLING block.
  - I reread every watchlist hit. "leverage" is used as the finance term and "key metrics template" is the Basel template's name; I rewrote one "acts as".
  - Verbs for theorems are "states" or "proves".
  - The first use of "hole" reads "definitional hole".
  - An opening paragraph says that every rendering of a docstring or ledger entry is our translation.
  - Sentences no longer open with "They", "It" or "Its" when the referent is not adjacent.

## 3. What was not done, with the reason
- **Overfull boxes:** 150 remain. `\lean` cannot break a long name and it is defined in main.tex, which is outside my path. I added `\sloppy` at the head of the chapter and `\fussy` at its end, which lowered the count from 232.
- **Lean was not run:** the instructions forbid `lake` and `lean` in a linked worktree, so names were checked by parsing the source at C.
- **Excluded cases whose work has no bibliography entry:** I state each such case and say that the docstring cites a work absent from the bibliography. Where an opened work documents the same case, the chapter cites that work instead (minko-2016 for Qingdao).
- **Theorems without a T-3 paragraph:**
  - Stated where the explanation needs them:
    - `sourceTotal_le_pledgedTotal`
    - `exists_pledgedTotal_pos_and_sourceTotal_eq_zero`
    - `exists_claimCoverageTotal_gt_amount`
    - the two ownership existence theorems
    - `collateralCapacityOf_le_of_assetEligible_imp`
    - `collateralCapacityAmountOf_le_of_assetEligible_imp`
    - the two existence theorems of Definition/DebtCapacity
    - `exists_effectiveFundingLimit_eq_collateralAmount`
    - `debtCapacityHeadroom_lt_of_liabilityCap_lt`
    - `effectiveFundingLimit_le_of_hierarchy_above`
  - Named only: the three `_when_resolved` theorems.
- **Judgment paragraphs:** the three (CF-5301, CF-4982 and CF-4986) are described by claim and grade with a reference to `\cref{ch:auxiliary}`. Measuring them is left to that chapter.

## 4. Terms the VOCAB block lacks
- **disclosure channel:** "a structure of the observation layer that records, field by field, which inputs of a definition a given disclosure regime or published report supplies, without holding any value". The chapter defines it in the opening paragraphs.
- **Further terms:** the chapter also uses terms taken from Lean names that the definition environments define but the VOCAB block lacks. The decision session may want rows for them:
  - chain head and chain head via delivery
  - coverage total, pledged total, source total and claim coverage total
  - effective funding limit and debt capacity headroom
  - collateral capacity amount
  - state branch and slack in a state
  - continuation need and initial budget
  - settlor path and entrustee path
  - defeat of a security interest

## 5. Works needed with no entry in papers/references.bib
- **Reuters, June 2014:** report on the Qingdao metal financing, cited in the docstrings of Pledgeable, isClaimBacked, PledgeSet and PledgeChannel.answersStock.
- **Reuters, December 2014:** report on commodity repos at Qingdao, cited in the docstring of Pledge.
- **LME notice 01/122 A122:** cited for ShareSet, ShareSet.hasShareOfKind and ShareChannel.answersShare.
- **LME publication of April 2025 on warehouse stocks:** cited for heldShareTotalOn, ShareFamily, ShareChannel and exchangeWarehouseChannel.
- **BIS Bulletin No 77, September 2023:** cited for PledgeSet.debtCapacityDependsOn.
- **"ISDA 2016":** named in the docstring of `Pledge.pledgeeHolds`. Its provenance line, E-43 §2-4, records annexes A and B of BCBS-IOSCO 2020 rather than an ISDA document. The chapter cites `bcbs-iosco-2020-margin` there and says so. This mismatch between the docstring and the extraction record is worth a look by the decision session.

## 6. Numbers in the chapter
- None in the README's sense, so no command is needed.
- Digits that do appear:
  - years of cases (2008, 2014, 2020, 2022)
  - section identifiers (UCC 1-201, 2-403, 9-315, 9-320 and Rule 2a-7)
  - "footnote 4" of aramonte-schrimpf-shin-2023
  - literals inside Lean statements (time indices 0 and 1, `moneyMatrixTierAccess 0`)
- Event years are not on the README's exempt list, so please judge whether they count.
- The chapter states no count of holes or declarations.

## 7. Labels of other chapters cited with `\cref`
- `ch:claims`, `ch:framework`, `ch:nodes`, `ch:hierarchy`, `ch:currency`, `ch:holders`, `ch:sanctions`, `ch:auxiliary` and `ch:holes`.
- No `\cref{decl:...}` points to another chapter. Declarations of other chapters appear as `\lean{}` with a `\cref{ch:...}`.
````

## Task t13-chapter-currency

The lead merged the branch agent/t13-chapter-currency with the merge commit 8247b8f433776238ab7c8241401345b17ca0313a. The chapter passed review 1 of 1. The merged head of the branch agent/t13-chapter-currency is f0944946864476e7ab80e0e46abec68982e69dfe.

### Review of the lead

Review 1 found no failing item. The chapter holds 176 LaTeX environments, 100 of the kind `definition` and 76 of the kind `theorem`, and 274 labels of declarations. All 106 contributions of the assigned files stand in a LaTeX environment `theorem`, and the last section names all 19 holes of the assigned files. The lead compared the English statement of each of the 274 labeled declarations with its Lean statement and found no divergence. The build ends with exit status 0, and its log reports no undefined citation, no undefined reference and no label that is defined more than once.

Remarks that are not failing items:

- Several LaTeX environments `definition` state more than one declaration of one file, each with its own label. papers/README.md allows one LaTeX environment for several declarations only for theorems that share their hypotheses. The teammate offers in its report to split these environments.
- Two sentences report from a cited work the "effect of a revaluation on imports" without naming the identification strategy of that work (rule 1.6 (2)).
- Twelve names of declarations of other chapters stand inside statements without a `\cref{ch:<name>}` in the same paragraph, such as `\lean{CrisisFramework.Accounting.failsRepayment}`. The chapter refers to the chapter of each name at an earlier use.
- The chapter uses "channel" and "answer assembly" without a definition, as the teammate reports. Many sentences of the form "It rejects ..." open with a pronoun whose noun stands at the head of the previous sentence and not at its end (rule 1.4 (2)).
- The build log reports 168 overfull boxes, which come from long names in `\lean{...}` and from long formulas. The chapter sets `\sloppy` after its head and `\fussy` at its end.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
I've finished chapter 7, "Currencies and funding". All the checks listed under "Done when" pass, and the branch on origin holds the last commit (`f094494`). This message is the report the task asks for.

**Files written or changed**
- `/root/workspace/crisis_framework/.worktrees/t13-chapter-currency/papers/chapters/07-currency.tex` is the only file. `git diff --name-only e5e15d9 agent/t13-chapter-currency` prints only this path.
- I made 16 commits on `agent/t13-chapter-currency`, one per section plus revision passes, and pushed after each.

**Checks run, with results**
- `python3 scripts/chapters.py` at the worktree root exits 0.
- `latexmk -lualatex -outdir=build main.tex` in `papers/` exits 0. The tools are latexmk 4.88, LuaHBTeX 1.17.0 (TeX Live 2023) and biber 2.20. The log reports no undefined citation or reference, and biber reports no warning.
- I wrote a script that reads every Lean file at commit C:
  - All 324 distinct `\lean{...}` names in the chapter are full names of declarations that exist at C.
  - All 274 `decl:` labels are declarations of the assigned files, with no duplicates.
  - All 106 theorems whose T-3 classification is a contribution (written 기여다 or 보조 보정이 아니다) stand in a `theorem` environment with their label.
  - Every assigned file has at least one declaration named with `\lean`.
- The last section names all 19 definitional holes of the assigned files, which I computed from `deferred.json` under the README rule. Every one of them is the target of a retirement, so for each one the section gives the `reason` and `replaced_by` of that retirement.
- The chapter contains no em dash. The only words from the SPELLING list are inside a cite key, and "Significant" appears only in the title of a template. I removed the watchlist phrases I found ("serves as", "stands as", "significant").
- I wrote every statement in a `definition` or `theorem` environment directly from the Lean statement and spot-checked them against the source again.

**What was not done, with the reason**
- I did not run lake or lean, because the lead's instructions forbid it in a linked worktree.
- 167 overfull boxes remain in the build. They come from long names inside `\lean`, which cannot be broken, and from long formulas. A `\sloppy`/`\fussy` pair inside the chapter file brought the count down from 469. The remaining boxes can only be removed by changing `\lean` in `main.tex`, which is outside the paths this task allows me to write.
- Some `definition` environments state several declarations of one file and carry one label each. The README allows that explicitly only for theorems that share their hypotheses, and every grouped theorem environment here meets that condition. If you want one declaration per environment, I can split the definitions.

**Terms the chapter defines because the VOCAB block lacks them**
- **currency standing** (자금조달 통화 등급, after the file `CurrencyStanding.lean`): the assignment of a reach to each currency in each international role.
- **reach** (도달 범위): the step a currency takes in a role, which is confined to its issue area, broader than its home jurisdiction, or pre-eminent.
- **cover candidate** (메울 후보): a currency that is at least as broad as the target currency in both debt denomination and official reserve.
- **jurisdiction basis** (관할권 기준): the choice between the residence basis and the nationality basis.
- **seeker**, **bearer** and **unfilled amount** (조달을 구한 노드, 약정한 노드, 채워지지 않은 몫): the node that sought the funding, the node that committed to take on the shortfall, and the claims of the planned set that a funding failure leaves unfilled.
- **landing** (착지): where a backstop commitment lands, either as a claim or as purchased assets.
- These terms are used without a VOCAB row and without a definition in the chapter: **channel** (공시 경로, from the Lean `*Channel` names) and **answer assembly** (답 조립). "Channel" may collide with the finance sense of the word, as in "transmission channel".

**Works the chapter needed that have no entry in `papers/references.bib`**
- Claessens, Pozsar, Ratnovski and Singh (2012), *Shadow Banking: Economics and Policy*, IMF SDN/12/12. The docstring of `RolloverFailureKind` cites it, through E-06 §10, for its excluded case. The chapter states that case without citing the work.

**Numbers in the chapter and the commands that give them** (C = `e5e15d9`)
- "30 September 2026", "1999", "2012" and "2016": `git show C:CrisisFramework/Observation/CurrencyStandingChannel.lean | sed -n 239,243p`
- "2022" (reference year): `git show C:CrisisFramework/Observation/CurrencyStandingChannel.lean | sed -n 321,325p`
- "1999" (euro area): `git show C:CrisisFramework/Definition/DomesticCurrency.lean | sed -n 65,68p`
- The constants inside stated Lean statements:
  - "= 1" and "= 0": `git show C:CrisisFramework/Accounting/CurrencyMismatch.lean | sed -n 173,178p`
  - "(0, 0)", the components "1" and "0", and "2 ·": `git show C:CrisisFramework/Accounting/FundingLinkMismatch.lean | sed -n '94,102p;314,352p;377,384p;288,295p'`
  - "time 0, horizon 1": `git show C:CrisisFramework/Accounting/FundingShortfall.lean | sed -n 513,521p`
  - "0 ≤" and "0 <" in hypotheses: `git show C:CrisisFramework/Accounting/CurrencyMismatch.lean | sed -n 130p`, `git show C:CrisisFramework/Accounting/CentralBankSwapLine.lean | sed -n 80p`, `git show C:CrisisFramework/Accounting/CurrencyFundingLimit.lean | sed -n '99p;230p;273p;334p'`
  - The phrase "zero otherwise" renders the `else 0` of the sums in these same files.
- Words such as "two" and "both" that count the constructors, fields or sides of a pair are read off the stated declarations at C.

**Labels of other chapters cited with `\cref`**
- `ch:framework`, `ch:claims`, `ch:nodes`, `ch:collateral`, `ch:hierarchy`, `ch:holders`, `ch:auxiliary`, `ch:holes`. The chapter cites no `decl:` label of another chapter.
````

## Task t16-chapter-sanctions

The lead merged the branch agent/t16-chapter-sanctions with the merge commit 51375bc1613ee6790c9aed134793656a6334adca. The chapter passed review 1 of 1. The merged head of the branch agent/t16-chapter-sanctions is 4671fd8c911ecb4338cb0db98e5b8ec47f05f3c6.

### Review of the lead

Review 1 found no failing item. The chapter holds 219 LaTeX environments, 141 of the kind `definition` and 78 of the kind `theorem`, and 219 labels of declarations. All 78 contributions of the assigned files stand in a LaTeX environment `theorem`, and the last section names all 17 holes of the assigned files. The lead compared all 219 English statements with their Lean statements and found no divergence. The build in the worktree of the teammate ends with exit status 0, and its log reports no undefined citation and no label that is defined more than once.

The chapter refers with `\cref{decl:...}` to five declarations of other chapters, which the build in the worktree of the teammate reports as undefined references: `CrisisFramework.Definition.MoneyAsset` and `CrisisFramework.Definition.ParStrength` of chapter 6, and `CrisisFramework.Definition.NetworkKind`, `CrisisFramework.Definition.NetworkMembership` and `CrisisFramework.Observation.bicDirectoryPublication_reads_kind_without_pairs` of chapter 3. Chapter 3 defines the three labels of its declarations. Chapter 6, which the lead merged later, defines the two labels of its declarations, so each of the five references resolves on the branch of the lead, and the step "Harmonizing" changed none of them.

Remarks that are not failing items:

- The chapter cites works with `\cite{...}` inside parentheses that it writes by hand, in 171 places, and papers/README.md names `\textcite` and `\parencite` as the commands of a citation.
- Thirteen names of declarations of other chapters stand in one place without a `\cref{ch:<name>}` in the same paragraph. Eleven of them are constructors of `CrisisFramework.Glossary.Concept`.
- The teammate reports that a build stops when papers/build/ does not exist, because LuaLaTeX cannot write the auxiliary file of an included chapter to papers/build/chapters/. The lead did not observe this in the main worktree, where latexmk created the directory.
- The build log reports 419 overfull boxes, which come from long names in `\lean{...}` and from Lean expressions in `\texttt`.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
## Report on task t16-chapter-sanctions: chapter 10, "Sanctions", is written and pushed

The chapter is on branch `agent/t16-chapter-sanctions` in the worktree `/root/workspace/crisis_framework/.worktrees/t16-chapter-sanctions`. The last commit is `4671fd8`, and the git remote origin holds the same commit. Every check of "Done when" passes. The PDF has 419 overfull lines, and the main cause is that `\lean{...}` names cannot break across lines.

The chapter has a head and nine sections:
- designation and authority discretion
- identification by names and by addresses
- ownership reach and conduct reach
- the timing of a prohibition
- financial messaging access
- prohibited deal kinds and the sanctioned cut
- the lower bound of reach and published ownership data
- the cut in the funding constraint
- definitional holes

It has 78 theorem environments, one for each contribution theorem of the 13 assigned files, and 141 definition environments.

### 1. Files written or changed
- `papers/chapters/10-sanctions.tex` (only this file): `git diff --name-only e5e15d9 origin/agent/t16-chapter-sanctions` prints only this path.

### 2. Checks run and their results
- **Chapter assignment:** `python3 scripts/chapters.py` at the root of the worktree exits 0 and reports 0 misses, ghosts, duplicates and malformed lines.
- **Build:** `latexmk -lualatex -outdir=build main.tex` in `papers/` exits 0. Its log reports no undefined citation and no missing character.
- **Undefined references:** five references are undefined, all to declarations that other chapters must state:
  - `decl:CrisisFramework.Definition.MoneyAsset`, `ParStrength` (chapter 6)
  - `decl:CrisisFramework.Definition.NetworkKind`, `NetworkMembership` (chapter 3)
  - `decl:CrisisFramework.Observation.bicDirectoryPublication_reads_kind_without_pairs` (chapter 3)
- **Lean names:** every `\lean{...}` name and every `decl:` label is the full name of a declaration that exists at commit C. I checked this with a script that indexes the declarations, constructors and fields under `CrisisFramework/` at e5e15d9 from the namespace and declaration lines. I did not run lake or lean.
- **Coverage of the assigned files:** a script confirmed the following.
  - Each of the 13 assigned files has declarations named with `\lean`.
  - Each theorem whose T-3 classification is 기여 stands in a theorem environment with its `decl:` label.
  - The only declarations of the files that the chapter neither states nor names are the A-3 values that show a structure is non-empty (`*.trivial`, `*.constant` and similar). The chapter explains why it leaves them out.
- **Holes:** the last section names all 17 holes that the definition in `papers/README.md` gives: CF-4265, CF-4309, CF-4352, CF-4353, CF-4442, CF-4443, CF-4717, CF-4779, CF-4781, CF-4811, CF-4846, CF-4847, CF-4912, CF-4913, CF-5139, CF-5140 and CF-5179. The ledger has retired all of them, so no reopen trigger applies. For each hole the section states the reason and the `replaced_by` of its retirement.
- **Writing rules:**
  - The chapter contains no em dash, en dash or SPELLING word.
  - I removed or reread every WATCHLIST hit. "significant" remains only in "people with significant control", the name of the UK register.
  - The first use of "hole" reads "definitional hole".
  - Every paragraph that renders a docstring, a ledger entry or an extraction record says "in our translation". The holes section declares this once for all its paragraphs.
  - Counts that the formalization or the ledger gives are rewritten without numerals.

### 3. What was not done, and why
- **Overfull lines (419):** `\lean` in `papers/main.tex` typesets `\detokenize{...}` in `\texttt`, which cannot break, so long Lean names and Lean expressions run into the margin. A fix belongs in the preamble, which is outside the path that this task may change. I recommend a global fix, for example breaks after dots inside `\lean`, or `\sloppy`.
- **Build from a deleted build directory:** after I ran `rm -rf build`, lualatex stopped at the prompt "Please type another output file name" because `build/chapters/` did not exist. The build passes once that directory exists. This concerns `main.tex` or `papers/README.md`, not the chapter.
- **No lake or lean run:** the lead's instructions forbid it. I compared each English statement with its Lean statement by reading the source at commit C.
- **Multi-work extraction records:** E-69, E-70, E-84, E-85, E-86, E-87, E-88, E-93, E-94, E-98, E-131 and E-132 each opened several works. For their provenance lines I cited the works that the cited section of the record draws on, following the record's own headings that say which section opened which work. Where a section draws on several works, I cite all of them.

### 4. Terms that the chapter defines because VOCAB lacks them
- **channel:** a structure of the observation layer whose fields state which questions one publication answers, holding no value that the publication reports (경로).
- **witness:** a concrete value that a file defines so that a statement can name a configuration in which a property holds (증거).
- **listed, relieved, relief:** an entity is listed when `listedUnder` is true for it and some ground; a relief is the individual license that releases dealings with a listed entity (허가).
- **cut by its designation:** `Designation.cut` is true, that is, the entity is listed and not relieved.
- **discretionary standing:** a value of `DiscretionaryStanding`, a statutory standing together with the standing that the authority placed, if any (재량 지위).
- **stake network, stake edge:** a value of `StakeNet` and of `StakeEdge`.
- **ownership counting:** a value of `OwnershipCounting` (셈). Its constructors are named as follows.
  - **chain-product counting** (`chainProduct`, 고리의 곱)
  - **pooled-whole counting** (`pooledWhole`, 걸린 자들의 합산)
  - **person-majority counting** (`personMajority`, 한 사람의 과반 지분 사슬)
- **derivation:** a list of pairs of an entity and a list of edges, valid when each entity is supported above the threshold by edges whose holders are listed or appear earlier in the list (도출).
- **certificate:** a triple of a listed person, chains of majority stakes and supporting edges (증서).
- **prohibition reading:** a value of `ProhibitionTiming`, the reading of a sanction text at one time that gives each sanction measure its period and its target set (금지 읽기).
- **target set:** a value of `CutScope` (대상 집합).
- **binding:** whether the prohibition binds a pair (묶음).
- **propagated entity:** an entity caught by ownership, control or agency without being listed (번져 걸린 주체).
- **lower-bound network:** a stake network with the same index, holders and issuers as the true network and smaller or equal shares (아래 경계의 망).
- **sanction measure:** used for the parameter `Measure`, to keep clear of measure in the sense of measurement.
- **Terms without an explicit definition sentence:** the chapter also uses the following terms, each fixed by the Lean definition that it states:
  - axes of a channel (entity, time, deal kind)
  - majority stake
  - joint arrangement
  - grace window
  - sanction period
  - time definiteness
  - messaging link

### 5. Works the chapter needed that have no entry in `papers/references.bib`
- None. Every cited key exists, and biber reports no undefined citation.

### 6. Numbers in the chapter and the commands that give them
All commands are run at the root of the worktree with `C=e5e15d9`.
- **Times 0, 1, 2 and 3 of `TimingWitnessInstant.index`:**
  `git show $C:CrisisFramework/Definition/ProhibitionTiming.lean | sed -n '573,577p'`
- **Onset 1 and terminus 3 of `clauseWitnessTiming`:**
  `git show $C:CrisisFramework/Definition/SanctionCut.lean | sed -n '532,534p'`
- **Theorem `cuts_deal_exempted_by_grace`** (conclusion cutoff 1, performance deadline 3, times 2, 1 and 2, and times 2, 2 and 2):
  `git show $C:CrisisFramework/Definition/SanctionCut.lean | sed -n '798,810p'`
- **Shares from US and UK legal texts and the FAQ examples** ("one half or more", "more than one half", "half of half", "a quarter"):
  `git show $C:docs/extractions/extraction-94-us-uk-ownership-chain-and-aggregation.md | grep -n "절반\|사 분의 일"`
- **"Count zero" below the threshold:**
  `git show $C:docs/extractions/extraction-94-us-uk-ownership-chain-and-aggregation.md | grep -n "영이다"`
- **Presumption at a stake of one half (EM System):**
  `git show $C:docs/extractions/extraction-85-eu-circumvention-and-ownership-interpretation.md | grep -n "지분 절반"`
- **UK register band above one half:**
  `git show $C:docs/extractions/extraction-131-uk-psc-register-schedule-1a-and-api.md | grep -n "절반 초과"`
- **Dates:** the year 2013 (Cyprus) comes from `git show $C:CrisisFramework/Definition/Designation.lean | sed -n '173p'`. "March 2026" is the date of the cited judgment, which I treat as the date of a work.

### 7. Labels of other chapters that the chapter cites with `\cref`
- **Chapters:** `ch:framework`, `ch:nodes`, `ch:claims`, `ch:collateral`, `ch:hierarchy`, `ch:currency`, `ch:holders`, `ch:auxiliary`, `ch:holes`.
- **Declarations:**
  - `decl:CrisisFramework.Definition.MoneyAsset`
  - `decl:CrisisFramework.Definition.ParStrength`
  - `decl:CrisisFramework.Definition.NetworkKind`
  - `decl:CrisisFramework.Definition.NetworkMembership`
  - `decl:CrisisFramework.Observation.bicDirectoryPublication_reads_kind_without_pairs`

For other declarations of other chapters, the chapter writes `\lean{...}` with a `\cref{ch:...}` instead, because I found no contribution theorem in their files whose statement uses them. These are `Ops`, `Constraint`, `ShareSet`, `collateralCapacityAmountOf`, `effectiveFundingLimit`, `ObservedTruth`, `UndeterminedReason`, `CQ.SanctionTextCut`, `DisclosureRecipient`, `MeasurementProvenance`, `sanctionTextCutVia`, `SelfCollateralizationChannel` and `moneyMarketFundHoldingsReport`.

I made every write inside `.worktrees/t16-chapter-sanctions`. The commit messages follow the repository convention, `paper-2:` in Korean, and carry the attribution lines.
````

## Task t09-chapter-nodes

The lead merged the branch agent/t09-chapter-nodes with the merge commit 404d1a006b8a98257c82ade34f7003d1186109f3. The chapter passed review 1 of 1. The merged head of the branch agent/t09-chapter-nodes is 31b0b7f3e8976ca9e16f6e679d1a514130940298.

### Review of the lead

Review 1 found no failing item. The chapter holds 93 LaTeX environments, 57 of the kind `definition` and 36 of the kind `theorem`, and 130 labels of declarations. All 39 contributions of the assigned files stand in a LaTeX environment `theorem`, and the last section names all 8 holes of the assigned files. The lead compared the English statement of each of the 130 labeled declarations with its Lean statement and found no divergence. The build ends with exit status 0, and its log reports no undefined citation, no undefined reference and no label that is defined more than once.

Remarks that are not failing items:

- Several LaTeX environments `definition` state more than one declaration of one file, each with its own label, as in the chapter of task t13-chapter-currency. The teammate offers in its report to split them.
- The entry of the hole CF-4780 leaves out the part of the reason of its retirement CF-4935 that names a project outside this repository, as the teammate reports. Rule 1.6 (6) excludes that name from the paper.
- Ten names of declarations of other chapters stand in one place without a `\cref{ch:<name>}` in the same paragraph, such as `\lean{CrisisFramework.Definition.verdictsDiverge}`.
- The chapter names the witnesses, `CrisisFramework.Definition.NetworkMembership.linkedInBoth`, `CrisisFramework.Definition.EventAggregationFamily` and `CrisisFramework.Definition.TimeVaryingNodeSet.ofAssignment` in prose and does not state them in LaTeX environments.
- The build log reports 265 overfull boxes, which come from long names in `\lean{...}` and from long formulas.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
I've finished chapter 3 and pushed it to `agent/t09-chapter-nodes`, so it is ready for your review. The remote branch is at `31b0b7f`. All the "Done when" checks pass, and I have not run Lean (`lake` and `lean` are forbidden here).

## Files written or changed
- `/root/workspace/crisis_framework/.worktrees/t09-chapter-nodes/papers/chapters/03-nodes.tex`: this is the only tracked file I changed. `git diff --name-only e5e15d9 agent/t09-chapter-nodes` prints only this path.
- I made eight commits, one for each finished section plus a final wording pass, and pushed each one.
- latexmk created `papers/build/` inside my worktree. Git ignores that directory.

## Checks run, with results
- **`python3 scripts/chapters.py`** (worktree root): exit 0. It reports 153 scope items and 153 assignment lines, with 0 misses, 0 ghosts, 0 duplicates and 0 malformed lines. `03-nodes` has 16 assignments.
- **`latexmk -lualatex -outdir=build main.tex`** (in `papers/`): exit 0.
  - The log has no undefined reference, no undefined citation and no label defined twice. The biber log has 0 warnings.
  - The log has 265 overfull-box warnings across the whole paper. Most come from long `\lean{...}` names, which LaTeX cannot break inside the `\lean` macro of `main.tex`. That file is outside my path.
- **Names in `\lean{...}`:** I wrote a script that rebuilds full declaration names (including constructors and fields) from the namespace and declaration lines of the tracked Lean files at commit C.
  - All 189 distinct names in the chapter exist.
  - The chapter has 130 `decl:` labels; none is duplicated and every one names an existing declaration.
  - Every `\cref{decl:...}` points to a label defined in this chapter.
- **Contributions:** the assigned files contain 39 theorems that T-3 classifies as contributions. Each one stands in a `theorem` environment with its `decl:` label.
- **Coverage:** every assigned file is explained in a section, and each has at least 3 of its declarations named with `\lean`.
- **Holes:** I computed them from `deferred.json` and `retirements.json` at commit C under the definition in `papers/README.md`. There are 8, all named in the last section with their retirements. No assigned docstring names a non-`meta` deferred item, so all 8 come in through the `related` field.
- **Wording checks:**
  - There is no em dash and no SPELLING-block word.
  - The only watchlist hit left is "acts as", used literally ("a group … acts as one decision unit"). I removed "serves as", "stands as" and a causal "causes".
  - I removed the reserved words and the non-theorem uses of "show", and qualified every "record" and "environment".
  - The first "hole" in the prose reads "definitional hole", and every rendering of Korean text is marked as our translation.
- **Statements:** I checked each English statement against its Lean statement by reading the source.

## Not done, and choices for you to judge
- **No Lean run.** It is prohibited in a linked worktree.
- **Grouped declarations.** Some `definition` environments group related declarations of one file, with one label each: the channel instances, the four `answers*` judgments and the four `*Observed` values. The README explicitly allows this grouping only for theorems that share hypotheses. If you want one definition per environment, I can split them.
- **Theorems without a T-3 classification are stated too.** These are the main aggregation identity `two_mul_aggregationError_eq_pairwise`, `aggregationError_eq_zero_of_constant_equity`, the four sector-sample theorems and two `DecisionUnitChannel` theorems.
- **Declarations named only in prose.** Witnesses, `NetworkMembership.linkedInBoth`, `EventAggregationFamily` and `TimeVaryingNodeSet.ofAssignment` are mentioned without an environment, so their excluded cases are not given.
- **Cross-chapter references.** Every declaration from another chapter is referenced as `\lean{...}` plus `\cref{ch:...}`, never `\cref{decl:...}`, so nothing waits on another chapter's labels.
- **Part of one retirement reason left out.** The reason of retirement CF-4935 (for hole CF-4780) mentions a parent project. I left that part out, because rule 1.6 (6) bars naming an unpublished project.
- **Extra deferred items mentioned.** CF-4170, CF-3945, K-8 and H-64 are not holes under the definition but concern these files. They appear as context in the last section.
- **Counts avoided.** The prose gives no counts of holes, theorems or constructors.

## Terms that the VOCAB block lacks
- **disclosure channel:** a structure of the observation layer whose fields state which quantities one published source gives (공시 경로). The term comes from the `Channel` suffix of the file names.
- **falsification condition:** the T-2 paragraph of a theorem's docstring that states what would have to be found for the statement to be false.
- **witness:** a definition that exhibits an element of a structure, which rule A-3 requires for each structure.
- **no measurement source:** the reason `UndeterminedReason.noMeasurementSource`, given when no disclosure channel gives a quantity. The chapter also writes "the counterfactual is not evaluated" for `counterfactualUnevaluated` and "the structure lacks the target" for `structureLacksTarget`.
- **link:** the value of `NetworkMembership.linked`, saying whether one node is linked to another in a kind of network.
- **presence:** the value of `TimeVaryingNodeSet.present`.
- **successor list:** the value of `TimeVaryingNodeSet.successors`.
- **fiber:** the set of parties that a map from parties to nodes sends to one node.
- **net-position term / counted net-position term:** the amount that one claim adds to a party's net position in a currency (`claimContribution`), and that amount counted only when a judgment is true (`dueContribution`). I avoided "contribution" because VOCAB reserves it for T-3.
- **fires:** an aggregation fires on a configuration when `EventAggregation.fires` gives `true`.
- **evaluation environment:** the Lean structure `Env`. I qualified "environment" as the rules require.

## Works needed that have no entry in `papers/references.bib`
None. Every work I cited has an entry.

## Numbers in the chapter, with the command that gives each
Each command runs at commit C in the repository root.
- `0` and `t + 1` in `accountingSeparationFamily`: `sed -n 486,494p CrisisFramework/Definition/DecisionUnit.lean`
- `2` and `0` in the aggregation theorems: `sed -n '100,103p;162,164p;253,255p' CrisisFramework/Accounting/Aggregation.lean`
- `0` in `networkVintageWitness`: `sed -n 264,268p CrisisFramework/Definition/NetworkKind.lean`
- `0` in `exists_induce_split_by_constraint`: `sed -n 137,141p CrisisFramework/Definition/InducedTopology.lean`
- `t + 1` in `entered`, `exited` and `absorbedInto`: `sed -n '111,113p;137,139p;191,193p' CrisisFramework/Definition/TimeVaryingNodeSet.lean`
- `0` in `nodeSetWitness` and in the proofs the chapter describes: `sed -n '277,306p;325,327p;346,351p;487,492p' CrisisFramework/Definition/TimeVaryingNodeSet.lean`
- `0` and "greater than zero" in `exists_exposureRaisesAggregate`: `sed -n 181,196p CrisisFramework/Accounting/NodeEvent.lean`
- `0` for the loss that survivor capital bears: `sed -n 63,64p CrisisFramework/Accounting/LossTransmission.lean`
- `0` in `claimContribution` and `dueContribution`: `sed -n '67,73p;170,173p' CrisisFramework/Accounting/NetworkComposition.lean`
- "sum to zero" for net positions: `sed -n 169,174p CrisisFramework/Accounting/NetPosition.lean`
- "variance … goes to zero" in the Morris–Shin excluded case: `sed -n 46p CrisisFramework/Definition/NodeEvent.lean`
- "section 49(1) of the Sale of Goods Act 1979": `sed -n 264p CrisisFramework/Accounting/NetworkComposition.lean`. These are a statute's section number and title.
- The subscripts ($x_0$, $x_1$, $k_1$, $k_2$, $h_n$) and the item references (1) to (3) are notation, not numbers.

## Labels of other chapters cited with `\cref`
`ch:framework`, `ch:claims`, `ch:collateral`, `ch:hierarchy`, `ch:currency`, `ch:holders`, `ch:tradefinance`, `ch:sanctions`, `ch:auxiliary`, `ch:holes` and `ch:intro`. The chapter cites no `decl:` label of another chapter.
````

## Task t10-chapter-claims

The lead merged the branch agent/t10-chapter-claims with the merge commit e75c3a3a439fa258730621f6829a1a459df65103. The chapter passed review 1 of 1. The merged head of the branch agent/t10-chapter-claims is 8fd22f90375b6abe1b39dd26eefe1cfde6e15e41.

### Review of the lead

Review 1 found no failing item. The chapter holds 118 LaTeX environments, 85 of the kind `definition` and 33 of the kind `theorem`, and 118 labels of declarations. All 32 contributions of the assigned files stand in a LaTeX environment `theorem`, and the last section names all 10 holes of the assigned files. The lead compared all 118 English statements with their Lean statements and found no divergence. The build ends with exit status 0, and its log reports no undefined citation, no undefined reference and no label that is defined more than once.

The teammate asked the lead to decide one case. The theorem `CrisisFramework.Definition.exists_equityClaimAmount_differs` has no T-3 paragraph, and the chapter states it in a LaTeX environment `theorem` and says that it carries no classification. The lead accepted it, because the conventions of papers/README.md exclude from a LaTeX environment only the theorems that the T-3 classification calls auxiliary lemmas.

Remarks that are not failing items:

- The chapter defines the term "disclosure channel" with the wording of the chapter of task t11-chapter-collateral. The lead keeps one definition in the step "Harmonizing".
- The chapter states four excluded cases for which the docstring cites no extraction record, and one case whose work has no entry in papers/references.bib, and it says so in each place.
- The entry of one hole writes "the author" for the author of a cited work.
- The build log reports 57 overfull boxes. The chapter sets `\sloppy` after its head and `\fussy` at its end.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
The chapter is written and pushed: papers/chapters/04-claims.tex on branch `agent/t10-chapter-claims`, head `8fd22f90375b6abe1b39dd26eefe1cfde6e15e41`. Every check in "Done when" passed.

The worktree is /root/workspace/crisis_framework/.worktrees/t10-chapter-claims, created from C = e5e15d95385dd448d27ba044031a7d42f39a4c83. The chapter has 118 LaTeX environments, 33 `theorem` and 85 `definition`, and 8 sections:
1. Trigger conditions (`sec:claims:trigger`)
2. Claims, claim sets and the gross total (`sec:claims:claim`)
3. Net positions (`sec:claims:net`)
4. Signal origin (`sec:claims:origin`)
5. Cross default (`sec:claims:crossdefault`)
6. Loss bearers and the chain of a repayment failure (`sec:claims:loss`)
7. Basket obligations (`sec:claims:basket`)
8. Definitional holes (`sec:claims:holes`)

I committed and pushed after each section.

## 1. Files written or changed
- /root/workspace/crisis_framework/.worktrees/t10-chapter-claims/papers/chapters/04-claims.tex, the only path changed. `git diff --name-only C origin/agent/t10-chapter-claims` prints only this path. The comment lines, assignment lines, `\chapter` title and label at the head are unchanged from the skeleton.

## 2. Checks run, with results
- `python3 scripts/chapters.py` at the worktree root: exit 0, no miss, ghost, duplicate or malformed line.
- latexmk is installed. `latexmk -lualatex -outdir=build main.tex` in papers/, after removing build/: exit 0. The log reports no undefined citation, no undefined reference and no label defined twice. It does report 55 overfull boxes inside this chapter, mostly from long `\lean{}` names and inline formulas; the chapter uses `\sloppy` and `\fussy` as chapter 5 does.
- Names: a script read the namespace and declaration lines of every Lean file at C. All 161 names in `\lean{...}` exist. Each of the 14 assigned files has at least one `\lean`.
- Labels: all 118 `decl:` labels belong to declarations of assigned files, and none is duplicated.
- Contributions, using your rule from REPORT.md (the first T-3 sentence contains 기여다, 보조 보정이 아니다, 기여로 센다 or 기여 목록에 든다): every contribution of the assigned files stands in a `theorem` environment. Auxiliary lemmas appear only by name.
  - Decision for you: `CrisisFramework.Definition.exists_equityClaimAmount_differs` has no T-3 paragraph. I stated it in a `theorem` environment anyway, and the text says it has no classification.
- Holes: a script computed them from deferred.json at C as papers/README.md defines them. The result is CF-579, CF-632, CF-633, CF-635, CF-3899, CF-3944, CF-3945, CF-4064, CF-5103 and CF-5180. All 10 enter through `related`, and all are named in the last section with their retirements, following each replacement chain to its end.
  - The last section also mentions, as not counted under the README definition, the items whose retirements the docstrings cite: CF-213, CF-166 and CF-169 (layer `meta`) and CF-636 and CF-2934. It refers to `\cref{ch:holes}` for them.
- Wording, by script: no em dash (`—` or `---`), no word of the SPELLING block. I reread each WATCHLIST hit and fixed most:
  - "observation" outside "observation layer" was rephrased.
  - "environment" is always "evaluation environment".
  - "origin" is always "signal origin" or "origin of signals".
  - Bare "record" is always qualified.
  - "interplay", "lead to", "significant" and "stands as" were removed.
  - Theorems take "states" or "proves".
  - Two hits remain: "leverage", in its finance sense, and "acts as one decision unit", in its literal sense.
- The first use of "hole" reads "definitional hole". One statement at the chapter head covers every English rendering of a docstring or ledger entry as our translation.
- Every `\lean{}` of a declaration in another chapter has a `\cref{ch:<name>}` in the same paragraph.
- I compared every LaTeX environment with its Lean statement at C by reading. I did not run Lean, as you instructed.

## 3. Not done, with reason
- I did not run lake or lean, because your instructions forbid it in a linked worktree. Names were checked from the source text instead.
- The 55 overfull boxes are not fixed. They come from unbreakable `\texttt{\detokenize{}}` names, and changing `\lean` in main.tex is outside the paths I may change.
- The non-performance of implicit liquidity puts in 2007–08 (Trigger.lean, after E-06 §10) is stated without a citation, because the work it comes from has no entry in the bibliography. The chapter says so.
- The docstrings cite no source for the redenominations in Brazil (1986–1994) and Turkey (2005), the BNP Paribas case of August 2007 and the covenant waivers of 2007–08. The chapter states these as the docstring's cases and says no extraction record is cited.
- External declarations, such as those stated in chapter 5, are referenced with `\lean{}` plus `\cref{ch:}`, not `\cref{decl:}`, because their labels do not exist at C.

## 4. Terms the chapter defines because the VOCAB block lacks them
- **disclosure channel**: a structure of the observation layer that records, field by field, which inputs of a definition a given disclosure regime or published report supplies, without holding any value. The Lean structures of this kind end in `Channel`. This is the same term and definition as merged chapter 5; chapter 4 comes first in the paper.
- **evaluation environment**: the structure `CrisisFramework.Definition.Env`, an interpretation of the number system paired with a reading of signals at one time. It is the qualified form of "environment" that the VOCAB table requires, defined in its `definition` environment.
- Other phrases name Lean declarations and are defined in their environments, if you want rows for them: "exogenous check", "self claim", "gross total", "newly internalized total", "net position", "coupled / self-coupled", "verdict of cross default", "admissible equivalent", and "coverage" (absent / filtered / complete).

## 5. Works the chapter needed that have no entry in papers/references.bib
- Claessens, Pozsar, Ratnovski and Singh (2012), *Shadow Banking: Economics and Policy*, IMF Staff Discussion Note SDN/12/12. Section 10 of E-06 takes from it that banks did not honor implicit liquidity puts in 2007–08, and the record says the work has no extraction record.

## 6. Numbers in the chapter, with the command for each
Under your test, no number in the chapter needs a command.
- Every count names its items one by one in the same passage, for example "three Booleans `readsSurvivorLoss`, …", "four factors", "six coverages: …".
- The years are years of events or editions that cited works or docstrings give.
- The only numerals in Lean statements are the thresholds 1 and 2 in `CrisisFramework.Definition.exists_signalMoves_threshold_splits`. Command: `git show e5e15d9:CrisisFramework/Definition/SignalOrigin.lean | grep -n 'signalMoves fired () [12]'`.
- The zeros in statements ("positive", "is zero") render the literal `0` of the Lean statements.
- I removed one count that a reader could not check, the number of fields of the evaluation environment before its split.

## 7. Labels of other chapters cited with `\cref`
`ch:intro`, `ch:framework`, `ch:nodes`, `ch:collateral`, `ch:hierarchy`, `ch:currency`, `ch:holders`, `ch:tradefinance`, `ch:auxiliary`, `ch:holes`. The chapter cites no `decl:` label of another chapter; its one `\cref{decl:…}` points to its own `crossDefaultEvent_of_either_met`.
````

## Task t12-chapter-hierarchy

The lead merged the branch agent/t12-chapter-hierarchy with the merge commit b2453cecc8a9e21e470ca23ecdb65cb6e46c8959. The chapter passed review 1 of 1. The merged head of the branch agent/t12-chapter-hierarchy is b7fb85e61e95ac2bdc73ca5d51a31e76e9dd988f.

### Review of the lead

Review 1 found no failing item. The chapter holds 85 LaTeX environments, 55 of the kind `definition` and 30 of the kind `theorem`, and 91 labels of declarations. All 17 contributions of the assigned files stand in a LaTeX environment `theorem`, and the last section names all 16 holes of the assigned files. The lead compared all 85 English statements with their Lean statements and found no divergence. The build in the worktree of the teammate ends with exit status 0, and its log reports no undefined citation, no undefined reference and no label that is defined more than once.

Remarks that are not failing items:

- Three LaTeX environments `theorem` state several theorems that share their parameters and differ in their hypotheses: the four theorems on `CrisisFramework.Observation.monetaryHierarchyOrderFrom`, the two theorems whose names end in `_resolves_nothing`, and three theorems on `CrisisFramework.Observation.repaymentAndAdjustmentFrom`. The teammate asked whether the sentence of papers/README.md on theorems that share their hypotheses covers these LaTeX environments. The lead accepted them, because each numbered part states the hypotheses, the quantifiers and the conclusion of its own Lean statement and each declaration carries its own label.
- Theorems without a T-3 paragraph stand in LaTeX environments `theorem`, and the report of the teammate lists them. The docstring of `CrisisFramework.Accounting.liabilityTotalNotBelowOf_lt_of_liabilityCap_lt` has no T-3 paragraph, and the teammate reports that the ledger entry CF-1887 counts that theorem as a contribution.
- The chapter writes "lies outside this formalization" where a judgment paragraph names a parent project, because rule 1.6 (6) forbids the name of an unpublished project.
- The chapter states the theorems of chapter 5 that carry the ledger marker of CF-1997 with `\lean` and `\cref{ch:collateral}`, so the chapter holds no reference to a label `decl:<full name>` of another chapter.
- The last section names three deferred items that are not holes of the assigned files under the rule of papers/README.md: CF-1296, CF-1297 and CF-1594. The chapter names each of them in the account of a hole of the assigned files.
- The chapter defines the terms "disclosure channel", "answer assembly" and "dynamics layer", which chapter 2 also defines, and it defines the new terms "holding order", "money matrix", "creditor ultimacy" and "data gap". The lead keeps one definition of each shared term in the step "Harmonizing".
- The teammate reports three works that the chapter needs and papers/references.bib lacks: McCulley and Pozsar (2012), Claessens, Pozsar, Ratnovski and Singh (2012), and Greenlaw, Hatzius, Kashyap and Shin (2008).
- The build log reports 72 overfull boxes.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
I've finished chapter 6 and every check in "Done when" passes. The branch `agent/t12-chapter-hierarchy` on origin is at `b7fb85e`, the same commit as the local head. This is my report, and I'm waiting for your answer.

The chapter opens with the question, CQ-fin-8 and CQ-fin-9, the two observation-layer terms it uses, and a statement that every rendering of Korean text is our translation. Eight sections follow:
1. The monetary hierarchy.
2. The tiers of access to emergency funding.
3. Solvency, withdrawal coverage and repayment failure.
4. Creditor ultimacy and liabilities split by position in the hierarchy.
5. Book leverage adjustment and the causes of asset reduction.
6. The repayment channel and the answer to CQ-fin-9.
7. The fourth clause of the thesis, following CF-1316, CF-1414 and CF-1997 in ledger order.
8. The definitional holes.

**1. Files written or changed**
- `/root/workspace/crisis_framework/.worktrees/t12-chapter-hierarchy/papers/chapters/06-hierarchy.tex` is the only file changed.
- There are 11 commits, from `70c84e8` to `b7fb85e`. I pushed after each section and after each revision pass.

**2. Checks run, with results**
- **Path diff:** `git diff --name-only e5e15d9 agent/t12-chapter-hierarchy` prints only the chapter path.
- **`python3 scripts/chapters.py`** at the worktree root exits 0. It reports 범위 153, 배정 줄 153 and 0 for 미포착, 유령, 중복 and 어긋난 줄; 06-hierarchy has 14 assignment lines.
- **Build:** after `latexmk -C`, `latexmk -lualatex -interaction=nonstopmode -outdir=build main.tex` in `papers/` exits 0. Tools were Latexmk 4.88, LuaHBTeX 1.17.0 (TeX Live 2023) and biber 2.20.
  - The log has no TeX error, no undefined citation, no undefined reference and no label defined twice.
  - `main.blg` has no WARN or ERROR.
  - Chapter 6 leaves 71 overfull boxes, all from long names in `\lean`. I set `\sloppy` after the label and `\fussy` at the end.
- **Declaration check:** a script parsed every Lean file at C, tracking namespace and end lines.
  - All 142 distinct `\lean` names exist at C.
  - Every assigned file is named at least once.
  - The 91 `decl:` labels have no duplicates and all belong to assigned files.
  - The 85 environments are 55 `definition` and 30 `theorem`. Each opening `\lean` list matches its labels, and no `definition` environment states more than one declaration.
- **Contributions:** your T-3 rule finds 17 contributions, and all 17 stand in `theorem` environments with their labels.
  - The 5 auxiliary lemmas are named only.
  - A token check confirms that every assigned-file definition used in a stated theorem is itself stated.
- **Holes:** the README definition gives 16 holes, all reached through `related`: CF-1180, 1181, 1183, 1184, 1185, 1186, 1187, 1270, 1271, 1272, 1273, 1275, 1276, 1289, 4898 and 5110.
  - All 16 are retired, so the last section gives each hole's statement, its retirement with that retirement's phase, the `reason` and the `replaced_by`.
  - It also lists the nine assigned files that have no hole.
- **Wording:**
  - No em dash and no SPELLING word appears. `coversBehaviouralMaturityTotal` is an identifier.
  - I reread every watchlist hit and replaced each "stands as" where "is" fits. "leverage" remains only in its finance sense, and "comprehensive" only in "accumulated other comprehensive income".
  - I replaced the metaphor "fold" with literal verbs.
  - Sentences that opened with "It" or "Its" without a nearby referent now name the docstring, the paragraph or the theorem.
  - "prove" is used only for theorems.
  - The first use of "hole" reads "definitional hole".
  - Every docstring or ledger rendering says that it is our translation.
- **`\leancommit`** is not used.

**3. Not done, with reasons**
- I did not run lake or lean, as your message forbids. Declaration names were checked by parsing the source at C.
- **References to chapter 5 declarations:** I name the CF-1997 theorems with `\lean` and `\cref{ch:collateral}`, not `\cref{decl:...}`. Chapter 5 states them on your branch, but in my branch those labels would be undefined references. The same applies to every other chapter.
- **Theorems with no T-3 paragraph:**
  - Stated where the explanation needs them:
    - `aboveOrEqual_not_antisymm` and `tier_separates_aboveOrEqual_tie`
    - the four `monetaryHierarchyOrderFrom_*` theorems
    - `eligibleCollateralDisclosureChannel_resolves_nothing`
    - `shortTermLiabilityOf_le_liabilityTotalOf`
    - `supervisoryMaturityMismatchReportChannel_not_public`
    - `liabilityTotalBelowOf_add_liabilityTotalNotBelowOf`
    - `liabilityTotalNotBelowOf_lt_of_liabilityCap_lt`, which CF-1887 counts as a contribution
    - `publishedAggregateChannel_not_assemblesTotal`
    - `exists_bookCapitalRegime_reverses_leverageDirection`
    - `financialStatementRepaymentChannel_answers_none`
    - the three `repaymentAndAdjustmentFrom_*_undetermined_*` theorems
    - `exists_adjustmentWithoutInsolvency` and `exists_upperAdjustsLowerFails`
  - Named only:
    - the reflexivity, transitivity, totality and antisymmetry theorems of the two orders
    - `reaches_not_injective`, `ultimacy_not_injective` and `exists_undetermined_ultimacy`
- **Grouped theorem environments:** three `theorem` environments state several theorems that share all parameters and differ in hypotheses. They are the four order-assembly theorems, the two `_resolves_nothing` theorems and the three repayment-assembly fold theorems. Please judge whether "share their hypotheses" covers them; I can split them.
- Witnesses (`trivial`, `constant`, `noSource`) are named in prose and not stated, because no stated theorem uses them.
- **"Parent project":** the judgment paragraph of `exists_upperAdjustsLowerFails` says the sourcing of data belongs to a parent project. The chapter writes "lies outside this formalization", because rule 1.6 (6) forbids naming an unpublished project.
- For the money-asset withdrawal case in E-49 §2-13 I cite both `boe-2026-level-b` and `boe-2026-haircuts`, because the extraction record does not say which of the two June 2026 documents states the reservation.
- **Shared scratchpad:** teammates use the same scratchpad directory, and my early helper scripts were overwritten by another agent's files with the same names. I moved my scripts to a private subdirectory. I re-ran every check on the committed file: the headings are intact and every label belongs to an assigned file.

**4. Terms the chapter defines because the VOCAB block lacks them**
- **disclosure channel:** a structure of the observation layer whose Boolean fields record what one kind of disclosure gives for a concept, and a value of such a structure.
- **answer assembly:** a declaration of the observation layer that builds a value of a CQ-fin item's structure from a disclosure channel and judgments of the lower layers.
- **holding order:** the order of entities defined by `MoneyAsset.aboveOrEqual` (보유 유도 순서).
- **money matrix:** the table of entities in Pozsar (2014), after `MoneyMatrixEntity`.
- **creditor ultimacy:** the property that `CreditorUltimacy` assigns, after the type name.
- **data gap:** the state in which what must be measured is defined and no disclosure gives it (데이터 공백).
- **dynamics layer:** the layer named by the value `dynamics` of a ledger entry's field `layer`. It would hold the determination of prices and other values and has no file at C.
- I took "observable projection" from chapter 2 and "evaluation environment" from chapter 4.
- These are used as names of Lean declarations without a separate definition: held strength, total below and total not below, short-term total, public backstop, money asset.

**5. Works needed that have no entry in `papers/references.bib`**
- **McCulley and Pozsar (2012):** cited for the wartime currency backstop in the docstring of `moneyMatrixTierAccess`.
- **Claessens, Pozsar, Ratnovski and Singh (2012):** cited for the implicit liquidity put in the docstrings of `liabilityTotalOf` and `RepaymentChannel`.
- **Greenlaw, Hatzius, Kashyap and Shin (2008):** cited for the loss allocation of 2007–08 in the docstring of `RepaymentChannel.answersReduction`.
- The chapter states each of these excluded cases and says that the docstring cites a work with no bibliography entry.

**6. Numbers in the chapter and their commands** (C = e5e15d9, run at the worktree root)

| Number in the chapter | Command |
|---|---|
| 250,000 dollars | `git show C:CrisisFramework/Definition/Hierarchy.lean \| sed -n 32p`; `git show C:CrisisFramework/Observation/MoneyHierarchyChannel.lean \| sed -n 84p` |
| eight cells | `git show C:CrisisFramework/Definition/Hierarchy.lean \| sed -n 38,41p` |
| 30 percent | `git show C:CrisisFramework/Definition/EmergencyFunding.lean \| sed -n 37,38p` |
| thirty days (window of the liquidity coverage ratio) | `git show C:CrisisFramework/Accounting/Repayment.lean \| sed -n '30p;174p;182,184p'` |
| twenty-two and seventy-six buckets | `git show C:CrisisFramework/Accounting/Repayment.lean \| sed -n 185,188p` |
| more than ten buckets; more than five years | `git show C:CrisisFramework/Observation/MaturityMismatchChannel.lean \| sed -n '40,42p;98,100p'` |
| three of the four instruments | `git show C:CrisisFramework/Observation/NoncoreTotalChannel.lean \| sed -n 46,48p` |
| only subordinated debt rises, assets double | `git show C:CrisisFramework/Accounting/LeverageAdjustment.lean \| sed -n 148,151p` |
| four attempts; two negations; due amount one, paid zero; liabilities one | `python3 -c "import json;d={x['id']:x for x in json.load(open('docs/decisions/decisions.json'))['decisions']};print(d['CF-1414']['basis'])"` |
| seven buckets and thirty days (CF-1399); four regimes and four fields (CF-2445); four parts (CF-3134); first two and next two items (CF-1398); four tiers and four theorems (CF-1688) | `python3 -c "import json;r={x['id']:x for x in json.load(open('docs/decisions/retirements.json'))['retirements']};print(r['CF-1399']['reason'])"`, with the ID changed for each |

- Years of events (2013, October 2008, 2023, March 2020, 2007, 2007–08, September 2008, the 1980s) come from the docstrings and the cited works.
- Literals inside stated Lean statements (time index 0, "0 otherwise", "0 ≤", "0 <") and counts of items that the same passage names one by one are not listed.

**7. Labels of other chapters cited with `\cref`**
- `ch:framework`, `ch:nodes`, `ch:claims`, `ch:collateral`, `ch:currency`, `ch:holders` and `ch:auxiliary`.
- The chapter cites no `decl:` label of another chapter. Each `\lean` name of another chapter has a `\cref{ch:...}` in the same paragraph.
````

## Task t14-chapter-holders

The lead merged the branch agent/t14-chapter-holders with the merge commit 5743420b15f074b75569929ba41bc8f94397425e. The chapter passed review 1 of 1. The merged head of the branch agent/t14-chapter-holders is 98f31460b6eee9cd66cac23fc2ae940ce1cedd0c.

### Review of the lead

Review 1 found no failing item. The chapter holds 113 LaTeX environments, 87 of the kind `definition` and 26 of the kind `theorem`, and 113 labels of declarations. All 22 contributions of the assigned files stand in a LaTeX environment `theorem`, and the last section names all 4 holes of the assigned files. The lead compared all 113 English statements with their Lean statements and found no divergence. The build ends with exit status 0, and its log reports no undefined citation, no undefined reference and no label that is defined more than once.

Remarks that are not failing items:

- The teammate reports two divergences in the sources that the chapter does not repair. The provenance line of the excluded case of `CrisisFramework.Accounting.weightedAssetSumOf` points to a passage of the extraction record E-53 on another subject, and the docstring of `CrisisFramework.Observation.holderSplitAnswers_lack_measurement_source` counts five reasons where `CrisisFramework.Observation.UndeterminedReason` has six constructors at commit C.
- Four theorems without a T-3 paragraph stand in a LaTeX environment `theorem`, and the chapter says that they carry no classification.
- The chapter states three questions in prose with a question mark: the question of the arc holder, which the chapter gives as our translation, and the questions of CQ-fin-5 and CQ-fin-7. The lead read them as the questions that the formalization asks and not as rhetorical questions.
- The chapter defines the terms "disclosure channel", "answer assembly", "falsification condition" and "witness", which chapter 2 also defines. The lead keeps one definition in the step "Harmonizing".
- The build log reports 79 overfull boxes. The chapter sets `\sloppy` after its head and `\fussy` at its end.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
# Report on task t14-chapter-holders: chapter 8 is written and pushed

Chapter 8 is written on the branch `agent/t14-chapter-holders`, and every check of "Done when" passes. The last commit is `98f3146`, and the branch on the git remote origin points at the same commit. I wrote the chapter in the worktree `/root/workspace/crisis_framework/.worktrees/t14-chapter-holders`, which I created from commit C (`e5e15d95385dd448d27ba044031a7d42f39a4c83`).

The chapter has seven sections:
- holder mandates and the axes of constraints, with access to market funding;
- capital regulation and the leverage limits of funds;
- the partition regimes of asset composition;
- capital adjustment;
- portfolio limits;
- the two splits of holders and the answers of CQ-fin-5 and CQ-fin-7;
- the definitional holes of the assigned files.

## 1. Files written or changed
- `/root/workspace/crisis_framework/.worktrees/t14-chapter-holders/papers/chapters/08-holders.tex` is the only path that `git diff --name-only C agent/t14-chapter-holders` prints.
- The commits are 809bb13, ac811af, 46c9bd7, 8ad9342, ca00478, a9ee99c and 98f3146. I pushed after each section.

## 2. Checks run, with results
- **`python3 scripts/chapters.py`** at the worktree root exits with 0. It reports 범위 153, 배정 줄 153, 미포착 0, 유령 0, 중복 0 and 어긋난 줄 0.
- **Build:** I deleted `build/` and ran `latexmk -lualatex -interaction=nonstopmode -outdir=build main.tex` in `papers/`. It exits with 0. The log has no TeX error, no undefined citation, no undefined reference, no label defined twice and no missing character, and `main.blg` has no WARN or ERROR. The tools were Latexmk 4.88, LuaHBTeX 1.17.0 (TeX Live 2023) and biber 2.20.
- **Skeleton head:** lines 1 to 27 are identical to the skeleton at C.
- **`\lean` names:** a script read every `.lean` file at C with `git show`, tracked the namespaces and collected the declarations and constructors. All 156 distinct names exist.
- **Environments:** the chapter has 113 LaTeX environments, 87 `definition` and 26 `theorem`. Each has one `decl:` label that equals its `\lean` name, and no label is defined twice.
- **Contributions:** applying your T-3 rule to the assigned files gives 22 contributions, and all 22 stand in `theorem` environments. Every declaration of all 15 assigned files is named with `\lean` at least once.
- **Holes:** I applied the definition of `papers/README.md`, reading docstrings `/-- -/` and `related` against the `-- DD:` markers. The holes are CF-2213, CF-2444, CF-2632 and CF-3727, and the last section names all four with the `reason` and `replaced_by` of their retirements (CF-2448, CF-4937, CF-4172 and CF-4128).
- **Wording:**
  - No em dash or en dash appears in prose.
  - No SPELLING word appears outside an identifier.
  - I reread every WATCHLIST hit and rewrote "serves as" and "stands as". "Leverage" stays only in its finance sense, and "rich" and "key" stay in literal senses.
  - "Observation" now appears only in "observation layer" and in identifiers.
  - The first use of "hole" reads "definitional holes".
  - The fourth paragraph states that every rendering of docstrings, module comments, ledger entries and extraction records is our translation.
- **Pronouns:** I replaced the sentences that opened with "It" or "They" without a near referent.
- **Remote:** `git ls-remote` shows that the branch points at 98f3146. One push failed on the first try with "remote rejected (failed)", and the retry succeeded.

## 3. Not done, with reasons
- **No lake or lean:** your message forbids them, so I checked names by parsing the files at C.
- **References to other chapters' declarations:** the chapter names them with `\lean` plus a `\cref{ch:...}` in the same paragraph, and uses no `\cref{decl:...}`. Those labels do not exist at C, and `\cref{decl:...}` would leave undefined references in this build. Chapters 2 and 3 on your branch state several of them: `CQ.ClaimsByHolderConstraintKind`, `CQ.ClaimsByDecisionUnit`, `ObservedTruth`, `UndeterminedReason`, `DecisionUnit`, `DecisionUnitChannel`, `two_mul_aggregationError_eq_pairwise` and `aggregationError_ne_zero_of_pair_differs`. I can convert these after a merge if you want.
- **Witnesses** are named in prose and not stated in environments.
- **Overfull boxes:** the log reports 79. The chapter sets `\sloppy` after its label and `\fussy` at its end.
- **Extra holes in the last section:** a separate subsection also explains CF-2211, CF-2443 and CF-1955. Their retirements (CF-2610, CF-2611 and CF-2524) are named in docstrings, but the items themselves are not, so they are not holes under the README definition, and the chapter says so.
- **Theorems without a T-3 paragraph:** four theorems have none: `exists_mandate_reverses_constraintBinding`, `exists_solvency_liquidity_axes_independent`, `exists_assetTotal_differs_with_weightedSum_equal` and `holderMandateChannels_resolve_nothing`. I stated them in `theorem` environments, and the chapter says that they carry no T-3 classification.
- **Two divergences in the sources, reported and not fixed:**
  - The provenance line of the excluded case of `weightedAssetSumOf` points to E-53 §2-4, the passage on the holder table, while the case itself is about class averages in the disclosure templates. The chapter reports the pointer as it stands.
  - The docstring of `holderSplitAnswers_lack_measurement_source` counts five reasons, but `UndeterminedReason` has six constructors at C. The chapter writes "includes" and does not repeat the count.
- **Bank of England attribution:** E-49 §2-13 does not say which of the three Bank of England texts holds the reservation of additional haircuts. I cited `boe-2026-haircuts` for it, `boe-2026-level-b` for the Level B and Level C rule and for "not bound by the published list".

## 4. Terms that the chapter defines because the VOCAB block lacks them
- **disclosure channel:** a structure of the observation layer whose fields state what one published source gives for a concept, or a value of such a structure (공시 경로).
- **answer assembly:** a declaration of the observation layer that builds a value of the structure of a CQ-fin item (답 조립).
- **falsification condition:** the paragraph of a theorem's docstring that states what would make the statement false (T-2).
- **witness:** a definition that exhibits an element of a structure (A-3).
- **no measurement source:** the reason `UndeterminedReason.noMeasurementSource`.
- **leveraged buyer:** a constructor of `LeveragedBuyerParty`, a source of leveraged purchases of bonds.
- **composition coordinate:** a value of `AssetCompositionCoordinate` (구성 좌표).
- **limit attachment:** a value of `PortfolioLimitBinding`, the pair of a direction and a target that a limit applies to (걸림). The chapter avoids "binding", because it uses "binds" in its finance sense.

## 5. Works without an entry in `papers/references.bib`
None. The chapter cites 31 keys, and each one has an entry.

## 6. Numbers and the commands that give them
I ran each command at the worktree root at C with GNU grep and sed.
- **30 days** (the grace period after a downgrade, and the window of unwinding): `grep -n '30일' CrisisFramework/Definition/AssetComposition.lean CrisisFramework/Accounting/Rat/AssetComposition.lean`
- **10 and 30 percent, 7.5 and 15 percent (EU), 25 and 50 percent (US):** `grep -n '10% 와 30%' CrisisFramework/Definition/AssetComposition.lean CrisisFramework/Definition/PortfolioLimit.lean`
- **2008:** `grep -n '2008년까지' CrisisFramework/Definition/CapitalRegulation.lean`
- **the 1980s:** `grep -n '1980년대' CrisisFramework/Observation/MarketFundingChannel.lean`
- **hundreds of billions of pounds:** `grep -n '수천억' CrisisFramework/Accounting/HolderMandate.lean docs/extractions/extraction-05-hahm-shin-shin-2012.md`
- **five principles** and **every half year:** `grep -n '원칙 다섯' CrisisFramework/Definition/CapitalAdjustment.lean` and `grep -n '반기마다' CrisisFramework/Accounting/CapitalAdjustment.lean`
- **Literals of proof witnesses** (zero, one, negative equity, the threshold 1/10, total one): `sed -n '242p;273p;301p' CrisisFramework/Accounting/HolderMandate.lean`, `grep -n 'fun _ => 1' CrisisFramework/Accounting/CapitalAdjustment.lean` and `sed -n '189,191p' CrisisFramework/Accounting/PortfolioLimit.lean`
- **2/3, 15/85, 15/60, 17, 3 and 4:** literals of the Lean statements: `sed -n '221,224p;247,250p;301,303p;328,330p' CrisisFramework/Accounting/Rat/AssetComposition.lean`
- **seventeen items of adjustment:**
  - `sed -n '/^inductive CapitalAdjustmentItem/,/deriving/p' CrisisFramework/Definition/CapitalAdjustment.lean | grep -c '^  | '` gives 17.
  - `sed -n '/^def allAdjustmentItems/,/\]/p' CrisisFramework/Accounting/CapitalAdjustment.lean | grep -o '\.[a-zA-Z]*' | wc -l` gives 17.
- **seventeen preceding constructors of `InstrumentClass`:** `sed -n '/^inductive InstrumentClass/,/deriving/p' CrisisFramework/Definition/AssetComposition.lean | grep -c '^  | '` gives 18.
- **six channels:** `sed -n '/^def assetCompositionChannels/,/\]/p' CrisisFramework/Observation/AssetCompositionChannel.lean | grep -c 'Channel$\|Channel \]'` gives 6.
- **four holes and three further items:** the README definition applied to `docs/decisions/deferred.json` and the `-- DD:` markers of the assigned files gives CF-2213, CF-2444, CF-2632 and CF-3727. The retirements CF-2610, CF-2611 and CF-2524, which the docstrings name, target CF-2211, CF-2443 and CF-1955.

## 7. Labels of other chapters cited with `\cref`
- The chapter cites `ch:framework`, `ch:nodes`, `ch:hierarchy`, `ch:auxiliary` and `ch:holes`.
- It cites no `decl:` or `sec:` label of another chapter.

I am waiting for your answer.
````

## Task t15-chapter-tradefinance

The lead merged the branch agent/t15-chapter-tradefinance with the merge commit 937baac030febb68dfa433a8ea00c69078697e12. The chapter passed review 1 of 1. The merged head of the branch agent/t15-chapter-tradefinance is aeb54305f4d21251e9cb4d5925151c309a1c6124.

### Review of the lead

Review 1 found no failing item. The chapter holds 116 LaTeX environments, 84 of the kind `definition` and 32 of the kind `theorem`, and 116 labels of declarations. All 30 contributions of the assigned files stand in a LaTeX environment `theorem`, and the last section names all 14 holes of the assigned files. The lead compared all 116 English statements with their Lean statements and found no divergence. The build in the worktree of the teammate ends with exit status 0, and its log reports no undefined citation and no label that is defined more than once.

Remarks that are not failing items:

- The build log of the worktree reports eight undefined references. Each one is a label `decl:<full name>` that chapter 2, chapter 5 or chapter 7 defines on the branch of the lead: `CrisisFramework.Observation.ObservedTruth`, `CrisisFramework.Observation.ObservedValue`, `CrisisFramework.Observation.CQ.TradeFinanceCurrency`, `CrisisFramework.Observation.CQ.TradePaymentComposition` and `CrisisFramework.Observation.PaymentMethodShareChange` in chapter 2, `CrisisFramework.Definition.OutrightDelivery.takerHolds` and `CrisisFramework.Definition.PledgeSet.rightDefeatedByPath` in chapter 5, and `CrisisFramework.Observation.MeasurementProvenance` in chapter 7. The lead confirmed with grep that each label exists in the merged chapters.
- Two theorems without a T-3 paragraph stand in a LaTeX environment `theorem`: `CrisisFramework.Accounting.exists_shareFell_eq_false` and `CrisisFramework.Definition.lcTradesSharingClaim_sameInvoiceCurrency`. The chapter says that they carry no classification.
- The last section names three deferred items that are not holes of the assigned files under the rule of papers/README.md: CF-4167, CF-4171 and CF-4988. The chapter names each of them in the paragraph of a hole of the assigned files.
- The script of the lead reported `CrisisFramework.Definition.OutrightDelivery` as a name without a reference to chapter 5 nearby. The sentence that names the declaration ends with the reference `\cref{ch:collateral}`, so the lead changed nothing at that place.
- The chapter defines the terms "witness", "disclosure channel", "answer assembly" and "falsification condition", which chapter 2 also defines. The lead keeps one definition in the step "Harmonizing".
- The teammate reports three works that the chapter needs and papers/references.bib lacks: the source of the demand of March 2022 that buyers pay for Russian gas in rubles, the instructions of the form FFIEC 009, and the SWIFT message type MT 400.
- The build log reports 88 overfull boxes.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
Chapter 9 is written and pushed on `agent/t15-chapter-tradefinance`. The local head and the remote head are both `aeb54305f4d21251e9cb4d5925151c309a1c6124`, and every check of "Done when" passes. In my worktree build, 8 cross-chapter `\cref{decl:...}` labels are undefined until merge. This is my report to the lead.

The branch starts from `e5e15d95385dd448d27ba044031a7d42f39a4c83` (commit C) in the worktree `/root/workspace/crisis_framework/.worktrees/t15-chapter-tradefinance`. The chapter has six sections:
- payment methods, their shares and the answer assembly of CQ-fin-1;
- trade finance, the agreement of currencies in the letter of credit cell and the answer assembly of CQ-fin-2;
- adjudicated conditions, which cover presentation and complying presentation, the examining bank and preclusion, the recovery of goods by a buyer, and their disclosure channels;
- governing layers, the verdict that their order gives, the amendment of a credit, and their disclosure channels;
- what counts as a conflict, nondocumentary conditions, the reading of provisions, and the disclosure channels of the texts of credits;
- the definitional holes of the assigned files.

**1. Files written or changed**
- `/root/workspace/crisis_framework/.worktrees/t15-chapter-tradefinance/papers/chapters/09-tradefinance.tex` is the only file I changed.
- The commits are 083cb8b, 627ab15, 745983b, 4e880d6, 85f5a9c, ada3020 and aeb5430. I pushed after each section.

**2. Checks run, with results**
- **`git diff --name-only C agent/t15-chapter-tradefinance`:** it prints only `papers/chapters/09-tradefinance.tex`. The head of the file, up to `\label{ch:tradefinance}`, is unchanged from the skeleton.
- **`python3 scripts/chapters.py`** at the worktree root exits with 0. It reports 153 assignment lines with 0 misses, ghosts and duplicates, and 15 assigned files for 09-tradefinance.
- **`latexmk -lualatex -outdir=build main.tex`** in `papers/`, run after `latexmk -C`, exits with 0.
  - The log has no TeX error, no undefined citation and no label defined twice, and biber reports no warning.
  - The tools were Latexmk 4.88, LuaHBTeX 1.17.0 (TeX Live 2023) and biber 2.20.
- **Undefined references in my worktree build:** there are 8, and all are cross-chapter `\cref{decl:...}` labels. I checked that each one is defined on `agent/t07-paper-team-lead`, so they resolve after the merge:
  - in 02-framework: `CQ.TradePaymentComposition`, `CQ.TradeFinanceCurrency`, `PaymentMethodShareChange`, `ObservedValue` and `ObservedTruth`;
  - in 05-collateral: `OutrightDelivery.takerHolds` and `PledgeSet.rightDefeatedByPath`;
  - in 07-currency: `MeasurementProvenance`.
- **Names:** a script reads every `.lean` file at C with `git show`, tracks the namespace lines and collects the full name of each declaration.
  - All 164 distinct names in `\lean{...}` exist at C.
  - All 116 `decl:` labels exist at C, with no duplicate.
  - Each label equals the `\lean` name in the optional argument of its environment, and the kind of environment matches the kind of declaration.
  - The script found one error, which I fixed. I had placed the amendment theorems under `AmendmentRecord.`, but they are declared at the top of `CrisisFramework.Definition`, for example `CrisisFramework.Definition.accepted_monotone`.
- **Environments:** there are 116, with one declaration each: 84 of the kind `definition` and 32 of the kind `theorem`.
- **Contributions:** I applied your T-3 rule to the 47 theorems of the assigned files.
  - All 30 contributions stand in a `theorem` environment with their label.
  - The 15 auxiliary lemmas appear only by name.
  - Two theorems have no T-3 paragraph: `CrisisFramework.Accounting.exists_shareFell_eq_false` and `CrisisFramework.Definition.lcTradesSharingClaim_sameInvoiceCurrency`. Both stand in `theorem` environments. The second carries a judgment paragraph (CF-5002), which the chapter reports by its factors and grades with `\cref{ch:auxiliary}`.
- **Statements:** I wrote each English statement from the Lean source and compared the hypotheses, quantifiers and conclusions again for the involved ones. Those are `lcCurrencyAgrees`, `ExaminerConduct.precluded`, `AmendmentRecord.accepted`, `PledgeSet.rightDefeatedByQualification`, `Presentation.noConflictNarrowed`, `tradeFinanceAmountFrom`, `paymentMethodShareChangeFrom` and the existence theorems.
- **Holes:** a script applies the definition of `papers/README.md` to `deferred.json` and finds 14 holes, all through the field `related`. They are CF-657, CF-658, CF-697, CF-698, CF-699, CF-3992, CF-3993, CF-4028, CF-4029, CF-4030, CF-4031, CF-4730, CF-5001 and CF-5088.
  - Each one heads a `\paragraph` in the last section.
  - Each one has a retirement, so the section gives its `reason` and its `replaced_by`, and follows the chain where the replacement is itself a hole: CF-3993 to CF-4167 and CF-4722, and CF-4028 to CF-4171 and CF-5274.
  - No hole is open, so no reopen trigger is left to state.
- **Wording:**
  - There is no em dash and no `---`. The only en dash is the year range 2008--09.
  - No word of the SPELLING block appears.
  - I reread each hit of the watchlist and of the reserved words:
    - I rewrote three "stands as" sentences;
    - I qualified every noun "record" (amendment record, court record, dispute ruling record, extraction record);
    - I replaced the noun "observation" outside "observation layer" with "finding";
    - I removed "gap";
    - I used "trigger grammar" and "exogenous signal" (the glossary constructor `exogenousSignal`) throughout;
    - I replaced sentences that opened with "It" with "The docstring", "The item", "The file" or "The module comment".
  - "Resolve" appears only for the end of a hole and as the Lean name `AuthorityVerdict.resolve`, and "scope" appears only in the file name `ConflictScope.lean`.
- **First use of "hole":** it reads "the definitional holes of the assigned files".
- **Translation:** a paragraph at the head of the chapter states that every rendering is our translation, and each rendering also says so where it stands.
- **Remote:** `origin/agent/t15-chapter-tradefinance` points to aeb5430, the same commit as the local head.

**3. Not done, with reasons**
- **Lean:** I did not run lake or lean, because your message forbids it. I checked names by parsing the source at C.
- **Cross-chapter labels:** the 8 references in item 2 are undefined in my worktree build. They resolve after the merge.
- **Overfull boxes:** 85 remain in chapter 9. They come from long names and from formulas in `\mathtt`. I set `\sloppy` after the label and `\fussy` at the end, as other chapters do.
- **Witnesses:** I state them in prose with `\lean`.
  - The exceptions are `PaymentMethodChannel.noSource` and `TradeFinanceChannel.noSource`, which have full D-2 docstrings and stand in `definition` environments. The contribution `tradeFinanceAmountFrom_pins_attribution_branch` uses the second one.
  - The `.constant` functions of the families are also in prose.
- **Cases stated without a citation**, because no bibliography entry exists for them:
  - the March 2022 demand by Russia for payment of gas in rubles, an excluded case of `TradeTerms`;
  - the Colombian credit registry as the excluded case of `TradeFinanceChannel.answers`;
  - the table rows "SWIFT MT700 and MT400" and "U.S. FFIEC 009".

**4. Terms that the chapter defines because the VOCAB block lacks them**
- **Reused from chapter 2, with the same definitions:** witness, disclosure channel, answer assembly, falsification condition and ledger marker. Your harmonizing step can keep the first definition.
- **adjudicated condition** (판정 기관이 내리는 이진 판정; `AdjudicatedCondition`): a truth value on a subject whose criterion lies outside the text of the contract, which an adjudicating body gives.
- **adjudicating body** (판정 기관): the party that gives an adjudicated condition, such as the examining bank or a court.
- **examining bank** (판정자; `ExaminerConduct`): the bank that examines a presentation under a letter of credit and decides whether to refuse it.
- **preclusion** (실권; `ExaminerConduct.precluded`): the state in which the examining bank can no longer claim that a presentation does not comply, because it missed the deadline for notice or did not state all the defects. This matches CLAUDE.md 1.10 (2)(f).
- **governing layer** (준거 층; `CreditAuthority`): one of the three sources on which the examination of documents under a credit rests, namely the credit terms, the incorporated rules and international standard banking practice. The chapter always writes it in full so that it does not collide with the formal layers.
- **amendment record** (조건변경의 기록): a value of `AmendmentRecord`.
- **dispute ruling record** (분쟁의 판정 기록; `arbitralAwardRecord`): the written record of the judgments that a court or an arbitral tribunal gives when a dispute arises.
- **Used without a VOCAB row; the decision session may want rows for them:**
  - trigger grammar (발동조건 문법 and 조항 문법, which chapter 4 explains);
  - granularity of a link (대응의 입도);
  - standing as a requirement and standing as a criterion of conflict (요건의 지위, 저촉 기준의 지위);
  - weakening (무르게 함);
  - the verdict that the order of the governing layers gives (the function `resolve`, written this way so that "resolve" stays reserved for holes);
  - kind of difference that is not a conflict (저촉이 아닌 차이의 갈래).

**5. Works without an entry in `papers/references.bib`**
- The Russian demand of March 2022 for payment of gas in rubles. The docstring of `TradeTerms` names it without an extraction record.
- The U.S. FFIEC 009 report. It is a row of the table in the docstring of `PaymentMethodChannel`, with no source given.
- The SWIFT MT400 collection message. It is in the same table, and `swift-category7` covers only category 7.

**6. Numbers in the chapter, with the command or source that gives each**

I ran each command at the worktree root against C=e5e15d95385dd448d27ba044031a7d42f39a4c83, with GNU sed 4.9, GNU grep 3.11 and git 2.54.0.

- **Counts of items that the same passage names one by one:**
  - 5 cells of `TradePaymentMethod`: `git show C:CrisisFramework/Definition/TradePayment.lean | sed -n '/^inductive TradePaymentMethod where/,/deriving/p' | grep -cE '^\s*\| '`
  - 3 constructors of `FinanceLinkage`, 3 of `CreditAuthority` and 4 of `NonConflictKind`: the same command on `Observation/TradeFinanceChannel.lean`, `Definition/AdjudicationAuthority.lean` and `Definition/ConflictScope.lean`, with the type name changed.
  - 5 Boolean cells of `AdjudicatedConditionChannel`: `git show C:CrisisFramework/Observation/AdjudicatedConditionChannel.lean | sed -n '/^structure AdjudicatedConditionChannel/,/deriving/p' | grep -cE '^\s*reads[A-Za-z]+ : Bool'`
  - 3 Boolean cells of `AdjudicationAuthorityChannel` and 4 of `CreditTextChannel`: `git show C:<file> | sed -n '/^structure <Name>/,/^$/p' | grep -cE '^\s*shows[A-Za-z]+ : Bool'`
  - 5 conjuncts of `TradeFinanceChannel.answers` and 5 of `PledgeSet.rightDefeatedByQualification`: `sed -n '/^def <name>/,/^$/p' | grep -o '&&' | wc -l` gives 4 in each, plus one.
  - 3 factors of the judgment paragraph: `git show C:CrisisFramework/Definition/TradeFinance.lean | grep -c '^- 인자'`
  - 3 conditions of preclusion, 4 equalities of `tradeFinanceAmountFrom_pins_attribution_branch` and 4 terms reused from chapter 2: these are read from the statement or the passage itself.
- **Values that a cited work states:**
  - five banking days (`ucp600`, E-21 §9-2);
  - peaks in 1998 and 2008, and the IMF and BAFT survey of 2009 (`niepmann-schmidt-eisenlohr-2014`);
  - the crisis of 2008--09 (`cgfs-2014`);
  - the fourth quarter of 2008 to the second quarter of 2009 (`antras-foley-2015`);
  - March 2022 (from the docstring).
- **Identifiers, which are not numbers:** box 22, box 28, fields 32B and 45A, MT 700, ISO 4217, code 12, ISBP paragraphs A21 (d), A22, A23, A26, A33 and A34, articles 2 and 18 (a), and the Lean literals 0 and 1.
- **No count of holes, declarations or theorems appears in the chapter.**

**7. Labels of other chapters that the chapter cites with `\cref`**
- **Chapter labels:** ch:framework, ch:claims, ch:collateral, ch:currency, ch:holders, ch:nodes, ch:auxiliary and ch:holes.
- **Declaration labels, all defined on `agent/t07-paper-team-lead`:**
  - in 02-framework: `decl:CrisisFramework.Observation.CQ.TradePaymentComposition`, `decl:CrisisFramework.Observation.CQ.TradeFinanceCurrency`, `decl:CrisisFramework.Observation.PaymentMethodShareChange`, `decl:CrisisFramework.Observation.ObservedValue` and `decl:CrisisFramework.Observation.ObservedTruth`;
  - in 05-collateral: `decl:CrisisFramework.Definition.OutrightDelivery.takerHolds` and `decl:CrisisFramework.Definition.PledgeSet.rightDefeatedByPath`;
  - in 07-currency: `decl:CrisisFramework.Observation.MeasurementProvenance`.
- **Named with `\lean` and a `\cref{ch:...}`, because their chapters are not merged:** `Ops`, `Claim.wellFormed`, `Trigger` and `TriggerFamily` (ch:claims), and `DisclosureRecipient` (ch:holders).

I am waiting for your answer.
````

## Task t17-chapter-auxiliary

The lead merged the branch agent/t17-chapter-auxiliary with the merge commit 60a88cbc3e1009cb6cb4d6c736e2e91221ef85d3. The chapter passed review 1 of 1. The merged head of the branch agent/t17-chapter-auxiliary is 5c9946ce31e024022fce549e436f763a87abde92.

### Review of the lead

Review 1 found no failing item. The chapter holds no LaTeX environment `definition` or `theorem`, as its task requires, and it holds nine tables. The build in the worktree of the teammate ends with exit status 0, and its log reports no undefined citation, no undefined reference and no label that is defined more than once.

The lead ran four comparisons for the conditions of the section "Done when" of the task.

- The lead extracted the 33 judgment paragraphs from the docstrings at commit C and compared each item of the list of the chapter with its paragraph by script: the grade of each factor, the constructor of `CrisisFramework.Observation.UndeterminedReason` of each unmeasurable factor, the combination, the combination after the bypasses and the ledger entry that receives the judgment. The comparison found no divergence in the 33 items. The lead read the claim, the site and the bypasses of each item in the chapter.
- The first Markdown cell of each notebook names the declarations and the entries of the data manifest that the section of the notebook names, and the six cells name 11 declarations that carry a judgment paragraph. The data manifest holds 36 entries, the notebooks read 21 of them and one entry has `redistribution` false, as the chapter states.
- The lead searched each number of the six sections on the notebooks in the outputs of the notebook and in the files that the notebook wrote in its directory, by script, and found each one. The lead then compared the rows of the nine tables with the files `configurations.csv`, `leverage_cycle_summary.csv`, `stress_windows.csv`, `expansion_comparisons.csv`, `category_changes.csv` and `early_withdrawal_bounds.csv` and with the outputs of the code cells that the captions name, and found no divergence. The chapter gives no value of the series of the entry `ecb-euribor-3m-monthly` and no value of the spread that the notebook computes from that series.
- The last section names all 34 factors that the paragraphs grade unmeasurable, in 22 declarations, and all 22 declarations whose claims no notebook tests.

Remarks that are not failing items:

- The teammate reports that the build ends with exit status 12 when papers/build/ is empty, because LuaLaTeX cannot write an auxiliary file in build/chapters/ before that directory exists, and that the build ends with exit status 0 when the directory exists. The review ran the build in the worktree after the build of the teammate, where the directory existed.
- The list of judgment paragraphs gives the reference `\cref{ch:<name>}` once for each group of declarations of one chapter, in the sentence that opens the group, and not in each item. The sections on the notebooks name some declarations again without the reference.
- The chapter writes "the author" twice where it renders the ledger entry CF-5401 on the data that the author collected.
- The chapter defines new terms that the VOCAB block lacks, among them "site", "link", "extension", "justification", "behavioral premise", "factor", "combination", "bypass" and the six forms of a bypass. Chapter 6 defines "data gap", which this chapter uses in the same sense.
- The build log reports 33 overfull boxes.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
Chapter 11 is written and pushed: the branch `agent/t17-chapter-auxiliary` on origin is at `5c9946c`. Every check in "Done when" passes in my worktree. One build caveat: starting from an empty `papers/build/`, latexmk exits 12; it exits 0 when `build/chapters/` already exists (details under checks).

The chapter covers what "Done when" asks for. It lists all 33 judgment paragraphs, grouped by assigned chapter. Each item gives the claim in our translation, its site, the grade of each factor, the combination, any bypasses with the combination after them, the receiving ledger entry, and the notebook that tests it. Of the 33, 11 are tested by a notebook. The chapter also has a section on the data manifest and `load`, one section per notebook, and a last section that names each unmeasurable factor and each untested claim and states that the assigned files have no definitional holes.

Following `docs/phases/paper-1-closure.md`, the chapter reports notebook outputs at the granularity the notebook measured and leaves every grade unchanged. The judgment paragraphs are long, so some catalog items run long as well.

**1. Files written or changed**
- `/root/workspace/crisis_framework/.worktrees/t17-chapter-auxiliary/papers/chapters/11-auxiliary.tex` (589 lines, 9 tables). This is the only path changed relative to commit C.

**2. Checks run and results**
- `git diff --name-only e5e15d9 HEAD` prints only the chapter path.
- `python3 scripts/chapters.py` exits 0 (153 in scope, 153 assignment lines, 0 misses, 0 ghosts, 0 duplicates).
- `latexmk -lualatex -outdir=build main.tex` in `papers/` exits 0. The log has no undefined reference or citation and no multiply defined label.
  - The caveat: from an empty `build/`, the first lualatex pass fails because `build/chapters/` does not exist yet, and latexmk then runs out of passes (exit 12, "lualatex needed too many passes").
  - A clean build with `build/chapters/` created first exits 0 (tested in a scratch copy). The same clean build at C exits 0, because C needs one pass fewer.
  - The paper-level cause is the missing subdirectory on the first pass. The extra pass comes from one citation that moves a page once the cross-references resolve.
- Each `\lean{...}` name: a script matched all 38 distinct names to declarations or constructors in `CrisisFramework/` at C. None is missing.
- Lint: no em dash in the chapter and no word from the SPELLING block. I reread every watchlist hit: "key" appears as a bibliography key and "leverage" in its finance sense.
- Reserved words: "mismatch" appears only for currency and maturity mismatch, and "record" only qualified.
- Reported, not fixed: 25 overfull-hbox warnings in chapter 11, almost all from `\lean` names longer than the text width.
- The first prose use of "hole" reads "definitional holes". Every rendering of Korean text is marked as our translation.

**3. Not done, with reason**
- No notebook figures are included: the images are embedded in the notebooks, and I may change only the chapter file.
- No value of the Euribor series or of the euro spread is given, because `ecb-euribor-3m-monthly` has `redistribution` false. The chapter uses only counts derived from that series.
- I did not run a notebook, open `data/raw/`, or run lake or lean, per the constraints.
- The catalog cites a work only where the claim names it, and leaves the citations for each factor to the assigned chapters.

**4. Terms defined because the VOCAB block lacks them**
- **site**: the place where an auxiliary claim stands (자리). It is one of the four below.
- **link**: joins the structures of different works into one chain (이음).
- **extension**: carries one work's structure to entities, markets or periods that the work does not treat (넓힘).
- **justification**: supports the form of a definition by an actual practice (정당화).
- **behavioral premise**: an assumption of a theorem, or a propositional field of a structure, that presupposes actual behavior or market outcomes (행태 전제).
- **factor**: one of the parts on which the truth of an auxiliary claim rests (인자).
- **combination**: the lowest grade among the factors (결합).
- **bypass**: an argument in one of the CF-4873 forms that removes an unmeasurable factor (우회). **combination after the bypass**: the lowest grade among the remaining factors (우회 뒤의 결합).
- The six bypass forms:
  - **characterization** (특징짓기)
  - **outside the question** (물음 밖)
  - **exogenous input** (외생 입력)
  - **absorption by an existing rule** (기존 규율의 흡수)
  - **out of scope** (범위 밖)
  - **assertion at the place of use** (쓰는 자리의 단언)
  
  Each is defined as in CF-4873.
- **tests**: a notebook tests an auxiliary claim when its first Markdown cell names the declaration whose judgment paragraph states the claim.
- **dollar liabilities of banks outside the United States** and **euro liabilities of banks in the euro area**: the two BIS amounts that the t03 notebook defines.

**5. Works needed that have no entry in papers/references.bib**
- None.

**6. Each number in the chapter and its source**

Exec numbers below are the execution counts of the notebook's code cells.

- **Chapter-level counts (commands run at C)**
  - 33 paragraphs: `grep -rn "보조 논증 판정:" CrisisFramework --include=*.lean | wc -l`
  - 24 files: `grep -rln "보조 논증 판정:" CrisisFramework --include=*.lean | wc -l`
  - 6 notebook directories: `ls -d notebooks/t*/ | wc -l`
  - 11 tested paragraphs: a Python one-liner over the first Markdown cells finds 12 `CrisisFramework.*` names. One of them, `moneyMatrixAssetFamily`, has no judgment paragraph (`grep -c "보조 논증 판정:" CrisisFramework/Definition/Hierarchy.lean` gives 0).
  - 36 manifest entries and 1 with `redistribution` false: Python over `data/manifest.json`.
  - 21 entries read by the notebooks: Python over the "Entries of the data manifest" line of each first cell.
- **Versions**: Python 3.13.18, pandas 3.1.2, NumPy 2.5.5 and Matplotlib 3.11.2 come from exec 1 of each notebook.
- **t01 (`money_hierarchy.ipynb`)**
  - First quarter with both fund series positive, 2010:Q4: exec 2.
  - 10 log-point threshold; counts 103/69/19, 103/11/5, 103/11/3, 62/7/1; period 2000:Q4–2026:Q2; configuration quarters 2009:Q2, 2010:Q2, 2024:Q2 and 2020:Q3: exec 4 (`configurations.csv`).
  - Open market paper 688.4 and 506.0, Treasury securities 181.8 and 470.4: exec 6.
  - March 2020 changes of −12.0 and 27.0: exec 7.
  - The whole deposit-share table, the "other four rows" and the largest difference of 0: exec 8.
  - 87.0 percent: exec 9.
- **t02 (`leverage_cycle.ipynb`)**
  - Start quarter 1951:Q4: exec 2.
  - 220, 78 and 298 quarters; four HAC lags; the 95 percent interval: exec 4 (`leverage_cycle_summary.csv`).
  - The factor 100 in log points: the code of exec 3.
  - Threshold 0.2 and the agreement classes: exec 6.
  - All rounded ρ, slopes and standard errors: exec 7.
- **t03 (`currency_funding.ipynb`)**
  - Quantile 0.9; dollar threshold 0.43; 266 months (2004-09 to 2026-11); 15/12/12 months; the stress-window table: exec 3 (`stress_windows.csv`).
  - 863 of 863 Wednesdays, 2010-05-26 to 2026-12-02, and the stress-quarter table: exec 6 (`quarterly_panel.csv`).
  - 14/6/3; 12/4/0; 5 of 19; 8 of 14; 58.3; 9 quarters and 4 quarters, with the quarters each count lists: exec 8.
  - 110 quarters (1999:Q1–2026:Q2); shares 33.5, 44.0, 35.1, 7.0, 12.1 and 7.4 with their quarters: exec 9.
  - 114 periods (1995–2026:Q2); 50 percent; 56.52 in 2025:Q4; 36.1 in 2026:Q2; 4 periods with an imputed share and 4 that pass the test: exec 10 (`reserve_shares.csv`).
- **t04 (`swap_onlending.ipynb`)**
  - 569, 1578, 5 and 2142 swaps, 2007-12-20 to 2026-12-10; 989 of 989 Wednesdays, 2007-12-26 to 2026-12-02: exec 2.
  - The drawings table, the 12 central banks (its rows) and 313.8 on 2008-12-10: exec 3.
  - 1186 operations (2007-12-20 to 2026-12-03); 207 with neither allotment nor bidders; largest difference 0.5; the class table with 94.0: exec 4.
  - The 12 unequal pairs (2008-09-30 to 2008-10-15, except one on 2008-12-23); 118 pairs (2008-10-16 to 2026-05-20, terms 1–6 days; 48 in 2008, 57 in 2009; 13 small-value): exec 5.
  - 266 months, 27 and 27 stress months, 181,584, and the shares 10.2/42.8, 10.2/57.9 and 39 months 14.7/60.3: exec 7.
  - 979 of 1186 operations with an allotment; bidders 1–91 with median 3: exec 9.
- **t05 (`collateral_eligibility.ipynb`)**
  - Annual 2004–2011 and quarterly 2012 Q1–2026 Q3; 0.716; seven marketable categories; the split from 2013 Q1: exec 2.
  - Decision dates, compared periods and A- to BBB-: exec 3.
  - The table values: exec 4 (`expansion_comparisons.csv`).
  - 7 categories with higher use, 5 with a higher share; totals +77.3, +34.7, +61.3; credit +72.6, +110.3, +130.6: exec 6.
- **t06 (`deposit_withdrawal.ipynb`)**
  - 4796, 4756, 4724 and 4697 banks; the 3 thousand-dollar check; six categories: exec 2.
  - 4753, 4721 and 4695 banks at both ends; closing dates and last reports; 161.5/93.9, 88.6/89.7 and 104.5/48.7: exec 3.
  - The $250,000 size class (in the category labels), the change table, and 897 / −72.9 / −344.0: exec 4 (`category_changes.csv`).
  - 10 percent threshold; 121 banks; 165.6, −216.6, +39.7 and +11.3; 26 banks; 162.5 and 139.8: exec 5.
  - Lower bounds: 6 of 4610 banks with 34,315 (30,770 at banks that lost at least 90 percent); 6 of 4573 with 5,554; 7 of 4553 with 18,381: exec 8.

**7. Labels of other chapters cited with `\cref`**
- `ch:framework`, `ch:nodes`, `ch:claims`, `ch:collateral`, `ch:hierarchy`, `ch:currency`, `ch:holders`, `ch:tradefinance`, `ch:sanctions` and `ch:holes`.
- The chapter cites no `decl:` label. It names each declaration with `\lean` and points to its chapter, so it adds no unresolved label.
````

## Task t18-chapter-holes

The lead merged the branch agent/t18-chapter-holes with the merge commit ff7f4a49ea0f3aa10d1cc94dfe59d61c0d2dcbab. The chapter passed review 1 of 1. The merged head of the branch agent/t18-chapter-holes is 00db21c108cbd317f7aa9ff9130a3430d898edf0.

### Review of the lead

Review 1 found no failing item. The chapter holds no LaTeX environment `definition` or `theorem`, as its task requires, and it holds seven tables. The build in the worktree of the teammate ends with exit status 0, and its log reports no undefined citation and no label that is defined more than once.

The lead ran three comparisons for the conditions of the section "Done when" of the task.

- The lead computed the counts of the chapter again from docs/decisions/ and docs/arcs.json at commit C with its own script: the entries of each register, the deferred items by layer and by kind of reopen trigger, the three columns of the table of arcs, the deferred items that no arc attaches, the endings by the register of the entry that `replaced_by` names, the ends of the replacement chains, the holes that the assigned files of each chapter reach and the holes that no assigned file reaches. Each count of the chapter equals the count of the lead.
- The section on the holes that no assigned file reaches holds one item for each of the 102 holes and no other item. The lead compared by script the layer, the phase, the retirement, the phase of the retirement and the entry that `replaced_by` names in each item with the ledger and found no divergence. The lead read seven items next to the Korean fields `statement` and `reason` of their entries and found that each English account renders them.
- The table of the dispositions of CQ-fin equals the field `cq_disposition` of the 21 decisions that carry it, with the phase of each and the mark of each retired decision.

The lead decided one open case. The section "Done when" asks for the number of deferred items by the way in which their retirements ended them, as the fields `replaced_by` and `reason` give it. The chapter counts the endings by the field `replaced_by` and by the end of each replacement chain, and it renders the field `reason` with one example of each kind and with the grounds of each of the 102 holes, but it gives no count by `reason`. The lead accepted the chapter, because the field `reason` is prose without a category, so a count by `reason` would rest on a reading and not on a command, and the task requires that a command compute each count of the chapter.

Remarks that are not failing items:

- The mechanical check of the first use of "hole" reported the title of the chapter, "Definitional holes", which the skeleton fixes. The first sentence of the prose reads "definitional holes".
- The build log of the worktree reports undefined references to the labels `decl:CrisisFramework.Observation.CQ.<Name>` of the 13 items of CQ-fin. Chapter 2 defines these labels on the branch of the lead.
- The chapter states that the appendix with the label `ch:repro` lists the commands that give its counts. No task of this team writes that appendix, and the report of the teammate holds the commands.
- The chapter writes the commit as e5e15d9 in its text and in the captions of its tables.
- The chapter marks each term that it defines with bold type, where the other chapters use emphasis.
- The chapter defines "dynamics layer", which chapter 2 also defines, and "data gap", which chapter 6 also defines. The lead keeps one definition of each term in the step "Harmonizing".
- The teammate reports a divergence of the ledger that the chapter leaves out: the retirement CF-2695 calls the reopen trigger of CF-734 a blocking trigger, and the field `reopen_when` of CF-734 holds `null`.
- The teammate reports one work that the chapter needs and papers/references.bib lacks: the bill of the legislature of South Carolina that carries the official comments to sections 9-315 and 9-320 of the Uniform Commercial Code, which the extraction record E-66 records.

### Last report of the teammate

The block below quotes the last report of the teammate in full.

````text
Chapter 12 is finished on branch agent/t18-chapter-holes, and the last commit (00db21c) is pushed to origin. Every check under "Done when" passes. One item is covered only partly: the chapter counts how the retirements ended the deferred items by the field `replaced_by`, not by the field `reason` (the third item of the last list explains why).

**Files written or changed**
- /root/workspace/crisis_framework/.worktrees/t18-chapter-holes/papers/chapters/12-holes.tex is the only file. The skeleton's comment lines, `\chapter` title and `\label{ch:holes}` are unchanged. The chapter has the opening paragraphs and six sections:
  - `sec:holes:method`: the method, the four registers and the fields of a deferred item, a retirement and an arc.
  - `sec:holes:counts`: the counts.
  - `sec:holes:reached`: the holes that the assigned files reach.
  - `sec:holes:unreached`: one item for each of the 102 holes that no assigned file reaches.
  - `sec:holes:meta`: the deferred items of the layer `meta`.
  - `sec:holes:cqfin`: the disposition of each item of CQ-fin.
- It also has seven tables, labeled `tab:holes:layers`, `triggers`, `arcs`, `endings`, `reached`, `meta` and `cqfin`.
- Commits: 274ab56, 4a0d4f9, dd5988d, c7ea2cb, 1888155, 00db21c.

**Checks run and results**
- `git diff --name-only e5e15d9 origin/agent/t18-chapter-holes` prints only papers/chapters/12-holes.tex. Local HEAD and the remote branch both point to 00db21c.
- `python3 scripts/chapters.py` at the worktree root exits with 0. It reports scope 153, 0 misses, 0 ghosts, 0 duplicates and 15 includes.
- latexmk 4.88 is installed. `latexmk -lualatex -outdir=build main.tex` in papers/ exits with 0, and the log has no undefined citation and no error. All 39 citation keys have entries in references.bib.
  - Only the 13 references `decl:CrisisFramework.Observation.CQ.<Name>` are undefined. Chapter 2 defines those labels, and it is a skeleton at commit C.
  - The two overfull boxes come from the bibliography, not from this chapter.
- `\lean{...}` appears once, as `\lean{CrisisFramework.Definition.Claim}`. That structure is in CrisisFramework/Definition/Claim.lean (line 65), inside the namespace `CrisisFramework.Definition`.
- No `definition` or `theorem` environment is used.
- Style checks:
  - The chapter has no em dash and no en dash.
  - No word of the SPELLING block appears.
  - The WATCHLIST hits are "leverage", used in its finance sense, and "harness", the name of an arc. Every "only" restricts a statement and does not belittle a task.
- Verbs and translations:
  - "Prove" is used only for "a statement that cannot be proved". Other theorem-related verbs were changed to "states" or "built".
  - "Hole" first appears as "definitional hole".
  - Each rendering of the ledger or of docs/decisions/SPEC.md says it is our translation.
- The 13 `\cref{decl:…}` names match the 13 names in the CQFIN block.
- A script confirmed that `sec:holes:unreached` has exactly one item for each of the 102 holes.

**What was not done, and why**
- The South Carolina bill is not cited. Retirement CF-4760 says the official comments to UCC sections 9-315 and 9-320 came from a bill of the South Carolina legislature, which E-66 records. The bill has no entry in papers/references.bib, so the chapter cites `ali-ulc-ucc` and calls it "a bill of a state legislature".
- The 13 `decl:` references stay undefined until chapter 2 is merged.
- I did not count the deferred items by the content of the field `reason`.
  - That field is free Korean prose with no category field.
  - Keyword counts did not separate the groups reliably when I compared them with my reading. For example, the pattern for "the trigger names the closing arc" matched only 8 of the 90 relevant reasons.
  - The chapter therefore counts endings by the register that `replaced_by` names, and by where each replacement chain ends. It describes the kinds of reason with one rendered example each, and states the reason for every hole in `sec:holes:unreached`.
- The chapter leaves out a ledger divergence, because ruling on it belongs to the decision session. Retirement CF-2695 says the trigger of CF-734 is a blocking trigger that names the closing arc, but CF-734 has `reopen_when: null`.

**Terms that the VOCAB block lacks, defined in the chapter**
- **deferred item**: an entry of the register deferred.json.
- **live**: describes an entry that no retirement names as its target.
- **fires**: said of a reopen trigger when its condition holds (Korean 발화).
- **carries over**: a hole carries over when its reopen trigger is of the kind `arc_phase` or `blocking` and names an arc other than the one that is closing (Korean 이월 or 이관).
- **replacement chain**: a sequence of deferred items in which each item's retirement names the next item as its replacement.
- **dynamics layer**: the layer that the value `dynamics` of the field `layer` names. It would hold the determination of prices and other values, and CrisisFramework/ has no directory for it.
- **data gap**: the state in which a quantity is defined but no available publication supplies it (Korean 데이터 공백).
- The chapter also uses three terms that other chapters define, and refers to those chapters instead of defining them again: "disclosure channel" (`\cref{ch:claims}`), "preclusion" (`\cref{ch:tradefinance}`) and "ultimacy of the creditor" (`\cref{ch:hierarchy}`).

**Works needed that have no entry in papers/references.bib**
- The South Carolina legislative bill that carries the official comments to UCC sections 9-315 and 9-320, as recorded in E-66 and named by retirement CF-4760.

**Numbers and the commands that give them** (all run at the root of the worktree at commit e5e15d9)

Command A is `ls docs/decisions/*.json | wc -l`, and its output is 4 (the four registers).

Command B is `python3 counts.py`, with this program:
```python
# Counts of the ledger for chapter 12. Run at the root of the worktree at commit C:
#   python3 counts.py
import json, collections
L = lambda f: json.load(open(f'docs/decisions/{f}.json'))[f]
regs = {n: L(n) for n in ['decisions', 'deferred', 'rejected', 'retirements']}
reg = {e['id']: n for n, xs in regs.items() for e in xs}
D, R = regs['deferred'], regs['retirements']
ids = {e['id'] for e in D}
layer = {e['id']: e['layer'] for e in D}
kind = lambda e: (e['reopen_when'] or {}).get('kind') or 'null'
C = collections.Counter
print('1 entries per register:', {n: len(xs) for n, xs in regs.items()})
print('2 retirements by register of target:', C(reg.get(r['target']) for r in R))
ret = {r['target']: r for r in R}
print('3 deferred items with a retirement:', sum(i in ret for i in ids), 'without:', sum(i not in ret for i in ids))
print('4 deferred by layer:', C(layer.values()))
print('5 deferred by trigger kind:', C(kind(e) for e in D))
print('6 trigger kind, meta:', C(kind(e) for e in D if e['layer'] == 'meta'))
print('7 trigger kind, not meta:', C(kind(e) for e in D if e['layer'] != 'meta'))
arcs = json.load(open('docs/arcs.json'))['arcs']
att = {}
for a in arcs:
    for h in a['holes']:
        att.setdefault(h, []).append(a['name'])
issued = C(e['origin']['arc'] for e in D)
issued_meta = C(e['origin']['arc'] for e in D if e['layer'] == 'meta')
print('8 per arc: name status | issued (meta) | attached (meta) | phases')
for a in arcs:
    n = a['name']
    print('  ', n, a['status'], '|', issued[n], issued_meta[n], '|', len(a['holes']),
          sum(layer.get(h) == 'meta' for h in a['holes']), '|', len(a['phases']))
print('9 attached ids', sum(len(a['holes']) for a in arcs), 'distinct', len(att),
      'by more than one arc', sum(len(v) > 1 for v in att.values()),
      'not in deferred', sum(h not in ids for h in att))
na = [i for i in ids if i not in att]
print('10 deferred attached by no arc:', len(na), 'by layer', C(layer[i] for i in na),
      'by origin arc', C(next(e for e in D if e['id'] == i)['origin']['arc'] for i in na))
def cls(i):
    rb = ret[i].get('replaced_by')
    return reg.get(rb, 'none') if rb else 'none'
print('11 ending by register of replaced_by:', C(cls(i) for i in ids))
print('12 replaced_by null:', sum('replaced_by' in ret[i] and ret[i]['replaced_by'] is None for i in ids),
      'field absent:', sum('replaced_by' not in ret[i] for i in ids))
print('13 ending, meta:', C(cls(i) for i in ids if layer[i] == 'meta'),
      'not meta:', C(cls(i) for i in ids if layer[i] != 'meta'))
def terminal(i):
    n = 0
    while cls(i) == 'deferred':
        i = ret[i]['replaced_by']; n += 1
    return cls(i), n
print('14 end of the chain of replacements:', C(terminal(i)[0] for i in ids),
      'longest chain (replacements):', max(terminal(i)[1] for i in ids))
print('15 replaced by a deferred item of another layer:',
      sum(cls(i) == 'deferred' and layer[ret[i]['replaced_by']] != layer[i] for i in ids))
print('16 meta by origin arc:', C(e['origin']['arc'] for e in D if e['layer'] == 'meta'))
print('17 meta by origin arc and trigger kind:',
      sorted(C((e['origin']['arc'], kind(e)) for e in D if e['layer'] == 'meta').items()))
print('18 retired in each arc:', C(ret[i]['origin']['arc'] for i in ids))
print('19 attached meta in total:', sum(layer.get(h) == 'meta' for a in arcs for h in a['holes']))
orig = {e['id']: e['origin']['arc'] for e in D}
print('20 unattached retired in the arc in which they were written:',
      sum(ret[i]['origin']['arc'] == orig[i] for i in na), 'in another arc:',
      sum(ret[i]['origin']['arc'] != orig[i] for i in na))
longest = max(ids, key=lambda i: terminal(i)[1])
chain = [longest]
while cls(chain[-1]) == 'deferred':
    chain.append(ret[chain[-1]]['replaced_by'])
print('21 longest replacement chain:', ' -> '.join(chain), '-> ends in', cls(chain[-1]),
      ret[chain[-1]].get('replaced_by'))
print('22 items without replaced_by field:', sorted((r['id'], r['target']) for r in R if r['target'] in ids and 'replaced_by' not in r))
print('23 deferred items not meta:', sum(layer[i] != 'meta' for i in ids))
```
- Line 1 gives the register sizes: 3745 decisions, 292 deferred items, 961 rejected candidates and 405 retirements.
- Line 2 gives the retirements by target: 292 deferred items, 69 decisions and 44 rejected candidates.
- Line 3 gives 292 deferred items with a retirement and 0 without one, so none is live.
- Line 4 gives the layer column of `tab:holes:layers`: glossary 9, definition 94, accounting 53, observation 47 and meta 89. `dynamics` is absent from the Counter, which gives 0.
- Lines 5 to 7 give `tab:holes:triggers`.
  - Line 6 (meta): artifact 19, extraction 4, arc_phase 18, blocking 1, null 47 (the "47 of the 89" in `sec:holes:meta`).
  - Line 7 (other layers): artifact 4, extraction 37, arc_phase 69, blocking 60, null 33.
  - Line 5 (all): artifact 23, extraction 41, arc_phase 87, blocking 61, null 80.
- Line 8 gives the Written and Attached columns of `tab:holes:arcs`, and line 18 gives its Retired column. These include the figures 63 and 39 for `housekeeper1` and 33 for `charter`.
- Line 9 gives 263 attached identifiers, 0 attached by two arcs and 0 that are missing from deferred.json.
- Line 10 gives the 29 items that no arc attaches.
  - By layer: glossary 1, definition 10, accounting 6, observation 2, meta 10.
  - By the arc that wrote them: propagation 8, charter 8, hierarchy 6, network 3, claim 2, sanction 1, currency 1.
- Line 11 gives the endings: 88 by a decision, 90 by a deferred item, 1 by a rejected candidate and 113 with no replacement.
- Line 12 splits the 113 into 108 with `null` and 5 without the field.
- Line 13 gives `tab:holes:endings`: meta 22, 15, 0 and 52; other layers 66, 75, 1 and 61. These are also the "52, 22 and 15" in `sec:holes:meta`.
- Line 14 gives the chain ends (140 in a decision, 1 in a rejected candidate, 151 with no replacement) and the longest chain, which has 7 replacements.
- Line 15 gives 26 replacements that move a hole to another layer.
- Lines 16 and 17 give `tab:holes:meta`.
- Line 19 gives 79 attached items of the layer meta.
- Line 20 gives 19 items retired in the arc that wrote them and 10 retired in another arc.
- Line 21 gives the longest chain: CF-1844, CF-1954, CF-3964, CF-4166, CF-4598, CF-4751, CF-4819, CF-4854, ending in the decision CF-4896.
- Line 22 gives the 5 retirements without the field: CF-1398, CF-1399, CF-1400, CF-3904 and CF-3905.
- Line 23 gives 203 deferred items that are not meta.

Command C is `python3 reach.py . counts` and `python3 reach.py . chains`, with this program:
```python
# Compute the holes that the assigned files of chapters 2 to 10 reach (papers/README.md, "Holes").
import json, re, glob, collections, sys
root = sys.argv[1] if len(sys.argv) > 1 else '.'
D = json.load(open(f'{root}/docs/decisions/deferred.json'))['deferred']
nonmeta = {e['id']: e for e in D if e['layer'] != 'meta'}
assign = {}
for ch in sorted(glob.glob(f'{root}/papers/chapters/*.tex')):
    name = ch.split('/')[-1][:-4]
    for line in open(ch, encoding='utf-8'):
        m = re.match(r'^% assigned: (\S+)$', line.rstrip('\n'))
        if m and m.group(1).endswith('.lean'):
            assign.setdefault(name, []).append(m.group(1))
DOC = re.compile(r'/-[-!](.*?)-/', re.S)
IDRE = re.compile(r'CF-\d+')
DD = re.compile(r'^\s*-- DD:(CF-\d+)', re.M)
per_chapter = {}
per_file = {}
named_by_docstring = set()
for ch, files in assign.items():
    s = set()
    for f in files:
        text = open(f'{root}/{f}', encoding='utf-8').read()
        named = set()
        for d in DOC.findall(text):
            named |= set(IDRE.findall(d))
        markers = set(DD.findall(text))
        named_by_docstring |= {i for i in named if i in {e['id'] for e in D}}
        h = {i for i in named if i in nonmeta}
        h |= {i for i, e in nonmeta.items() if set(e.get('related', [])) & markers}
        per_file[f] = h
        s |= h
    per_chapter[ch] = s
reached = set().union(*per_chapter.values())
mode = sys.argv[2] if len(sys.argv) > 2 else 'counts'
if mode == 'counts':
    for ch, s in per_chapter.items():
        print(ch, len(s))
    print('reached (union)', len(reached))
    print('nonmeta', len(nonmeta))
    print('unreached nonmeta', len(set(nonmeta) - reached))
    multi = collections.Counter(i for s in per_chapter.values() for i in s)
    print('reached by more than one chapter', sum(1 for v in multi.values() if v > 1))
    print('deferred items that a docstring of an assigned file names', len(named_by_docstring))
    print('unreached by layer', collections.Counter(nonmeta[i]['layer'] for i in set(nonmeta) - reached))
    print('unreached by origin arc', collections.Counter(nonmeta[i]['origin']['arc'] for i in set(nonmeta) - reached))
    print('assigned Lean files', sum(len(v) for v in assign.values()))
elif mode == 'unreached':
    for i in sorted(set(nonmeta) - reached, key=lambda x: int(x[3:])):
        e = nonmeta[i]
        print(i, e['layer'], e['origin']['phase'], (e['reopen_when'] or {}).get('kind'), '|', e['statement'])
if mode == 'chains':
    R = json.load(open(f'{root}/docs/decisions/retirements.json'))['retirements']
    ret = {r['target']: r for r in R}
    unr = set(nonmeta) - reached
    allD = {e['id']: e for e in D}
    def path(i):
        out = [i]
        while True:
            rb = ret[out[-1]].get('replaced_by')
            if rb in allD:
                out.append(rb)
            else:
                return out, rb
    into_reached = [i for i in unr if any(j in reached for j in path(i)[0][1:])]
    into_meta = [i for i in unr if any(allD[j]['layer'] == 'meta' for j in path(i)[0][1:])]
    print('unreached whose chain leads to a reached hole', len(into_reached))
    print('unreached whose chain passes to a meta item', len(into_meta), sorted(into_meta))
    print('unreached whose replacement is an unreached hole', sum(ret[i].get('replaced_by') in unr for i in unr))
```
- The counts mode gives `tab:holes:reached`: chapter 2 has 5 holes, chapter 3 has 8, chapter 4 has 10, chapter 5 has 18, chapter 6 has 16, chapter 7 has 19, chapter 8 has 4, chapter 9 has 14 and chapter 10 has 17.
- It also gives these figures:
  - 101 holes reached in total, out of 203.
  - 102 holes that no assigned file reaches.
  - 9 holes reached by more than one chapter.
  - 0 deferred items named in a docstring.
  - 146 assigned Lean files.
  - The unreached holes by layer: definition 43, accounting 29, observation 22, glossary 8.
- The chains mode gives 22: the number of unreached holes whose replacement chain leads to a hole that an assigned file reaches.

Command D is `python3 cqfin.py`, with this program:
```python
# For each item of CQ-fin, the dispositions in docs/decisions/decisions.json and the latest live one.
import json, re
Dec = json.load(open('docs/decisions/decisions.json'))['decisions']
dead = {r['target'] for r in json.load(open('docs/decisions/retirements.json'))['retirements']}
block = open('docs/baseline.md', encoding='utf-8').read().split('<!-- CQFIN:BEGIN -->')[1].split('<!-- CQFIN:END -->')[0]
items = [l.split('|') for l in block.strip().split('\n')]
num = lambda i: int(i[3:])
results = []
for it in items:
    n, name = it[0].split('=')[1], it[1]
    cq = f'CQ-fin-{n}'
    ds = [(e['origin']['date'], num(e['id']), e['id'], c['kind'], e['id'] in dead, e['origin']['phase'])
          for e in Dec for c in (e.get('cq_disposition') or []) if c['cq'] == cq]
    live = sorted(d for d in ds if not d[4])
    last = live[-1] if live else None
    results.append(last[3] if last else None)
    print(cq, name, 'dispositions', [(d[2], d[3], d[5], 'retired' if d[4] else 'live') for d in sorted(ds)],
          '| latest live:', (last[2], last[3], last[5]) if last else None)
print('items', len(items), 'latest live disposition cleared:', results.count('cleared'), 'hole:', results.count('hole'))
```
- It gives 13 items of CQ-fin. All 13 have `cleared` as their latest live disposition, and none has `hole`. The rows of `tab:holes:cqfin` come from its output.
- The years 2015 and 2017 are the years of two works. The phase names, check numbers, chapter numbers and ledger and extraction IDs are identifiers, not numbers in the README's sense.

**Labels of other chapters cited with `\cref`**
- `ch:repro`, `ch:framework`, `ch:nodes`, `ch:claims`, `ch:collateral`, `ch:hierarchy`, `ch:currency`, `ch:holders`, `ch:tradefinance`, `ch:sanctions`.
- `decl:CrisisFramework.Observation.CQ.TradePaymentComposition`, `.TradeFinanceCurrency`, `.SanctionTextCut`, `.DebtCapacityCollateralDependence`, `.ClaimsByHolderConstraintKind`, `.SwapLineReach`, `.ClaimsByDecisionUnit`, `.MonetaryHierarchyOrder`, `.RepaymentAndAdjustment`, `.PledgedClaimsAndStock`, `.ClaimsOnMismatchedDebtors`, `.ClaimPledgeMultiple`, `.DebtAssetCurrencyPairing`.
````

## Chapters 1 and 13

The lead wrote papers/chapters/01-intro.tex and papers/chapters/13-conclusion.tex after the last merge, and commit ea31a0b holds them. The comment lines, the title and the label of each skeleton stay as commit C set them. Neither chapter holds a LaTeX environment `definition` or `theorem`.

- Chapter 1 states the foundational thesis in Korean and the translation of papers/README.md, the method of exposing definitional holes, the end of the formalization that CQ-fin defines, and the plan of the paper. It refers to each other chapter and to both appendices with `\cref{ch:<name>}`.
- Chapter 13 states what the formalization defines and proves, the disposition of the items of CQ-fin, the holes that remain and the auxiliary claims that no notebook tests. Each statement refers to the chapter or to the Theorem that supports it. The chapter names 20 Theorems of chapters 2 to 8 and 10 with `\cref{decl:<full name>}`, and the lead compared the sentence about each one with the statement of the Theorem in its chapter.
- The lead ran a script over both chapters. It reports no em dash, no word of the SPELLING block and no undefined label, the first use of "hole" reads "definitional holes" in both chapters, and each name in `\lean{...}` stands in the list of declarations at commit C. The only WATCHLIST pattern is "leverage" in the phrase "leverage limits of funds" of chapter 13, which is its sense in finance.

Remarks on the two chapters:

- Chapter 1 says that the appendix with the label `ch:ai` discloses the use of AI tools and that the appendix with the label `ch:repro` lists the commands that give the numbers of the paper. Both appendices are skeletons at the head of this branch, and no task of this team writes them. Chapter 2 and chapter 12 make the same two statements.
- The conclusion that no item of CQ-fin stays in the definition gap, and that no hole is live, rests on chapter 12, which reads the ledger at commit C.
- The numbers of chapters 1 and 13 repeat numbers of chapters 2, 11 and 12. The list "Numbers" below gives the command for each.

## Harmonizing

Commit de83184 holds the edits of the step "Harmonizing". The lead compared each merged chapter before and after the edits by script: the LaTeX environments `definition` and `theorem` are identical, so no English statement of a declaration changed, and the labels and the head of each chapter file are identical.

**References to labels that no chapter defines.** The build of the branch after the last merge reports no undefined reference, so the lead replaced no `\cref{decl:<full name>}`. The references that the teammates of chapters 9, 10 and 12 reported as unresolved in their worktrees point to labels that chapters 2, 3, 5, 6 and 7 define.

**One explanation of a declaration or a concept.** The lead made these edits.

- Chapter 6 described the hypotheses and the conclusions of three theorems of the file CrisisFramework/Accounting/DebtCapacity.lean, which chapter 5 states. The paragraph now refers to the three Theorems of chapter 5 with `\cref{decl:<full name>}` and keeps what their docstrings say about the fourth clause of the thesis.
- The last section of each of chapters 3 to 12 stated again the definition of the holes of a file, and chapters 4, 5, 6 and 12 named papers/README.md as its source. Section `sec:framework:holes` of chapter 2 holds that definition, and the ten chapters now refer to that section.
- Chapter 6 named papers/README.md as the source of the translation of the thesis, and it now refers to chapter 1.
- Chapters 3 and 8 explained the T-3 classification, and they now refer to section `sec:framework:docstrings` of chapter 2.

The lead left two overlaps in place, because the instructions of both chapters require the explanation and no assigned file holds the concept. Chapters 2 and 12 both explain the registers of the ledger, the fields of an entry and the kinds of reopen trigger. Chapters 3 to 10 each report the judgment paragraphs of their declarations, and chapter 11 lists every judgment paragraph, as papers/README.md and the instructions of chapter 11 require.

**One definition of each term.** The table gives each term for a concept that the VOCAB block lacks and that more than one chapter defined, the chapter that keeps the definition because it is the first chapter that uses the term, and the chapters whose definition the lead replaced with a reference.

| Term | Chapter that keeps the definition | Chapters changed to a reference |
|---|---|---|
| deferred item | 1 | 12 |
| disclosure channel | 2 | 3, 4, 5, 6, 8, 9, 10, 12 |
| answer assembly | 2 | 6, 8, 9 |
| falsification condition | 2 | 3, 8, 9 |
| witness | 2 | 3, 8, 9, 10 |
| dynamics layer | 2 | 6, 12 |
| live | 2 | 12 |
| ledger marker | 2 | 9 |
| no measurement source | 3 | 8 |
| data gap | 6 | 12, 13 |

Chapter 1 defines "deferred item" because chapter 1 is the first chapter that uses the term. Chapter 10 defined "channel" for the concept that chapter 2 names "disclosure channel", and chapter 10 now says that it writes "channel" for a disclosure channel. Chapter 10 defined "witness" as a concrete value that a statement names, and it now uses the term in the sense of chapter 2.

Three collisions of terms remain, because each one joins two concepts and the instructions of the step cover only one concept with two definitions. The decision session decides the rows.

- "link" names the value of `NetworkMembership.linked` in chapter 3 and one of the sites of an auxiliary claim in chapter 11.
- "fires" describes an aggregation of events in chapter 3 and a reopen trigger in chapter 12.
- "channel" stands for a disclosure channel in chapters 7 and 10, and the teammate of chapter 7 reports that the word may be read in its sense in finance, as in transmission channel.

## Joined lists of the teammates

### Terms for the VOCAB block

The first table holds the terms that several chapters use, each with the one definition that the paper keeps after the step "Harmonizing". The lists after the table hold the terms of single chapters as the teammates reported them. A Korean form in parentheses is the form that the teammate gave.

| Term | Definition | Chapter of the definition |
|---|---|---|
| deferred item | an entry of the register `deferred` of the ledger | 1 |
| dynamics layer | the layer that the value `dynamics` of the field `layer` of a ledger entry names; it would hold the determination of prices and of other values, and the repository holds no file of it at commit C | 2 |
| witness | a declaration that constructs a value of a structure or of an inductive type and so shows that the type is inhabited (rule A-3) | 2 |
| corresponding informal concept | the concept of economics, law or accounting that a declaration models, as its docstring states that concept (rule D-2) | 2 |
| falsification condition | the paragraph of the docstring of a theorem that states what must be observed for the proposition to be false (rule T-2) | 2 |
| V-4 case | the real historical case that rule V-4 requires for each partition of the glossary layer | 2 |
| ledger marker | the comment `-- DD:CF-<n>` before a declaration, which names the ledger entry that produced the declaration (rule R-6) | 2 |
| source tag | a constructor of `SourceTag`, which names a kind of publication or of data from which a concept can be measured | 2 |
| disclosure channel | a structure of the observation layer whose Boolean fields record what one disclosure norm or one system of publication gives for a concept, or a value of such a structure (공시 경로) | 2 |
| answer assembly | a declaration of the observation layer that builds a value of the structure of an item of CQ-fin (답 조립) | 2 |
| live | describes a ledger entry that no retirement names as its target | 2 |
| node state | the structure `NodeState`; the term comes from its identifier | 2 |
| refinement, exclusion, partition, measurement correspondence | the relations of rule V-2 (`refines`, `excludes`, `partitions`, `measuredBy`) | 2 |
| no measurement source | the reason `UndeterminedReason.noMeasurementSource`, which the observation layer gives when no disclosure channel gives a quantity | 3 |
| evaluation environment | the structure `CrisisFramework.Definition.Env`, an interpretation of the number system paired with a reading of signals at one time; the qualified form of "environment" | 4 (stated), 3 and 6 (used) |
| data gap | the state in which what must be measured is defined and no disclosure gives it (데이터 공백) | 6 |

Chapter 3 (t09-chapter-nodes):

- **link:** the value of `NetworkMembership.linked`, which says whether one node is linked to another in a kind of network.
- **presence** and **successor list:** the values of `TimeVaryingNodeSet.present` and of `TimeVaryingNodeSet.successors`.
- **fiber:** the set of parties that a map from parties to nodes sends to one node.
- **net-position term** and **counted net-position term:** the amount that one claim adds to the net position of a party in a currency (`claimContribution`), and that amount counted only when a judgment is true (`dueContribution`). The teammate avoided "contribution", which the VOCAB block reserves for T-3.
- **fires:** an aggregation fires on a configuration when `EventAggregation.fires` gives `true`.
- The chapter writes "the counterfactual is not evaluated" for `counterfactualUnevaluated` and "the structure lacks the target" for `structureLacksTarget`.

Chapter 4 (t10-chapter-claims):

- Phrases that name Lean declarations and that their LaTeX environments define: exogenous check, self claim, gross total, newly internalized total, net position, coupled and self-coupled, verdict of cross default, admissible equivalent, and coverage (absent, filtered, complete).

Chapter 5 (t11-chapter-collateral):

- Terms taken from Lean names that the LaTeX environments define: chain head and chain head via delivery; coverage total, pledged total, source total and claim coverage total; effective funding limit and debt capacity headroom; collateral capacity amount; state branch and slack in a state; continuation need and initial budget; settlor path and entrustee path; defeat of a security interest.

Chapter 6 (t12-chapter-hierarchy):

- **holding order:** the order of entities that `MoneyAsset.aboveOrEqual` defines (보유 유도 순서).
- **money matrix:** the table of entities in Pozsar (2014), after `MoneyMatrixEntity`.
- **creditor ultimacy:** the property that `CreditorUltimacy` assigns, after the name of the type.
- Names of Lean declarations used without a separate definition: held strength, total below and total not below, short-term total, public backstop, money asset. The chapter takes "observable projection" from chapter 2.

Chapter 7 (t13-chapter-currency):

- **currency standing** (자금조달 통화 등급, after the file `CurrencyStanding.lean`): the assignment of a reach to each currency in each international role.
- **reach** (도달 범위): the step that a currency takes in a role, which is confined to its issue area, broader than its home jurisdiction, or pre-eminent.
- **cover candidate** (메울 후보): a currency that is at least as broad as the target currency in both debt denomination and official reserve.
- **jurisdiction basis** (관할권 기준): the choice between the residence basis and the nationality basis.
- **seeker**, **bearer** and **unfilled amount** (조달을 구한 노드, 약정한 노드, 채워지지 않은 몫): the node that sought the funding, the node that committed to take on the shortfall, and the claims of the planned set that a funding failure leaves unfilled.
- **landing** (착지): where a backstop commitment lands, either as a claim or as purchased assets.

Chapter 8 (t14-chapter-holders):

- **leveraged buyer:** a constructor of `LeveragedBuyerParty`, a source of leveraged purchases of bonds.
- **composition coordinate:** a value of `AssetCompositionCoordinate` (구성 좌표).
- **limit attachment:** a value of `PortfolioLimitBinding`, the pair of a direction and a target that a limit applies to (걸림). The chapter avoids "binding", because it uses "binds" in its sense in finance.

Chapter 9 (t15-chapter-tradefinance):

- **adjudicated condition** (판정 기관이 내리는 이진 판정; `AdjudicatedCondition`): a truth value on a subject whose criterion lies outside the text of the contract, which an adjudicating body gives.
- **adjudicating body** (판정 기관): the party that gives an adjudicated condition, such as the examining bank or a court.
- **examining bank** (판정자; `ExaminerConduct`): the bank that examines a presentation under a letter of credit and decides whether to refuse it.
- **preclusion** (실권; `ExaminerConduct.precluded`): the state in which the examining bank can no longer claim that a presentation does not comply, because it missed the deadline for notice or did not state all the defects.
- **governing layer** (준거 층; `CreditAuthority`): one of the three sources on which the examination of documents under a credit rests, which are the credit terms, the incorporated rules and international standard banking practice. The chapter writes the term in full so that it does not collide with the formal layers.
- **amendment record** (조건변경의 기록): a value of `AmendmentRecord`.
- **dispute ruling record** (분쟁의 판정 기록; `arbitralAwardRecord`): the written form of the judgments that a court or an arbitral tribunal gives when a dispute arises.
- Used without a definition sentence: trigger grammar (발동조건 문법 and 조항 문법, which chapter 4 explains); granularity of a link (대응의 입도); standing as a requirement and standing as a criterion of conflict (요건의 지위, 저촉 기준의 지위); weakening (무르게 함); the verdict that the order of the governing layers gives (the function `resolve`, worded so that "resolve" stays reserved for holes); kind of difference that is not a conflict (저촉이 아닌 차이의 갈래).

Chapter 10 (t16-chapter-sanctions):

- **listed**, **relieved**, **relief:** an entity is listed when `listedUnder` is true for it and some ground; a relief is the individual license that releases dealings with a listed entity (허가).
- **cut by its designation:** `Designation.cut` is true, so the entity is listed and not relieved.
- **discretionary standing:** a value of `DiscretionaryStanding`, a statutory standing together with the standing that the authority placed, if any (재량 지위).
- **stake network** and **stake edge:** a value of `StakeNet` and of `StakeEdge`.
- **ownership counting:** a value of `OwnershipCounting` (셈), with the constructors **chain-product counting** (`chainProduct`, 고리의 곱), **pooled-whole counting** (`pooledWhole`, 걸린 자들의 합산) and **person-majority counting** (`personMajority`, 한 사람의 과반 지분 사슬).
- **derivation:** a list of pairs of an entity and a list of edges, valid when each entity is supported above the threshold by edges whose holders are listed or appear earlier in the list (도출).
- **certificate:** a triple of a listed person, chains of majority stakes and supporting edges (증서).
- **prohibition reading:** a value of `ProhibitionTiming`, the reading of a sanction text at one time that gives each sanction measure its period and its target set (금지 읽기).
- **target set:** a value of `CutScope` (대상 집합).
- **binding:** whether the prohibition binds a pair (묶음).
- **propagated entity:** an entity caught by ownership, control or agency without being listed (번져 걸린 주체).
- **lower-bound network:** a stake network with the same index, holders and issuers as the true network and smaller or equal shares (아래 경계의 망).
- **sanction measure:** used for the parameter `Measure`, so that the word stays clear of measurement.
- Used without a definition sentence, each fixed by the Lean definition that the chapter states: axes of a channel (entity, time, deal kind), majority stake, joint arrangement, grace window, sanction period, time definiteness, messaging link.

Chapter 11 (t17-chapter-auxiliary):

- **site:** the place where an auxiliary claim stands (자리), which is one of the next four terms.
- **link:** a site that joins the structures of different works into one chain (이음).
- **extension:** a site that carries the structure of one work to entities, markets or periods that the work does not treat (넓힘).
- **justification:** a site that supports the form of a definition by an actual practice (정당화).
- **behavioral premise:** an assumption of a theorem, or a propositional field of a structure, that presupposes actual behavior or market outcomes (행태 전제).
- **factor:** one of the parts on which the truth of an auxiliary claim rests (인자).
- **combination:** the lowest grade among the factors (결합).
- **bypass:** an argument, in one of the forms of the ledger entry CF-4873, that removes an unmeasurable factor (우회). The **combination after the bypass** is the lowest grade among the remaining factors (우회 뒤의 결합).
- The six forms of a bypass, each defined as in CF-4873: **characterization** (특징짓기), **outside the question** (물음 밖), **exogenous input** (외생 입력), **absorption by an existing rule** (기존 규율의 흡수), **out of scope** (범위 밖) and **assertion at the place of use** (쓰는 자리의 단언).
- **tests:** a notebook tests an auxiliary claim when its first Markdown cell names the declaration whose judgment paragraph states the claim.
- **dollar liabilities of banks outside the United States** and **euro liabilities of banks in the euro area:** the two amounts of the BIS statistics that the notebook of task t03 defines.

Chapter 12 (t18-chapter-holes):

- **fires:** said of a reopen trigger when its condition holds (발화).
- **carries over:** a hole carries over when its reopen trigger is of the kind `arc_phase` or `blocking` and names an arc other than the one that is closing (이월 or 이관).
- **replacement chain:** a sequence of deferred items in which the retirement of each item names the next item as its replacement.
- The chapter uses "preclusion" as chapter 9 defines it and "ultimacy of the creditor" for the creditor ultimacy of chapter 6.

### Works that have no entry in papers/references.bib

The teammates of chapters 3, 8, 10 and 11 report no such work. No chapter cites a work without an entry: each chapter states the excluded case and says that the docstring cites a work that has no entry, or leaves the case out.

| Work | Chapter and teammate | Where the formalization names it |
|---|---|---|
| Reuters, report of June 2014 on the metal financing at Qingdao | 2 (t08), 5 (t11) | a V-4 case of the glossary layer, which chapter 2 leaves out; the docstrings of `Pledgeable`, `isClaimBacked`, `PledgeSet` and `PledgeChannel.answersStock` |
| Reuters, report of December 2014 on commodity repos at Qingdao | 5 (t11) | the docstring of `Pledge` |
| LME notice 01/122 A122 | 5 (t11) | the docstrings of `ShareSet`, `ShareSet.hasShareOfKind` and `ShareChannel.answersShare` |
| LME publication of April 2025 on warehouse stocks | 5 (t11) | the docstrings of `heldShareTotalOn`, `ShareFamily`, `ShareChannel` and `exchangeWarehouseChannel` |
| BIS Bulletin No 77, September 2023 | 5 (t11) | the docstring of `PledgeSet.debtCapacityDependsOn` |
| "ISDA 2016" | 5 (t11) | the docstring of `Pledge.pledgeeHolds`; its provenance line E-43 §2-4 records annexes A and B of the margin norm of 2020 of the Basel Committee and IOSCO and not a document of ISDA, and the chapter cites `bcbs-iosco-2020-margin` there |
| Claessens, Pozsar, Ratnovski and Singh (2012), Shadow Banking: Economics and Policy, IMF Staff Discussion Note SDN/12/12 | 4 (t10), 6 (t12), 7 (t13) | section 10 of E-06; the docstrings of `liabilityTotalOf`, `RepaymentChannel` and `RolloverFailureKind` |
| McCulley and Pozsar (2012) | 6 (t12) | the docstring of `moneyMatrixTierAccess` |
| Greenlaw, Hatzius, Kashyap and Shin (2008) | 6 (t12) | the docstring of `RepaymentChannel.answersReduction` |
| The demand of Russia of March 2022 for payment of gas in rubles | 9 (t15) | the docstring of `TradeTerms`, which names it without an extraction record |
| The report FFIEC 009 of the United States | 9 (t15) | a row of the table in the docstring of `PaymentMethodChannel` |
| The SWIFT message MT400 for collections | 9 (t15) | the same table; the entry `swift-category7` covers category 7 only |
| The bill of the legislature of South Carolina that carries the official comments to sections 9-315 and 9-320 of the Uniform Commercial Code | 12 (t18) | the extraction record E-66 and the retirement CF-4760 |

### Numbers with the notebook output or the command that gives each

The list gives the numbers of each chapter as its teammate reported them, and then the numbers of chapters 1 and 13. Appendix B can take its commands from this list.

Chapter 2 (t08-chapter-framework):

I ran each command at the root of the worktree at commit e5e15d9, with GNU sed 4.9, GNU grep 3.11 and GNU Awk 5.3.1.
- **149 constructors of `Concept`:** `sed -n '/^inductive Concept where/,/deriving/p' CrisisFramework/Glossary/Core.lean | grep -cE '^\s*\| '`
- **13 constructors of `SourceTag`:** `sed -n '/^inductive SourceTag where/,/deriving/p' CrisisFramework/Glossary/Core.lean | grep -cE '^\s*\| '`
- **140 elements of `registry`:** `sed -n '/^def registry/,/^  \]/p' CrisisFramework/Glossary/Core.lean | grep -cE '^\s*[\[,] \.'`
- **51 refinements, 40 exclusions, 15 partitions and 34 measurement correspondences:** `sed -n '/^def registry/,/^  \]/p' CrisisFramework/Glossary/Core.lean | grep -oE '^\s*[\[,] \.(refines|excludes|partitions|measuredBy)' | awk '{print $2}' | sort | uniq -c`
- **13 items in the block CQFIN:** `grep -c '^CQFIN=' docs/baseline.md`

Chapter 3 (t09-chapter-nodes):

Each command runs at commit C in the repository root.
- `0` and `t + 1` in `accountingSeparationFamily`: `sed -n 486,494p CrisisFramework/Definition/DecisionUnit.lean`
- `2` and `0` in the aggregation theorems: `sed -n '100,103p;162,164p;253,255p' CrisisFramework/Accounting/Aggregation.lean`
- `0` in `networkVintageWitness`: `sed -n 264,268p CrisisFramework/Definition/NetworkKind.lean`
- `0` in `exists_induce_split_by_constraint`: `sed -n 137,141p CrisisFramework/Definition/InducedTopology.lean`
- `t + 1` in `entered`, `exited` and `absorbedInto`: `sed -n '111,113p;137,139p;191,193p' CrisisFramework/Definition/TimeVaryingNodeSet.lean`
- `0` in `nodeSetWitness` and in the proofs the chapter describes: `sed -n '277,306p;325,327p;346,351p;487,492p' CrisisFramework/Definition/TimeVaryingNodeSet.lean`
- `0` and "greater than zero" in `exists_exposureRaisesAggregate`: `sed -n 181,196p CrisisFramework/Accounting/NodeEvent.lean`
- `0` for the loss that survivor capital bears: `sed -n 63,64p CrisisFramework/Accounting/LossTransmission.lean`
- `0` in `claimContribution` and `dueContribution`: `sed -n '67,73p;170,173p' CrisisFramework/Accounting/NetworkComposition.lean`
- "sum to zero" for net positions: `sed -n 169,174p CrisisFramework/Accounting/NetPosition.lean`
- "variance … goes to zero" in the Morris–Shin excluded case: `sed -n 46p CrisisFramework/Definition/NodeEvent.lean`
- "section 49(1) of the Sale of Goods Act 1979": `sed -n 264p CrisisFramework/Accounting/NetworkComposition.lean`. These are a statute's section number and title.
- The subscripts ($x_0$, $x_1$, $k_1$, $k_2$, $h_n$) and the item references (1) to (3) are notation, not numbers.

Chapter 4 (t10-chapter-claims):

Under your test, no number in the chapter needs a command.
- Every count names its items one by one in the same passage, for example "three Booleans `readsSurvivorLoss`, …", "four factors", "six coverages: …".
- The years are years of events or editions that cited works or docstrings give.
- The only numerals in Lean statements are the thresholds 1 and 2 in `CrisisFramework.Definition.exists_signalMoves_threshold_splits`. Command: `git show e5e15d9:CrisisFramework/Definition/SignalOrigin.lean | grep -n 'signalMoves fired () [12]'`.
- The zeros in statements ("positive", "is zero") render the literal `0` of the Lean statements.
- I removed one count that a reader could not check, the number of fields of the evaluation environment before its split.

Chapter 5 (t11-chapter-collateral):

- None in the README's sense, so no command is needed.
- Digits that do appear:
  - years of cases (2008, 2014, 2020, 2022)
  - section identifiers (UCC 1-201, 2-403, 9-315, 9-320 and Rule 2a-7)
  - "footnote 4" of aramonte-schrimpf-shin-2023
  - literals inside Lean statements (time indices 0 and 1, `moneyMatrixTierAccess 0`)
- Event years are not on the README's exempt list, so please judge whether they count.
- The chapter states no count of holes or declarations.

Chapter 6 (t12-chapter-hierarchy):

| Number in the chapter | Command |
|---|---|
| 250,000 dollars | `git show C:CrisisFramework/Definition/Hierarchy.lean \| sed -n 32p`; `git show C:CrisisFramework/Observation/MoneyHierarchyChannel.lean \| sed -n 84p` |
| eight cells | `git show C:CrisisFramework/Definition/Hierarchy.lean \| sed -n 38,41p` |
| 30 percent | `git show C:CrisisFramework/Definition/EmergencyFunding.lean \| sed -n 37,38p` |
| thirty days (window of the liquidity coverage ratio) | `git show C:CrisisFramework/Accounting/Repayment.lean \| sed -n '30p;174p;182,184p'` |
| twenty-two and seventy-six buckets | `git show C:CrisisFramework/Accounting/Repayment.lean \| sed -n 185,188p` |
| more than ten buckets; more than five years | `git show C:CrisisFramework/Observation/MaturityMismatchChannel.lean \| sed -n '40,42p;98,100p'` |
| three of the four instruments | `git show C:CrisisFramework/Observation/NoncoreTotalChannel.lean \| sed -n 46,48p` |
| only subordinated debt rises, assets double | `git show C:CrisisFramework/Accounting/LeverageAdjustment.lean \| sed -n 148,151p` |
| four attempts; two negations; due amount one, paid zero; liabilities one | `python3 -c "import json;d={x['id']:x for x in json.load(open('docs/decisions/decisions.json'))['decisions']};print(d['CF-1414']['basis'])"` |
| seven buckets and thirty days (CF-1399); four regimes and four fields (CF-2445); four parts (CF-3134); first two and next two items (CF-1398); four tiers and four theorems (CF-1688) | `python3 -c "import json;r={x['id']:x for x in json.load(open('docs/decisions/retirements.json'))['retirements']};print(r['CF-1399']['reason'])"`, with the ID changed for each |

- Years of events (2013, October 2008, 2023, March 2020, 2007, 2007–08, September 2008, the 1980s) come from the docstrings and the cited works.
- Literals inside stated Lean statements (time index 0, "0 otherwise", "0 ≤", "0 <") and counts of items that the same passage names one by one are not listed.

Chapter 7 (t13-chapter-currency):

- "30 September 2026", "1999", "2012" and "2016": `git show C:CrisisFramework/Observation/CurrencyStandingChannel.lean | sed -n 239,243p`
- "2022" (reference year): `git show C:CrisisFramework/Observation/CurrencyStandingChannel.lean | sed -n 321,325p`
- "1999" (euro area): `git show C:CrisisFramework/Definition/DomesticCurrency.lean | sed -n 65,68p`
- The constants inside stated Lean statements:
  - "= 1" and "= 0": `git show C:CrisisFramework/Accounting/CurrencyMismatch.lean | sed -n 173,178p`
  - "(0, 0)", the components "1" and "0", and "2 ·": `git show C:CrisisFramework/Accounting/FundingLinkMismatch.lean | sed -n '94,102p;314,352p;377,384p;288,295p'`
  - "time 0, horizon 1": `git show C:CrisisFramework/Accounting/FundingShortfall.lean | sed -n 513,521p`
  - "0 ≤" and "0 <" in hypotheses: `git show C:CrisisFramework/Accounting/CurrencyMismatch.lean | sed -n 130p`, `git show C:CrisisFramework/Accounting/CentralBankSwapLine.lean | sed -n 80p`, `git show C:CrisisFramework/Accounting/CurrencyFundingLimit.lean | sed -n '99p;230p;273p;334p'`
  - The phrase "zero otherwise" renders the `else 0` of the sums in these same files.
- Words such as "two" and "both" that count the constructors, fields or sides of a pair are read off the stated declarations at C.

Chapter 8 (t14-chapter-holders):

I ran each command at the worktree root at C with GNU grep and sed.
- **30 days** (the grace period after a downgrade, and the window of unwinding): `grep -n '30일' CrisisFramework/Definition/AssetComposition.lean CrisisFramework/Accounting/Rat/AssetComposition.lean`
- **10 and 30 percent, 7.5 and 15 percent (EU), 25 and 50 percent (US):** `grep -n '10% 와 30%' CrisisFramework/Definition/AssetComposition.lean CrisisFramework/Definition/PortfolioLimit.lean`
- **2008:** `grep -n '2008년까지' CrisisFramework/Definition/CapitalRegulation.lean`
- **the 1980s:** `grep -n '1980년대' CrisisFramework/Observation/MarketFundingChannel.lean`
- **hundreds of billions of pounds:** `grep -n '수천억' CrisisFramework/Accounting/HolderMandate.lean docs/extractions/extraction-05-hahm-shin-shin-2012.md`
- **five principles** and **every half year:** `grep -n '원칙 다섯' CrisisFramework/Definition/CapitalAdjustment.lean` and `grep -n '반기마다' CrisisFramework/Accounting/CapitalAdjustment.lean`
- **Literals of proof witnesses** (zero, one, negative equity, the threshold 1/10, total one): `sed -n '242p;273p;301p' CrisisFramework/Accounting/HolderMandate.lean`, `grep -n 'fun _ => 1' CrisisFramework/Accounting/CapitalAdjustment.lean` and `sed -n '189,191p' CrisisFramework/Accounting/PortfolioLimit.lean`
- **2/3, 15/85, 15/60, 17, 3 and 4:** literals of the Lean statements: `sed -n '221,224p;247,250p;301,303p;328,330p' CrisisFramework/Accounting/Rat/AssetComposition.lean`
- **seventeen items of adjustment:**
  - `sed -n '/^inductive CapitalAdjustmentItem/,/deriving/p' CrisisFramework/Definition/CapitalAdjustment.lean | grep -c '^  | '` gives 17.
  - `sed -n '/^def allAdjustmentItems/,/\]/p' CrisisFramework/Accounting/CapitalAdjustment.lean | grep -o '\.[a-zA-Z]*' | wc -l` gives 17.
- **seventeen preceding constructors of `InstrumentClass`:** `sed -n '/^inductive InstrumentClass/,/deriving/p' CrisisFramework/Definition/AssetComposition.lean | grep -c '^  | '` gives 18.
- **six channels:** `sed -n '/^def assetCompositionChannels/,/\]/p' CrisisFramework/Observation/AssetCompositionChannel.lean | grep -c 'Channel$\|Channel \]'` gives 6.
- **four holes and three further items:** the README definition applied to `docs/decisions/deferred.json` and the `-- DD:` markers of the assigned files gives CF-2213, CF-2444, CF-2632 and CF-3727. The retirements CF-2610, CF-2611 and CF-2524, which the docstrings name, target CF-2211, CF-2443 and CF-1955.

Chapter 9 (t15-chapter-tradefinance):

I ran each command at the worktree root against C=e5e15d95385dd448d27ba044031a7d42f39a4c83, with GNU sed 4.9, GNU grep 3.11 and git 2.54.0.

- **Counts of items that the same passage names one by one:**
  - 5 cells of `TradePaymentMethod`: `git show C:CrisisFramework/Definition/TradePayment.lean | sed -n '/^inductive TradePaymentMethod where/,/deriving/p' | grep -cE '^\s*\| '`
  - 3 constructors of `FinanceLinkage`, 3 of `CreditAuthority` and 4 of `NonConflictKind`: the same command on `Observation/TradeFinanceChannel.lean`, `Definition/AdjudicationAuthority.lean` and `Definition/ConflictScope.lean`, with the type name changed.
  - 5 Boolean cells of `AdjudicatedConditionChannel`: `git show C:CrisisFramework/Observation/AdjudicatedConditionChannel.lean | sed -n '/^structure AdjudicatedConditionChannel/,/deriving/p' | grep -cE '^\s*reads[A-Za-z]+ : Bool'`
  - 3 Boolean cells of `AdjudicationAuthorityChannel` and 4 of `CreditTextChannel`: `git show C:<file> | sed -n '/^structure <Name>/,/^$/p' | grep -cE '^\s*shows[A-Za-z]+ : Bool'`
  - 5 conjuncts of `TradeFinanceChannel.answers` and 5 of `PledgeSet.rightDefeatedByQualification`: `sed -n '/^def <name>/,/^$/p' | grep -o '&&' | wc -l` gives 4 in each, plus one.
  - 3 factors of the judgment paragraph: `git show C:CrisisFramework/Definition/TradeFinance.lean | grep -c '^- 인자'`
  - 3 conditions of preclusion, 4 equalities of `tradeFinanceAmountFrom_pins_attribution_branch` and 4 terms reused from chapter 2: these are read from the statement or the passage itself.
- **Values that a cited work states:**
  - five banking days (`ucp600`, E-21 §9-2);
  - peaks in 1998 and 2008, and the IMF and BAFT survey of 2009 (`niepmann-schmidt-eisenlohr-2014`);
  - the crisis of 2008--09 (`cgfs-2014`);
  - the fourth quarter of 2008 to the second quarter of 2009 (`antras-foley-2015`);
  - March 2022 (from the docstring).
- **Identifiers, which are not numbers:** box 22, box 28, fields 32B and 45A, MT 700, ISO 4217, code 12, ISBP paragraphs A21 (d), A22, A23, A26, A33 and A34, articles 2 and 18 (a), and the Lean literals 0 and 1.
- **No count of holes, declarations or theorems appears in the chapter.**

Chapter 10 (t16-chapter-sanctions):

All commands are run at the root of the worktree with `C=e5e15d9`.
- **Times 0, 1, 2 and 3 of `TimingWitnessInstant.index`:**
  `git show $C:CrisisFramework/Definition/ProhibitionTiming.lean | sed -n '573,577p'`
- **Onset 1 and terminus 3 of `clauseWitnessTiming`:**
  `git show $C:CrisisFramework/Definition/SanctionCut.lean | sed -n '532,534p'`
- **Theorem `cuts_deal_exempted_by_grace`** (conclusion cutoff 1, performance deadline 3, times 2, 1 and 2, and times 2, 2 and 2):
  `git show $C:CrisisFramework/Definition/SanctionCut.lean | sed -n '798,810p'`
- **Shares from US and UK legal texts and the FAQ examples** ("one half or more", "more than one half", "half of half", "a quarter"):
  `git show $C:docs/extractions/extraction-94-us-uk-ownership-chain-and-aggregation.md | grep -n "절반\|사 분의 일"`
- **"Count zero" below the threshold:**
  `git show $C:docs/extractions/extraction-94-us-uk-ownership-chain-and-aggregation.md | grep -n "영이다"`
- **Presumption at a stake of one half (EM System):**
  `git show $C:docs/extractions/extraction-85-eu-circumvention-and-ownership-interpretation.md | grep -n "지분 절반"`
- **UK register band above one half:**
  `git show $C:docs/extractions/extraction-131-uk-psc-register-schedule-1a-and-api.md | grep -n "절반 초과"`
- **Dates:** the year 2013 (Cyprus) comes from `git show $C:CrisisFramework/Definition/Designation.lean | sed -n '173p'`. "March 2026" is the date of the cited judgment, which I treat as the date of a work.

Chapter 11 (t17-chapter-auxiliary):

Exec numbers below are the execution counts of the notebook's code cells.

- **Chapter-level counts (commands run at C)**
  - 33 paragraphs: `grep -rn "보조 논증 판정:" CrisisFramework --include=*.lean | wc -l`
  - 24 files: `grep -rln "보조 논증 판정:" CrisisFramework --include=*.lean | wc -l`
  - 6 notebook directories: `ls -d notebooks/t*/ | wc -l`
  - 11 tested paragraphs: a Python one-liner over the first Markdown cells finds 12 `CrisisFramework.*` names. One of them, `moneyMatrixAssetFamily`, has no judgment paragraph (`grep -c "보조 논증 판정:" CrisisFramework/Definition/Hierarchy.lean` gives 0).
  - 36 manifest entries and 1 with `redistribution` false: Python over `data/manifest.json`.
  - 21 entries read by the notebooks: Python over the "Entries of the data manifest" line of each first cell.
- **Versions**: Python 3.13.18, pandas 3.1.2, NumPy 2.5.5 and Matplotlib 3.11.2 come from exec 1 of each notebook.
- **t01 (`money_hierarchy.ipynb`)**
  - First quarter with both fund series positive, 2010:Q4: exec 2.
  - 10 log-point threshold; counts 103/69/19, 103/11/5, 103/11/3, 62/7/1; period 2000:Q4–2026:Q2; configuration quarters 2009:Q2, 2010:Q2, 2024:Q2 and 2020:Q3: exec 4 (`configurations.csv`).
  - Open market paper 688.4 and 506.0, Treasury securities 181.8 and 470.4: exec 6.
  - March 2020 changes of −12.0 and 27.0: exec 7.
  - The whole deposit-share table, the "other four rows" and the largest difference of 0: exec 8.
  - 87.0 percent: exec 9.
- **t02 (`leverage_cycle.ipynb`)**
  - Start quarter 1951:Q4: exec 2.
  - 220, 78 and 298 quarters; four HAC lags; the 95 percent interval: exec 4 (`leverage_cycle_summary.csv`).
  - The factor 100 in log points: the code of exec 3.
  - Threshold 0.2 and the agreement classes: exec 6.
  - All rounded ρ, slopes and standard errors: exec 7.
- **t03 (`currency_funding.ipynb`)**
  - Quantile 0.9; dollar threshold 0.43; 266 months (2004-09 to 2026-11); 15/12/12 months; the stress-window table: exec 3 (`stress_windows.csv`).
  - 863 of 863 Wednesdays, 2010-05-26 to 2026-12-02, and the stress-quarter table: exec 6 (`quarterly_panel.csv`).
  - 14/6/3; 12/4/0; 5 of 19; 8 of 14; 58.3; 9 quarters and 4 quarters, with the quarters each count lists: exec 8.
  - 110 quarters (1999:Q1–2026:Q2); shares 33.5, 44.0, 35.1, 7.0, 12.1 and 7.4 with their quarters: exec 9.
  - 114 periods (1995–2026:Q2); 50 percent; 56.52 in 2025:Q4; 36.1 in 2026:Q2; 4 periods with an imputed share and 4 that pass the test: exec 10 (`reserve_shares.csv`).
- **t04 (`swap_onlending.ipynb`)**
  - 569, 1578, 5 and 2142 swaps, 2007-12-20 to 2026-12-10; 989 of 989 Wednesdays, 2007-12-26 to 2026-12-02: exec 2.
  - The drawings table, the 12 central banks (its rows) and 313.8 on 2008-12-10: exec 3.
  - 1186 operations (2007-12-20 to 2026-12-03); 207 with neither allotment nor bidders; largest difference 0.5; the class table with 94.0: exec 4.
  - The 12 unequal pairs (2008-09-30 to 2008-10-15, except one on 2008-12-23); 118 pairs (2008-10-16 to 2026-05-20, terms 1–6 days; 48 in 2008, 57 in 2009; 13 small-value): exec 5.
  - 266 months, 27 and 27 stress months, 181,584, and the shares 10.2/42.8, 10.2/57.9 and 39 months 14.7/60.3: exec 7.
  - 979 of 1186 operations with an allotment; bidders 1–91 with median 3: exec 9.
- **t05 (`collateral_eligibility.ipynb`)**
  - Annual 2004–2011 and quarterly 2012 Q1–2026 Q3; 0.716; seven marketable categories; the split from 2013 Q1: exec 2.
  - Decision dates, compared periods and A- to BBB-: exec 3.
  - The table values: exec 4 (`expansion_comparisons.csv`).
  - 7 categories with higher use, 5 with a higher share; totals +77.3, +34.7, +61.3; credit +72.6, +110.3, +130.6: exec 6.
- **t06 (`deposit_withdrawal.ipynb`)**
  - 4796, 4756, 4724 and 4697 banks; the 3 thousand-dollar check; six categories: exec 2.
  - 4753, 4721 and 4695 banks at both ends; closing dates and last reports; 161.5/93.9, 88.6/89.7 and 104.5/48.7: exec 3.
  - The $250,000 size class (in the category labels), the change table, and 897 / −72.9 / −344.0: exec 4 (`category_changes.csv`).
  - 10 percent threshold; 121 banks; 165.6, −216.6, +39.7 and +11.3; 26 banks; 162.5 and 139.8: exec 5.
  - Lower bounds: 6 of 4610 banks with 34,315 (30,770 at banks that lost at least 90 percent); 6 of 4573 with 5,554; 7 of 4553 with 18,381: exec 8.

Chapter 12 (t18-chapter-holes):

Command A is `ls docs/decisions/*.json | wc -l`, and its output is 4 (the four registers).

Command B is `python3 counts.py`, with this program:
(The last report of the teammate, quoted in the section of task t18-chapter-holes above, holds the program at this place.)
- Line 1 gives the register sizes: 3745 decisions, 292 deferred items, 961 rejected candidates and 405 retirements.
- Line 2 gives the retirements by target: 292 deferred items, 69 decisions and 44 rejected candidates.
- Line 3 gives 292 deferred items with a retirement and 0 without one, so none is live.
- Line 4 gives the layer column of `tab:holes:layers`: glossary 9, definition 94, accounting 53, observation 47 and meta 89. `dynamics` is absent from the Counter, which gives 0.
- Lines 5 to 7 give `tab:holes:triggers`.
  - Line 6 (meta): artifact 19, extraction 4, arc_phase 18, blocking 1, null 47 (the "47 of the 89" in `sec:holes:meta`).
  - Line 7 (other layers): artifact 4, extraction 37, arc_phase 69, blocking 60, null 33.
  - Line 5 (all): artifact 23, extraction 41, arc_phase 87, blocking 61, null 80.
- Line 8 gives the Written and Attached columns of `tab:holes:arcs`, and line 18 gives its Retired column. These include the figures 63 and 39 for `housekeeper1` and 33 for `charter`.
- Line 9 gives 263 attached identifiers, 0 attached by two arcs and 0 that are missing from deferred.json.
- Line 10 gives the 29 items that no arc attaches.
  - By layer: glossary 1, definition 10, accounting 6, observation 2, meta 10.
  - By the arc that wrote them: propagation 8, charter 8, hierarchy 6, network 3, claim 2, sanction 1, currency 1.
- Line 11 gives the endings: 88 by a decision, 90 by a deferred item, 1 by a rejected candidate and 113 with no replacement.
- Line 12 splits the 113 into 108 with `null` and 5 without the field.
- Line 13 gives `tab:holes:endings`: meta 22, 15, 0 and 52; other layers 66, 75, 1 and 61. These are also the "52, 22 and 15" in `sec:holes:meta`.
- Line 14 gives the chain ends (140 in a decision, 1 in a rejected candidate, 151 with no replacement) and the longest chain, which has 7 replacements.
- Line 15 gives 26 replacements that move a hole to another layer.
- Lines 16 and 17 give `tab:holes:meta`.
- Line 19 gives 79 attached items of the layer meta.
- Line 20 gives 19 items retired in the arc that wrote them and 10 retired in another arc.
- Line 21 gives the longest chain: CF-1844, CF-1954, CF-3964, CF-4166, CF-4598, CF-4751, CF-4819, CF-4854, ending in the decision CF-4896.
- Line 22 gives the 5 retirements without the field: CF-1398, CF-1399, CF-1400, CF-3904 and CF-3905.
- Line 23 gives 203 deferred items that are not meta.

Command C is `python3 reach.py . counts` and `python3 reach.py . chains`, with this program:
(The last report of the teammate, quoted in the section of task t18-chapter-holes above, holds the program at this place.)
- The counts mode gives `tab:holes:reached`: chapter 2 has 5 holes, chapter 3 has 8, chapter 4 has 10, chapter 5 has 18, chapter 6 has 16, chapter 7 has 19, chapter 8 has 4, chapter 9 has 14 and chapter 10 has 17.
- It also gives these figures:
  - 101 holes reached in total, out of 203.
  - 102 holes that no assigned file reaches.
  - 9 holes reached by more than one chapter.
  - 0 deferred items named in a docstring.
  - 146 assigned Lean files.
  - The unreached holes by layer: definition 43, accounting 29, observation 22, glossary 8.
- The chains mode gives 22: the number of unreached holes whose replacement chain leads to a hole that an assigned file reaches.

Command D is `python3 cqfin.py`, with this program:
(The last report of the teammate, quoted in the section of task t18-chapter-holes above, holds the program at this place.)
- It gives 13 items of CQ-fin. All 13 have `cleared` as their latest live disposition, and none has `hole`. The rows of `tab:holes:cqfin` come from its output.
- The years 2015 and 2017 are the years of two works. The phase names, check numbers, chapter numbers and ledger and extraction IDs are identifiers, not numbers in the README's sense.

Chapters 1 and 13 (the lead). The lead ran each command at the root of the main worktree. The ledger, the Lean files and the notebooks on this branch are those of commit C, because the branch changes only papers/chapters/ and this report.

- **13 items of CQ-fin** (chapters 1 and 13): `grep -c '^CQFIN=' docs/baseline.md` gives 13. The teammate of chapter 2 gives the same command.
- **292 deferred items, each the target of a retirement; 203 of them outside the layer `meta`; replacement chains that end in a decision for 140 items, in a rejected candidate for 1 and in a retirement without replacement for 151** (chapter 13): the command below prints `292 292 203 [('decisions', 140), ('none', 151), ('rejected', 1)]`. The program `counts.py` of the teammate of chapter 12 gives the same values in its lines 1, 3, 14 and 23.

````text
python3 -c "
import json, collections
L = lambda f: json.load(open('docs/decisions/%s.json' % f))[f]
D, R = L('deferred'), L('retirements')
reg = {e['id']: n for n in ['decisions', 'deferred', 'rejected', 'retirements'] for e in L(n)}
ret = {r['target']: r for r in R}
ids = [e['id'] for e in D]
def end(i):
    while reg.get(ret[i].get('replaced_by')) == 'deferred': i = ret[i]['replaced_by']
    return reg.get(ret[i].get('replaced_by'), 'none')
print(len(D), sum(i in ret for i in ids), sum(e['layer'] != 'meta' for e in D), sorted(collections.Counter(end(i) for i in ids).items()))
"
````

- **101 holes that the assigned files of chapters 2 to 10 reach, and 102 that no assigned file reaches** (chapter 13): `python3 reach.py . counts`, with the program `reach.py` that the last report of the teammate of chapter 12 quotes. The script of the lead for the review condition on holes gives the same two values.
- **33 judgment paragraphs, 11 that a notebook tests and 22 that no notebook tests** (chapter 13): the program below prints 33 judgment paragraphs, 12 declarations named in the first Markdown cells, of which 11 carry a judgment paragraph, and 22 paragraphs that no notebook tests.

````text
# Run at the root of the repository: python3 tested.py
import json, glob, re
names = set()
for f in sorted(glob.glob('notebooks/t0*/*.ipynb')):
    cell = [x for x in json.load(open(f))['cells'] if x['cell_type'] == 'markdown'][0]
    names |= set(n.rstrip('.') for n in re.findall(r'CrisisFramework\.[A-Za-z0-9_.]+', ''.join(cell['source'])))
judged = set()
paragraphs = 0
for f in glob.glob('CrisisFramework/**/*.lean', recursive=True):
    t = open(f, encoding='utf-8').read()
    paragraphs += t.count('보조 논증 판정:')
    for m in re.finditer(r'/--(.*?)-/\s*(?:(?:--[^\n]*|@\[[^\]]*\])\s*)*(?:theorem|def|abbrev|structure|inductive)\s+([A-Za-z0-9_.]+)', t, re.S):
        if '보조 논증 판정:' in m.group(1):
            judged.add(m.group(2).split('.')[-1])
tested = sorted(n for n in names if n.split('.')[-1] in judged)
print('judgment paragraphs', paragraphs, 'declarations with one', len(judged))
print('declarations named in first Markdown cells', len(names), 'of which with a judgment paragraph', len(tested))
print('paragraphs that no notebook tests', paragraphs - len(tested))
````

### Labels that remain unresolved

No label remains unresolved. The build of the main worktree at commit de83184 reports no undefined reference, no undefined citation and no label that is defined more than once.

- The teammate of chapter 9 reported eight references `\cref{decl:<full name>}` as unresolved in its worktree, the teammate of chapter 10 five and the teammate of chapter 12 thirteen. Chapters 2, 3, 5, 6 and 7 define these labels, and each reference resolves on this branch.
- The labels `ch:ai` and `ch:repro` resolve to the skeletons of the two appendices. Chapters 1, 2 and 12 say what the appendices hold, and those sentences have no support until another task writes the appendices.

## Lists of the lead

### Files written or changed

- papers/chapters/02-framework.tex to papers/chapters/12-holes.tex: each file arrived through the merge commit of its task, which the table "Chapter tasks" names. The lead merged eleven branches and failed none.
- papers/chapters/01-intro.tex and papers/chapters/13-conclusion.tex: the lead wrote both (commit ea31a0b).
- papers/chapters/01-intro.tex, 03-nodes.tex, 04-claims.tex, 05-collateral.tex, 06-hierarchy.tex, 07-currency.tex, 08-holders.tex, 09-tradefinance.tex, 10-sanctions.tex, 11-auxiliary.tex and 12-holes.tex: the lead changed them in the step "Harmonizing" (commit de83184), as the section "Harmonizing" lists. The step changed no line of chapter 2 and no line of chapter 13.
- papers/tasks/t07-paper-team-lead/REPORT.md: this report.
- `git diff --name-only e5e15d95385dd448d27ba044031a7d42f39a4c83 HEAD` prints the thirteen chapter files and this report, and no other path.
- The lead wrote its review scripts, the review packets and a copy of papers/ for a build test outside the repository, in the scratch directory of the session. The directories .lake/ and papers/build/ of the main worktree hold build output, and git does not track them.
- The lead removed the eleven worktrees under .worktrees/ after their teammates shut down. The eleven branches agent/t08-chapter-framework to agent/t18-chapter-holes stay on the git remote origin as their teammates pushed them.

### Checks run, with their results

- **Review of each chapter.** Each of the eleven chapters passed its first review, and the section of each task gives the result of each check. The lead ran every check of the section "How the lead reviews a chapter" on each chapter.
- **Lean build.** `lake build` in the main worktree ends with exit status 0 and reports 1067 jobs. The lead ran it before the first review, so that Lean could list the 8413 constants of the modules under CrisisFramework/, and again at commit de83184. The branch changes no Lean file.
- **Assignment.** `python3 scripts/chapters.py` at the root of the main worktree at commit de83184 exits with 0. It reports 153 files in scope, 153 assignment lines, 15 chapter files and no miss, ghost, duplicate or divergent line.
- **Build of the paper.** `latexmk -lualatex -interaction=nonstopmode -outdir=build main.tex` in papers/ of the main worktree at commit de83184 exits with 0, with Latexmk 4.88, LuaHBTeX 1.17.0 of TeX Live 2023 and biber 2.20. The log reports no undefined reference, no undefined citation, no label that is defined more than once, no TeX error and no missing character, and build/main.blg holds no warning and no error. The PDF has 733 pages. The font UnBatang of TeX Live supplies the Hangul of the thesis in chapter 1.
- **Build history on this branch.** The first run of latexmk after the lead wrote chapters 1 and 13 ended with exit status 12 and the message that LuaLaTeX needed too many passes, because latexmk stops after five passes and the auxiliary files were still changing. The next run ended with exit status 0. Three further passes of LuaLaTeX left the auxiliary files unchanged, so the document converges. The run after the step "Harmonizing" needed three passes and ended with exit status 0.
- **Build from an empty build directory.** The lead copied papers/ at commit de83184 to the scratch directory and ran the same command there. The first run ended with exit status 12: LuaLaTeX cannot write build/chapters/01-intro.aux before the directory build/chapters/ exists, and after latexmk continued, the five passes ran out. The second run ended with exit status 0 without a new pass. The log of the last pass reports no undefined reference and no undefined citation, and it holds one request of biblatex to run LaTeX again because page breaks changed. The teammates of chapters 10 and 11 report the same behavior. The cause lies in papers/main.tex and in the configuration of latexmk, which the lead may not change.
- **Warnings of the build.** The log reports 1348 overfull boxes and one float that is too large for its page by 13.3 points. Most overfull boxes come from full names of declarations in `\lean`, which do not hyphenate.
- **Statements after harmonizing.** A script compared each chapter before and after commit de83184: every LaTeX environment `definition` and `theorem`, every label and the head of each chapter file are identical.
- **Chapters 1 and 13.** The script of the lead reports no em dash, no word of the SPELLING block, no undefined label and no name in `\lean{...}` that is missing at commit C, and the first use of "hole" reads "definitional holes" in both chapters.
- **Counts.** The lead computed the counts of chapter 12 and the tested judgment paragraphs of chapter 11 again with its own scripts, and each value equals the value of the chapter.
- **Remote.** The lead compared the local head with `git ls-remote origin agent/t07-paper-team-lead` after each push. At commit de83184 the two were equal and the working tree was clean.

### What was not done, with the reason

- **No shared task list.** This session offers no tool that creates an agent team with a shared task list. The lead spawned each teammate with the Agent tool from the agent definition chapter-writer and kept the state of the eleven tasks in the table "Chapter tasks" of this report, which it committed after each merge. The lead marked no task completed in a task list, because no list exists.
- **The description of a task.** The message that the lead sent to each teammate opens with the sentence that step 1 prescribes, with the task ID and the full hash of C. The lead added five facts about the computer after that sentence: the path of the clone and the branch of the lead; that the final message of a turn is the report; that the teammate does not run lake or lean, because a linked worktree holds no directory .lake and a run would download Mathlib; that the shell aliases rm, cp and mv to their interactive forms; and that the lead reviews under the section "Review" of its instructions. The teammates therefore checked the names of declarations by reading the Lean sources, and the lead checked them with Lean.
- **Order of spawning.** The lead never ran more than five teammates at the same time. It spawned the teammate of the next task of the list after each merge and after the request to shut down, and the last four teammates reported while the lead reviewed earlier chapters. The lead removed five worktrees later than step 4 places the removal, because git removes a worktree cleanly only after its teammate has shut down, and the lead removed those worktrees once the teammates had confirmed the shutdown.
- **No second review.** No chapter failed a review, so the lead sent no failing item and recorded no task as failed. The remarks in the task sections name divergences that no condition of the section "Review" covers, and the lead left them for the decision session.
- **Appendices A and B.** No task of this team writes them. Chapters 1, 2 and 12 refer to them, and appendix B has to list the commands of the list "Numbers" above.
- **Front matter.** Rule 1.6 (7) (b) asks for a statement in the front matter that points to the section on AI tools. The front matter stands in papers/main.tex, which the lead may not change, so chapter 1 names the appendix in its plan and the front matter stays as it was.
- **papers/references.bib and the VOCAB block.** The lead added no bibliography entry and no row of the vocabulary. The lists above name the works and the terms for the decision session.
- **The build from an empty directory.** The lead did not repair the failure of the first run in an empty build directory, because the repair belongs in papers/main.tex or in a configuration file of latexmk.
- **Collisions of terms and overlaps of explanations.** The lead left the three collisions and the two overlaps that the section "Harmonizing" names.
- **Full verification.** The lead did not run `bash scripts/verify.sh`. The instructions name `python3 scripts/chapters.py` and latexmk as the checks of this task, and the branch changes no file outside papers/.
- **Rulings.** The lead wrote no ruling, no ledger entry and no minutes. The task sections and the lists above name each point that needs a ruling of the decision session.
