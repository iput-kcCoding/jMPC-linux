# plot

Plot the results from a jMPC Simulation.

## Syntax

> `plot(jMPCobj,jSIMobj)`

> `plot(jMPCobj,jSIMobj,mode)`

> `plot(jMPCobj,jSIMobj,plot_model)`

## Description

`plot(jMPCobj,jSIMobj)` takes the simulation results stored in the `jSIMobj`, together with the controller sizes & setup in the `jMPCobj`, and generates a summary plot, shown in the plot examples below.

`plot(jMPCobj,jSIMobj,mode)` allows the user to specify the plot mode from the following:

|  |  |
| --- | --- |
| `'summary'` | A single figure overview of the simulation |
| `'detail'` | A summary figure (above) with 1 figure detailing the outputs, and 1 figure detailing the inputs. Horizontal lines indicating constraints will be automatically drawn if they fall within a dynamic tolerance of the response. If names have been added to the inputs and outputs these will also be drawn on these plots. |
| `'timing'` | A timing summary plot. |
| `'timingbreakdown'` | A timing breakdown plot. Only available for MATLAB simulations. |

`plot(jMPCobj,jSIMobj,mode,plot_model)` specifies whether the MPC model states and outputs are plotted on top of the plant states and outputs. 1 enables this feature and 0 (default) disables this feature. Useful for comparing simulations when the Model and Plant are different (e.g. one is nonlinear).

## LaTeX Text

Titles, axis labels and legends are typeset with the LaTeX interpreter. The names and units set with [`jMPCset`](./jmpcset.md) can be plain text, simple TeX markup or LaTeX:

```matlab
opts = jMPCset('InputNames',{'Motor 1','$V_b$'},...
               'InputUnits',{'V','V'});
```

`jMPCinterpreter('tex')` returns to the fonts of earlier versions and `jMPCinterpreter('latex')` selects LaTeX again. The choice is kept until MATLAB is closed. See [jMPC on Linux](../../linux.md) for what GNU Octave needs.

![plot latex](../../_images/plot_latex.png)

## Example Plots

All plots below are generated from the linear MPC example - Oscillatory SISO Example, in the Examples folder.

### Summary [Left], Summary with Model Output & States [Right]

![plot sum](../../_images/plot_sum.png)

### Detail

![plot detail](../../_images/plot_detail.png)

![plot detail2](../../_images/plot_detail2.png)

### Timing

![plot timing](../../_images/plot_timing.png)

### Timing Breakdown
Note this plot type is only compatible with MATLAB jMPC Simulations (not MEX or Simulink).

![plot timingbreakdown](../../_images/plot_timingbreakdown.png)
