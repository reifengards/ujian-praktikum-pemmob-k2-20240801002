import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/room_booking.dart';
import '../services/firestore_service.dart';

class ProfileScreen extends StatelessWidget {
  final List<RoomBooking> rooms;
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChanged;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const ProfileScreen({
    super.key,
    required this.rooms,
    required this.currentLocale,
    required this.onLocaleChanged,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final activeDarkMode = Theme.of(context).brightness == Brightness.dark;
    final activeCount = FirestoreService.countActiveBookings(rooms);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(
                    Icons.school_rounded,
                    size: 30,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reifan Ardissa Rachmanto',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text('NIM: 20240801002'),
                      Text('Kategori: NIM Genap (#002)'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Icon(
              Icons.meeting_room_rounded,
              color: colorScheme.primary,
            ),
            title: Text(l10n.bookedRooms),
            trailing: CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              child: Text(
                '$activeCount',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.language,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text(l10n.english),
                        selected: currentLocale.languageCode == 'en',
                        onSelected: (_) => onLocaleChanged(const Locale('en')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: Text(l10n.indonesian),
                        selected: currentLocale.languageCode == 'id',
                        onSelected: (_) => onLocaleChanged(const Locale('id')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            secondary: Icon(
              activeDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: colorScheme.primary,
            ),
            title: Text(l10n.darkMode),
            value: activeDarkMode,
            onChanged: onThemeChanged,
          ),
        ),
      ],
    );
  }
}
