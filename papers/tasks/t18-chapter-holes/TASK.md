# Task t18-chapter-holes: Write chapter 12, "Definitional holes"

## Goal
Chapter 12 explains the method of the formalization, which is to expose definitional holes, and reports the holes of the whole formalization. A definitional hole is a point where formalization stops because a needed definition does not exist, and the ledger records each hole as a deferred item in docs/decisions/deferred.json. The chapter explains the four registers of the ledger, the layer and the reopen trigger of a deferred item, the retirement in docs/decisions/retirements.json that ends a deferred item, and the field `holes` through which an arc of docs/arcs.json attaches holes. It reports the counts of holes by layer, by arc and by the way in which their retirements ended them, and it reports for each item of CQ-fin whether the item stays in the definition gap, which decides whether the formalization reached its end. Chapters 2 to 10 name the holes of their assigned files, so this chapter explains in full only the holes that no assigned file reaches.

## Before starting
The agent MUST carry out these steps before it writes any part of the chapter.

- Read CLAUDE.md at commit C, where C is the commit of main that the lead names when it assigns this task. If the lead names no commit, the agent MUST ask the lead for it before it reads any other file. The standing constraints and the writing rules of CLAUDE.md apply to this task.
- Work on the branch agent/t18-chapter-holes, created from main at commit C, in the linked worktree .worktrees/t18-chapter-holes of the clone in which the lead runs. If neither that directory nor that branch exists, create both with `git worktree add .worktrees/t18-chapter-holes -b agent/t18-chapter-holes C`. If the branch exists and the directory does not, create the directory with `git worktree add .worktrees/t18-chapter-holes agent/t18-chapter-holes`. Each path below is a path inside that worktree.
- Read the sections "What the paper reports" and "Writing a chapter" of papers/README.md at commit C. The chapter follows the conventions that those sections hold.

## Inputs
- papers/chapters/12-holes.tex: the skeleton of the chapter. No file is assigned to the chapter.
- docs/decisions/decisions.json, docs/decisions/deferred.json, docs/decisions/rejected.json and docs/decisions/retirements.json: the four registers of the ledger.
- docs/decisions/SPEC.md: the schema of the registers, including the fields `layer`, `reopen_when` and `related` of a deferred item and the fields `target`, `reason` and `replaced_by` of a retirement.
- the entry CF-24 of docs/decisions/decisions.json, which names the rule P-1.
- docs/arcs.json: the arcs and their phases, with the fields `discriminator`, `holes` and `cq` of each arc.
- the field `cq_disposition` of the entries of docs/decisions/decisions.json: the dispositions of the items of CQ-fin.
- the assignment lines of papers/chapters/02-framework.tex to papers/chapters/10-sanctions.tex and the Lean files that they name: the files whose holes chapters 2 to 10 name.
- docs/phases/ and docs/extractions/: the phase closures and the extraction records.
- the blocks VOCAB, HEADING and CQFIN of docs/baseline.md: the controlled vocabulary, the headings of docstring paragraphs and the fixed list of CQ-fin.
- papers/references.bib: the bibliography, which the chapter cites by key.
- the other files of papers/chapters/: the skeletons of the other chapters, whose labels `ch:<name>` the chapter may cite.

## Outputs
- papers/chapters/12-holes.tex: the chapter in LaTeX, written under the conventions of papers/README.md.

## Constraints
- The agent MUST change no path other than papers/chapters/12-holes.tex on the branch agent/t18-chapter-holes.
- The agent MUST NOT write to a path outside the worktree .worktrees/t18-chapter-holes.
- The agent MUST commit the chapter and push the branch to the git remote origin each time it finishes a section of the chapter.
- The agent MUST compute each count in the chapter with a command that it runs at the root of the worktree at commit C.
- No Lean file is assigned to this chapter. The agent MUST NOT state a Lean declaration in a LaTeX environment `definition` or `theorem`. The chapter names a declaration with `\lean{<full name>}` and refers to the assigned chapter of the file that holds it with `\cref{ch:<name>}`.
- The agent MUST NOT cite a work that has no entry in papers/references.bib.

## Done when
- The chapter explains the method of definitional holes, the four registers of the ledger, and each field of a deferred item and of a retirement that the chapter uses.
- The chapter reports the number of deferred items in each layer, the number of holes that each arc of docs/arcs.json attaches, the number of deferred items that no arc attaches, and the number of deferred items by the way in which their retirements ended them, as the fields `replaced_by` and `reason` of those retirements give it.
- The chapter explains in full each deferred item whose field `layer` is not `meta` and which no assigned file of chapters 2 to 10 reaches, as papers/README.md defines the holes of a file. For each such item it states the ledger ID, the definition that is missing and how the ledger ended the item.
- For the holes that an assigned file reaches, the chapter gives their number for each chapter and refers to the chapter with `\cref{ch:<name>}`, and it does not explain those holes again.
- The chapter reports the deferred items whose field `layer` is `meta` by their number in each arc and by the kind of their reopen trigger, and it describes the kinds of work that they defer without explaining each item.
- The chapter states for each item of CQ-fin whether the item has a definition of what it stands on or stays in the definition gap, and it refers to the statement of the item in chapter 2 with `\cref{decl:CrisisFramework.Observation.CQ.<Name>}`.
- Each name in `\lean{...}` in the chapter is the full name of a declaration that exists at commit C.
- `python3 scripts/chapters.py`, run at the root of the worktree, exits with 0.
- If latexmk is installed, `latexmk -lualatex -outdir=build main.tex`, run in papers/ of the worktree, exits with 0 and its log reports no undefined citation. If latexmk is not installed, the report says so.
- The branch agent/t18-chapter-holes on the git remote origin holds the last commit of the chapter.

## Report
Send the report to the lead. Return three lists: the files written or changed, the checks run with their results, and what was not done, with the reason. Add four lists: each term that the chapter defines because the VOCAB block lacks it, with its definition; each work that the chapter needed and that has no entry in papers/references.bib; each number in the chapter, with the command that gives it, written in full, including each Python program that the agent ran from the shell; and each label of another chapter that the chapter cites with `\cref`.
