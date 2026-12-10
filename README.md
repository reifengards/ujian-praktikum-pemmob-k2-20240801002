# ujian-praktikum-pemmob-k2-20240801002

Aplikasi Flutter **Study Room Booking (Reservasi Ruang Diskusi Kampus)** — Paket Soal **Set B** dengan integrasi **Firebase Cloud Firestore**, **REST API**, **Location Based Service (Geolocator)**, **Internationalization (EN/ID)**, dan **Light/Dark Theme (`Colors.deepPurple`)**.

## Identitas Mahasiswa

| Atribut | Keterangan |
| --- | --- |
| **Nama Lengkap** | Reifan Ardissa Rachmanto |
| **NIM** | 20240801002 |
| **Kategori NIM** | NIM Genap (`002`) |
| **Kelas** | [Isi Kelas] |
| **Paket Soal** | Set B — Reservasi Ruang Diskusi Kampus (Study Room Booking) |

## Ketentuan Wajib NIM Genap yang Diterapkan

- **Format Judul AppBar:** `[Judul] (#002)` pada setiap halaman utama.
- **Tampilan Daftar Ruang:** `ListView.builder` dengan widget `Card` (tanpa `GridView`).
- **Navigasi:** `BottomNavigationBar` + Named Routes & `Navigator.push`.
- **Tema Warna:** `ThemeData` dengan `Colors.deepPurple` (Light & Dark Mode) beserta switch langsung di `AppBar`.
- **Bahasa Default:** Bahasa Inggris (`en`) saat pertama dibuka, dapat diubah ke Bahasa Indonesia (`id`).
- **Payload HTTP POST:** Menyertakan `NIM: 20240801002` pada field `notes`.
- **Fallback LBS:** Koordinat kampus Universitas Esa Unggul (`-6.1856, 106.7797`) jika GPS tidak tersedia/izin ditolak.

## Screenshot Aplikasi

### 1. Splash / Onboarding Screen
- Light Mode (EN): `![Splash Light EN](screenshots/01_splash_light_en.png)`
- Dark Mode (ID): `![Splash Dark ID](screenshots/01_splash_dark_id.png)`

### 2. Daftar Ruang Diskusi (`ListView` + `Card`)
- Light Mode (EN): `![Room List Light EN](screenshots/02_room_list_light_en.png)`
- Dark Mode (ID): `![Room List Dark ID](screenshots/02_room_list_dark_id.png)`

### 3. Detail Ruang & Form Reservasi
- Light Mode (EN): `![Room Detail Light EN](screenshots/03_room_detail_light_en.png)`
- Dark Mode (ID): `![Room Detail Dark ID](screenshots/03_room_detail_dark_id.png)`

### 4. Ringkasan Reservasi Aktif
- Light Mode (EN): `![Booking Summary Light EN](screenshots/04_summary_light_en.png)`
- Dark Mode (ID): `![Booking Summary Dark ID](screenshots/04_summary_dark_id.png)`

### 5. Profil & Pengaturan
- Light Mode (EN): `![Profile Light EN](screenshots/05_profile_light_en.png)`
- Dark Mode (ID): `![Profile Dark ID](screenshots/05_profile_dark_id.png)`

## Output Terminal `flutter test`

```text
[Tempelkan output terminal `flutter test` di sini]
```
