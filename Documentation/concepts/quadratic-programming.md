# Quadratic Programming Overview

As detailed in the [MPC](./model-predictive-control.md) overview the optimization problem that is to be solved at each sample is formulated as a [Quadratic Programming (QP) Problem](https://jonathancurrie.github.io/OPTI/examples/problem-types/qp/). This page gives a very brief overview of what a QP is within the MPC context and this toolbox.

## Standard jMPC QP Problem
The QP solved by the jMPC Toolbox takes the following form:

$$
\begin{aligned}
\min_{\mathbf x}\ &\frac12\mathbf x^T\mathbf H\mathbf x+\mathbf f^T\mathbf x\\
\text{subject to: }&\mathbf A\mathbf x\le\mathbf b
\end{aligned}
$$

where:

|  |  |  |
| --- | --- | --- |
| **H** | Quadratic (diagonal) and bilinear (off-diagonal) cost function terms | Dense Matrix, Symmetric |
| **f** | Linear cost function terms | Dense Vector |
| **A** | Linear inequality constraint terms | Dense Matrix |
| **b** | Linear inequality constraint right hand side | Dense Vector |
| **x** | Decision variables | Dense Vector |

For the purposes of this documentation the decision variable vector **x** is renamed to **z** to avoid conflicting with the state variable vector common in control.

## QP Example
In order to solve the QP at each sample within an MPC simulation, the jMPC Toolbox provides several [QP Solvers](../api/solvers.md), which all solve the problem as defined above. As an example of using one of the supplied solvers, consider the following (toy) example:

Minimise:

$$
j=\frac12\left(x_1^2+x_2^2+x_3^2\right)-2x_1-3x_2-x_3
$$

Subject to:

$$
\begin{aligned}x_1+x_2+x_3&\le1\\3x_1-2x_2-3x_3&\le1\\x_1-3x_2+2x_3&\le1\end{aligned}
$$

Rewrite in standard form:

$$
\begin{aligned}
&j=\frac12x^T\begin{bmatrix}1&0&0\\0&1&0\\0&0&1\end{bmatrix}x+\begin{bmatrix}-2\\-3\\-1\end{bmatrix}^Tx\\
&\text{s.t. }\begin{bmatrix}1&1&1\\3&-2&-3\\1&-3&2\end{bmatrix}x\le\begin{bmatrix}1\\1\\1\end{bmatrix}
\end{aligned}
$$

All supplied solvers use the same calling strategy, as follows:

> `[z,exitflag,iter] = qpsolver(H,f,A,b,maxiter,tol,verbose,z0,lam0,t0)`

Where the arguments are as follows:

|  |  |
| --- | --- |
| `H` | Cost function **H** matrix |
| `f` | Cost function **f** vector |
| `A` | Constraint function **A** matrix |
| `b` | Constraint function **b** vector |
| `maxiter` | Maximum number of iterations of the solver (optional) |
| `tol` | Convergence tolerance (scalar, optional) |
| `verbose` | 0 for no print out, 1 for print out (optional) |
| `z0` | Initial (warm start) decision variable vector (optional) |
| `lam0` | Initial (warm start) dual variable vector (optional) |
| `t0` | Initial (warm start) slack variable vector (optional) |

And the return variables are:

|  |  |
| --- | --- |
| `z` | Solution vector |
| `exitflag` | Flag indicating solver status (1 = solved, negative = failed) |
| `iter` | Number of iterations taken to solve |

The above problem can be solved using `quad_wright`, one of the supplied solvers with jMPC:

```matlab
%Define Problem
H = eye(3);
f = [-2;-3;-1];
A = [1 1 1;3 -2 -3; 1 -3 2];
b = [1;1;1];

%Setup Solver
maxiter = 30;
tol = 1e-6;
verbose = 1;

%Solve
[z,exitflag,iter] = quad_wright(H,f,A,b,maxiter,tol,verbose)
```

See the [QP Solvers](../api/solvers.md) page for more information on the supplied solvers and their algorithms.
