function dim = getDefaultLetterDimension()
% GETDEFAULTLETTERDIMENSION Measures the pixel size of a single
% character in the default uicontrol font.
%
% Split out of GUI/DefaultValues.m as a standalone function (rather
% than a `methods(Static)` method of DefaultValues itself) for Octave
% compatibility: DefaultValues.LETTERDIMENSION is a `properties
% (Constant)` initialized by calling this logic - under MATLAB it's
% fine for a Constant property's initializer to call a Static method of
% the very same class, but under Octave that self-reference sends the
% classdef metadata resolver into infinite recursion (confirmed:
% meta.class.fromName('DefaultValues') fails with "max_stack_depth
% exceeded" as long as this was DefaultValues.getLetterDimension(), a
% static method of the class being resolved). Moving the logic to an
% ordinary function file outside the class breaks that self-reference
% while keeping every DefaultValues.LETTERDIMENSION(...) call site
% (25 of them, across GUI/ and Delay/) unchanged.
    f = figure('Visible', 'off');
    x = uicontrol(f, 'style', 'edit', 'String', 'X');
    % Was x.Extent(end-1:end) - dot-notation property access on a
    % graphics handle is a modern-MATLAB-only convenience (its graphics
    % handles are objects); Octave's uicontrol()/figure() handles remain
    % old-style plain numeric doubles, so x.Extent errors ("scalar
    % cannot be indexed with .") under Octave. get(x,'Extent') is the
    % universal form that works under both.
    ext = get(x, 'Extent');
    dim = ext(end-1:end);
    delete([f,x]);
end
