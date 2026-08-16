classdef EventData < handle
% event.EventData - Octave compatibility shim.
%
% Minimal stand-in for MATLAB's event.EventData base class, which Octave
% does not ship at all. MatCont's own custom event-data classes (e.g.
% GUI/DiagramOrganizer/GUIDiagramOrganizerModelEvent.m) subclass this
% unchanged - `classdef Foo < event.EventData` resolves to this file via
% Octave's +event package-folder convention, as long as the directory
% *containing* +event/ (i.e. GUI/OctaveCompat/) is on the path.
%
% MATLAB's own event.EventData additionally carries Source/EventName
% properties, populated automatically by notify(). Deliberately omitted
% here: nothing in MatCont's codebase reads them (grepped), and every
% callback already receives the source object as its own first
% argument, so adding them would be unused surface area, not missing
% functionality.
end
