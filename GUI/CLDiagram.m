classdef CLDiagram
    
    properties
        path
        name
    end
    
    
    methods
        function obj = CLDiagram(diagramspath, diagramname)
            assert(exist(diagramspath, 'dir') ~= 0, 'diagramsdirectory does not exist')
            obj.path = fullfile(diagramspath, diagramname);
            
            if (exist(obj.path, 'dir') ~= 7)
                mkdir(obj.path);
            end
            
            obj.name = diagramname;
            
        end
        
        function p = getDiagramsPath(obj)
            [p, ~, ~] = fileparts(obj.path);
        end
        function p = getPath(obj)
           p = obj.path; 
        end
        
        function n = getName(obj)
           n = obj.name; 
        end
        
        function list = getSolutionNames(obj)
            list = obj.getSolutionList(obj.path);
        end
         function list = getCleanSolutionNames(obj)
            list = cellfun(@(x) {x(1:end-4)}, obj.getSolutionNames());  %remove .mat extension
        end       
        function path = suggestDefaultFile(obj, pointlabel, curvelabel, maxnumber)
            names = obj.getSolutionNames();
            pattern = [sprintf('^%s_%s', pointlabel, curvelabel), '\(\d+\).mat$'];
            
            k = length(names);
            while k >= 1 && isempty(regexp(names{k}, pattern, 'ONCE'))
               k = k - 1; 
            end
            if k < 1
                num = 1;
            else
                ii = find(names{k} == '(');
                num = str2double(names{k}(ii(end)+1:end-5)) + 1; %remove .mat
                if num > maxnumber
                   num = 1; 
                end
            end
            path = fullfile(obj.path, sprintf('%s_%s(%i).mat', pointlabel, curvelabel, num));
        end
        
        function [solutions, loadednames] = getSolutions(obj, livepath, liveobj)
            % Was a single unconditional cellfun(@(x) CompSolution.
            % load(x), paths) - one genuinely unloadable file used to
            % crash this whole listing, blocking the user from viewing
            % ANY curve in the diagram. Reported by a real user
            % clicking "View Result" right after a normal compute.
            % Root-caused two distinct ways a saved file can fail to
            % reload under Octave, both confirmed directly:
            %  1. Any .mat saved by real MATLAB with an embedded
            %     function handle or classdef object - Octave's load()
            %     cannot deserialize that at all ("load: invalid
            %     function handle type"). MatCont ships example diagram
            %     data saved exactly this way, e.g. Systems/MorrisLecar/
            %     diagram/H_H(1).mat, dated long before this port and
            %     untouched by it - permanently unloadable under Octave,
            %     no fix possible from MatCont's own code (same root
            %     cause as Session.m's save/load gap - see its comment).
            %  2. A .mat saved by *this* codebase under Octave still
            %     fails differently: CompSolution's constructor calls
            %     settings.copy(), but 'settings' comes back from load()
            %     as an inert struct, not a live CLSettings object (see
            %     Session.m's loadFromFile() for the general mechanism),
            %     so construction itself throws ("structure has no
            %     member 'copy'") - meaning even the user's own,
            %     just-computed, perfectly-valid curve fails to reload.
            %
            % (2) has a real fix, not just a graceful skip: if this
            % diagram's directory contains the path of the CURRENTLY
            % LIVE, in-memory solution (session.solutionhandle.solution -
            % kept alive there since the moment it was computed, fully
            % functional, no serialization ever needed), use that
            % object directly instead of pointlessly reloading it from
            % disk. Callers pass it as livepath/liveobj; omit both to
            % just load everything from disk (matches the old
            % behavior, still needed for the plain-listing use case in
            % GUIPlotConf.m).
            %
            % (1) has no real fix - skip and warn per-file instead, so
            % one bad legacy file doesn't take down the whole browser.
            % loadednames is returned alongside so
            % CLSolutionBrowserModel.initList() can build its own name
            % list from the same filtered set, keeping the two lists
            % index-aligned (see that function).
            if nargin < 3
                livepath = ''; liveobj = [];
            end
            names = obj.getSolutionNames();
            paths = cellfun(@(x) fullfile(obj.path, x), names, 'UniformOutput', false);
            solutions = {};
            loadednames = {};
            for i = 1:numel(paths)
                try
                    if ~isempty(livepath) && strcmp(paths{i}, livepath)
                        solutions{end+1} = liveobj; %#ok<AGROW>
                    else
                        solutions{end+1} = CompSolution.load(paths{i}); %#ok<AGROW>
                    end
                    loadednames{end+1} = names{i}; %#ok<AGROW>
                catch err
                    fprintf(2, 'Skipping unloadable solution file (%s): %s\n', paths{i}, err.message);
                end
            end
        end
        
        function [s, message] = renameSolution(obj, session, oldname, newname, solution)
            
            if ismember(newname, obj.getCleanSolutionNames())
                s = 0;
                message = 'Name already exists in Diagram';
                return;
            end
            [s, message] = movefile(fullfile(obj.path, [oldname '.mat']), fullfile(obj.path, [newname '.mat']) ,'f');
            
            if s
               session.pointloader.renaming(fullfile(obj.path, [oldname '.mat']), fullfile(obj.path, [newname '.mat']));
               
               if session.hasDiagram() && strcmp(session.getDiagram().getPath(), obj.getPath()) && strcmp(session.getSolutionHandle().getSolutionName(), oldname)
                   session.solutionhandle.solutionpath = fullfile(obj.path, [newname '.mat']);
                   session.notify('solutionChanged');
               end
               
            end
            
            

            
        end
        
        function deleteSolution(obj, session, name)
            
            %DELETE BUGFIX// this fixes some issues on windows systems.
            movefile(fullfile(obj.path, [name '.mat']), fullfile(obj.path, 'dummy') ,'f');
            delete(fullfile(obj.path, 'dummy')); 
            %%%% END BUGFIX
            
            if session.hasDiagram() && strcmp(session.getDiagram().getPath(), obj.getPath()) && strcmp(session.getSolutionHandle().getSolutionName(), name)
                session.changeState(session.getSystem(), obj, [], []);
            end
                
        end
        
        function labels = getSolutionLabels(obj, pointloader)
            names = obj.getSolutionNames();
            paths = cellfun(@(x) fullfile(obj.path, x), names, 'UniformOutput', false);
            if isempty(pointloader)
               labels =  cell(1, length(paths)); 
            else
               labels = cellfun(@(x) pointloader.getLabel(x), paths, 'UniformOutput', false);
            end
        end
        
        %{
        function plotdim(obj, dim)
        end
        function plot(obj);  obj.plotdim(2); end
        function plot3(obj);  obj.plotdim(3); end
        %}
    end

    methods(Static)
        function diagramlist = getDiagramList(path)
            files = sortfiles(dir(path));
            names = {files.name};
            names = names([files.isdir]);

            diagramlist = {};

            for i = 1:length(names)
                if ~strcmp(names{i}(1) , '.')
                    diagramlist{end+1} = names{i};
                end
            end
        end
        function list = getSolutionList(path)
            files = sortfiles(dir(path));
            list = {files.name};
            list = list(cellfun(@(x) ~isempty(regexp(x, '\.mat$', 'ONCE')), list));            
            
        end
        
    end
    
end

function files = sortfiles(files)
[~, ii] = sort([files.datenum]);
files = files(ii);
end

