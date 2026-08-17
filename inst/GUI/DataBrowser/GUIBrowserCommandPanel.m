classdef GUIBrowserCommandPanel
    
    properties
        handle
        model        
        eventlistener;
    end
    
    methods
        
        function obj = GUIBrowserCommandPanel(parent, model, varargin)
            obj.model = model;
            obj.handle = uipanel(parent, 'Unit' , 'Pixels'  , varargin{:},'ResizeFcn' ,  @(o,e) obj.reconfigure());    
            obj.eventlistener = model.addlistener('listChanged' , @(o,e) obj.reconfigure());
            
            obj.configure(get(obj.handle , 'Position' ));
            
        end
        
        function reconfigure(obj)
           % Reentrancy guard: genuine Octave/MATLAB difference (see
           % GUIMainPanel.onResize()'s comment for the full
           % explanation) - set(h,'Unit',...) fires that handle's own
           % ResizeFcn under Octave, and this function IS obj.handle's
           % ResizeFcn, so without a guard this recurses infinitely the
           % first time it runs via an actual resize event.
           % GUIBrowserCommandPanel is a value class (no "< handle"),
           % so a persistent local variable is used instead of a
           % property flag, which wouldn't persist across separate
           % callback invocations.
           % Also detach the ResizeFcn during the Unit toggle - the
           % flag alone stops synchronous re-entry but not a livelock
           % if Octave dispatches the notification asynchronously
           % (confirmed necessary elsewhere - see GUIMainPanel.
           % onResize()).
           persistent reconfiguring;
           if isempty(reconfiguring); reconfiguring = false; end
           if reconfiguring; return; end
           reconfiguring = true;
           unwind_protect
               if ~isempty(obj.handle); delete(allchild(obj.handle)); end

               units = get(obj.handle, 'Unit');
               oldResizeFcn = get(obj.handle, 'ResizeFcn');
               set(obj.handle, 'ResizeFcn', []);
               set(obj.handle, 'Unit' , 'pixel');
               pos = get(obj.handle , 'Position');
               if (~isempty(pos))
                    obj.configure(pos);
               end
               set(obj.handle, 'Unit' , units);
               set(obj.handle, 'ResizeFcn', oldResizeFcn);
           unwind_protect_cleanup
               reconfiguring = false;
           end_unwind_protect
        end
        
        function configure(obj, pos)
            ops_ = obj.model.current.getOperations();
            ops_inh = obj.model.current.getInheritedOperations();
            ops = [ops_ ops_inh ];
            
             if (obj.model.getNrElements() > 0)
                ops_item = obj.model.current.getItemOperations();
             else
                 ops_item = [];
             end
          
             ops_len = length(ops) + length(ops_item);
             max_width = pos(3) / ops_len;
             panelheight = min(pos(4) , 23);
             
            left = 0;
            
            for i = 1:length(ops)
                s = ops{i};
                pb = GUIPushButton(obj.handle, s.cmd , s.label , obj.model , @() 1 ...
                    , 'indexChanged');
                
               ext = get(pb.handle , 'Extent');
               width = max( min(max_width , (ext(3)+5) ) , 80);
               set(pb.handle , 'Position' , [left 0 width panelheight]);
               
               left = left + width;
                
            end
            %FIXME TODO:  merge code
            
            for i = 1:length(ops_item)
                s = ops_item{i};
                
                
                pb = GUIPushButton(obj.handle, s.cmd , s.label , obj.model , @() obj.model.current.isValidSelection() ...
                    , 'indexChanged');
                ext = get(pb.handle , 'Extent');
                width = max( min(max_width , (ext(3)+5) ) , 80);
                set(pb.handle , 'Position' , [left 0 width panelheight]);
                left = left + width;
            end
        end
        
             
    end
    
end

