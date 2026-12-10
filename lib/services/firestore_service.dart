import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/room_booking.dart';
import 'api_service.dart';

class FirestoreService {
  static const String collectionName = 'room_bookings';
  static const Duration _timeout = Duration(seconds: 5);

  final FirebaseFirestore? _firestore;

  // ignore: prefer_initializing_formals
  FirestoreService({FirebaseFirestore? firestore}) : _firestore = firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection(collectionName);

  /// Counts how many rooms currently have [RoomBooking.isBooked] == true.
  static int countActiveBookings(List<RoomBooking> rooms) {
    return rooms.where((room) => room.isBooked).length;
  }

  Future<List<RoomBooking>> getRooms() async {
    final snapshot = await _collection.orderBy('id').get().timeout(_timeout);
    return snapshot.docs
        .map((doc) => RoomBooking.fromJson(doc.data()))
        .toList();
  }

  Future<List<RoomBooking>> syncAndFetchRooms(ApiService apiService) async {
    try {
      final existingRooms = await getRooms();
      if (existingRooms.isNotEmpty) {
        return existingRooms;
      }

      final initialRooms = await apiService.fetchInitialRooms();
      final batch = _db.batch();
      for (final room in initialRooms) {
        batch.set(_collection.doc(room.id.toString()), room.toJson());
      }
      await batch.commit().timeout(_timeout);
      return initialRooms;
    } catch (_) {
      // Fallback to API GET directly if Firestore is offline or unconfigured.
      try {
        return await apiService.fetchInitialRooms();
      } catch (_) {
        return _defaultOfflineRooms();
      }
    }
  }

  List<RoomBooking> _defaultOfflineRooms() {
    return List.generate(
      5,
      (index) => RoomBooking(
        id: index + 1,
        roomName: 'Study Room ${index + 1}0${index + 1}',
        bookerName: '',
        notes: 'Campus discussion room ${index + 1}',
        isBooked: false,
        latitude: 0.0,
        longitude: 0.0,
      ),
    );
  }

  Future<void> saveRoom(RoomBooking room) async {
    await _collection.doc(room.id.toString()).set(room.toJson()).timeout(_timeout);
  }

  Future<void> updateBooking(RoomBooking room) async {
    try {
      await _collection
          .doc(room.id.toString())
          .set(room.toJson(), SetOptions(merge: true))
          .timeout(_timeout);
    } catch (_) {
      // Allow UI state to proceed even if Firestore is offline/unconfigured.
    }
  }

  Future<void> cancelBooking(RoomBooking room) async {
    final resetRoom = room.copyWith(
      bookerName: '',
      isBooked: false,
      latitude: 0.0,
      longitude: 0.0,
    );
    try {
      await _collection
          .doc(room.id.toString())
          .set(resetRoom.toJson())
          .timeout(_timeout);
    } catch (_) {
      // Allow UI state to proceed even if Firestore is offline/unconfigured.
    }
  }

  Future<void> deleteRoom(int id) async {
    try {
      await _collection.doc(id.toString()).delete().timeout(_timeout);
    } catch (_) {
      // Allow UI state to proceed even if Firestore is offline/unconfigured.
    }
  }
}
