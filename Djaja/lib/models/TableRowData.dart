// import 'package:cloud_firestore/cloud_firestore.dart';

// class TableRowData {
//   String youno;
//   String teen;
//   String weight;
//   String total;
//   String type;
//   String diki;
//   final String? id;
//   final DateTime? createdAt;

//   TableRowData({
//     this.youno = '',
//     this.teen = '',
//     this.weight = '',
//     this.total = '',
//     this.type = '',
//     this.diki = '',
//     this.id,
//     this.createdAt,
//   });

//   bool hasData() {
//     return youno.isNotEmpty || 
//            teen.isNotEmpty || 
//            weight.isNotEmpty || 
//            total.isNotEmpty || 
//            type.isNotEmpty || 
//            diki.isNotEmpty;
//   }

//   Map<String, dynamic> toFirestore(String clientId, int order) {
//     return {
//       'clientId': clientId,
//       'youno': youno,
//       'teen': teen,
//       'weight': weight,
//       'total': total,
//       'type': type,
//       'diki': diki,
//       'order': order,
//       'createdAt': Timestamp.fromDate(createdAt ?? DateTime.now()),
//       'updatedAt': Timestamp.fromDate(DateTime.now()),
//     };
//   }

//   factory TableRowData.fromFirestore(DocumentSnapshot doc) {
//     try {
//       final data = doc.data();
      
//       if (data == null) {
//         throw Exception('Document data is null');
//       }
      
//       final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
      
//       return TableRowData(
//         id: doc.id,
//         youno: dataMap['youno']?.toString() ?? '',
//         teen: dataMap['teen']?.toString() ?? '',
//         weight: dataMap['weight']?.toString() ?? '',
//         total: dataMap['total']?.toString() ?? '',
//         type: dataMap['type']?.toString() ?? '',
//         diki: dataMap['diki']?.toString() ?? '',
//         createdAt: _parseTimestamp(dataMap['createdAt']),
//       );
//     } catch (e) {
//       print('Error parsing TableRowData from Firestore: $e');
//       return TableRowData(
//         id: doc.id,
//         createdAt: DateTime.now(),
//       );
//     }
//   }

//   static DateTime? _parseTimestamp(dynamic timestamp) {
//     try {
//       if (timestamp is Timestamp) {
//         return timestamp.toDate();
//       } else if (timestamp is String) {
//         return DateTime.parse(timestamp);
//       }
//       return null;
//     } catch (e) {
//       print('Error parsing timestamp: $e');
//       return null;
//     }
//   }
// }
