SPHINXOPTS  ?=
SPHINXBUILD ?= sphinx-build
BUILDDIR     = _build

.PHONY: help html latex latexpdf linkcheck clean

help:
	@$(SPHINXBUILD) -M help . $(BUILDDIR) $(SPHINXOPTS)

html latex latexpdf linkcheck clean:
	@$(SPHINXBUILD) -M $@ . $(BUILDDIR) $(SPHINXOPTS)
