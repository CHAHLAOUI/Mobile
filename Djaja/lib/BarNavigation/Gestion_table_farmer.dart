import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:djaj/BarNavigation/BuyersListPage.dart';
import 'package:djaj/BarNavigation/_AddRecordDialog.dart';
import 'package:djaj/BarNavigation/firebase_serv.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:djaj/generated/l10n.dart'; // Add this for S class
import '../../models/farm_model.dart';
import '../../models/day_record.dart';
import '../../services/firebase_service.dart';

class FarmDetailsScreen extends StatefulWidget {
  final Farm farm;

  const FarmDetailsScreen({Key? key, required this.farm}) : super(key: key);

  @override
  _FarmDetailsScreenState createState() => _FarmDetailsScreenState();
}

class _FarmDetailsScreenState extends State<FarmDetailsScreen> {
  List<DayRecord> dayRecords = [];
  late Farm _currentFarm;
  DateTime selectedMonth = DateTime.now();
  bool isLoading = true;


  String formatMonthArabicWithLatinNumbers(DateTime date) {

  String monthArabic = DateFormat.MMMM().format(date);

  // Année en chiffres latins (français)
  String yearLatin = DateFormat.y('fr').format(date);

  return "$monthArabic $yearLatin";
}

  @override
  void initState() {
    super.initState();
    _currentFarm = widget.farm;

    print('IIIIIIIIIIIIIIID de la ferme: ${_currentFarm.id}');

    _loadDayRecordsForMonth();
  }

  Future<void> _loadDayRecordsForMonth() async {
    setState(() {
      isLoading = true;
    });

    try {
      final startDate = DateTime(selectedMonth.year, selectedMonth.month, 1);

      final endDate = (selectedMonth.month < 12)
          ? DateTime(selectedMonth.year, selectedMonth.month + 1, 1)
          : DateTime(selectedMonth.year + 1, 1, 1);

      final records = await FirebaseService.getDayRecords(
        _currentFarm.id,
        startDate: startDate,
        endDate: endDate,
      );

      setState(() {
        dayRecords = records;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      final s = S.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${s.loadingDataError}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
        appBar: AppBar(
    title: Text(s.farmDetails),
    backgroundColor: Colors.white,
    foregroundColor: Colors.grey[800],
    elevation: 0,
    actions: [
IconButton(
  icon: Icon(Icons.people_outline),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BuyerListView(
          farmId: _currentFarm.id,      // معرف المزرعة الحالي
          // dayRecordId: '', // ضع معرف اليوم هنا إذا كان متاحاً، أو اتركه فارغاً
          farmName: _currentFarm.farmName,  // اسم المزرعة الحالي
        ),
      ),
    );
  },
)
    ],
  ),
      // appBar: AppBar(
      //   title: Text(s.farmDetails),
      //   backgroundColor: Colors.white,
      //   foregroundColor: Colors.grey[800],
      //   elevation: 0,
      // ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(
              color: Colors.green,
               strokeWidth: 2,
            ))
          : Column(
              children: [
                _buildFarmHeader(),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: dayRecords.isEmpty
                        ? _buildEmptyState()
                        : SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: _buildDataTable(),
                            ),
                          ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(16),
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _addNewRecord,
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(
                      s.addNewRecord,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

Widget _buildFarmHeader() {
  final s = S.of(context);
  final stats = _calculateStats();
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.agriculture,
                color: Colors.green.shade700,
                size: isSmallScreen ? 20 : 28,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentFarm.farmName,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 18 : 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    formatMonthArabicWithLatinNumbers(selectedMonth),
                    style: TextStyle(
                      fontSize: isSmallScreen ? 12 : 14,
                      color: Colors.grey[600],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildStatCell(s.totalChickens, '${stats['totalChickens']}',
                  Icons.group, Colors.blue, isSmallScreen),
              _buildStatCell(s.liveChickens, '${stats['liveChickens']}',
                  Icons.pets, Colors.green, isSmallScreen),
              _buildStatCell(s.mortality, '${stats['totalDead']}', Icons.warning,
                  Colors.red, isSmallScreen),
              _buildStatCell(s.feed, '${stats['totalFood'].toStringAsFixed(1)} ${s.kg}',
                  Icons.restaurant, Colors.orange, isSmallScreen),
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _buildStatCell(
    String label, String value, IconData icon, Color color, bool isSmallScreen) {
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

  Widget _buildEmptyState() {
    final s = S.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.info_outline, color: Colors.grey, size: 48),
          const SizedBox(height: 12),
          Text(
            s.noRecordsThisMonth,
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

void _editRecord(DayRecord record) {
  showDialog(
    context: context,
    builder: (context) => AddRecordDialog(
      farmId: _currentFarm.id,
      recordToEdit: record,
      onSaved: () {
        _loadDayRecordsForMonth();
      },
    ),

  );
}

Widget _buildDataTable() {
  final s = S.of(context);
  return DataTable(
    headingRowColor: WidgetStateProperty.all(const Color.fromARGB(255, 111, 191, 223)),
    columns: [
      DataColumn(
          label: Text(s.date, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataColumn(
          label: Text(s.age, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataColumn(
          label: Text(s.feedKg, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataColumn(
          label: Text(s.mortalityCount, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataColumn(
          label: Text(s.medicine, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataColumn(
          label: Text(s.notes, style: const TextStyle(fontWeight: FontWeight.bold))),
      DataColumn(
          label: Text(s.actions, style: const TextStyle(fontWeight: FontWeight.bold))),
    ],
    rows: dayRecords.map((record) {
      return DataRow(cells: [
        DataCell(Text(DateFormat('yyyy - MM - dd', 'en').format(record.date))),
        DataCell(Text('${record.age ?? 0}')),
        DataCell(Text('${record.foodKg ?? 0.0}')),
        DataCell(Text('${record.dead ?? 0}')),
        DataCell(Text(record.medicine)),
        DataCell(Text(record.notes)),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                onPressed: () => _editRecord(record),
                tooltip: s.edit,
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => _deleteRecord(record),
                tooltip: s.delete,
              ),
            ],
          ),
        ),
      ]);
    }).toList(),
  );
}

  Map<String, dynamic> _calculateStats() {
    double monthlyFood = dayRecords.fold(0.0, (sum, record) => sum + (record.foodKg ?? 0.0));
    int monthlyDeaths = dayRecords.fold(0, (sum, record) => sum + (record.dead ?? 0));

    int currentLiveChickens = (_currentFarm.nombrePoulet ?? 0) - monthlyDeaths;
    if (currentLiveChickens < 0) currentLiveChickens = 0;

    int totalChickensStart = (_currentFarm.nombrePoulet ?? 0) + (_currentFarm.nombrePouletMort ?? 0);

    return {
      'totalFood': monthlyFood,
      'totalDead': monthlyDeaths,
      'liveChickens': currentLiveChickens,
      'totalChickens': totalChickensStart,
    };
  }

  void _addNewRecord() {
    showDialog(
      context: context,
      builder: (context) => AddRecordDialog(
        farmId: _currentFarm.id,
        onSaved: () {
          _loadDayRecordsForMonth();
        },
      ),
    );
  }

  void _deleteRecord(DayRecord record) {
    final s = S.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.confirmDelete),
        content: Text(s.confirmDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () async {
              try {
                await FirebaseService.deleteDayRecord(record.farmId, record.id);
                Navigator.pop(context);
                _loadDayRecordsForMonth();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${s.deleteRecordError}: ${e.toString()}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(s.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

