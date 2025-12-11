import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:hani_booking_v01/pages/login_arabic.dart';
import 'pages/login_page.dart';
import 'pages/booking_page.dart';
import 'pages/admin_page.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تهيئة Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // تهيئة خدمة التخزين (ستقرأ/تنشئ ملف JSON عند الإقلاع)
  await StorageService.init();
  
  runApp(BookingApp());
}

class BookingApp extends StatelessWidget {
  const BookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('جارٍ التحميل...'),
        ),
        body: Center(child: CircularProgressIndicator()),
      ),
      title: 'تطبيق حجز المواعيد',
      debugShowCheckedModeBanner: false,
      // اجعل التطبيق يدعم الاتجاه من اليمين لليسار (العربية)
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: AppBarTheme(
          elevation: 1,
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: Size(double.infinity, 48),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
      initialRoute: LoginPage.routeName,
      routes: {
        LoginPage.routeName: (context) => LoginPage(),
        BookingPage.routeName: (context) => BookingPage(),
        AdminPage.routeName: (context) => AdminPage(),
        LogInArabic.routeName: (context) => LogInArabic(title: '', lastLang: ''),
      },
    );
  }
}
