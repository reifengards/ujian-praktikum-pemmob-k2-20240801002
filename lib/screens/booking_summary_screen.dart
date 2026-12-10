import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/room_booking.dart';

class BookingSummaryScreen extends StatelessWidget {
  final List<RoomBooking> rooms;
  final bool isLoading;
  final Future<void> Function(RoomBooking room) onCancelBooking;

  const BookingSummaryScreen({
    super.key,
    required this.rooms,
    required this.isLoading,
    required this.onCancelBooking,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bookedRooms = rooms.where((room) => room.isBooked).toList();
    final colorScheme = Theme.of(context).colorScheme;

    if (isLoading && bookedRooms.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookedRooms.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_border_rounded,
              size: 56,
              color: colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(l10n.noActiveBookings),
          ],
        ),
      );
    }

    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: bookedRooms.length,
          itemBuilder: (context, index) {
            final room = bookedRooms[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.roomName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.person, size: 16),
                        const SizedBox(width: 6),
                        Text('${l10n.bookerName}: ${room.bookerName}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${l10n.location}: ${room.latitude.toStringAsFixed(4)}, '
                          '${room.longitude.toStringAsFixed(4)}',
                        ),
                      ],
                    ),
                    if (room.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${l10n.notes}: ${room.notes}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () => onCancelBooking(room),
                        icon: const Icon(Icons.cancel_outlined),
                        label: Text(l10n.cancelBooking),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (isLoading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }
}
