import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:djaj/models/poultry_item_model.dart';
import 'package:djaj/view_models/user_view_model.dart';
import 'package:djaj/models/order_model.dart';

class PoultryItemDetailScreen extends StatefulWidget {
  final PoultryItemModel item;

  const PoultryItemDetailScreen({Key? key, required this.item}) : super(key: key);

  @override
  State<PoultryItemDetailScreen> createState() => _PoultryItemDetailScreenState();
}

class _PoultryItemDetailScreenState extends State<PoultryItemDetailScreen> {
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();

    if (widget.item.latitude != null && widget.item.longitude != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('farm_location'),
          position: LatLng(widget.item.latitude!, widget.item.longitude!),
          infoWindow: InfoWindow(
            title: widget.item.farmName ?? 'Ferme',
            snippet: widget.item.ville,
          ),
        ),
      );
    }
  }

void _deleteItem() async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('تأكيد الحذف'),
      content: const Text('هل أنت متأكد من حذف هذا المقال؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('حذف'),
        ),
      ],
    ),
  );

  if (confirm == true) {
    try {
      // Suppression réelle de l'article depuis Firestore
      // await FirebaseFirestore.instance
      //     .collection('articles')
      //     .doc(widget.item.itemId)
      //     .delete();
      await FirebaseFirestore.instance
      .collection('articles')
      .doc(widget.item.id)   // 👈 استعمل id هنا
      .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ تم حذف المقال بنجاح')),
      );

      Navigator.pop(context); // Revenir à l'écran précédent
    } catch (e) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('خطأ'),
          content: Text('حدث خطأ أثناء الحذف: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('موافق'),
            ),
          ],
        ),
      );
    }
  }
}




@override
Widget build(BuildContext context) {
    final currentUser = Provider.of<UserViewModel>(context).currentUser;
    print("🛒 New  New  New  New  New  New  New  New order created: ${currentUser?.fcmToken}");

    final bool isCreator = currentUser != null && currentUser.id == widget.item.farmerId;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "تفاصيل المقال",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
                width: double.infinity,
                height: 300,  
                color: const Color(0xFFF3F3F3),
                child: Image.network(
                widget.item.imageUrl ?? '',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                  );
                },
              )

            ),

            // Container(
            //   width: double.infinity,
            //   height: 200,
            //   color: Colors.grey[200],
            //   child: Image.asset('assets/images/chicken.png', fit: BoxFit.contain),
            // ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🐓 Infos courtes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _infoTag(Icons.social_distance, "${widget.item.distance} كم"),
                      _infoTagImage("assets/images/scale.png", "${widget.item.stock} / 100 كغ"),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 🏡 Infos fermier
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.item.farmName?.isNotEmpty == true)
                            _iconText(Icons.home_work, widget.item.farmName!),
                          _iconText(Icons.location_on, widget.item.ville),
                          _iconText(Icons.inventory_2, "المخزون: ${widget.item.stock} كغ"),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 📄 Description
                  const Text("الوصف", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Text(
                      widget.item.description?.isNotEmpty == true
                          ? widget.item.description!
                          : 'لا يوجد وصف.',
                      style: const TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // 🧑‍🌾 Boutons
                  if (currentUser != null)
                    if (currentUser.isBuyer)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.send),
                          label: const Text('طلب شراء'),
                          onPressed: () async {
                            try {
                              // final order = OrderModel(
                              //   id: '',
                              //   articleId: widget.item.id,
                              //   buyerId: currentUser.id,
                              //   farmerId: widget.item.farmerId ?? '',
                              //   createdAt: DateTime.now(),
                              //   status: 'pending',
                              // );
                                final order = OrderModel(
                                  id: '',
                                  articleId: widget.item.id,   // 👈 حتى هنا نفس الـ id
                                  buyerId: currentUser.id,
                                  farmerId: widget.item.farmerId ?? '',
                                  createdAt: DateTime.now(),
                                  status: 'pending',
                                );
                                
                              


                              await FirebaseFirestore.instance
                                  .collection('orders')
                                  .add(order.toFirestore());

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✅ تم إرسال الطلب'),
                                  backgroundColor: Colors.green, // ✅ خلفية خضراء
                                  behavior: SnackBarBehavior.floating, // اختياري لجعلها عائمة
                                ),
                              );

                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('❌ خطأ: $e')),
                              );
                            }
                          },
                        ),
                      )
                    else if (isCreator)
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('رجوع'),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.delete),
                              label: const Text('حذف المقال'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: _deleteItem,
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('رجوع'),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconText(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.teal),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }

  Widget _infoTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.teal[400],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _infoTagImage(String asset, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.teal[400],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Image.asset(asset, width: 18, height: 18),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}



