"""Uji regresi: hasil harus sama dengan Tabel II & III pada paper.
Jalankan: python test_model.py   (atau: pytest)"""
from jragung_model import Params, run_scenarios

TABLE_II = {  # Qp: (Qo_maks, Hmaks, jagaan, reduksi %, tunda jam, overtop)
    500:  (261, 2.20, 7.30, 47.8, 6.45, False),
    1000: (590, 3.79, 5.71, 41.0, 5.57, False),
    2000: (1304, 6.43, 3.07, 34.8, 4.85, False),
    3500: (2475, 9.72, -0.22, 29.3, 4.27, True),
}


def test_table_ii():
    for qp, r in zip(TABLE_II, run_scenarios(Params(), tuple(TABLE_II))):
        Op, H, fb, red, lag, ot = TABLE_II[qp]
        assert abs(r["Op"] - Op) < 1.0
        assert abs(r["Hmax"] - H) < 0.01
        assert abs(r["freeboard"] - fb) < 0.01
        assert abs(r["attn_pct"] - red) < 0.1
        assert abs(r["lag_h"] - lag) < 0.01
        assert r["overtop"] == ot


def test_seepage_and_hydrostatic():
    r = run_scenarios(Params(), (1000,))[0]
    assert abs(r["q_nwl"] - 6.7e-7) < 0.05e-7
    assert abs(r["F_nwl"] / 1000 - 12.3) < 0.05


def test_jump_froude():
    r = run_scenarios(Params(), (500,))[0]
    assert abs(r["jump_peak"][3] - 20.9) < 0.1


if __name__ == "__main__":
    test_table_ii(); test_seepage_and_hydrostatic(); test_jump_froude()
    print("Semua uji lulus.")
