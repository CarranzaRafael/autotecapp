import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:autotecapp/core/constants/app_constants.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/firebase_service.dart';

/// Handles all Firestore CRUD operations for vehicles
class VehiclesService {
  static final VehiclesService _instance = VehiclesService._internal();

  factory VehiclesService() => _instance;

  VehiclesService._internal();

  final FirebaseService _firebase = FirebaseService();

  CollectionReference get _collection =>
      _firebase.firestore.collection(AppConstants.vehiclesCollection);

  /// Creates a new vehicle document and returns its generated ID
  Future<String> createVehicle(Vehicle vehicle) async {
    final data = vehicle.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    final doc = await _collection.add(data);
    return doc.id;
  }

  /// Returns a single [Vehicle] by ID, or null if not found
  Future<Vehicle?> getVehicle(String vehicleId) async {
    final doc = await _collection.doc(vehicleId).get();
    if (!doc.exists || doc.data() == null) return null;
    return Vehicle.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  /// Returns all active vehicles belonging to a client
  Future<List<Vehicle>> getVehiclesByClient(String clientId) async {
    final snapshot = await _collection
        .where('clientId', isEqualTo: clientId)
        .where('active', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((d) => Vehicle.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  /// Searches for a vehicle by plate number, returns null if not found
  Future<Vehicle?> getVehicleByPlate(String plate) async {
    final snapshot = await _collection
        .where('plate', isEqualTo: plate.toUpperCase().trim())
        .where('active', isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return Vehicle.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  /// Updates an existing vehicle's fields
  Future<void> updateVehicle(String vehicleId, Vehicle vehicle) async {
    await _collection.doc(vehicleId).update(vehicle.toMap());
  }

  /// Soft-deletes a vehicle by setting active = false
  Future<void> deactivateVehicle(String vehicleId) async {
    await _collection.doc(vehicleId).update({'active': false});
  }
}
