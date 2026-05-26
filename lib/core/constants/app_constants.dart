/// Application-wide constants
class AppConstants {
  static const String appName = 'App Taller AUTOTEC';

  // Firebase collections
  static const String usersCollection = 'users';
  static const String clientsCollection = 'clients';
  static const String vehiclesCollection = 'vehicles';
  static const String ordersCollection = 'orders';

  // Storage paths
  static const String photosStoragePath = 'orders/photos';
  static const String signaturesStoragePath = 'orders/signatures';

  // Order constraints
  static const int minPhotosRequired = 4;

  // Order number prefix
  static const String orderNumberPrefix = 'OT';
}
