# notebooks

This directory holds one subdirectory per econometric task, named by its task ID. Each subdirectory holds the notebooks of the task with their executed outputs and the files that the notebooks write. The first Markdown cell of each notebook states the question that the notebook answers, the claim that it supports and the entries of the data manifest that it reads. Notebooks read raw data only through data/manifest.json, and the raw files stay untracked in data/raw/.

The notebooks run on Python 3.13 with the packages that requirements.txt pins. A notebook reads a raw file only through the function load of lib/manifest.py: load takes a manifest ID, asserts that the sha256 digest of the file in data/raw/ equals the digest in data/manifest.json, and returns the bytes of the file. The docstring of lib/manifest.py shows how a notebook imports the function.

The writing rules of CLAUDE.md apply to the Markdown cells of every notebook here, in mode B, and the standing constraints for agents in CLAUDE.md apply to every task that an agent carries out.
