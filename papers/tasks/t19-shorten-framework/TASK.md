# Task t19-shorten-framework: Shorten chapter 2, "The framework and its formalization"

## Goal
The paper in papers/ had 758 pages at commit 1a15a45, and the user decided to shorten it to about 300 pages. At commit C, the decision session has already moved out of the chapters each LaTeX environment `definition` whose declarations the type of no stated theorem uses, and appendix C in papers/chapters/C-catalog.tex lists those definitions, one line for each, with their labels. This task shortens chapter 2 so that papers/chapters/02-framework.tex holds at most 34000 bytes. The chapter keeps what a reader needs to read the other chapters: the layers, the structure of a docstring, the ledger and its registers, the rule that decides which theorems are contributions, the commit that the paper names, the constraint and the node state, and the answer types of CQ-fin. The chapter drops the English renderings of rules and ledger entries that no other chapter needs, because the ledger in docs/decisions/ holds them.

## Before starting
The agent MUST carry out these steps before it changes the chapter.

1. Read CLAUDE.md at commit C, where C is the commit of main that the decision session names when it starts this task. The standing constraints and the writing rules of CLAUDE.md apply to this task.
2. Work in the linked worktree .worktrees/t19-shorten-framework of the clone, on the branch agent/t19-shorten-framework, which the decision session created from main at commit C. Each path below is a path inside that worktree.
3. Read the sections "What the paper reports" and "Writing a chapter" of papers/README.md at commit C, and read the chapter in full before the first change.

## Inputs
- papers/chapters/02-framework.tex: the chapter at commit C.
- the files that the assignment lines of the chapter name, with their docstrings.
- papers/chapters/C-catalog.tex: appendix C.
- the VOCAB block of docs/baseline.md and papers/references.bib.
- docs/decisions/: the ledger, which holds each ledger entry that the chapter names.

## Outputs
- papers/chapters/02-framework.tex: the shortened chapter, committed on the branch agent/t19-shorten-framework.

## Changes
The agent MUST make the following changes in the chapter.

1. Keep each LaTeX environment `theorem` and `definition` exactly as it stands at commit C, with its optional argument and its label lines, and keep the environments in their order.
2. Keep the sentence that names the commit `\leancommit`, and keep the definitions of the falsification condition, the contribution and the auxiliary lemma.
3. Add one sentence to the part that explains the docstrings, which states that the docstring of each definition records its excluded cases and its rejected alternative definitions and that the other chapters report an excluded case only in one sentence for a stated definition and do not report the rejected alternative definitions.
4. Add one sentence to the same part, which states that the chapters state each contribution and each definition that its type uses, and that appendix C (`\cref{ch:catalog}`) lists the other definitions that the chapters explain.
5. Remove each sentence that reports a rejected alternative definition, and remove each mention of a theorem that the T-3 classification of its docstring calls an auxiliary lemma.
6. Reduce the English rendering of each rule of the project to one sentence, and remove the rendering of a rule or a ledger entry that no other file of papers/chapters/ names.
7. Report each excluded case of a stated definition in at most one sentence, which names the case and cites the work that the provenance line of the docstring cites.
8. Explain each definition that appendix C lists and that the chapter explains in at most one sentence, and name the definition there with `\lean{<full name>}`. A reference `\cref{decl:<full name>}` to such a definition prints its entry in appendix C, so do not write that the reference states the definition.
9. Reduce the last section of the chapter to a list with one item for each definitional hole of the assigned files: the ledger ID, the definition that is missing, and, in one clause, how the ledger ended the hole or the trigger that reopens it.
10. Keep the comment lines at the head of the file, the assignment lines, the `\chapter` title, the chapter label and each `\label` that another file of papers/chapters/ cites.

## Constraints
- The agent MUST change no path other than papers/chapters/02-framework.tex on the branch agent/t19-shorten-framework.
- The agent MUST NOT write to a path outside the worktree .worktrees/t19-shorten-framework.
- The agent MUST NOT push a branch. The decision session merges the branch agent/t19-shorten-framework from the clone, so the step of the agent definition that pushes the branch does not apply to this task.
- The agent MUST NOT add a claim, a number, a declaration name or a citation that the chapter at commit C does not hold.
- The agent MUST NOT reword a sentence that the task keeps. Exception: the agent MAY change a kept sentence where a removal leaves that sentence incomplete, false or without its referent. The user edits the style of the paper with another tool after this task.
- The agent MUST commit the chapter on the branch agent/t19-shorten-framework before it reports.

Test: a kept sentence differs from its form at commit C only by removed words or by a repair that a removal made necessary.

## Done when
- `python3 scripts/shrink_check.py C papers/chapters/02-framework.tex 34000`, run at the root of the worktree with C replaced by the commit, exits with 0. The check confirms that the LaTeX environments `theorem` and `definition` are unchanged, that no label that another chapter cites has disappeared, that the chapter adds no declaration name and no citation, and that the file holds at most 34000 bytes.
- Outside the LaTeX environments, the chapter holds no sentence that reports a rejected alternative definition and no name of an auxiliary lemma. The check counts the words "reject" and "auxiliary lemma" as a guide, and the agent reads each remaining occurrence.
- `python3 scripts/chapters.py`, run at the root of the worktree, exits with 0.
- The branch agent/t19-shorten-framework holds the last commit of the chapter.

Exception: if the chapter cannot reach 34000 bytes without breaking a change of the section "Changes", the agent stops at the smallest size that those changes allow, and the report states that size and the reason.

The agent MAY check that the chapter compiles. In papers/ of the worktree, the commands `mkdir -p build/chapters` and `lualatex -interaction=nonstopmode -output-directory=build '\includeonly{chapters/02-framework}\input{main}'` build the chapter alone. The log then reports undefined references and citations, because the build reads neither the other chapters nor the bibliography, and only a line that begins with "!" reports an error.

## Report
The agent MUST end the task with a report to the decision session. The report returns the three lists of CLAUDE.md: the files written or changed, the checks run with their results, and what was not done, with the reason. It adds the size of the chapter at commit C and at the last commit, the output of `python3 scripts/shrink_check.py`, the commit at the head of the branch agent/t19-shorten-framework, each label that the chapter no longer defines, and each kept sentence that the agent changed, with the reason.
