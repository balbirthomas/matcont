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
        % libsbml5-octave ships its own
        % /usr/share/octave/site/m/libsbml5/getDefaultValues.m, called
        % internally by TranslateSBML's compiled MEX code, and
        % SBMLToolbox ships a different, incompatible function of the
        % *same name* several directories down (for the unrelated
        % purpose of constructing blank default SBML structs, not a MEX
        % callback target). addpath()'s default prepend behavior puts a
        % genpath()'d SBMLToolbox tree ahead of Octave's own default
        % path, so SBMLToolbox's version wins the name collision and
        % corrupts the TranslateSBML/getDefaultValues MEX call -
        % confirmed to segfault Octave outright, not just error.
        %
        % Fix: add the whole SBMLToolbox tree with '-end' (append, not
        % prepend), so Octave's own already-correct default-path
        % resolution for shared names keeps priority, while
        % SBMLToolbox's uniquely-named functions (GetAllParameters,
        % AnalyseSpecies, etc. - several call chains deep into
        % MATLAB_SBML_Structure_Functions/) remain reachable as a
        % fallback. Do NOT "fix" this by re-addpath()-ing
        % libsbml5-octave's own directory to force priority instead -
        % that directory also contains a *different* TranslateSBML.m (a
        % non-entry-point internal helper, not the compiled .mex), and
        % prepending it shadows the real TranslateSBML entry point with
        % that broken helper instead.
        deb_sbmltoolbox_dir = '/usr/share/SBMLToolbox';
        if exist(deb_sbmltoolbox_dir, 'dir')
            addpath(genpath(deb_sbmltoolbox_dir), '-end');
            succes = test_libsbml();
        end
        addpath(sbml_dir);
    end

    if succes && exist('OCTAVE_VERSION', 'builtin') && ~exist('syms', 'file')
        % SBML/gds_from_sbml.m (and the deprecated create_from_sbml.m)
        % use syms()/jacobian()/diff() from the Symbolic Math Toolbox.
        % Under Octave this comes from the separate octave-symbolic
        % package and needs an explicit pkg load (unlike MATLAB, where
        % a licensed toolbox's functions are just directly callable).
        try
            pkg('load', 'symbolic');
        catch
            % leave succes as-is; gds_from_sbml() will fail loudly and
            % specifically on the first syms() call if this didn't work
        end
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