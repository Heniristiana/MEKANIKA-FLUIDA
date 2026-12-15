"""Model mekanika fluida Bendungan Jragung (port Python dari jragung_model.m).

Fenomena: (1) penelusuran banjir level-pool (RK4), (2) kurva debit pelimpah +
overtopping, (3) rembesan Dupuit + garis freatik, (4) gaya hidrostatik,
(5) loncatan hidrolik (Belanger). Hanya butuh NumPy.
"""
from dataclasses import dataclass, replace
import numpy as np


@dataclass
class Params:
    # --- numerik ---
    T_sim: float = 72.0      # durasi simulasi [jam]
    dt: float = 60.0         # langkah waktu [s]
    # --- hidrograf masuk ---
    Q_peak: float = 1000.0   # debit puncak [m3/s]
    Q_base: float = 20.0     # debit dasar [m3/s]
    t_peak: float = 6.0      # waktu puncak [jam]
    n_shape: float = 2.0     # faktor bentuk
    # --- waduk & pelimpah ---
    h_nwl: float = 50.0      # kedalaman MAN = mercu pelimpah [m]  (asumsi)
    h0: float = 50.0         # kedalaman awal [m]
    S_nwl: float = 90e6      # tampungan pada MAN [m3]             (literatur)
    m_S: float = 2.5         # eksponen kurva tampungan            (asumsi)
    C_spill: float = 2.0     # koefisien debit pelimpah [m^0.5/s]  (asumsi)
    L_spill: float = 40.0    # lebar efektif pelimpah [m]          (asumsi)
    P_spill: float = 45.0    # tinggi jatuh [m]                    (asumsi)
    # --- tubuh bendungan ---
    H_dam: float = 59.5      # tinggi main dam [m]                 (literatur)
    C_ot: float = 1.7        # koefisien limpasan puncak           (asumsi)
    L_dam: float = 300.0     # panjang puncak [m]                  (asumsi)
    b_crest: float = 10.0    # lebar puncak [m]                    (asumsi)
    m_up: float = 3.0        # lereng hulu 1:3                     (asumsi)
    m_down: float = 2.5      # lereng hilir 1:2,5                  (asumsi)
    k_core: float = 1e-7     # permeabilitas efektif [m/s]         (asumsi)
    # --- konstanta ---
    rho: float = 1000.0
    g: float = 9.81


def inflow(t, p):
    tp = p.t_peak * 3600.0
    x = t / tp
    return p.Q_base + (p.Q_peak - p.Q_base) * (x * np.exp(1.0 - x)) ** p.n_shape


def outflow(h, p):
    H = max(h - p.h_nwl, 0.0)
    q = p.C_spill * p.L_spill * H ** 1.5                      # pelimpah
    Hd = max(h - p.H_dam, 0.0)
    return q + p.C_ot * p.L_dam * Hd ** 1.5                   # overtopping


def _dhdt(t, h, p):
    A = p.m_S * p.S_nwl * max(h, 1.0) ** (p.m_S - 1.0) / p.h_nwl ** p.m_S
    return (inflow(t, p) - outflow(h, p)) / A


def seep_length(h1, p):
    return p.b_crest + p.m_up * (p.H_dam - h1) + p.m_down * p.H_dam


def jump_calc(Q, p):
    """Return [Q, q, y1, Fr1, y2, Lj, dE]."""
    q = Q / p.L_spill
    H = (Q / (p.C_spill * p.L_spill)) ** (2.0 / 3.0)
    E0 = p.P_spill + H
    yc = (q ** 2 / p.g) ** (1.0 / 3.0)
    lo, hi = 1e-4, yc
    for _ in range(80):                                       # bisection, cabang superkritis
        y1 = 0.5 * (lo + hi)
        f = y1 + q ** 2 / (2 * p.g * y1 ** 2) - E0
        if f > 0:
            lo = y1
        else:
            hi = y1
    Fr = q / (y1 * np.sqrt(p.g * y1))
    y2 = 0.5 * y1 * (np.sqrt(1 + 8 * Fr ** 2) - 1)
    dE = (y2 - y1) ** 3 / (4 * y1 * y2)
    return np.array([Q, q, y1, Fr, y2, 6 * y2, dE])


def simulate(p: Params) -> dict:
    N = int(round(p.T_sim * 3600 / p.dt))
    t = np.arange(N + 1) * p.dt
    h = np.zeros(N + 1)
    h[0] = p.h0
    I = np.array([inflow(tk, p) for tk in t])
    for k in range(N):
        t0, h0 = t[k], h[k]
        k1 = _dhdt(t0, h0, p)
        k2 = _dhdt(t0 + p.dt / 2, h0 + p.dt * k1 / 2, p)
        k3 = _dhdt(t0 + p.dt / 2, h0 + p.dt * k2 / 2, p)
        k4 = _dhdt(t0 + p.dt, h0 + p.dt * k3, p)
        h[k + 1] = h0 + p.dt * (k1 + 2 * k2 + 2 * k3 + k4) / 6
    O = np.array([outflow(hk, p) for hk in h])

    r = dict(t_h=t / 3600, I=I, O=O, h=h)
    r["Ip"] = I.max()
    ip, iI = int(O.argmax()), int(I.argmax())
    r["Op"] = O[ip]
    r["lag_h"] = r["t_h"][ip] - r["t_h"][iI]
    r["hmax"] = h.max()
    r["Hmax"] = max(r["hmax"] - p.h_nwl, 0.0)
    r["freeboard"] = p.H_dam - r["hmax"]
    r["attn_pct"] = 100 * (r["Ip"] - r["Op"]) / r["Ip"]
    r["overtop"] = bool(r["hmax"] > p.H_dam)

    # (2) kurva debit
    Hr = np.arange(0, (p.H_dam - p.h_nwl) + 1.5 + 1e-9, 0.25)
    r["rating"] = np.column_stack([Hr, [outflow(p.h_nwl + x, p) for x in Hr]])

    # (3) rembesan
    h1 = np.arange(5, p.H_dam + 1e-9, 1.0)
    q = np.array([p.k_core * x ** 2 / (2 * seep_length(x, p)) for x in h1])
    r["seep"] = np.column_stack([h1, q * 1e6, q * p.L_dam * 1e3])   # h, mm2/s, L/s
    hs = min(r["hmax"], p.H_dam)
    Ls = seep_length(hs, p)
    x = np.linspace(0, Ls, 60)
    r["phreatic"] = np.column_stack([x, hs * np.sqrt(np.maximum(1 - x / Ls, 0))])
    r["q_nwl"] = p.k_core * p.h_nwl ** 2 / (2 * seep_length(p.h_nwl, p))
    r["Q_seep_nwl_Ls"] = r["q_nwl"] * p.L_dam * 1e3

    # (4) hidrostatik
    hh = np.arange(0, p.H_dam + 1e-9, 1.0)
    F = 0.5 * p.rho * p.g * hh ** 2 / 1000                          # kN/m
    r["hydro"] = np.column_stack([hh, F, hh / 3])
    r["F_nwl"] = 0.5 * p.rho * p.g * p.h_nwl ** 2 / 1000

    # (5) loncatan hidrolik
    Qs = np.linspace(100, max(r["Op"], 500) * 1.2, 25)
    r["jump_sweep"] = np.array([jump_calc(x, p) for x in Qs])
    r["jump_peak"] = jump_calc(max(r["Op"], 1.0), p)
    return r


def run_scenarios(p: Params, scenarios=(500, 1000, 2000, 3500)):
    return [simulate(replace(p, Q_peak=float(qp), h0=p.h_nwl)) for qp in scenarios]
