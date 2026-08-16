classdef GUISimCurveTable

    methods(Static)
        function previewPanel(c, name, session)
            f = figure('Visible' , 'off' , 'NumberTitle' , 'off' , 'Name' , name, 'tag', 'matcont');
            if ~isempty(session)
                listener = session.addlistener('shutdown', @(o, e) close(f));
            else
                listener = [];
            end
            mainnode = LayoutNode(-1,-1,'vertical');
            
            mainnode.setOptions('Add' , true);
            h = GUISimCurveTable.makeTable(f, c.t, c.y, c.settings.system);
            
            mainnode.addHandle(10 , 1 , h, 'minsize' , [Inf, Inf]);
            mainnode.makeLayoutHappen( get(f,'Position'));
            % Was a ResizeFcn -> layoutResize() restarting a
            % timer('StartDelay',0.2,...) stashed in the figure's
            % UserData - two Octave incompatibilities bundled here:
            % Octave has no timer() object at all (confirmed "not yet
            % implemented"), and layoutResize() read it via o.UserData
            % dot-notation, which errors on Octave's old-style numeric
            % graphics handles regardless. Simplified to a direct call
            % (see GUIBrowserPanel.m's doResize() for the same fix and
            % rationale - makeLayoutHappen is cheap enough to run on
            % every resize tick, not just after the user stops).
            set(f,'Visible' , 'on' , 'ResizeFcn' , @(o,e) mainnode.makeLayoutHappen( get(o,'Position') ), 'DeleteFcn' , @(o,e) deleteobjects(mainnode, listener));
        end

        function handle = makeTable(parent, t, y, system, varargin)
            rownames = [system.getTimeName(), system.getCoordinates()];
            maxlen = max(cellfun(@(x) length(x), rownames));
            rownames = cellfun(@(x) {pad(x, maxlen)}, rownames);
            
           
            handle = uitable(parent, 'Data' , num2cell([t';y']) , 'RowName', rownames , varargin{:});
        end
        
    end
end


function deleteobjects(o1, o2)
    delete(o1);
    delete(o2);

end
