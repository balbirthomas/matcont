classdef CLSettingInterface < EventedHandle
% Base changed from < handle to < EventedHandle for Octave compatibility
% (Octave's own 'handle' has no addlistener/notify - see
% GUI/OctaveCompat/EventedHandle.m). NumericConfig.m (a subclass of this)
% declares an events block and calls notify(); the other subclasses of
% CLSettingInterface don't use events and are unaffected either way.
    
    
    methods
        % % % CLSetting INTERFACE % % %
        function value = getValue(obj); value = obj; end
        function [valid, msg] = setValue(~, ~); valid = 0; msg = 'not allowed'; end
        function id = getGroupID(~); id = 0; end
        function id = getSubGroupID(~); id = 0; end
        function id = getItemID(~); id = 0; end
        function s = toString(~); s = '<settingsinterface>'; end
        function h = getHelpStr(~); h = ''; end
        function b = isVisible(~); b = 0; end
        function setVisible(~, ~); end
        function row = getIDs(obj); row = [obj.getGroupID(), obj.getSubGroupID(), obj.getItemID()]; end
        function t = getValueType(~); t = 'NONE'; end
        function b = sanityCheck(~, ~); b = 1; end
        
        function newobj = copy(~, ~)
            assert(0, 'copy needs to be implemented\n'); newobj = [];
        end
        
    end
end