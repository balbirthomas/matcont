function out = pad(s, len, side, padchar)
% PAD Minimal compatibility shim for MATLAB's pad() (Octave doesn't
% implement it - confirmed via direct testing: 'pad' undefined / "not
% yet implemented in Octave"). Supports the subset MatCont's GUI
% actually uses: pad(str, len) (right-pad a char string with spaces to
% len) and pad(cellstr, len) (same, per element).
%
% Under real MATLAB this defers to the builtin via builtin('pad', ...)
% so it never changes behavior there - it only fills the gap when
% running under Octave.
if exist('OCTAVE_VERSION', 'builtin') == 0
    switch nargin
        case 2
            out = builtin('pad', s, len);
        case 3
            out = builtin('pad', s, len, side);
        otherwise
            out = builtin('pad', s, len, side, padchar);
    end
    return
end

if nargin < 3, side = 'right'; end
if nargin < 4, padchar = ' '; end

if iscell(s)
    out = cellfun(@(x) pad(x, len, side, padchar), s, 'UniformOutput', false);
    return
end

n = len - length(s);
if n <= 0
    out = s;
    return
end
switch side
    case 'right'
        out = [s, repmat(padchar, 1, n)];
    case 'left'
        out = [repmat(padchar, 1, n), s];
    case 'both'
        nl = floor(n/2); nr = n - nl;
        out = [repmat(padchar, 1, nl), s, repmat(padchar, 1, nr)];
    otherwise
        error('pad: unsupported side ''%s''', side);
end
end
