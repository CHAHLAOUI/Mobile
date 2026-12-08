// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:djaj/models/ClientData.dart';
// import 'package:djaj/models/TableRowData.dart';
// import 'package:djaj/models/farm_model.dart';
// import 'package:djaj/models/gestion_table_model.dart';


// class FirebaseService {
//   static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
//   // Collections
//   static const String clientsCollection = 'clients';
//   static const String tableDataCollection = 'table_data';

//   // Client operations
//   static Future<List<ClientData>> getClients() async {
//     try {
//       QuerySnapshot<Map<String, dynamic>> snapshot = 
//           await _firestore.collection(clientsCollection).get();
      
//       List<ClientData> clients = [];
//       for (var doc in snapshot.docs) {
//         try {
//           clients.add(ClientData.fromFirestore(doc));
//         } catch (e) {
//           print('Error parsing client ${doc.id}: $e');
//         }
//       }
//       return clients;
//     } catch (e) {
//       print('Error getting clients: $e');
//       return [];
//     }
//   }

  // static Future<void> addClient(ClientData client) async {
  //   try {
  //     await _firestore.collection(clientsCollection).doc(client.id).set(client.toFirestore());
  //   } catch (e) {
  //     print('Error adding client: $e');
  //     throw e;
  //   }
  // }

//   static Future<void> updateClient(ClientData client) async {
//     try {
//       await _firestore.collection(clientsCollection).doc(client.id).update(client.toFirestore());
//     } catch (e) {
//       print('Error updating client: $e');
//       throw e;
//     }
//   }

//   static Future<void> deleteClient(String clientId) async {
//     try {
//       await _firestore.collection(clientsCollection).doc(clientId).delete();
//     } catch (e) {
//       print('Error deleting client: $e');
//       throw e;
//     }
//   }

//   // Table data operations for specific month
//   static Future<List<TableRowData>> getTableDataForMonth(String clientId, DateTime month) async {
//     try {
//       String monthKey = '${month.year}-${month.month.toString().padLeft(2, '0')}';
      
//       QuerySnapshot snapshot = await _firestore
//           .collection(tableDataCollection)
//           .where('clientId', isEqualTo: clientId)
//           .where('monthKey', isEqualTo: monthKey)
//           .orderBy('dayOfMonth')
//           .get();
      
//       List<TableRowData> tableData = [];
//       for (var doc in snapshot.docs) {
//         try {
//           tableData.add(TableRowData.fromFirestore(doc));
//         } catch (e) {
//           print('Error parsing table data ${doc.id}: $e');
//         }
//       }
//       return tableData;
//     } catch (e) {
//       print('Error getting table data for month: $e');
//       return [];
//     }
//   }

//   static Future<void> saveTableDataForMonth(String clientId, DateTime month, List<TableRowData> tableData) async {
//     try {
//       String monthKey = '${month.year}-${month.month.toString().padLeft(2, '0')}';
//       WriteBatch batch = _firestore.batch();
      
//       // Delete existing data for this client and month
//       QuerySnapshot existingData = await _firestore
//           .collection(tableDataCollection)
//           .where('clientId', isEqualTo: clientId)
//           .where('monthKey', isEqualTo: monthKey)
//           .get();
      
//       for (QueryDocumentSnapshot doc in existingData.docs) {
//         batch.delete(doc.reference);
//       }
      
//       // Add new data
//       for (int i = 0; i < tableData.length; i++) {
//         if (tableData[i].hasData()) {
//           DocumentReference docRef = _firestore.collection(tableDataCollection).doc();
//           Map<String, dynamic> data = tableData[i].toFirestore(clientId, i);
//           data['monthKey'] = monthKey;
//           data['dayOfMonth'] = i + 1;
//           data['year'] = month.year;
//           data['month'] = month.month;
//           batch.set(docRef, data);
//         }
//       }
      
//       await batch.commit();
//     } catch (e) {
//       print('Error saving table data for month: $e');
//       throw e;
//     }
//   }

//   // Legacy methods for backward compatibility
//   static Future<List<TableRowData>> getTableData(String clientId) async {
//     DateTime currentMonth = DateTime.now();
//     return await getTableDataForMonth(clientId, currentMonth);
//   }

//   static Future<void> saveTableData(String clientId, List<TableRowData> tableData) async {
//     DateTime currentMonth = DateTime.now();
//     return await saveTableDataForMonth(clientId, currentMonth, tableData);
//   }

//   // Initialize with sample data
//   static Future<void> initializeSampleData() async {
//     try {
//       print('Firebase service initialized - using real data only');
//     } catch (e) {
//       print('Error initializing Firebase service: $e');
//     }
//   }

//   static Future<List<FarmModel>> getFarmsByFarmer(String farmerId) async {
//     // TODO: Implement this method
//     return [];
//   }

//   static Future<List<GestionTableModel>> getGestionTableByFarm(String farmId) async {
//     // TODO: Implement this method
//     return [];
//   }
// }
