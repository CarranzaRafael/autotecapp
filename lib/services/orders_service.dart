import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:autotecapp/core/constants/app_constants.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/firebase_service.dart';

/// Handles all Firestore CRUD operations for work orders
class OrdersService {
  static final OrdersService _instance = OrdersService._internal();

  factory OrdersService() => _instance;

  OrdersService._internal();

  final FirebaseService _firebase = FirebaseService();

  CollectionReference get _collection =>
      _firebase.firestore.collection(AppConstants.ordersCollection);

  /// Generates the next sequential order number (e.g. OT-042)
  Future<String> _generateOrderNumber() async {
    final snapshot = await _collection
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return '${AppConstants.orderNumberPrefix}-001';
    }

    final lastData = snapshot.docs.first.data() as Map<String, dynamic>;
    final lastNumber = lastData['orderNumber'] as String? ?? 'OT-000';
    final parts = lastNumber.split('-');
    final num = int.tryParse(parts.last) ?? 0;
    return '${AppConstants.orderNumberPrefix}-${(num + 1).toString().padLeft(3, '0')}';
  }

  /// Creates a new order document and returns its generated ID
  Future<String> createOrder(Order order) async {
    final orderNumber = await _generateOrderNumber();
    final data = order.toMap();
    data['orderNumber'] = orderNumber;
    data['createdAt'] = FieldValue.serverTimestamp();
    data['lastModified'] = FieldValue.serverTimestamp();
    final doc = await _collection.add(data);
    return doc.id;
  }

  /// Returns a single [Order] by ID, or null if not found
  Future<Order?> getOrder(String orderId) async {
    final doc = await _collection.doc(orderId).get();
    if (!doc.exists || doc.data() == null) return null;
    return Order.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  /// Returns all orders that are not delivered or cancelled
  Future<List<Order>> getActiveOrders() async {
    final snapshot = await _collection
        .where('status', whereNotIn: ['delivered', 'cancelled'])
        .orderBy('status')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((d) => Order.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  /// Returns all orders for a specific client
  Future<List<Order>> getOrdersByClient(String clientId) async {
    final snapshot = await _collection
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((d) => Order.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  /// Searches orders by plate, client name, or order number
  Future<List<Order>> searchOrders(String query) async {
    if (query.trim().isEmpty) return getActiveOrders();

    final lowerQuery = query.toLowerCase().trim();
    final snapshot = await _collection
        .orderBy('createdAt', descending: true)
        .limit(200)
        .get();

    return snapshot.docs
        .map((d) => Order.fromMap(d.id, d.data() as Map<String, dynamic>))
        .where((o) =>
            o.plate.toLowerCase().contains(lowerQuery) ||
            o.clientName.toLowerCase().contains(lowerQuery) ||
            o.orderNumber.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Updates the status of an order and appends a history entry
  Future<void> updateOrderStatus(
      String orderId, OrderStatus newStatus, String note) async {
    final historyEntry = StatusHistory(
      status: newStatus,
      date: DateTime.now(),
      note: note,
    );

    await _collection.doc(orderId).update({
      'status': newStatus.value,
      'statusHistory': FieldValue.arrayUnion([historyEntry.toMap()]),
      'lastModified': FieldValue.serverTimestamp(),
    });
  }

  /// Marks an order as delivered with works done and amount charged
  Future<void> completeOrder(
      String orderId, String worksDone, double amountCharged) async {
    final historyEntry = StatusHistory(
      status: OrderStatus.delivered,
      date: DateTime.now(),
      note: 'Orden entregada',
    );

    await _collection.doc(orderId).update({
      'status': OrderStatus.delivered.value,
      'worksDone': worksDone,
      'amountCharged': amountCharged,
      'deliveryDate': FieldValue.serverTimestamp(),
      'statusHistory': FieldValue.arrayUnion([historyEntry.toMap()]),
      'lastModified': FieldValue.serverTimestamp(),
    });
  }

  /// Adds photo URLs to an existing order
  Future<void> addPhotosToOrder(String orderId, List<String> photoUrls) async {
    await _collection.doc(orderId).update({
      'entryPhotos': FieldValue.arrayUnion(photoUrls),
      'lastModified': FieldValue.serverTimestamp(),
    });
  }

  /// Updates works done and amount charged fields
  Future<void> updateOrderDetails(
      String orderId, String worksDone, double amountCharged) async {
    await _collection.doc(orderId).update({
      'worksDone': worksDone,
      'amountCharged': amountCharged,
      'lastModified': FieldValue.serverTimestamp(),
    });
  }

  /// Cancels an order with a reason
  Future<void> cancelOrder(String orderId, String reason) async {
    final historyEntry = StatusHistory(
      status: OrderStatus.cancelled,
      date: DateTime.now(),
      note: reason,
    );

    await _collection.doc(orderId).update({
      'status': OrderStatus.cancelled.value,
      'statusHistory': FieldValue.arrayUnion([historyEntry.toMap()]),
      'lastModified': FieldValue.serverTimestamp(),
    });
  }

  /// Updates an order's photos and signature URLs after file uploads
  Future<void> updateOrderMedia(
    String orderId,
    List<String> photoUrls,
    String? receptorSigUrl,
    String? clientSigUrl,
  ) async {
    final updates = <String, dynamic>{
      'lastModified': FieldValue.serverTimestamp(),
    };
    if (photoUrls.isNotEmpty) {
      updates['entryPhotos'] = FieldValue.arrayUnion(photoUrls);
    }
    if (receptorSigUrl != null) updates['receptorSignature'] = receptorSigUrl;
    if (clientSigUrl != null) updates['clientSignature'] = clientSigUrl;
    await _collection.doc(orderId).update(updates);
  }

  /// Permanently deletes an order document
  Future<void> deleteOrder(String orderId) async {
    await _collection.doc(orderId).delete();
  }
}
