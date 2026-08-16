classdef EventedHandle < handle
% EventedHandle - Octave compatibility shim providing addlistener()/
% notify() instance methods for classdef 'events' blocks.
%
% Octave's own base 'handle' class does not implement MATLAB's event
% system at all: the 'events...end' block syntax parses but is inert,
% addlistener() resolves to a graphics-object-only builtin unrelated to
% user classdef, notify() doesn't exist, and there's no event.EventData
% base class either (see GUI/OctaveCompat/+event/EventData.m). Confirmed
% empirically against Octave 9.4.0, not assumed.
%
% Any MatCont class that declares an 'events' block and calls
% obj.notify(...) on itself needs to inherit from this instead of plain
% 'handle' - i.e. 'classdef Session < handle' became
% 'classdef Session < EventedHandle'. Classes that only use 'handle' for
% ordinary reference semantics (no events) are untouched.
%
% USAGE (matches MATLAB's calling convention exactly):
%   lh = source.addlistener('eventName', @(src, eventdata) ...);
%   source.notify('eventName');                    % eventdata defaults
%                                                    % to event.EventData()
%   source.notify('eventName', someEventDataObj);   % custom payload
%   delete(lh);                                     % stop listening
%
% ============================================================
% MEMORY LEAKS - READ THIS BEFORE ADDING NEW addlistener() CALLS
% ============================================================
% MATLAB's real addlistener() holds the listener *weakly* by default,
% specifically so that "A listens to B, A also references B" (a very
% common shape - e.g. a GUI panel holds a reference to the Session it
% displays, and also listens to Session's events) does not leak: once
% nothing else references the panel, MATLAB's GC can collect it despite
% Session's internal listener registry technically still pointing at
% it. Octave exposes no weak-reference mechanism to user code at all,
% so this shim cannot replicate that. Left naively implemented (plain
% strong storage in both directions), that same common shape becomes an
% uncollectable reference cycle under Octave: source -> registry ->
% listener -> callback closure -> listening object -> (reference back
% to) source.
%
% Two mitigations are built in here, but they are NOT fully automatic -
% every class holding a listener still needs a real delete() that
% actually gets called:
%
%   1. EventedHandleListener holds no reference back to its source (see
%      that file), so it cannot itself complete a cycle; notify() below
%      lazily prunes disabled (deleted) listeners from the registry.
%
%   2. delete() below auto-deletes any EventedHandleListener found
%      among the deleting object's own PUBLIC properties (including
%      inside cell arrays) - i.e. listeners *this* object created via
%      X.addlistener(...) and stored in a property (the standard
%      MatCont pattern, e.g. Session.settingslistener) get explicitly
%      cleaned up, breaking that object's outbound listener references,
%      whenever this object's own delete() actually runs.
%
% (2) only helps if delete() is actually called. Because the leak-prone
% shape is a genuine reference cycle, plain refcounting will NEVER
% trigger delete() on its own here (that's what makes it a leak) - it
% must be called explicitly at the right lifecycle point (e.g. a GUI
% window's close/DeleteFcn calling delete() on the model object it
% owns). When porting each GUI class in this stage, make sure anything
% with a 'closeable' lifecycle (windows, panels) has a real delete()
% and that it is actually wired up to fire on close - this is standard
% observer-pattern discipline in any refcounting-only environment, not
% something specific to this shim, but it matters more here than it did
% under MATLAB precisely because MATLAB was papering over it via weak
% references.

    properties (Access = private)
        eventedhandle_listeners_ = struct();
        eventedhandle_deleted_ = false;
    end

    methods
        function b = isvalid(obj)
            % Octave's 'handle' class provides no isvalid() at all
            % (confirmed missing, unlike MATLAB where every handle
            % subclass gets one for free) - tracked here via a flag
            % delete() sets, since that's the only lifecycle hook
            % Octave's handle class does support. See also
            % GUI/OctaveCompat/isvalid.m, the function-call-syntax
            % (isvalid(obj), not obj.isvalid()) counterpart used on
            % graphics handles and dispatched to this method for
            % EventedHandle-derived objects.
            b = ~obj.eventedhandle_deleted_;
        end

        function lh = addlistener(obj, eventName, callback)
            if ~ischar(eventName)
                error('EventedHandle:addlistener:BadEventName', ...
                    'eventName must be a string');
            end
            if ~isfield(obj.eventedhandle_listeners_, eventName)
                obj.eventedhandle_listeners_.(eventName) = {};
            end
            lh = EventedHandleListener(callback);
            obj.eventedhandle_listeners_.(eventName){end+1} = lh;
        end

        function notify(obj, eventName, eventData)
            if nargin < 3
                eventData = event.EventData();
            end
            if ~isfield(obj.eventedhandle_listeners_, eventName)
                return;
            end
            listeners = obj.eventedhandle_listeners_.(eventName);
            still_alive = true(1, numel(listeners));
            for i = 1:numel(listeners)
                lh = listeners{i};
                if ~lh.Enabled
                    still_alive(i) = false;
                    continue;
                end
                lh.Callback(obj, eventData);
            end
            % Lazily prune dead entries (deleted since last notify, or
            % disabled by the callback loop above) so the registry
            % doesn't grow without bound over a long-running GUI
            % session - see the class-level memory leak note.
            obj.eventedhandle_listeners_.(eventName) = listeners(still_alive);
        end

        function delete(obj)
            if obj.eventedhandle_deleted_
                return; % already torn down - guard against double-delete
            end
            obj.eventedhandle_deleted_ = true;
            % Break this object's own outbound listener references -
            % see the class-level memory leak note for why this alone
            % isn't sufficient without delete() actually being called.
            pubprops = properties(obj);
            for i = 1:numel(pubprops)
                try
                    val = obj.(pubprops{i});
                catch
                    continue; % property not readable (e.g. write-only)
                end
                delete_if_listener_(val);
            end
            % Also drop listeners others registered on this object
            % (this object as event *source*, not as listener-creator).
            fn = fieldnames(obj.eventedhandle_listeners_);
            for i = 1:numel(fn)
                lst = obj.eventedhandle_listeners_.(fn{i});
                for j = 1:numel(lst)
                    delete(lst{j});
                end
            end
            obj.eventedhandle_listeners_ = struct();
        end
    end
end

function delete_if_listener_(val)
    if isa(val, 'EventedHandleListener')
        delete(val);
    elseif iscell(val)
        for k = 1:numel(val)
            delete_if_listener_(val{k});
        end
    end
end
