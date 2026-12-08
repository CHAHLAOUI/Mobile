import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:djaj/BarNavigation/Gestion_table_farmer.dart';
import 'package:djaj/view_models/FarmsViewModel.dart'; 
import 'package:djaj/BarNavigation/add_farm_.dart';
import 'package:djaj/generated/l10n.dart';
import 'package:djaj/models/farm_model.dart';
 // Import the ViewModel

class FarmsListScreen extends StatefulWidget {
  const FarmsListScreen({super.key});

  @override
  State<FarmsListScreen> createState() => _FarmsListScreenState();
}

class _FarmsListScreenState extends State<FarmsListScreen> {
  @override
  void initState() {
    super.initState();
    // Load data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FarmsViewModel>().loadFarmsAndFarmers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Consumer<FarmsViewModel>(
        builder: (context, viewModel, child) {
          // Show error if exists
          if (viewModel.errorMessage != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showErrorSnackBar(context, viewModel.errorMessage!);
              viewModel.clearError();
            });
          }

          return Column(
            children: [
              _buildGlobalHeader(viewModel),
              const SizedBox(height: 8),
              
              // Filter buttons
              _buildFilterButtons(viewModel),
              const SizedBox(height: 8),
              
              Expanded(
                child: _buildBody(viewModel),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildBody(FarmsViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Colors.green,
              strokeWidth: 2,
            ),
            SizedBox(height: 16),
            Text(
              'Loading farms...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (viewModel.filteredFarms.isEmpty) {
      final l10n = S.of(context);
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.agriculture_outlined, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              l10n.no_farms,
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => viewModel.loadFarmsAndFarmers(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.filteredFarms.length,
        itemBuilder: (context, index) => _buildFarmCard(
          viewModel.filteredFarms[index],
          viewModel,
        ),
      ),
    );
  }

  Widget _buildFilterButtons(FarmsViewModel viewModel) {
    final l10n = S.of(context);
    
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip(FarmFilter.all, 'الكل / Tous', viewModel),
          const SizedBox(width: 8),
          _buildFilterChip(FarmFilter.active, l10n.active, viewModel),
          const SizedBox(width: 8),
          _buildFilterChip(FarmFilter.inactive, l10n.inactive, viewModel),
          const SizedBox(width: 8),
          _buildFilterChip(FarmFilter.closed, l10n.closed, viewModel),
        ],
      ),
    );
  }

  Widget _buildFilterChip(FarmFilter filter, String label, FarmsViewModel viewModel) {
    final isSelected = viewModel.selectedFilter == filter;
    
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey[700],
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) => viewModel.setFilter(filter),
      backgroundColor: Colors.grey[200],
      selectedColor: Colors.green,
      checkmarkColor: Colors.white,
    );
  }

  Widget _buildGlobalHeader(FarmsViewModel viewModel) {
    final l10n = S.maybeOf(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isSmallScreen ? 12 : 16,
        horizontal: isSmallScreen ? 12 : 20,
      ),
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 180, 239, 243),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header icon + title + date
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.dashboard,
                    color: Colors.green.shade700,
                    size: isSmallScreen ? 20 : 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.dashboard_title ?? 'Dashboard',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 18 : 22,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${l10n?.global_stats ?? 'Global Stats'} - ${DateFormat.yMMMM().format(DateTime.now())}',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Stats row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildStatCellWithIcon(
                    l10n?.total_chickens ?? 'Total Chickens', 
                    NumberFormat('#,###').format(viewModel.globalStats['totalChickens'] ?? 0), 
                    Icons.group, 
                    Colors.blue, 
                    isSmallScreen
                  ),
                  _buildStatCellWithIcon(
                    l10n?.dead_chickens ?? 'Dead Chickens', 
                    NumberFormat('#,###').format(viewModel.globalStats['totalDeadChickens'] ?? 0), 
                    Icons.warning, 
                    Colors.red, 
                    isSmallScreen
                  ),
                  _buildStatCellWithIcon(
                    l10n?.live_chickens ?? 'Live Chickens', 
                    NumberFormat('#,###').format(viewModel.globalStats['liveChickens'] ?? 0), 
                    Icons.pets, 
                    Colors.green, 
                    isSmallScreen
                  ),
                  _buildStatCellWithIcon(
                    l10n?.feed ?? 'Feed', 
                    '${NumberFormat('#,###').format(viewModel.globalStats['totalFeed']?.toInt() ?? 0)} ${l10n?.kg_unit ?? 'kg'}', 
                    Icons.restaurant, 
                    Colors.orange, 
                    isSmallScreen
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCellWithIcon(String label, String value, IconData icon, Color color, bool isSmallScreen) {
    return Container(
      width: isSmallScreen ? 100 : 120,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: isSmallScreen ? 14 : 16, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 10 : 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isSmallScreen ? 12 : 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFarmCard(Farm farm, FarmsViewModel viewModel) {
    final l10n = S.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _navigateToFarmDetails(farm),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.agriculture,
                      color: Colors.green,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      farm.farmName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _buildStatusBadge(farm.farmStatus),
                  const SizedBox(width: 4),
                  _buildPopupMenu(farm, viewModel),
                ],
              ),
              const SizedBox(height: 8),

              // Location
              Row(
                children: [
                  Icon(Icons.location_on, color: Colors.grey[600], size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      farm.ville,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Chicken count
              Row(
                children: [
                  Icon(Icons.pets, color: Colors.grey[600], size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${NumberFormat('#,###').format(farm.nombrePoulet)} ${l10n.chicken_unit}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              // Supervisors
              if (farm.supervisorIds.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.supervised_user_circle,
                        color: Colors.blueGrey, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        viewModel.getSupervisorNames(farm.supervisorIds),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blueGrey[700],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 8),

              // Created date
              Text(
                '${l10n.created_at}: ${DateFormat('dd/MM/yyyy').format(farm.createdAt)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(FarmStatus status) {
    final l10n = S.of(context);
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case FarmStatus.active:
        color = Colors.green;
        text = l10n.active;
        icon = Icons.check_circle;
        break;
      case FarmStatus.inactive:
        color = Colors.orange;
        text = l10n.inactive;
        icon = Icons.pause_circle;
        break;
      case FarmStatus.closed:
        color = Colors.red;
        text = l10n.closed;
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        text = l10n.unknown;
        icon = Icons.help_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          Icon(icon, color: color, size: 14),
        ],
      ),
    );
  }

  Widget _buildPopupMenu(Farm farm, FarmsViewModel viewModel) {
    final l10n = S.of(context);
    
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.grey),
      onSelected: (value) => _handleMenuAction(value, farm, viewModel),
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: ListTile(
            leading: const Icon(Icons.edit, color: Colors.blue),
            title: Text(l10n.edit),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: Text(l10n.delete),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () => _navigateToAddFarm(),
      backgroundColor: Colors.green,
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  // Navigation and actions
  void _navigateToFarmDetails(Farm farm) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FarmDetailsScreen(farm: farm),
      ),
    );
  }

  void _navigateToAddFarm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddFarmScreen()),
    );
    if (result == true && mounted) {
      context.read<FarmsViewModel>().loadFarmsAndFarmers();
    }
  }

  void _handleMenuAction(String action, Farm farm, FarmsViewModel viewModel) async {
    if (action == 'edit') {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddFarmScreen(farmToEdit: farm),
        ),
      );
      if (result == true && mounted) {
        viewModel.loadFarmsAndFarmers();
      }
    } else if (action == 'delete') {
      _showDeleteConfirmDialog(farm, viewModel);
    }
  }

  void _showDeleteConfirmDialog(Farm farm, FarmsViewModel viewModel) async {
    final l10n = S.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete_confirm),
        content: Text('${l10n.delete_message} "${farm.farmName}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await viewModel.deleteFarm(farm);
      if (success && mounted) {
        _showSuccessSnackBar('${l10n.delete_success} "${farm.farmName}"');
      }
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }
}
