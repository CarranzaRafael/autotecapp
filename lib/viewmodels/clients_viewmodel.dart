import 'package:flutter/foundation.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/index.dart';

/// Manages client list, search, creation, and update operations
class ClientsViewModel extends ChangeNotifier {
  final ClientsService _clientsService = ClientsService();
  final VehiclesService _vehiclesService = VehiclesService();

  Client? _currentClient;
  List<Client> _clients = [];
  List<Vehicle> _clientVehicles = [];
  bool _isLoading = false;
  String? _errorMessage;

  Client? get currentClient => _currentClient;
  List<Client> get clients => _clients;
  List<Vehicle> get clientVehicles => _clientVehicles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Loads all active clients
  Future<void> loadAllClients() async {
    _setLoading(true);
    try {
      _clients = await _clientsService.getAllClients();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Loads a single client into [currentClient] by ID
  Future<void> loadClient(String clientId) async {
    _setLoading(true);
    try {
      _currentClient = await _clientsService.getClient(clientId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Searches clients by name or phone and returns the matching list
  Future<List<Client>> searchClients(String query) async {
    try {
      return await _clientsService.searchClients(query);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Creates a new client and returns its ID, or null on failure
  Future<String?> createClient({
    required String name,
    required String phone,
    required String email,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final client = Client(
        id: '',
        name: name.trim(),
        phone: phone.trim(),
        email: email.trim(),
        vehicles: [],
        createdAt: DateTime.now(),
        active: true,
      );
      return await _clientsService.createClient(client);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates an existing client's fields
  /// Returns true on success
  Future<bool> updateClient({
    required String clientId,
    required String name,
    required String phone,
    required String email,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final updated = _currentClient!.copyWith(
        name: name.trim(),
        phone: phone.trim(),
        email: email.trim(),
      );
      await _clientsService.updateClient(clientId, updated);
      _currentClient = updated.copyWith(id: clientId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Loads all vehicles belonging to a client into [clientVehicles]
  Future<void> loadClientVehicles(String clientId) async {
    _setLoading(true);
    try {
      _clientVehicles = await _vehiclesService.getVehiclesByClient(clientId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Clears the currently selected client
  void clearCurrentClient() {
    _currentClient = null;
    _clientVehicles = [];
    notifyListeners();
  }

  /// Clears the current error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
