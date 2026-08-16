classdef GUIPlotConfigMainPanel
    
    properties
        panelhandle;
        
        subpanel
        mainnode = [];
    end
    
    
    methods
        function obj = GUIPlotConfigMainPanel(wm, plotconf, plotposition ,varargin)
            windowlabel = ['plotlayout' num2str(plotconf.getDimension()) 'd'];
            
            parent = wm.demandWindow(windowlabel);
            
            
            
            obj.panelhandle = uipanel(parent, 'Unit' , 'Pixel'   , varargin{:});
            
            mainnode = LayoutNode(-1,-1,'vertical');
            
            obj.mainnode = mainnode;
            
            for i = 1:plotconf.getDimension()
                obj.subpanel{i} =  GUIPlotConfigPanel(obj.panelhandle , plotconf , i);
                mainnode.addHandle(4,0,obj.subpanel{i}.panelhandle , 'minsize' , [Inf Inf]);
            end
            
            
            
            subnode = LayoutNode(1,0);
            
            subnode.addHandle(0,1,uicontrol(obj.panelhandle,'Style','pushbutton' , 'String' , 'OK',...
                'Callback' , @(o,e) closeOK(parent, plotconf) ), 'minsize' , [100 , 25],'margin' , [10 2]);
            mainnode.addNode(subnode);
            
            set(obj.panelhandle,  'ResizeFcn' , @(o,e) obj.doLayout());
            set(obj.panelhandle, 'Units' , 'normalize');
            obj.doLayout();
            
            set(obj.panelhandle, 'DeleteFcn' , @(o,e) obj.destructor());
            
            
            position = get(parent, 'Position');
            newposition = [plotposition(1:2), position(3:4)];
            newposition(2) = newposition(2) + round(max(plotposition(4)/2 - position(4)/2, 0));
            newposition(1) = newposition(1) + round(max(plotposition(3)/2 - position(3)/2, 0));
            set(parent, 'Visible' , 'on', 'Position', newposition);
        end
        
        function waitForClose(obj)
            waitfor(obj.panelhandle);
        end
        
        function doLayout(obj)
            % Reentrancy guard: genuine Octave/MATLAB difference (see
            % GUIMainPanel.onResize()'s comment for the full
            % explanation) - set(h,'Units',...) fires that handle's own
            % ResizeFcn under Octave, and this function IS
            % obj.panelhandle's ResizeFcn, so without a guard this
            % recurses infinitely (confirmed via a real segfault) the
            % first time it runs via an actual resize event.
            % GUIPlotConfigMainPanel is a value class (no "< handle"),
            % so a property flag wouldn't persist across separate
            % callback invocations the way it does for handle classes -
            % a persistent local variable is the equivalent here.
            % Also detach the ResizeFcn during the Units toggle - the
            % flag alone stops synchronous re-entry but not a livelock
            % if Octave dispatches the notification asynchronously
            % (confirmed necessary elsewhere - see GUIMainPanel.
            % onResize()).
            persistent resizing;
            if isempty(resizing); resizing = false; end
            if resizing; return; end
            resizing = true;
            unwind_protect
                units = get(obj.panelhandle, 'Units');
                oldResizeFcn = get(obj.panelhandle, 'ResizeFcn');
                set(obj.panelhandle, 'ResizeFcn', []);
                set(obj.panelhandle,'Units', 'Pixels');
                obj.mainnode.makeLayoutHappen( get(obj.panelhandle, 'Position'));
                set(obj.panelhandle,'Units',units);
                set(obj.panelhandle, 'ResizeFcn', oldResizeFcn);
            unwind_protect_cleanup
                resizing = false;
            end_unwind_protect
        end
        
        function destructor(obj)
            delete(obj.mainnode);
        end
        
    end
end

function closeOK(fighandle, plotconf)
    delete(fighandle);
    %disp(plotconf);
    %cla(plotconf.axeshandle);  clear plot
end