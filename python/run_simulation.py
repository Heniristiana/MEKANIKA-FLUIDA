"""Jalankan simulasi Bendungan Jragung dari terminal.

Contoh:
    python run_simulation.py                      # cetak Tabel II & III
    python run_simulation.py --export             # tulis ../data/*.dat (untuk GNUplot)
    python run_simulation.py --plot               # simpan grafik PNG ke ../figures
    python run_simulation.py --qpeak 2000 --k 1e-6 --plot
"""
import argparse
import os
from dataclasses import replace
from jragung_model import Params, run_scenarios, simulate
from jragung_export import export_all

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")


def print_tables(R, scen):
    print("\nTabel II - Hasil penelusuran banjir")
    print(f"{'Qp':>6} {'Qo,maks':>8} {'Hmaks':>7} {'Jagaan':>7} {'Reduksi%':>9} {'Tunda':>6}  Status")
    for qp, r in zip(scen, R):
        st = "Overtopping" if r["overtop"] else "Aman"
        print(f"{qp:6.0f} {r['Op']:8.0f} {r['Hmax']:7.2f} {r['freeboard']:7.2f} "
              f"{r['attn_pct']:9.1f} {r['lag_h']:6.2f}  {st}")
    print("\nTabel III - Loncatan hidrolik pada debit puncak keluar")
    print(f"{'Q':>6} {'q':>6} {'y1':>6} {'Fr1':>6} {'y2':>6} {'Lj':>7} {'dE':>6}")
    for r in R:
        print("{:6.0f} {:6.2f} {:6.2f} {:6.1f} {:6.2f} {:7.1f} {:6.2f}".format(*r["jump_peak"]))
    r = R[1]
    print(f"\nRembesan pada MAN : {r['q_nwl']:.2e} m2/s/m  ({r['Q_seep_nwl_Ls']:.2f} L/s sepanjang puncak)")
    print(f"Gaya hidrostatik  : {r['F_nwl']/1000:.2f} MN/m pada MAN")


def make_plots(R, scen, p, outdir):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    os.makedirs(outdir, exist_ok=True)
    rb = R[1]
    fig, ax = plt.subplots(2, 3, figsize=(13, 7))
    a = ax[0, 0]; a.plot(rb["t_h"], rb["I"], label="Masuk"); a.plot(rb["t_h"], rb["O"], "--", label="Keluar")
    a.set(title="Hidrograf masuk-keluar (Qp=1000)", xlabel="t (jam)", ylabel="Debit (m3/s)"); a.legend()
    a = ax[0, 1]
    for qp, r in zip(scen, R): a.plot(r["t_h"], r["h"], label=f"Qp={qp:g}")
    a.axhline(p.H_dam, color="k", ls="-.", label="Puncak bendungan"); a.axhline(p.h_nwl, color="gray", ls=":")
    a.set(title="Kedalaman air waduk", xlabel="t (jam)", ylabel="h (m)"); a.legend(fontsize=7)
    a = ax[0, 2]; a.plot(rb["rating"][:, 0], rb["rating"][:, 1])
    a.set(title="Kurva debit pelimpah", xlabel="H di atas mercu (m)", ylabel="Q (m3/s)")
    a = ax[1, 0]; a.plot(rb["phreatic"][:, 0], rb["phreatic"][:, 1])
    a.set(title="Garis freatik (Dupuit)", xlabel="x (m)", ylabel="y (m)")
    a = ax[1, 1]; a.plot(rb["hydro"][:, 0], rb["hydro"][:, 1] / 1000, color="purple")
    a.set(title="Gaya hidrostatik", xlabel="h (m)", ylabel="F (MN/m)")
    a = ax[1, 2]; J = rb["jump_sweep"]
    a.plot(J[:, 0], J[:, 3], label="Fr1"); a.set(title="Loncatan hidrolik", xlabel="Q (m3/s)", ylabel="Fr1")
    b = a.twinx(); b.plot(J[:, 0], J[:, 5], "r--"); b.set_ylabel("Lj (m)")
    for x in ax.flat: x.grid(alpha=.3)
    fig.tight_layout()
    path = os.path.join(outdir, "python_ringkasan.png")
    fig.savefig(path, dpi=150); print("Grafik tersimpan:", path)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--qpeak", type=float, help="jalankan satu skenario Qp (m3/s) saja")
    ap.add_argument("--k", type=float, help="permeabilitas k (m/s)")
    ap.add_argument("--export", action="store_true", help="tulis ../data/*.dat dan tabel .tex")
    ap.add_argument("--plot", action="store_true", help="simpan grafik PNG (matplotlib)")
    a = ap.parse_args()

    p = Params()
    if a.k:
        p = replace(p, k_core=a.k)
    if a.qpeak:
        print_single(simulate(replace(p, Q_peak=a.qpeak, h0=p.h_nwl)), a.qpeak)
        return
    scen = (500, 1000, 2000, 3500)
    R = export_all(p, os.path.join(ROOT, "data"), scen) if a.export else run_scenarios(p, scen)
    print_tables(R, scen)
    if a.export:
        print("\nData tersimpan di ../data/")
    if a.plot:
        make_plots(R, scen, p, os.path.join(ROOT, "figures"))


def print_single(r, qp):
    st = "OVERTOPPING" if r["overtop"] else "Aman"
    print(f"Qp={qp:g}: Qo,maks={r['Op']:.0f} m3/s, Hmaks={r['Hmax']:.2f} m, "
          f"jagaan={r['freeboard']:.2f} m, reduksi={r['attn_pct']:.1f}%, status={st}")


if __name__ == "__main__":
    main()
