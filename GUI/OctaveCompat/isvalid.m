function b = isvalid(obj)
% ISVALID Compatibility shim for MATLAB's isvalid() (Octave's own
% 'handle' base class does not provide it at all - confirmed missing,
% unlike MATLAB where every handle subclass gets isvalid() for free -
% and Octave has no isvalid() for graphics handles either).
%
% Dispatches by argument type, matching every real call site in this
% codebase:
%   - numeric (graphics handle: figure/axes/uicontrol/...) -> ishandle()
%   - classdef object with its own isvalid() method (i.e. inherits
%     from GUI/OctaveCompat/EventedHandle.m, which tracks a deleted_
%     flag set by delete() - see that file) -> obj.isvalid()
%
% Any classdef object reaching this without an isvalid() method means
% a class that calls/is-checked-with isvalid() still needs converting
% from '< handle' to '< EventedHandle' (grep the class hierarchy
% before assuming - do not blindly convert every '< handle' class).
%
% Under real MATLAB this defers to the builtin so behavior there is
% unchanged.
if exist('OCTAVE_VERSION', 'builtin') == 0
    b = builtin('isvalid', obj);
    return
end

if isempty(obj)
    b = false;
    return
end

if isnumeric(obj)
    b = ishandle(obj);
elseif isobject(obj) && ismethod(obj, 'isvalid')
    b = obj.isvalid();
else
    error('isvalid:unsupported', ...
        ['isvalid() compatibility shim: class ''%s'' has no isvalid() ' ...
         'method and is not a graphics handle - it likely still ' ...
         'inherits from plain ''< handle'' and needs converting to ' ...
         '''< EventedHandle'' (see GUI/OctaveCompat/EventedHandle.m).'], ...
        class(obj));
end
end
