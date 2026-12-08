import 'package:cloud_firestore/cloud_firestore.dart';

class TableEntry {
  final int day;
  final int month;
  final int year;
  final String teen; // Price
  final String weight; // Weight
  final String total; // Total
  final String type; // Paid
  final String diki; // Remaining

  TableEntry({
    required this.day,
    required this.month,
    required this.year,
    required this.teen,
    required this.weight,
    required this.total,
    required this.type,
    required this.diki,
  });

  factory TableEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TableEntry(
      day: data['day'] ?? 1,
      month: data['month'] ?? 1,
      year: data['year'] ?? DateTime.now().year,
      teen: data['teen'] ?? '0',
      weight: data['weight'] ?? '0',
      total: data['total'] ?? '0',
      type: data['type'] ?? '0',
      diki: data['diki'] ?? '0',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'day': day,
      'month': month,
      'year': year,
      'teen': teen,
      'weight': weight,
      'total': total,
      'type': type,
      'diki': diki,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  TableEntry copyWith({
    int? day,
    int? month,
    int? year,
    String? teen,
    String? weight,
    String? total,
    String? type,
    String? diki,
  }) {
    return TableEntry(
      day: day ?? this.day,
      month: month ?? this.month,
      year: year ?? this.year,
      teen: teen ?? this.teen,
      weight: weight ?? this.weight,
      total: total ?? this.total,
      type: type ?? this.type,
      diki: diki ?? this.diki,
    );
  }
}
