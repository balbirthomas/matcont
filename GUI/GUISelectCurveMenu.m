classdef GUISelectCurveMenu < handle

    properties
        handle
        eventlistener
        menuitems = []
    end

    methods
        function obj = GUISelectCurveMenu(parent, session , branchmanager, varargin)

            obj.handle = uimenu(parent, 'Label' , 'Curve', 'DeleteFcn' , @(o,e) obj.destructor()  , varargin{:});

            curvetypes = {'O', '-', 'LyapExp', '-', 'EP', '-', 'LC', '-', 'H', 'LP', '-', 'PD', 'LPC', 'NS', '-', 'BP', 'BPC', '-', ...
                'Hom', 'HSN', '-', 'ConnecHom', 'ConnecHSN', 'HTHom', 'HTHSN', '-', 'ConnecHet', 'HTHet', 'Het'};

            obj.menuitems = {};
            for k = 1:length(curvetypes)
               label = curvetypes{k};
               if ~strcmp(label, '-')
                   separate = k-1 >= 1 && strcmp(curvetypes{k-1}, '-');
                   fullname = DefaultValues.CURVENAMES.(label);
                   h = uimenu(obj.handle, 'Label', fullname, 'Separator', CLbool2text(separate), 'UserData', struct('label', label, 'fullname', fullname), 'Enable', 'off');
                   obj.menuitems{end+1} = h;
               end
            end

            % Was [a, b] bracket-concatenation of two listener objects
            % into an object array - Octave cannot concatenate classdef
            % handle objects that way (confirmed: same
            % "wrong type argument 'object'" error as LayoutNode.m's
            % vertcat() bug). A cell array is equivalent here since
            % it's only ever iterated, never indexed as a true object
            % array.
            obj.eventlistener = {branchmanager.addlistener('newlist' , @(o,e) obj.configure(session,branchmanager)), ...
                                 branchmanager.addlistener('selectionChanged' , @(o,e) obj.configure(session,branchmanager))};
            obj.configure(session, branchmanager);

        end

        function destructor(obj)
           for i = 1:numel(obj.eventlistener)
               delete(obj.eventlistener{i});
           end
           delete(obj);
        end

        function configure(obj, session, branchmanager)
            list = branchmanager.getCompConfigs();
            len = length(list); 
            selectedIndex =  branchmanager.getSelectionIndex();

            % obj.menuitems{i} is a uimenu graphics handle - Octave's
            % are old-style plain numeric doubles, not dot-accessible
            % objects like modern MATLAB's, so .UserData/.Enable/.Label
            % below are all get(...,'...') instead.
            for i = 1:length(obj.menuitems)
                itemdata = get(obj.menuitems{i}, 'UserData');
                set(obj.menuitems{i}, 'Enable', 'off', 'Label', itemdata.fullname, 'Callback' , [], 'Checked', 'off');
                % check from here that LyapExp curve type is always off

                for branchIndex = 1:len
                    branch = list{branchIndex};
                    selected = branchIndex == selectedIndex;
                    if strcmp(itemdata.label, branch.getSolutionLabel()) && strcmp(get(obj.menuitems{i}, 'Enable'), 'off')
                        if any(strcmp(get(obj.menuitems{i}, 'Label'), {'Orbit', 'ConnectionSaddle'}))
                              set(obj.menuitems{i}, 'Enable', 'on', 'Label', branch.getName(), 'Callback' , @(o,e) branchmanager.select(session, branchIndex), 'Checked', CLbool2text(selected));
                        else
                            set(obj.menuitems{i}, 'Enable', 'on', 'Label', branch.toString(), 'Callback' , @(o,e) branchmanager.select(session, branchIndex), 'Checked', CLbool2text(selected));
                        end
                    end
                end
            end
        end

    end

end

