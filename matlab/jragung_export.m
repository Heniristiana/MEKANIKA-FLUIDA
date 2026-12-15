function R = jragung_export(p, outdir, scen)
% JRAGUNG_EXPORT Tulis keluaran numerik ke .dat (untuk GNUplot) dan tabel LaTeX.
%   R = jragung_export(p, outdir, [500 1000 2000 3500])
%   Format berkas identik dengan python/jragung_export.py.
if nargin < 3, scen = [500 1000 2000 3500]; end
if ~exist(outdir,'dir'), mkdir(outdir); end

n = numel(scen); R = cell(1,n);
for k = 1:n
    q = p; q.Q_peak = scen(k); q.h0 = q.h_nwl;
    R{k} = jragung_model(q);
end

M = R{1}.t_h(:);
for k = 1:n
    M = [M R{k}.I(:) R{k}.O(:) R{k}.h(:)];          %#ok<AGROW>
end
writeDat(fullfile(outdir,'routing.dat'), M, 't[jam] | per skenario: I[m3/s] O[m3/s] h[m]');

[~, ib] = min(abs(scen - 1000));                     % skenario acuan grafik
rb = R{ib};
writeDat(fullfile(outdir,'rating.dat'),      rb.rating,        'H[m] Q[m3/s]');
writeDat(fullfile(outdir,'phreatic.dat'),    rb.phreatic,      'x[m] y[m]');
writeDat(fullfile(outdir,'seepage.dat'),     rb.seep(:,1:2),   'h1[m] q[mm2/s]');
writeDat(fullfile(outdir,'hydrostatic.dat'), rb.hydro,         'h[m] F[kN/m] lengan[m]');
writeDat(fullfile(outdir,'jump.dat'),        rb.jump_sweep,    'Q q y1 Fr1 y2 Lj dE');

fid = fopen(fullfile(outdir,'tabel_II.tex'),'w');
for k = 1:n
    r = R{k};
    if r.overtop, st = 'Overtopping'; else, st = 'Aman'; end
    fprintf(fid,'%g & %.0f & %.2f & %.2f & %.1f & %.2f & %s \\\\\n', ...
        scen(k), r.Op, r.Hmax, r.freeboard, r.attn_pct, r.lag_h, st);
end
fclose(fid);

fid = fopen(fullfile(outdir,'tabel_III.tex'),'w');
for k = 1:n
    j = R{k}.jump_peak;
    fprintf(fid,'%.0f & %.2f & %.2f & %.1f & %.2f & %.1f & %.2f \\\\\n', j);
end
fclose(fid);
end

function writeDat(path, M, hdr)
fid = fopen(path,'w');
fprintf(fid,'# %s\n', hdr);
fprintf(fid,[repmat('%.6g ',1,size(M,2)) '\n'], M');
fclose(fid);
end
