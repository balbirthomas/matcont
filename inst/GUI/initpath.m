function initpath
    % Was 5 bare relative addpath('subdir') calls, relying on the
    % caller (matcont.m) having cd()'d into GUI/ first, then cd()'ing
    % back out afterward. Confirmed via a real user run that this
    % breaks under Octave: unlike MATLAB (which resolves addpath's
    % argument to an absolute path immediately), Octave stores a
    % relative path-list entry as-given and re-validates/purges it
    % against the CURRENT directory on every subsequent cd() call - so
    % each of these 5 entries got silently dropped ("No such file or
    % directory") the moment matcont.m cd()'d back to the working
    % directory, leaving MATCONTGUI unresolvable. Build absolute paths
    % from this file's own location instead (self-locating via
    % mfilename, so it no longer depends on the caller's cwd at all) -
    % same fix pattern already used throughout init.m.
    guidir = fileparts(mfilename('fullpath'));
    addpath(fullfile(guidir, 'ComputationConfigurations'));
    addpath(fullfile(guidir, 'DataBrowser'));
    addpath(fullfile(guidir, 'SettingModel'));
    addpath(fullfile(guidir, 'DiagramOrganizer'));
    addpath(fullfile(guidir, 'GUIHomotopy'));
    % GUI/OctaveCompat/ (EventedHandle.m etc.) didn't exist in the
    % original MATLAB source, so it was never in this list - but every
    % '< handle' class was converted to '< EventedHandle' during the
    % Octave port (see EventedHandle.m's own comment), so it's now a
    % real, unconditional dependency of the classdef hierarchy under
    % *both* MATLAB and Octave, not an Octave-only shim directory.
    % Confirmed missing via a real user run of the actual matcont()
    % entry point: every one of my own test scripts this session added
    % it manually via addpath(genpath(...)), masking that initpath()
    % itself never did - matcont() failed with "class not found:
    % EventedHandle" the moment MATCONTGUI() tried to construct a
    % Session (a '< EventedHandle' class) with only this function's
    % other 5 addpath calls applied.
    addpath(fullfile(guidir, 'OctaveCompat'));
end