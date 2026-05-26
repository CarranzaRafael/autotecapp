import 'package:flutter/foundation.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/index.dart';

/// Manages the state for individual order operations and creation flow
class OrdersViewModel extends ChangeNotifier {
  final OrdersService _ordersService = OrdersService();
  final StorageService _storageService = StorageService();

  Order? _currentOrder;
  final List<Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  Order? get currentOrder => _currentOrder;
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Loads a single order into [currentOrder] by ID
  Future<void> loadOrder(String orderId) async {
    _setLoading(true);
    try {
      _currentOrder = await _ordersService.getOrder(orderId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Creates a new order and returns its Firestore ID, or null on failure
  Future<String?> createOrder(Order order) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final id = await _ordersService.createOrder(order);
      return id;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Uploads a photo file and returns its download URL, or null on failure
  Future<String?> uploadPhoto(String orderId, String filePath) async {
    try {
      return await _storageService.uploadPhoto(orderId, filePath, 'entry');
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Uploads signature bytes and returns its download URL, or null on failure
  Future<String?> uploadSignatureBytes(
      String orderId, List<int> bytes, String type) async {
    try {
      return await _storageService.uploadBytes(orderId, bytes, type);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Changes the status of [currentOrder] and reloads it
  /// Returns true on success
  Future<bool> changeStatus(String orderId, OrderStatus newStatus,
      String note) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _ordersService.updateOrderStatus(orderId, newStatus, note);
      await loadOrder(orderId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Saves works done and amount charged, reloads the order
  /// Returns true on success
  Future<bool> updateDetails(
      String orderId, String worksDone, double amount) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _ordersService.updateOrderDetails(orderId, worksDone, amount);
      await loadOrder(orderId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delivers (completes) an order, reloads it
  /// Returns true on success
  Future<bool> finishOrder(
      String orderId, String worksDone, double amount) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _ordersService.completeOrder(orderId, worksDone, amount);
      await loadOrder(orderId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Cancels an order with a reason
  /// Returns true on success
  Future<bool> cancelOrder(String orderId, String reason) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _ordersService.cancelOrder(orderId, reason);
      await loadOrder(orderId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Deletes an order permanently
  /// Returns true on success
  Future<bool> deleteOrder(String orderId) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _ordersService.deleteOrder(orderId);
      _currentOrder = null;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Searches orders by query string
  Future<List<Order>> searchOrders(String query) async {
    try {
      return await _ordersService.searchOrders(query);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Returns orders for a specific client
  Future<List<Order>> getOrdersByClient(String clientId) async {
    try {
      return await _ordersService.getOrdersByClient(clientId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Clears the current error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clears the currently loaded order
  void clearCurrentOrder() {
    _currentOrder = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
