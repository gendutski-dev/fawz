# PRD Fawz: Aplikasi Zakat Fitrah, Infaq, dan Fidyah

Versi 0.2, 20 Desember 2026. Target rilis pilot: akhir Januari 2027, sebelum Ramadan 1448 H.

## 1. Ringkasan

Fawz adalah aplikasi web multi-masjid untuk membantu pengurus (amil) mencatat penerimaan zakat fitrah, infaq, dan fidyah, lalu menghasilkan rekap dan bukti terima. Fawz ditulis ulang dari versi Laravel (2021) ke Rails 8 fullstack dengan Hotwire, bersifat open source (AGPL), dan tersedia sebagai layanan hosted invite-only maupun self-host.

Kode, skema database, dan URL memakai bahasa Inggris. Teks yang dilihat pengguna memakai Rails i18n: Indonesia pada MVP, Inggris menyusul.

**Tujuan ganda:** (1) berguna nyata bagi masjid, (2) menjadi portofolio Rails yang terbuka dan bisa diperiksa pewawancara.

## 2. Masalah

- Panitia zakat masjid biasanya mencatat di buku atau Excel. Saat ramai, data sering salah hitung, dobel, atau hilang.
- Rekap harian dan total akhir (jiwa, beras, uang) dihitung manual dan memakan waktu.
- Bukti terima ke muzakki sering ditulis tangan dan tidak konsisten.
- Laporan penerimaan sulit dipertanggungjawabkan ke jamaah karena tidak ada jejak data yang rapi.

## 3. Pengguna

| Peran | Kebutuhan utama |
| --- | --- |
| **Admin masjid** (ketua/sekretaris panitia) | Mengatur periode dan tarif, mengelola akun pengurus, melihat semua rekap |
| **Petugas/amil** | Input penerimaan dengan cepat saat antrean ramai, cetak bukti terima |
| **Pemilik Fawz** | Membuat akun masjid, memantau kesehatan sistem (tanpa melihat isi data masjid secara rutin) |

Tidak ada login untuk muzakki pada MVP.

## 4. Tujuan dan Non-Tujuan

### Tujuan MVP

1. Pengurus dapat mencatat penerimaan zakat fitrah, infaq, dan fidyah dengan cepat dan benar.
2. Total dihitung otomatis dari tarif periode.
3. Rekap per jenis, per hari, dan per periode, serta export CSV.
4. Bukti terima dapat dicetak.
5. Data antar-masjid terisolasi sepenuhnya.
6. Semua teks antarmuka lewat Rails i18n, tanpa teks langsung di view, sehingga bahasa Inggris dapat ditambah tanpa mengubah kode.
7. Sudah ter-deploy dan dipakai minimal 1 masjid nyata sebelum Ramadan.

### Non-Tujuan (tidak dikerjakan sebelum Ramadan)

- Penyaluran zakat (Fase 2, selama Ramadan)
- Pendaftaran masjid mandiri (self-signup)
- Notifikasi WhatsApp/email, pembayaran online, integrasi bank
- Aplikasi mobile native (cukup web responsif)
- Frontend terpisah (React atau SPA) dan API publik
- Impor data dari versi Laravel lama
- Zakat mal, kurban, dan modul keuangan umum (wilayah ERP masjid)
- Terjemahan Inggris yang lengkap (MVP: antarmuka Indonesia; file `en` boleh minimal)

## 5. Lingkup MVP

### 5.1 Fitur

| # | Fitur | Prioritas |
| --- | --- | --- |
| F1 | Login/logout pengurus, reset password | Wajib |
| F2 | Pembuatan masjid dan akun admin oleh pemilik (invite-only) | Wajib |
| F3 | Kelola akun petugas oleh admin masjid | Wajib |
| F4 | Periode (tahun hijriah) dengan tarif fitrah dan fidyah | Wajib |
| F5 | Data muzakki: CRUD, pencarian, pagination | Wajib |
| F6 | Input penerimaan: zakat fitrah, infaq, fidyah | Wajib |
| F7 | Rekap per jenis, per hari, per periode | Wajib |
| F8 | Bukti terima cetak (HTML + print stylesheet) | Wajib |
| F9 | Export CSV | Wajib |
| F10 | Pembatalan penerimaan (void) dengan alasan | Wajib |
| F11 | Fondasi i18n: semua teks lewat kunci terjemahan, `id` lengkap, `en` kerangka | Wajib |
| F12 | Akun dan data demo | Disarankan |
| F13 | Halaman landing singkat dan README | Disarankan |

### 5.2 User Stories dan Kriteria Penerimaan

**US-1: Login.** Sebagai pengurus, saya login dengan email dan password agar hanya pengurus yang bisa mengakses data.

- Salah password ditolak dengan pesan jelas.
- Sesi berakhir saat logout.

**US-2: Atur periode.** Sebagai admin, saya membuat periode (misalnya 1448 H) dan mengisi tarif.

- Tarif fitrah: beras (kg per jiwa, disimpan dalam gram) dan uang (Rupiah per jiwa).
- Tarif fidyah: Rupiah per hari.
- Hanya satu periode yang berstatus aktif pada satu waktu.
- Periode yang sudah punya penerimaan tidak bisa dihapus, hanya ditutup.

**US-3: Catat muzakki.** Sebagai petugas, saya mencari muzakki berdasarkan nama atau telepon, dan menambah baru jika belum ada.

- Pencarian merespons kurang dari 1 detik pada 5.000 data.
- Dari form penerimaan, muzakki baru bisa ditambah tanpa pindah halaman.

**US-4: Input zakat fitrah.** Sebagai petugas, saya mengisi jumlah jiwa dan memilih bentuk (beras atau uang).

- Total otomatis = jumlah jiwa × tarif periode aktif.
- Total ditampilkan sebelum disimpan, dan nilai tarif disimpan pada transaksi (tarif berubah tidak mengubah transaksi lama).

**US-5: Input fidyah.** Saya mengisi jumlah hari dan bentuk pembayaran.

- Total otomatis = jumlah hari × tarif fidyah (untuk bentuk uang).

**US-6: Input infaq.** Saya mengisi nominal bebas dengan catatan opsional.

**US-7: Input cepat.** Setelah simpan, form kembali kosong dan siap untuk muzakki berikutnya, dengan fokus pada kolom pencarian.

- Satu transaksi dapat diselesaikan dengan sedikit klik dan keyboard saja.

**US-8: Bukti terima.** Setelah simpan, saya bisa mencetak bukti.

- Berisi nama masjid, nomor bukti, tanggal, nama muzakki, rincian, total, dan nama petugas.
- Muat di kertas A5 atau struk, tanpa menu dan tombol.

**US-9: Rekap.** Sebagai admin, saya melihat total jiwa, beras (kg), dan uang (Rp) per jenis dan per hari untuk periode terpilih.

- Angka rekap sama persis dengan penjumlahan transaksi (ada test untuk ini).
- Transaksi yang dibatalkan tidak dihitung.

**US-10: Export.** Saya mengunduh seluruh penerimaan satu periode dalam CSV yang bisa dibuka di Excel.

- Nama kolom CSV memakai bahasa yang dipilih pengguna (lewat i18n).

**US-11: Pembatalan.** Transaksi yang salah tidak dihapus, tetapi ditandai batal dengan alasan dan nama pembatal.

- Transaksi batal tetap terlihat di daftar (dicoret) agar jejak audit terjaga.

**US-12: Isolasi data.** Pengguna masjid A tidak dapat melihat atau mengubah data masjid B dalam kondisi apa pun.

**US-13: Bahasa antarmuka.** Sebagai pengembang, saya dapat menambah bahasa baru hanya dengan menambah file terjemahan.

- Tidak ada teks antarmuka yang tertulis langsung di view atau controller.
- CI gagal jika ada kunci terjemahan yang hilang atau tidak terpakai.

## 6. Aturan Bisnis

- **Uang disimpan sebagai bilangan bulat Rupiah** (integer), tidak memakai float.
- **Beras disimpan dalam gram** (integer) agar pecahan seperti 2,5 kg tidak menimbulkan selisih pembulatan.
- Tarif ditetapkan admin per periode. Nilai bawaan hanya saran, dan masjid disarankan mengikuti ketetapan BAZNAS/Kemenag setempat. Verifikasi angka resmi tiap tahun sebelum dipakai.
- Nomor bukti urut per masjid per periode, misalnya `1448-00001`.
- Transaksi tidak pernah dihapus permanen. Perubahan setelah disimpan hanya lewat pembatalan lalu input ulang (atau edit terbatas pada catatan).
- Satu user hanya milik satu masjid.

## 7. Peran dan Hak Akses

Nilai peran di database: `admin` dan `officer` (tampil sebagai “Admin” dan “Petugas”).

| Aksi | Petugas (`officer`) | Admin masjid (`admin`) |
| --- | --- | --- |
| Input penerimaan | Ya | Ya |
| Lihat daftar dan rekap | Ya | Ya |
| Batalkan transaksi | Tidak | Ya |
| Kelola periode dan tarif | Tidak | Ya |
| Kelola akun pengurus | Tidak | Ya |
| Export CSV | Ya | Ya |

Pemilik Fawz membuat masjid dan admin pertama lewat Rails console atau halaman admin sederhana (cukup console untuk MVP).

## 8. Desain Layar (Wireframe Teks)

**Peta halaman (URL berbahasa Inggris, tidak diterjemahkan)**

- `/login`
- `/` Dashboard: ringkasan periode aktif (total jiwa, beras, uang) dan tombol besar “Catat Penerimaan”
- `/contributions/new` Input cepat
- `/contributions` Daftar dengan filter (tanggal, jenis, petugas)
- `/contributions/:id` Detail dan bukti cetak
- `/payers` Daftar dan pencarian muzakki
- `/periods` Pengaturan periode dan tarif
- `/reports` Rekap dan export
- `/users` Kelola akun pengurus (admin)

**Layar input cepat (paling penting, teks sebagaimana tampil dalam bahasa Indonesia)**

```
[ Cari muzakki: ____________ ]  [+ Muzakki baru]

Jenis:  ( ) Zakat fitrah  ( ) Infaq  ( ) Fidyah

-- jika Zakat fitrah --
Jumlah jiwa: [ 4 ]     Bentuk: ( ) Beras  ( ) Uang
Total: 10,0 kg   (4 × 2,5 kg)

Catatan: [ ________ ]

[ Simpan & Cetak ]   [ Simpan & Baru ]
```

**Prinsip tampilan**

- Mobile-first, tombol besar, karena petugas sering memakai ponsel.
- Kontras tinggi dan font jelas, karena sebagian pengurus berusia lanjut.
- Bahasa sederhana, tanpa istilah teknis.
- Tailwind dengan komponen minimal. Tidak perlu dipoles berlebihan.

## 9. Konvensi Penamaan dan Bahasa

### 9.1 Penamaan di kode

- Nama tabel, kolom, model, controller, route, dan kunci i18n memakai bahasa Inggris.
- Istilah syariat yang tidak punya padanan baku dipertahankan sebagai nilai enum: `zakat_fitrah`, `infaq`, `fidya`. Penjelasannya ada di glosarium README.
- Hindari kolom bernama `type` (dipakai Rails untuk STI). Gunakan `kind`.
- Muzakki dimodelkan sebagai `Payer`, dan mustahik (Fase 2) sebagai `Recipient`. Di antarmuka tetap tampil “Muzakki” dan “Mustahik” lewat terjemahan.

| Kode | Tampil di antarmuka (id) |
| --- | --- |
| `Mosque` | Masjid |
| `Period` | Periode |
| `Payer` | Muzakki |
| `Contribution` | Penerimaan |
| `kind: zakat_fitrah / infaq / fidya` | Zakat fitrah / Infaq / Fidyah |
| `medium: rice / money` | Beras / Uang |
| `role: admin / officer` | Admin / Petugas |
| `voided_at`, `void_reason` | Dibatalkan, Alasan pembatalan |

### 9.2 Internasionalisasi (i18n)

- Locale: `id` (default) dan `en`. Pengguna memilih lewat `users.locale`, diterapkan di `ApplicationController` dengan `around_action`.
- Tidak ada teks antarmuka langsung di view, helper, atau controller. Semuanya lewat `t(...)`, termasuk pesan flash dan judul halaman.
- Nama model dan atribut diterjemahkan lewat `activerecord.models` dan `activerecord.attributes`. Label form, header tabel, dan pesan validasi mengikutinya otomatis.
- Label enum memakai kunci seperti `contributions.kinds.zakat_fitrah`, diakses lewat helper tunggal.
- Gem `rails-i18n` untuk format tanggal, angka, dan mata uang Indonesia (misalnya “Rp 1.500.000”).
- Gem `i18n-tasks` di CI untuk mendeteksi kunci yang hilang, tidak terpakai, atau tidak ternormalisasi.
- `config.i18n.raise_on_missing_translations = true` di development dan test. Fallback bahasa hanya aktif di production.
- Bukti terima mengikuti bahasa pengguna yang mencetak (bahasa per masjid ditunda, lihat Keputusan Terbuka).

### 9.3 Struktur file locale

File dipisah per domain, satu file per bahasa, dengan kode bahasa di nama file sehingga versi `id` dan `en` berdampingan saat fitur diubah.

```
config/locales/
  common.id.yml          common.en.yml
  models/
    models.id.yml        models.en.yml
  payers/
    payers.id.yml        payers.en.yml
  contributions/
    contributions.id.yml contributions.en.yml
  periods/
    periods.id.yml       periods.en.yml
  reports/
    reports.id.yml       reports.en.yml
  users/
    users.id.yml         users.en.yml
```

```ruby
# config/application.rb
config.i18n.load_path += Dir[Rails.root.join("config/locales/**/*.{rb,yml}")]
config.i18n.default_locale = :id
config.i18n.available_locales = %i[id en]
```

Aturan pemakaian:

- Rails hanya memuat file tingkat atas `config/locales/*.yml` secara bawaan, sehingga `load_path` di atas wajib.
- Kunci mengikuti path view agar lazy lookup berfungsi, misalnya `t(".title")` di `payers/index.html.erb` membaca `id.payers.index.title`.
- `common.*.yml` berisi teks lintas fitur (Simpan, Batal, Cari, Cetak, nama bulan hijriah).
- `models/` berisi nama model, atribut, dan pesan validasi.
- File yang melebihi sekitar 150 baris dipecah per halaman.

## 10. Model Data

```
mosques        (id, name, address, created_at)
users          (id, mosque_id, name, email_address, password_digest,
                role[admin|officer], active, locale)
periods        (id, mosque_id, hijri_year, active, closed_at,
                fitrah_rice_rate_grams, fitrah_money_rate, fidya_money_rate)
payers         (id, mosque_id, name, address, phone)
contributions  (id, mosque_id, period_id, payer_id, user_id, number,
                kind[zakat_fitrah|infaq|fidya], medium[rice|money],
                people_count, days_count,
                rate_snapshot, total_rice_grams, total_amount,
                received_on, notes,
                voided_at, voided_by_id, void_reason)
```

Catatan desain:

- Semua tabel punya `mosque_id` dan indeks yang diawali `mosque_id`.
- `rate_snapshot` menyimpan tarif yang berlaku saat transaksi (gram beras atau Rupiah, sesuai `medium`), agar laporan lama tidak berubah.
- Indeks unik pada (`mosque_id`, `period_id`, `number`).
- `kind` dan `medium` memakai enum Rails dengan nilai string, bukan integer, agar data mudah dibaca di database.
- `infaq` selalu bermedium `money`.
- Fase 2 menambah `recipients` (dengan kategori asnaf) dan `distributions`.

## 11. Arsitektur dan Teknologi

### 11.1 Keputusan arsitektur

Fawz adalah aplikasi Rails fullstack dengan Hotwire, tanpa frontend terpisah. Alasannya:

- Kebutuhan antarmuka berupa form, tabel, rekap, dan cetak, yang dilayani dengan baik oleh Turbo dan Stimulus.
- Satu codebase dan satu deployment menjaga beban kerja tetap kecil bagi satu pengembang.
- Sesi berbasis cookie bawaan Rails lebih sederhana dan lebih aman untuk data pribadi daripada token di SPA.
- Self-host cukup satu aplikasi.

Logika bisnis (hitung tarif, rekap, penomoran) ditaruh di model atau service object, bukan di view atau controller. Endpoint JSON ditambah hanya jika ada kebutuhan nyata.

### 11.2 Teknologi

- Ruby on Rails 8, PostgreSQL, Hotwire (Turbo + Stimulus), Tailwind CSS
- Autentikasi bawaan Rails 8
- Solid Queue dan Solid Cache (tanpa Redis)
- `rails-i18n` dan `i18n-tasks`
- Minitest, GitHub Actions
- Deploy: Kamal ke satu VPS, Let’s Encrypt
- Lisensi: AGPL-3.0 (alasan: mencegah penjualan sebagai SaaS tertutup)

## 12. Multi-Tenancy dan Keamanan

- `Current.mosque` diambil dari user login. Semua query lewat asosiasi (`Current.mosque.payers.find(id)`), tidak pernah `Payer.find(id)`.
- Test wajib: login sebagai masjid A lalu akses setiap resource masjid B lewat URL, hasilnya 404.
- HTTPS wajib, cookie `secure` dan `httponly`, rate limit pada login.
- Password di-hash dengan bcrypt (bawaan Rails).
- Backup database harian, disimpan di lokasi terpisah dari server, dan **uji restore minimal sekali sebelum pilot**.
- Log tidak boleh memuat data pribadi (filter parameter `name`, `phone`, `address`).
- Halaman kebijakan privasi singkat: data apa disimpan, siapa yang mengakses, cara meminta penghapusan. Karena ini data pribadi, perhatikan UU PDP No. 27/2022.
- Pemilik Fawz tidak membuka data masjid kecuali untuk dukungan yang diminta masjid.

## 13. Kebutuhan Non-Fungsional

- **Performa:** halaman input kurang dari 500 ms pada VPS kecil, hingga 20.000 transaksi per masjid.
- **Ketersediaan:** best effort, tanpa SLA. Dinyatakan jelas di README.
- **Kompatibilitas:** Chrome/Android dan Safari/iOS dua versi terakhir.
- **Aksesibilitas:** label form jelas, kontras cukup, bisa dioperasikan dengan keyboard.
- **Kemudahan self-host:** `docker compose up` atau `kamal deploy` dengan dokumentasi satu halaman.
- **Kualitas:** test model, test sistem untuk alur utama, test isolasi tenant, `i18n-tasks` dan CI di GitHub Actions.

## 14. Metrik Keberhasilan

| Metrik | Target |
| --- | --- |
| Aplikasi ter-deploy dan dapat diakses | Sebelum 31 Jan 2027 |
| Masjid yang memakai nyata | Minimal 1, ideal 3 |
| Transaksi nyata yang tercatat | Minimal 100 |
| Selisih rekap vs hitung manual pengurus | 0 |
| Test isolasi tenant lulus | 100% |
| Pemeriksaan `i18n-tasks` di CI | Hijau, tanpa kunci hilang |
| Repo publik dengan README dan CI hijau | Sebelum 7 Feb 2027 |
| Postingan proses migrasi Laravel ke Rails | 1 tulisan |

## 15. Risiko dan Mitigasi

| Risiko | Mitigasi |
| --- | --- |
| Waktu dan tenaga terbatas (masih menarik paket) | Potong fitur, jangan mundurkan jadwal. Buffer di minggu 6-7 |
| Kebocoran data antar masjid | Akses lewat asosiasi, test isolasi, review manual |
| Kehilangan data | Backup harian dan uji restore |
| Masjid sulit menerima aplikasi | Dampingi langsung, mulai dari masjid yang dikenal, sediakan cara cetak yang mirip buku lama |
| Beban dukungan saat Ramadan | Invite-only, batas jumlah masjid pilot |
| Tarif atau aturan zakat keliru | Tarif diisi admin masjid, bukan dikodekan keras |
| Scope creep dari ERP masjid | Fawz hanya zakat fitrah, infaq, fidyah, dan penyaluran |
| Overhead i18n memperlambat pengerjaan | Hanya `id` yang dilengkapi pada MVP, `en` cukup kerangka, dan `i18n-tasks` menjaga konsistensi |

## 16. Keputusan Terbuka

1. Apakah hosted Fawz gratis selamanya, atau gratis hingga batas tertentu? (tidak perlu diputuskan sebelum Ramadan)
2. Nama domain dan lokasi VPS (Indonesia atau Singapura).
3. Format bukti terima: A5 atau struk 58 mm? Tanyakan pada masjid pilot.
4. Perlukah input zakat fitrah untuk satu keluarga dengan beberapa anggota tercatat per nama? (MVP: cukup jumlah jiwa)
5. Apakah satu masjid butuh lebih dari satu periode aktif? (MVP: satu)
6. Perlukah bahasa bukti terima diatur per masjid (`mosques.locale`), bukan mengikuti bahasa pengguna? (setelah MVP)

## 17. Roadmap

| Fase | Waktu | Isi |
| --- | --- | --- |
| MVP | 21 Des 2026 - 24 Jan 2027 | F1-F13, deploy |
| Pilot | 25 Jan - 7 Feb 2027 | Uji dengan masjid nyata, perbaikan, repo publik |
| Fase 2 | Selama Ramadan | Recipients (mustahik), distributions (penyaluran), laporan penerimaan vs penyaluran, saldo |
| Fase 3 | Setelah Lebaran | Terjemahan Inggris lengkap, impor Excel, ekspor PDF, peran lebih rinci, notifikasi, evaluasi hosted vs self-host |

## 18. Definisi Selesai (MVP)

- Semua user story US-1 sampai US-13 lulus kriteria penerimaan.
- Test lulus di CI, termasuk test isolasi tenant, test akurasi rekap, dan pemeriksaan `i18n-tasks`.
- Terdeploy dengan HTTPS dan backup yang sudah diuji restore.
- README memuat deskripsi, glosarium istilah syariat, screenshot, cara menjalankan, cara deploy, lisensi, alasan arsitektur Hotwire, dan catatan migrasi dari Laravel.
- Satu masjid nyata sudah mencoba dan memberi masukan.
