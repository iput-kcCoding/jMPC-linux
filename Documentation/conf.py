"""Sphinx configuration of the jMPC Toolbox documentation."""

from docutils import nodes

project = "jMPC Toolbox"
author = "Jonathan Currie"
copyright = "2011-2026, Jonathan Currie"
release = "3.22"
version = release

# -- General configuration ----------------------------------------------------

extensions = ["myst_parser", "sphinx.ext.mathjax", "sphinx_copybutton"]
source_suffix = {".md": "markdown"}
exclude_patterns = ["_build", "README.md", ".venv"]
myst_enable_extensions = ["amsmath", "deflist", "dollarmath"]
myst_heading_anchors = 3
highlight_language = "matlab"
pygments_style = "sphinx"
copybutton_prompt_text = ">> "

# -- HTML output --------------------------------------------------------------

html_theme = "sphinx_book_theme"
html_title = "jMPC Toolbox"
html_static_path = ["_static"]
html_css_files = ["custom.css"]
# A local copy, so that formulas also work without an internet connection.
mathjax_path = "mathjax/tex-svg.js"
html_theme_options = {
    "repository_url": "https://github.com/iput-kcCoding/jMPC-linux",
    "use_repository_button": True,
    "use_issues_button": True,
    "show_navbar_depth": 1,
    "show_toc_level": 2,
    "navbar_persistent": [],
}

# -- LaTeX output -------------------------------------------------------------

latex_engine = "pdflatex"
latex_documents = [
    ("index", "jmpc.tex", "jMPC Toolbox Documentation", author, "manual")
]
latex_elements = {
    "papersize": "a4paper",
    "pointsize": "10pt",
    "extraclassoptions": "openany,oneside",
    "figure_align": "H",
    # The caption of the first toctree would replace the title of the contents.
    "tableofcontents": r"\renewcommand{\contentsname}{Contents}\sphinxtableofcontents",
    # Keeps the narrow first column of the option tables wide enough for code.
    "preamble": r"\setlength{\tymin}{110pt}",
}


def drop_empty_table_heads(app, doctree):
    """Remove the header row of tables that are written without column titles."""
    for head in list(doctree.findall(nodes.thead)):
        if not head.astext().strip():
            head.parent.remove(head)


def setup(app):
    app.connect("doctree-read", drop_empty_table_heads)
