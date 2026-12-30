# Building the documentation

The pages are Markdown (MyST) and are built with [Sphinx](https://www.sphinx-doc.org) and the
Sphinx Book Theme, like the acados documentation. Use an environment of its own:
Sphinx in an environment with other packages can change their dependencies.

```bash
cd Documentation
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

make html        # _build/html/index.html
make latexpdf    # _build/latex/jmpc.pdf, needs latexmk
```

Without `latexmk`:

```bash
make latex && cd _build/latex
pdflatex jmpc.tex && makeindex -s python.ist jmpc.idx; pdflatex jmpc.tex && pdflatex jmpc.tex
```

Run `make clean` after a change of `conf.py`, because Sphinx can keep old pages in `_build/doctrees`.

- `index.md` holds the navigation of the main sections, `api/*/index.md` and `embedded/index.md` that of their pages.
- Formulas are LaTeX between `$` or `$$`. Images are in `_images`.
- `_static/mathjax` is a copy of MathJax 3 (Apache 2.0), so the HTML pages work offline.
- Tested with Sphinx 9.2.0, MyST-Parser 5.2.1, Sphinx Book Theme 1.4.0 and pdfLaTeX.
