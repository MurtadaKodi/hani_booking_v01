import 'package:flutter/material.dart';
import 'package:hani_booking_v01/pages/login_arabic.dart';
import 'booking_page.dart';

class LoginPage extends StatelessWidget {
  static const String routeName = "/login";

  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(" حجز المواعيد "),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
        image: NetworkImage('https://res.cloudinary.com/dmklduciw/image/upload/v1765126670/mine/hani_vbswvc.jpg'), // Update path as needed
        fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_month, size: 100, color: Colors.indigo),
          SizedBox(height: 40),

          // تسجيل دخول كضيف
          ElevatedButton(
            onPressed: () {
          Navigator.pushNamed(context, BookingPage.routeName);
            },
            child: Text("الدخول كضيف",style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black,fontSize: 16),),
          ),

          SizedBox(height: 20),

          // تسجيل دخول أدمن (بدون كلمة مرور)
          ElevatedButton(
            onPressed: () {
          Navigator.pushNamed(context, LogInArabic.routeName);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: Text("الدخول كمدير النظام",style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 16),),
          ),
        ],
          ),
        ),
      ),
    );
  }
}
