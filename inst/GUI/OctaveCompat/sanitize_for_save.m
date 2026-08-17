function out = sanitize_for_save(val, depth)
% SANITIZE_FOR_SAVE Recursively converts classdef objects into plain
% structs (the same conversion Octave's save() already does internally
% for them - not a new warning risk beyond what save() already
% produces) and replaces every function handle found anywhere within
% with [], since Octave's save() cannot serialize function handles in
% any format at all (confirmed: "save: wrong type argument 'function
% handle'").
%
% Needed at every MatCont save site that persists a classdef object
% graph or struct that might carry a function handle somewhere inside
% it (confirmed via direct testing/a recursive scan, not assumed, at
% each site that calls this): Session.m's saveToFile() (session.mat -
% carries CLSystem.handle and every setting's InputRestriction
% callback rule objects) and ComputationConfigurations/ContCurve.m and
% SimCompSolution.m's save() (a saved continuation/simulation result -
% both embed a literal 'loader' function handle in their own saved
% struct). In every case examined, what gets dropped is either (a)
% reconstructed independently on load anyway from other saved data
% (e.g. CLSystem.handle, rebuilt from the system's saved name via a
% file-based lookup) or (b) shared, reusable, non-instance-specific
% rule/dispatch objects that get freshly re-attached by ordinary
% MatCont code after loading, not literal per-save data.
%
% Works on copies throughout (struct(val) already copies, and struct/
% cell reassignment is by-value in Octave), so the live objects passed
% in by the caller are never mutated. depth is a simple recursion-depth
% backstop (not real cycle detection, which is impractical for value-
% typed structs/cells) so a genuine reference cycle somewhere in the
% object graph degrades to "that branch gets dropped past a safe
% depth" instead of a runaway recursion.
%
% Under real MATLAB this is a no-op passthrough - MATLAB's save() can
% serialize function handles and classdef objects natively, so there is
% nothing to sanitize there; every call site above only calls this
% because Octave specifically cannot.
if exist('OCTAVE_VERSION', 'builtin') == 0
    out = val;
    return
end

if nargin < 2, depth = 0; end
if depth > 25
    out = [];
    return
end
if isa(val, 'function_handle')
    out = [];
elseif isobject(val)
    % struct(val) on a classdef object with private/protected
    % properties fires Octave:classdef-to-struct every time (confirmed:
    % "converting a classdef object into a struct overrides the access
    % restrictions..."). That's exactly what this function intends -
    % it's not a mistake to warn about, and with a real session's
    % object graph (settings/computation/etc, many objects) this
    % single-object warning was confirmed to flood the console with
    % 100+ repeats on every GUI close. Suppress only this specific
    % warning ID, saving/restoring prior state rather than a blanket
    % warning('off','all') (per established policy - see init.m's
    % targeted suppression list for the same reasoning).
    prevstate = warning('off', 'Octave:classdef-to-struct');
    unwind_protect
        structval = struct(val);
    unwind_protect_cleanup
        warning(prevstate);
    end_unwind_protect
    out = sanitize_for_save(structval, depth+1);
elseif isstruct(val)
    out = val;
    fn = fieldnames(out);
    for i = 1:numel(fn)
        for k = 1:numel(out)
            out(k).(fn{i}) = sanitize_for_save(out(k).(fn{i}), depth+1);
        end
    end
elseif iscell(val)
    out = val;
    for i = 1:numel(out)
        out{i} = sanitize_for_save(out{i}, depth+1);
    end
else
    out = val;
end
end
