function res = jragung_model(p)
% JRAGUNG_MODEL Simulasi fenomena mekanika fluida Bendungan Jragung.
%   res = jragung_model(p) menghitung:
%     (1) penelusuran banjir waduk (level-pool routing, RK4),
%     (2) kurva debit pelimpah dan overtopping,
%     (3) rembesan Dupuit + garis freatik parabolik,
%     (4) gaya hidrostatik pada muka hulu,
%     (5) loncatan hidrolik di kolam olak (Belanger).
%   Kompatibel dengan MATLAB dan GNU Octave (tanpa toolbox).

% ---------- (1) Penelusuran banjir ----------
N  = round(p.T_sim*3600/p.dt);
t  = (0:N)*p.dt;                       % [s]
h  = zeros(1,N+1); h(1) = p.h0;
I  = zeros(1,N+1); O = zeros(1,N+1);
for k = 1:N+1
    I(k) = inflow(t(k), p);
end
for k = 1:N
    t0 = t(k); h0 = h(k);
    k1 = dhdt(t0,         h0,               p);
    k2 = dhdt(t0+p.dt/2,  h0+p.dt*k1/2,     p);
    k3 = dhdt(t0+p.dt/2,  h0+p.dt*k2/2,     p);
    k4 = dhdt(t0+p.dt,    h0+p.dt*k3,       p);
    h(k+1) = h0 + p.dt*(k1+2*k2+2*k3+k4)/6;
end
for k = 1:N+1
    O(k) = outflow(h(k), p);
end

res.t_h = t/3600;
res.I   = I;
res.O   = O;
res.h   = h;
res.S   = p.S_nwl*(h/p.h_nwl).^p.m_S;
res.Ip  = max(I);
[res.Op, ip] = max(O);
res.t_Op_h   = res.t_h(ip);
[~, iI]      = max(I);
res.lag_h    = res.t_h(ip) - res.t_h(iI);
res.hmax     = max(h);
res.Hmax     = max(res.hmax - p.h_nwl, 0);     % tinggi energi di atas mercu
res.freeboard = p.H_dam - res.hmax;            % jagaan sisa [m]
res.attn_pct = 100*(res.Ip - res.Op)/res.Ip;   % reduksi puncak [%]
res.overtop  = res.hmax > p.H_dam;

% ---------- (2) Kurva debit ----------
Hr = (0:0.25:(p.H_dam-p.h_nwl)+1.5)';
Qr = zeros(size(Hr));
for k = 1:numel(Hr)
    Qr(k) = outflow(p.h_nwl + Hr(k), p);
end
res.rating = [Hr Qr];

% ---------- (3) Rembesan ----------
h1 = (5:1:p.H_dam)';
q  = zeros(size(h1));
for k = 1:numel(h1)
    Ls   = seepLength(h1(k), p);
    q(k) = p.k_core*h1(k)^2/(2*Ls);            % [m^2/s] per meter lebar
end
res.seep = [h1 q*1e6 q*p.L_dam*1e3];           % h, q[mm^2/s], Q_total[L/s]
hs = min(res.hmax, p.H_dam);
Ls = seepLength(hs, p);
x  = linspace(0, Ls, 60)';
res.phreatic = [x, hs*sqrt(max(1 - x/Ls,0))];  % garis freatik
res.q_nwl = p.k_core*p.h_nwl^2/(2*seepLength(p.h_nwl,p));
res.Q_seep_nwl_Ls = res.q_nwl*p.L_dam*1e3;     % [L/s]

% ---------- (4) Hidrostatik ----------
hh = (0:1:p.H_dam)';
F  = 0.5*p.rho*p.g*hh.^2/1000;                 % [kN/m]
res.hydro = [hh F hh/3];                       % h, F, lengan dari dasar
res.F_nwl = 0.5*p.rho*p.g*p.h_nwl^2/1000;

% ---------- (5) Loncatan hidrolik ----------
Qs = linspace(100, max(res.Op, 500)*1.2, 25)';
J  = zeros(numel(Qs), 7);
for k = 1:numel(Qs)
    J(k,:) = jumpCalc(Qs(k), p);
end
res.jump_sweep = J;                            % Q q y1 Fr y2 Lj dE
res.jump_peak  = jumpCalc(max(res.Op, 1), p);
end

% ======================= fungsi lokal =======================
function q = inflow(t, p)
tp = p.t_peak*3600;
x  = t/tp;
q  = p.Q_base + (p.Q_peak - p.Q_base)*(x*exp(1-x))^p.n_shape;
end

function Q = outflow(h, p)
H  = max(h - p.h_nwl, 0);
Q  = p.C_spill*p.L_spill*H^1.5;                % pelimpah
Hd = max(h - p.H_dam, 0);
Q  = Q + p.C_ot*p.L_dam*Hd^1.5;                % overtopping puncak
end

function d = dhdt(t, h, p)
A = p.m_S*p.S_nwl*max(h,1)^(p.m_S-1)/p.h_nwl^p.m_S;   % luas muka air [m^2]
d = (inflow(t,p) - outflow(h,p))/A;
end

function L = seepLength(h1, p)
L = p.b_crest + p.m_up*(p.H_dam - h1) + p.m_down*p.H_dam;
end

function r = jumpCalc(Q, p)
% r = [Q q y1 Fr y2 Lj dE]
q  = Q/p.L_spill;
H  = (Q/(p.C_spill*p.L_spill))^(2/3);
E0 = p.P_spill + H;                            % energi spesifik di kaki (tanpa gesekan)
yc = (q^2/p.g)^(1/3);
lo = 1e-4; hi = yc;
for it = 1:80                                  % bisection cabang superkritis
    y1 = 0.5*(lo+hi);
    f  = y1 + q^2/(2*p.g*y1^2) - E0;
    if f > 0, lo = y1; else, hi = y1; end
end
Fr = q/(y1*sqrt(p.g*y1));
y2 = 0.5*y1*(sqrt(1 + 8*Fr^2) - 1);
dE = (y2 - y1)^3/(4*y1*y2);
Lj = 6*y2;
r  = [Q q y1 Fr y2 Lj dE];
end
