# MatCont

A Matlab Toolbox for Numerical Bifurcation Analysis of continuous-time and smooth ODEs

MatCont is a Matlab software project for the numerical continuation and bifurcation study of continuous-time (ODE) and discrete-time (Map) parameterized dynamical systems. Leaders of the project are Willy Govaerts (Gent,B) and Yuri A. Kuznetsov (Utrecht,NL) and Hil G.E. Meijer (UT, Enschede, NL).

Publish a paper using our software? That's great. Please do us a favour and cite: New features of the software MatCont for bifurcation analysis of dynamical systems. A. Dhooge, and W. Govaerts, Yu.A. Kuznetsov, H.G.E. Meijer and B. Sautois, MCMDS 2008, Vol. 14, No. 2, pp 147-175, https://www.tandfonline.com/doi/full/10.1080/13873950701742754

In case you're stuck, use the forum, but to get a good answer provide:

What command do you give when this appears? Provide the exact steps (not all code, a simple example will suffice).
Indicate whether you use the GUI or CL version. Also Matlab-version and Operating System may help.
We hope you followed the tutorial(s)?
See MatContM for discrete-time maps.

## GNU Octave Port

This repository provides a GNU Octave port, packaged as a standard `pkg`-installable Octave package.

### Installation

Releases are identified by git tag (`vX.Y.Z`, e.g. `v7.6.1`); replace `X.Y.Z` below with the latest one. Find it on the repository's [tags page](https://github.com/balbirthomas/matcont/tags), or from the command line:

```
git ls-remote --tags --sort=-v:refname https://github.com/balbirthomas/matcont.git | head -1 | sed 's#.*refs/tags/##'
```

#### Install from a GitHub release

```
pkg install https://github.com/balbirthomas/matcont/releases/download/vX.Y.Z/matcont-X.Y.Z.tar.gz
```

or, directly from the tagged source archive - works for any tag, no separate release asset needed (see the [releases page](https://github.com/balbirthomas/matcont/releases) instead if you'd rather browse release notes than tags directly):

```
pkg install https://github.com/balbirthomas/matcont/archive/refs/tags/vX.Y.Z.tar.gz
```

Then, in Octave:

```
pkg load matcont
matcont          % launches the GUI
```

CL-level functions (`cont`, `contset`, `init_EP_EP`, ...) are also available right after `pkg load matcont`, without launching the GUI.

#### Run from a git checkout without installing

```
git clone https://github.com/balbirthomas/matcont.git
cd matcont
octave
```

Then, in Octave:

```
addpath(fullfile(pwd, 'inst'))
matcont          % launches the GUI
```

(use an absolute path here, not the bare relative `addpath('inst')` - Octave, unlike MATLAB, re-validates relative path-list entries against the current directory on every subsequent `cd()`, which MatCont's own startup does internally; a relative entry gets silently dropped with a console warning partway through, though core functionality is unaffected either way)

This also makes the CL-level functions available directly, and lets you run the example scripts under `inst/Testruns/` (e.g. `testadapt`) to check that everything is working correctly.
