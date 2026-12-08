import 'package:djaj/BarNavigation/BuyerDetailsView.dart';
import 'package:djaj/models/buyer_farmer_model.dart';
import 'package:djaj/view_models/Buyer_stataus_View_Model.dart';
import 'package:djaj/widgets/buyer_card_tous.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BuyerListView extends StatefulWidget {
  final String farmId;
  final String? farmName; // اختياري لعرض اسم المزرعة في التطبيق

  const BuyerListView({
    Key? key,
    required this.farmId,
    this.farmName,
  }) : super(key: key);

  @override
  _BuyerListViewState createState() => _BuyerListViewState();
}

class _BuyerListViewState extends State<BuyerListView> {
  late BuyerViewModel _viewModel;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel = Provider.of<BuyerViewModel>(context, listen: true);
      _viewModel.initialize(widget.farmId);
      _viewModel.listenToBuyers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: Consumer<BuyerViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.buyers.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.blue,
                strokeWidth: 2,
              ),
            );
          }

          if (viewModel.state == BuyerViewState.error) {
            return _buildErrorWidget(viewModel);
          }

          return RefreshIndicator(
            onRefresh: viewModel.refresh,
            color: Colors.blue,
            child: Column(
              children: [
                // معلومات المزرعة (اختياري)
                // if (widget.farmName != null)
                //   Container(
                //     width: double.infinity,
                //     margin: const EdgeInsets.all(16),
                //     padding: const EdgeInsets.all(16),
                //     decoration: BoxDecoration(
                //       color: Colors.blue[50],
                //       borderRadius: BorderRadius.circular(12),
                //       border: Border.all(color: Colors.blue[200]!),
                //     ),
                //     // child: Column(
                //     //   crossAxisAlignment: CrossAxisAlignment.start,
                //     //   children: [
                //     //     Text(
                //     //       'مزرعة: ${widget.farmName}',
                //     //       style: TextStyle(
                //     //         fontSize: 16,
                //     //         fontWeight: FontWeight.bold,
                //     //         color: Colors.blue[800],
                //     //       ),
                //     //     ),
                //     //   ],
                //     // ),
                //   ),

                // Barre de recherche
                SearchBarWidget(
                  controller: _searchController,
                  onChanged: viewModel.searchBuyers,
                  onClear: () {
                    _searchController.clear();
                    viewModel.clearSearch();
                  },
                ),

                // En-tête des statistiques
                BuyerStatsHeader(stats: viewModel.globalStats),

                // Liste des acheteurs
                Expanded(
                  child: viewModel.filteredBuyers.isEmpty
                      ? _buildEmptyState(viewModel)
                      : _buildBuyersList(viewModel),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddBuyerDialog,
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('إضافة مشتري'),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'قائمة المشترين',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.white,
      foregroundColor: Colors.grey[800],
      elevation: 0.5,
      actions: [
        Consumer<BuyerViewModel>(
          builder: (context, viewModel, child) {
            return PopupMenuButton<String>(
              icon: const Icon(Icons.sort),
              onSelected: (value) => _handleSort(value, viewModel),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'name_asc',
                  child: Row(
                    children: [
                      Icon(Icons.sort_by_alpha),
                      SizedBox(width: 8),
                      Text('الاسم (أ-ي)'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'name_desc',
                  child: Row(
                    children: [
                      Icon(Icons.sort_by_alpha),
                      SizedBox(width: 8),
                      Text('الاسم (ي-أ)'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'weight_desc',
                  child: Row(
                    children: [
                      Icon(Icons.scale),
                      SizedBox(width: 8),
                      Text('الوزن الأكبر'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'chickens_desc',
                  child: Row(
                    children: [
                      Text('🐔'),
                      SizedBox(width: 8),
                      Text('العدد الأكبر'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'recent',
                  child: Row(
                    children: [
                      Icon(Icons.access_time),
                      SizedBox(width: 8),
                      Text('الأحدث'),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildErrorWidget(BuyerViewModel viewModel) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          Text(
            'حدث خطأ',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.red[600],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              viewModel.errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              viewModel.clearError();
              viewModel.refresh();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuyerViewModel viewModel) {
    if (viewModel.searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد نتائج',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'لم يتم العثور على مشترين يطابقون البحث',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                _searchController.clear();
                viewModel.clearSearch();
              },
              icon: const Icon(Icons.clear),
              label: const Text('مسح البحث'),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'لا يوجد مشتروون بعد',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ابدأ بإضافة مشتري جديد',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddBuyerDialog,
            icon: const Icon(Icons.person_add),
            label: const Text('إضافة مشتري'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuyersList(BuyerViewModel viewModel) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      itemCount: viewModel.filteredBuyers.length,
      itemBuilder: (context, index) {
        final buyer = viewModel.filteredBuyers[index];
        return BuyerCard(
          buyer: buyer,
          onTap: () => _navigateToBuyerDetails(buyer),
          onDelete: () => _confirmDeleteBuyer(buyer, viewModel),
        );
      },
    );
  }

  void _handleSort(String value, BuyerViewModel viewModel) {
    switch (value) {
      case 'name_asc':
        viewModel.sortBuyers(sortBy: 'name', ascending: true);
        break;
      case 'name_desc':
        viewModel.sortBuyers(sortBy: 'name', ascending: false);
        break;
      case 'weight_desc':
        viewModel.sortBuyers(sortBy: 'totalWeight', ascending: false);
        break;
      case 'chickens_desc':
        viewModel.sortBuyers(sortBy: 'totalChickens', ascending: false);
        break;
      case 'recent':
        viewModel.sortBuyers(sortBy: 'createdAt', ascending: false);
        break;
    }
  }

  void _showAddBuyerDialog() {
    showDialog(
      context: context,
      builder: (context) => AddBuyerDialog(
        onBuyerAdded: (name, phone) async {
          final viewModel = Provider.of<BuyerViewModel>(context, listen: false);
          final success = await viewModel.addBuyer(name: name, phone: phone);
          
          if (success) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم إضافة المشتري بنجاح! ✅'),
                  backgroundColor: Colors.green,
                ),
              );
            }
            return true;
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('خطأ: ${viewModel.errorMessage}'),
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

  void _navigateToBuyerDetails(Buyer buyer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BuyerDetailsView(
          buyer: buyer,
          farmId: widget.farmId,
        ),
      ),
    );
  }

  void _confirmDeleteBuyer(Buyer buyer, BuyerViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف ${buyer.name}؟'),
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
              
              final success = await viewModel.deleteBuyer(buyer.id);
              
              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم حذف المشتري بنجاح ✅'),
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
}