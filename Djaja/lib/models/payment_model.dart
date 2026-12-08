import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentRecord {
  final String id;
  final DateTime date;
  final double amountPaid;
  final double total;
  final double remaining;
  final String notes;
  final double prix; // الثمن
  final DateTime createdAt;
  final DateTime updatedAt;

  PaymentRecord({
    required this.id,
    required this.date,
    required this.amountPaid,
    required this.total,
    required this.remaining,
    this.notes = '',
    required this.prix,
    required this.createdAt,
    required this.updatedAt,
  });

  // Calculate if payment is complete
  bool get isFullyPaid => remaining <= 0;
  
  // Calculate payment percentage
  double get paymentPercentage => total > 0 ? (amountPaid / total) * 100 : 0;

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'amountPaid': amountPaid,
      'total': total,
      'remaining': remaining,
      'notes': notes,
      'prix': prix,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create from Firestore document
  factory PaymentRecord.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentRecord(
      id: doc.id,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      amountPaid: (data['amountPaid'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      remaining: (data['remaining'] ?? 0).toDouble(),
      notes: data['notes'] ?? '',
      prix: (data['prix'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create a copy with updated fields
  PaymentRecord copyWith({
    String? id,
    DateTime? date,
    double? amountPaid,
    double? total,
    double? remaining,
    String? notes,
    double? prix,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      amountPaid: amountPaid ?? this.amountPaid,
      total: total ?? this.total,
      remaining: remaining ?? this.remaining,
      notes: notes ?? this.notes,
      prix: prix ?? this.prix,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
