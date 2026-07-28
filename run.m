close all
clear

choice = menu('Choose fitting mode', ...
    'Classic polynomial fit', ...
    'Parametric cubic smoothing spline', ...
    'Parametric polynomial fit');

if choice == 0
    return;
end

type = choice - 1;

[xVals, yVals] = graphit(type);
plotit(type, xVals, yVals);