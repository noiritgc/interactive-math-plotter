function plotit(type, xVals, yVals)
    switch type
        case 0
            degree = askDegree('Classic polynomial degree', 2);
            [xC, yC, description] = classicPolynomialFit(xVals, yVals, degree);
            figure('Name', 'Classic Polynomial Fit', 'NumberTitle', 'off');
            plot(xVals, yVals, 'ro', 'DisplayName', 'Data points'); hold on;
            plot(xC, yC, 'b-', 'LineWidth', 2, 'DisplayName', sprintf('Degree %d fit', degree));
            xlabel('x'); ylabel('y');
            title('Classic Polynomial Fit');
            grid on;
            legend('Location', 'best');
            displayFunctionText(description, 'Derived Function');

        case 1
            lambda = 1e-6;
            p = 1 / (1 + lambda);
            [xC, yC, description] = smoothingSplineFit(xVals, yVals, p, lambda);
            figure('Name', 'Parametric Cubic Smoothing Spline', 'NumberTitle', 'off');
            plot(xVals, yVals, 'ro', 'DisplayName', 'Data points'); hold on;
            plot(xC, yC, 'b-', 'LineWidth', 2, 'DisplayName', 'Spline curve');
            xlabel('x'); ylabel('y');
            title('Parametric Cubic Smoothing Spline');
            grid on;
            axis equal;
            legend('Location', 'best');
            displayFunctionText(description, 'Derived Parametric Spline');

        case 2
            degree = askDegree('Parametric polynomial degree', 3);
            [xC, yC, description] = parametricPolynomialFit(xVals, yVals, degree);
            figure('Name', 'Parametric Polynomial Fit', 'NumberTitle', 'off');
            plot(xVals, yVals, 'ro', 'DisplayName', 'Data points'); hold on;
            plot(xC, yC, 'b-', 'LineWidth', 2, 'DisplayName', sprintf('Degree %d parametric fit', degree));
            xlabel('x'); ylabel('y');
            title('Parametric Polynomial Fit');
            grid on;
            axis equal;
            legend('Location', 'best');
            displayFunctionText(description, 'Derived Parametric Polynomial');

        otherwise
            error('Unknown fit type: %d', type);
    end
end

function degree = askDegree(prompt, defaultDegree)
    answer = inputdlg({prompt}, 'Degree Selection', 1, {num2str(defaultDegree)});
    if isempty(answer)
        error('Degree selection cancelled.');
    end
    degree = str2double(answer{1});
    if isnan(degree) || degree < 0 || degree ~= round(degree)
        error('Degree must be a nonnegative integer.');
    end
end

function [xC, yC, description] = classicPolynomialFit(xVals, yVals, degree)
    n = numel(xVals);
    A = zeros(n, degree + 1);
    for i = 1:n
        A(i, :) = xVals(i).^(0:degree);
    end
    C = A \ yVals(:);
    xC = linspace(min(xVals), max(xVals), 500);
    yC = polyval(flip(C), xC);
    description = {
        'Classic polynomial fit';
        sprintf('Degree: %d', degree); 
        'Derived function:'; 
        sprintf('y = %s', polynomialString(C, 'x'));
        ' '; 
        'Coefficients are listed from constant term to highest-power term.'};
end

function [xC, yC, description] = smoothingSplineFit(xVals, yVals, p, lambda)
    tList = computeChordParameters(xVals, yVals);
    spX = csaps(tList, xVals(:), p);
    spY = csaps(tList, yVals(:), p);
    tQuery = linspace(0, 1, 500);
    xC = fnval(spX, tQuery);
    yC = fnval(spY, tQuery);
    ppX = fn2fm(spX, 'pp');
    ppY = fn2fm(spY, 'pp');
    description = {
        'Parametric cubic smoothing spline';
        sprintf('Smoothing parameter: lambda = %.1e, p = %.4g', lambda, p);
        'Derived parameterization:';
        'x(t) = csaps(tList, xVals, p)';
        'y(t) = csaps(tList, yVals, p)';
        sprintf('Available spline segments: %d', numel(ppX.breaks)-1);
        ' '; 
        'Note: x(t) and y(t) are piecewise cubic spline functions over normalized chord-length t in [0,1].'};
end

function [xC, yC, description] = parametricPolynomialFit(xVals, yVals, degree)
    tList = computeChordParameters(xVals, yVals);
    n = numel(xVals);
    A = zeros(n, degree + 1);
    for i = 1:n
        A(i, :) = tList(i).^(0:degree);
    end
    Cx = A \ xVals(:);
    Cy = A \ yVals(:);
    tQuery = linspace(0, 1, 500);
    xC = polyval(flip(Cx), tQuery);
    yC = polyval(flip(Cy), tQuery);
    description = {
        'Parametric polynomial fit';
        sprintf('Degree: %d', degree);
        'Derived parameterization:';
        sprintf('x(t) = %s', polynomialString(Cx, 't'));
        sprintf('y(t) = %s', polynomialString(Cy, 't'));
        ' '; 
        'Parameter t is normalized chord-length over the drawn path (t in [0,1]).'};
end

function tList = computeChordParameters(xVals, yVals)
    n = numel(xVals);
    tList = zeros(n, 1);
    for i = 2:n
        dX = xVals(i) - xVals(i-1);
        dY = yVals(i) - yVals(i-1);
        tList(i) = tList(i-1) + sqrt(dX^2 + dY^2);
    end
    tList = tList / tList(end);
end

function expr = polynomialString(coeffs, variable)
    terms = {};
    degree = numel(coeffs) - 1;
    for k = 0:degree
        c = coeffs(k + 1);
        if abs(c) < eps
            continue;
        end
        if k == 0
            term = sprintf('%.6g', c);
        else
            cAbs = abs(c);
            if abs(cAbs - 1) < eps
                coeffText = '';
            else
                coeffText = sprintf('%.6g*', cAbs);
            end
            if k == 1
                powerText = variable;
            else
                powerText = sprintf('%s^%d', variable, k);
            end
            term = [coeffText powerText];
            if c < 0
                term = ['- ' term];
            elseif ~isempty(terms)
                term = ['+ ' term];
            end
        end
        terms{end+1} = term; %#ok<AGROW>
    end
    if isempty(terms)
        expr = '0';
    else
        expr = strtrim(strjoin(terms, ' '));
    end
end

function displayFunctionText(lines, titleText)
    fig = figure('Name', titleText, 'NumberTitle', 'off', ...
        'MenuBar', 'none', 'ToolBar', 'none', 'Position', [100 100 600 280]);
    movegui(fig, 'center');
    uicontrol('Parent', fig, 'Style', 'edit', ...
        'Units', 'normalized', ...
        'Position', [0.02 0.02 0.96 0.96], ...
        'String', lines, ...
        'FontName', 'FixedWidth', ...
        'FontSize', 10, ...
        'HorizontalAlignment', 'left', ...
        'Enable', 'inactive', ...
        'Max', 2);
end