function out = extractBetween(str, startPos, endPos)
% MATLAB's extractBetween() is not implemented in Octave (confirmed:
% "not yet implemented", found via the same real GUI path as split.m -
% see that file's own comment). Only the numeric-position 3-argument
% form (extractBetween(str, startIndex, endIndex), extracting the
% substring strictly between - i.e. excluding - the two given character
% positions) is implemented here, matching the one call site that uses
% it (Delay/import_delay.m's extract_delays(), locating the content
% inside a matched pair of parentheses via their own positions). Defers
% to the real builtin under MATLAB so behavior there is unchanged.
if exist('OCTAVE_VERSION', 'builtin') == 0
    out = builtin('extractBetween', str, startPos, endPos);
    return
end
out = {str((startPos+1):(endPos-1))};
end
