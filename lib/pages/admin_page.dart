import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/storage_service.dart';
import '../services/pdf_service.dart';

class AdminPage extends StatefulWidget {
  static const String routeName = "/admin";

  const AdminPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<Map<String, dynamic>> allBookings = [];
  List<Map<String, dynamic>> displayedBookings = [];

  bool showWeekly = false;
  bool isFilteredByDate = false;
  String? selectedDate;

  String searchQuery = ""; // البحث النصي

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  void loadBookings() async {
    final data = await StorageService.getBookings();

    final cleaned = data
        .whereType<Map<String, dynamic>>()
        .map<Map<String, dynamic>>((b) => Map<String, dynamic>.from(b))
        .toList();

    cleaned.sort((a, b) => b["date"].compareTo(a["date"]));

    setState(() {
      allBookings = cleaned;
      displayedBookings = cleaned;
    });
  }

  // 🔵 بحث بالتاريخ
  Future<void> filterByDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );

    if (picked == null) return;

    final dateStr =
        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";

    setState(() {
      selectedDate = dateStr;
      isFilteredByDate = true;
      searchQuery = "";
      displayedBookings = allBookings.where((b) => b["date"] == dateStr).toList();
    });
  }

  // 🔵 فلترة الأسبوع
  void filterWeekly() {
    DateTime now = DateTime.now();
    DateTime start = now.subtract(Duration(days: now.weekday - 1));
    DateTime end = start.add(Duration(days: 6));

    setState(() {
      showWeekly = true;
      isFilteredByDate = false;
      searchQuery = "";

      displayedBookings = allBookings.where((b) {
        DateTime d = DateTime.parse(b["date"]);
        return d.isAfter(start.subtract(Duration(days: 1))) &&
            d.isBefore(end.add(Duration(days: 1)));
      }).toList();
    });
  }

  // 🔵 إزالة الفلاتر
  void removeFilters() {
    setState(() {
      showWeekly = false;
      isFilteredByDate = false;
      selectedDate = null;
      searchQuery = "";
      displayedBookings = allBookings;
    });
  }

  // 🔵 البحث حسب الاسم / الهاتف / الإيميل / التاريخ
  void applySearch(String query) {
    query = query.trim().toLowerCase();

    setState(() {
      searchQuery = query;

      displayedBookings = allBookings.where((b) {
        return b["name"].toString().toLowerCase().contains(query) ||
            b["phone"].toString().toLowerCase().contains(query) ||
            b["email"].toString().toLowerCase().contains(query) ||
            b["date"].toString().contains(query) ||
            b["time"].toString().contains(query) ||
            b["comments"].toString().toLowerCase().contains(query);
      }).toList();
    });
  }

  // حذف الحجز
  void deleteBooking(int index) async {
    await StorageService.deleteBooking(index);
    loadBookings();
  }

  // إرسال واتساب
  void sendWhatsApp(String phone, String msg) async {
    final url = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(msg)}");

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // ignore: avoid_print
      print("Cannot open WhatsApp");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("لوحة التحكم - الحجوزات"),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(55),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              onChanged: applySearch,
              decoration: InputDecoration(
                hintText: "بحث بالاسم / التاريخ / رقم الهاتف...",
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.date_range, color: Colors.white),
            tooltip: "بحث بتاريخ محدد",
            onPressed: filterByDate,
          ),
          TextButton(
            onPressed: filterWeekly,
            child: Text("الأسبوع", style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: removeFilters,
            child: Text("عرض الكل", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),

      body: displayedBookings.isEmpty
          ? Center(child: Text("لا توجد نتائج للعرض"))
          : ListView.builder(
              padding: EdgeInsets.only(bottom: 100),
              itemCount: displayedBookings.length,
              itemBuilder: (context, index) {
                final b = displayedBookings[index];
                final realIndex = allBookings.indexOf(b);

                return Card(
                  margin: EdgeInsets.all(12),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: EdgeInsets.all(15),

                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          b["name"],
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.message, color: Colors.green),
                          onPressed: () {
                            sendWhatsApp(
                                b["phone"],
                                "مرحباً ${b['name']}، تم تأكيد حجزكم بتاريخ ${b['date']} الساعة ${b['time']}.");
                          },
                        ),
                      ],
                    ),

                    subtitle: Text(
                      "📧 ${b['email']}\n"
                      "📅 ${b['date']} | ⏰ ${b['time']}\n"
                      "📞 ${b['phone']}\n"
                      "📝 ${b['comments']}",
                      style: TextStyle(height: 1.6),
                    ),

                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteBooking(realIndex),
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          PdfService.exportBookingsToPDF(displayedBookings);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("تم إنشاء ملف PDF بنجاح")),
          );
        },
        icon: Icon(Icons.picture_as_pdf),
        label: Text("تصدير PDF"),
      ),
    );
  }
}
