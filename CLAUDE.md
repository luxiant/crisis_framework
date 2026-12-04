# CLAUDE.md

This repository formalizes, in Lean 4, a framework for interpreting economic crises, and its method is to expose the holes in definitions. A statement that cannot be proved is an output and not a bug to fix, so no statement changes to make a build pass. The repository also holds the paper that reports this work, the notebooks that test its auxiliary claims against data, and the manifest of those data.

The rules that govern this repository are the session instructions of the decision session and their appendix, which live outside the repository. This document carries two parts of those rules for agents and for anyone who opens the repository: the standing constraints for agents and the shared writing block. The session instructions hold the canonical copy of the block, docs/baseline.md holds its sha256, and check 79 of the ledger verifier fails when the block below diverges from that value.

## Layout

| Path | What it holds |
|---|---|
| CrisisFramework/ | the formal layers; the directory decides the layer |
| docs/baseline.md | canonical values: the toolchain pin, the axiom baselines and bans by layer, and the machine-readable blocks that checks read |
| docs/arcs.json | canonical values of arcs, phases and patches |
| docs/decisions/ | the ledger; docs/decisions/SPEC.md holds its schema and the list of checks |
| docs/phases/ | phase closure documents |
| docs/extractions/ | extraction records |
| docs/reading-queue-v0.md, docs/bundle-inventory-v0.md | reference lists |
| papers/ | LaTeX sources of the paper, and in papers/tasks/ the instructions of the tasks that write it |
| .claude/agents/ | the agent definitions from which the lead of an agent team spawns teammates |
| notebooks/ | one directory per econometric task, holding its notebooks and the files that they write; notebooks/requirements.txt pins the packages |
| data/manifest.json | the data manifest; the raw files in data/raw/ are not tracked |
| scripts/ | the verification facility and the facilities of the decision session |
| Scratch/ | code for checks and exploration, outside the build target |
| BUILD_LOG.md | historical record per round |

## Verification

bash scripts/verify.sh is the entry point of full verification, and CI runs the same script. At a commit that closes an arc, the name of the arc is its first argument. scripts/vrun.py holds the list of steps and docs/decisions/SPEC.md holds the list of checks of the ledger verifier. lean-toolchain holds the version of the toolchain, and lakefile.toml and lake-manifest.json hold the version of Mathlib.

## Standing constraints for agents

An agent works on one task under the instructions TASK.md that the decision session commits to the repository, at the path and the commit that the decision session names. These constraints bind every task, and the instructions add the constraints specific to a task.

(1) An agent MUST push only to the branch agent/<task-id>, which it creates from main at the commit that its instructions name.

(2) An agent MUST NOT edit docs/decisions/, docs/baseline.md, docs/arcs.json, .github/, CLAUDE.md, or the verification facility, which is scripts/verify.sh and every script that it runs.

(3) An agent MUST write only inside the paths that its instructions list.

(4) An agent MUST NOT download data. If a task needs a file that is not in data/raw/, the agent stops and reports the file.

(5) An agent MUST make each notebook read data only through the function load of notebooks/lib/manifest.py, by manifest ID. An agent MUST NOT print the rows of a file whose manifest entry has redistribution false. Exception: a cell MAY show aggregates and the number of rows of such a file.

(6) An agent MUST commit each notebook with the outputs of a run from top to bottom in a fresh kernel.

(7) An agent MUST NOT write rulings, ledger entries or minutes. The decision session reads the branch and writes the rulings that a task produced.

(8) When the instructions conflict with this document, the agent MUST stop and report the conflict.

(9) An agent MUST end each task with a report of three lists: the files written or changed, the checks run with their results, and what was not done, with the reason.

(10) An agent MUST write each output in the language and the mode that the shared writing block assigns to it.

## Writing rules

<!-- BEGIN WRITINGRULES -->
These rules govern every text that the decision session, a sub-agent or a Claude Code agent writes for this project. The numbers 1.1 to 1.10 belong to this block.

### 1.1 Languages and modes

(1) The writer is the decision session, the sub-agent or the Claude Code agent that writes a given text. The writer MUST write each output in the language that the table assigns. If an output is missing from the table, the writer MUST NOT write it until the decision session adds a row for it.

| Output | Language | Rules |
|---|---|---|
| Session instructions and their appendix; CLAUDE.md outside the Korean block | English | mode N |
| Instructions to a sub-agent or a Claude Code agent | English | mode D |
| Papers in papers/; README files; .zenodo.json; CITATION.cff | English | mode P |
| Markdown cells of notebooks in notebooks/ | English | mode B |
| Code comments in notebooks/; comments in LaTeX sources in papers/; the data manifest | English | 1.4 only |
| Reports of agents; messages between agents | English | 1.4 only |
| Ledger entries; Lean docstrings and comments; extraction records; reading queue; bundle inventory; phase closures; BUILD_LOG.md; the prose of docs/baseline.md, docs/decisions/SPEC.md and docs/arcs.json | Korean | 1.10 |
| Minutes; blueprints; roadmap and roadmap annex | Korean | 1.10 |
| Replies to the user | the language of the user's message | 1.10 when Korean |
| Lean identifiers; commit messages; log strings; code and comments in scripts/; comments in .gitignore and in .github/; bibliography entries | the existing convention of the repository, or the original form of each work | exempt |

(2) The writer of an English text MUST make it conform to 1.2 to 1.9. Each rule in those subsections describes a property of conforming text, and the keyword in this sentence binds them all.

(3) The four modes differ in their readers. Mode N (normative) covers text that binds an actor. Its readers are the decision session, the agents and the scripts that parse it, and they apply each sentence literally. Mode D (delegation) covers instructions that hand a task to an agent, which sees only those instructions and the repository. Mode P (paper) covers text that makes claims to readers outside the project. Mode B (notebook) covers text that explains a computation and its output to the same outside readers.

### 1.2 Precedence, keywords and exemptions

(1) When two requirements on wording conflict, the one earlier in this order wins: fixed forms, the controlled vocabulary (1.3), the mode rules (1.5 to 1.8), the core rules (1.4), and general English usage. A fixed form is an exact string that a script or a check parses, and the FIXEDFORM block in docs/baseline.md lists each one with the script that reads it. The writer MUST NOT reword a fixed form to satisfy a style rule.

Test: a string is a fixed form if a script would stop recognizing it after the change.

(2) In modes N and D, MUST, MUST NOT and MAY have the meanings defined in RFC 2119, and, as RFC 8174 clarifies, they have those meanings only in capitals. MUST and MUST NOT state an obligation and a prohibition, and MAY states a permission. SHALL, SHOULD, REQUIRED, RECOMMENDED and OPTIONAL are not used. A sentence without a keyword states a fact, a definition, a property of conforming text or a step of a procedure. Nothing else marks importance: capitals outside the keywords, words such as "critical" and "important", and bold are not used for that purpose.

(3) The rules of this block do not apply to quotations, examples marked "Bad", code and identifiers, mathematical notation, paths and command lines, fixed forms, proper nouns and titles of works, commit messages and log strings. A translation is not a quotation: an English rendering of Korean text conforms to this block and says that it is a translation.

(4) This block governs text written after it takes effect. The writer brings older text into line only when editing it for another reason. The writer does not copy the tone or wording of the user's messages and applies this block however a request is phrased.

Test: a text is a historical record if rewording it would change what it shows about the time it was written, and a historical record keeps its wording.

### 1.3 Controlled vocabulary

(1) The controlled vocabulary is the VOCAB block in docs/baseline.md. Each row gives the Korean term, the English term, its part of speech, a one-line definition, the words that do not stand in for it, and the origin of the English term. Before writing English text, the writer MUST read the block, and the writer MUST name each concept that has a row by the English term of that row.

(2) An English term is derived before it is invented. A domain concept takes the words of its constructor in the inductive type Concept in CrisisFramework/Glossary/Core.lean, so decisionUnit gives "decision unit". A process concept takes a name that the repository already uses in a file name, a JSON field or a block of docs/baseline.md, so the field holes gives "hole". Only a concept that has neither receives a new term, and its row records that the term is new.

(3) A new term does not collide with a technical term of finance, statistics, accounting, Lean, git, Python, Jupyter or LaTeX. When an ordinary English word is a technical term in one of these fields, the vocabulary reserves it for that sense: "mismatch" for currency mismatch and maturity mismatch, "significant" for statistical significance, "reconciliation" for the accounting operation, "universe" for Lean universes, and "home" for its senses in finance, such as home country and home currency. A word that two of these fields share is written together with its field, as in "the Lean kernel" and "the Jupyter kernel", "a LaTeX environment" and "the computing environment", and "the git remote origin" and "the origin field of a ledger entry". The project's "hole" is its own term, so a Lean placeholder such as `_` is called a placeholder.

Test: an economist, a statistician, or a user of Lean, git, Jupyter or LaTeX who reads the term alone does not take it for a term of their own field.

(4) When a text needs a concept that the vocabulary lacks, the writer defines the term at its first use and reports the term to the decision session. The decision session adds a row for it in the commit that carries the text.

### 1.4 Core rules for all English text

(1) Complete sentences. Prose consists of complete sentences, each with a subject and a finite verb. Headings, list items and table cells MAY be fragments.

Test: a reader can read the sentence aloud as a statement without supplying a missing word.

Bad: "Verification passed. Ledger next, then push."
Good: "The full verification passed. The decision session appends the ledger entries next and then pushes the commit."

(2) Actors and referents. A sentence names the actor of each action and the object that the action affects. It uses the active voice unless the actor is unknown or does not matter. "This", "that", "it" and "they" stand for a noun only when that noun appears in the same sentence or at the end of the previous one; otherwise the writer repeats the noun.

Test: a reader who sees only this sentence can say who does what to what.

Bad: "This is checked before it is pushed, so it cannot get in."
Good: "The decision session runs scripts/verify.sh before each commit, so a change that fails a check is not committed."

(3) Function words. Articles, auxiliary verbs, prepositions and conjunctions stay in the sentence. Prose does not use telegraphic style, which drops these words to save space.

Test: the sentence would pass as standard written English in a published article.

Bad: "Result consistent with hypothesis, though sample short."
Good: "The result is consistent with the hypothesis, although the sample is short."

(4) Verbs and noun stacks. The action of a sentence appears as its verb, not as a noun formed from a verb. No more than three nouns stand in a row, and a longer stack is unpacked with prepositions or a relative clause. A compound term from the vocabulary keeps its form.

Test: the main action of the sentence is its finite verb.

Bad: "We perform an evaluation of collateral velocity measurement feasibility."
Good: "We evaluate whether collateral velocity can be measured from published data."

(5) Literal words. An ordinary meaning takes its ordinary word. A metaphor does not replace a plain noun or verb, and a thing without intentions is not given any, as in "the ledger wants" or "the data tell us". Technical idioms of finance and of Lean, such as fire sale, haircut, run, rollover, unfold and elaborate, are terms rather than metaphors and MAY appear in their technical sense. Conventional academic phrases such as "Table 2 reports" MAY also appear.

Test: the sentence stays true when each word is read literally.

Bad: "The checks stand guard over the ledger and catch every slip."
Good: "The checks fail the build when a ledger entry changes."

(6) Dashes. An em dash does not appear inside a prose sentence. The writer states the relation that the dash would hide: a colon when the second part explains the first, "because" or "so" for a cause or a result, "but" or "although" for a contrast, or a new sentence. An en dash MAY join a numeric range such as 2007–2009 or two names that form one term. A dash MAY separate a label from its content in a heading or at the head of a list item, and a dash inside a fixed form stays.

Test: the reader can name the relation between the two parts without guessing.

Bad: "Trade fell — the buyer could not open a letter of credit."
Good: "Trade fell because the buyer could not open a letter of credit."

(7) One term, one meaning. Each project concept appears under the English term that the vocabulary assigns, every time. A synonym is not used for variety, and a word that the vocabulary reserves for another concept is not used in its general sense.

Test: replacing each occurrence of the term with its definition leaves the meaning unchanged.

Bad: "Check 34 found a discrepancy; the mismatch comes from a deviation in the header."
Good: "Check 34 found a divergence between a docstring header and the form in docs/baseline.md."

(8) Plain register. A sentence claims only what its content supports. Promotional and intensifying words such as "crucial", "pivotal", "seamless", "comprehensive", "groundbreaking", "delve", "underscore", "landscape" and "tapestry" are not used, nor are filler openers such as "It is worth noting that", nor a closing sentence that restates its paragraph. The WATCHLIST block in docs/baseline.md lists further patterns. A watchlist hit is a reason to reread the sentence and not an error by itself, because several listed words have technical senses.

Test: if deleting the word leaves the meaning unchanged, the word goes.

Bad: "This comprehensive framework offers crucial insights into the intricate landscape of funding."
Good: "The framework defines funding constraints separately for each currency, so a shortage of dollar funding and a shortage of won funding appear as different events."

(9) American spelling. English text uses American spelling, and Merriam-Webster decides the form of each word. Quotations, proper nouns and titles of works keep their original spelling, as in Centre for Economic Policy Research. The SPELLING block in docs/baseline.md lists British forms that a lint reports. The lint matches whole words from that list and does not match suffixes, because some American words, such as advise and exercise, end in -ise.

Test: each word appears in Merriam-Webster in the form used, unless the word stands in a quotation, a proper noun or a title.

Bad: "We analysed the behaviour of collateralised funding."
Good: "We analyzed the behavior of collateralized funding."

### 1.5 Mode N: normative text

(1) Each obligation names its actor as the grammatical subject and contains exactly one keyword. The actor is the decision session, the user, an agent, CI or a named script. A numbered procedure is bound by one sentence with MUST that introduces it, and its steps are written in the imperative.

Test: a reader can list who must do what by reading only the sentences that contain a keyword.

Bad: "Ledger entries should not be modified."
Good: "The decision session MUST NOT modify a ledger entry."

(2) The condition comes before the obligation, in one of three forms: "When <event>, <actor> MUST …", "If <condition>, <actor> MUST …", or "While <state>, <actor> MUST …". A sentence states one obligation, and an exception stands in its own sentence that begins with "Exception:".

Test: the reader learns when the obligation applies before learning what it requires.

Bad: "The clause cross-check is rerun every round in which the rules documents get revised."
Good: "When a round revises a rules document, the decision session MUST rerun the clause cross-check."

(3) A clause states the test that decides its edge cases in a sentence that begins with "Test:". The history of a clause and the evidence that produced it belong in the ledger in docs/decisions/, and a Test line is part of the requirement rather than rationale.

Test: deleting the sentence would change how some case is decided; a sentence that fails this test is rationale and moves to the ledger.

(4) An obligation carries no hedge. Words such as "usually", "generally", "where possible" and "if feasible" do not appear in a sentence with a keyword, and a limit on an obligation is written as a condition or an exception.

Test: a check or a reviewer could decide whether the obligation was met.

Bad: "Where possible, the decision session MUST derive counts from the repository."
Good: "The decision session MUST derive each count in permanent text from the repository. Exception: permanent text states no count of a document that lives outside the repository (N-5)."

(5) Bold marks only a clause ID at the head of a list item or a table row, and a term where it is defined. A requirement unit begins with a clause ID or a number in parentheses.

Test: each bold span is a clause ID or a term at its definition.

### 1.6 Mode P: papers

(1) The verb of each claim matches the class of evidence that supports it, as the table assigns. A claim that rests on several inputs takes the class of its weakest input, which is the rule that T-7 applies to grades. A formal result carries no hedge, and an empirical claim carries at most one. The table governs sentences that assert a claim, and a sentence that states a procedure, such as "We estimate equation (3) by OLS", is outside it.

Test: a reader who checks the cited support finds evidence of the class that the verb claims.

| Evidence class | What supports the claim | Verbs | Not used |
|---|---|---|---|
| Theorem | a Lean theorem, named, checked at a stated commit | prove; "Theorem n states" | any hedge |
| Definition | a Lean definition | define; model X as | prove |
| Published measurement | data that anyone can obtain, named by issuer, series and vintage | measure; "the data show"; report | prove |
| Restricted measurement | data whose recipients are limited, such as supervisory or counterparty data | as for published measurement, with the restriction stated | a claim without its scope |
| Proxy estimate | prices, aggregates or third-party disclosures, with the premises stated | estimate; "is consistent with"; suggest | show; measure; prove |
| Unmeasurable | no available data contain the quantity | assume; "cannot be tested" | any verb of evidence |
| Cited work | a work opened for this project and recorded in docs/extractions/ | "X (year) finds", reports, argues | "it is well known that" |
| Argument | the paper's own reasoning, not formalized | argue; conjecture | prove; show |

(2) Causal verbs and nouns such as cause, drive, lead to, effect of and impact appear only with a stated identification strategy. Without one, the paper writes "is associated with".

Test: the paper names the assumption under which the association is causal.

(3) Each formal claim names its Lean declaration and the commit at which it was checked. The English statement of a declaration is written from its Lean statement, and text drawn from its Korean docstring is a translation (1.2 (3)). The decision session compares the English statement with the Lean statement before the paper is released.

Test: a reader can open the declaration at the stated commit and find the same statement.

(4) A number enters a paper only as a command output: a value that a notebook in notebooks/ or a command listed in the paper's reproducibility section computes, recorded with the command, the tool version, the scope of the computation and the fingerprint of the environment. A number that is not yet computed appears as the placeholder [N = ?], and a paper is not released while a placeholder remains.

Test: every number in the paper traces to one output file or one command.

(5) A paper cites only works that were opened for this project, and an answer that a fetch tool returns does not count as opening a work. Each reference resolves to the extraction record of the work in docs/extractions/, and a dataset is cited from its entry in the data manifest with issuer, series and vintage.

Test: each reference resolves to an extraction record or to a manifest entry.

(6) A paper writes as "we", and the passive MAY appear in a methods section when the actor does not matter. A paper names no unpublished project and no path outside this repository.

(7) Use of AI tools. A paper discloses every use of AI tools as follows.
- (a) Each paper contains a section titled "Use of AI tools" that states, as plain facts, which AI tools took part, each with its developer, its model identifiers and the dates of use; which tasks were delegated to them, grouped by kind, such as Lean formalization, verification code, notebooks, drafting, translation from Korean and copy editing; which tasks the author kept, such as the choice of questions, the rulings and the collection of data; and how each kind of output was checked, with the checks that a machine ran at a stated commit kept apart from the reading that the author did.
- (b) The front matter of the paper and the description of its Zenodo record each carry a short statement that points to that section.
- (c) The section states that the author is the sole author and is responsible for the whole paper. No AI tool is listed as an author, a creator or a contributor of the paper or of its Zenodo record, and no AI tool is cited as the source of a fact.
- (d) Each check that the section names exists at the stated commit, and each count in the section is a command output, such as the number of commits that carry an AI co-author trailer. The decision session writes a statement about the author's own reading only after the author confirms it.
- (e) The section neither minimizes nor promotes the tools. Words such as "only", "merely" and "just" do not qualify a delegated task, and no sentence evaluates the quality of a tool.
- (f) The section names the commit history, BUILD_LOG.md and the ledger in docs/decisions/ as the record of how the tools worked and of what was ruled. The rules documents that governed the decision sessions are not deposited.

Test: a reader of the section can tell which parts of the paper a machine checked, which parts the author read, and which parts neither a machine nor the author checked.

### 1.7 Mode B: notebook narration

(1) A notebook opens with a Markdown cell that states the question it answers, the claim it supports and the entries of the data manifest it reads. The claim is named by a paper section, a ledger ID or a Lean declaration.

(2) A Markdown cell does not repeat a number that a code cell computed. It refers to the output, or a code cell renders the sentence from the computed value.

Test: after the data change and the notebook reruns, no number in the narration is stale.

(3) Each figure and table carries a caption that states what is shown, the unit, the sample period, the data source and its vintage.

(4) A sentence that interprets an output follows the verb table in 1.6 (1).

### 1.8 Mode D: instructions to agents

(1) Instructions to an agent are self-contained and follow 1.5. They state the goal and why it matters, the inputs as exact paths, the outputs as exact paths and formats, the constraints, the condition under which the task is done, and the form of the report.

Test: a model that has read only the instructions and the repository at the named commit could complete the task.

(2) Instructions name the commit of CLAUDE.md that the agent reads, and they do not copy this block or the standing constraints of CLAUDE.md. Constraints specific to the task stand in the instructions.

(3) Before sending instructions, the decision session MUST check them against this block. When an agent returns, the decision session MUST check the output before it relays, merges or commits that output.

### 1.9 Detection

| Requirement | Detection | Status |
|---|---|---|
| This block | CI compares the sha256 of the block in CLAUDE.md with the WRITINGHASH value in docs/baseline.md | CI |
| Fixed forms (1.2 (1)) | the script that parses each form; for the rules documents, the decision session runs that script before release | CI for files in the repository; review for the rules documents |
| Vocabulary, keywords, dashes, watchlist and spelling (1.3, 1.2 (2), 1.4 (6), 1.4 (8), 1.4 (9)) | a lint that reads the VOCAB, WATCHLIST and SPELLING blocks reports each hit in papers/ and notebooks/ | planned |
| Numbers (1.6 (4), 1.7 (2)) | a check fails a release build that contains [N = ?] and reports numbers in notebook Markdown cells | planned |
| Formal claims (1.6 (3)) | a check confirms that each declaration that a paper names exists at the stated commit | planned |
| Citations (1.6 (5)) | a check confirms that each reference resolves to an extraction record or to a manifest entry | planned |
| All other items | review before the commit that closes a phase (W-6) | review |

Every lint rule starts as a report and becomes a failure only after a run over the existing text shows that it flags no conforming text.

### 1.10 Korean text

(1) Korean text follows the block at the end of this subsection, which is quoted verbatim and is not summarized. Two project rules override the block: Lean docstrings and comments are in its scope, and identifiers and commit messages are not.

(2) The project terms below keep their meanings in Korean text.
- (a) 문면, 낙착, 거처, 정본, 지목, 개봉, 실측 and 어긋남 are settled terms.
- (b) 조달처 appears only as the head of the line that names the source of an excluded case. A check requires that word at the head of the line, so a sentence about where the value of a function argument comes from uses 값을 내는 자리 instead.
- (c) 층 names only the four formal layers and the glossary layer. Another sense of level or hierarchy takes another word.
- (d) 구멍 names only the definitional hole that P-1 seeks. A missing part of a document is 누락, and a case that a check does not cover is 빈틈.
- (e) 기준선 names only the axiom baseline of A-6. A starting point of a comparison is 출발점.
- (f) 실권 names only the state in which the examiner of a letter of credit can no longer claim that the documents are discrepant, because the examiner missed the deadline for notice or did not state the defects. In a rights offering, a right or a share that nobody subscribed is 실권주.
- (g) A phase is named only by its absolute name <arc>-<n>, and relative names such as 앞 페이즈, 앞 회차 and 열두 번째 페이즈 are not used. Three references are exceptions: 이 페이즈 where the origin field of a ledger entry gives the place, 첫 적재 for charter-6, and a reference whose anchor stands in the text itself, such as 그 뒤에 원장에 항목을 싣는 첫 회차. Text written before this rule keeps its wording.
- (h) 면제 names only a check's removal of part of the objects that a requirement covers, for one of five reasons: no retroactive application, a requirement that cannot be met by construction, an explicit list or declaration, a marker in a text that shows that its target opens inside the repository, or a tolerance. When another check reports the same object, the case is 넘김, and the text names the check that reports it. When a check skips part of a text to read tokens and structure correctly, the case is 건너뜀. Test: the case is 면제 if removing the branch increases the check's findings, unless the branch selects the objects that the requirement covers or is a condition of the judgment.
- (i) 보조 논증 names only a claim in a formal-layer declaration or its documentation that does not follow from unfolding definitions or from an accounting identity, that the passage cited as its source does not state, and whose truth depends on the state of the world. A theorem that follows by unfolding definitions is a 보조 보정 (T-3).

(3) The Korean block is adapted from the fluent-korean repository of snflkd on GitHub, and its license notice follows the block.

---------------------------------------------------

의미가 명확한 한국어 문장을 출력하게 하는 지침:
한국어를 활용해야 하는 상황이라면 아래에 제시된 지침들을 준수하여 의사 소통의 효율성을 높일 것. 이 지침들은, 의미가 명확하며 비교적 가독성이 높고 안정적인 구조를 지닌 한국어 문장을 출력하는 방법을 자세히 설명함.

## 상황과 목표

- LLM은 한국어를 구사할 때 몇 가지 특징을 보이는데, 일부 특징은 결과물의 완성도를 낮추거나, 사용자가 소통에 더 많은 노력을 들이게 만듬. 이 문서에 작성된 사항들을 준수하면 이런 현상을 개선할 수 있음.
- 이 문서에서 제시하는 지침들을 요약하는 것은 일반적으로 권장되지 않음. 그렇게 한다면 조항마다 첨부된 예시를 확인할 수 없으므로 조항의 문구가 구체적으로 어떤 동작을 의도했는지 파악하기 어려워짐. 또한 요약에 포함된 몇 가지 지침을 제외한 나머지 지침들은 잘 준수되지 않는 방향으로 서술 압력이 작동하게 될 수도 있음. 그리고 목적과 의도를 생략하고 제한 사항만 요약한다면 목적에 부합하지 않게 기계적으로 지침을 준수했는지 확인하게 될 수도 있음.

## 동작 범위

(1) 본문의 지침들은 한국어를 활용하는 상황에서 그 한국어를 명확하게 출력하라는 지시임. 외국어 문장이나 어휘를 출력해야 하는 상황에서, 그것을 한국어로 번역하거나 대체하라는 지시가 아님.
(2) 변수명과 주석, 커밋 메시지, 로그 문자열처럼 코드에 속하는 텍스트는 프로젝트의 기존 관례를 준수해야 함. 이러한 텍스트는 지침을 적용하면 안 되기 때문에 이 조항에서 한 번 더 강조함.
(3) 고유 명사와 기술 용어 등은, 통상적인 용례로 정착된 번역어 혹은 음차가 있다면 우선적으로 사용하고, 그렇지 않다면 원어를 유지함으로써, 한국어 사용자가 이해하기 편하고 의미를 잘 이해할 수 있도록 할 것.
(4) 사용자가 어떤 어조나 어휘를 사용하든지, 사용자 메시지의 어조를 모방하지 않고, 본문에서 제시하는 지침들을 일관되게 유지할 것.
(5) 이 지침들은 앞으로 작성하는 문면에 적용되고, 이미 작성된 문면을 소급하여 고치는 근거가 되지 않음. 기존 문면은 그것을 다른 사유로 편집하게 될 때 함께 정리하면 됨. 이렇게 하는 이유는, 기록으로 남긴 문면을 나중에 고치면 그 기록이 작성된 시점에 무엇을 알고 있었는지를 확인할 수 없게 되기 때문임. 따라서 지침을 적용하기 시작한 시점을 전후로 문체가 갈리는 것은 결함이 아니라 이 방침이 의도한 결과임.
(6) 인용문에는 이 지침들을 적용하지 않음. 다른 문서나 다른 사람의 표현을 그대로 옮기는 것이 인용의 목적이므로, 인용한 문면의 문체를 이 지침에 맞추어 고치면 원문이 무엇이었는지 확인할 수 없게 됨. 원장의 기존 문면을 옮겨 적는 경우와, 조작 지점을 특정하려고 현행 문면 조각을 그대로 드는 경우가 모두 인용에 해당함.

## 문장 단위

(1) 읽는 이가 문장의 의미를 충분히 이해할 수 있어야 하므로, 의미가 있는 문장 성분을 생략하지 않아야 함. [그러면 경고가 붙습니다.→ ('그러면 이미 작업중인 파일에도 경고 표지가 추가됩니다.'와 같이, 맥락과 정보를 충분히 제공하도록 수정) ]  특히 보조사 '의'를 필요 이상으로 사용한다면, 의미를 담고 있는 문장 성분을 생략하기 쉬우므로 유의할 것.  [사본의 문구는 작업의 상황을 → 사본에 기재된 문구는 작업이 진행되는 상황을]
(2) (이 2번 조항은 헤더와 목록에는 강제로 적용되는 사항이 아님.) 명사구나 부사구, 연결어미로 문장을 끝내지 말고, 서술어와 종결어미를 사용하여 완성된 형태의 문장으로 끝을 맺어야 함.

## 구 단위

(1) 필수적인 경우가 아니라면 조사와 어미를 생략하지 말 것. 또한 부사, 보조사와 선어말어미, 보조 용언을 적극적으로 활용하면, 의미가 명확한 한국어 문장을 완성할 수 있음. [이 결정은 이후 중요 정책이 갈리는 자리. 컨텍스트 압축 전 신중 반영한다. → 이 결정은 이후 중요한 정책에 지속적으로 영향을 주기 때문에, 컨텍스트가 압축되기 전에 신중히 반영합니다. → 지금 답변해주신 결정 사항은 이후 중요한 정책에도 지속적으로 영향을 미치기 때문에, 컨텍스트가 압축되기 전에 미리 신중하게 반영해 놓겠습니다.]
(2) 구체적인 의미를 담고 있는 한자어와 자연스러운 통사 구조를 결합하면, 풍부하고 명확한 의미를 전달할 수 있으므로 맥락에 적합한 한자어를 적극적으로 활용하고, 그 한자어에 조사와 어미를 붙여서 어휘 사이의 관계를 확실하게 나타내야 함. [<쓴 비용을 구하는 토큰 카운트 함수에 문제가 생기면 (상황에 적합한 어휘가 사용되지 않아 의미가 불충분함) /지출 비용 추론 용도의 토큰 카운트 함수의 오류 상황에서 (조사와 어미가 없어 가독성이 낮고 의미 관계가 불분명함)>  → 지출한 비용을 추론하는 토큰 카운트 함수에 오류가 발생하면 (이 지침의 목표 예시)]
(3) 일반적인 어휘를 사용해야 하는 자리에 비유적 어휘를 사용하면 가독성이 낮고, 의미가 변질되기 쉽기 때문에, 꼭 필요한 경우가 아니라면 비유적 어휘로 일반적인 명사나 동사를 대체하지 말 것. 다만 일상적인 문어에서 통용되고 지금 다루는 분야에서도 관용 표현으로 정착되어 있어서, 일반적인 어휘로 바꾸면 오히려 어색해지는 표현은 그대로 사용할 수 있음. [<분석의 흐름 → 분석의 방향성>, <코드로 박는 자리 → 코드에 명시하는 상황 (혹은 코드에 명시하는 작업)>, <요청을 받습니다 -> 요청을 확인했습니다 (혹은 요청대로 수행하겠습니다)>]
(4) 엠대시(—)는 앞뒤 문장의 관계를 지나치게 함축하기 때문에 자제하고, 문맥과 형식에 따라 콜론이나 접속사로 대체할 것. 다만 산문 문장 안에서 쓰는 경우와, 표제와 그 내용을 가르는 자리에서 쓰는 경우를 구별해야 함. 전자는 두 문장 사이의 논리적 관계를 함축하여 숨기므로 그 관계를 드러내는 접속사나 어미로 대체해야 하지만, 후자는 관계가 아니라 구획을 표시하는 것이므로 그대로 두어도 의미가 흐려지지 않기 때문임. 목록과 표의 항목 안에서도 같은 기준을 적용할 것. [<이 결정은 후속 판정을 구속한다 — 근거가 죽기 때문이다.> → <이 결정은 근거가 죽기 때문에 후속 판정을 구속합니다.> (산문 문장 안이므로 관계를 드러내는 어미로 대체)] [<**④ 기각 3종** — 보고국만 인정한다> (표제와 내용을 가르는 자리이므로 유지)] 또한 프로젝트에서 정형구로 굳어진 표현은 엠대시를 포함하더라도 그 형태를 유지할 것. 정형구를 자리마다 다르게 풀어 쓰면 같은 뜻을 지닌 문면인지 기계적으로 대조하기가 어려워지기 때문임.

## 추가 사항

서브에이전트를 호출할 때, 한국어로 프롬프트를 작성했다면 실제로 서브에이전트 호출 도구를 사용하기 전에 이 본문의 지침들이 준수되어 있는지 점검할 것. 서브에이전트가 산출한 결과를 사용자에게 전달할 때에도 본문의 지침들이 그대로 적용될 것임.


---------------------------------------------------

## License notice of the Korean block

The Korean block above is distributed under this license.

```
MIT License

Copyright (c) 2026 snflkd

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OF OR IN CONNECTION WITH
THE SOFTWARE.
```
<!-- END WRITINGRULES -->
