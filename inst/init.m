function init()


%only disable these two warnings during continuation
warning('off', 'MATLAB:nearlySingularMatrix');
warning('off', 'MATLAB:singularMatrix');
% These MATLAB:* IDs don't match anything under Octave, so the two lines
% above are harmless no-ops there (as intended - see note below for why
% the Octave-side equivalents are deliberately left enabled).
if exist('OCTAVE_VERSION', 'builtin')
    % NOTE: deliberately NOT suppressing Octave:nearly-singular-matrix /
    % Octave:singular-matrix / Octave:singular-matrix-div here, even
    % though they're the direct Octave-side equivalents of the
    % MATLAB:nearlySingularMatrix/MATLAB:singularMatrix IDs suppressed
    % above. Unlike MATLAB, Octave's warning('off', ID) also prevents
    % lastwarn() from being set for that ID - and Continuer/newtcorr.m
    % (and other call sites) use lastwarn() as their actual control-flow
    % signal for detecting a singular Jacobian solve and rejecting that
    % candidate direction/step. Suppressing these here silently breaks
    % that detection and produces wrong (garbage-direction) results
    % instead of the intended "reject and try the next candidate"
    % behavior - confirmed by reproducing a wrong initial tangent vector
    % on Testruns/testadapt.m before reverting this suppression.
    %
    % MatCont ships its own odeget/odeset/debug (Continuer/) that
    % intentionally shadow Octave's built-ins of the same name; the path
    % order below ensures MatCont's own versions are the ones resolved,
    % so this warning is expected noise, not a bug.
    warning('off', 'Octave:shadowed-function');
    % MATLAB's `&`/`|` inside an if/while condition act like `&&`/`||`;
    % Octave supports that same compatibility behavior but warns about it.
    % The codebase relies on it throughout (e.g. Continuer/cont.m) - it
    % works correctly, so silence the advisory rather than rewrite ~500
    % files' worth of scalar boolean conditions.
    warning('off', 'Octave:possible-matlab-short-circuit-operator');
    % isstr()/strmatch() etc. are used throughout (MATLAB-era idiom);
    % Octave keeps them working but flags them "legacy". Silence for now -
    % a follow-up cleanup pass could migrate call sites to
    % ischar()/strcmp()/strncmp(), but that's a style change, not a
    % correctness fix, so it's deferred rather than done file-by-file here.
    warning('off', 'Octave:legacy-function');
    % MATLAB allows unambiguous abbreviated property names in set()/
    % uicontrol()/uitable() calls (e.g. 'Unit' for 'Units'); the GUI
    % relies on this shorthand pervasively (confirmed: 'Unit' alone
    % appears in a dozen+ GUI/DataBrowser files). Octave supports the
    % same abbreviation but warns about every use - silence it rather
    % than rewrite every abbreviated property name across ~200 files
    % for a purely cosmetic warning.
    warning('off', 'Octave:abbreviated-property-match');
    % Systems/standard.m is a deliberate TEMPLATE file (its content is
    % read as plain text and copied to build a real new system's .m
    % file, e.g. via GUI/systems_standalone.m/GUI/SysGUI.m - never
    % called as standard() itself), so its internal function name
    % ('odefile') intentionally does not match its filename
    % ('standard.m'). Every OTHER instance of this warning found during
    % this port was a genuine bug and got fixed by renaming (see
    % TODO.md's history) - this is the one deliberate exception, not a
    % precedent to stop checking new ones. Confirmed via a real user
    % seeing this warning on an ordinary System menu action
    % (which('standard.m') alone is enough to trigger it, just from
    % Octave's function-resolution touching the file).
    warning('off', 'Octave:function-name-clash');
end

% turn off all warnings: (old setting)
%warning off;



[list,val] = spparms;
spparms('default');
for i=1:length(list(:,1))
    if strcmp(list(i,:),'umfpack')
%             spparms('umfpack',0); %switch umfpack off, use v4solver
    end
end

% Was addpath(cd)/addpath([cd '/Continuer/']) etc. throughout this
% block - relied on the caller's current directory already being this
% file's own directory (true only for the historical "cd into the
% repo, run matcont" workflow). Broken for the equally-valid
% "addpath(this_directory); matcont" case (pwd() elsewhere), and for
% this file now living under a package's inst/ once installed via
% pkg install/pkg load, where the caller's cwd has no fixed relation
% to inst/ at all. Self-locate instead, matching the pattern already
% used below for the mex-compile step (and already used correctly by
% GUI/initpath.m - see its own comment for the same underlying Octave
% cd()-purges-relative-paths issue this sidesteps).
mcpath = fileparts(mfilename('fullpath'));

addpath(mcpath);
addpath(fullfile(mcpath, 'Continuer'));
addpath(fullfile(mcpath, 'Equilibrium'));
addpath(fullfile(mcpath, 'LimitCycle'));
addpath(fullfile(mcpath, 'PeriodDoubling'));
addpath(fullfile(mcpath, 'Systems'));
addpath(fullfile(mcpath, 'LimitPoint'));
addpath(fullfile(mcpath, 'Hopf'));
addpath(fullfile(mcpath, 'LimitPointCycle'));
addpath(fullfile(mcpath, 'NeimarkSacker'));
addpath(fullfile(mcpath, 'BranchPoint'));
addpath(fullfile(mcpath, 'BranchPointCycle'));
addpath(fullfile(mcpath, 'Homoclinic'));
addpath(fullfile(mcpath, 'HomoclinicSaddleNode'));
addpath(fullfile(mcpath, 'HomotopySaddle'));
addpath(fullfile(mcpath, 'HomotopySaddleNode'));
addpath(fullfile(mcpath, 'HomotopyHet'));
addpath(fullfile(mcpath, 'Heteroclinic'));
addpath(fullfile(mcpath, 'MultilinearForms'));
addpath(fullfile(mcpath, 'Help'));
addpath(fullfile(mcpath, 'LimitCycleCodim2'));
addpath(fullfile(mcpath, 'SBML'));
addpath(fullfile(mcpath, 'Lyapunov'));
addpath(fullfile(mcpath, 'Testruns'));
addpath(fullfile(mcpath, 'Testruns', 'TestSystems'));

% Find and go to correct directory (class directory)
p = fullfile(mcpath, 'LimitCycle');
curdir = cd;
cd(p);

% Compile the c-files (optimized)
if ~(exist(strcat('BVP_LC_jac.',mexext),'file'))
if ~isempty(regexp(mexext,'64','match'))
    mex -largeArrayDims -O BVP_LC_jac.c;
    mex -largeArrayDims -O BVP_PD_jac.c;
    mex -largeArrayDims -O BVP_BPC_jacC.c;
    mex -largeArrayDims -O BVP_BPC_jacCC.c;
    mex -largeArrayDims -O BVP_LPC_jac.c;
    mex -largeArrayDims -O BVP_NS_jac.c;
    mex -largeArrayDims -O BVP_LCX_jac.c;
else
    mex -O BVP_LC_jac.c;
    mex -O BVP_PD_jac.c;
    mex -O BVP_BPC_jacC.c;
    mex -O BVP_BPC_jacCC.c;
    mex -O BVP_LPC_jac.c;
    mex -O BVP_NS_jac.c;
    mex -O BVP_LCX_jac.c;
end
end


% Return to directory we started in
cd (curdir);

global MC;
MC = [];
clear MC;
