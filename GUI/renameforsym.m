function [equations, co, pa] = renameforsym(equations, co, pa)
    if ~isempty(co)
        co = strsplit(co, ',');
    else
        co = {};
    end
    if ~isempty(pa)
        pa = strsplit(pa, ',');
    else
        pa = {};
    end

    renamings_co = [co; cellfun(@(s) strcat('cor_', s), co,'UniformOutput',0)];
    renamings_pa = [pa; cellfun(@(s) strcat('par_', s), pa,'UniformOutput',0)];
    
    filterspaces = @(z) z(z ~= ' ');
    
    eqn = cell(1, size(equations, 1));
    for row = 1:size(equations, 1)
        % Leading space pad: works around a genuine Octave regexprep
        % bug (confirmed via minimal reproduction, not a MatCont logic
        % error). Pattern '(^|\W)tok(\W|$)' with replacement
        % '$1tok2$2': when $1 matches via the zero-width '^' branch
        % while $2 captures a real \W character, Octave places $2's
        % text BEFORE the replacement instead of after (e.g. "a'"
        % becomes "'XXX" instead of "XXX'"). The reverse (real $1,
        % zero-width $2 from '$') is unaffected. Padding with a
        % leading space guarantees $1 always matches the real '\W'
        % branch, never '^', sidestepping the bug entirely. Stripped
        % back off below before building the result.
        eqn{row} = [' ' filterspaces(equations(row, :))];
        %maxlen = max(maxlen, length(eqn{row}));
    end
    for rename = [renamings_co, renamings_pa]
        eqn = regexprep(eqn, strcat('(^|\W)', rename{1}, '(\W|$)'), strcat('$1', rename{2}, '$2'));
        eqn = regexprep(eqn, strcat('(^|\W)', rename{1}, '(\W|$)'), strcat('$1', rename{2}, '$2')); %pattern overlap
    end
    maxlen = 0;
    for row = 1:size(equations, 1)
        eqn{row} = eqn{row}(2:end); % strip the leading pad back off
        maxlen = max(maxlen, length(eqn{row}));
    end
    equations = repmat(' ', size(equations, 1), maxlen);
    for row = 1:size(equations, 1)
        equations(row, :) = [eqn{row},   repmat(' ', 1, maxlen - length(eqn{row}))];
    end
    % Was: co/pa left as the stale empty CELL ARRAY {} (assigned at the
    % top of this function) whenever there were no coordinates/
    % parameters to rename - the strjoin() reassignment to a real
    % string was skipped entirely by the isempty() guard, since
    % renamings_co/renamings_pa are also empty in that case. Every
    % caller of this function expects co/pa to come back as strings
    % (e.g. systems_standalone.m immediately does
    % gds.parameters = toGdsStruct(pa), and toGdsStruct calls
    % strsplit(pa, ',') unconditionally) - a stale {} reaching
    % strsplit() fails outright ("strsplit: S and DEL must be string
    % values"), reported by a real user creating a new system with no
    % parameters. Always reassign to a real (possibly empty) string.
    if ~isempty(renamings_co)
        co = strjoin(renamings_co(2,:), ',');
    else
        co = '';
    end
    if ~isempty(renamings_pa)
        pa = strjoin(renamings_pa(2,:), ',');
    else
        pa = '';
    end
    
end

