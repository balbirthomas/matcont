classdef EventedHandleListener < handle
% EventedHandleListener - one registered listener, returned by
% EventedHandle.addlistener(). Part of the Octave classdef-events
% compatibility shim - see EventedHandle.m for the full rationale.
%
% MEMORY LEAK NOTE (read before using addlistener() on an EventedHandle):
% Octave's classdef handle objects are reference-counted with NO cycle
% collector exposed to user code (unlike MATLAB, which both provides a
% *weak*-by-default addlistener() specifically to avoid this, and has a
% more sophisticated collector to fall back on). The classic observer
% pattern shape:
%     A.addlistener('someEvent', @(o,e) A.doSomething())
% stores a listener - and its callback, which captures A - inside B's
% own registry. If A also references B (directly, as a property, or
% transitively), that's now a genuine reference cycle that plain
% refcounting cannot free, even after both A and B become otherwise
% unreachable from the rest of the program.
%
% This class deliberately does NOT hold a reference back to its source
% object (no "source_" property), so it cannot itself be one leg of
% such a cycle - the cycle, if any, only runs through the *source's*
% own registry and the callback closure. See EventedHandle.m's delete()
% for the other half of the mitigation: it auto-deletes any
% EventedHandleListener held in the deleting object's own properties,
% so that giving an object a proper delete() and actually calling it
% (e.g. from a window's close/DeleteFcn) breaks such cycles. There is
% no way to make this fully automatic without weak references, which
% Octave does not provide - explicit delete() at the right lifecycle
% point remains necessary, same as it would in any refcounting-only
% environment (this is not unique to this shim).

    properties
        Enabled = true;
        Callback;
    end

    methods
        function obj = EventedHandleListener(callback)
            obj.Callback = callback;
        end

        function delete(obj)
            % Just self-disables; does NOT reach back into the source's
            % registry (no reference to it to reach back through, by
            % design - see class comment). EventedHandle.notify() lazily
            % prunes Enabled==false entries from its registry the next
            % time that event fires, so a deleted listener stops firing
            % immediately and its slot is reclaimed on the next notify,
            % without requiring a source back-reference.
            obj.Enabled = false;
            obj.Callback = [];
        end
    end
end
