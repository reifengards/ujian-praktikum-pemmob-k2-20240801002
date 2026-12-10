// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Reservasi Ruang Diskusi';

  @override
  String get bookRoom => 'Pesan Ruang';

  @override
  String get cancelBooking => 'Batalkan Reservasi';

  @override
  String get bookingSummary => 'Ringkasan Reservasi';

  @override
  String get bookerName => 'Nama Pemesan';

  @override
  String get roomName => 'Nama Ruang';

  @override
  String get notes => 'Catatan';

  @override
  String get bookedRooms => 'Ruang Dipesan';

  @override
  String get location => 'Lokasi';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get enterBookerName => 'Masukkan nama pemesan';

  @override
  String get bookerNameRequired => 'Nama pemesan tidak boleh kosong';

  @override
  String get enterNotes => 'Masukkan catatan tambahan (opsional)';

  @override
  String get available => 'Tersedia';

  @override
  String get booked => 'Dipesan';

  @override
  String get roomsTab => 'Ruangan';

  @override
  String get summaryTab => 'Ringkasan';

  @override
  String get profileTab => 'Profil';

  @override
  String get enterPortal => 'Masuk ke Portal Reservasi';

  @override
  String get welcomeSubtitle => 'Sistem Reservasi Ruang Diskusi Kampus';

  @override
  String get studentIdentity => 'Identitas Mahasiswa';

  @override
  String get language => 'Bahasa';

  @override
  String get english => 'English';

  @override
  String get indonesian => 'Indonesia';

  @override
  String get bookingSuccess => 'Ruang berhasil dipesan';

  @override
  String get cancelSuccess => 'Reservasi berhasil dibatalkan';

  @override
  String get deleteSuccess => 'Ruang berhasil dihapus';

  @override
  String get noRoomsAvailable => 'Tidak ada ruang diskusi tersedia';

  @override
  String get noActiveBookings => 'Belum ada reservasi aktif';

  @override
  String get gpsFallbackNotice =>
      'Menggunakan koordinat fallback kampus Universitas Esa Unggul';

  @override
  String get gpsActiveNotice => 'Koordinat GPS berhasil diambil';

  @override
  String get refresh => 'Muat Ulang';
}
