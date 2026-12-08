import 'package:djaj/BarNavigation/generator_PDF.dart';
import 'package:djaj/models/TableEntry.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/client_data.dart';

class ArabicTablePage extends StatefulWidget {
  final ClientData? client;

  const ArabicTablePage({Key? key, this.client}) : super(key: key);

  @override
  _ArabicTablePageState createState() => _ArabicTablePageState();
}

class _ArabicTablePageState extends State<ArabicTablePage> {
  DateTime selectedMonth = DateTime.now();
  List<TableEntry> tableData = [];
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeTableData();
    _loadDataForSelectedMonth();
  }

  // Initialize table data with empty entries for the current month
  void _initializeTableData() {
    int daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
    tableData = List.generate(daysInMonth, (index) => TableEntry(
      day: index + 1,
      month: selectedMonth.month,
      year: selectedMonth.year,
      teen: '0', // Price
      weight: '0', // Weight
      total: '0', // Total (calculated)
      type: '0', // Paid
      diki: '0', // Remaining (calculated)
    ));
  }

  Future<void> _loadDataForSelectedMonth() async {
    if (widget.client == null) return;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      _initializeTableData(); // Re-initialize to ensure correct number of days
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        setState(() {
          errorMessage = 'المستخدم غير مسجل الدخول';
          isLoading = false;
        });
        return;
      }
      print('Loading.......... data for user: $userId, client: ${widget.client!.id}, month: ${selectedMonth.month}, year: ${selectedMonth.year}');
      final clientId = widget.client!.id;
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('clients')
          .doc(clientId)
          .collection('tableClients')
          .where('month', isEqualTo: selectedMonth.month)
          .where('year', isEqualTo: selectedMonth.year)
          .get();

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        print('📄📄📄📄 : $data');
        final day = data['day'] as int? ?? 1;
        if (day >= 1 && day <= tableData.length) {
          tableData[day - 1] = TableEntry.fromFirestore(doc);
        }
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'خطأ في تحميل البيانات: $e';
        isLoading = false;
      });
      print('Error loading data: $e');
    }
  }

  Future<bool> _saveDataToFirebase() async {
    if (widget.client == null || tableData.isEmpty) return false;
    setState(() {
      isSaving = true;
      errorMessage = null;
    });
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        setState(() {
          errorMessage = 'المستخدم غير مسجل الدخول';
          isSaving = false;
        });
        return false;
      }
      final clientId = widget.client!.id;
      final batch = FirebaseFirestore.instance.batch();
      for (int i = 0; i < tableData.length; i++) {
        final entry = tableData[i];
        final docRef = FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('clients')
            .doc(clientId)
            .collection('tableClients')
            .doc('${selectedMonth.year}_${selectedMonth.month}_${entry.day}');
        batch.set(docRef, entry.toFirestore());
      }
      await batch.commit();
      setState(() {
        isSaving = false;
      });
      return true;
    } catch (e) {
      setState(() {
        errorMessage = 'خطأ في حفظ البيانات: $e';
        isSaving = false;
      });
      print('Error saving data: $e');
      return false;
    }
  }

  Map<String, double> get monthlyTotals {
    if (tableData.isEmpty) {
      return {
        'weight': 0.0,
        'total': 0.0,
        'paid': 0.0,
        'remaining': 0.0,
      };
    }
    double totalWeight = 0;
    double totalAmount = 0;
    double totalPaid = 0;
    for (var entry in tableData) {
      totalWeight += double.tryParse(entry.weight) ?? 0;
      totalAmount += double.tryParse(entry.total) ?? 0;
      totalPaid += double.tryParse(entry.type) ?? 0;
    }
    return {
      'weight': totalWeight,
      'total': totalAmount,
      'paid': totalPaid,
      'remaining': totalAmount - totalPaid,
    };
  }

  List<DateTime> getDaysInMonth(DateTime month) {
    List<DateTime> days = [];
    int daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    for (int i = 1; i <= daysInMonth; i++) {
      days.add(DateTime(month.year, month.month, i));
    }
    return days;
  }

  String formatDate(DateTime date) {
    List<String> arabicDays = [
      'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'
    ];

    String dayName = arabicDays[date.weekday - 1];
    return '${date.day}\n$dayName';
  }

  Future<void> generateSaveAndSharePdf(BuildContext context) async {
    await EnhancedPdfGenerator.generateComprehensivePdf(
      context: context,
      client: widget.client,
      selectedMonth: selectedMonth,
      tableData: tableData,
      totals: monthlyTotals,
    );
  }

  String getArabicMonthName(DateTime date) {
    List<String> arabicMonths = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return '${arabicMonths[date.month - 1]} ${date.year}';
  }

  // Custom number formatting function without intl package
  String _formatNumberForDisplay(String valueString) {
    double? value = double.tryParse(valueString);
    if (value == null) return valueString;

    // Handle zero case
    if (value == 0) return '0';

    // Check if it's a negative number
    bool isNegative = value < 0;
    double absValue = value.abs();

    String formattedNumber;
    
    // Format based on whether it's an integer or decimal
    if (absValue % 1 == 0) {
      // It's an integer
      formattedNumber = _addThousandsSeparator(absValue.toInt().toString());
    } else {
      // It's a decimal - format to 1 decimal place
      String decimalStr = absValue.toStringAsFixed(1);
      List<String> parts = decimalStr.split('.');
      String integerPart = _addThousandsSeparator(parts[0]);
      formattedNumber = '$integerPart.${parts[1]}';
    }

    // Add negative sign if needed
    return isNegative ? '- $formattedNumber' : formattedNumber;
  }

  // Helper function to add thousands separators (spaces)
  String _addThousandsSeparator(String numberStr) {
    if (numberStr.length <= 3) return numberStr;
    
    String result = '';
    int count = 0;
    
    // Process from right to left
    for (int i = numberStr.length - 1; i >= 0; i--) {
      if (count == 3) {
        result = ' $result';
        count = 0;
      }
      result = numberStr[i] + result;
      count++;
    }
    
    return result;
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive design
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          textDirection: TextDirection.rtl,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                
                  Text(
                    widget.client != null ? '📊 جدول ' : 'جدول البيانات',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: isSmallScreen ? 14 : 16,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  Text(
                    getArabicMonthName(selectedMonth),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: isSmallScreen ? 10 : 12,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.blue),
            onPressed: _showMonthPicker,
            tooltip: 'اختيار الشهر',
          ),
          IconButton(
            icon: const Icon(Icons.download, color: Color.fromARGB(255, 0, 0, 0)),
            onPressed: () => generateSaveAndSharePdf(context),
            tooltip: 'تحميل PDF',
          ),
        ],
      ),



      body: Column(
        textDirection: TextDirection.rtl,
        children: [
          if (widget.client != null) _buildMonthInfoWithTotals(isSmallScreen),
          Expanded(
            child: isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                      color: Colors.green,
                      strokeWidth: 2, 
                    ),
                        SizedBox(height: 16),
                        Text('جاري تحميل البيانات من ...'),
                      ],
                    ),
                  )
                : tableData.isEmpty
                    ? _buildEmptyState()
                    : _buildResponsiveTable(isSmallScreen),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.table_chart_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد بيانات لهذا الشهر',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'اختر شهراً آخر أو ابدأ بإدخال البيانات',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _initializeTableData();
              setState(() {});
            },
            icon: const Icon(Icons.add),
            label: const Text('إنشاء جدول للشهر'),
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

  Widget _buildMonthInfoWithTotals(bool isSmallScreen) {
    Map<String, double> totals = monthlyTotals;
    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 8 : 16,
          vertical: isSmallScreen ? 4 : 8),
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            children: [
              Icon(Icons.calculate, color: Colors.indigo.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                'مجموع الشهر',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade700,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  widget.client!.name,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 48, 63, 159),
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                ),
              ),
              Text(
                '${selectedMonth.day} / ${selectedMonth.month} / ${selectedMonth.year}',

                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 15,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 0, 0, 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            textDirection: TextDirection.rtl,
            children: [
              _buildTotalItem('الوزن', _formatNumberForDisplay(totals['weight']!.toString()), Icons.scale, Colors.blue, isSmallScreen),
              _buildTotalItem('المجموع', _formatNumberForDisplay(totals['total']!.toString()), Icons.attach_money, Colors.green, isSmallScreen),
              _buildTotalItem('دفع', _formatNumberForDisplay(totals['paid']!.toString()), Icons.payment, Colors.orange, isSmallScreen),
              _buildTotalItem('الباقي', _formatNumberForDisplay(totals['remaining']!.toString()), Icons.account_balance_wallet, Colors.red, isSmallScreen),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalItem(String title, String value, IconData icon, Color color, bool isSmallScreen) {
    return Flexible(
      child: Column(
        children: [
          Icon(icon, color: color, size: isSmallScreen ? 14 : 16),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: isSmallScreen ? 12 : 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: isSmallScreen ? 8 : 9,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // New responsive table widget
  Widget _buildResponsiveTable(bool isSmallScreen) {
    if (tableData.isEmpty) {
      return _buildEmptyState();
    }
    List<DateTime> daysInMonth = getDaysInMonth(selectedMonth);
    Map<String, double> totals = monthlyTotals;
    if (tableData.length != daysInMonth.length) {
      _initializeTableData();
    }
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 16),
      child: Column(
        children: [
          // Header row
          Container(
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: _buildTableHeader(isSmallScreen),
          ),
          // Scrollable data rows
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: ListView.builder(
                itemCount: daysInMonth.length + 1, // +1 for totals row
                itemBuilder: (context, index) {
                  if (index == daysInMonth.length) {
                    // Totals row
                    return _buildTotalsRow(totals, isSmallScreen);
                  }

                  DateTime date = daysInMonth[index];
                  TableEntry row = tableData[index];

                  return _buildTableRow(date, row, index, isSmallScreen);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: isSmallScreen ? 8 : 12,
        horizontal: isSmallScreen ? 4 : 8,
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          _buildHeaderCell('التاريخ', flex: 2, isSmallScreen: isSmallScreen),
          _buildHeaderCell('الوزن', flex: 1, isSmallScreen: isSmallScreen), // Moved الوزن
          _buildHeaderCell('الثمن', flex: 1, isSmallScreen: isSmallScreen), // Moved الثمن
          _buildHeaderCell('المجموع', flex: 1, isSmallScreen: isSmallScreen),
          _buildHeaderCell('دفع', flex: 1, isSmallScreen: isSmallScreen),
          _buildHeaderCell('الباقي', flex: 1, isSmallScreen: isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String title, {required int flex, required bool isSmallScreen}) {
    return Expanded(
      flex: flex,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isSmallScreen ? 10 : 12,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTableRow(DateTime date, TableEntry row, int index, bool isSmallScreen) {
    Color? rowColor;

    if (date.day == DateTime.now().day &&
        date.month == DateTime.now().month &&
        date.year == DateTime.now().year) {
      rowColor = Colors.green.shade200;
    } else if (index % 2 == 0) {
      rowColor = Colors.grey.shade50;
    } else {
      rowColor = Colors.white;
    }
    return Container(
      color: rowColor,
      padding: EdgeInsets.symmetric(
        vertical: isSmallScreen ? 4 : 8,
        horizontal: isSmallScreen ? 4 : 8,
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          // Date cell
          Expanded(
            flex: 2,
            child: Container(
              height: isSmallScreen ? 40 : 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // Changed color for date cell to be consistent with weekdays
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: date.day == DateTime.now().day &&
                          date.month == DateTime.now().month &&
                          date.year == DateTime.now().year
                      ? Colors.red.shade200
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Text(
                formatDate(date),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isSmallScreen ? 8 : 10,
                  fontWeight: FontWeight.bold,
                  // Changed text color for date cell to be consistent with weekdays
                  color: const Color.fromARGB(255, 0, 0, 0),
                ),
              ),
            ),
          ),
          // Data cells (reordered)
        _buildDataCell(row.weight, (value) => _updateCellValue(index, 'weight', value), isSmallScreen, editable: true),
        _buildDataCell(row.teen, (value) => _updateCellValue(index, 'teen', value), isSmallScreen, editable: true),
        _buildDataCell(row.total, (_) {}, isSmallScreen, editable: false),
        _buildDataCell(row.type, (value) => _updateCellValue(index, 'type', value), isSmallScreen, editable: true),
        _buildDataCell(row.diki, (_) {}, isSmallScreen, editable: false),

        ],
      ),
    );
  }

  Widget _buildDataCell(
  String value,
  Function(String) onChanged,
  bool isSmallScreen, {
  bool editable = false,
}) {
  String displayedValue = _formatNumberForDisplay(value);

  return Expanded(
    flex: 1,
    child: GestureDetector(
      onTap: editable ? () => _showEditDialog(value, onChanged) : null,
      child: Container(
        height: isSmallScreen ? 30 : 40,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: value == '0'
              ? Colors.grey.shade50
              : (value.isNotEmpty
                  ? Colors.blue.shade50
                  : Colors.grey.shade50),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: value == '0'
                ? const Color.fromARGB(255, 173, 194, 206)
                : (value.isNotEmpty
                    ? Colors.blue.shade200
                    : Colors.grey.shade200),
          ),
        ),
        child: Text(
          displayedValue == '0' ? '-' : (displayedValue.isEmpty ? '0' : displayedValue),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isSmallScreen ? 9 : 11,
            color: value == '0'
                ? Colors.orange.shade700
                : (value.isEmpty ? Colors.grey.shade500 : Colors.black87),
            fontWeight: value == '0'
                ? FontWeight.bold
                : (value.isEmpty ? FontWeight.normal : FontWeight.w500),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildTotalsRow(Map<String, double> totals, bool isSmallScreen) {
    return Container(
      color: Colors.indigo.shade100,
      padding: EdgeInsets.symmetric(
        vertical: isSmallScreen ? 8 : 12,
        horizontal: isSmallScreen ? 4 : 8,
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          // Total label
          Expanded(
            flex: 2,
            child: Container(
              height: isSmallScreen ? 40 : 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.indigo.shade200,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.indigo.shade400, width: 2),
              ),
              child: Text(
                'المجموع\nالشهري',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isSmallScreen ? 8 : 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // Total values (order adjusted to match header)
          _buildTotalCell(_formatNumberForDisplay(totals['weight']!.toString()), Colors.blue, isSmallScreen), // الوزن
          _buildTotalCell('-', Colors.grey, isSmallScreen), // Placeholder for الثمن as it's not a direct total
          _buildTotalCell(_formatNumberForDisplay(totals['total']!.toString()), Colors.green, isSmallScreen),
          _buildTotalCell(_formatNumberForDisplay(totals['paid']!.toString()), Colors.orange, isSmallScreen),
          _buildTotalCell(_formatNumberForDisplay(totals['remaining']!.toString()), Colors.red, isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildTotalCell(String value, Color color, bool isSmallScreen) {
    return Expanded(
      flex: 1,
      child: Container(
        height: isSmallScreen ? 30 : 40,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: color),
        ),
        child: Text(
          value, // This value is already formatted by _formatNumberForDisplay in _buildTotalsRow
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isSmallScreen ? 9 : 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  void _updateCellValue(int index, String field, String value) {
    if (index < 0 || index >= tableData.length) return;

    setState(() {
      TableEntry currentEntry = tableData[index];
      TableEntry updatedEntry = currentEntry;

      switch (field) {
        case 'teen': // Price
          updatedEntry = currentEntry.copyWith(teen: value);
          break;
        case 'weight': // Weight
          updatedEntry = currentEntry.copyWith(weight: value);
          break;
        case 'total': // Total (manual override, but still affects remaining)
          updatedEntry = currentEntry.copyWith(total: value);
          break;
        case 'type': // Paid
          updatedEntry = currentEntry.copyWith(type: value);
          break;
        case 'diki': // Remaining (manual override, but usually calculated)
          updatedEntry = currentEntry.copyWith(diki: value);
          break;
      }

      // Recalculate total if teen (price) or weight changed
      if (field == 'teen' || field == 'weight') {
        double teenValue = double.tryParse(updatedEntry.teen) ?? 0.0;
        double weightValue = double.tryParse(updatedEntry.weight) ?? 0.0;
        updatedEntry = updatedEntry.copyWith(total: (teenValue * weightValue).toStringAsFixed(1));
      }

      // Recalculate remaining (diki) if total or type (paid) changed, or if total was just recalculated
      if (field == 'total' || field == 'type' || field == 'teen' || field == 'weight') {
        double totalValue = double.tryParse(updatedEntry.total) ?? 0.0;
        double typeValue = double.tryParse(updatedEntry.type) ?? 0.0;
        updatedEntry = updatedEntry.copyWith(diki: (totalValue - typeValue).toStringAsFixed(1));
      }

      tableData[index] = updatedEntry;
    });
  }

  void _showMonthPicker() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('اختيار الشهر والسنة', textAlign: TextAlign.right),
          content: SizedBox(
            width: 300,
            height: 300,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  textDirection: TextDirection.rtl,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          selectedMonth = DateTime(selectedMonth.year - 1, selectedMonth.month);
                        });
                        Navigator.pop(context);
                        _loadDataForSelectedMonth();
                      },
                      icon: const Icon(Icons.remove),
                    ),
                    Text(
                      '${selectedMonth.year}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          selectedMonth = DateTime(selectedMonth.year + 1, selectedMonth.month);
                        });
                        Navigator.pop(context);
                        _loadDataForSelectedMonth();
                      },
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: 12,
                    itemBuilder: (context, index) {
                      List<String> months = [
                        'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
                        'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
                      ];

                      bool isSelected = selectedMonth.month == index + 1;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedMonth = DateTime(selectedMonth.year, index + 1);
                          });
                          Navigator.pop(context);
                          _loadDataForSelectedMonth();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.green : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              months[index],
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
          ],
        );
      },
    );
  }

void _showEditDialog(String currentValue, Function(String) onChanged) {
  TextEditingController controller = TextEditingController(text: currentValue);
  String? errorMessage;

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
         backgroundColor: Colors.white,
        title: const Text('تعديل القيمة', textAlign: TextAlign.right),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
              TextField(
                controller: controller,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(15)), 
                  ),
                  hintText: 'أدخل القيمة',
                ),
              ),

            const SizedBox(height: 10),
            if (errorMessage != null)
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
                textAlign: TextAlign.center,
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              String input = controller.text.trim();
              double? value = double.tryParse(input);
              if (value != null && value > 0) {
                onChanged(input);
                Navigator.pop(context);
                _saveData(); // ✅ استدعاء الدالة بعد الإغلاق
              } else {
                setState(() {
                  errorMessage = 'المرجو إدخال رقم موجب فقط!';
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('حفظ'),
          ),

        ],
      ),
    ),
  );
}

  void _saveData() async {
    final success = await _saveDataToFirebase();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: success
            ? Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'تم حفظ بيانات ${widget.client?.name ?? 'العميل'} لشهر ${getArabicMonthName(selectedMonth)} بنجاح',
                    ),
                  ),
                ],
              )
            : Text(errorMessage ?? 'خطأ في حفظ البيانات'),
        backgroundColor: success ? Colors.green : Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

