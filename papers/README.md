# papers

This directory holds the LaTeX sources of the paper that reports the formalization in CrisisFramework/. The writing rules of CLAUDE.md apply to every file here, in mode P, and the comments in the LaTeX sources follow rule 1.4 of those rules.

## Layout

papers/main.tex holds the preamble and includes each chapter file of papers/chapters/ in the order of the paper. Each chapter is a separate file named `<number>-<name>.tex`, and each appendix is a separate file named `<letter>-<name>.tex`. papers/references.bib holds the bibliography.

## Assigned chapters

Each tracked Lean file of CrisisFramework/, each notebook task directory of notebooks/ and the data manifest has exactly one assigned chapter: the chapter or appendix whose file names it in an assignment line of the form `% assigned: <path>` at its head. The assigned chapter explains the declarations or the outputs of that file, and another chapter refers to them with `\cref` and does not explain them again. The command `python3 scripts/chapters.py` checks that each such file has exactly one assignment line and that main.tex includes each chapter file once.

## Labels

A chapter carries the label `ch:<name>`, where `<name>` is the part of its file name after the hyphen. A section carries `sec:<name>:<section>`. The statement of a Lean declaration carries `decl:<full name of the declaration>`, and only the assigned chapter of the file that holds the declaration defines that label. The command `\lean{<full name>}` typesets the name of a declaration, and the environment `leancode` typesets Lean source.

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
