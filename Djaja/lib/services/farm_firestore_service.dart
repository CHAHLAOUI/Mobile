import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:djaj/models/client_model.dart';
import '../models/client_data.dart';
import '../models/user_model.dart';
import 'user_firestore_service.dart';

// Backward compatibility wrapper for FarmFirestoreService
class FarmFirestoreService {
  final UserFirestoreService _userService = UserFirestoreService();

  // Get current user ID
  String? get currentUserId => _userService.currentUserId;

  // Check if user is authenticated
  bool get isUserAuthenticated => _userService.isUserAuthenticated;

  // Initialize user document if it doesn't exist
  Future<void> initializeUserDocument() async {
    final user = await _userService.getCurrentUserProfile();
    if (user == null && _userService.isUserAuthenticated) {
      // Create a default user profile if it doesn't exist
      final defaultUser = UserModel(
        id: currentUserId!,
        firstName: 'مستخدم',
        lastName: 'جديد',
        role: UserRole.farmer, // Default to farmer for this service
        phoneNumber: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _userService.createUserProfile(defaultUser);
    }
  }

  // FARM OPERATIONS

  // Add new farm
  // Future<String?> addFarm(Farm farm) async {
  //   await initializeUserDocument();
  //   return await _userService.addFarm(farm);
  // }

  // Get all farms for current user
  Stream<QuerySnapshot> getFarms() {
    return _userService.getFarms();
  }

  // // Get farm by ID
  // Future<Farm?> getFarmById(String farmId) async {
  //   try {
  //     final farmsSnapshot = await _userService.getFarms().first;
  //     final farmDoc = farmsSnapshot.docs.firstWhere((doc) => doc.id == farmId);
  //     return Farm.fromFirestore(farmDoc);
  //   } catch (e) {
  //     print('خطأ في جلب المزرعة: $e');
  //     return null;
  //   }
  // }

  // // Update farm
  // Future<bool> updateFarm(String farmId, Farm farm) async {
  //   return await _userService.updateFarm(farmId, farm);
  // }

  // // Delete farm and all its tableFarms
  // Future<bool> deleteFarm(String farmId) async {
  //   return await _userService.deleteFarm(farmId);
  // }

  // TABLE FARMS OPERATIONS (using DayRecord model)

  // Add new tableFarm record
  // Future<String?> addTableFarmRecord({
  //   required String farmId,
  //   required DateTime date,
  //   required int age,
  //   double feedAmount = 0.0,
  //   int deathCount = 0,
  //   String medicine = '',
  //   String notes = '',
  // }) async {
  //   final dayRecord = DayRecord(
  //     id: '',
  //     date: date,
  //     age: age,
  //     foodKg: feedAmount, // Map feedAmount to foodKg
  //     dead: deathCount,   // Map deathCount to dead
  //     medicine: medicine,
  //     notes: notes,
  //     createdAt: DateTime.now(),
  //     updatedAt: DateTime.now(),
  //   );

  //   return await _userService.addDayRecord(farmId, dayRecord);
  // }

  // // Get all tableFarm records for a farm
  // Stream<QuerySnapshot> getTableFarmRecords(String farmId) {
  //   return _userService.getDayRecords(farmId);
  // }

  // // Get tableFarm records by date range
  // Stream<QuerySnapshot> getTableFarmRecordsByDateRange({
  //   required String farmId,
  //   required DateTime startDate,
  //   required DateTime endDate,
  // }) {
  //   // Since the new service doesn't have direct date range query,
  //   // we'll return all records and let the ViewModel filter them
  //   return _userService.getDayRecords(farmId);
  // }

  // // Update tableFarm record
  // Future<bool> updateTableFarmRecord({
  //   required String farmId,
  //   required String recordId,
  //   required Map<String, dynamic> updates,
  // }) async {
  //   try {
  //     // Get the current record first
  //     final recordsSnapshot = await _userService.getDayRecords(farmId).first;
  //     final recordDoc = recordsSnapshot.docs.firstWhere((doc) => doc.id == recordId);
  //     final currentRecord = DayRecord.fromFirestore(recordDoc);

  //     // Apply updates to create new record
  //     final updatedRecord = currentRecord.copyWith(
  //       date: updates['date'] != null ? (updates['date'] as Timestamp).toDate() : null,
  //       age: updates['age'],
  //       foodKg: updates['feedAmount']?.toDouble(),
  //       dead: updates['deathCount'],
  //       medicine: updates['medicine'],
  //       notes: updates['notes'],
  //       updatedAt: DateTime.now(),
  //     );

  //     return await _userService.updateDayRecord(farmId, recordId, updatedRecord);
  //   } catch (e) {
  //     print('خطأ في تحديث السجل: $e');
  //     return false;
  //   }
  // }

  // // Delete tableFarm record
  // Future<bool> deleteTableFarmRecord({
  //   required String farmId,
  //   required String recordId,
  // }) async {
  //   return await _userService.deleteDayRecord(farmId, recordId);
  // }

  // // Batch add multiple tableFarm records
  // Future<bool> batchAddTableFarmRecords({
  //   required String farmId,
  //   required List<PoultryDayRecord> records,
  // }) async {
  //   try {
  //     bool allSuccess = true;
      
  //     for (final record in records) {
  //       final dayRecord = DayRecord(
  //         id: '',
  //         date: record.date,
  //         age: record.age,
  //         foodKg: record.feedAmount,
  //         dead: record.deathCount,
  //         medicine: record.medicine,
  //         notes: record.notes,
  //         createdAt: DateTime.now(),
  //         updatedAt: DateTime.now(),
  //       );

  //       final recordId = await _userService.addDayRecord(farmId, dayRecord);
  //       if (recordId == null) {
  //         allSuccess = false;
  //       }
  //     }

  //     return allSuccess;
  //   } catch (e) {
  //     print('خطأ في إضافة السجلات: $e');
  //     return false;
  //   }
  // }

  // // Get farm statistics
  // Future<Map<String, dynamic>> getFarmStatistics(String farmId) async {
  //   try {
  //     final recordsSnapshot = await _userService.getDayRecords(farmId).first;
  //     final records = recordsSnapshot.docs
  //         .map((doc) => DayRecord.fromFirestore(doc))
  //         .toList();

  //     if (records.isEmpty) {
  //       return {
  //         'totalRecords': 0,
  //         'totalFeed': 0.0,
  //         'totalDeaths': 0,
  //         'averageFeedPerDay': 0.0,
  //       };
  //     }

  //     double totalFeed = records.fold(0.0, (sum, record) => sum + record.foodKg);
  //     int totalDeaths = records.fold(0, (sum, record) => sum + record.dead);

  //     return {
  //       'totalRecords': records.length,
  //       'totalFeed': totalFeed,
  //       'totalDeaths': totalDeaths,
  //       'averageFeedPerDay': records.isNotEmpty ? totalFeed / records.length : 0.0,
  //       'oldestRecord': records.isNotEmpty 
  //           ? records.map((r) => r.date).reduce((a, b) => a.isBefore(b) ? a : b)
  //           : null,
  //       'newestRecord': records.isNotEmpty 
  //           ? records.map((r) => r.date).reduce((a, b) => a.isAfter(b) ? a : b)
  //           : null,
  //     };
  //   } catch (e) {
  //     print('خطأ في جلب إحصائيات المزرعة: $e');
  //     return {
  //       'totalRecords': 0,
  //       'totalFeed': 0.0,
  //       'totalDeaths': 0,
  //       'averageFeedPerDay': 0.0,
  //     };
  //   }
  // }

  // Search farms by name
  Stream<QuerySnapshot> searchFarmsByName(String searchTerm) {
    return _userService.getFarms();
  }

  // Get farms by type (simplified since we removed farmType from the new model)
  // Stream<QuerySnapshot> getFarmsByType(FarmType farmType) {
  //   return _userService.getFarms();
  // }

  // // Get all farms statistics
  // Future<Map<String, dynamic>> getAllFarmsStatistics() async {
  //   return await _userService.getFarmStatistics();
  // }

  // getDayRecords(String farmId) {}

  // getDayRecordsForMonth(String farmId, DateTime month) {}

  // Future<void> addDayRecord(String farmId, PoultryDayRecord record) async {}

  // Future<void> updateDayRecord(String farmId, PoultryDayRecord record) async {}
}

// CLIENT SERVICE - Backward compatibility wrapper
class ClientFirestoreService {
  final UserFirestoreService _userService = UserFirestoreService();

  // Get current user ID
  String? get currentUserId => _userService.currentUserId;

  // Check if user is authenticated
  bool get isUserAuthenticated => _userService.isUserAuthenticated;

  // Initialize user document if it doesn't exist
  Future<void> initializeUserDocument() async {
    final user = await _userService.getCurrentUserProfile();
    if (user == null && _userService.isUserAuthenticated) {
      // Create a default user profile if it doesn't exist
      final defaultUser = UserModel(
        id: currentUserId!,
        firstName: 'مستخدم',
        lastName: 'جديد',
        role: UserRole.buyer, // Default to buyer for client service
        phoneNumber: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _userService.createUserProfile(defaultUser);
    }
  }

  // Add new client (convert ClientData to ClientModel)
  Future<String?> addClient(ClientData client) async {
    await initializeUserDocument();
    
    final clientModel = ClientModel(
      id: client.id,
      clientName: client.name,
      clientPhone: client.phone,
      ville: client.city,
      createdAt: client.createdAt,
      updatedAt: client.updatedAt,
    );

    return await _userService.addClient(clientModel);
  }

  // Get all clients (convert ClientModel to ClientData)
  Stream<QuerySnapshot> getClients() {
    return _userService.getClients();
  }

  // Get client by ID
  Future<ClientData?> getClientById(String clientId) async {
    try {
      final clientsSnapshot = await _userService.getClients().first;
      final clientDoc = clientsSnapshot.docs.firstWhere((doc) => doc.id == clientId);
      final clientModel = ClientModel.fromFirestore(clientDoc);
      
      // Convert ClientModel to ClientData
      return ClientData(
        id: clientModel.id,
        name: clientModel.clientName,
        phone: clientModel.clientPhone,
        city: clientModel.ville,
        lastVisit: DateTime.now(),
        totalOrders: 0,
        createdAt: clientModel.createdAt,
        updatedAt: clientModel.updatedAt,
      );
    } catch (e) {
      print('خطأ في جلب العميل: $e');
      return null;
    }
  }

  // Update client
  Future<bool> updateClient(String clientId, ClientData client) async {
    final clientModel = ClientModel(
      id: client.id,
      clientName: client.name,
      clientPhone: client.phone,
      ville: client.city,
      createdAt: client.createdAt,
      updatedAt: client.updatedAt,
    );

    return await _userService.updateClient(clientId, clientModel);
  }

  // Delete client
  Future<bool> deleteClient(String clientId) async {
    return await _userService.deleteClient(clientId);
  }

  // Update client orders (placeholder implementation)
  Future<bool> updateClientOrders(String clientId, int newOrderCount) async {
    try {
      // Since we don't have totalOrders in the new model, we'll just return true
      // You might want to implement this differently based on your needs
      return true;
    } catch (e) {
      print('خطأ في تحديث طلبات العميل: $e');
      return false;
    }
  }

  // Get client statistics
  // Future<Map<String, dynamic>> getClientStatistics() async {
  //   return await _userService.getClientStatistics();
  // }

  // Search clients by name
  Stream<QuerySnapshot> searchClientsByName(String searchTerm) {
    return _userService.getClients();
  }
}

// Backward compatibility model for PoultryDayRecord
// class PoultryDayRecord {
//   final String id;
//   final DateTime date;
//   final int age;
//   final double feedAmount;
//   final int deathCount;
//   final String medicine;
//   final String notes;
//   final DateTime createdAt;
//   final DateTime updatedAt;

//   PoultryDayRecord({
//     required this.id,
//     required this.date,
//     required this.age,
//     required this.feedAmount,
//     required this.deathCount,
//     this.medicine = '',
//     this.notes = '',
//     required this.createdAt,
//     required this.updatedAt,
//   });

//   // Convert from DayRecord
//   factory PoultryDayRecord.fromDayRecord(DayRecord dayRecord) {
//     return PoultryDayRecord(
//       id: dayRecord.id,
//       date: dayRecord.date,
//       age: dayRecord.age,
//       feedAmount: dayRecord.foodKg,
//       deathCount: dayRecord.dead,
//       medicine: dayRecord.medicine,
//       notes: dayRecord.notes,
//       createdAt: dayRecord.createdAt,
//       updatedAt: dayRecord.updatedAt,
//     );
//   }

  // Convert to DayRecord
  // DayRecord toDayRecord() {
  //   return DayRecord(
  //     id: id,
  //     date: date,
  //     age: age,
  //     foodKg: feedAmount,
  //     dead: deathCount,
  //     medicine: medicine,
  //     notes: notes,
  //     createdAt: createdAt,
  //     updatedAt: updatedAt,
  //   );
  // }

  // Create from Firestore document
  // factory PoultryDayRecord.fromFirestore(DocumentSnapshot doc) {
  //   final dayRecord = DayRecord.fromFirestore(doc);
  //   return PoultryDayRecord.fromDayRecord(dayRecord);
  // }

  // void get dead => null;

  // get foodKg => null;

  // Convert to Firestore document
  // Map<String, dynamic> toFirestore() {
  //   return toDayRecord().toFirestore();
  // }

  // Create a copy with updated fields
  // PoultryDayRecord copyWith({
  //   String? id,
  //   DateTime? date,
  //   int? age,
  //   double? feedAmount,
  //   int? deathCount,
  //   String? medicine,
  //   String? notes,
  //   DateTime? createdAt,
  //   DateTime? updatedAt,
  // }) {
  //   return PoultryDayRecord(
  //     id: id ?? this.id,
  //     date: date ?? this.date,
  //     age: age ?? this.age,
  //     feedAmount: feedAmount ?? this.feedAmount,
  //     deathCount: deathCount ?? this.deathCount,
  //     medicine: medicine ?? this.medicine,
  //     notes: notes ?? this.notes,
  //     createdAt: createdAt ?? this.createdAt,
  //     updatedAt: updatedAt ?? this.updatedAt,
  //   );
  // }

