# Portal Ujian Kompetensi Pegawai

Aplikasi web Portal Ujian Kompetensi Pegawai berbasis HTML, CSS, dan JavaScript, dengan integrasi Supabase untuk autentikasi admin dan penyimpanan data.

## Isi paket

- `index.html` — aplikasi utama (versi 6) dengan konfigurasi Supabase bawaan.
- `supabase/02_setup_auth_admin.sql` — tabel role dan kebijakan akses admin/HRD.
- `supabase/03_perbaikan_bank_soal.sql` — penyesuaian kolom dan indeks unik bank soal.
- `docs/PANDUAN_DEPLOY_GITHUB_PAGES.md` — panduan publikasi ke GitHub Pages.
- `.gitignore` — mengabaikan file lokal yang tidak perlu diunggah.

## Prasyarat Supabase

Paket ini mengasumsikan proyek Supabase sudah memiliki tabel khusus portal pegawai berikut:

- `pegawai_departments`
- `pegawai_employees`
- `pegawai_exam_packages`
- `pegawai_exam_questions`
- `pegawai_submissions`
- `pegawai_exam_results`
- `pegawai_exam_answers`
- `pegawai_activity_logs`
- `pegawai_anti_cheat_logs`
- `pegawai_employee_import_batches`
- `pegawai_employee_import_errors`
- `pegawai_app_settings`
- `pegawai_anti_cheat_settings`

Tabel-tabel aplikasi ujian siswa yang sudah ada tidak perlu diubah. Seluruh tabel portal pegawai menggunakan awalan `pegawai_`.

**Catatan penting:** Paket ini menyertakan SQL autentikasi dan perbaikan bank soal, bukan dump/bootstrap lengkap seluruh 13 tabel. Karena skema awal lengkap tidak tersedia sebagai satu file SQL yang tervalidasi pada paket kerja ini, jangan menganggap folder `supabase/` sebagai skrip pembuatan database dari nol.

## Persiapan Supabase

1. Pastikan seluruh tabel `pegawai_` di atas sudah dibuat.
2. Di Supabase SQL Editor, jalankan `supabase/02_setup_auth_admin.sql`.
3. Jalankan `supabase/03_perbaikan_bank_soal.sql`.
4. Buat akun admin melalui **Authentication → Users → Add user**.
5. Tetapkan role admin dengan query berikut, ganti email jika diperlukan:

```sql
INSERT INTO public.pegawai_user_roles (user_id, role)
SELECT id, 'admin'
FROM auth.users
WHERE email = 'EMAIL_ADMIN_ANDA'
ON CONFLICT (user_id)
DO UPDATE SET role = EXCLUDED.role;
```

6. Pastikan hasil query menampilkan akun dengan role `admin`.

## Menjalankan aplikasi

### Uji lokal

- Ekstrak ZIP.
- Buka `index.html` melalui browser modern atau deploy ke GitHub Pages.
- Aplikasi sudah memiliki Project URL dan anon key bawaan, sehingga tidak perlu memasukkan API key sebelum login.
- Login menggunakan akun Supabase Auth yang sudah diberi role `admin` atau `hrd`.
- Jika URL atau key berubah, admin dapat membukanya melalui Pengaturan → Koneksi Supabase, mengganti nilainya, menguji koneksi, lalu menyimpan.
- Tombol **Pulihkan Konfigurasi Bawaan** menghapus konfigurasi pengganti di browser dan mengembalikan konfigurasi bawaan aplikasi.

Jangan memasukkan `service_role` atau secret key ke aplikasi browser.

### Migrasi data lokal

- Jalankan aplikasi pada browser/profil yang menyimpan data lokal lama.
- Login sebagai admin.
- Jalankan tombol **Migrasikan Data Lokal ke Supabase**.
- Periksa setiap kategori hasil migrasi.
- Data lokal tidak dihapus otomatis. Pertahankan backup dan jangan bersihkan localStorage sebelum verifikasi.

**Penting:** `localStorage` terikat pada origin/domain browser. Jika aplikasi sebelumnya dijalankan dari `file://` atau alamat lokal dan kemudian dipindah ke GitHub Pages, data lokal tidak otomatis ikut berpindah. Lakukan migrasi dari browser/origin lama tempat data tersimpan, sebelum beralih atau menghapus data lama.

## Keamanan

- Gunakan hanya publishable/anon key di frontend.
- Jangan commit password, access token, service-role key, atau file konfigurasi rahasia.
- RLS dan role Supabase harus aktif.
- Buat akun admin hanya untuk petugas berwenang.
- GitHub Pages adalah hosting statis; data dan autentikasi tetap ditangani Supabase.

## Versi

Paket aplikasi ini menggunakan aplikasi Supabase v6. `index.html` berada di root agar langsung dikenali GitHub Pages.
