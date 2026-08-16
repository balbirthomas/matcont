function succes = init_sbmltoolbox()
% INIT_SBMLTOOLBOX initialize SBML libraries
%
% Best is if the user installs libSBML and SBMLToolbox on the PC
% from the official sources
% see documentation
% (1) libSBML
%   http://sbml.org/Software/libSBML/docs/cpp-api/libsbml-installation.html
%   (make sure to configure the interface for MATLAB)
% (2) SBML Toolbox
%   http://sbml.org/Software/SBMLToolbox/docs/ManualV3.pdf
%   (on some systems, the installer must be run from that MATLAB command
%   line)
%
% In the case of a 32-bits windows computer, another option is to 
% download a directory win32 into matcont<version>\SBML .
% This directory contains all the necesary libaries for the import to work
% and can be obtained from http://sourceforge.net/projects/matcont/
% see files -> matcont -> matcont<version>.
%

    % try it, if it works, libsbml and SBML Toolbox is working
    succes = test_libsbml();

    if ~succes
        % no succes, but not all is over, check if libs are locally installed
        % for instance, if on windows 32 bits, arch is win32
        % so the SBML libiraries can be installed in
        % matcont<version>/SBML/win32
        % for all arch, see 'doc computer'

        % get /SBML dir
        sbml_dir = mfilename('fullpath');
        sbml_dir = sbml_dir(1:end-length(mfilename));
        % get /SBML/win32 or /SBML/glnx86, see 'doc computer'
        sbml_lib_dir = fullfile(sbml_dir,computer('arch'));
        if exist(sbml_lib_dir, 'dir')
            % the path with libs exists
            addpath(genpath(sbml_lib_dir));
            % now try again
            succes = test_libsbml();
        end
        % we replace Substitute.m from the SBML Toolbox, make sure
        % our Substitute is taken
        addpath(sbml_dir);
    end

    if ~succes && exist('OCTAVE_VERSION', 'builtin')
        % Under Octave, libSBML's own bindings (TranslateSBML etc.) come
        % from the libsbml5-octave package and are already on the path
        % via Octave's own package-installed .oct search path - it's
        % SBMLToolbox's separate, pure-.m helper functions (like
        % GetAllParameters, used by test_libsbml() above) that aren't:
        % Debian's sbmltoolbox package installs them under
        % /usr/share/SBMLToolbox, which isn't on Octave's default path.
        %
        % Two things had to be got right here, found the hard way:
        %
        % 1. libsbml5-octave ships its own
        %    /usr/share/octave/site/m/libsbml5/getDefaultValues.m, called
        %    internally by TranslateSBML's compiled MEX code, and
        %    SBMLToolbox ships a different, incompatible function of the
        %    *same name* (MATLAB_SBML_Structure_Functions/
        %    structFieldnames/getDefaultValues.m, for a wholly unrelated
        %    purpose - constructing blank default SBML structs, not a MEX
        %    callback target). If that directory is prepended (addpath's
        %    default), it shadows libsbml5-octave's version and corrupts
        %    the TranslateSBML/getDefaultValues MEX call - confirmed to
        %    segfault Octave outright, not just error.
        %
        %    Fix: add every SBMLToolbox directory with '-end' (append,
        %    not prepend), so Octave's own already-correct default-path
        %    resolution for shared names keeps priority, while
        %    SBMLToolbox's uniquely-named functions remain reachable as
        %    a fallback. Do NOT "fix" this by re-addpath()-ing
        %    libsbml5-octave's own directory to force priority instead -
        %    that directory also contains a *different*
        %    TranslateSBML.m (a non-entry-point internal helper, not the
        %    compiled .mex), and prepending it shadows the real
        %    TranslateSBML entry point with that broken helper instead.
        %
        % 2. GetAllParameters (AccessModel/) calls into
        %    isValidSBML_Model (Validate_MATLAB_SBML_Structures/), which
        %    calls into isValidLevelVersionCombination
        %    (.../structFieldnames/), which calls into isIntegralNumber
        %    (Convenience/) - i.e. this needs several of SBMLToolbox's
        %    top-level directories, not just AccessModel/. Discovered
        %    incrementally by running against SBML/test.xml; if a future
        %    SBML/*.m call chain needs another top-level SBMLToolbox
        %    directory not listed here, add it the same way (append,
        %    never prepend, and verify against test.xml before trusting
        %    it - a segfault won't necessarily explain itself).
        deb_sbmltoolbox_dir = '/usr/share/SBMLToolbox';
        if exist(deb_sbmltoolbox_dir, 'dir')
            addpath(fullfile(deb_sbmltoolbox_dir, 'AccessModel'), '-end');
            addpath(fullfile(deb_sbmltoolbox_dir, 'Simulation'), '-end');
            addpath(fullfile(deb_sbmltoolbox_dir, 'MATLAB_SBML_Structure_Functions'), '-end');
            addpath(fullfile(deb_sbmltoolbox_dir, 'Validate_MATLAB_SBML_Structures'), '-end');
            addpath(fullfile(deb_sbmltoolbox_dir, 'MATLAB_SBML_Structure_Functions', 'structFieldnames'), '-end');
            addpath(fullfile(deb_sbmltoolbox_dir, 'Convenience'), '-end');
            succes = test_libsbml();
        end
        addpath(sbml_dir);
    end
    
    if ~succes
        % still no succes!
        % display some helpfull information to the user
        help('init_sbmltoolbox');
    end

end

function succes = test_libsbml()
% TEST_LIBSBML tries out a function of libsbml to look if it works

    % get sbml dir
    sbml_dir = mfilename('fullpath');
    sbml_dir = sbml_dir(1:end-length(mfilename));
    % try a libsbml function, if it works, we are ok
    succes = true;
    try
        test_file_name = fullfile(sbml_dir, 'test.xml');
        % TranslateSBML is a libSBML function
        model = TranslateSBML(test_file_name);
        % GetAllParameters is a SBML Toolbox function
        GetAllParameters(model);
    catch
        succes = false;
    end
    
end