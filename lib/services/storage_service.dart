import 'dart:convert';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

// Conditional import - only import dart:html when building for web
import 'storage_web_stub.dart'
    if (dart.library.html) 'dart:html' as html;

class StorageService {
  static late File _file;
  static List bookings = [];

  // ---------------------------
  // INITIALIZE
  // ---------------------------
  static Future init() async {
    if (kIsWeb) {
      // Load from browser localStorage
      final data = html.window.localStorage['bookings'];
      if (data == null) {
        bookings = [];
        html.window.localStorage['bookings'] = jsonEncode(bookings);
      } else {
        bookings = jsonDecode(data);
      }
    } else {
      final dir = await getApplicationDocumentsDirectory();
      _file = File("${dir.path}/bookings.json");

      if (!await _file.exists()) {
        await _file.writeAsString(jsonEncode([]));
      }

      final data = await _file.readAsString();
      bookings = jsonDecode(data);
    }
  }

  // ---------------------------
  // GET BOOKINGS
  // ---------------------------
  static Future<List> getBookings() async {
    if (kIsWeb) {
      final data = html.window.localStorage['bookings'];
      bookings = data == null ? [] : jsonDecode(data);
      return bookings;
    } else {
      final data = await _file.readAsString();
      bookings = jsonDecode(data);
      return bookings;
    }
  }

  // ---------------------------
  // ADD
  // ---------------------------
  static Future addBooking(Map booking) async {
    bookings.add(booking);

    if (kIsWeb) {
      html.window.localStorage['bookings'] = jsonEncode(bookings);
    } else {
      await _file.writeAsString(jsonEncode(bookings));
    }
  }

  // ---------------------------
  // DELETE
  // ---------------------------
  static Future deleteBooking(int index) async {
    bookings.removeAt(index);

    if (kIsWeb) {
      html.window.localStorage['bookings'] = jsonEncode(bookings);
    } else {
      await _file.writeAsString(jsonEncode(bookings));
    }
  }
}
