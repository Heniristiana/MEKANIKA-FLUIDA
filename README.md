# Simulasi Mekanika Fluida Bendungan Jragung

Kode pendukung makalah **"Analisis Fenomena Mekanika Fluida pada Bendungan Jragung: Penelusuran Banjir, Rembesan, dan Loncatan Hidrolik Berbasis Simulasi MATLAB dengan Antarmuka GUI dan Visualisasi GNUplot"** (Mekanika Fluida, Ganjil 2026, Departemen Teknik Instrumentasi, Fakultas Vokasi, ITS).

Model yang sama diimplementasikan di beberapa bahasa, masing-masing di folder sendiri, sehingga bisa dijalankan terpisah.

| Folder | Isi | Kebutuhan |
|---|---|---|
| [`matlab/`](matlab) | Model inti (`jragung_model.m`), parameter, ekspor data, `run_demo.m` | MATLAB atau GNU Octave (tanpa toolbox) |
| [`gui/`](gui) | Antarmuka grafis `jragung_gui.m` | MATLAB R2018b+ (memakai `uifigure`) |
| [`python/`](python) | Port Python + CLI + uji regresi | Python 3.8+, NumPy (Matplotlib opsional) |
| [`gnuplot/`](gnuplot) | `plot_all.gp` untuk grafik PDF kualitas publikasi | GNUplot 5.0+ |
| [`data/`](data) | Keluaran numerik `.dat` dan tabel `.tex` | dibuat oleh MATLAB/Python |
| [`figures/`](figures) | Grafik hasil | dibuat oleh GNUplot/Matplotlib |

## Alur kerja

```
GUI (jragung_gui) ─┐
MATLAB (run_demo) ─┼─> data/*.dat + tabel_*.tex ──> GNUplot (plot_all.gp) ──> figures/*.pdf ──> LaTeX
Python (--export) ─┘
```

## Cara menjalankan

### 1. Python
```bash
cd python
pip install -r requirements.txt
python run_simulation.py              # cetak Tabel II & III
python run_simulation.py --export     # tulis ../data/*.dat
python run_simulation.py --plot       # grafik PNG ke ../figures
python run_simulation.py --qpeak 2000 # satu skenario
python test_model.py                  # uji regresi terhadap tabel di paper
```

### 2. MATLAB / Octave (tanpa GUI)
```matlab
cd matlab
run_demo        % cetak tabel + tulis ../data
```

### 3. GUI (MATLAB)
```matlab
cd gui
jragung_gui
```
Atur 12 parameter di panel kiri, klik **Jalankan Simulasi**. Tombol **Ekspor + GNUplot** menulis `data/` lalu memanggil GNUplot (pastikan `gnuplot` ada di PATH).

### 4. GNUplot
```bash
cd gnuplot
gnuplot plot_all.gp     # menghasilkan ../figures/fig_*.pdf
```
Folder `data/` sudah berisi contoh keluaran, jadi langkah ini bisa langsung dijalankan.

## Fenomena dan metode

| Fenomena | Metode |
|---|---|
| Penelusuran banjir waduk | Level-pool, Runge–Kutta orde 4 (Δt = 60 s, 72 jam) |
| Aliran pelimpah & overtopping | Persamaan ambang `Q = C L H^1,5` + ambang lebar di puncak |
| Rembesan | Dupuit–Darcy, garis freatik parabolik |
| Gaya hidrostatik | `F = ½ρgh²`, titik tangkap `h/3` |
| Loncatan hidrolik | Persamaan Bélanger, bisection cabang superkritis |

## Parameter

Hanya tinggi main dam (59,50 m) dan tampungan (±90 juta m³) yang berasal dari literatur. **Parameter lain adalah asumsi** (lihat `jragung_defaults.m` / kelas `Params`). Hasil bersifat ilustratif dan **tidak boleh dipakai sebagai dasar keputusan keselamatan bendungan**. Ganti dengan data desain dan pengamatan lapangan sebelum dipakai serius.

## Validasi

`python/test_model.py` memastikan keluaran Python sama dengan Tabel II dan III pada makalah (reduksi puncak 29,3–47,8 %, jagaan 7,30 → −0,22 m, Fr₁ > 7).

## Sitasi

```
A. A. Zahra, H. Ristiana, dan A. Radhy, "Analisis Fenomena Mekanika Fluida pada Bendungan
Jragung: Penelusuran Banjir, Rembesan, dan Loncatan Hidrolik Berbasis Simulasi MATLAB
dengan Antarmuka GUI dan Visualisasi GNUplot," Mekanika Fluida, ITS Surabaya, 2026.
```

## Lisensi
MIT, lihat [LICENSE](LICENSE).
