import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a client in the workshop system
class Client {
  final String id;
  final String name;
  final String phone;
  final String email;
  final List<String> vehicles; // vehicle IDs
  final DateTime createdAt;
  final bool active;

  const Client({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.vehicles,
    required this.createdAt,
    required this.active,
  });

  /// Creates a Client from a Firestore document map
  factory Client.fromMap(String id, Map<String, dynamic> map) {
    return Client(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      vehicles: List<String>.from(map['vehicles'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      active: map['active'] ?? true,
    );
  }

  /// Converts this model to a Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'vehicles': vehicles,
      'createdAt': Timestamp.fromDate(createdAt),
      'active': active,
    };
  }

  Client copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    List<String>? vehicles,
    DateTime? createdAt,
    bool? active,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      vehicles: vehicles ?? this.vehicles,
      createdAt: createdAt ?? this.createdAt,
      active: active ?? this.active,
    );
  }
}
