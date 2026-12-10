import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/room_booking.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';
  static const String studentNim = '20240801002';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<RoomBooking>> fetchInitialRooms() async {
    final uri = Uri.parse('$baseUrl?_limit=5');
    final response = await _client.get(uri).timeout(
      const Duration(seconds: 6),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data.map((item) {
        final map = item as Map<String, dynamic>;
        return RoomBooking(
          id: (map['id'] as num?)?.toInt() ?? 0,
          roomName: (map['title'] ?? '').toString(),
          bookerName: '',
          notes: (map['body'] ?? '').toString(),
          isBooked: false,
          latitude: 0.0,
          longitude: 0.0,
        );
      }).toList();
    } else {
      throw Exception('Failed to load initial rooms: ${response.statusCode}');
    }
  }

  Future<RoomBooking> createBooking({
    required RoomBooking room,
    required String bookerName,
    required String notes,
    required double latitude,
    required double longitude,
  }) async {
    final trimmedNotes = notes.trim();
    final formattedNotes = trimmedNotes.contains(studentNim)
        ? trimmedNotes
        : (trimmedNotes.isEmpty
            ? '(NIM: $studentNim)'
            : '$trimmedNotes (NIM: $studentNim)');

    final payload = <String, dynamic>{
      'roomName': room.roomName,
      'bookerName': bookerName.trim(),
      'notes': formattedNotes,
      'isBooked': true,
      'latitude': latitude,
      'longitude': longitude,
      'userId': 1,
    };

    final response = await _client
        .post(
          Uri.parse(baseUrl),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 201 || response.statusCode == 200) {
      return room.copyWith(
        bookerName: bookerName.trim(),
        notes: formattedNotes,
        isBooked: true,
        latitude: latitude,
        longitude: longitude,
      );
    } else {
      throw Exception('Failed to create booking: ${response.statusCode}');
    }
  }

  Future<void> deleteRoom(int id) async {
    final response = await _client
        .delete(Uri.parse('$baseUrl/$id'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete room: ${response.statusCode}');
    }
  }
}
