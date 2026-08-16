function e = getExtent(handle)
% GETEXTENT Robust wrapper around get(handle, 'Extent') for a
% uicontrol. Confirmed via direct testing: Octave returns
% Extent = [0 0 0 0] for ANY uicontrol style (edit/popupmenu/
% pushbutton/checkbox/radiobutton all reproduced directly) whenever
% its current 'String' is empty - including the HEIGHT, which is wrong
% even for an empty string (one blank line of the current font still
% has a real line-height; MATLAB reports that regardless of content).
%
% This starves whatever LayoutBox/LayoutNode row the widget sits in of
% both width and height. Confirmed via a real user running the GUI
% interactively: a checkbox/radiobutton toggle that is intentionally
% always String-less (its label is a separate adjacent text uicontrol -
% see GUISettingSwitch.m) rendered invisibly thin, and the neighboring
% label sharing its row was clipped to half-height. The same
% empty-String trigger is reachable (less certainly, but plausibly) at
% every other Extent()-consuming site in this codebase whenever the
% underlying setting/value happens to stringify to '' (e.g. an unset
% text setting, an empty plot-options list) - all of them now go
% through this one shared, defensive fix rather than duplicating the
% probe logic file by file.
%
% Fix: if the reported height is 0, temporarily set a single-character
% placeholder String, re-measure (same font-metric engine Octave
% already gets right for non-empty content), then restore the original
% String - never leave the placeholder in place.
%
% Under real MATLAB this defers to a plain get(handle,'Extent') - no
% known equivalent gap there, so this never changes behavior on that
% platform.
if exist('OCTAVE_VERSION', 'builtin') == 0
    e = get(handle, 'Extent');
    return
end

e = get(handle, 'Extent');
if e(4) == 0
    original = get(handle, 'String');
    set(handle, 'String', 'X');
    e = get(handle, 'Extent');
    set(handle, 'String', original);
end
end
