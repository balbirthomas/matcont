function tf = contains(str, pattern, varargin)
% CONTAINS Minimal compatibility shim for MATLAB's contains() (Octave
% doesn't implement it - confirmed via direct testing: 'contains'
% undefined / "not yet implemented in Octave"). Supports the subset
% MatCont's GUI actually uses, surveyed across all call sites in this
% codebase:
%   contains(str, pattern)          - str and pattern are char row vectors
%   contains(cellstr, pattern)      - elementwise, returns a logical array
%   contains(str, cellstr_patterns) - true if str contains ANY of the
%                                      given patterns
%
% 'IgnoreCase' is not used anywhere in this codebase, so it isn't
% implemented here.
%
% Under real MATLAB this defers to the builtin via builtin('contains',
% ...) so it never changes behavior there - it only fills the gap when
% running under Octave.
if exist('OCTAVE_VERSION', 'builtin') == 0
    tf = builtin('contains', str, pattern, varargin{:});
    return
end

if iscell(str)
    tf = cellfun(@(x) contains(x, pattern), str);
    return
end

if iscell(pattern)
    tf = any(cellfun(@(p) contains(str, p), pattern));
    return
end

tf = ~isempty(strfind(str, pattern));
end
