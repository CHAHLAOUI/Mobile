// class SaleEntry {
//   final String id;
//   final DateTime date;
//   final double weight;
//   final double prix;
//   final double total;
//   final double paid;
//   final String clientId; // Foreign key to Clients

//   SaleEntry({
//     required this.id,
//     required this.date,
//     required this.weight,
//     required this.prix,
//     required this.total,
//     required this.paid,
//     required this.clientId,
//   });

//   factory SaleEntry.fromJson(Map<String, dynamic> json, String id) {
//     return SaleEntry(
//       id: id,
//       date: DateTime.parse(json['date']),
//       weight: (json['weight'] ?? 0).toDouble(),
//       prix: (json['prix'] ?? 0).toDouble(),
//       total: (json['total'] ?? 0).toDouble(),
//       paid: (json['paid'] ?? 0).toDouble(),
//       clientId: json['clientId'] ?? '',
//     );
//   }

//   Map<String, dynamic> toJson() => {
//     'date': date.toIso8601String(),
//     'weight': weight,
//     'prix': prix,
//     'total': total,
//     'paid': paid,
//     'clientId': clientId,
//   };

//   double get remaining => total - paid;
// }
