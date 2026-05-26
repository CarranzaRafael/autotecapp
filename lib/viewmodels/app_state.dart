import 'package:flutter/foundation.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/index.dart';

/// Global application state: authenticated user, active orders, loading/error
class AppState extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final OrdersService _ordersService = OrdersService();

  UserModel? _currentUser;
  List<Order> _activeOrders = [];
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  List<Order> get activeOrders => _activeOrders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  /// Attempts login and loads initial data on success
  /// Returns true on success, false on failure
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _currentUser = await _authService.login(email, password);
      if (_currentUser != null) {
        await refreshOrders();
        return true;
      }
      _errorMessage = 'No se pudo autenticar. Intente de nuevo.';
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Signs out the user and clears all state
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _activeOrders = [];
    notifyListeners();
  }

  /// Restores session from Firebase Auth on app start
  Future<void> checkCurrentUser() async {
    _setLoading(true);
    try {
      _currentUser = await _authService.getCurrentUser();
      if (_currentUser != null) {
        await refreshOrders();
      }
    } catch (_) {
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }

  /// Reloads the active orders list from Firestore
  Future<void> refreshOrders() async {
    try {
      _activeOrders = await _ordersService.getActiveOrders();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error cargando órdenes: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Updates an order's status and refreshes the list
  /// Returns true on success
  Future<bool> updateOrderStatus(
      String orderId, OrderStatus newStatus, String note) async {
    try {
      await _ordersService.updateOrderStatus(orderId, newStatus, note);
      await refreshOrders();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Completes an order (delivered) and refreshes the list
  /// Returns true on success
  Future<bool> completeOrder(
      String orderId, String worksDone, double amountCharged) async {
    try {
      await _ordersService.completeOrder(orderId, worksDone, amountCharged);
      await refreshOrders();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Searches orders across all fields (plate, client name, order number)
  Future<List<Order>> searchOrders(String query) async {
    try {
      return await _ordersService.searchOrders(query);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Returns count of orders for a given status
  int countByStatus(OrderStatus status) =>
      _activeOrders.where((o) => o.status == status).length;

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
