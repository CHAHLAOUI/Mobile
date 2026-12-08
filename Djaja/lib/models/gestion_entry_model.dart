class GestionEntry {
  final String id;
  final DateTime date;
  final int age;
  final double foodKg;
  final int dead;
  final String medicine;
  final String farmId; // Foreign key to Farms

  GestionEntry({
    required this.id,
    required this.date,
    required this.age,
    required this.foodKg,
    required this.dead,
    required this.medicine,
    required this.farmId,
  });

  factory GestionEntry.fromJson(Map<String, dynamic> json, String id) {
    return GestionEntry(
      id: id,
      date: DateTime.parse(json['date']),
      age: json['age'] ?? 0,
      foodKg: (json['foodKg'] ?? 0).toDouble(),
      dead: json['dead'] ?? 0,
      medicine: json['medicine'] ?? '',
      farmId: json['farmId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'age': age,
    'foodKg': foodKg,
    'dead': dead,
    'medicine': medicine,
    'farmId': farmId,
  };
}
