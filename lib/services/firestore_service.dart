import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/furniture_item.dart';
import '../models/booking_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Save or Merge User Profile
  Future<void> saveUserProfile(UserModel user) async {
    try {
      await _db.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error en Firestore saveUserProfile: $e');
    }
  }

  // Get User Profile Single Document
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      debugPrint('Error en Firestore getUserProfile: $e');
    }
    return null;
  }

  // Real-time User Profile Stream
  Stream<UserModel?> streamUserProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  // Stream Furniture Items in Real-Time
  Stream<List<FurnitureItem>> streamFurnitureItems({String? category}) {
    Query query = _db.collection('furniture');
    if (category != null && category != 'Todas') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return FurnitureItem.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Add / Update Furniture Item
  Future<void> saveFurnitureItem(FurnitureItem item) async {
    try {
      await _db.collection('furniture').doc(item.id).set(item.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error al guardar artículo en Firestore: $e');
    }
  }

  // Delete Furniture Item
  Future<void> deleteFurnitureItem(String itemId) async {
    try {
      await _db.collection('furniture').doc(itemId).delete();
    } catch (e) {
      debugPrint('Error al eliminar artículo de Firestore: $e');
    }
  }

  // Stream Bookings in Real-Time
  Stream<List<BookingModel>> streamBookings({String? clientId, String? warehouseId}) {
    Query query = _db.collection('bookings').orderBy('createdAt', descending: true);
    if (clientId != null && clientId.isNotEmpty) {
      query = query.where('clientId', isEqualTo: clientId);
    } else if (warehouseId != null && warehouseId.isNotEmpty) {
      query = query.where('warehouseId', isEqualTo: warehouseId);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return BookingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Save Booking
  Future<void> saveBooking(BookingModel booking) async {
    try {
      await _db.collection('bookings').doc(booking.id).set(booking.toMap());
    } catch (e) {
      debugPrint('Error al guardar reserva en Firestore: $e');
    }
  }

  // Update Booking Status
  Future<void> updateBookingStatus(String bookingId, BookingStatus newStatus) async {
    try {
      await _db.collection('bookings').doc(bookingId).update({'status': newStatus.name});
    } catch (e) {
      debugPrint('Error al actualizar estado en Firestore: $e');
    }
  }

  // Record Guarantee Refund
  Future<void> recordGuaranteeRefund(String bookingId, double refundAmount, String note) async {
    try {
      await _db.collection('bookings').doc(bookingId).update({
        'status': BookingStatus.liquidado.name,
        'refundedGuaranteeAmount': refundAmount,
        'damageNote': note,
        'isFullPaid': true,
      });
    } catch (e) {
      debugPrint('Error al registrar reembolso en Firestore: $e');
    }
  }
}
