
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:djaj/BarNavigation/AddClientDialog.dart';
import 'package:djaj/BarNavigation/Geston_Table_buyer.dart';
import 'package:djaj/models/client_data.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
// import '../models/client_data.dart' hide ClientData;
import '../view_models/client_list_viewmodel.dart';

class ClientListPage extends StatefulWidget {
  const ClientListPage({super.key});

  @override
  _ClientListPageState createState() => _ClientListPageState();
}

class _ClientListPageState extends State<ClientListPage> {
  final TextEditingController _searchController = TextEditingController();
  late ClientListViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = Provider.of<ClientListViewModel>(context, listen: false);
    _initializeApp();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _initializeApp() async {
    await _viewModel.initializeData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // appBar: AppBar(
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   title: const Text(
      //     'إدارة العملاء',
      //     style: TextStyle(
      //       color: Colors.black,
      //       fontWeight: FontWeight.w600,
      //       fontSize: 18,
      //     ),
      //   ),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.refresh, color: Colors.green),
      //       onPressed: () => _viewModel.loadClients(),
      //       tooltip: 'تحديث القائمة',
      //     ),
      //   ],
      // ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Consumer<ClientListViewModel>(
          builder: (context, viewModel, child) {
            return Column(
              children: [
                _buildSearchSection(viewModel),
                _buildStatsSection(viewModel),
                Expanded(
                  child: _buildClientsList(viewModel),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        onPressed: _addNewClient,
        tooltip: 'إضافة عميل جديد',
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildSearchSection(ClientListViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        onChanged: viewModel.searchClients,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          hintText: "البحث عن عميل...",
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear, color: Colors.grey),
            onPressed: () {
              _searchController.clear();
              viewModel.clearSearch();
            },
          ),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.green, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection(ClientListViewModel viewModel) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'إجمالي الطلبات',
              viewModel.totalOrders.toString(),
              Icons.shopping_cart,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'إجمالي العملاء',
              viewModel.totalClients.toString(),
              Icons.group,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 8,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildClientsList(ClientListViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.green),
            SizedBox(height: 16),
            Text('جاري تحميل العملاء من ...'),
          ],
        ),
      );
    }

    if (viewModel.filteredClients.isEmpty && viewModel.allClients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'لا توجد عملاء في قاعدة البيانات',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ابدأ بإضافة عملاء جدد',
              style: TextStyle(color: Colors.grey[500]),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _addNewClient,
              icon: const Icon(Icons.person_add),
              label: const Text('إضافة أول عميل'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await viewModel.loadClients();
      },
      color: Colors.green,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: viewModel.filteredClients.length,
        itemBuilder: (context, index) {
          final client = viewModel.filteredClients[index];
          return _buildClientCard(client, index, viewModel);
        },
      ),
    );
  }



Widget _buildClientCard(ClientData client, int index, ClientListViewModel viewModel) {
return Card(
  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  elevation: 4,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  child: InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => _navigateToClientTable(client),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Index Box
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF33E4EB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade400, width: 1),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Profile Image / Icon
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.green.shade100,
            child: const Icon(Icons.person, size: 30, color: Colors.green),
          ),
          const SizedBox(width: 16),

          // Client Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.green),
                    const SizedBox(width: 4),
                    Text(
                      client.city,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final Uri phoneUri = Uri(scheme: 'tel', path: client.phone);
                        if (await canLaunchUrl(phoneUri)) {
                          await launchUrl(phoneUri);
                        } else {
                          print("ما قدرناش نفتح تطبيق الاتصال");
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const FaIcon(
                          FontAwesomeIcons.phone,
                          size: 12,
                          color: Colors.green,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      client.phone,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Popup Menu
          PopupMenuButton<String>(
            onSelected: (value) => _handleClientAction(value, client, viewModel),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'view',
                child: Row(
                  children: [
                    Icon(Icons.visibility, size: 18),
                    SizedBox(width: 8),
                    Text('عرض'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('تعديل'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red, size: 18),
                    SizedBox(width: 8),
                    Text('حذف'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ),
);

}





























































  // Widget _buildClientCard(ClientData client, int index, ClientListViewModel viewModel) {
  //   return Card(
  //     margin: const EdgeInsets.only(bottom: 12),
  //     elevation: 2,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(12),
  //     ),
  //     child: InkWell(
  //       borderRadius: BorderRadius.circular(12),
  //       onTap: () => _navigateToClientTable(client),
  //       child: Padding(
  //         padding: const EdgeInsets.all(16),
  //         child: Row(
  //           children: [
  //             Container(
  //               width: 30,
  //               height: 30,
  //               decoration: BoxDecoration(
  //                 color: const Color.fromARGB(255, 51, 228, 235),
  //                 borderRadius: BorderRadius.circular(15),
  //                 border: Border.all(color: Colors.green.shade300),
  //               ),
  //               child: Center(
  //                 child: Text(
  //                   '${index + 1}',
  //                   style: const TextStyle(
  //                     color: Colors.black,
  //                     fontWeight: FontWeight.bold,
  //                     fontSize: 12,
  //                   ),
  //                 ),
  //               ),
  //             ),
              
  //             const SizedBox(width: 12),
              
  //             Container(
  //               width: 60,
  //               height: 60,
  //               decoration: BoxDecoration(
  //                 shape: BoxShape.circle,
  //                 color: Colors.grey[300],
  //                 border: Border.all(color: Colors.green, width: 3),
  //               ),
  //               child: const Icon(Icons.person, size: 30, color: Colors.grey),
  //             ),
              
  //             const SizedBox(width: 16),
              
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     client.name,
  //                     style: const TextStyle(
  //                       fontWeight: FontWeight.bold,
  //                       fontSize: 16,
  //                       color: Colors.black87,
  //                     ),
  //                   ),
  //                   const SizedBox(height: 4),
                    
  //                   Row(
  //                     children: [
  //                       const Icon(Icons.location_on, size: 14, color: Color.fromARGB(255, 18, 189, 12)),
  //                       const SizedBox(width: 4),
  //                       Text(
  //                         client.city,
  //                         style: TextStyle(
  //                           color: Colors.grey[600],
  //                           fontSize: 14,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
                    
  //                   const SizedBox(height: 4),
                    
  //                   Row(
  //                     children: [
  //                       const Icon(Icons.phone, size: 14, color: Color.fromARGB(255, 69, 194, 12)),
  //                       const SizedBox(width: 4),
  //                       Text(
  //                         client.phone,
  //                         style: TextStyle(
  //                           color: Colors.grey[600],
  //                           fontSize: 14,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
              
  //             PopupMenuButton<String>(
  //               onSelected: (value) => _handleClientAction(value, client, viewModel),
  //               itemBuilder: (context) => [
  //                 const PopupMenuItem(
  //                   value: 'view',
  //                   child: Row(
  //                     children: [
  //                       Icon(Icons.visibility, size: 18),
  //                       SizedBox(width: 8),
  //                       Text('عرض الجدول'),
  //                     ],
  //                   ),
  //                 ),
  //                 const PopupMenuItem(
  //                   value: 'edit',
  //                   child: Row(
  //                     children: [
  //                       Icon(Icons.edit, size: 18),
  //                       SizedBox(width: 8),
  //                       Text('تعديل'),
  //                     ],
  //                   ),
  //                 ),
  //                 const PopupMenuItem(
  //                   value: 'delete',
  //                   child: Row(
  //                     children: [
  //                       Icon(Icons.delete, color: Colors.red, size: 18),
  //                       SizedBox(width: 8),
  //                       Text('حذف'),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  void _handleClientAction(String action, ClientData client, ClientListViewModel viewModel) {
    switch (action) {
      case 'view':
        _navigateToClientTable(client);
        break;
      case 'edit':
        _editClient(client, viewModel);
        break;
      case 'delete':
        _deleteClient(client, viewModel);
        break;
    }
  }
  
void _navigateToClientTable(ClientData client) {
  // 👇 هنا كتطبع جميع المعلومات ديال client في console
  print('Client Info:');
  print('ID: ${client.id}');
  print('Name: ${client.name}');
  print('Phone: ${client.phone}');
  print('City: ${client.city}');
  print('Created At: ${client.createdAt}');
  print('Updated At: ${client.updatedAt}');
  print('Total Orders: ${client.totalOrders}');
  print('Last Visit: ${client.lastVisit}');

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ArabicTablePage(client: client as ClientData?),
    ),
  );
}

  // void _navigateToClientTable(ClientData client) {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
        
  //       builder: (context) => ArabicTablePage(client: client),
  //     ),
  //   );
  // }

  // Fixed _addNewClient method - using AddClientDialog instead of AddFarmDialog
  void _addNewClient() async {
    final result = await showDialog<ClientData>(
      context: context,
      builder: (context) => const AddClientDialog(),
    );

    if (result != null) {
      final success = await _viewModel.addClient(result);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة العميل بنجاح'),
            backgroundColor: Colors.green,
          ),
        );

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_viewModel.errorMessage ?? 'خطأ في إضافة العميل'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _editClient(ClientData client, ClientListViewModel viewModel) async {
    final result = await showDialog<ClientData>(
      context: context,
      builder: (context) => AddClientDialog(client: client),
    );

    if (result != null) {
      final success = await viewModel.updateClient(result);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديث العميل بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.errorMessage ?? 'خطأ في تحديث العميل'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

void _deleteClient(ClientData client, ClientListViewModel viewModel) {
  final scaffoldContext = context; // 👈 حفظ السياق المرتبط بـ Scaffold

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('تأكيد الحذف'),
      content: Text('هل تريد حذف العميل "${client.name}"؟\nسيتم حذف جميع البيانات المرتبطة به.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context); // إغلاق الحوار أولًا
            final success = await viewModel.deleteClient(client.id);
            
            if (!scaffoldContext.mounted) return; // ✅ تأكد أن السياق لا يزال صالحًا
            
            ScaffoldMessenger.of(scaffoldContext).showSnackBar(
              SnackBar(
                content: Text(success
                    ? 'تم حذف العميل بنجاح'
                    : viewModel.errorMessage ?? 'خطأ في حذف العميل'),
                backgroundColor: success ? Colors.green : Colors.red,
              ),
            );
          },
          child: const Text('حذف'),
        ),
      ],
    ),
  );
}

}
