// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';

class StorageService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _bookingsCollection = 
      _firestore.collection('bookings');
  
  static List bookings = [];

  // ---------------------------
  // INITIALIZE
  // ---------------------------
  static Future init() async {
    // تحميل البيانات من Firestore
    await getBookings();
  }

  // ---------------------------
  // GET BOOKINGS
  // ---------------------------
  static Future<List> getBookings() async {
    try {
      final snapshot = await _bookingsCollection
          .orderBy('timestamp', descending: true)
          .get();
      
      bookings = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // إضافة معرف المستند
        return data;
      }).toList();
      
      return bookings;
    } catch (e) {
      // ignore: duplicate_ignore
      // ignore: avoid_print
      print('خطأ في تحميل الحجوزات: $e');
      bookings = [];
      return bookings;
    }
  }

  // ---------------------------
  // ADD
  // ---------------------------
  static Future addBooking(Map<String, dynamic> booking) async {
    try {
      // إضافة timestamp إذا لم يكن موجوداً
      if (!booking.containsKey('timestamp')) {
        booking['timestamp'] = FieldValue.serverTimestamp();
      }
      
      final docRef = await _bookingsCollection.add(booking);
      
      // إضافة معرف المستند للحجز
      booking['id'] = docRef.id;
      bookings.insert(0, booking); // إضافة في البداية (الأحدث أولاً)
      
      print('تمت إضافة الحجز بنجاح: ${docRef.id}');
    } catch (e) {
      print('خطأ في إضافة الحجز: $e');
      rethrow;
    }
  }

  // ---------------------------
  // DELETE
  // ---------------------------
  static Future deleteBooking(int index) async {
    try {
      if (index >= 0 && index < bookings.length) {
        final bookingId = bookings[index]['id'];
        
        if (bookingId != null) {
          await _bookingsCollection.doc(bookingId).delete();
          bookings.removeAt(index);
          print('تم حذف الحجز بنجاح: $bookingId');
        }
      }
    } catch (e) {
      print('خطأ في حذف الحجز: $e');
      rethrow;
    }
  }
  
  // ---------------------------
  // UPDATE (إضافة وظيفة جديدة)
  // ---------------------------
  static Future updateBooking(int index, Map<String, dynamic> updatedBooking) async {
    try {
      if (index >= 0 && index < bookings.length) {
        final bookingId = bookings[index]['id'];
        
        if (bookingId != null) {
          await _bookingsCollection.doc(bookingId).update(updatedBooking);
          
          // تحديث البيانات المحلية
          bookings[index] = {...bookings[index], ...updatedBooking};
          print('تم تحديث الحجز بنجاح: $bookingId');
        }
      }
    } catch (e) {
      print('خطأ في تحديث الحجز: $e');
      rethrow;
    }
  }
}
