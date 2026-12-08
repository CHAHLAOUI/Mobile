import 'package:djaj/models/buyer_farmer_model.dart';
import 'package:djaj/view_models/Buyer_stataus_View_Model.dart';
import 'package:djaj/widgets/buyer_card_tous.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BuyerDetailsView extends StatefulWidget {
  final Buyer buyer;
  final String farmId;

  const BuyerDetailsView({
    Key? key,
    required this.buyer,
    required this.farmId,
  }) : super(key: key);

  @override
  _BuyerDetailsViewState createState() => _BuyerDetailsViewState();
}

class _BuyerDetailsViewState extends State<BuyerDetailsView> {
  late BuyerViewModel _viewModel;
  Buyer? _currentBuyer;

  @override
  void initState() {
    super.initState();
    _currentBuyer = widget.buyer;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel = Provider.of<BuyerViewModel>(context, listen: false);
      // Initialize the ViewModel with farm ID if not already set
      if (_viewModel.farmId != widget.farmId) {
        _viewModel.setFarmId(widget.farmId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: Consumer<BuyerViewModel>(
        builder: (context, viewModel, child) {
          // Get the updated buyer data
          _currentBuyer = viewModel.getBuyerById(widget.buyer.id) ?? widget.buyer;
          
          return Column(
            children: [
              // En-tête avec informations du client
              BuyerInfoHeader(buyer: _currentBuyer!),
              
              // Table des achats
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تفاصيل المشتريات 📊',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _showAddPurchaseDialog,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('إضافة'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[600],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      Expanded(
                        child: _currentBuyer!.purchases.isEmpty
                            ? _buildEmptyPurchases()
                            : PurchasesDataTable(
                                purchases: _currentBuyer!.purchases,
                                onDeletePurchase: (purchaseId) =>
                                    _confirmDeletePurchase(purchaseId, viewModel),
                                onEditPurchase: (purchase) =>
                                    _showEditPurchaseDialog(purchase),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(_currentBuyer?.name ?? 'تفاصيل المشتري'),
      backgroundColor: Colors.white,
      foregroundColor: Colors.grey[800],
      elevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.add_shopping_cart),
          tooltip: 'إضافة مشترى',
          onPressed: _showAddPurchaseDialog,
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          tooltip: 'تعديل بيانات المشتري',
          onPressed: _showEditBuyerDialog,
        ),
        if (_currentBuyer?.phone.isNotEmpty == true)
          IconButton(
            icon: const Icon(Icons.call),
            tooltip: 'اتصال',
            onPressed: _makePhoneCall,
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildEmptyPurchases() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد مشتريات بعد',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ابدأ بإضافة مشترى جديد',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddPurchaseDialog,
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('إضافة مشترى'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddPurchaseDialog() {
    showDialog(
      context: context,
      builder: (context) => AddPurchaseDialog(
        onPurchaseAdded: (weight, chickenCount, [pricePerKg = 0.0, notes = '']) async {
          final success = await _viewModel.addPurchase(
            buyerId: _currentBuyer!.id,
            weight: weight,
            chickenCount: chickenCount,
          );

          if (success) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم إضافة المشترى بنجاح! ✅'),
                  backgroundColor: Colors.green,
                ),
              );
            }
            return true;
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('خطأ: ${_viewModel.errorMessage}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return false;
          }
        },
      ),
    );
  }

  void _showEditPurchaseDialog(Purchase purchase) {
    showDialog(
      context: context,
      builder: (context) => AddPurchaseDialog(
        purchase: purchase,
        onPurchaseAdded: (weight, chickenCount) async {
          final updatedPurchase = purchase.copyWith(
            weight: weight,
            chickenCount: chickenCount,
          );

          final success = await _viewModel.updatePurchase(
            buyerId: _currentBuyer!.id,
            purchase: updatedPurchase,
          );

          if (success) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم تحديث المشترى بنجاح! ✅'),
                  backgroundColor: Colors.blue,
                ),
              );
            }
            return true;
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('خطأ: ${_viewModel.errorMessage}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return false;
          }
        },
      ),
    );
  }

  void _confirmDeletePurchase(String purchaseId, BuyerViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف ⚠️'),
        content: const Text('هل أنت متأكد من حذف هذا المشترى؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);

              final success = await viewModel.removePurchase(
                buyerId: _currentBuyer!.id,
                purchaseId: purchaseId,
              );

              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم حذف المشترى بنجاح ✅'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('خطأ: ${viewModel.errorMessage}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showEditBuyerDialog() {
    final nameController = TextEditingController(text: _currentBuyer?.name);
    final phoneController = TextEditingController(text: _currentBuyer?.phone);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'تعديل بيانات المشتري 📝',
          style: TextStyle(color: Colors.blue[800]),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم المشتري',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                final updatedBuyer = _currentBuyer!.copyWith(
                  name: name,
                  phone: phoneController.text.trim(),
                );

                final success = await _viewModel.updateBuyer(updatedBuyer);
                
                Navigator.pop(context);

                if (mounted) {
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم تحديث بيانات المشتري بنجاح! ✅'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('خطأ: ${_viewModel.errorMessage}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('تحديث'),
          ),
        ],
      ),
    );
  }

  void _makePhoneCall() {
    // Implementation for phone call functionality
    // You can use url_launcher package for this
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('الاتصال بـ ${_currentBuyer?.phone}'),
        action: SnackBarAction(
          label: 'إغلاق',
          onPressed: () {},
        ),
      ),
    );
  }
}