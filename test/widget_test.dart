import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uprak_pemrograman_mobile/l10n/app_localizations.dart';
import 'package:uprak_pemrograman_mobile/models/room_booking.dart';
import 'package:uprak_pemrograman_mobile/screens/room_detail_screen.dart';
import 'package:uprak_pemrograman_mobile/screens/splash_screen.dart';
import 'package:uprak_pemrograman_mobile/services/firestore_service.dart';

void main() {
  group('1. Unit Test Model (RoomBooking.fromJson)', () {
    test('parses complete JSON into RoomBooking object', () {
      final json = <String, dynamic>{
        'id': 1,
        'roomName': 'Discussion Room A',
        'bookerName': 'Reifan Ardissa Rachmanto',
        'notes': 'Group study (NIM: 20240801002)',
        'isBooked': true,
        'latitude': -6.1856,
        'longitude': 106.7797,
      };

      final room = RoomBooking.fromJson(json);

      expect(room.id, 1);
      expect(room.roomName, 'Discussion Room A');
      expect(room.bookerName, 'Reifan Ardissa Rachmanto');
      expect(room.notes, 'Group study (NIM: 20240801002)');
      expect(room.isBooked, isTrue);
      expect(room.latitude, -6.1856);
      expect(room.longitude, 106.7797);
    });
  });

  group('2. Unit Test Ringkasan Reservasi', () {
    test('counts active booked rooms after booking and cancellation', () {
      final rooms = <RoomBooking>[
        const RoomBooking(
          id: 1,
          roomName: 'Room 101',
          bookerName: '',
          notes: 'Available',
          isBooked: false,
          latitude: 0.0,
          longitude: 0.0,
        ),
        const RoomBooking(
          id: 2,
          roomName: 'Room 102',
          bookerName: '',
          notes: 'Available',
          isBooked: false,
          latitude: 0.0,
          longitude: 0.0,
        ),
        const RoomBooking(
          id: 3,
          roomName: 'Room 103',
          bookerName: '',
          notes: 'Available',
          isBooked: false,
          latitude: 0.0,
          longitude: 0.0,
        ),
      ];

      expect(FirestoreService.countActiveBookings(rooms), 0);

      // Book Room 101 and Room 102
      rooms[0] = rooms[0].copyWith(
        bookerName: 'Reifan Ardissa Rachmanto',
        isBooked: true,
        latitude: -6.1856,
        longitude: 106.7797,
      );
      rooms[1] = rooms[1].copyWith(
        bookerName: 'Mahasiswa B',
        isBooked: true,
        latitude: -6.1856,
        longitude: 106.7797,
      );
      expect(FirestoreService.countActiveBookings(rooms), 2);

      // Cancel Room 101
      rooms[0] = rooms[0].copyWith(
        bookerName: '',
        isBooked: false,
        latitude: 0.0,
        longitude: 0.0,
      );
      expect(FirestoreService.countActiveBookings(rooms), 1);
    });
  });

  group('3. Widget Test Antarmuka', () {
    testWidgets('SplashScreen AppBar displays (#002) format', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SplashScreen(
            isDarkMode: false,
            onThemeChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Study Room Booking (#002)'), findsOneWidget);
      expect(find.text('Reifan Ardissa Rachmanto'), findsOneWidget);
    });

    testWidgets(
      'RoomDetailScreen rejects empty booker name and displays (#002) in AppBar',
      (tester) async {
        const sampleRoom = RoomBooking(
          id: 1,
          roomName: 'Discussion Room 1',
          bookerName: '',
          notes: 'Quiet study area',
          isBooked: false,
          latitude: 0.0,
          longitude: 0.0,
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RoomDetailScreen(
              room: sampleRoom,
              isDarkMode: false,
              onThemeChanged: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Book Room (#002)'), findsOneWidget);

        // Tap Book Room without entering Booker Name
        await tester.tap(find.widgetWithText(FilledButton, 'Book Room'));
        await tester.pumpAndSettle();

        expect(find.text('Booker name cannot be empty'), findsOneWidget);
      },
    );

    testWidgets(
      'AppBar ThemeSwitchAction syncs slider and icon when toggled',
      (tester) async {
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              var themeMode = ThemeMode.light;
              return StatefulBuilder(
                builder: (context, innerSetState) {
                  return MaterialApp(
                    themeMode: themeMode,
                    theme: ThemeData(
                      colorScheme: ColorScheme.fromSeed(
                        seedColor: Colors.deepPurple,
                        brightness: Brightness.light,
                      ),
                    ),
                    darkTheme: ThemeData(
                      colorScheme: ColorScheme.fromSeed(
                        seedColor: Colors.deepPurple,
                        brightness: Brightness.dark,
                      ),
                    ),
                    locale: const Locale('en'),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    home: SplashScreen(
                      isDarkMode: false,
                      onThemeChanged: (isDark) {
                        innerSetState(() {
                          themeMode =
                              isDark ? ThemeMode.dark : ThemeMode.light;
                        });
                      },
                    ),
                  );
                },
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.light_mode), findsOneWidget);
        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.dark_mode), findsOneWidget);
        expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      },
    );
  });
}
