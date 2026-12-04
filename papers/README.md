# papers

This directory holds the LaTeX sources of the paper that reports the formalization in CrisisFramework/. The writing rules of CLAUDE.md apply to every file here, in mode P, and the comments in the LaTeX sources follow rule 1.4 of those rules.

## Layout

papers/main.tex holds the preamble and includes each chapter file of papers/chapters/ in the order of the paper. Each chapter is a separate file named `<number>-<name>.tex`, and each appendix is a separate file named `<letter>-<name>.tex`. papers/references.bib holds the bibliography.

## Assigned chapters

Each tracked Lean file of CrisisFramework/, each notebook task directory of notebooks/ and the data manifest has exactly one assigned chapter: the chapter or appendix whose file names it in an assignment line of the form `% assigned: <path>` at its head. The assigned chapter explains the declarations or the outputs of that file, and another chapter refers to them with `\cref` and does not explain them again. The command `python3 scripts/chapters.py` checks that each such file has exactly one assignment line and that main.tex includes each chapter file once.

## Labels

A chapter carries the label `ch:<name>`, where `<name>` is the part of its file name after the hyphen. A section carries `sec:<name>:<section>`. The statement of a Lean declaration carries `decl:<full name of the declaration>`, and only the assigned chapter of the file that holds the declaration defines that label. The command `\lean{<full name>}` typesets the name of a declaration, and the environment `leancode` typesets Lean source.

## Bibliography

The key of a work is the tail of the file name of its extraction record, such as `adrian-shin-2013` for docs/extractions/extraction-01-adrian-shin-2013.md. When one extraction record covers several works, each work receives its own key of authors and year. The entry of a work carries the field `extraction`, which names its extraction record, such as `extraction = {E-01}`. The entry of a dataset is a `@dataset` entry whose key and field `manifest` give its ID in data/manifest.json. Biber leaves both fields out of the PDF.

## Building

The paper builds with LuaLaTeX and Biber. Inside papers/, the command

    latexmk -lualatex -outdir=build main.tex

writes the PDF and the auxiliary files to papers/build/, which git does not track. A release builds the PDF from a tagged commit and deposits it on Zenodo.
