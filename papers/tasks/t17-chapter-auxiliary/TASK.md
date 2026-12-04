# Task t17-chapter-auxiliary: Write chapter 11, "Auxiliary claims and their measurement"

## Goal
Chapter 11 explains the auxiliary claims of the formal layers and the notebooks that test some of them against data. An auxiliary claim is a claim in a declaration or a docstring whose truth depends on the state of the world. The rule T-7, which the ledger entry CF-5175 names, requires a judgment paragraph in the docstring of each declaration that makes such a claim. A judgment paragraph grades each factor of the claim as a published measurement, a restricted measurement, a proxy estimate or unmeasurable, grades the combination of the factors, and names the ledger entry that receives the judgment. The chapter lists every judgment paragraph of CrisisFramework/, explains the data manifest, and explains for each of the six notebooks the question that it asks, the judgment paragraphs that it bears on, the data that it reads and what its outputs show. The topical chapters name each auxiliary claim and its grade and refer to this chapter for its measurement, so this chapter is the one place where the paper reports how each auxiliary claim was tested.

## Before starting
The agent MUST carry out these steps before it writes any part of the chapter.

- Read CLAUDE.md at commit C, where C is the commit of main that the lead names when it assigns this task. If the lead names no commit, the agent MUST ask the lead for it before it reads any other file. The standing constraints and the writing rules of CLAUDE.md apply to this task.
- Work on the branch agent/t17-chapter-auxiliary, created from main at commit C, in the linked worktree .worktrees/t17-chapter-auxiliary of the clone in which the lead runs. If neither that directory nor that branch exists, create both with `git worktree add .worktrees/t17-chapter-auxiliary -b agent/t17-chapter-auxiliary C`. If the branch exists and the directory does not, create the directory with `git worktree add .worktrees/t17-chapter-auxiliary agent/t17-chapter-auxiliary`. Each path below is a path inside that worktree.
- Read the sections "What the paper reports" and "Writing a chapter" of papers/README.md at commit C. The chapter follows the conventions that those sections hold.

## Inputs
- papers/chapters/11-auxiliary.tex: the skeleton of the chapter. Its assignment lines name the six notebook task directories and the data manifest.
- notebooks/t01-money-hierarchy/ to notebooks/t06-deposit-withdrawal/: each notebook with the outputs of its last run, and the files that the notebook wrote in its directory.
- notebooks/README.md and notebooks/lib/manifest.py: the conventions of the notebooks and the function load, through which each notebook reads data.
- data/manifest.json: the data manifest.
- the judgment paragraphs of the Lean files in CrisisFramework/, each headed `보조 논증 판정:`. The command `grep -rn "보조 논증 판정:" CrisisFramework --include=*.lean` lists them.
- the entry CF-5175 of docs/decisions/decisions.json, which names the rule T-7, and the ledger entry that each judgment paragraph names as the entry that receives its judgment.
- the phase closures docs/phases/bypass2-*-closure.md: the phases of the arc bypass2, which tested the auxiliary claims against data.
- the `@dataset` entries of papers/references.bib, whose keys and fields `manifest` give the IDs of the entries of the data manifest.
- docs/decisions/, docs/arcs.json, docs/phases/ and docs/extractions/: the ledger, the arcs with the holes that they attached, the phase closures and the extraction records.
- the blocks VOCAB, HEADING and CQFIN of docs/baseline.md: the controlled vocabulary, the headings of docstring paragraphs and the fixed list of CQ-fin.
- papers/references.bib: the bibliography, which the chapter cites by key.
- the other files of papers/chapters/: the skeletons of the other chapters, whose labels `ch:<name>` the chapter may cite.

## Outputs
- papers/chapters/11-auxiliary.tex: the chapter in LaTeX, written under the conventions of papers/README.md.

## Constraints
- The agent MUST change no path other than papers/chapters/11-auxiliary.tex on the branch agent/t17-chapter-auxiliary.
- The agent MUST NOT write to a path outside the worktree .worktrees/t17-chapter-auxiliary.
- The agent MUST commit the chapter and push the branch to the git remote origin each time it finishes a section of the chapter.
- The agent MUST NOT run a notebook.
- The agent MUST NOT open a file in data/raw/.
- The agent MUST take each number in the chapter from the output of a notebook cell or from a file that a notebook wrote in its task directory.
- The agent MUST NOT copy into the chapter a row of a file whose entry in the data manifest has `redistribution` false. Exception: the chapter MAY give aggregates and the number of rows of such a file.
- No Lean file is assigned to this chapter. The agent MUST NOT state a Lean declaration in a LaTeX environment `definition` or `theorem`. The chapter names a declaration with `\lean{<full name>}` and refers to the assigned chapter of the file that holds it with `\cref{ch:<name>}`.
- The agent MUST NOT cite a work that has no entry in papers/references.bib.

## Done when
- Each notebook task directory that the assignment lines name is explained in a section of the chapter. The section states the question of the notebook, the judgment paragraphs that it bears on with their declarations and ledger entries, the entries of the data manifest that it reads, cited by the keys of their `@dataset` entries, what the notebook computed and what its outputs show.
- Each sentence that interprets a notebook output uses the verbs that rule 1.6 (1) of the writing rules assigns to the grade of the factor that the output bears on.
- The chapter explains the data manifest: the fields of an entry, the meaning of the field `redistribution`, and the function load of notebooks/lib/manifest.py, through which each notebook reads data.
- The chapter lists every judgment paragraph of CrisisFramework/ with its declaration, named with `\lean`, a `\cref{ch:<name>}` to the assigned chapter of the file that holds the declaration, the auxiliary claim in our translation, the grade of each factor and of their combination, the ledger entry that receives the judgment, and the notebook that tests the claim or a statement that no notebook tests it.
- Each table carries a caption that states what is shown, the unit, the sample period, the data and their vintage, and the notebook output that gives its values.
- The last section of the chapter names each factor that a judgment paragraph grades unmeasurable and each auxiliary claim that no notebook tests. The notebooks and the data manifest carry no docstring and no marker `-- DD:<ID>`, so the assigned files of this chapter have no holes in the sense of papers/README.md.
- Each name in `\lean{...}` in the chapter is the full name of a declaration that exists at commit C.
- `python3 scripts/chapters.py`, run at the root of the worktree, exits with 0.
- If latexmk is installed, `latexmk -lualatex -outdir=build main.tex`, run in papers/ of the worktree, exits with 0 and its log reports no undefined citation. If latexmk is not installed, the report says so.
- The branch agent/t17-chapter-auxiliary on the git remote origin holds the last commit of the chapter.

## Report
Send the report to the lead. Return three lists: the files written or changed, the checks run with their results, and what was not done, with the reason. Add four lists: each term that the chapter defines because the VOCAB block lacks it, with its definition; each work that the chapter needed and that has no entry in papers/references.bib; each number in the chapter, with the notebook cell or the file that gives it; and each label of another chapter that the chapter cites with `\cref`.
