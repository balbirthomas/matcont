function [wrappedtext, position] = textwrap(hObject, textcell, varargin)
% TEXTWRAP Minimal compatibility shim for MATLAB's textwrap() (Octave
% doesn't implement it - confirmed via direct testing: 'textwrap'
% undefined / "not yet implemented"). Used by Delay/info_syntax.m to
% word-wrap static help text to fit a text uicontrol's width.
%
% Approximates MATLAB's real behavior (pixel-precise wrapping using
% the actual font metrics) with a simple character-count heuristic:
% measure hObject's pixel width and a representative character's
% pixel width via a hidden probe uicontrol (same technique as
% GUI/getDefaultLetterDimension.m), then word-wrap each input
% paragraph to that many characters per line. Good enough for its
% only real use (static help text), not a pixel-faithful port.
%
% Under real MATLAB this defers to the builtin so behavior there is
% unchanged.
if exist('OCTAVE_VERSION', 'builtin') == 0
    [wrappedtext, position] = builtin('textwrap', hObject, textcell, varargin{:});
    return
end

pos = get(hObject, 'Position');
widthpx = pos(3);
f = ancestor(hObject, 'figure');
if isempty(f), f = gcf(); end
probe = uicontrol(f, 'Style', 'text', 'String', 'X', 'Visible', 'off', ...
    'Units', get(hObject, 'Units'));
ext = get(probe, 'Extent');
delete(probe);
charwidth = max(ext(3), 1);
maxchars = max(floor(widthpx / charwidth) - 2, 10);

wrappedtext = {};
for i = 1:numel(textcell)
    para = textcell{i};
    if isempty(para)
        wrappedtext{end+1, 1} = '';
        continue
    end
    words = strsplit(para, ' ');
    line = '';
    for w = 1:numel(words)
        word = words{w};
        if isempty(line)
            candidate = word;
        else
            candidate = [line ' ' word];
        end
        if length(candidate) > maxchars && ~isempty(line)
            wrappedtext{end+1, 1} = line;
            line = word;
        else
            line = candidate;
        end
    end
    if ~isempty(line) || isempty(wrappedtext)
        wrappedtext{end+1, 1} = line;
    end
end
position = pos;
end
