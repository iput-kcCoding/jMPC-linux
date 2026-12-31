# jMPC on Linux

This repository makes jMPC v3.22 (upstream commit 756b9db) build and run on Linux. The Windows path
through the code is kept. Algorithms are unchanged.

## Install

MATLAB (needs a compiler supported by your release, see `mex -setup C`):

```matlab
cd jMPC-linux
jMPC_Install          % adds the paths, compiles missing MEX files, runs the self test
```

GNU Octave 8 or later with the `control` package and `mkoctfile`:

```matlab
addpath(genpath(pwd)); pkg load control
jMPC_Mex_Install('all')
jMPC_Linux_Test
```

`jMPC_Mex_Install` takes `'solvers'`, `'engine'`, `'simulink'`, `'jacobian'` or `'all'`.
If MATLAB's `libut` cannot be linked, add `-DJMPC_NO_LIBUT` (Ctrl-C then no longer stops a long run).

## What was changed

| Area | Change |
|---|---|
| Timing, aligned memory, Ctrl-C | moved to `Solvers/Source/Include/jmpc_platform.h` (Windows and POSIX) |
| Globals `y0`, `u`, `x`, ... | made static or hidden. `y0` is a Bessel function in `libm` |
| `djacobi.c` | built-in central difference Jacobian; Intel MKL is optional (`-DUSE_MKL`) |
| GUI | rewritten without GUIDE `.fig` files and the P-code of `tabpanel`, which MATLAB R2023a no longer runs. `DrawMode` and `EraseMode` are replaced |
| Installer | `pathsep`/`filesep`, `mexa64`, compiles from source |
| `embed()` | file name case, `string.h`, `generic` benchmark on POSIX, `y0` renamed `yfree` |
| `fields`, `strfind(str,13)`, `hasdelay` | replaced where GNU Octave has no equivalent |
| `jMPCEmbed.c` | bug fix: `Ou` read the wrong element when a measured disturbance precedes a manipulated input |
| Steady state solver | in Octave the event based stop is replaced by integration plus `fsolve` |

## LaTeX text in plots

All plots typeset titles, axis labels, legends and axis numbers with the LaTeX interpreter.
Names and units from `jMPCset` may be plain text, simple TeX markup or LaTeX:

```matlab
opts = jMPCset('InputNames',{'Pump 1','$q_{\mathrm{in}}$'},'InputUnits',{'V','m^3/s'});
jMPCinterpreter('tex')     % back to the fonts of jMPC 3.22, 'latex' is the default
```

MATLAB contains its own LaTeX. Octave needs the Qt graphics, `latex` and `dvipng`
(`sudo apt install texlive-latex-base dvipng`), otherwise it falls back to `'tex'`.
The numbers on the axes keep the normal font in Octave, because Octave 8.4 can crash when it
prints them with LaTeX.

## Documentation

The folder `Documentation` is a Sphinx project now. `make html` and `make latexpdf` build it,
see `Documentation/README.md`.

## Test status

Tested on Ubuntu 24.04, GCC 13, GNU Octave 8.4 (control 4.0.1):

- `jMPC_Linux_Test`: QP solvers, MATLAB code and MEX engine against the MATLAB results shipped with jMPC.
- `Solvers/Source/Test Files/test_sfcn_stub.m`: the S Function source against the same results,
  through a small replacement for the Simulink headers.
- `embed()` with `verifympc`, double and single precision, and the `generic` benchmark.
- The GUI: all buttons, tabs, dialogs and seven of the eight examples, with a replacement for
  `timer`, which Octave does not have. The Wood Berry example needs LTI dead time.
- The scripts in `Examples`, except the cells that need Simulink, a serial port or LTI dead time.

MATLAB R2023a on Linux: tried by hand by the maintainer on 31 December 2026, and it works. There is no
record for each item, so these checks are useful on another computer or release:

1. `jMPC_Install` and `jMPC_Install_Test`
2. `jMPC_Mex_Install('simulink')`, then `sim(MPC1,simopts,'Simulink')` and the models in `Simulink/`
3. The GUI: `jMPC_GUI_Test`, then `jMPCtool` by hand
4. The LaTeX labels of `plot`, `compare`, the GUI and the scrolling plots

Not confirmed: PIL over a serial port (`/dev/ttyUSB0` or `/dev/ttyACM0` instead of `COMx`).
