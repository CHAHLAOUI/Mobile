import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/order_model.dart';
import '../view_models/user_view_model.dart';
import 'package:url_launcher/url_launcher.dart';

class BuyerOrdersPage extends StatefulWidget {
  const BuyerOrdersPage({super.key});

  @override
  State<BuyerOrdersPage> createState() => _BuyerOrdersPageState();
}

class _BuyerOrdersPageState extends State<BuyerOrdersPage> {
  final TextEditingController searchController = TextEditingController(); // ⬅️ جديد
  String searchQuery = '';

  Future<Map<String, dynamic>?> _getFarmerData(String farmerId) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(farmerId).get();
      return doc.exists ? doc.data() : null;
    } catch (e) {
      print("❌ Failed to fetch farmer data: $e");
      return null;
    }
  }
  
  Future<bool> _isProductAvailable(String productId) async {
    final doc = await FirebaseFirestore.instance.collection('articles').doc(productId).get();
    return doc.exists;
  }

  Future<void> deleteOrder(String orderId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد أنك تريد حذف هذا الطلب؟'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance.collection('orders').doc(orderId).delete();
        _showSnackBar('✅ تم حذف الطلب.', Colors.green);
      } catch (e) {
        print('❌ Erreur lors de la suppression : $e');
        _showSnackBar('❌ فشل في حذف الطلب.', Colors.red);
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<UserViewModel>(context, listen: true).currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      body: Container(
        color: Colors.grey.shade100, // خلفية كاملة بيضاء
        child: SafeArea(
          child: Column(
            children: [
              // 🔎 Search Field - Updated to match farmer page
              Container(
                margin: EdgeInsets.all(isTablet ? 16.0 : 8.0),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: '... بحث بالاسم أو رقم الهاتف أو التاريخ',
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              setState(() {
                                searchController.clear();
                                searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Colors.white70,
                        width: 2,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.trim();
                    });
                  },
                ),
              ),

              // Orders List
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('orders')
                      .where('buyerId', isEqualTo: currentUser?.id)
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(
                          color: Colors.green,
                          strokeWidth: 2, 
                        ));
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'خطأ في جلب الطلبات: ${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'لا توجد طلبات حالياً.',
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    final orders = snapshot.data!.docs
                        .map((doc) => OrderModel.fromFirestore(doc))
                        .toList();

                    return ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 16.0 : 8.0,
                        vertical: 8.0,
                      ),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return _buildOrderCard(order, isTablet);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order, bool isTablet) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _getFarmerData(order.farmerId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink(); // إخفاء البطاقة أثناء التحميل
        }

        final farmerData = snapshot.data!;
        final farmerName = '${farmerData['firstName']} ${farmerData['lastName']}';
        final farmerPhone = farmerData['phoneNumber'] ?? '';
        final farmerImage = farmerData['profileImageUrl'] ?? '';
        final formattedDate = DateFormat('yyyy-MM-dd').format(order.createdAt.toLocal());

        // Filter logic
        if (searchQuery.isNotEmpty &&
            !(farmerName.toLowerCase().contains(searchQuery.toLowerCase()) ||
              farmerPhone.contains(searchQuery) ||
              formattedDate.contains(searchQuery))) {
          return const SizedBox.shrink();
        }

        // Status configuration
        final statusConfig = _getStatusConfig(order.status.toLowerCase());

        return Card(
          color: Colors.white, 
          margin: EdgeInsets.symmetric(
            vertical: 6.0,
            horizontal: isTablet ? 8.0 : 4.0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          child: Container(
            padding: EdgeInsets.all(isTablet ? 16.0 : 12.0),
            decoration: BoxDecoration(
              color: Colors.white, // ✅ تأكيد إضافي في حال تغييرات من Theme
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                _buildHeaderRow(
                  farmerName: farmerName,
                  farmerPhone: farmerPhone,
                  farmerImage: farmerImage,
                  statusConfig: statusConfig,
                  isTablet: isTablet,
                ),

                SizedBox(height: isTablet ? 16 : 12),

                // Divider
                Divider(color: Colors.grey.shade300, height: 1),

                SizedBox(height: isTablet ? 12 : 8),

                // Footer Row
                _buildFooterRow(
                  order: order,
                  isTablet: isTablet,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderRow({
    required String farmerName,
    required String farmerPhone,
    required String farmerImage,
    required Map<String, dynamic> statusConfig,
    required bool isTablet,
  }) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 16 : 12),
      decoration: BoxDecoration(
        color: Colors.white, // ✅ خلفية بيضاء
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: isTablet ? 28 : 24,
            backgroundColor: Colors.grey.shade300, // 👍 تناسق أفضل من الأبيض الصافي
            backgroundImage:
                farmerImage.isNotEmpty ? NetworkImage(farmerImage) : null,
            child: farmerImage.isEmpty
                ? Icon(
                    Icons.person,
                    size: isTablet ? 30 : 24,
                    color: Colors.grey,
                  )
                : null,
          ),

          SizedBox(width: isTablet ? 14 : 12),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  farmerName,
                  style: TextStyle(
                    fontSize: isTablet ? 17 : 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                if (farmerPhone.isNotEmpty) ...[
                  SizedBox(height: isTablet ? 8 : 6),
                  _buildPhoneRow(farmerPhone, isTablet),
                ],
              ],
            ),
          ),

          SizedBox(width: isTablet ? 12 : 8),

          // Status Badge
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 12 : 10,
              vertical: isTablet ? 6 : 4,
            ),
            decoration: BoxDecoration(
              color: statusConfig['color'].withOpacity(0.12),
              borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
            ),
            child: Text(
              statusConfig['text'],
              style: TextStyle(
                color: statusConfig['color'],
                fontWeight: FontWeight.w500,
                fontSize: isTablet ? 13 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneRow(String farmerPhone, bool isTablet) {
    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _makePhoneCall(farmerPhone),
          child: Container(
            padding: EdgeInsets.all(isTablet ? 6 : 4),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.phone,
              size: isTablet ? 18 : 16,
              color: Colors.blue,
            ),
          ),
        ),

        SizedBox(width: isTablet ? 8 : 6),

        Expanded(
          child: Text(
            farmerPhone,
            style: TextStyle(
              fontSize: isTablet ? 14 : 13,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFooterRow({
    required OrderModel order,
    required bool isTablet,
  }) {
    return FutureBuilder<bool>(
      future: _isProductAvailable(order.articleId),
      builder: (context, snapshot) {
        final productExists = snapshot.data ?? true;

        return Container(
          padding: EdgeInsets.all(isTablet ? 16 : 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Date
              Expanded(
                child: Text(
                  'تاريخ الطلب: ${DateFormat('yyyy-MM-dd HH:mm').format(order.createdAt.toLocal())}',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: isTablet ? 13 : 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // If product is deleted
              if (!productExists)
                Padding(
                  padding: EdgeInsets.only(right: isTablet ? 8 : 6),
                  child: Text(
                    '🚫 تم حذف المنتج',
                    style: TextStyle(
                      color: Colors.red.shade600,
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 13 : 12,
                    ),
                  ),
                ),

              // Show delete only if pending and product exists
              if (order.status.toLowerCase() == 'pending' && productExists) ...[
                SizedBox(width: isTablet ? 12 : 8),
                _buildDeleteButton(order, isTablet),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDeleteButton(OrderModel order, bool isTablet) {
    if (!isTablet) {
      // Mobile: Icon-only button
      return InkWell(
        onTap: () => deleteOrder(order.id),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.delete_outline,
            size: 18,
            color: Colors.red,
          ),
        ),
      );
    }

    // Tablet: Text button with icon
    return TextButton.icon(
      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
      label: const Text('حذف', style: TextStyle(color: Colors.red)),
      onPressed: () => deleteOrder(order.id),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Map<String, dynamic> _getStatusConfig(String status) {
    switch (status) {
      case 'pending':
        return {'color': Colors.orange, 'text': 'قيد الانتظار'};
      case 'accepted':
        return {'color': Colors.green, 'text': 'مقبول'};
      case 'refused':
        return {'color': Colors.red, 'text': 'مرفوض'};
      case 'completed':
        return {'color': Colors.blue, 'text': 'مكتمل'};
      default:
        return {'color': Colors.grey, 'text': 'غير معروف'};
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    try {
      final Uri telUri = Uri(scheme: 'tel', path: phoneNumber);
      if (await canLaunchUrl(telUri)) {
        await launchUrl(telUri);
      } else {
        _showSnackBar('لا يمكن فتح تطبيق الاتصال', Colors.orange);
      }
    } catch (e) {
      _showSnackBar('خطأ في محاولة الاتصال', Colors.red);
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}





