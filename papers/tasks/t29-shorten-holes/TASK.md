# Task t29-shorten-holes: Shorten chapter 12, "Definitional holes"

## Goal
The paper in papers/ had 758 pages at commit 1a15a45, and the user decided to shorten it to about 300 pages. At commit C, the decision session has already moved out of the chapters each LaTeX environment `definition` whose declarations the type of no stated theorem uses, and appendix C in papers/chapters/C-catalog.tex lists those definitions, one line for each, with their labels. This task shortens chapter 12 so that papers/chapters/12-holes.tex holds at most 35000 bytes. The chapter keeps the method of definitional holes, the registers of the ledger, the counts of deferred items and the holes that no assigned file reaches. The other chapters list the holes of their assigned files, and the ledger in docs/decisions/ holds the full record of each hole, so this chapter lists each hole in one line and does not explain it again.

## Before starting
The agent MUST carry out these steps before it changes the chapter.

1. Read CLAUDE.md at commit C, where C is the commit of main that the decision session names when it starts this task. The standing constraints and the writing rules of CLAUDE.md apply to this task.
2. Work in the linked worktree .worktrees/t29-shorten-holes of the clone, on the branch agent/t29-shorten-holes, which the decision session created from main at commit C. Each path below is a path inside that worktree.
3. Read the sections "What the paper reports" and "Writing a chapter" of papers/README.md at commit C, and read the chapter in full before the first change.

## Inputs
- papers/chapters/12-holes.tex: the chapter at commit C.
- the files that the assignment lines of the chapter name, if any, and docs/decisions/deferred.json and docs/decisions/retirements.json.
- papers/chapters/C-catalog.tex: appendix C.
- the VOCAB block of docs/baseline.md and papers/references.bib.
- docs/decisions/: the ledger, which holds each ledger entry that the chapter names.

## Outputs
- papers/chapters/12-holes.tex: the shortened chapter, committed on the branch agent/t29-shorten-holes.

## Changes
The agent MUST make the following changes in the chapter.

1. Reduce the section on the method and the ledger to the definition of a definitional hole, the four registers of the ledger with the fields that the chapter uses, and the reopen trigger, with the ledger entries that set them.
2. Keep the counts of deferred items in the form of tables, and keep the command that gives each count as the chapter at commit C states it.
3. Reduce the section on the holes that the assigned files reach to one paragraph that points to the last section of each chapter.
4. Reduce the section on the holes that no assigned file reaches to a list or a table with one item for each hole: the ledger ID, the definition that is missing, and, in one clause, how the ledger ended the hole or the trigger that reopens it.
5. Reduce the section on the deferred items of the layer `meta` and the section on CQ-fin and the definition gap to what a reader needs to read the counts and the definition gap.
6. Replace each passage that retells the argument, the data or the history of a cited work with one sentence that names the case and cites the work, and remove each English rendering of a ledger entry that repeats a statement of the chapter.
7. Keep the comment lines at the head of the file, the assignment lines, the `\chapter` title, the chapter label and each `\label` that another file of papers/chapters/ cites.

## Constraints
- The agent MUST change no path other than papers/chapters/12-holes.tex on the branch agent/t29-shorten-holes.
- The agent MUST NOT write to a path outside the worktree .worktrees/t29-shorten-holes.
- The agent MUST NOT push a branch. The decision session merges the branch agent/t29-shorten-holes from the clone, so the step of the agent definition that pushes the branch does not apply to this task.
- The agent MUST NOT add a claim, a number, a declaration name or a citation that the chapter at commit C does not hold.
- The agent MUST NOT reword a sentence that the task keeps. Exception: the agent MAY change a kept sentence where a removal leaves that sentence incomplete, false or without its referent. The user edits the style of the paper with another tool after this task.
- The agent MUST commit the chapter on the branch agent/t29-shorten-holes before it reports.

Test: a kept sentence differs from its form at commit C only by removed words or by a repair that a removal made necessary.

## Done when
- `python3 scripts/shrink_check.py C papers/chapters/12-holes.tex 35000`, run at the root of the worktree with C replaced by the commit, exits with 0. The check confirms that the LaTeX environments `theorem` and `definition` are unchanged, that no label that another chapter cites has disappeared, that the chapter adds no declaration name and no citation, and that the file holds at most 35000 bytes.
- Outside the LaTeX environments, the chapter holds no sentence that reports a rejected alternative definition and no name of an auxiliary lemma. The check counts the words "reject" and "auxiliary lemma" as a guide, and the agent reads each remaining occurrence.
- `python3 scripts/chapters.py`, run at the root of the worktree, exits with 0.
- The branch agent/t29-shorten-holes holds the last commit of the chapter.

Exception: if the chapter cannot reach 35000 bytes without breaking a change of the section "Changes", the agent stops at the smallest size that those changes allow, and the report states that size and the reason.

The agent MAY check that the chapter compiles. In papers/ of the worktree, the commands `mkdir -p build/chapters` and `lualatex -interaction=nonstopmode -output-directory=build '\includeonly{chapters/12-holes}\input{main}'` build the chapter alone. The log then reports undefined references and citations, because the build reads neither the other chapters nor the bibliography, and only a line that begins with "!" reports an error.

## Report
The agent MUST end the task with a report to the decision session. The report returns the three lists of CLAUDE.md: the files written or changed, the checks run with their results, and what was not done, with the reason. It adds the size of the chapter at commit C and at the last commit, the output of `python3 scripts/shrink_check.py`, the commit at the head of the branch agent/t29-shorten-holes, each label that the chapter no longer defines, and each kept sentence that the agent changed, with the reason.
