import 'package:cloud_firestore/cloud_firestore.dart';

/// Enum لتمثيل حالة المزرعة
enum FarmStatus { active, inactive, closed }

/// Model يمثل مزرعة
class Farm {
  final String id;
  final String farmName;
  final String ville;
  final String ownerId;
  final int nombrePoulet;
  final int? nombrePouletMort;
  final int? quantiteAliment;
  final double? latitude;
  final double? longitude;
  final FarmStatus farmStatus;
  final List<String> supervisorIds;
  final List<String> workerNames;
  final DateTime createdAt;
  final DateTime updatedAt;

  Farm({
    required this.id,
    required this.farmName,
    required this.ville,
    required this.ownerId,
    required this.nombrePoulet,
    this.nombrePouletMort,
    this.quantiteAliment,
    this.latitude,
    this.longitude,
    required this.farmStatus,
    required this.supervisorIds,
    required this.workerNames,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Farm.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Farm(
      id: doc.id,
      farmName: data['farmName'] ?? '',
      ville: data['ville'] ?? '',
      ownerId: data['ownerId'] ?? '',
      nombrePoulet: data['nombrePoulet'] ?? 0,
      nombrePouletMort: data['nombrePouletMort'],
      quantiteAliment: data['quantiteAliment'],
      latitude: data['latitude'] != null ? (data['latitude'] as num).toDouble() : null,
      longitude: data['longitude'] != null ? (data['longitude'] as num).toDouble() : null,
      farmStatus: FarmStatus.values.firstWhere(
        (e) => e.toString() == 'FarmStatus.' + (data['farmStatus'] ?? 'inactive'),
        orElse: () => FarmStatus.inactive,
      ),
      supervisorIds: List<String>.from(data['supervisorIds'] ?? []),
      workerNames: List<String>.from(data['workerNames'] ?? []),
      createdAt: DateTime.parse(data['createdAt']),
      updatedAt: DateTime.parse(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'farmName': farmName,
      'ville': ville,
      'ownerId': ownerId,
      'nombrePoulet': nombrePoulet,
      'nombrePouletMort': nombrePouletMort,
      'quantiteAliment': quantiteAliment,
      'latitude': latitude,
      'longitude': longitude,
      'farmStatus': farmStatus.toString().split('.').last,
      'supervisorIds': supervisorIds,
      'workerNames': workerNames,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Farm copyWith({
    String? id,
    String? farmName,
    String? ville,
    String? ownerId,
    int? nombrePoulet,
    int? nombrePouletMort,
    int? quantiteAliment,
    double? latitude,
    double? longitude,
    FarmStatus? farmStatus,
    List<String>? supervisorIds,
    List<String>? workerNames,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Farm(
      id: id ?? this.id,
      farmName: farmName ?? this.farmName,
      ville: ville ?? this.ville,
      ownerId: ownerId ?? this.ownerId,
      nombrePoulet: nombrePoulet ?? this.nombrePoulet,
      nombrePouletMort: nombrePouletMort ?? this.nombrePouletMort,
      quantiteAliment: quantiteAliment ?? this.quantiteAliment,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      farmStatus: farmStatus ?? this.farmStatus,
      supervisorIds: supervisorIds ?? this.supervisorIds,
      workerNames: workerNames ?? this.workerNames,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
