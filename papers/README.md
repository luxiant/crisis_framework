# papers

This directory holds the LaTeX sources of the paper that reports the formalization in CrisisFramework/. The writing rules of CLAUDE.md apply to every file here, in mode P, and the comments in the LaTeX sources follow rule 1.4 of those rules.

## Layout

papers/main.tex holds the preamble and includes each chapter file of papers/chapters/ in the order of the paper. Each chapter is a separate file named `<number>-<name>.tex`, and each appendix is a separate file named `<letter>-<name>.tex`. Appendix C, in papers/chapters/C-catalog.tex, lists the definitions that the chapters explain without stating them. papers/references.bib holds the bibliography. papers/tasks/ holds one directory for each task that writes a part of the paper, and that directory holds the instructions TASK.md of the task.

## Assigned chapters

Each tracked Lean file of CrisisFramework/, each notebook task directory of notebooks/ and the data manifest has exactly one assigned chapter: the chapter or appendix whose file names it in an assignment line of the form `% assigned: <path>` at its head. The assigned chapter explains the declarations or the outputs of that file, and another chapter refers to them with `\cref` and does not explain them again. The command `python3 scripts/chapters.py` checks that each such file has exactly one assignment line and that main.tex includes each chapter file once.

## Labels

A chapter carries the label `ch:<name>`, where `<name>` is the part of its file name after the hyphen. A section carries `sec:<name>:<section>`. The statement of a Lean declaration carries `decl:<full name of the declaration>`, and only the assigned chapter of the file that holds the declaration defines that label. When the chapter explains a definition without stating it, the entry of the definition in appendix C carries the label instead, so `\cref{decl:<full name>}` prints that entry. The command `\lean{<full name>}` typesets the name of a declaration, and the LaTeX environment `leancode` typesets Lean source.

## What the paper reports

The paper reports a formalization whose method is to expose definitional holes. A definitional hole is a point where formalization stops because a needed definition does not exist, and the ledger in docs/decisions/ records each hole as a deferred item. A statement that cannot be proved is an output of the formalization and not an error, so the paper reports such a statement together with the hole that blocks it.

The formalization reaches its end when each item of CQ-fin has a definition of what it stands on. CQ-fin is the set of competency questions that CrisisFramework/Observation/CompetencyQuestion.lean states as declarations of the observation layer, and an item that stays in the definition gap is itself a hole.

The formalization starts from a foundational thesis that the project wrote in Korean:

> 위기는 상환 실패 가능성에 대한 평가가 바뀌어 제약이 조일 때 발생한다. 네트워크를 타고 전파되는 것은 손실이 아니라 담보 가용성과 그에 따른 부채수용력이다. 실제 상환 실패는 위계 하단에서 일어나며, 상단의 노드는 디폴트하지 않고 조정한다.

In our translation, the thesis reads: "A crisis occurs when the assessment of the possibility of repayment failure changes and constraints tighten. What propagates through the network is not losses but the availability of collateral and the debt capacity that depends on it. Actual repayment failures occur at the bottom of the hierarchy, and the nodes at the top do not default but adjust." The ledger entries whose statements name the thesis, as 초석 명제, record how the formalization treats each of its clauses.

## Writing a chapter

### Structure

Each of chapters 2 to 12 explains the files of its assignment lines. A chapter opens, before its first section, with paragraphs that state the question that the chapter answers, name the items of CQ-fin that its files define or answer, and give the order of its sections. The sections group the assigned files by concept, so that one section treats a file of the definition layer together with the files of the accounting layer and the observation layer that build on the same concept. A section names the informal concept and cites the works that it comes from, states the declarations, says what the stated theorems establish, and describes how the observation layer maps the concept to data. A chapter does not retell the argument, the data, the history or the examples of a cited work: it names the mechanism or the case in one sentence and cites the work. The last section of a chapter lists the holes of its assigned files. Chapter 1 introduces the paper, chapter 13 concludes it, and both refer to the other chapters instead of explaining their files. The comment lines at the head of a chapter file, its assignment lines, its `\chapter` title and its label stay as the skeleton set them.

### Material

The Lean declarations of the assigned files and their docstrings are the main material of a chapter. The docstrings are written in Korean, and the HEADING block of docs/baseline.md lists the headings of their paragraphs together with the rule that requires each heading. The marker `-- DD:<ID>` before a declaration names the ledger entry that produced the declaration, and a rule ID such as T-3 belongs to the entry of docs/decisions/decisions.json whose field `names` contains it. A docstring cites an extraction record of docs/extractions/ by its number, as in E-04 §2, and the section number in such a citation belongs to the extraction record and not to the work. The phase closures in docs/phases/ and BUILD_LOG.md describe what each phase did. A chapter names no document outside this repository and no project other than this one.

### Declarations

A chapter states a structure, an inductive type or a definition in the LaTeX environment `definition` and a theorem in the LaTeX environment `theorem`, and the two LaTeX environments share one counter in each chapter. The optional argument of the LaTeX environment names the declaration with `\lean{<full name>}`, and the label `decl:<full name>` follows the opening line:

    \begin{theorem}[\lean{CrisisFramework.Accounting.exists_upperAdjustsLowerFails}]
    \label{decl:CrisisFramework.Accounting.exists_upperAdjustsLowerFails}
    ...
    \end{theorem}

One LaTeX environment may state several theorems of one file that share their hypotheses, and it then carries one label for each declaration. One LaTeX environment `definition` may also state several declarations of one file that the chapter reads together, such as several values of one structure or a type together with the functions on it, if its statement names each declaration, and it then carries one label for each declaration. The English statement in a LaTeX environment is written from the Lean statement and not from the docstring. A sentence that renders a Korean docstring or a Korean ledger entry in English says that the rendering is our translation. A chapter may copy a short excerpt of Lean code into the LaTeX environment `leancode`. The command `\leancommit` prints the commit at which CI checked every declaration that the paper names. Chapter 2 states that commit once, and the other chapters do not repeat it.

A chapter states each theorem that the T-3 classification of its docstring calls a contribution (기여) and each structure, inductive type and definition that the type of such a theorem uses, as Lean lists the constants of that type. Appendix C lists, one line for each, the other definitions that a chapter explains, and the chapter explains each of them in at most one sentence. A chapter does not name a theorem that the T-3 classification calls an auxiliary lemma. When the docstring of a stated definition gives an excluded case, the chapter reports that case in one sentence, which names the case and cites the work that the docstring cites for it. The docstrings record the rejected alternative definitions, chapter 2 says so once, and the other chapters do not report them. When a docstring carries a judgment paragraph, the chapter names the auxiliary claim and its grade and refers to `\cref{ch:auxiliary}` for its measurement. A chapter states only declarations of its own assigned files. It refers to a declaration of another chapter with `\cref{decl:<full name>}` when the conventions of this section make that chapter state the declaration, and otherwise with `\lean{<full name>}` and a `\cref{ch:<name>}` to that chapter.

### Holes

The holes of an assigned file are the deferred items of docs/decisions/deferred.json whose field `layer` is not `meta` and which a docstring of the file names, together with the deferred items of the same layers whose field `related` names a ledger entry that a marker `-- DD:<ID>` of the file names. The last section of a chapter lists each hole of its assigned files by its ledger ID, with the definition that is missing and, in one clause, how the ledger ended the hole or the trigger that reopens it. The fields `reason` and `replaced_by` of the retirement in docs/decisions/retirements.json whose field `target` names the hole give how the ledger ended it, and the deferred item gives the reopen trigger of a hole that no retirement names. Chapter 12 explains the method of holes, the registers of the ledger and the counts of holes across the arcs of docs/arcs.json, and it lists the holes that no assigned file reaches in the same form.

### Citations, numbers and references

A chapter cites a work with `\textcite{<key>}` or `\parencite{<key>}` and a dataset with the key of its `@dataset` entry. The works that the extraction record E-<n> opened are the entries of papers/references.bib whose field `extraction` contains E-<n>. A chapter cites no work that lacks an entry, and an agent that needs such a work reports it. A number enters a chapter only as a command output: an executed output of a notebook in notebooks/, or the output of a command run on the repository at the commit that the task names. A number in this sense is a count, an amount, a share or another value that the ledger, the formalization or data give, and the year of a work, an identifier such as CQ-fin-3 or E-04, and the number of a chapter, a section or a rule are not numbers in this sense. A number that no output gives yet appears as `[N = ?]`. The report of a task lists each number with the notebook output or the command that gives it, so that appendix B can list the command. A chapter refers to a chapter with `\cref{ch:<name>}`, to a section with `\cref{sec:<name>:<section>}` and to a declaration with `\cref{decl:<full name>}`. A label is defined only in its assigned chapter, so a reference to a declaration of another chapter resolves once that chapter states the declaration.

### Language

A chapter follows mode P of the writing rules in CLAUDE.md and names each concept by the English term of the VOCAB block of docs/baseline.md. The first use of "hole" in each chapter reads "definitional hole". The verb of each claim matches its class of evidence as rule 1.6 (1) of those rules assigns it, so a chapter uses the verb prove only for a Lean theorem and the verb define for a Lean definition, and it writes about an auxiliary claim with the verbs of the grade that its judgment paragraph gives. A chapter defines at its first use each term for a concept that the VOCAB block lacks, and the report of the task lists the term so that the decision session adds a row for it.

## Bibliography

papers/references.bib holds one entry for each work that an extraction record in docs/extractions/ opened and one `@dataset` entry for each entry of data/manifest.json. A chapter cites a work or a dataset only by the key of its entry, so each reference of the paper resolves to an extraction record or to an entry of the data manifest. A work receives an entry only after an extraction record of the work exists, and an agent that needs a work without an entry reports the work instead of adding an entry.

When an extraction record opened exactly one work, the key of the work is the tail of the file name of that extraction record, such as `adrian-shin-2013` for docs/extractions/extraction-01-adrian-shin-2013.md. When an extraction record opened several works, the key of a work by persons consists of the surnames of its authors and its year, such as `singh-aitken-2010`, and the key of a work by an institution begins with an abbreviation of the institution and adds the year, a short name or the official number of the work, such as `bcbs-2013-lcr` and `sec-rule-2a-7`. A work that several extraction records opened takes a key of the same form. The field `extraction` of a work names every extraction record that opened the work, such as `extraction = {E-47, E-66, E-122}` in the entry `ali-ulc-ucc`.

The key of a `@dataset` entry and its field `manifest` give the ID of an entry of the data manifest. The fields `author`, `title` and `note` of the `@dataset` entry give the issuer, the series and the vintage of that manifest entry, and the field `date` gives the date of the download that the vintage states. A `@dataset` entry also carries the field `extraction` when an extraction record opened the dataset, as the entry `imf-cofer` does. Biber leaves the fields `extraction` and `manifest` out of the PDF.

The fields of the entry of a work come from the head of its extraction record and, when the bundle holds a copy of the work, from the title page of that copy. When the two disagree, the entry describes the copy that was opened for the extraction record. An entry whose extraction record and copy give no date carries no date, and the PDF prints n.d. in its place. A title keeps the language of the work, and a Korean title is followed in the field `titleaddon` by an English translation in square brackets, which mark the translation as ours.

## Building

The paper builds with LuaLaTeX and Biber. Inside papers/, the command

    latexmk -lualatex -outdir=build main.tex

writes the PDF and the auxiliary files to papers/build/, which git does not track. A release builds the PDF from a tagged commit and deposits it on Zenodo.

Some entries of the bibliography carry Korean titles and the names of Korean institutions, so the preamble of main.tex takes the first installed font of a list of fonts with Hangul as a fallback of the main font. When no font of that list is installed, the build reports a warning and the PDF omits the Hangul characters.
