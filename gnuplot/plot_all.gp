# plot_all.gp -- Grafik makalah Bendungan Jragung (GNUplot >= 5.0)
# Jalankan dari folder gnuplot/ :  gnuplot plot_all.gp
# Masukan : ../data/*.dat  (dibuat oleh python/run_simulation.py --export  atau  matlab/run_demo.m)
# Keluaran: ../figures/fig_*.pdf  (lebar 1 kolom IEEE = 3.5 inci)

set terminal pdfcairo enhanced font "Times,9" size 3.5in,2.5in linewidth 1.4
set grid lt 0 lc rgb "#cccccc"
set key font ",8" samplen 2.5 spacing 1.1
set border lw 1
D = "../data/"
F = "../figures/"

# routing.dat: kolom 1 = t | skenario k=1..4: I = 2,5,8,11 ; O = 3,6,9,12 ; h = 4,7,10,13

# ---------- Gambar 1: hidrograf masuk-keluar skenario 1000 m3/s
set output F."fig_routing.pdf"
set xlabel "Waktu t (jam)"
set ylabel "Debit (m^3/s)"
set xrange [0:72]
set yrange [0:*]
set key top right
plot D."routing.dat" u 1:5 w l lc rgb "#1f4e9c" dt 1 t "Masuk I(t)", \
     D."routing.dat" u 1:6 w l lc rgb "#c0392b" dt 2 t "Keluar O(t)"

# ---------- Gambar 2: elevasi muka air seluruh skenario
set output F."fig_level.pdf"
set ylabel "Kedalaman air h (m)"
set yrange [49:64]
set key at 71.5,63.6 top right maxrows 3 width -1
plot 59.5 w l lc rgb "black" dt 4 t "Puncak bendungan (59,5 m)", \
     50.0 w l lc rgb "#7f8c8d" dt 3 t "Mercu pelimpah (50 m)", \
     D."routing.dat" u 1:4  w l lc rgb "#1f4e9c" t "Q_p = 500", \
     D."routing.dat" u 1:7  w l lc rgb "#27ae60" t "Q_p = 1000", \
     D."routing.dat" u 1:10 w l lc rgb "#e67e22" t "Q_p = 2000", \
     D."routing.dat" u 1:13 w l lc rgb "#c0392b" t "Q_p = 3500"

# ---------- Gambar 3: kurva debit pelimpah
set output F."fig_rating.pdf"
set xlabel "Tinggi energi di atas mercu H (m)"
set ylabel "Debit Q (m^3/s)"
set xrange [0:*]
set yrange [0:*]
unset key
plot D."rating.dat" u 1:2 w l lc rgb "#1f4e9c"

# ---------- Gambar 4: garis freatik
set output F."fig_seepage.pdf"
set xlabel "Jarak horizontal x dari muka air hulu (m)"
set ylabel "Tinggi muka freatik y (m)"
set xrange [0:*]
set yrange [0:*]
set key top right
plot D."phreatic.dat" u 1:2 w l lc rgb "#1f4e9c" t "Garis freatik (Dupuit)"

# ---------- Gambar 5: rembesan vs kedalaman air
set output F."fig_seepage_q.pdf"
set xlabel "Kedalaman air hulu h_1 (m)"
set ylabel "Rembesan q (mm^2/s)"
set xrange [5:60]
set yrange [0:*]
unset key
plot D."seepage.dat" u 1:2 w l lc rgb "#c0392b"

# ---------- Gambar 6: gaya hidrostatik
set output F."fig_hydrostatic.pdf"
set xlabel "Kedalaman air h (m)"
set ylabel "Gaya hidrostatik F (MN/m)"
set xrange [0:60]
set yrange [0:*]
plot D."hydrostatic.dat" u 1:($2/1000) w l lc rgb "#8e44ad"

# ---------- Gambar 7: loncatan hidrolik
set output F."fig_jump.pdf"
set xlabel "Debit Q (m^3/s)"
set ylabel "Bilangan Froude F_{r1}"
set y2label "Panjang loncatan L_j (m)"
set ytics nomirror
set y2tics
set xrange [*:*]
set yrange [0:*]
set y2range [0:*]
set key top center
plot D."jump.dat" u 1:4 axes x1y1 w l lc rgb "#1f4e9c" t "F_{r1}", \
     D."jump.dat" u 1:6 axes x1y2 w l dt 2 lc rgb "#c0392b" t "L_j"
unset y2label; unset y2tics; set ytics mirror
set output
print "Selesai: grafik PDF tersimpan di ../figures/"
