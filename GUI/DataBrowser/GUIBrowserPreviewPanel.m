classdef GUIBrowserPreviewPanel < handle
    
    properties
        handle
        eventlistener = {};
        layoutstructure
        
        workspace = struct();
        
        previewrenderer = [];
        
        slider = [];
        resizing_ = false; % reentrancy guard - see onResize()
    end

    methods
        function obj = GUIBrowserPreviewPanel(parent, model , varargin)
            obj.handle = uipanel(parent, 'Unit' , 'Pixels' , 'BackgroundColor' , DefaultValues.BACKGROUNDCOLOR ,'DeleteFcn' , @(o,e) obj.destructor(), 'ResizeFcn' , @(o,e) obj.onResize(o) ,varargin{:});
            
            obj.eventlistener{1} = model.addlistener('selectionChanged' , @(o,e) obj.selectionChanged(model));
            obj.eventlistener{2} = model.addlistener('previewTypeChanged' , @(o,e) obj.previewTypeChanged(model));

            obj.previewTypeChanged(model);
            obj.selectionChanged(model);
        end
        
        function selectionChanged(obj, previewmodel)
            obj.previewrenderer.selectionChanged(obj, previewmodel);
        end
        
        function previewTypeChanged(obj,previewmodel)
            obj.clearPanel();
            obj.previewrenderer = previewmodel.getPreviewRenderer();
            obj.previewrenderer.init(obj, previewmodel);
            
        end
        
        
        function onResize(obj,handle)
            % Reentrancy guard: genuine Octave/MATLAB difference (see
            % GUIMainPanel.onResize()'s comment for the full
            % explanation) - set(h,'Units',...) fires that handle's own
            % ResizeFcn under Octave, and this function IS handle's
            % ResizeFcn, so without a guard this recurses infinitely
            % the first time it runs via an actual resize event.
            % Also detach the ResizeFcn during the Units toggle - the
            % flag alone stops synchronous re-entry but not a livelock
            % if Octave dispatches the notification asynchronously
            % (confirmed necessary elsewhere - see GUIMainPanel.
            % onResize()).
            if obj.resizing_; return; end
            obj.resizing_ = true;
            unwind_protect
                units = get(handle, 'Units');
                oldResizeFcn = get(handle, 'ResizeFcn');
                set(handle, 'ResizeFcn', []);
                set(handle,'Units' , 'Pixels');
                pos = get(handle, 'Position');
                if (~isempty(pos))
                    obj.layoutstructure.makeLayoutHappen( get(handle, 'Position'));
                end
                set(handle,'Units' , units);
                set(handle, 'ResizeFcn', oldResizeFcn);
            unwind_protect_cleanup
                obj.resizing_ = false;
            end_unwind_protect
        end

        function clearPanel(obj)
            obj.workspace = struct();
            if ~isempty(obj.handle); delete(allchild(obj.handle)); end;
            if (~isempty(obj.layoutstructure))
                obj.layoutstructure.destructor();
                obj.layoutstructure = [];
            end
        end
        
        function destructor(obj)
        end
        
    end
    
end


function s_tableresizer(handle)
data = get(handle,'Data');
col1 = maxChar(data(:,1)) * 7 + 40;
col2 = maxChar(data(:,2)) * 7 + 40;
col3 = maxChar(data(:,3)) * 7;

set(handle , 'ColumnWidth' , {col1,col2,col3});
end
