import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddPricesPage extends StatefulWidget {
  const AddPricesPage({super.key});

  @override
  _AddPricesPageState createState() => _AddPricesPageState();
}

class _AddPricesPageState extends State<AddPricesPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isLoading = false;

  final List<Map<String, dynamic>> villes = [
    {"name": "جهة القنيطرة", "icon": Icons.location_city, "color": Colors.blue},
    {"name": "طنجة", "icon": Icons.waves, "color": Colors.deepPurple},
    {"name": "تطوان", "icon": Icons.landscape, "color": Colors.purple},
    {"name": "فاس", "icon": Icons.account_balance, "color": Colors.indigo},
    {"name": "مكناس", "icon": Icons.castle, "color": Colors.lightBlue},
    {"name": "جرسيف تازة", "icon": Icons.terrain, "color": Colors.cyan},
    {"name": "الناظور", "icon": Icons.beach_access, "color": Colors.teal},
    {"name": "وجدة العيون", "icon": Icons.remove_red_eye, "color": Colors.green}, // بدل greenAccent
    {"name": "قلعة السراغنة", "icon": Icons.security, "color": Colors.lightGreen},
    {"name": "بن جرير", "icon": Icons.nature, "color": Colors.lime},
    {"name": "مراكش", "icon": Icons.mosque, "color": Colors.yellow},
    {"name": "ورزازات", "icon": Icons.movie, "color": Colors.orange},
    {"name": "أكادير تارودانت", "icon": Icons.surfing, "color": Colors.deepOrange},
  ];

  late Map<String, TextEditingController> prixControllers;

  @override
  void initState() {
    super.initState();
    prixControllers = {
      for (var ville in villes) ville["name"]: TextEditingController(),
    };

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    for (var controller in prixControllers.values) {
      controller.dispose();
    }
    _animationController.dispose();
    super.dispose();
  }

  /// دالة إرسال الإشعار لكل المستخدمين
  Future<void> sendNotificationToAll(String title, String body) async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('users').get();
      final tokens = snapshot.docs
          .map((doc) => doc.data()['fcmToken'])
          .where((token) => token != null && token.toString().isNotEmpty)
          .toList();

      for (var token in tokens) {
        print('SSSSSSSSSSSSSSSSSSSSSSSSSSSending notification to: $token');
        if (token == null || token.toString().isEmpty) continue;
        await http.post(
          Uri.parse('https://fcm.googleapis.com/fcm/send'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'key=AIzaSyAmXs45sfmwf3Ql2hJMZrKGH9upwixFWY0', // ضع مفتاح FCM Server Key هنا
          },
          body: jsonEncode({
            "to": token,
            "notification": {
              "title": title,
              "body": body,
              "sound": "default",
            },
            "priority": "high"
          }),
        );
      }
    } catch (e) {
      print('خطأ في إرسال الإشعار: $e');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final List<Map<String, dynamic>> cities = villes
        .map((ville) => {
              'ville': ville["name"],
              'prix': prixControllers[ville["name"]]!.text.trim(),
            })
        .toList();

    final now = DateTime.now();

    const arabicWeekDays = [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    String dayName = arabicWeekDays[now.weekday - 1];
    final dateFormatted = DateFormat('dd/MM/yyyy').format(now);
    final title = '✦✦ أثمنة ليوم $dayName $dateFormatted ✦✦';
    final timeFormatted = DateFormat('HH:mm').format(now);

    try {
      await FirebaseFirestore.instance.collection('adminMessages').add({
        'title': title,
        'date': dateFormatted,
        'time': timeFormatted,
        'isRead': false,
        'cities': cities,
      });

      // إرسال إشعار بعد إضافة البيانات
      await sendNotificationToAll(title, 'تم تحديث الأسعار، اضغط لعرض التفاصيل.');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('تمت الإضافة بنجاح!'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      for (var controller in prixControllers.values) {
        controller.clear();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Text('خطأ في الإضافة: $e'),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'إدخال الأسعار حسب المدينة',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF6B73FF),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) => Opacity(
          opacity: _fadeAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF6B73FF).withOpacity(0.1),
                  const Color(0xFFF8F9FA),
                ],
              ),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Header Card
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6B73FF), Color(0xFF9C88FF)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6B73FF).withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.price_change,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'إدارة الأسعار',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'أدخل الأسعار لجميع المدن',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Cities List
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: villes.length,
                      itemBuilder: (context, index) {
                        final ville = villes[index];
                        final color = ville["color"];

                        // التعامل مع درجات الألوان
                        Color iconColor;
                        Color backgroundColor;
                        if (color is MaterialColor) {
                          iconColor = color.shade900;
                          backgroundColor = color.shade100;
                        } else if (color is MaterialAccentColor) {
                          iconColor = color.shade700;
                          backgroundColor = color.shade100;
                        } else if (color is Color) {
                          iconColor = color;
                          backgroundColor = color.withOpacity(0.2);
                        } else {
                          iconColor = Colors.grey;
                          backgroundColor = Colors.grey.withOpacity(0.2);
                        }

return AnimatedContainer(
  duration: Duration(milliseconds: 300 + (index * 50)),
  margin: const EdgeInsets.only(bottom: 12),
  child: Card(
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            Colors.white,
            backgroundColor,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // السعر على اليسار
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: TextFormField(
                  controller: prixControllers[ville["name"]],
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    suffixIcon: const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Text(
                        'DH',
                        style: TextStyle(
                          color: Color(0xFF718096),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    suffixIconConstraints: const BoxConstraints(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2D3748),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'مطلوب';
                    }
                    if (double.tryParse(value) == null) {
                      return 'رقم غير صالح';
                    }
                    return null;
                  },
                ),
              ),
            ),

            const SizedBox(width: 12),

            // الأيقونة + اسم المدينة على اليمين
            Expanded(
              flex: 3,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end, // تحرك العناصر يمين في الـ Row
                children: [

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end, // لمحاذاة النص على اليمين
                    children: [
                      Text(
                        ville["name"],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const Text(
                        'أدخل السعر',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 16),
                       Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      ville["icon"],
                      color: iconColor,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

                      },
                    ),
                  ),

                  // Submit Button
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B73FF),
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shadowColor: const Color(0xFF6B73FF).withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isLoading
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'جاري الحفظ...',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.save, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'حفظ الأسعار',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
