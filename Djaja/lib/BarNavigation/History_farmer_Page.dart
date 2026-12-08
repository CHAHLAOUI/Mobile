import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:djaj/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/order_model.dart';
import '../view_models/user_view_model.dart';
import 'package:url_launcher/url_launcher.dart';

class AllOrdersPage extends StatefulWidget {
  const AllOrdersPage({super.key});

  @override
  State<AllOrdersPage> createState() => _AllOrdersPageState();
}

class _AllOrdersPageState extends State<AllOrdersPage> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  Future<Map<String, dynamic>?> _getBuyerData(String buyerId) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(buyerId).get();
      return doc.exists ? doc.data() : null;
    } catch (e) {
      print("⚠ Failed to fetch buyer data: $e");
      return null;
    }
  }

  Future<bool> _isProductAvailable(String productId) async {
    final doc = await FirebaseFirestore.instance.collection('articles').doc(productId).get();
    return doc.exists;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    final currentUser = Provider.of<UserViewModel>(context, listen: true).currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Column(
          children: [
            // 🔎 Search Field
            Container(
              margin: EdgeInsets.all(isTablet ? 16.0 : 8.0),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: localizations.searchNamePhoneDate,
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

            // 🔄 Orders Stream
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('orders')
                    .where('farmerId', isEqualTo: currentUser?.id)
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
                          localizations.errorFetchingOrders(snapshot.error.toString()),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        localizations.noOrdersCurrently,
                        style: const TextStyle(fontSize: 16),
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
                      return _buildOrderCard(order, isTablet, localizations);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order, bool isTablet, S localizations) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _getBuyerData(order.buyerId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink(); // Hide card while loading
        }

        final buyerData = snapshot.data;
        if (buyerData == null) {
          return const SizedBox.shrink(); // Hide card if no buyer data
        }

        final buyerName = '${buyerData['firstName']} ${buyerData['lastName']}';
        final buyerPhone = buyerData['phoneNumber'] ?? '';
        final buyerImage = buyerData['profileImageUrl'] ?? '';
        final formattedDate = DateFormat('yyyy-MM-dd').format(order.createdAt.toLocal());

        // Filter logic
        if (searchQuery.isNotEmpty &&
            !(buyerName.toLowerCase().contains(searchQuery.toLowerCase()) ||
              buyerPhone.contains(searchQuery) ||
              formattedDate.contains(searchQuery))) {
          return const SizedBox.shrink();
        }

        final statusConfig = _getStatusConfig(order.status.toLowerCase(), localizations);

        return Card(
          margin: EdgeInsets.symmetric(
            vertical: 6.0,
            horizontal: isTablet ? 8.0 : 4.0,
          ),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: EdgeInsets.all(isTablet ? 16.0 : 12.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderRow(
                  buyerName: buyerName,
                  buyerPhone: buyerPhone,
                  buyerImage: buyerImage,
                  statusConfig: statusConfig,
                  isTablet: isTablet,
                ),
                SizedBox(height: isTablet ? 16 : 12),
                Divider(color: Colors.grey.shade300, height: 1),
                SizedBox(height: isTablet ? 12 : 8),
                _buildFooterRow(order: order, isTablet: isTablet, localizations: localizations),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderRow({
    required String buyerName,
    required String buyerPhone,
    required String buyerImage,
    required Map<String, dynamic> statusConfig,
    required bool isTablet,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: isTablet ? 28 : 24,
          backgroundColor: Colors.grey.shade300,
          backgroundImage: buyerImage.isNotEmpty ? NetworkImage(buyerImage) : null,
          child: buyerImage.isEmpty
              ? Icon(
                  Icons.person,
                  size: isTablet ? 30 : 24,
                  color: Colors.grey,
                )
              : null,
        ),
        SizedBox(width: isTablet ? 14 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                buyerName,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 17 : 16,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (buyerPhone.isNotEmpty) ...[
                SizedBox(height: isTablet ? 8 : 6),
                _buildPhoneRow(buyerPhone, isTablet),
              ],
            ],
          ),
        ),
        SizedBox(width: isTablet ? 12 : 8),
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
    );
  }

  Widget _buildPhoneRow(String buyerPhone, bool isTablet) {
    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _makePhoneCall(buyerPhone),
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
            buyerPhone,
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
    required S localizations,
  }) {
    return FutureBuilder<bool>(
      future: _isProductAvailable(order.articleId),
      builder: (context, snapshot) {
        final productExists = snapshot.data ?? true;
        final formattedDateTime = DateFormat('yyyy-MM-dd HH:mm').format(order.createdAt.toLocal());

        return Row(
          children: [
            Expanded(
              child: Text(
                localizations.orderDate(formattedDateTime),
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: isTablet ? 13 : 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!productExists)
              Padding(
                padding: EdgeInsets.only(right: isTablet ? 8 : 6),
                child: Text(
                  localizations.productDeleted,
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontWeight: FontWeight.bold,
                    fontSize: isTablet ? 13 : 12,
                  ),
                ),
              ),
            if (order.status.toLowerCase() == 'pending' && productExists) ...[
              SizedBox(width: isTablet ? 12 : 8),
              _buildActionButtons(order, isTablet, localizations),
            ],
          ],
        );
      },
    );
  }

  Widget _buildActionButtons(OrderModel order, bool isTablet, S localizations) {
    return Wrap(
      spacing: isTablet ? 8 : 4,
      children: [
        _buildActionButton(
          icon: Icons.check,
          label: localizations.accept,
          color: Colors.green,
          onPressed: () => _updateOrderStatus(order.id, 'accepted', localizations.orderAccepted),
          isTablet: isTablet,
        ),
        _buildActionButton(
          icon: Icons.close,
          label: localizations.refuse,
          color: Colors.red,
          onPressed: () => _updateOrderStatus(order.id, 'refused', localizations.orderRefused),
          isTablet: isTablet,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    required bool isTablet,
  }) {
    if (!isTablet) {
      return InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      );
    }

    return TextButton.icon(
      icon: Icon(icon, color: color, size: 18),
      label: Text(label, style: TextStyle(color: color)),
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: const Size(0, 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Map<String, dynamic> _getStatusConfig(String status, S localizations) {
    switch (status) {
      case 'pending':
        return {'color': Colors.orange, 'text': localizations.pending};
      case 'accepted':
        return {'color': Colors.green, 'text': localizations.accepted};
      case 'refused':
        return {'color': Colors.red, 'text': localizations.refused};
      case 'completed':
        return {'color': Colors.blue, 'text': localizations.completed};
      default:
        return {'color': Colors.grey, 'text': localizations.unknown};
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final localizations = S.of(context)!;
    try {
      final Uri telUri = Uri(scheme: 'tel', path: phoneNumber);
      if (await canLaunchUrl(telUri)) {
        await launchUrl(telUri);
      } else {
        _showSnackBar(localizations.cannotOpenDialer);
      }
    } catch (e) {
      _showSnackBar(localizations.errorMakingCall);
    }
  }

  Future<void> _updateOrderStatus(String orderId, String status, String message) async {
    final localizations = S.of(context)!;
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).update({'status': status});
      _showSnackBar(message);
    } catch (e) {
      _showSnackBar(localizations.errorUpdatingOrder);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade600,
      ),
    );
  }
}
