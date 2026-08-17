function out = strip(s, varargin)
% STRIP Minimal compatibility shim for MATLAB's strip() (Octave doesn't
% implement it - confirmed via direct testing: 'strip' undefined /
% "not yet implemented in Octave"). Supports the subset MatCont's GUI
% actually uses, surveyed across all ~30 call sites in this codebase:
%   strip(str)                 - trim leading/trailing whitespace
%   strip(str, side)           - trim whitespace from 'left'/'right'/'both'
%   strip(str, char)           - trim a specific character from both ends
%                                 (MATLAB's strip() accepts this shorthand:
%                                 a 2nd argument that isn't 'left'/'right'/
%                                 'both' is treated as the strip character)
%   strip(str, side, char)     - trim a specific character from one side
%   strip(cellstr, ...)        - same, applied per element
%
% Under real MATLAB this defers to the builtin via builtin('strip', ...)
% so it never changes behavior there - it only fills the gap when
% running under Octave.
if exist('OCTAVE_VERSION', 'builtin') == 0
    out = builtin('strip', s, varargin{:});
    return
end

if iscell(s)
    out = cellfun(@(x) strip(x, varargin{:}), s, 'UniformOutput', false);
    return
end

side = 'both';
stripchar = '';
haschar = false;

switch numel(varargin)
    case 0
        % defaults above
    case 1
        arg = varargin{1};
        if ischar(arg) && any(strcmpi(arg, {'left', 'right', 'both'}))
            side = lower(arg);
        else
            stripchar = arg;
            haschar = true;
        end
    otherwise
        side = lower(varargin{1});
        stripchar = varargin{2};
        haschar = true;
end

if haschar
    isstripchar = @(c) any(c == stripchar);
else
    isstripchar = @isspace;
end

first = 1;
last = length(s);

if strcmp(side, 'left') || strcmp(side, 'both')
    while first <= last && isstripchar(s(first))
        first = first + 1;
    end
end
if strcmp(side, 'right') || strcmp(side, 'both')
    while last >= first && isstripchar(s(last))
        last = last - 1;
    end
end

out = s(first:last);
end
