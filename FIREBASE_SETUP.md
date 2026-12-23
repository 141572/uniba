# Panduan Setup Firebase — UNIBA SIAKAD & Pengajuan Skripsi AI

Aplikasi ini sekarang memakai **Firebase Authentication** (login/registrasi) dan
**Cloud Firestore** (data mahasiswa & pengajuan skripsi). SQLite sudah dihapus.

## 1. Buat project Firebase
1. Buka https://console.firebase.google.com → **Add project** → beri nama, misalnya `uniba-siakad`.
2. Menu **Build → Authentication → Get started → Sign-in method** → aktifkan **Email/Password**.
3. Menu **Build → Firestore Database → Create database** → pilih lokasi `asia-southeast2 (Jakarta)` → mode **Production**.
4. Tab **Rules** di Firestore → salin isi file [`firestore.rules`](firestore.rules) → **Publish**.

## 2. Install tool (sekali saja)
```powershell
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
```
> Jika perintah `flutterfire` tidak dikenali, tambahkan `%LOCALAPPDATA%\Pub\Cache\bin` ke PATH.

## 3. Hubungkan project Flutter
```powershell
cd D:\project_nlp\uniba-main
flutterfire configure
```
- Pilih project Firebase yang tadi dibuat.
- Pilih platform **android** (dan **web** jika ingin menjalankan di Chrome).
- Perintah ini otomatis membuat/menimpa:
  - `lib/firebase_options.dart`
  - `android/app/google-services.json`
  - plugin `com.google.gms.google-services` di Gradle

## 4. Jalankan
```powershell
flutter clean
flutter pub get
flutter run
```

## Struktur data Firestore
| Koleksi | ID dokumen | Isi |
|---|---|---|
| `users` | NIM | nama, email, telepon, prodi, semester, alamat, foto_profil, auth_uid, created_at, updated_at |
| `pengajuan_skripsi` | id numerik | nim, nama, prodi, judul, metode, studi_kasus, abstrak, skor_kemiripan, status_verifikasi, catatan_kaprodi, created_at |

## Catatan login
- Mahasiswa tetap login dengan **NIM**. Di Firebase Auth, NIM dipetakan menjadi email `<NIM>@mhs.uniba.ac.id`.
- Password **tidak** disimpan di Firestore — dikelola aman oleh Firebase Auth.
- Akun demo `14012300005` / `password123` dibuat otomatis saat pertama kali login.
