"""Ekspor hasil simulasi ke berkas .dat (untuk GNUplot) dan tabel LaTeX."""
import os
import numpy as np
from jragung_model import run_scenarios


def _write(path, M, header):
    np.savetxt(path, M, fmt="%.6g", header=header, comments="# ")


def export_all(p, outdir, scenarios=(500, 1000, 2000, 3500)):
    os.makedirs(outdir, exist_ok=True)
    R = run_scenarios(p, scenarios)
    cols = [R[0]["t_h"]]
    for r in R:
        cols += [r["I"], r["O"], r["h"]]
    _write(os.path.join(outdir, "routing.dat"), np.column_stack(cols),
           "t[jam] | per skenario: I[m3/s] O[m3/s] h[m]")
    ib = int(np.argmin(np.abs(np.array(scenarios) - 1000)))   # skenario acuan grafik
    rb = R[ib]
    _write(os.path.join(outdir, "rating.dat"), rb["rating"], "H[m] Q[m3/s]")
    _write(os.path.join(outdir, "phreatic.dat"), rb["phreatic"], "x[m] y[m]")
    _write(os.path.join(outdir, "seepage.dat"), rb["seep"][:, :2], "h1[m] q[mm2/s]")
    _write(os.path.join(outdir, "hydrostatic.dat"), rb["hydro"], "h[m] F[kN/m] lengan[m]")
    _write(os.path.join(outdir, "jump.dat"), rb["jump_sweep"], "Q q y1 Fr1 y2 Lj dE")

    with open(os.path.join(outdir, "tabel_II.tex"), "w") as f:
        for qp, r in zip(scenarios, R):
            st = "Overtopping" if r["overtop"] else "Aman"
            f.write(f"{qp:g} & {r['Op']:.0f} & {r['Hmax']:.2f} & {r['freeboard']:.2f} & "
                    f"{r['attn_pct']:.1f} & {r['lag_h']:.2f} & {st} \\\\\n")
    with open(os.path.join(outdir, "tabel_III.tex"), "w") as f:
        for r in R:
            Q, q, y1, Fr, y2, Lj, dE = r["jump_peak"]
            f.write(f"{Q:.0f} & {q:.2f} & {y1:.2f} & {Fr:.1f} & {y2:.2f} & {Lj:.1f} & {dE:.2f} \\\\\n")
    return R
