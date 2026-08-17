% < handle -> < EventedHandle for Octave's missing isvalid() support -
% see GUI/OctaveCompat/EventedHandle.m. isvalid(obj.numericpanel) is
% checked from GUIOutputManager.m.
classdef GUINumericPanel < EventedHandle
    properties

        panel;
        model;
        layouthandle;
        optionshandle;
        setters = {};
        
        %options =  {'Units', 'Pixels', 'Visible', 'on'};
        %suggestions = struct('labelsize', 150 );
        %widthmargin = 10;
        %session = [];
        settings = [];
        
        eventlistener = [];
        eventlistener2 = [];
        
        slider;
        resizing_ = false; % reentrancy guard - see onResize()

    end
      
    methods
        function obj = GUINumericPanel(parent, numericmodel, settings)
            obj.panel = uipanel(parent, 'DeleteFcn' , @(o,e) obj.destructor(), 'BackgroundColor' , DefaultValues.BACKGROUNDCOLOR);
            obj.layouthandle = uimenu(parent, 'Label', 'Layout');
            obj.optionshandle = uimenu(parent, 'Label', 'Options');
            obj.settings = settings;
            obj.setupEigMultOptions();
            uimenu(obj.optionshandle, 'Label', 'Eigenvalues/Multipliers', 'Callback', @(src,ev) obj.eigMultOptionsDialog());
            obj.changeNumericModel(numericmodel);
            obj.slider = [];
            
            scrollAmmount = DefaultValues.LETTERDIMENSION(2) * 1;
            set(parent, 'WindowScrollWheelFcn', @(o, e) onScrollEvent(obj, e.VerticalScrollCount, scrollAmmount));

        end
        
        function changeNumericModel(obj, numericmodel)
            obj.model = numericmodel;
            delete(obj.eventlistener);
            delete(obj.eventlistener2);
            obj.eventlistener = obj.model.addlistener('visibilityChanged' , @(srv,ev) obj.setupPanel());
            obj.eventlistener2 = obj.model.addlistener('categoriesChanged' , @(srv,ev) obj.setup());
            obj.setup();
        end
        
        function destructor(obj)
           % obj.layouthandle is a raw uimenu graphics handle, not a
           % classdef object - it can already be gone by the time this
           % destructor runs (e.g. its parent figure/menu bar torn down
           % first, auto-deleting it as a child) and Octave's delete()
           % throws on an already-deleted graphics handle where MATLAB
           % tolerates it silently (same confirmed bug class as
           % GUIRenderSettings.m's onResize() - see its comment).
           if ishandle(obj.layouthandle)
               delete(obj.layouthandle);
           end
           delete(obj.eventlistener);
           delete(obj.eventlistener2);
           delete(obj);
           
        end
        
        
        function setup(obj)
            obj.setupPanel();
            obj.setupLayoutMenu();
        end
        
        function setupLayoutMenu(obj)
            delete(allchild(obj.layouthandle));
            catnames = obj.model.getCategories();
            for i = 1:length(catnames)
                GUISwitchMenuItem(obj.layouthandle, obj.model.getFullName(catnames{i}), @(b) obj.model.setCatVisible(catnames{i}, b), @() obj.model.isCatVisible(catnames{i}), obj.model, 'visibilityChanged');
            end
            
        end
        
        function setupEigMultOptions(obj)
            obj.settings.addSetting('EigMultShow', CLSetting('EigMultShow', DefaultValues.NUMERICOPTIONS.EigMultShow, InputRestrictionCategory({'all','some'}), 0, 6, 1, CLSettingsHelp.getHelp('EigMultShow')));
            obj.settings.addSetting('EigMultShowNum', CLSetting('EigMultShowNum', DefaultValues.NUMERICOPTIONS.EigMultShowNum, InputRestrictions.INT_g0, 0, 6, 2, CLSettingsHelp.getHelp('EigMultShowNum')));
        end

        function eigMultOptionsDialog(obj)
            EigMultShow = obj.settings.getSetting('EigMultShow');
            EigMultShowNum = obj.settings.getSetting('EigMultShowNum');
            d = dialog('Name','Options for Eigenvalues and Multipliers',...
                'Position',[300 300 410 140]);
            bg = uibuttongroup(d);
            uicontrol(bg,'Style','radiobutton',...
                'Position',[20 100 260 20],...
                'String','Show all eigenvalues/multipliers',...
                'Tag','all',...
                'Callback',@callback,...
                'Value',strcmp(EigMultShow.getValue,'all'));
            uicontrol(bg,'Style','radiobutton',...
                'Position',[20 60 90 20],...
                'String','Show only',...
                'Tag','some',...
                'Callback',@callback,...
                'Value',strcmp(EigMultShow.getValue,'some'));
            N = uicontrol(d,'Style','edit',...
                'Position',[120 60 40 20],...
                'Callback',@callback,...
                'String',sprintf('%d',EigMultShowNum.getValue));
            uicontrol(d,'Style','text',...
                'Position',[170 60 220 20],...
                'String','dominant eigenvalues/multipliers');
            uicontrol(d,'Style','pushbutton',...
                'Position',[155 20 100 20],...
                'String','OK',...
                'Callback','delete(gcf)');
            uiwait(d);
            obj.setupPanel();

            function callback(~,~)
                obj.settings.setValue('EigMultShow',bg.SelectedObject.Tag);
                obj.settings.setValue('EigMultShowNum',str2double(N.String));
            end
        end

        function setupPanel(obj)
            delete(allchild(obj.panel));
          
            obj.setters = {};
            catnames = obj.model.getCategories();
            
            grid = cell(0, 2);
            for i = 1:length(catnames)
                if obj.model.isCatVisible(catnames{i})
                    labels = obj.model.getLabels(catnames{i});
                    grid{end+1,2} = GUIEmptySpace(round(DefaultValues.LETTERDIMENSION(1)/2), 10);
                    grid{end+1,2} = uicontrol(obj.panel, 'style', 'text', 'String' , obj.model.getFullName(catnames{i}), 'horizontalalignment' , 'center', 'FontAngle', 'italic', 'BackgroundColor' , DefaultValues.BACKGROUNDCOLOR);
                    
                    if strcmp(catnames{i},'eig') || strcmp(catnames{i},'mult')
                        num_eig = size(labels, 1)/2;
                        EigMultShow = obj.settings.getSetting('EigMultShow');
                        EigMultShowNum = obj.settings.getSetting('EigMultShowNum');
                        if strcmp(EigMultShow.getValue,'some')
                            last_eig = EigMultShowNum.getValue;
                        else
                            last_eig = num_eig;
                        end
                        labels_indices = [1:last_eig,(num_eig+1):(num_eig+last_eig)];
                    else
                        labels_indices = 1:size(labels, 1);
                    end
                    for j = labels_indices
                        datalabel = uicontrol(obj.panel, 'style', 'text', 'String' , '-', 'horizontalalignment' , 'center', 'BackgroundColor' , DefaultValues.BACKGROUNDCOLOR);
                        obj.setters{end+1} = @(data,s,ind,i) set(datalabel, 'String', sprintf('%.15g', labels{j, 2}(data{:},s,ind,i)));
                        grid(end+1, :) = {uicontrol(obj.panel, 'style', 'text', 'String' , labels{j, 1}, 'horizontalalignment' , 'left', 'BackgroundColor' , DefaultValues.BACKGROUNDCOLOR) , datalabel};
                    end
                end
                
            end
            mainbox = LayoutBox(grid);
            % Was obj.panel.UserData/.ResizeFcn = ... dot-notation
            % assignment - Octave's uipanel handles are old-style plain
            % numeric doubles, not dot-accessible objects. mainbox is
            % also wrapped in a cell: confirmed via direct testing that
            % Octave's UserData silently drops a bare classdef object
            % on a set()/get() round trip (comes back as [] instead) -
            % wrapping in a 1-cell is a confirmed-working workaround.
            set(obj.panel, 'UserData', {mainbox}, 'ResizeFcn', @(o, e) obj.onResize(o));
            obj.onResize(obj.panel);
        end
        
        function output(obj, data, s, ind)
            for i = 1:length(obj.setters)
                obj.setters{i}(data, s, ind, ind(end));
            end
        end
        
        function outputPoint(~, varargin)  %not implemented for Numeric.
        end    
        
        function b = isValid(obj)
            b = 1; %check if anything selected?
        end
        function onResize(obj, source)
            % Reentrancy guard: genuine Octave/MATLAB difference (see
            % GUIMainPanel.onResize()'s comment for the full
            % explanation) - set(source,'Units',...) fires source's own
            % ResizeFcn under Octave, and this function IS source's
            % ResizeFcn, so without a guard this recurses infinitely
            % the first time it runs via an actual resize event.
            % Also detach source's ResizeFcn during the Units toggle -
            % the flag alone stops synchronous re-entry but not a
            % livelock if Octave dispatches the notification
            % asynchronously (confirmed necessary elsewhere - see
            % GUIMainPanel.onResize()).
            if obj.resizing_; return; end
            obj.resizing_ = true;
            unwind_protect
                % Was source.UserData/source.Units dot-notation - source
                % is a uipanel graphics handle (old-style plain numeric
                % double under Octave, not dot-accessible). box was
                % stored wrapped in a cell (see setup()'s comment), so
                % unwrap it here.
                boxcell = get(source, 'UserData');
                box = boxcell{1};
                oldResizeFcn = get(source, 'ResizeFcn');
                set(source, 'ResizeFcn', []);
                set(source, 'Units', 'pixels');
                % Was an unconditional delete(obj.slider) - genuine
                % Octave/MATLAB difference, confirmed via direct
                % testing: Octave's delete() throws ("delete: first
                % argument must be a filename or graphics handle") on
                % an already-deleted graphics handle, where MATLAB
                % tolerates it silently. obj.slider can genuinely
                % already be stale if this panel's children were wiped
                % elsewhere first - same real bug class as
                % GUIRenderSettings.m's onResize() (see its comment for
                % the full story - a real user hit this exact error
                % there). ishandle() on [] or a stale handle both
                % correctly return false.
                if ishandle(obj.slider)
                    delete(obj.slider);
                end
                obj.slider = box.doSliderLayout(source);
                set(source, 'Units', 'normalized');
                set(source, 'ResizeFcn', oldResizeFcn);
            unwind_protect_cleanup
                obj.resizing_ = false;
            end_unwind_protect
        end
    end

end

function onScrollEvent(panel, direction, amount)
    %direction: 1 if scroll down, -1 if scroll up.
    if isempty(panel.slider); return; end
    
    newvalue = panel.slider.Value - direction*amount;
    newvalue = min(max(panel.slider.Min, newvalue), panel.slider.Max);
    panel.slider.Value = newvalue;
    panel.slider.Callback(panel.slider, []);
 
end
