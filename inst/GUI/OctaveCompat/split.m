function c = split(str, delimiter)
% MATLAB's split() (string-array method, also accepts char/cellstr) is not
% implemented in Octave (confirmed: "not yet implemented", found via a
% real user driving Delay/import_delay.m's "Import a delay equation" OK
% button - a genuine, previously-untested GUI code path). Only the
% char-input, single-string-delimiter form is implemented here (the only
% shape this codebase's 2 call sites - both in import_delay.m - actually
% use), deferring to the real builtin under MATLAB so behavior there is
% unchanged.
%
% Unlike strsplit() (already used pervasively elsewhere in this
% codebase), MATLAB's split() returns a COLUMN cell array for char input,
% not a row - matched here via strsplit()+reshape rather than assumed,
% since some callers could plausibly rely on the shape (this codebase's
% own 2 call sites happen to only ever index with {} so are shape-
% agnostic, but the shim should still be a faithful drop-in).
if exist('OCTAVE_VERSION', 'builtin') == 0
    c = builtin('split', str, delimiter);
    return
end
parts = strsplit(str, delimiter);
c = reshape(parts, numel(parts), 1);
end
