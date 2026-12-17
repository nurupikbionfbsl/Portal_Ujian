# Panduan Deploy ke GitHub Pages

1. Buat repository GitHub baru, misalnya `portal-ujian-kompetensi-pegawai`.
2. Ekstrak ZIP ini di komputer.
3. Unggah seluruh isi folder paket ke root repository (pastikan `index.html` berada langsung di root).
4. Buka **Settings → Pages** pada repository.
5. Pada **Build and deployment**, pilih **Deploy from a branch**.
6. Pilih branch `main` dan folder `/ (root)`, lalu klik **Save**.
7. Tunggu proses deployment selesai. GitHub akan menampilkan alamat situs Pages.
8. Buka alamat tersebut, masuk ke Pengaturan, isi Project URL dan publishable/anon key Supabase, lalu simpan dan tes koneksi.
9. Login admin dan uji fungsi aplikasi.

## Sebelum migrasi data

Jika data masih tersimpan pada browser lama, buka versi aplikasi pada browser dan origin lama terlebih dahulu. Jalankan migrasi dari sana. GitHub Pages memiliki origin berbeda sehingga localStorage tidak dibagikan antar-origin.

## Pembaruan aplikasi

Jika ada versi aplikasi baru, ganti `index.html` di repository dengan file terbaru, lalu commit perubahan. Pertahankan folder `supabase/` dan dokumentasi.
