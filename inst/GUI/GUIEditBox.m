classdef GUIEditBox < handle
    
    properties
        handle
        OKColor;
        getter;
        setter;
        validator;
    end
    
    methods
        
         function obj = GUIEditBox(parent, getter, setter, validator, varargin )
             

            obj.getter = getter;
            obj.setter = setter;
            obj.validator = validator;
             
            obj.handle = uicontrol(parent , 'Style' , 'edit'  , 'Unit' , 'Pixels'  , 'String' , '' , 'Callback' , @(src,ev) obj.newValue()  , varargin{:} );  
            obj.OKColor = get(obj.handle, 'BackgroundColor');
            set(obj.handle,'DeleteFcn' , @(o,e) obj.destructor());
            obj.setBackgroundOK();
            obj.syncval();
         end
        
         function syncval(obj)
             set(obj.handle, 'String', num2str(obj.getter() , '%.8g'))
             
         end
         
        function newValue(obj)
            string =  get(obj.handle ,'String');

            try
                if ~isempty(string)
                    x = evalin('base' , string);
                else
                    x = []; 
                end
                [valid, errormsg] = obj.validator.validate(x);
                
                if (~valid)
                    obj.performErrorDisplay();
                    fprintf(2, sprintf('[%s] ERROR(%s): %s, value: %s\n\n',datetime('now', 'format', 'HH:mm:ss'), '', errormsg, string));
                    obj.syncval();
                else
                    obj.setter(x);
                end
                
            catch error
          
                fprintf(2, sprintf('[%s] ERROR(%s): %s:, value: %s\n\n',datetime('now', 'format', 'HH:mm:ss'), '', error.message, string));
                obj.performErrorDisplay();
                obj.syncval();
                
            end
       
  
        end
        function performErrorDisplay(obj)
            obj.setBackgroundERROR();
            pause(0.3)
            obj.setBackgroundOK();
            
        end
        function setBackgroundOK(obj)
           set(obj.handle, 'BackgroundColor' , [1 1 1]);
           set(obj.handle, 'BackgroundColor' , obj.OKColor);
        end

        function setBackgroundERROR(obj)
           set(obj.handle, 'BackgroundColor' ,  [1    0.3    0.3]);
        end
                       
        
        function destructor(obj)
            delete(obj);
        end
        
        function e = Extent(obj)
           % Was obj.handle.Extent dot-notation - obj.handle is a
           % uicontrol graphics handle (old-style plain numeric double
           % under Octave, not dot-accessible). Routed through
           % measureExtent() rather than a bare get(...,'Extent') - if
           % this edit box's current 'String' happens to be empty,
           % Octave (unlike MATLAB) reports Extent=[0 0 0 0], which
           % would starve this widget's shared LayoutBox row of height
           % too (confirmed for the checkbox/radiobutton case by a
           % real user; see GUISettingSwitch.m/measureExtent.m).
           e = measureExtent(obj.handle);
        end
        function set(obj, varargin)
           %disp(varargin{2});
           set(obj.handle, varargin{:}); 
        end
    end
    
end

