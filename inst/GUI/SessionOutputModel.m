% < handle -> < EventedHandle for Octave's missing addlistener/notify
% support - see GUI/OctaveCompat/EventedHandle.m.
classdef SessionOutputModel < EventedHandle
    
    properties
       listenerlist = {}; 
    end
    
    events
        stateChanged
        settingChanged
    end
    
    methods
        function addToListeners(obj, le)
           obj.listenerlist{end+1} = le; 
        end
        
        
        function destructor(obj)
            for i = 1:length(obj.listenerlist)
                delete (obj.listenerlist{i});
            end
            delete(obj);
        end
    end
    

end

