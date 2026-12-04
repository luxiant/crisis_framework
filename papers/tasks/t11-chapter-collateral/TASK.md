# Task t11-chapter-collateral: Write chapter 5, "Collateral and debt capacity"

## Goal
Chapter 5 explains how the formalization defines the pledge of collateral, margins and valuation rates, the dependence of debt capacity on collateral, the ownership of external assets, outright delivery and the collateral chains that pass through it, the possession of collateral, the assets that back collateral, and the branches of the state on a realized path. It also explains how the accounting layer keeps the collateral book and defines the amounts of collateral capacity and debt capacity, links the debt capacity of investors that hold claims on each other, sets limits by measured risk and defines the liquidity that carries an entity through a shock, together with the files of the observation layer that read these objects. The foundational thesis names the availability of collateral and the debt capacity that depends on it as what propagates through the network, so the chapters on the hierarchy, on currencies and on sanctions build on this chapter. The files of the chapter name CQ-fin-4, CQ-fin-10 and CQ-fin-12.

## Before starting
The agent MUST carry out these steps before it writes any part of the chapter.

- Read CLAUDE.md at commit C, where C is the commit of main that the lead names when it assigns this task. If the lead names no commit, the agent MUST ask the lead for it before it reads any other file. The standing constraints and the writing rules of CLAUDE.md apply to this task.
- Work on the branch agent/t11-chapter-collateral, created from main at commit C, in the linked worktree .worktrees/t11-chapter-collateral of the clone in which the lead runs. If neither that directory nor that branch exists, create both with `git worktree add .worktrees/t11-chapter-collateral -b agent/t11-chapter-collateral C`. If the branch exists and the directory does not, create the directory with `git worktree add .worktrees/t11-chapter-collateral agent/t11-chapter-collateral`. Each path below is a path inside that worktree.
- Read the sections "What the paper reports" and "Writing a chapter" of papers/README.md at commit C. The chapter follows the conventions that those sections hold.

## Inputs
- papers/chapters/05-collateral.tex: the skeleton of the chapter. Its assignment lines name the files that the chapter explains.
- the files that the assignment lines of papers/chapters/05-collateral.tex name: the declarations and docstrings that the chapter explains.
- docs/decisions/, docs/arcs.json, docs/phases/ and docs/extractions/: the ledger, the arcs with the holes that they attached, the phase closures and the extraction records.
- the blocks VOCAB, HEADING and CQFIN of docs/baseline.md: the controlled vocabulary, the headings of docstring paragraphs and the fixed list of CQ-fin.
- papers/references.bib: the bibliography, which the chapter cites by key.
- the other files of papers/chapters/: the skeletons of the other chapters, whose labels `ch:<name>` the chapter may cite.

## Outputs
- papers/chapters/05-collateral.tex: the chapter in LaTeX, written under the conventions of papers/README.md.

## Constraints
- The agent MUST change no path other than papers/chapters/05-collateral.tex on the branch agent/t11-chapter-collateral.
- The agent MUST NOT write to a path outside the worktree .worktrees/t11-chapter-collateral.
- The agent MUST commit the chapter and push the branch to the git remote origin each time it finishes a section of the chapter.
- The agent MUST NOT state a declaration of a file that the assignment lines of another chapter name.
- The agent MUST NOT cite a work that has no entry in papers/references.bib.

## Done when
- Each file that the assignment lines of papers/chapters/05-collateral.tex name is explained in a section of the chapter, and the chapter names at least one declaration of each such file with `\lean`.
- Each theorem of those files that the T-3 classification of its docstring calls a contribution stands in a LaTeX environment `theorem` with the label `decl:<full name>`.
- Each name in `\lean{...}` in the chapter is the full name of a declaration that exists at commit C.
- The last section of the chapter names each hole of the assigned files, as papers/README.md defines the holes of a file.
- `python3 scripts/chapters.py`, run at the root of the worktree, exits with 0.
- If latexmk is installed, `latexmk -lualatex -outdir=build main.tex`, run in papers/ of the worktree, exits with 0 and its log reports no undefined citation. If latexmk is not installed, the report says so.
- The branch agent/t11-chapter-collateral on the git remote origin holds the last commit of the chapter.

## Report
Send the report to the lead. Return three lists: the files written or changed, the checks run with their results, and what was not done, with the reason. Add four lists: each term that the chapter defines because the VOCAB block lacks it, with its definition; each work that the chapter needed and that has no entry in papers/references.bib; each number in the chapter, with the notebook output or the command that gives it; and each label of another chapter that the chapter cites with `\cref`.
