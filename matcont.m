function matcont(varargin)
% Start up Matcont-GUI
%
% >>> matcont
% no arguments: GUI will load previous state
%
% >>> matcont clean
% one argument: GUI will load an empty state
%
% >>> matcont clean reset
% two arguments: GUI will first 'clear all' and then load an empty state to avoid any cached code.


MINIMALVERSION = '9.2';
VERSIONNAME = '2017a';
MINIMALVERSION_OCTAVE = '9.0';

% verLessThan('matlab', ...) errors outright under Octave ("package
% 'matlab' is not installed" - confirmed via direct testing, reported
% by a real user run of this exact entry point) - ver()/verLessThan()
% only know about installed packages, and Octave itself isn't
% registered as a 'matlab' package the way MATLAB registers itself.
% Compare against OCTAVE_VERSION() instead there; keep the original
% MATLAB-side check identical under real MATLAB.
if exist('OCTAVE_VERSION', 'builtin')
    if compare_versions(OCTAVE_VERSION(), MINIMALVERSION_OCTAVE, '<')
        for i = 1:1
            fprintf(2, 'octave version needs to be %s or higher\n', MINIMALVERSION_OCTAVE);
        end
        pause(2);
    end
elseif (verLessThan('matlab', MINIMALVERSION))
    for i = 1:1
        fprintf(2, 'matlab version needs to be %s (%s) or higher\n', MINIMALVERSION, VERSIONNAME);
    end
    pause(2);
end




%Same init as CL-version.
init();
workingpath = pwd(); %save working dir

% Was addpath('GUI') (relative) plus a cd()-into-GUI/-then-back dance
% around initpath() below - confirmed broken under Octave (see
% GUI/initpath.m's comment for the full mechanism: Octave purges
% relative path-list entries on cd(), unlike MATLAB). Absolute paths
% sidestep the problem entirely and don't need the cd() dance at all -
% GUI/initpath.m is now self-locating via mfilename.
addpath(fullfile(workingpath, 'GUI'));

try
    %execute path-init of GUI
    initpath();
catch
    %failure is an option if the script was run succesfully before, GUI can
    %then be started from anywhere. not just main-directory.
end

%Add importer for delay equations
addpath(fullfile(workingpath, 'Delay'));

%Start GUI
MATCONTGUI(nargin);

end
