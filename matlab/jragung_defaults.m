function p = jragung_defaults()
% JRAGUNG_DEFAULTS Parameter bawaan model Bendungan Jragung (Tabel I paper).
% Nilai bertanda (asumsi) harus diganti dengan data desain/lapangan.

% --- numerik ---
p.T_sim   = 72;      % durasi simulasi [jam]
p.dt      = 60;      % langkah waktu [s]
% --- hidrograf masuk ---
p.Q_peak  = 1000;    % debit puncak [m3/s]
p.Q_base  = 20;      % debit dasar [m3/s]            (asumsi)
p.t_peak  = 6;       % waktu puncak [jam]            (asumsi)
p.n_shape = 2;       % faktor bentuk                 (asumsi)
% --- waduk & pelimpah ---
p.h_nwl   = 50;      % kedalaman MAN = mercu [m]     (asumsi)
p.h0      = p.h_nwl; % kedalaman awal [m]
p.S_nwl   = 90e6;    % tampungan pada MAN [m3]       (literatur)
p.m_S     = 2.5;     % eksponen tampungan            (asumsi)
p.C_spill = 2.0;     % koefisien debit [m^0.5/s]     (asumsi)
p.L_spill = 40;      % lebar efektif pelimpah [m]    (asumsi)
p.P_spill = 45;      % tinggi jatuh [m]              (asumsi)
% --- tubuh bendungan ---
p.H_dam   = 59.5;    % tinggi main dam [m]           (literatur)
p.C_ot    = 1.7;     % koef. limpasan puncak         (asumsi)
p.L_dam   = 300;     % panjang puncak [m]            (asumsi)
p.b_crest = 10;      % lebar puncak [m]              (asumsi)
p.m_up    = 3;       % lereng hulu 1:3               (asumsi)
p.m_down  = 2.5;     % lereng hilir 1:2,5            (asumsi)
p.k_core  = 1e-7;    % permeabilitas efektif [m/s]   (asumsi)
% --- konstanta ---
p.rho = 1000;
p.g   = 9.81;
end
