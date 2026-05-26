import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a vehicle associated with a client
class Vehicle {
  final String id;
  final String clientId;
  final String plate; // unique identifier
  final String brand;
  final String model;
  final String year;
  final String color;
  final int mileage;
  final DateTime createdAt;
  final bool active;

  const Vehicle({
    required this.id,
    required this.clientId,
    required this.plate,
    required this.brand,
    required this.model,
    required this.year,
    required this.color,
    required this.mileage,
    required this.createdAt,
    required this.active,
  });

  /// Full description for display (e.g. "MAZDA CX5 (2022) - Rojo")
  String get description => '$brand $model ($year) - $color';

  /// Creates a Vehicle from a Firestore document map
  factory Vehicle.fromMap(String id, Map<String, dynamic> map) {
    return Vehicle(
      id: id,
      clientId: map['clientId'] ?? '',
      plate: map['plate'] ?? '',
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      year: map['year'] ?? '',
      color: map['color'] ?? '',
      mileage: map['mileage'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      active: map['active'] ?? true,
    );
  }

  /// Converts this model to a Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'plate': plate,
      'brand': brand,
      'model': model,
      'year': year,
      'color': color,
      'mileage': mileage,
      'createdAt': Timestamp.fromDate(createdAt),
      'active': active,
    };
  }

  Vehicle copyWith({
    String? id,
    String? clientId,
    String? plate,
    String? brand,
    String? model,
    String? year,
    String? color,
    int? mileage,
    DateTime? createdAt,
    bool? active,
  }) {
    return Vehicle(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      plate: plate ?? this.plate,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      color: color ?? this.color,
      mileage: mileage ?? this.mileage,
      createdAt: createdAt ?? this.createdAt,
      active: active ?? this.active,
    );
  }
}
