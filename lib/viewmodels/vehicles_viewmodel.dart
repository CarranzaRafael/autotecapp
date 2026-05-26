import 'package:flutter/foundation.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/index.dart';

/// Manages vehicle lookup, creation, and update operations
class VehiclesViewModel extends ChangeNotifier {
  final VehiclesService _vehiclesService = VehiclesService();
  final ClientsService _clientsService = ClientsService();

  Vehicle? _currentVehicle;
  List<Vehicle> _vehicles = [];
  bool _isLoading = false;
  String? _errorMessage;

  Vehicle? get currentVehicle => _currentVehicle;
  List<Vehicle> get vehicles => _vehicles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Loads a single vehicle into [currentVehicle] by ID
  Future<void> loadVehicle(String vehicleId) async {
    _setLoading(true);
    try {
      _currentVehicle = await _vehiclesService.getVehicle(vehicleId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Searches for a vehicle by plate number
  /// Returns the [Vehicle] if found, null otherwise
  Future<Vehicle?> searchVehicleByPlate(String plate) async {
    _setLoading(true);
    try {
      final vehicle = await _vehiclesService.getVehicleByPlate(plate);
      _currentVehicle = vehicle;
      return vehicle;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Returns all active vehicles for a client
  Future<List<Vehicle>> getClientVehicles(String clientId) async {
    try {
      _vehicles = await _vehiclesService.getVehiclesByClient(clientId);
      notifyListeners();
      return _vehicles;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Creates a new vehicle, links it to the client, and returns its ID or null on failure
  Future<String?> createVehicle({
    required String clientId,
    required String plate,
    required String brand,
    required String model,
    required String year,
    required String color,
    required int mileage,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      // Check for duplicate plate
      final existing =
          await _vehiclesService.getVehicleByPlate(plate.toUpperCase().trim());
      if (existing != null) {
        _errorMessage = 'Ya existe un vehículo con esta placa';
        notifyListeners();
        return null;
      }

      final vehicle = Vehicle(
        id: '',
        clientId: clientId,
        plate: plate.toUpperCase().trim(),
        brand: brand.trim(),
        model: model.trim(),
        year: year.trim(),
        color: color.trim(),
        mileage: mileage,
        createdAt: DateTime.now(),
        active: true,
      );

      final vehicleId = await _vehiclesService.createVehicle(vehicle);
      await _clientsService.addVehicleToClient(clientId, vehicleId);
      _currentVehicle = vehicle.copyWith(id: vehicleId);
      return vehicleId;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates an existing vehicle's fields
  /// Returns true on success
  Future<bool> updateVehicle({
    required String vehicleId,
    required String plate,
    required String brand,
    required String model,
    required String year,
    required String color,
    required int mileage,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final updated = _currentVehicle!.copyWith(
        plate: plate.toUpperCase().trim(),
        brand: brand.trim(),
        model: model.trim(),
        year: year.trim(),
        color: color.trim(),
        mileage: mileage,
      );
      await _vehiclesService.updateVehicle(vehicleId, updated);
      _currentVehicle = updated.copyWith(id: vehicleId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Clears the currently selected vehicle
  void clearCurrentVehicle() {
    _currentVehicle = null;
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
