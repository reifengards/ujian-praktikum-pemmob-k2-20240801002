// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Study Room Booking';

  @override
  String get bookRoom => 'Book Room';

  @override
  String get cancelBooking => 'Cancel Booking';

  @override
  String get bookingSummary => 'Booking Summary';

  @override
  String get bookerName => 'Booker Name';

  @override
  String get roomName => 'Room Name';

  @override
  String get notes => 'Notes';

  @override
  String get bookedRooms => 'Booked Rooms';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterBookerName => 'Enter booker name';

  @override
  String get bookerNameRequired => 'Booker name cannot be empty';

  @override
  String get enterNotes => 'Enter additional notes (optional)';

  @override
  String get available => 'Available';

  @override
  String get booked => 'Booked';

  @override
  String get roomsTab => 'Rooms';

  @override
  String get summaryTab => 'Summary';

  @override
  String get profileTab => 'Profile';

  @override
  String get enterPortal => 'Enter Booking Portal';

  @override
  String get welcomeSubtitle => 'Campus Study Room Reservation System';

  @override
  String get studentIdentity => 'Student Identity';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get indonesian => 'Indonesia';

  @override
  String get bookingSuccess => 'Room booked successfully';

  @override
  String get cancelSuccess => 'Booking cancelled successfully';

  @override
  String get deleteSuccess => 'Room deleted successfully';

  @override
  String get noRoomsAvailable => 'No study rooms available';

  @override
  String get noActiveBookings => 'No active bookings yet';

  @override
  String get gpsFallbackNotice =>
      'Using Universitas Esa Unggul campus fallback coordinates';

  @override
  String get gpsActiveNotice => 'GPS coordinates captured';

  @override
  String get refresh => 'Refresh';
}
