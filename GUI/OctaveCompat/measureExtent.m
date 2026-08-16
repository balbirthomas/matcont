function e = measureExtent(handle)
% MEASUREEXTENT Robust wrapper around get(handle, 'Extent') for a
% uicontrol. (Deliberately not named getExtent - LayoutNode.m,
% GUIPanel.m and GUIPlotConfigPanel.m each already have their own,
% unrelated instance method of that exact name; always dot-called
% (obj.getExtent(...)) so there'd be no real ambiguity, but a distinct
% name avoids the confusion outright.) Confirmed via direct testing: Octave returns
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
% Fix (empty String): if the reported height is 0, temporarily set a
% single-character placeholder String, re-measure (same font-metric
% engine Octave already gets right for non-empty content), then
% restore the original String - never leave the placeholder in place.
%
% Second, distinct gap confirmed the same way (a real user's
% screenshot of the Starter panel, showing GUI/SettingModel/
% CLSettingCoordinates.m's deliberate 2-line label,
% sprintf('alternative\ncoordinate array'), with its second line
% spilling into the row below): Octave's Extent computation ignores
% embedded newlines in a text uicontrol's String entirely - it treats
% the whole string as a single run and reports Extent = [0 0 170 18]
% for that exact 2-line string (a single line's height, and a width
% that's neither line's real width) instead of the correct
% [0 0 101 36] (widest single line x 2 lines' worth of height, both
% confirmed by measuring each line alone). This starves the row of
% height exactly like the empty-String case above, just via a
% different trigger. Fix: split the String into individual lines
% (handles every shape a uicontrol 'String' can take: a plain char row
% with embedded '\n', a cellstr, or an already-multi-row char matrix),
% measure each line's own Extent the same way, and combine as
% max(width) x sum(height).
%
% Under real MATLAB this defers to a plain get(handle,'Extent') - no
% known equivalent gap there, so this never changes behavior on that
% platform.
if exist('OCTAVE_VERSION', 'builtin') == 0
    e = get(handle, 'Extent');
    return
end

% Only a 'uicontrol' has a 'String' property at all - a 'uitable' (the
% other handle type LayoutNode.m's own getExtent()/getTrueExtent()
% treat identically to uicontrol for Extent purposes) does not, and
% get(uitable_handle,'String') errors outright ("unknown uitable
% property String" - confirmed via a real user's crash reaching this
% through LayoutBox.Extent() -> LayoutNode -> a table-based preview
% panel). Every fix in this function is specifically about how a
% uicontrol's String affects its own Extent, so there is nothing to
% do here for any other handle type - fall through to a plain
% get(handle,'Extent'), unmodified.
if ~strcmp(get(handle, 'Type'), 'uicontrol')
    e = get(handle, 'Extent');
    return
end

original = get(handle, 'String');
lines = splitIntoLines(original);

if numel(lines) > 1
    w = 0; h = 0;
    for i = 1:numel(lines)
        set(handle, 'String', lines{i});
        le = measureExtent(handle); % recurse: each line still needs the empty-String fix below if it's blank
        w = max(w, le(3));
        h = h + le(4);
    end
    set(handle, 'String', original);
    e = [0 0 w h];
    return
end

e = get(handle, 'Extent');
if e(4) == 0
    set(handle, 'String', 'X');
    e = get(handle, 'Extent');
    set(handle, 'String', original);
end
end

function lines = splitIntoLines(s)
if iscell(s)
    lines = s;
elseif ischar(s) && size(s, 1) > 1
    lines = cellstr(s);
elseif ischar(s) && any(s == char(10))
    lines = strsplit(s, char(10));
else
    lines = {s};
end
end
