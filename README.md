# Interactive Math Plotter

An interactive MATLAB toolkit for drawing point clouds and fitting curves to them.

This repository includes:

- `run.m` — entry point that prompts the user to choose a fit type and then launches the interactive drawing tool.
- `graphit.m` — interactive drawing UI where the user can click-and-drag to define data points.
- `plotit.m` — fitting engine that computes the curve, plots it, and displays the analytic function descriptions.

## Purpose

This project is designed to make mathematical curve fitting accessible through an interactive drawing interface. Users can sketch a shape, then choose between: classic polynomial regression, parametric polynomial fitting, or a smoothing cubic spline.

## Features

- Interactive point capture using a MATLAB figure window
- Clear / Finish controls for a smoother workflow
- Classic polynomial fit for curves of the form `y = f(x)`
- Parametric polynomial fit for planar curves `x(t), y(t)`
- Parametric cubic smoothing spline for piecewise-smooth parametric curves
- Readable text output of derived equations

## Usage

1. Launch MATLAB.
2. Run `run.m` from the repository folder.
3. Select a fitting mode:
   - Classic polynomial fit
   - Parametric cubic smoothing spline
   - Parametric polynomial fit
4. Draw your curve by pressing and holding the left mouse button inside the figure.
5. Use `Clear` to reset the input if needed.
6. Press `Finish` to compute and display the fitted curve.

## Mathematical methodology

### 1. Classic polynomial fit

The classic polynomial fit computes a polynomial function `y = p(x)` of degree `d` that approximates the drawn points.

Given `n` data pairs `(x_i, y_i)`, the polynomial model is:

```
y = c_0 + c_1 x + c_2 x^2 + ... + c_d x^d
```

This can be written as a linear system:

```
A c = y
```

where

- `A` is the Vandermonde matrix of size `n x (d+1)` with entries `A(i, j) = x_i^(j-1)`,
- `c = [c_0; c_1; ...; c_d]` are the polynomial coefficients,
- `y = [y_1; y_2; ...; y_n]` are the observed outputs.

In MATLAB, the code constructs `A` as:

```matlab
A(i, :) = xVals(i).^(0:degree);
```

and solves for `c` using the backslash operator:

```matlab
C = A \ yVals(:);
```

The fitted curve is then evaluated on a dense set of x-values:

```matlab
xC = linspace(min(xVals), max(xVals), 500);
yC = polyval(flip(C), xC);
```

#### Notes

- The result is a least-squares polynomial approximation when `n > d + 1`.
- If the data are noisy, high-degree fitting can produce large oscillations (Runge phenomenon).
- The UI warns the user when `x` values are not monotonically increasing, since classic polynomial fitting assumes a function `y(x)`.

### 2. Parametric polynomial fit

A parametric polynomial fit models the path as two separate polynomial functions of a common parameter `t`:

```
x(t) = a_0 + a_1 t + a_2 t^2 + ... + a_d t^d

y(t) = b_0 + b_1 t + b_2 t^2 + ... + b_d t^d
```

This is useful for curves that are not functions in the classical sense, e.g. loops or shapes where `x` is not single-valued.

#### Parameterization

The code uses chord-length parameterization:

```
t_1 = 0

t_{i} = t_{i-1} + \sqrt{(x_i - x_{i-1})^2 + (y_i - y_{i-1})^2}
```

Then the parameter vector is normalized so that `t` lies in `[0, 1]`:

```
t = t / t_{n}
```

This produces a parameter that moves at approximately constant speed along the drawn curve.

#### Polynomial fitting

For each coordinate, the problem becomes solving a linear system:

```
A a = x
A b = y
```

where `A(i, j) = t_i^(j-1)`.

In MATLAB:

```matlab
A(i, :) = tList(i).^(0:degree);
Cx = A \ xVals(:);
Cy = A \ yVals(:);
```

The fitted parametric curve is evaluated as:

```matlab
tQuery = linspace(0, 1, 500);
xC = polyval(flip(Cx), tQuery);
yC = polyval(flip(Cy), tQuery);
```

#### Output

The code displays the resulting functions:

```
x(t) = a_0 + a_1 t + ...

y(t) = b_0 + b_1 t + ...
```

This is valuable for applications that need a smooth parametric representation of a planar path.

### 3. Parametric cubic smoothing spline

This mode fits a pair of cubic smoothing splines to `x(t)` and `y(t)` with the same parameterization.

A smoothing spline balances fidelity to the data and smoothness of the curve. The MATLAB `csaps` function implements cubic smoothing splines with parameter `p`.

#### Spline formulation

The smoothing spline minimizes a functional of the form:

```
J[f] = p \sum_{i=1}^{n} (y_i - f(t_i))^2 + (1 - p) \int (f''(t))^2 \, dt
```

For `x(t)` and `y(t)` separately, the code computes:

```matlab
spX = csaps(tList, xVals(:), p);
spY = csaps(tList, yVals(:), p);
```

The smoothing parameter `p` is derived from `lambda`:

```
p = 1 / (1 + \lambda)
```

In this repository `\lambda` is set to `1e-6`, so `p` is close to 1, favoring interpolation with slight smoothing.

#### Evaluation

The curve is evaluated on a dense parameter grid:

```matlab
tQuery = linspace(0, 1, 500);
xC = fnval(spX, tQuery);
yC = fnval(spY, tQuery);
```

This yields a smooth parametric path that honors the drawn points while reducing high-frequency oscillation.

## Code organization

- `run.m` selects the algorithm and starts the interactive session.
- `graphit.m` captures the user-sketched data and provides a direct drawing UI.
- `plotit.m` implements the fitting pipeline and text-based equation output.

## Practical uses

- Educational demonstrations of curve fitting and interpolation
- Rapid prototyping of planar path models
- Generating analytic parametric representations from drawn data
- Testing polynomial regression and spline behavior on user-provided shapes
- Visual experiments with curve smoothing vs exact fit

## How to extend

Potential extensions include:

- automatic degree selection using cross-validation or AIC/BIC
- support for rational curves or Bézier fitting
- dynamic smoothing control for the spline mode
- exporting parametric expressions to symbolic form
- adding noise filtering and outlier rejection

## License

Use this repository as a starting point for interactive curve-fitting projects in MATLAB. No license is defined in this repository, so please add one if you intend to publish or share it.
