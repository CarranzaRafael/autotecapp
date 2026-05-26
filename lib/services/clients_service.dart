import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:autotecapp/core/constants/app_constants.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/firebase_service.dart';

/// Handles all Firestore CRUD operations for clients
class ClientsService {
  static final ClientsService _instance = ClientsService._internal();

  factory ClientsService() => _instance;

  ClientsService._internal();

  final FirebaseService _firebase = FirebaseService();

  CollectionReference get _collection =>
      _firebase.firestore.collection(AppConstants.clientsCollection);

  /// Creates a new client document and returns its generated ID
  Future<String> createClient(Client client) async {
    final data = client.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    final doc = await _collection.add(data);
    return doc.id;
  }

  /// Returns a single [Client] by ID, or null if not found
  Future<Client?> getClient(String clientId) async {
    final doc = await _collection.doc(clientId).get();
    if (!doc.exists || doc.data() == null) return null;
    return Client.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  /// Returns all active clients ordered by name
  Future<List<Client>> getAllClients() async {
    final snapshot = await _collection
        .where('active', isEqualTo: true)
        .orderBy('name')
        .get();
    return snapshot.docs
        .map((d) => Client.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  /// Searches clients by name or phone (case-insensitive prefix match)
  Future<List<Client>> searchClients(String query) async {
    if (query.trim().isEmpty) return getAllClients();

    final lowerQuery = query.toLowerCase().trim();
    final snapshot = await _collection
        .where('active', isEqualTo: true)
        .orderBy('name')
        .get();

    return snapshot.docs
        .map((d) => Client.fromMap(d.id, d.data() as Map<String, dynamic>))
        .where((c) =>
            c.name.toLowerCase().contains(lowerQuery) ||
            c.phone.contains(lowerQuery))
        .toList();
  }

  /// Updates an existing client's fields
  Future<void> updateClient(String clientId, Client client) async {
    await _collection.doc(clientId).update(client.toMap());
  }

  /// Adds a vehicle ID to a client's vehicles list
  Future<void> addVehicleToClient(String clientId, String vehicleId) async {
    await _collection.doc(clientId).update({
      'vehicles': FieldValue.arrayUnion([vehicleId]),
    });
  }

  /// Soft-deletes a client by setting active = false
  Future<void> deactivateClient(String clientId) async {
    await _collection.doc(clientId).update({'active': false});
  }
}
