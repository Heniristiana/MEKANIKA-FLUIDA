%% RUN_DEMO Simulasi tanpa GUI: cetak Tabel II & III dan ekspor data untuk GNUplot.
%  Jalankan dari folder matlab/:  >> run_demo
p    = jragung_defaults();
scen = [500 1000 2000 3500];
R    = jragung_export(p, fullfile(fileparts(mfilename('fullpath')),'..','data'), scen);

fprintf('\nTabel II - Hasil penelusuran banjir\n');
fprintf('%6s %8s %7s %7s %9s %6s  %s\n','Qp','Qo,maks','Hmaks','Jagaan','Reduksi%','Tunda','Status');
for k = 1:numel(scen)
    r = R{k};
    if r.overtop, st = 'Overtopping'; else, st = 'Aman'; end
    fprintf('%6.0f %8.0f %7.2f %7.2f %9.1f %6.2f  %s\n', scen(k), r.Op, r.Hmax, r.freeboard, r.attn_pct, r.lag_h, st);
end
fprintf('\nTabel III - Loncatan hidrolik\n');
fprintf('%6s %6s %6s %6s %6s %7s %6s\n','Q','q','y1','Fr1','y2','Lj','dE');
for k = 1:numel(scen)
    fprintf('%6.0f %6.2f %6.2f %6.1f %6.2f %7.1f %6.2f\n', R{k}.jump_peak);
end
