classdef ContCurve < CompSolution
    
    properties
        x = [];
        v = [];
        s = [];
        h = [];
        f = [];
    end
    
    properties(Hidden)
        globals = struct();
        outputinterpret = [];
        initUsed = '';
    end
    
    methods
        function obj = ContCurve(settings, compbranch, x, v, s, h, f, globals)
            obj = obj@CompSolution(settings, compbranch);
            
            obj.x = x;
            obj.v = v;
            obj.s = s;
            obj.h = h;
            obj.f = f;
            
            obj.initUsed = compbranch.getLabel();
            
            if nargin < 8
                for globalvar = compbranch.getGlobalVars()
                    eval(sprintf('global %s; obj.globals.%s = %s;', globalvar{1}, globalvar{1}, globalvar{1}));
                    eval(sprintf('global %s; %s = []; clear %s', globalvar{1}, globalvar{1}, globalvar{1}));  %TMP, remove global vars as a test
                end
            else
                obj.globals = globals;
            end
            obj.outputinterpret = compbranch.getOutputInterpreter();
            
        end
        
        function restoreGlobals(obj)
            names = fieldnames(obj.globals);
            for i = 1:length(names)
                eval(sprintf('global %s; %s = obj.globals.%s;', names{i}, names{i}, names{i}));
            end
        end
        
        function switches = listSwitches(obj, verbose)
            if nargin < 2
                verbose = false;
            end
            if verbose
               switches = obj.listAllSwitches(); 
            else
                switches = obj.listSpecialSwitches();
            end
        end
        
        function switches = listAllSwitches(obj)    
            switches = CLCompSwitches();
            
            for index = 1:size(obj.x,2)
                [coord, param, period] = obj.outputinterpret.getPoint(obj, index);
                data = struct('npoint', index, 'coord', coord, 'param', param, 'period', period, 'detect', [], 'toString', @(s) [mat2str(s.coord) ' | ' mat2str(s.param)]);
                switches.addSwitch('..', '', @() obj.switchAtPoint(index), data);
            end
        end
        
        function switches = listSpecialSwitches(obj)
            switches = CLCompSwitches();
            for k = 1:length(obj.s)
                [coord, param, period] = obj.outputinterpret.getPoint(obj, obj.s(k).index);
                data = struct('npoint', obj.s(k).index, 'coord', coord, 'param', param, 'period', period, 'detect', obj.s(k), 'toString', @(s) [mat2str(s.coord) ' | ' mat2str(s.param)]);
                switches.addSwitch(strip(obj.s(k).label), obj.s(k).msg, @() obj.switchAtPoint(obj.s(k).index), data);
            end
        end
        
        
        
        function [a, b, c] = interpret(obj)
            [a, b, c] = obj.outputinterpret.interpret(obj, obj.settings, obj.compbranch);
        end
        function m = getStructInterpreter(obj)
            [m, ~, ~] = obj.outputinterpret.interpret(obj, obj.settings, obj.compbranch);
        end
        
        function [b, msg] = showTable(obj, windowname, session)
            if nargin < 3
                session = [];
            end
            b = 1; msg = '';
            if nargin < 2
                windowname = '';
            end
            GUIContCurveTable.previewPanel(obj, windowname, session)
            
            
        end
        
        
        function [ntst, ncol] = getDiscretization(obj)
            ntst = 0; ncol = 0;
            
            names = fieldnames(obj.globals);
            
            for i = 1:length(names)
                if isfield(obj.globals.(names{i}), 'ntst')
                    ntst = obj.globals.(names{i}).ntst;
                    ncol = obj.globals.(names{i}).ncol;
                    return;
                end
            end
        end
        
        function settings = switchAtPoint(obj, index)
            
            s_indices = [obj.s.index];
            
            ii = find(s_indices == index, 1);
            
            settings = obj.settings.copy();
            [coord, param, ~, meta] = obj.outputinterpret.getPoint(obj, index);
            settings.setValue('coord', coord);
            settings.setValue('parameters', param);
            
            default_pt = obj.compbranch.getDefaultPointType();
            
            if ~isempty(ii)
                obj.s(ii).data.meta = meta;
                settings.setValue('IP', obj.s(ii));
                odesys = obj.settings.system;
                if any(strcmp(odesys.getUFLabels(), strip(obj.s(ii).label)))
                    settings.getSetting('IP').assignInternalLabel(default_pt);
                elseif any(strcmp({'99', '00'}, strip(obj.s(ii).label)))
                    settings.getSetting('IP').assignInternalLabel(default_pt);
                    settings.getSetting('IP').assignLabel(default_pt);
                end                
            else
                settings.IP.set(default_pt);
            end
            
            
            settings.getSetting('IP').setSource(ContCurveFacade(obj, index));
            
        end
        
        function save(obj, filename)
            loaderfunction = obj.getFileLoader();
            % Was 'loader', @(dat) loaderfunction(dat) - a raw function
            % handle, which Octave's save() cannot serialize in any
            % format at all (confirmed: "save: wrong type argument
            % 'function handle'"). Unlike Session.m's windowrestore
            % (genuinely unreconstructable nested closures, safe to
            % just drop), loaderfunction is always a named static-
            % method reference (@ContCurve.loader) here, never an
            % anonymous closure - func2str()/str2func() round-trips it
            % cleanly (confirmed via direct testing), so it's saved as
            % a string and reconstructed on load instead of dropped -
            % this is on the critical path for loading any saved curve
            % (CompSolution.load() calls data.gui.loader(data)), so
            % simply stripping it the way sanitize_for_save() strips
            % other, genuinely-droppable handles would break loading
            % entirely.
            data = struct('x', obj.x, 'v', obj.v, 's', obj.s, 'h', obj.h, 'f', obj.f, 'globals', obj.globals, 'initUsed', obj.initUsed, 'gui', struct('settings', obj.settings, 'compbranch', obj.compbranch, 'compbranchclass', class(obj.compbranch), 'loader', func2str(loaderfunction)));
            % obj.settings (a CLSettings) separately carries its own
            % embedded function handles (every setting's
            % InputRestriction.{validator,adjuster,tostring,
            % guirenderer} - see GUI/OctaveCompat/sanitize_for_save.m's
            % comment) which are NOT reconstructable this way and are
            % safe to drop (freshly re-attached whenever a settings
            % structure is (re)configured, same as for session.mat).
            % Sanitizing the whole struct after building it (with
            % 'loader' already a plain string, not a handle, by this
            % point) strips those without touching 'loader'.
            %
            % compbranchclass (the class name of obj.compbranch, e.g.
            % 'ContConf_EP') is new, plain-string data saved purely so
            % loader() can revive a live compbranch/settings pair under
            % Octave after a restart - see loader()'s own comment for
            % why it's needed and how it's used. Harmless/unused under
            % real MATLAB, where obj.settings/obj.compbranch round-trip
            % as live objects natively and loader() never needs it.
            data = sanitize_for_save(data);
            save('-mat', filename, '-struct', 'data')
        end
        
        function pr = getPreviewRenderer(obj)
            pr = GUIPreviewRendererContCurve();
        end
        
        

    end
    
    methods(Access=protected)
        function l = getFileLoader(~)
            l = @ContCurve.loader;
        end
        
    end
    methods(Static)
        function obj = loader(data)
            settings = data.gui.settings;
            compbranch = data.gui.compbranch;
            if ~isobject(settings) || ~isobject(compbranch)
                [settings, compbranch] = ContCurve.reviveGuiState(data);
            end
            obj = ContCurve(settings, compbranch, data.x, data.v, data.s, data.h, data.f, data.globals);
        end

        function [settings, compbranch] = reviveGuiState(data)
            % Octave's save()/load() cannot round-trip a classdef
            % object as a live object (no equivalent of MATLAB's native
            % object (de)serialization - see Session.m's
            % loadFromFile()'s own comment for the fuller explanation
            % of the same underlying gap). Under Octave, data.gui.
            % settings/compbranch therefore come back from load() as
            % inert nested structs, not live CLSettings/ContConf_*
            % objects - confirmed directly: reloading ANY curve saved
            % under Octave (by this port's own GUI, in an earlier
            % process) failed with "structure has no member 'copy'"
            % inside CompSolution's constructor (settings.copy()),
            % making every previously-computed curve permanently
            % unviewable/unswitchable-from as soon as the Octave
            % process that computed it exited - a real, reproducible
            % regression found while validating this port, not a
            % MATLAB-vs-Octave numerical difference (the underlying
            % x/v/s/h/f data was always intact on disk).
            %
            % Rather than attempt a byte-for-byte revival of the exact
            % stale object graph (settings' own sub-objects - each
            % individual CLSetting - are ALSO struct-ified recursively,
            % so a naive obj.copy() can't work on them either), rebuild
            % fresh LIVE instances of the right *type*:
            %  - compbranch is a stateless per-curve-type descriptor
            %    (same class instance shape reused for every curve of
            %    that type - see e.g. ContConf_EP), so re-instantiating
            %    the class named in compbranchclass (plain string data,
            %    saved alongside for exactly this purpose - see
            %    save()) is exactly equivalent to the original.
            %  - settings is rebuilt via that fresh compbranch's own
            %    configureSettings() - the same call a brand new
            %    computation of this curve type uses to build its
            %    settings from scratch - then reattached to a freshly
            %    loaded, live CLSystem for this curve's system (same
            %    'CLSystem(path).mat' pattern Session.m's
            %    loadFromFile() already uses for the same purpose).
            %    This is NOT a byte-for-byte revival of the exact
            %    settings this curve was originally computed with -
            %    this specific curve's own MaxStepsize/MaxNumPoints/
            %    etc. choices are genuinely gone, unrecoverable under
            %    Octave - but everything switchAtPoint()/plotdim()
            %    actually need from settings after loading (system,
            %    curve type, a blank IP to fill in from this curve's
            %    own already-intact x/v/s/h/f) is present and correct.
            %
            % Curve files saved before this fix existed have no
            % compbranchclass field at all (nothing here to revive
            % from) and stay permanently unloadable via the GUI browser
            % - same accepted fallback Session.m already uses for its
            % own old-format session.mat case. Only curve files saved
            % by this fixed code (going forward) round-trip.
            if ~isfield(data.gui, 'compbranchclass')
                error('ContCurve:legacyFile', ['solution file predates curve-reload support and cannot be revived ', ...
                    '(no compbranchclass saved) - recompute this curve to get a reloadable file']);
            end
            compbranch = feval(str2func(data.gui.compbranchclass));
            settings = CLSettings();
            % 'system' lives inside settings.fields (installSetting()
            % stores it there directly - see CLSettings.installSetting())
            % and settings.system only worked as a shorthand for
            % settings.fields.system via CLSettings' own subsref
            % override on the (now-gone) live object; the struct
            % Octave's save()/load() hands back exposes only the real
            % property layout, not that virtual shorthand.
            sysname = data.gui.settings.fields.system.name;
            system = CLSystem([sysname, '.mat']);
            settings.installSetting('system', system);
            % 'system' must be installed before configureSettings() -
            % configureSettings() (via setupUF()) reads settings.system
            % immediately to set up userfunction settings, matching the
            % order every other real caller of configureSettings()
            % already uses (e.g. LegacySolutionLoader.m, which revives
            % settings the same way for the older, non-'gui'-field
            % legacy file format).
            compbranch.configureSettings(settings);
        end
    end

end
