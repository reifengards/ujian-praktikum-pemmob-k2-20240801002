import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'models/room_booking.dart';
import 'screens/booking_summary_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/room_detail_screen.dart';
import 'screens/room_list_screen.dart';
import 'screens/splash_screen.dart';
import 'services/api_service.dart';
import 'services/firestore_service.dart';
import 'services/location_service.dart';
import 'widgets/theme_switch_action.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyBg106kaZMicv-HoRPwUh0vL2StOk4KR8I',
      appId: '1:235423042031:android:0bdf0585f050bb66cace1a',
      messagingSenderId: '235423042031',
      projectId: 'uprakpemmob-21052',
      storageBucket: 'uprakpemmob-21052.firebasestorage.app',
    ),
  );
  runApp(const StudyRoomApp());
}

class StudyRoomApp extends StatefulWidget {
  final ApiService? apiService;
  final FirestoreService? firestoreService;
  final LocationService? locationService;

  const StudyRoomApp({
    super.key,
    this.apiService,
    this.firestoreService,
    this.locationService,
  });

  @override
  State<StudyRoomApp> createState() => _StudyRoomAppState();
}

class _StudyRoomAppState extends State<StudyRoomApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('en');

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = _themeMode == ThemeMode.dark;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Study Room Booking (#002)',
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
        ),
      ),
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(
              isDarkMode: isDarkMode,
              onThemeChanged: _toggleTheme,
            ),
        '/home': (context) => MainNavigationScreen(
              isDarkMode: isDarkMode,
              onThemeChanged: _toggleTheme,
              currentLocale: _locale,
              onLocaleChanged: _changeLocale,
              apiService: widget.apiService,
              firestoreService: widget.firestoreService,
              locationService: widget.locationService,
            ),
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChanged;
  final ApiService? apiService;
  final FirestoreService? firestoreService;
  final LocationService? locationService;

  const MainNavigationScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.currentLocale,
    required this.onLocaleChanged,
    this.apiService,
    this.firestoreService,
    this.locationService,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late final ApiService _apiService;
  late final FirestoreService _firestoreService;
  late final LocationService _locationService;

  int _selectedIndex = 0;
  bool _isLoading = false;
  List<RoomBooking> _rooms = [];

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ApiService();
    _firestoreService = widget.firestoreService ?? FirestoreService();
    _locationService = widget.locationService ?? LocationService();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final rooms = await _firestoreService.syncAndFetchRooms(_apiService);
      if (!mounted) return;
      setState(() {
        _rooms = rooms;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to sync rooms: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openRoomDetail(RoomBooking room) async {
    final updatedRoom = await Navigator.push<RoomBooking>(
      context,
      MaterialPageRoute(
        builder: (context) => RoomDetailScreen(
          room: room,
          isDarkMode: widget.isDarkMode,
          onThemeChanged: widget.onThemeChanged,
          apiService: _apiService,
          firestoreService: _firestoreService,
          locationService: _locationService,
        ),
      ),
    );

    if (updatedRoom != null && mounted) {
      setState(() {
        _rooms = _rooms
            .map((item) => item.id == updatedRoom.id ? updatedRoom : item)
            .toList();
      });
    }
  }

  Future<void> _cancelBooking(RoomBooking room) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isLoading = true;
    });
    try {
      await _apiService.deleteRoom(room.id);
      await _firestoreService.cancelBooking(room);
      if (!mounted) return;
      setState(() {
        _rooms = _rooms.map((item) {
          if (item.id == room.id) {
            return item.copyWith(
              bookerName: '',
              isBooked: false,
              latitude: 0.0,
              longitude: 0.0,
            );
          }
          return item;
        }).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cancelSuccess)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteRoom(RoomBooking room) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isLoading = true;
    });
    try {
      await _apiService.deleteRoom(room.id);
      await _firestoreService.deleteRoom(room.id);
      if (!mounted) return;
      setState(() {
        _rooms = _rooms.where((item) => item.id != room.id).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.deleteSuccess)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _appBarTitle(AppLocalizations l10n) {
    switch (_selectedIndex) {
      case 1:
        return '${l10n.bookingSummary} (#002)';
      case 2:
        return '${l10n.profileTab} (#002)';
      case 0:
      default:
        return '${l10n.appTitle} (#002)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final pages = [
      RoomListScreen(
        rooms: _rooms,
        isLoading: _isLoading,
        onRefresh: _loadRooms,
        onSelectRoom: _openRoomDetail,
        onDeleteRoom: _deleteRoom,
      ),
      BookingSummaryScreen(
        rooms: _rooms,
        isLoading: _isLoading,
        onCancelBooking: _cancelBooking,
      ),
      ProfileScreen(
        rooms: _rooms,
        currentLocale: widget.currentLocale,
        onLocaleChanged: widget.onLocaleChanged,
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitle(l10n)),
        actions: [
          ThemeSwitchAction(
            isDarkMode: widget.isDarkMode,
            onThemeChanged: widget.onThemeChanged,
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.meeting_room_outlined),
            activeIcon: const Icon(Icons.meeting_room),
            label: l10n.roomsTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bookmark_border),
            activeIcon: const Icon(Icons.bookmark),
            label: l10n.summaryTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n.profileTab,
          ),
        ],
      ),
    );
  }
}