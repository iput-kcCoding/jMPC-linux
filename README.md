# jMPC on Linux

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25824377.svg)](https://doi.org/10.5281/zenodo.25824377)

This is a port of the [jMPC Toolbox](https://github.com/jonathancurrie/jMPC) 3.22 by Jonathan Currie to
Linux, for MATLAB and GNU Octave. The port is independent: it is not maintained or endorsed by the author
of jMPC. The algorithms are unchanged.

New in this version:

- MEX files, code generation and installer for Linux
- A graphical interface that runs in MATLAB R2023a
- LaTeX text in all plots
- Documentation built with Sphinx (HTML and PDF)

```matlab
cd jMPC-linux
jMPC_Install       % adds the paths, compiles missing MEX files, runs the self test
jMPC_GUI_Test      % runs the examples in the graphical interface
```

The [documentation](https://iput-kccoding.github.io/jMPC-linux/) explains the toolbox and its examples.
[LINUX.md](LINUX.md) describes the installation, the changes and the test status. A Python version is
available as [pyjmpc](https://github.com/iput-kcCoding/pyjmpc).

Please cite the Linux version with the DOI [10.5281/zenodo.25824377](https://doi.org/10.5281/zenodo.25824377), and the
[paper on jMPC](https://iput-kccoding.github.io/jMPC-linux/citation.html) by Currie, Prince-Pike and Wilson.

The port was developed with the assistance of an AI model (Claude, Anthropic). It is under the 3-clause BSD
license like jMPC, see [LICENSE](LICENSE).

The original README follows.

---

### NOTICE: jMPC Toolbox is no longer under development and thus no further updates are expected.

# jMPC Toolbox
If you are interested in (fast) Model Predictive Control, use MATLAB and like free stuff, jMPC could be for you. See the [jMPC Documentation](https://jonathancurrie.github.io/jMPC/) for details on building, tuning and deploying fast model predictive controllers using MATLAB!

#### Downloading jMPC
The best way to get jMPC is to clone the master branch from GitHub (this page!) using git. I like [GitKraken](https://www.gitkraken.com/) which makes it easy to use git without the command line. Once you have git/GitKraken/some other git client, simply click **Clone or download** (above, green button) and copy the address of this repository, and clone it to your computer. This way each time I push updates to the master branch, you can simply pull them down without having to redownload the entire jMPC package again! 

If you don't use git, and don't want to learn (remember its easy and you should use it!), simply click **Clone or download** and click **Download ZIP** and save jMPC somewhere you can find it.

#### Installing jMPC
Once you have cloned or downloaded jMPC to your PC, simply open MATLAB and navigate in MATLAB to the directory where you have placed jMPC (hopefully somewhere permanent). Right click on `jMPC_Install.m` and click Run. Follow the prompts (Yes 'Y' is the normal response to every question) to install jMPC - easy!

#### Using jMPC
The best way to start using jMPC is to have a look at the [Examples](https://jonathancurrie.github.io/jMPC/examples/) on the jMPC Wiki. There are lots of problem and code examples (which all work) as well as helpful definitions. 

#### License
jMPC is released under the 3-clause BSD license, as detailed [here](https://jonathancurrie.github.io/jMPC/license/). It is free software, and is released as an open-source package.
