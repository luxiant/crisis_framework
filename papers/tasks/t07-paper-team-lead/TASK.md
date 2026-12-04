# Task t07-paper-team-lead: Lead the agent team that writes the paper

## Goal
The paper in papers/ reports the formalization in CrisisFramework/, the notebooks in notebooks/ and the data manifest. Chapters 2 to 12 explain the files that their assignment lines name, and the eleven chapter tasks t08 to t18 each write one of those chapters under the instructions papers/tasks/<task-id>/TASK.md. The lead of this task runs a Claude Code agent team. The lead spawns one teammate for each chapter task from the agent definition .claude/agents/chapter-writer.md, reviews each chapter against its instructions and papers/README.md, merges each accepted chapter into the branch of this task, and then writes chapters 1 and 13, which refer to the other chapters. The decision session reads the branch of this task and its report before it merges the paper into main.

## Before starting
The lead MUST carry out these steps before step 1 of the section "Procedure".

- Read CLAUDE.md and papers/README.md at commit C, where C is the commit of main that the launch line of this task names. The standing constraints and the writing rules of CLAUDE.md apply to this task, and the agent of this task is the lead.
- The lead runs in the main worktree of a clone of the repository. If the main worktree has uncommitted changes, the lead MUST stop and report them.
- If the branch agent/t07-paper-team-lead exists locally or on the git remote origin, check it out in the main worktree, read papers/tasks/t07-paper-team-lead/REPORT.md, and resume the procedure with the chapter tasks that REPORT.md does not record as merged or as failed. Otherwise create the branch from C with `git switch -c agent/t07-paper-team-lead C` and push it to the git remote origin.
- If the lead cannot spawn a teammate of the agent type chapter-writer, the lead MUST stop and report the reason.

## Inputs
- papers/tasks/t08-chapter-framework/TASK.md to papers/tasks/t18-chapter-holes/TASK.md: the instructions of the eleven chapter tasks.
- .claude/agents/chapter-writer.md: the agent definition of the teammates.
- papers/README.md, papers/main.tex and papers/chapters/: the conventions of the paper, its preamble and the skeletons of its chapters.
- the blocks VOCAB, SPELLING and WATCHLIST of docs/baseline.md: the controlled vocabulary, the British forms that the writing rules exclude, and the patterns that a reviewer rereads.
- CrisisFramework/: the Lean statements against which the lead compares the English statements of the chapters.
- docs/decisions/, docs/arcs.json and docs/phases/: the ledger, the arcs and the phase closures, which chapters 1 and 13 summarize.

## Outputs
- the branch agent/t07-paper-team-lead on the git remote origin, holding a merge commit for each accepted chapter, papers/chapters/01-intro.tex, papers/chapters/13-conclusion.tex, the edits of the section "Harmonizing" and papers/tasks/t07-paper-team-lead/REPORT.md.

## Constraints
- The lead MUST change no path other than the files of papers/chapters/ and papers/tasks/t07-paper-team-lead/REPORT.md on the branch agent/t07-paper-team-lead.
- The lead MUST spawn each teammate from the agent definition chapter-writer.
- The lead MUST spawn a new teammate for each chapter task.
- The lead MUST NOT run more than five teammates at the same time.
- The lead MUST NOT change a file in the worktree of a teammate.
- The lead MUST NOT edit a chapter of chapters 2 to 12 before it merges the branch of that chapter.
- The lead MUST NOT merge the branch of a chapter that fails the review.
- The lead MUST NOT change the English statement of a declaration in a merged chapter. Exception: the lead MAY change a statement that diverges from its Lean statement at commit C.

## Procedure
The lead MUST carry out these steps in order.

1. Create an agent team, and add to its shared task list one task for each chapter task in this order: t08-chapter-framework, t11-chapter-collateral, t13-chapter-currency, t16-chapter-sanctions, t09-chapter-nodes, t10-chapter-claims, t12-chapter-hierarchy, t14-chapter-holders, t15-chapter-tradefinance, t17-chapter-auxiliary, t18-chapter-holes. Write the description of each task as "Read papers/tasks/<task-id>/TASK.md at commit C of this clone and carry out the task on the branch agent/<task-id>.", with the task ID and the full hash of C written out.
2. Spawn a teammate from the agent definition chapter-writer for each of the first five tasks of the list, assign the task to that teammate, and send the teammate the description of its task.
3. When a teammate reports, review its chapter as the section "Review" states.
4. If the chapter passes the review, merge its branch with `git merge --no-ff agent/<task-id>` in the main worktree, record the task as merged in REPORT.md, commit REPORT.md and push the branch agent/t07-paper-team-lead. Then mark the task completed, ask the teammate to shut down, remove its worktree with `git worktree remove .worktrees/<task-id>`, and spawn a new teammate for the next task of the list that no teammate holds.
5. If the chapter fails the review, send the teammate each item that fails, with the line of the chapter and the rule or the condition of the instructions that the item fails, and review the chapter again when the teammate reports again.
6. If a chapter fails its third review, record the task as failed in REPORT.md with the items that fail, commit REPORT.md, push the branch, ask the teammate to shut down, leave its branch unmerged, and spawn a new teammate for the next task of the list that no teammate holds.
7. When every task of the list is merged or failed, write chapters 1 and 13 as the section "Chapters 1 and 13" states, commit them and push the branch.
8. Edit chapters 1 to 13 as the section "Harmonizing" states, commit the edits and push the branch.
9. Complete REPORT.md as the section "Report" states, commit it and push the branch.

## Review
A chapter passes the review when each of these conditions holds.
- `git diff --name-only C agent/<task-id>` prints only the path of the chapter.
- `python3 scripts/chapters.py`, run at the root of the worktree of the teammate, exits with 0.
- If latexmk is installed, `latexmk -lualatex -outdir=build main.tex`, run in papers/ of the worktree of the teammate, exits with 0 and its log reports no undefined citation.
- Each name in `\lean{...}` is the full name of a declaration that exists at commit C.
- The chapter meets each condition of the section "Done when" of its instructions.
- The English statement in each LaTeX environment `definition` and `theorem` has the hypotheses, the quantifiers and the conclusion of the Lean statement at commit C.
- No prose sentence contains an em dash, no word of the SPELLING block appears outside a quotation, a proper noun or a title, and the lead has reread each sentence that contains a pattern of the WATCHLIST block.
- The verb of each claim matches its class of evidence as rule 1.6 (1) of the writing rules assigns it, the first use of "hole" reads "definitional hole", and each English rendering of Korean text says that it is our translation.
- Each number in the chapter is a placeholder `[N = ?]` or appears in the report of the teammate with the notebook output or the command that gives it.

## Chapters 1 and 13
- Chapter 1 states the foundational thesis in Korean together with the translation that papers/README.md gives, the method of exposing definitional holes, the end of the formalization that CQ-fin defines, and the plan of the paper. It refers to each other chapter with `\cref{ch:<name>}`.
- Chapter 13 states what the formalization defines and proves, which items of CQ-fin stay in the definition gap, which holes remain and which auxiliary claims no notebook tests. It refers for each statement to the chapter that supports it.
- Chapters 1 and 13 state no declaration in a LaTeX environment, and they make no claim that another chapter does not support.

## Harmonizing
- Replace each `\cref{decl:<full name>}` whose label no chapter defines with `\lean{<full name>}` and a `\cref{ch:<name>}` to the assigned chapter of the file that holds the declaration.
- When two chapters explain the same declaration or the same concept, keep the explanation in the assigned chapter of the file that holds it, and replace the other with a reference.
- When two chapters define the same term for a concept that the VOCAB block lacks, keep one definition in the first chapter that uses the term, and use the term with that meaning in each chapter.

## Done when
- The branch agent/t07-paper-team-lead on the git remote origin holds a merge commit for each chapter task that passed the review, chapters 1 and 13, and REPORT.md.
- `python3 scripts/chapters.py`, run at the root of the main worktree, exits with 0.
- If latexmk is installed, `latexmk -lualatex -outdir=build main.tex`, run in papers/ of the main worktree, exits with 0, and its log reports no undefined reference, no undefined citation and no label that is defined more than once. If latexmk is not installed, REPORT.md says so.

## Report
Write the report to papers/tasks/t07-paper-team-lead/REPORT.md. For each chapter task, the report states whether the task was merged, with the hash of its merge commit, or failed, with the items that fail, and it gives the number of reviews of the chapter and the last report of its teammate in full. The report then gives four lists that join the lists of the teammates: the terms for the VOCAB block with their definitions, the works that have no entry in papers/references.bib, the numbers with the notebook output or the command that gives each, and the labels that remain unresolved. The report ends with the three lists of the lead: the files written or changed, the checks run with their results, and what was not done, with the reason. After the lead pushes the report, the lead prints the same three lists in the terminal.
