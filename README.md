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

This repository provides an unofficial GNU Octave port of MatCont7p6, packaged as a standard `pkg`-installable Octave package. Both the interactive GUI (`matcont`) and the headless command-line continuation engine (`cont`, `contset`, `init_EP_EP`, ...) that the GUI itself is built on are included and ported - `CL_MATCONT` users can use this exactly as they would the original MATLAB `cont()`-based workflow, and GUI users get the same menus, dialogs, and Starter/Continuer/plot windows as original MatCont. Bugs in this port must not be reported against MatCont7p6 unless they are reproducible using the official version under MATLAB. You may use the github issue tracker to report bugs for this unofficial port.

### Differences from original MatCont7p6

Testing across this port found two user-visible behavioral differences from running the same MatCont7p6 under MATLAB, both consequences of permanent differences between Octave and MATLAB rather than anything specific to this port's own code:

- **Session state does not persist across an Octave restart.** Original MatCont auto-saves your current system/settings selection on every close and restores it on the next launch. Octave's `save()`/`load()` cannot round-trip a `classdef` object as a live object the way MATLAB's can (a permanent gap in Octave's classdef implementation, not something a port can work around) - so under Octave, every launch starts from a clean slate; select your system again each time. Your actual computed curves/diagrams (saved separately, as plain data) are never affected by this.
- **A plot window's Range display doesn't auto-track manual toolbar pan/zoom.** Octave's `pan()`/`zoom()` don't implement MATLAB's "mode behavior object" API (the mechanism original MatCont uses to keep the Range fields in sync with what you've dragged/scrolled to). Typing into the Range fields directly, "Extents: Automatic", and the continuation/plotting itself are all unaffected - after a manual pan/zoom, use the plot window's own `MatCont` menu > `Fit Range` to snap the view back to your data.

No other functional differences are known; every curve/bifurcation type in MatCont's Type menu, the system/userfunction editors, and the delay-equation importer have been tested against this port.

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

### Command-line usage examples

These use the headless CL-level continuation engine directly - no GUI needed. Both are drawn from this port's own validation suite; see `inst/Testruns/` for many more.

#### Example: equilibrium continuation to a Hopf bifurcation

Continues a curve of equilibria of the `adaptx` system, starting from the origin, until it finds a Hopf bifurcation point:

```octave
pkg load matcont           % or: addpath(fullfile(pwd, 'inst')) from a git checkout

[x0, v0] = init_EP_EP(@adaptx, [0; 0; 0], [-10; 1], [1]);
opt = contset;
opt = contset(opt, 'Singularities', 1);
[x, v, s, h, f] = cont(@equilibrium, x0, [], opt);

for i = 1:numel(s)
  printf('%s at point %d\n', strtrim(s(i).label), s(i).index);
end
```

This computes a 300-point curve and reports a Hopf point (`H`) at index 117, where the free parameter `alpha = 1.000002` - matching the worked example in the MatCont manual (`inst/Help/node62.html`).

#### Example: limit cycle continuation through two fold bifurcations

Continues a curve of equilibria of the Morris-Lecar neuron model (`MorrisLecar`, shipped with this package - also loadable in the GUI) to find its second Hopf point, then branch-switches to continue the resulting family of limit cycles, tracking two limit point of cycles (fold) bifurcations along the way:

```octave
pkg load matcont

C=20; VK=-84; gK=8; VCa=120; gCa=4.4; VL=-60; gL=2;
v1=-1.2; v2=18; v3=2; v4=30; phi=0.04; Iapp=0;
p = [C; VK; gK; VCa; gCa; VL; gL; v1; v2; v3; v4; phi; Iapp];
x0 = [-60; 0];

% Equilibrium continuation, varying Iapp (parameter 13)
% (contset() takes exactly one name/value pair per call - chain calls to
% set several options, as below)
opt = contset;
opt = contset(opt, 'Singularities', 1);
opt = contset(opt, 'MaxNumPoints', 2000);
opt = contset(opt, 'MaxStepsize', 1);
[x0e, v0e] = init_EP_EP(@MorrisLecar, x0, p, [13]);
[xe, ve, se, he, fe] = cont(@equilibrium, x0e, [], opt);

% Find the second (last) Hopf point on the curve
hopf_idx = find(strcmp(strtrim({se.label}), 'H'), 1, 'last');
printf('Second Hopf: Iapp = %.6f\n', xe(end, se(hopf_idx).index));

% Branch-switch to limit cycle continuation from that Hopf point
x1 = xe(1:2, se(hopf_idx).index);
pp = p; pp(13) = xe(end, se(hopf_idx).index);
[x0lc, v0lc] = init_H_LC(@MorrisLecar, x1, pp, [13], 1e-6, 40, 4);
optlc = contset(opt, 'MaxNumPoints', 200);
optlc = contset(optlc, 'Adapt', 1);
optlc = contset(optlc, 'MaxStepsize', 5);
optlc = contset(optlc, 'FunTolerance', 1e-6);
optlc = contset(optlc, 'VarTolerance', 1e-6);
[xlc, vlc, slc, hlc, flc] = cont(@limitcycle, x0lc, v0lc, optlc);

for i = 1:numel(slc)
  printf('%s at point %d\n', strtrim(slc(i).label), slc(i).index);
end
```

This finds two limit point of cycles (`LPC`) bifurcations along a 200-point limit-cycle curve, at parameter values `Iapp ≈ 212.02` and `Iapp ≈ 216.90`.
