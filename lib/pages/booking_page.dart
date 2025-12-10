
// ignore_for_file: unnecessary_brace_in_string_interps

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/storage_service.dart';




class BookingPage extends StatefulWidget {
  static const String routeName = "/booking";

  const BookingPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _BookingPageState createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final commentsController = TextEditingController();

  List bookedDates = [];

  @override
  void initState() {
    super.initState();
    loadBookedDates();
  }

  // تحميل الأيام المحجوزة لمنع تكرارها
  void loadBookedDates() async {
    final bookings = await StorageService.getBookings();
    setState(() {
      bookedDates = bookings.map((b) => b["date"]).toList();
    });
  }

  // اختيار اليوم
  Future<void> pickDate() async {
    final now = DateTime.now();
    DateTime initialDate = now;

    // Find the first available date if today is booked
    while (bookedDates.contains(
      "${initialDate.year}-${initialDate.month}-${initialDate.day}",
    )) {
      initialDate = initialDate.add(Duration(days: 1));
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: now.add(Duration(days: 365)),
      selectableDayPredicate: (day) {
        final formatted = "${day.year}-${day.month}-${day.day}";
        return !bookedDates.contains(formatted); // منع الأيام المحجوزة
      },
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  // اختيار الوقت
  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() => selectedTime = picked);
    }
  }

// إرسال الإيميل عبر تطبيق البريد
void sendEmailViaClient(String recipientEmail, String subject, String body) async {
  final Uri emailLaunchUri = Uri(
    scheme: 'mailto',
    path: recipientEmail,
    queryParameters: {
      'subject': subject,
      'body': body,
    },
  );

  try {
    await launchUrl(emailLaunchUri);
  } catch (e) {
    // Handle the case where the email client cannot be launched
    // ignore: avoid_print
    print('Could not launch email client: $e');
  }
}

// حفظ الحجز
Future<void> saveBooking() async {
  if (nameController.text.isEmpty ||
      emailController.text.isEmpty ||
      phoneController.text.isEmpty ||
      commentsController.text.isEmpty ||
      selectedDate == null ||
      selectedTime == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("يرجى إدخال جميع البيانات بشكل صحيح")),
    );
    return;
  }

  final dateStr =
      "${selectedDate!.year}-${selectedDate!.month}-${selectedDate!.day}";
  final timeStr = "${selectedTime!.hour}:${selectedTime!.minute}";

  final booking = {
    "name": nameController.text,
    "email": emailController.text,
    "phone": phoneController.text,
    "date": dateStr,
    "time": timeStr,
    "comments": commentsController.text,
  };

  await StorageService.addBooking(booking);

// ignore: use_build_context_synchronously
ScaffoldMessenger.of(
  // ignore: use_build_context_synchronously
  context,
).showSnackBar(SnackBar
(
  content: Text("عزيزي ${nameController.text},\n\nتم تأكيد حجز موعدك في التاريخ ${dateStr} والوقت ${timeStr}.\n\nشكراً لاستخدامك خدمتنا نحن متحمسون لمشاركتكم ليلتكم والمساهمة معكم لتكون من أجمل الليالي !  لتأكيد حجزكم نرجو التكرم بدفع العربون، يمكنكم التواصل عبر الهاتف 1234567890 لمزيد من الاستفسارات.\nنتمني لكم دوام السعادة والفرح...."),
  duration: Duration(seconds: 10),
  action: SnackBarAction(
    label: 'إغلاق',
    onPressed: () {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    },
  ),
)
);

  // إعادة الصفحة للوضع الافتراضي
  setState(() {
    selectedDate = null;
    selectedTime = null;
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    commentsController.clear();
  });

  loadBookedDates();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("حجز موعد")),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
        image: NetworkImage('https://res.cloudinary.com/dmklduciw/image/upload/v1765129661/mine/hani2_vdg2z1.jpg'), // Update path as needed
        fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("الاسم:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.white)),
              TextField(
                style: TextStyle(fontSize: 16, color: Colors.white),
                controller: nameController),
              SizedBox(height: 15),
        
              Text("البريد الإلكتروني:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.white)),
              TextField(
                style: TextStyle(fontSize: 16, color: Colors.white),
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 20),
              Text("رقم الهاتف :", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.white)),
              TextField(
                style: TextStyle(fontSize: 16, color: Colors.white),
                controller: phoneController,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 20),
              Text("ملاحظات (اختياري):", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.white)),
              TextField(
                style: TextStyle(fontSize: 16, color: Colors.white),
                controller: commentsController,
                keyboardType: TextInputType.text,
              ),
              SizedBox(height: 20),
        
              // اختيار اليوم
              ElevatedButton(
                onPressed: pickDate,
                child: Text(
                  selectedDate == null
                      ? "اختيار التاريخ"
                      : "التاريخ: ${selectedDate!.year}-${selectedDate!.month}-${selectedDate!.day}",
                  style: TextStyle(color: Colors.black),
                ),
              ),
              SizedBox(height: 10),
        
              // اختيار الوقت
              ElevatedButton(
                onPressed: pickTime,
                child: Text(
                  selectedTime == null
                      ? "اختيار الوقت"
                      : "الوقت: ${selectedTime!.hour}:${selectedTime!.minute}",
                  style: TextStyle(color: Colors.black),  
                ),
              ),
        
              SizedBox(height: 30),
        
              ElevatedButton(
                onPressed: () {
                  saveBooking();
                  sendEmailViaClient(
                    emailController.text,
                    "تأكيد حجز موعد",
                    "عزيزي ${nameController.text},\n\nتم تأكيد حجز موعدك في التاريخ ${selectedDate!.year}-${selectedDate!.month}-${selectedDate!.day} والوقت ${selectedTime!.hour}:${selectedTime!.minute}.\n\nشكراً لاستخدامك خدمتنا.",
                  );
                  // Email is already being sent in saveBooking() function
                },
                child: Text("تأكيد الحجز", style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
