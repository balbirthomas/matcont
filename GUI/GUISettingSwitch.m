classdef GUISettingSwitch < handle
    
    properties
        handle
        eventlistener = [];
        settings
        settingname
        
        extentpos
    end
    
    methods
        
        function obj = GUISettingSwitch(style, parent, settings, settingname,  varargin )
            obj.settingname = settingname;
            obj.settings = settings;
            obj.handle = uicontrol(parent , 'Style' , style, 'Unit' , 'Pixels' , 'BackgroundColor' , DefaultValues.BACKGROUNDCOLOR , 'Value' , 0 , 'Callback' , @(src,ev) obj.newValue()  , varargin{1}{:} );
            
            % Was obj.handle.Extent dot-notation - obj.handle is a
            % uicontrol graphics handle (old-style plain numeric double
            % under Octave, not dot-accessible). Also routed through
            % measureExtent() rather than a bare get(...,'Extent') - this
            % widget always has an empty 'String' by design (its
            % descriptive label is a separate adjacent text uicontrol),
            % which Octave (unlike MATLAB) reports as Extent=[0 0 0 0]
            % - confirmed via direct testing and reported by a real
            % user running the GUI interactively (an invisible
            % checkbox/radiobutton plus a clipped neighboring label,
            % both explained by this widget's own zero-size Extent
            % starving its shared LayoutBox row). See measureExtent.m.
            obj.extentpos = measureExtent(obj.handle);
            obj.extentpos(3) = 4*obj.extentpos(3);
            
            set(obj.handle,'DeleteFcn' , @(o,e) obj.destructor());
            obj.eventlistener = settings.addlistener('settingChanged' , @(srv,ev) obj.settingChanged());
            obj.settingChanged();
            
        end
        
        function newValue(obj)
            b = obj.settings.setValue(obj.settingname, get(obj.handle, 'Value'));
        end
        
        function settingChanged(obj)
            set(obj.handle , 'Value' , obj.settings.getSetting(obj.settingname).getValue());
        end
        
        function destructor(obj)
            delete(obj.eventlistener);
            delete(obj);
        end
        
        function e = Extent(obj)
            e = obj.extentpos;
        end
        function set(obj, varargin)
            set(obj.handle, varargin{:});
        end
    end
    
end

