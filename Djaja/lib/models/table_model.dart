import 'package:cloud_firestore/cloud_firestore.dart';

class TableModel {
  final String id;
  final DateTime date;
  final double weight;
  final double prix;
  final double total;
  final double paid;
  final String clientId; // Référence vers Clients
  final DateTime createdAt;

  TableModel({
    required this.id,
    required this.date,
    required this.weight,
    required this.prix,
    required this.total,
    required this.paid,
    required this.clientId,
    required this.createdAt,
  });

  double get remaining => total - paid;

  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'weight': weight,
      'prix': prix,
      'total': total,
      'paid': paid,
      'clientId': clientId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory TableModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TableModel(
      id: doc.id,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      weight: (data['weight'] ?? 0).toDouble(),
      prix: (data['prix'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      paid: (data['paid'] ?? 0).toDouble(),
      clientId: data['clientId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  TableModel copyWith({
    String? id,
    DateTime? date,
    double? weight,
    double? prix,
    double? total,
    double? paid,
    String? clientId,
    DateTime? createdAt,
  }) {
    return TableModel(
      id: id ?? this.id,
      date: date ?? this.date,
      weight: weight ?? this.weight,
      prix: prix ?? this.prix,
      total: total ?? this.total,
      paid: paid ?? this.paid,
      clientId: clientId ?? this.clientId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
