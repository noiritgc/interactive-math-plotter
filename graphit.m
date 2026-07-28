function [x, y] = graphit(type)
    fig = figure('Name', 'Draw Data Points', ...
        'NumberTitle', 'off', ...
        'MenuBar', 'none', ...
        'ToolBar', 'none');
    movegui(fig, 'center');

    ax = axes('Parent', fig, 'Position', [0.05 0.15 0.9 0.78]);
    axis([0 10 0 10]);
    grid(ax, 'on');
    hold(ax, 'on');
    title(ax, 'Click and drag to draw');
    xlabel(ax, 'x');
    ylabel(ax, 'y');

    x = [];
    y = [];
    h = plot(ax, nan, nan, 'b-', 'LineWidth', 2);

    instructionText = 'Click and hold the left mouse button to draw your data. Use Clear to reset, then Finish when ready.';
    uicontrol('Parent', fig, 'Style', 'text', ...
        'Units', 'normalized', ...
        'Position', [0.05 0.94 0.9 0.05], ...
        'String', instructionText, ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', fig.Color, ...
        'FontSize', 10);

    statusText = uicontrol('Parent', fig, 'Style', 'text', ...
        'Units', 'normalized', ...
        'Position', [0.45 0.02 0.5 0.08], ...
        'String', 'Points drawn: 0', ...
        'HorizontalAlignment', 'left', ...
        'BackgroundColor', fig.Color, ...
        'FontSize', 10);

    uicontrol('Parent', fig, 'Style', 'pushbutton', ...
        'String', 'Clear', ...
        'Units', 'normalized', ...
        'Position', [0.05 0.02 0.18 0.08], ...
        'FontSize', 10, ...
        'Callback', @clearDraw);

    uicontrol('Parent', fig, 'Style', 'pushbutton', ...
        'String', 'Finish', ...
        'Units', 'normalized', ...
        'Position', [0.26 0.02 0.18 0.08], ...
        'FontSize', 10, ...
        'Callback', @finishDraw);

    set(fig, 'WindowButtonDownFcn', @startDraw);
    uiwait(fig);

    function updateStatus()
        set(statusText, 'String', sprintf('Points drawn: %d', numel(x)));
    end

    function clearDraw(~, ~)
        x = [];
        y = [];
        set(h, 'XData', nan, 'YData', nan);
        updateStatus();
    end

    function finishDraw(~, ~)
        if numel(x) < 2
            errordlg('Please draw at least two points before finishing.', 'Need more points');
            return;
        end

        if type == 0 && numel(x) > 1 && any(diff(x) < 0)
            choice = questdlg(...
                'Classic polynomial fitting works best when x values increase. Continue anyway?', ...
                'Nonmonotonic x values', 'Continue', 'Cancel', 'Continue');
            if strcmp(choice, 'Cancel')
                return;
            end
        end

        uiresume(fig);
        close(fig);
    end

    function startDraw(~, ~)
        set(fig, 'WindowButtonMotionFcn', @drawing);
        set(fig, 'WindowButtonUpFcn', @stopDraw);
    end

    function drawing(~, ~)
        pt = get(ax, 'CurrentPoint');
        newx = pt(1,1);
        newy = pt(1,2);

        if newx < 0 || newx > 10 || newy < 0 || newy > 10
            return;
        end

        if type == 0 && ~isempty(x) && newx < x(end)
            return;
        end

        x(end+1) = newx; %#ok<AGROW>
        y(end+1) = newy; %#ok<AGROW>
        set(h, 'XData', x, 'YData', y);
        updateStatus();
        drawnow;
    end

    function stopDraw(~, ~)
        set(fig, 'WindowButtonMotionFcn', '');
        set(fig, 'WindowButtonUpFcn', '');
    end
end