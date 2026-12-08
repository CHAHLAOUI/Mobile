import 'package:djaj/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SimpleNotificationsPage extends StatefulWidget {
  const SimpleNotificationsPage({super.key});

  @override
  _SimpleNotificationsPageState createState() => _SimpleNotificationsPageState();
}

class _SimpleNotificationsPageState extends State<SimpleNotificationsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTime? _selectedDate;

  List<Map<String, dynamic>> adminMessages = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchMessagesFromFirebase();
  }

  Future<void> _fetchMessagesFromFirebase() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('adminMessages')
          .orderBy('date', descending: true)
          .get();

      final data = snapshot.docs.map((doc) {
        var d = doc.data();

        return {
          "id": doc.id,
          "title": d['title'] ?? '',
          "date": d['date'] is Timestamp
              ? (d['date'] as Timestamp).toDate().toIso8601String().split('T').first
              : d['date'] ?? '',
          "time": d['time'] ?? '',
          "isRead": d['isRead'] ?? false,
          "cities": List<Map<String, dynamic>>.from(d['cities'] ?? []),
        };
      }).toList();

      setState(() {
        adminMessages = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = S.of(context)!.noMessages;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = S.of(context)!;
    List<Map<String, dynamic>> filteredMessages = _filterMessages();

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.green,  strokeWidth: 2,),
      );
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    return Column(
      children: [
        _buildSearchBox(loc),
        if (_searchQuery.isNotEmpty || _selectedDate != null) ...[
          _buildResultCount(loc, filteredMessages.length),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: filteredMessages.isEmpty
              ? _buildEmptyState(loc)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredMessages.length,
                  itemBuilder: (context, index) {
                    final message = filteredMessages[index];
                    return _buildSimpleMessageCard(loc, message);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchBox(S loc) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.searchByDate,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green[700],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildDatePickerButton(),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: _inputDecoration(loc),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  // textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          if (_selectedDate != null) _buildSelectedDateDisplay(loc),
          if (_searchQuery.isNotEmpty || _selectedDate != null)
            TextButton.icon(
              onPressed: _clearSearch,
              icon: const Icon(Icons.clear, size: 16),
              label: Text(loc.clearSearch),
              style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
            ),
        ],
      ),
    );
  }

  Widget _buildDatePickerButton() {
    return Container(
      decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)),
      child: IconButton(
        icon: const Icon(Icons.calendar_today, color: Colors.white),
        onPressed: _selectDate,
        tooltip: 'Pick date',
      ),
    );
  }

  Widget _buildSelectedDateDisplay(S loc) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today, size: 16, color: Colors.green[700]),
            const SizedBox(width: 4),
            Text(
              loc.selectedDate(_formatDate(_selectedDate!)),
              style: TextStyle(color: Colors.green[700], fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _clearDateFilter,
              child: Icon(Icons.close, size: 16, color: Colors.green[700]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCount(S loc, int count) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info, size: 16, color: Colors.blue[700]),
          const SizedBox(width: 8),
          Text(
            loc.messagesFound(count),
            style: TextStyle(color: Colors.blue[700], fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(S loc) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(loc.noMessages,
              style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty || _selectedDate != null
                ? loc.noMessagesForDate
                : loc.trySearchByDate,
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleMessageCard(S loc, Map<String, dynamic> message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: message['isRead'] ? Colors.white : Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: message['isRead']
              ? Colors.grey.withOpacity(0.2)
              : Colors.green.withOpacity(0.3),
          width: message['isRead'] ? 1 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.message, color: Colors.green, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      loc.message,
                      style: TextStyle(
                        color: Colors.green[700],
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(message['date'],
                        style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    Text(message['time'],
                        style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(message['title'],
                    style:
                        const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                // Cities
                Column(
                  children: (message['cities'] as List).map<Widget>((city) {
                    final cityName = city['ville'] ?? '';
                    final cityPrice = city['prix']?.toString() ?? '-';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Text(cityName, style: const TextStyle(fontSize: 14)),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final int count = (constraints.maxWidth).floor();
                                return Text(
                                  '.' * count,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                    letterSpacing: 1,
                                  ),
                                );
                              },
                            ),
                          ),
                          Text(
                            cityPrice,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _filterMessages() {
    List<Map<String, dynamic>> filtered = List.from(adminMessages);

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((message) {
        final dateStr = message['date'] as String;
        return dateStr.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    if (_selectedDate != null) {
      final selectedDateStr = _formatDate(_selectedDate!);
      filtered = filtered.where((message) {
        final dateStr = message['date'] as String;
        return dateStr == selectedDateStr;
      }).toList();
    }

    return filtered;
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.15),
          spreadRadius: 1,
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(S loc) {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      filled: true,
      fillColor: Colors.grey[100],
      hintText: loc.searchHint,
      hintStyle: const TextStyle(color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.green,
              onPrimary: Colors.white,
              onSurface: Colors.green,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.green),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _searchQuery = '';
        _searchController.clear();
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
      _selectedDate = null;
    });
  }

  void _clearDateFilter() {
    setState(() {
      _selectedDate = null;
    });
  }
}


