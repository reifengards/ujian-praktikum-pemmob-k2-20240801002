import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/room_booking.dart';
import '../services/api_service.dart';
import '../services/firestore_service.dart';
import '../services/location_service.dart';
import '../widgets/theme_switch_action.dart';

class RoomDetailScreen extends StatefulWidget {
  final RoomBooking room;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final ApiService? apiService;
  final FirestoreService? firestoreService;
  final LocationService? locationService;

  const RoomDetailScreen({
    super.key,
    required this.room,
    required this.isDarkMode,
    required this.onThemeChanged,
    this.apiService,
    this.firestoreService,
    this.locationService,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bookerController;
  late final TextEditingController _notesController;

  late final ApiService _apiService;
  late final FirestoreService _firestoreService;
  late final LocationService _locationService;

  bool _isSubmitting = false;
  late double _latitude;
  late double _longitude;
  bool _usedFallback = false;

  @override
  void initState() {
    super.initState();
    _bookerController = TextEditingController(text: widget.room.bookerName);
    _notesController = TextEditingController(text: widget.room.notes);
    _apiService = widget.apiService ?? ApiService();
    _firestoreService = widget.firestoreService ?? FirestoreService();
    _locationService = widget.locationService ?? LocationService();
    _latitude = widget.room.latitude;
    _longitude = widget.room.longitude;
  }

  @override
  void dispose() {
    _bookerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitBooking() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isSubmitting = true;
    });

    try {
      final location = await _locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _latitude = location.latitude;
        _longitude = location.longitude;
        _usedFallback = location.isFallback;
      });

      final updatedRoom = await _apiService.createBooking(
        room: widget.room,
        bookerName: _bookerController.text,
        notes: _notesController.text,
        latitude: location.latitude,
        longitude: location.longitude,
      );

      await _firestoreService.updateBooking(updatedRoom);

      if (!mounted) return;
      final locationNote =
          location.isFallback ? l10n.gpsFallbackNotice : l10n.gpsActiveNotice;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.bookingSuccess} ($locationNote)')),
      );
      Navigator.pop(context, updatedRoom);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.bookRoom} (#002)'),
        actions: [
          ThemeSwitchAction(
            isDarkMode: widget.isDarkMode,
            onThemeChanged: widget.onThemeChanged,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.roomName,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.room.roomName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(
                          widget.room.isBooked ? l10n.booked : l10n.available,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bookerController,
                decoration: InputDecoration(
                  labelText: l10n.bookerName,
                  hintText: l10n.enterBookerName,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.bookerNameRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.notes,
                  hintText: l10n.enterNotes,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.note_alt_outlined),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: colorScheme.primary,
                  ),
                  title: Text(l10n.location),
                  subtitle: Text(
                    'Lat: ${_latitude.toStringAsFixed(4)}, '
                    'Lng: ${_longitude.toStringAsFixed(4)}'
                    '${_usedFallback ? ' (Esa Unggul)' : ''}',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (_isSubmitting)
                const Center(child: CircularProgressIndicator())
              else
                FilledButton.icon(
                  onPressed: _submitBooking,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(l10n.bookRoom),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
