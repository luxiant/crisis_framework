# Task t32-excluded-tradefinance: Restore the excluded cases of chapter 9, "Trade finance and letters of credit"

## Goal
The user decided to shorten the paper in papers/ to about 300 pages, and the tasks t19 to t29 shortened chapters 2 to 12. The rule of that decision reduces the passage that retells the excluded case of a stated definition to one sentence that names the case and cites the work. Chapters 2, 3, 4, 6 and 8 kept one such sentence for each stated definition, but the shortened chapter 9 kept none or almost none, so the chapters report excluded cases unevenly. The user then decided that each chapter reports the excluded case of each stated definition in one sentence. This task restores those sentences in chapter 9, papers/chapters/09-tradefinance.tex, which holds 69881 bytes at commit C, and it changes nothing else in the chapter.

## Before starting
The agent MUST carry out these steps before it changes the chapter.

1. Read CLAUDE.md at commit C, where C is the commit of main that the decision session names when it starts this task. The standing constraints and the writing rules of CLAUDE.md apply to this task.
2. Work in the linked worktree .worktrees/t32-excluded-tradefinance of the clone, on the branch agent/t32-excluded-tradefinance, which the decision session created from main at commit C. Each path below is a path inside that worktree.
3. Read the sections "What the paper reports" and "Writing a chapter" of papers/README.md at commit C, and read the chapter in full before the first change.
4. Run `python3 scripts/shrink_check.py 7b011c0 papers/chapters/09-tradefinance.tex 79100 --excluded` once before the first change. The check fails at commit C, and the axis "배제 사례" of its output lists the declarations that still need a sentence. At commit C, the chapter states 51 declarations whose docstring gives an excluded case.

## Inputs
- papers/chapters/09-tradefinance.tex: the chapter at commit C.
- the chapter at commit 7b011c0, which `git show 7b011c0:papers/chapters/09-tradefinance.tex` prints. That version precedes the shortening, and its passages on excluded cases render the cases of the docstrings in English with their citations.
- the docstring of each declaration that the axis "배제 사례" lists, in the files that the assignment lines of the chapter name. The heading "이 정의가 배제하는 사례" opens the excluded case of the docstring.
- the VOCAB block of docs/baseline.md and papers/references.bib.

## Outputs
- papers/chapters/09-tradefinance.tex: the chapter with the restored sentences, committed on the branch agent/t32-excluded-tradefinance.

## Changes
The agent MUST make the following changes in the chapter.

1. For each LaTeX environment `definition` of the chapter, take the declarations that its optional argument names with `\lean` and whose docstring contains the heading "이 정의가 배제하는 사례". For each such declaration, write one sentence that states the excluded case of the declaration. When several declarations of one environment give the same case, write one sentence for all of them, and name each declaration in it with `\texttt{<short name>}`.
2. Place each sentence after its environment and before the next environment `definition` or `theorem` and the next sectioning command: either as a paragraph of its own directly after the environment, or at the head of the paragraph that directly follows the environment.
3. Make the verb of each sentence "excludes" or "exclude", as in "The docstring excludes <case> \parencite{<key>}." The sentence names the case, such as the event, the arrangement or the reading that the definition leaves out, and it gives the reason in at most one clause.
4. Render the case from the docstring and from the passage on the same declaration in the chapter at commit 7b011c0. When the two differ, follow the docstring.
5. Cite the work that the docstring cites for the case, with the key that the chapter at commit 7b011c0 uses for that work. If the docstring cites no work for the case, or the chapter at commit 7b011c0 holds no key for the work, write the sentence without a citation and list the declaration in the report.
6. If a sentence of the chapter at commit C already states the excluded case of a declaration, move that sentence to its place under change 2 instead of writing a new sentence, and list the move in the report.
7. Leave every other part of the chapter as it stands at commit C, including each LaTeX environment `theorem` and `definition`, its optional argument and its label lines.

## Constraints
- The agent MUST change no path other than papers/chapters/09-tradefinance.tex on the branch agent/t32-excluded-tradefinance.
- The agent MUST NOT write to a path outside the worktree .worktrees/t32-excluded-tradefinance.
- The agent MUST NOT push a branch. The decision session merges the branch agent/t32-excluded-tradefinance from the clone, so the step of the agent definition that pushes the branch does not apply to this task.
- The agent MUST NOT add a declaration name or a citation that the chapter at commit 7b011c0 does not hold.
- The agent MUST NOT add a claim, a number, a date or a name that neither the docstring of the declaration nor the chapter at commit 7b011c0 holds.
- The agent MUST NOT reword a sentence that the chapter at commit C holds. The user edits the style of the paper with another tool after this task.
- The agent MUST commit the chapter on the branch agent/t32-excluded-tradefinance before it reports.

Test: deleting each added sentence from the chapter and returning each moved sentence to its place gives the chapter at commit C.

## Done when
- `python3 scripts/shrink_check.py 7b011c0 papers/chapters/09-tradefinance.tex 79100 --excluded`, run at the root of the worktree, exits with 0. The check confirms that the LaTeX environments `theorem` and `definition` are those of commit 7b011c0, that no label that another chapter cites has disappeared, that the chapter adds no declaration name and no citation that the chapter at commit 7b011c0 lacks, that the file holds at most 79100 bytes, and that a sentence with "exclud" follows each environment that states a declaration whose docstring gives an excluded case.
- `python3 scripts/chapters.py`, run at the root of the worktree, exits with 0.
- The branch agent/t32-excluded-tradefinance holds the last commit of the chapter.

Exception: if the chapter exceeds 79100 bytes after each declaration has its sentence, the agent shortens the added sentences, and if the chapter still exceeds 79100 bytes, the agent stops and the report states the size.

The agent MAY check that the chapter compiles. In papers/ of the worktree, the commands `mkdir -p build/chapters` and `lualatex -interaction=nonstopmode -output-directory=build '\includeonly{chapters/09-tradefinance}\input{main}'` build the chapter alone. The log then reports undefined references and citations, because the build reads neither the other chapters nor the bibliography, and only a line that begins with "!" reports an error.

## Report
The agent MUST end the task with a report to the decision session. The report returns the three lists of CLAUDE.md: the files written or changed, the checks run with their results, and what was not done, with the reason. It adds the size of the chapter at commit C and at the last commit, the number of sentences added and moved, the output of `python3 scripts/shrink_check.py`, the commit at the head of the branch agent/t32-excluded-tradefinance, and each declaration whose sentence carries no citation, with the reason.
