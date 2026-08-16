classdef GUIPauseResumeButton < handle

    properties
        handle
        endFcn
        eventlistener = [];
    end
    
    methods
        
        
        function obj = GUIPauseResumeButton(parent , endFcn,  varargin )
        global sOutput
            obj.handle = uicontrol(parent , 'Style' , 'pushbutton'  , 'Callback' , @(src,ev) obj.buttonPushed(), varargin{:} ); 
            obj.eventlistener = sOutput.model.addlistener('stateChanged' , @(o,e) obj.updateLabel());
            set(obj.handle,'DeleteFcn' , @(o,e) obj.destructor());
            obj.endFcn = endFcn;
            obj.updateLabel();
        end
        
        
        function updateLabel(obj)
        global sOutput
            if (sOutput.currentstate == sOutput.PAUSED)
               set(obj.handle , 'String' , 'Resume');
            elseif(sOutput.currentstate == sOutput.COMPUTING)
               set(obj.handle, 'String' , 'Pause');
            elseif (sOutput.currentstate == sOutput.ENDED)
              set(obj.handle , 'String' , 'View Result');
            else
               set(obj.handle, 'String' , 'Pause');
           end
        end
        
        function buttonPushed(obj)
        global sOutput
           if (sOutput.currentstate == sOutput.PAUSED)
               sOutput.unpause();
           elseif (sOutput.currentstate == sOutput.COMPUTING)
               sOutput.pause();
           elseif (sOutput.currentstate == sOutput.ENDED)
               feval(obj.endFcn)
           else
               sOutput.pause();
           end
        end
        
        
        function destructor(obj)
           delete(obj.eventlistener);
           delete(obj);
        end
        
    end
    
end

