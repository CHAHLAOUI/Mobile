import 'package:cloud_firestore/cloud_firestore.dart';

class TableClientEntry {
  final String id;
  final double amountPaid;
  final double total;
  final double remaining;
  final String notes;
  final DateTime date;

  TableClientEntry({
    required this.id,
    required this.amountPaid,
    required this.total,
    required this.remaining,
    required this.notes,
    required this.date,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'amountPaid': amountPaid,
      'total': total,
      'remaining': remaining,
      'notes': notes,
      'date': Timestamp.fromDate(date),
    };
  }

  factory TableClientEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TableClientEntry(
      id: doc.id,
      amountPaid: (data['amountPaid'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      remaining: (data['remaining'] ?? 0).toDouble(),
      notes: data['notes'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
    );
  }
}
