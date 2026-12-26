# Photonic bands and far-field polarization in MATLAB

[中文首页](../README.md) · [COMSOL 中文指南](COMSOL.md) · [Download ZIP](https://github.com/Nestorhu/comsol-photonic-bands-polarization-matlab/archive/refs/heads/main.zip)

## Run the two examples

Unzip the repository, set the MATLAB current folder to the directory containing `make_gallery.m` and run the following command.

```matlab
make_gallery
```

This writes two figures to `gallery/` using only the four tables under [examples](../examples/). The examples run in MATLAB R2024a without COMSOL or LiveLink. The optional `slanCM` palette has a blue–white–red fallback. The tables retain the original numerical precision. Identifying headers have been removed.

For interactive figures run **one** of the scripts below. Both scripts clear the command window, clear workspace variables and close existing figures at startup. They preview without writing files by default.

| Dataset | Command | Solution index | Counterclockwise circle [x, y, radius] | Winding N | Charge q |
|---|---|---:|---|---:|---:|
| δ = 0 nm | [`plot_quadrant`](../plot_quadrant.m) | 1 | `[0 0 0.09]` | −2 | −1 |
| δ = 10 nm | [`plot_window`](../plot_window.m) | 3 | `[0.22 0 0.018]` | −1 | −½ |

### δ = 0 nm · Mirror reconstruction

![Band surface, Q, normalized S3, polarization ellipses, Poincaré sphere and cumulative winding for the first solution.](figures/delta0nm.png)

Two mirror operations expand a 16 × 16 first-quadrant grid to 31 × 31 points. The normalized S₃ scale spans ±0.03. All ellipses fall below the near-linear threshold. The path runs twice around the S₃ axis, nearly retracing itself. Panel (f) resolves the two turns.

### δ = 10 nm · Local window

![Six panels showing the third solution in a local momentum window. The winding ends at −1.](figures/delta10nm.png)

The 13 × 13 window uses the simulated points directly. At `(0.22, 0)` the frequency is 246.684581 THz, Q is about 29,381 and S₃/S₀ is −0.9998. The color scale spans ±1. Set `s3Max = 1` in both scripts to compare circular polarization on a common scale.

## Export your own data from COMSOL

Use a 3D electromagnetic eigenfrequency solution for a periodic slab. The steps below describe postprocessing in COMSOL 6.3. The repository includes exported data. Geometry, materials, open boundaries, mesh and eigensolver settings depend on your model.

### 1. Set up the parameter sweep

The script uses a common period `a` in both directions. In the examples `a = 700[nm]`. The plot labels use `P` for the same period. Define dimensionless parameters `kx2` and `ky2`, then define `kx = 2*pi*kx2/a` and `ky = 2*pi*ky2/a` in inverse meters. Use the corresponding in-plane wave vector for the lateral [Floquet periodic conditions](https://doc.comsol.com/6.3/doc/com.comsol.help.woptics/woptics_ug_modeling.5.09.html).

Choose **Study → Eigenfrequency** and a **Parametric Sweep** over **All combinations**. The example tables contain four solutions per point. Export each structure separately.

| Case | `kx2` | `ky2` | Rows per file |
|---|---|---|---:|
| `delta0nm` | `range(0,0.01,0.15)` | `range(0,0.01,0.15)` | 1,024 |
| `delta10nm` | `range(0.19,0.005,0.25)` | `range(-0.03,0.005,0.03)` | 676 |

### 2. Calculate the frequency and quality factor

Under **Results → Derived Values**, select **Eigenfrequencies (ewfd)** or add **Global Evaluation**. Choose all parameter combinations and all eigenfrequencies. The parameter and complex eigenfrequency columns come from the solution. Evaluate [`ewfd.freq` in THz and `ewfd.Qfactor` in unit 1](https://doc.comsol.com/6.3/doc/com.comsol.help.models.woptics.vertical_cavity_surface_emitting_laser/vertical_cavity_surface_emitting_laser.html) once each. The final five columns must appear in this order.

```text
kx2  ky2  f_complex_THz  f_real_THz  Q
```

Check the [eigenfrequency definition of Q](https://doc.comsol.com/6.3/doc/com.comsol.help.woptics/woptics_ug_modeling.5.38.html) against the third column. For positive real frequency, $Q=\mathrm{Re}(\tilde f)/(2|\mathrm{Im}(\tilde f)|)$. Store Q directly. MATLAB takes the logarithm for the plot. If the model includes absorption, Q also includes that loss. Very small imaginary parts require a convergence check.

### 3. Integrate the three complex electric-field components

Choose **Results → Derived Values → Integration → [Surface Integration](https://doc.comsol.com/6.3/doc/com.comsol.help.comsol/comsol_ref_results.37.089.html)**. Use the same eigenfrequency dataset, solution order and parameters. Select one complete unit-cell cross section parallel to xy in the homogeneous output medium, between the structure and the PML. Export the top and bottom sides separately.

Enter these six expressions in order. Replace `ewfd` with your physics tag if needed. The integrated quantities have units of V·m.

```text
real(exp(-i*(kx*x+ky*y))*conj(ewfd.Ex))
imag(exp(-i*(kx*x+ky*y))*conj(ewfd.Ex))
real(exp(-i*(kx*x+ky*y))*conj(ewfd.Ey))
imag(exp(-i*(kx*x+ky*y))*conj(ewfd.Ey))
real(exp(-i*(kx*x+ky*y))*conj(ewfd.Ez))
imag(exp(-i*(kx*x+ky*y))*conj(ewfd.Ez))
```

With the [COMSOL phasor convention](https://doc.comsol.com/6.3/doc/com.comsol.help.woptics/WaveOpticsModuleUsersGuide.pdf#page=57), the conjugation converts to the $e^{-i\omega t}$ convention used here. The phase factor removes the in-plane Bloch phase of the conjugated field. Each pair of columns represents the real and imaginary parts of $c_j=\int_A E_j^* e^{-i(k_x x+k_y y)}\,\mathrm dA$. This procedure extracts the zeroth diffraction order only. Preserve complex phase and avoid conjugating the exported values again.

```text
kx2  ky2  f_complex_THz  Re(cx)  Im(cx)  Re(cy)  Im(cy)  Re(cz)  Im(cz)
```

### 4. Save both tables and run MATLAB

[Export the tables](https://doc.comsol.com/6.3/doc/com.comsol.help.comsol/comsol_ref_results.37.218.html) at **Full** precision as whitespace-delimited text with `%` comment lines. Write each complex eigenfrequency as a single `a+bi` value in THz. Keep the first three columns identical row by row. Both axes must have at least two points and the rectangular grid must have the same number of modes at every point.

Create `data/` at the repository root and save `f_Q_sample.txt` and `surface_sample.txt` there. Local files take precedence. The scripts look for a matching example only if both local files are absent. The command window reports the directory used.

Edit section 1 of [plot_window.m](../plot_window.m) and run the script. Use [plot_quadrant.m](../plot_quadrant.m) only for data containing both zero axes when the selected mode obeys both mirror symmetries.

```matlab
tag   = 'sample';   % shared suffix of the two file names
mode  = 1;          % one-based index within each k point
bands = mode;       % or [1 2 3] to compare several modes
a     = 700e-9;     % period in meters
n1    = 1;          % refractive index on the integration side
side  = 1;          % +1 above, -1 below
loops = [];         % automatic circle, or one [kx2 ky2 radius] per row
```

A mode index follows the exported order. Check mode identity near crossings. The local TE/TM projection excludes evanescent and near-zero signals. For upward propagation, the projected Jones vector `(1,-i)` gives positive S₃. The ellipse colors are red for positive ellipticity, blue for negative and black below the absolute threshold `ellipLimit`.

The orange dot marks the start of the loop. The default winding is $N=\Delta\arg(s_1+i s_2)/(2\pi)$ with $s_j=S_j/S_0$. The polarization-axis charge is $q=N/2$. Avoid paths through undefined or circular polarization. Move the pointer over the winding curve to identify overlapping segments on the sphere. Read the results in `charges` and `paths{1}`.

Set `savePlots = true` for 1200 dpi PNG files, optional 2D SVG files and CSV tables. `plotsPerRow = 3` gives 3.5 cm panels and `2` gives 4 cm panels. The `PPT` subfolder holds clean square panels. Enable `showQ3D` for a Q surface and uncomment the S₁/S₀ and S₂/S₀ sections of [Plot_Stokes.m](../Plot_Stokes.m) as needed.
