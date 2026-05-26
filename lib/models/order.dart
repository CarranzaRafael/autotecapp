import 'package:cloud_firestore/cloud_firestore.dart';

/// All possible states for a work order
enum OrderStatus {
  received, // Recibido
  waiting, // En espera
  straightening, // Enderezando
  painting, // Pintando
  ready, // Listo
  delivered, // Entregado
  cancelled, // Cancelado
}

/// Extensions on OrderStatus for display and serialization
extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.received:
        return 'Recibido';
      case OrderStatus.waiting:
        return 'En espera';
      case OrderStatus.straightening:
        return 'Enderezando';
      case OrderStatus.painting:
        return 'Pintando';
      case OrderStatus.ready:
        return 'Listo';
      case OrderStatus.delivered:
        return 'Entregado';
      case OrderStatus.cancelled:
        return 'Cancelado';
    }
  }

  String get value {
    switch (this) {
      case OrderStatus.received:
        return 'received';
      case OrderStatus.waiting:
        return 'waiting';
      case OrderStatus.straightening:
        return 'straightening';
      case OrderStatus.painting:
        return 'painting';
      case OrderStatus.ready:
        return 'ready';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }

  static OrderStatus fromString(String value) {
    switch (value) {
      case 'waiting':
        return OrderStatus.waiting;
      case 'straightening':
        return OrderStatus.straightening;
      case 'painting':
        return OrderStatus.painting;
      case 'ready':
        return OrderStatus.ready;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.received;
    }
  }
}

/// Vehicle reception checklist with all inspection items
class Checklist {
  // Documentos
  final bool keyIncluded;
  final bool spareTire;
  final bool keyChains;
  final bool tools;
  final bool antenna;

  // Lámparas y Exterior
  final String brokeLights;
  final String plates;
  final String rims;
  final String bolts;
  final String fenders;
  final String coverChicote;
  final String windshield;
  final String sunshadeFillets;

  // Interior
  final String radio;
  final String radioSpeakers;
  final String horn;
  final String lighter;
  final String upholsteryCondition;
  final String carpets;
  final String panelSensors;
  final String brokenWindows;
  final String tinting;

  // Funcionamiento
  final String windowsFunctionality;
  final String centralLock;
  final String wipersFunctionality;
  final String acFunctionality;
  final String dashboardLights;
  final String mirrorsFunctionality;
  final String externalLights;
  final String fogLights;
  final String interiorLights;
  final String keyControl;
  final String batteryBrand;

  // Cajuela
  final String sunroof;
  final String basket;

  // Observaciones adicionales
  final String additionalObservations;

  const Checklist({
    this.keyIncluded = false,
    this.spareTire = false,
    this.keyChains = false,
    this.tools = false,
    this.antenna = false,
    this.brokeLights = 'OK',
    this.plates = 'OK',
    this.rims = 'OK',
    this.bolts = 'OK',
    this.fenders = 'OK',
    this.coverChicote = 'OK',
    this.windshield = 'OK',
    this.sunshadeFillets = 'OK',
    this.radio = 'OK',
    this.radioSpeakers = 'OK',
    this.horn = 'OK',
    this.lighter = 'OK',
    this.upholsteryCondition = 'OK',
    this.carpets = 'OK',
    this.panelSensors = 'OK',
    this.brokenWindows = 'OK',
    this.tinting = 'OK',
    this.windowsFunctionality = 'OK',
    this.centralLock = 'OK',
    this.wipersFunctionality = 'OK',
    this.acFunctionality = 'OK',
    this.dashboardLights = 'OK',
    this.mirrorsFunctionality = 'OK',
    this.externalLights = 'OK',
    this.fogLights = 'OK',
    this.interiorLights = 'OK',
    this.keyControl = 'OK',
    this.batteryBrand = '',
    this.sunroof = 'OK',
    this.basket = 'OK',
    this.additionalObservations = '',
  });

  /// Creates a Checklist from a Firestore map
  factory Checklist.fromMap(Map<String, dynamic> map) {
    return Checklist(
      keyIncluded: map['keyIncluded'] ?? false,
      spareTire: map['spareTire'] ?? false,
      keyChains: map['keyChains'] ?? false,
      tools: map['tools'] ?? false,
      antenna: map['antenna'] ?? false,
      brokeLights: map['brokeLights'] ?? 'OK',
      plates: map['plates'] ?? 'OK',
      rims: map['rims'] ?? 'OK',
      bolts: map['bolts'] ?? 'OK',
      fenders: map['fenders'] ?? 'OK',
      coverChicote: map['coverChicote'] ?? 'OK',
      windshield: map['windshield'] ?? 'OK',
      sunshadeFillets: map['sunshadeFillets'] ?? 'OK',
      radio: map['radio'] ?? 'OK',
      radioSpeakers: map['radioSpeakers'] ?? 'OK',
      horn: map['horn'] ?? 'OK',
      lighter: map['lighter'] ?? 'OK',
      upholsteryCondition: map['upholsteryCondition'] ?? 'OK',
      carpets: map['carpets'] ?? 'OK',
      panelSensors: map['panelSensors'] ?? 'OK',
      brokenWindows: map['brokenWindows'] ?? 'OK',
      tinting: map['tinting'] ?? 'OK',
      windowsFunctionality: map['windowsFunctionality'] ?? 'OK',
      centralLock: map['centralLock'] ?? 'OK',
      wipersFunctionality: map['wipersFunctionality'] ?? 'OK',
      acFunctionality: map['acFunctionality'] ?? 'OK',
      dashboardLights: map['dashboardLights'] ?? 'OK',
      mirrorsFunctionality: map['mirrorsFunctionality'] ?? 'OK',
      externalLights: map['externalLights'] ?? 'OK',
      fogLights: map['fogLights'] ?? 'OK',
      interiorLights: map['interiorLights'] ?? 'OK',
      keyControl: map['keyControl'] ?? 'OK',
      batteryBrand: map['batteryBrand'] ?? '',
      sunroof: map['sunroof'] ?? 'OK',
      basket: map['basket'] ?? 'OK',
      additionalObservations: map['additionalObservations'] ?? '',
    );
  }

  /// Converts this checklist to a Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'keyIncluded': keyIncluded,
      'spareTire': spareTire,
      'keyChains': keyChains,
      'tools': tools,
      'antenna': antenna,
      'brokeLights': brokeLights,
      'plates': plates,
      'rims': rims,
      'bolts': bolts,
      'fenders': fenders,
      'coverChicote': coverChicote,
      'windshield': windshield,
      'sunshadeFillets': sunshadeFillets,
      'radio': radio,
      'radioSpeakers': radioSpeakers,
      'horn': horn,
      'lighter': lighter,
      'upholsteryCondition': upholsteryCondition,
      'carpets': carpets,
      'panelSensors': panelSensors,
      'brokenWindows': brokenWindows,
      'tinting': tinting,
      'windowsFunctionality': windowsFunctionality,
      'centralLock': centralLock,
      'wipersFunctionality': wipersFunctionality,
      'acFunctionality': acFunctionality,
      'dashboardLights': dashboardLights,
      'mirrorsFunctionality': mirrorsFunctionality,
      'externalLights': externalLights,
      'fogLights': fogLights,
      'interiorLights': interiorLights,
      'keyControl': keyControl,
      'batteryBrand': batteryBrand,
      'sunroof': sunroof,
      'basket': basket,
      'additionalObservations': additionalObservations,
    };
  }

  Checklist copyWith({
    bool? keyIncluded,
    bool? spareTire,
    bool? keyChains,
    bool? tools,
    bool? antenna,
    String? brokeLights,
    String? plates,
    String? rims,
    String? bolts,
    String? fenders,
    String? coverChicote,
    String? windshield,
    String? sunshadeFillets,
    String? radio,
    String? radioSpeakers,
    String? horn,
    String? lighter,
    String? upholsteryCondition,
    String? carpets,
    String? panelSensors,
    String? brokenWindows,
    String? tinting,
    String? windowsFunctionality,
    String? centralLock,
    String? wipersFunctionality,
    String? acFunctionality,
    String? dashboardLights,
    String? mirrorsFunctionality,
    String? externalLights,
    String? fogLights,
    String? interiorLights,
    String? keyControl,
    String? batteryBrand,
    String? sunroof,
    String? basket,
    String? additionalObservations,
  }) {
    return Checklist(
      keyIncluded: keyIncluded ?? this.keyIncluded,
      spareTire: spareTire ?? this.spareTire,
      keyChains: keyChains ?? this.keyChains,
      tools: tools ?? this.tools,
      antenna: antenna ?? this.antenna,
      brokeLights: brokeLights ?? this.brokeLights,
      plates: plates ?? this.plates,
      rims: rims ?? this.rims,
      bolts: bolts ?? this.bolts,
      fenders: fenders ?? this.fenders,
      coverChicote: coverChicote ?? this.coverChicote,
      windshield: windshield ?? this.windshield,
      sunshadeFillets: sunshadeFillets ?? this.sunshadeFillets,
      radio: radio ?? this.radio,
      radioSpeakers: radioSpeakers ?? this.radioSpeakers,
      horn: horn ?? this.horn,
      lighter: lighter ?? this.lighter,
      upholsteryCondition: upholsteryCondition ?? this.upholsteryCondition,
      carpets: carpets ?? this.carpets,
      panelSensors: panelSensors ?? this.panelSensors,
      brokenWindows: brokenWindows ?? this.brokenWindows,
      tinting: tinting ?? this.tinting,
      windowsFunctionality: windowsFunctionality ?? this.windowsFunctionality,
      centralLock: centralLock ?? this.centralLock,
      wipersFunctionality: wipersFunctionality ?? this.wipersFunctionality,
      acFunctionality: acFunctionality ?? this.acFunctionality,
      dashboardLights: dashboardLights ?? this.dashboardLights,
      mirrorsFunctionality: mirrorsFunctionality ?? this.mirrorsFunctionality,
      externalLights: externalLights ?? this.externalLights,
      fogLights: fogLights ?? this.fogLights,
      interiorLights: interiorLights ?? this.interiorLights,
      keyControl: keyControl ?? this.keyControl,
      batteryBrand: batteryBrand ?? this.batteryBrand,
      sunroof: sunroof ?? this.sunroof,
      basket: basket ?? this.basket,
      additionalObservations:
          additionalObservations ?? this.additionalObservations,
    );
  }
}

/// Represents a single status change event in an order's history
class StatusHistory {
  final OrderStatus status;
  final DateTime date;
  final String note;

  const StatusHistory({
    required this.status,
    required this.date,
    required this.note,
  });

  /// Creates a StatusHistory from a Firestore map
  factory StatusHistory.fromMap(Map<String, dynamic> map) {
    return StatusHistory(
      status: OrderStatusExtension.fromString(map['status'] ?? 'received'),
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: map['note'] ?? '',
    );
  }

  /// Converts this entry to a Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'status': status.value,
      'date': Timestamp.fromDate(date),
      'note': note,
    };
  }
}

/// Represents a vehicle work order
class Order {
  final String id;
  final String orderNumber; // e.g. OT-001
  final String clientId;
  final String vehicleId;
  final String plate; // denormalized for fast display
  final String clientName; // denormalized
  final String vehicleModel; // denormalized
  final DateTime entryDate;
  final int mileage;
  final OrderStatus status;
  final String generalObservations;
  final Checklist checklist;
  final List<String> entryPhotos; // Storage URLs
  final String? receptorSignature; // Storage URL
  final String? clientSignature; // Storage URL
  final String? worksDone;
  final double? amountCharged;
  final DateTime? deliveryDate;
  final List<StatusHistory> statusHistory;
  final DateTime createdAt;
  final DateTime lastModified;

  const Order({
    required this.id,
    required this.orderNumber,
    required this.clientId,
    required this.vehicleId,
    required this.plate,
    required this.clientName,
    required this.vehicleModel,
    required this.entryDate,
    required this.mileage,
    required this.status,
    required this.generalObservations,
    required this.checklist,
    required this.entryPhotos,
    this.receptorSignature,
    this.clientSignature,
    this.worksDone,
    this.amountCharged,
    this.deliveryDate,
    required this.statusHistory,
    required this.createdAt,
    required this.lastModified,
  });

  /// Creates an Order from a Firestore document map
  factory Order.fromMap(String id, Map<String, dynamic> map) {
    return Order(
      id: id,
      orderNumber: map['orderNumber'] ?? '',
      clientId: map['clientId'] ?? '',
      vehicleId: map['vehicleId'] ?? '',
      plate: map['plate'] ?? '',
      clientName: map['clientName'] ?? '',
      vehicleModel: map['vehicleModel'] ?? '',
      entryDate: (map['entryDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      mileage: map['mileage'] ?? 0,
      status: OrderStatusExtension.fromString(map['status'] ?? 'received'),
      generalObservations: map['generalObservations'] ?? '',
      checklist: Checklist.fromMap(
          (map['checklist'] as Map<String, dynamic>?) ?? {}),
      entryPhotos: List<String>.from(map['entryPhotos'] ?? []),
      receptorSignature: map['receptorSignature'],
      clientSignature: map['clientSignature'],
      worksDone: map['worksDone'],
      amountCharged: (map['amountCharged'] as num?)?.toDouble(),
      deliveryDate: (map['deliveryDate'] as Timestamp?)?.toDate(),
      statusHistory: (map['statusHistory'] as List<dynamic>?)
              ?.map((e) =>
                  StatusHistory.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastModified:
          (map['lastModified'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Converts this order to a Firestore-compatible map
  Map<String, dynamic> toMap() {
    return {
      'orderNumber': orderNumber,
      'clientId': clientId,
      'vehicleId': vehicleId,
      'plate': plate,
      'clientName': clientName,
      'vehicleModel': vehicleModel,
      'entryDate': Timestamp.fromDate(entryDate),
      'mileage': mileage,
      'status': status.value,
      'generalObservations': generalObservations,
      'checklist': checklist.toMap(),
      'entryPhotos': entryPhotos,
      'receptorSignature': receptorSignature,
      'clientSignature': clientSignature,
      'worksDone': worksDone,
      'amountCharged': amountCharged,
      'deliveryDate':
          deliveryDate != null ? Timestamp.fromDate(deliveryDate!) : null,
      'statusHistory': statusHistory.map((e) => e.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'lastModified': Timestamp.fromDate(lastModified),
    };
  }

  Order copyWith({
    String? id,
    String? orderNumber,
    String? clientId,
    String? vehicleId,
    String? plate,
    String? clientName,
    String? vehicleModel,
    DateTime? entryDate,
    int? mileage,
    OrderStatus? status,
    String? generalObservations,
    Checklist? checklist,
    List<String>? entryPhotos,
    String? receptorSignature,
    String? clientSignature,
    String? worksDone,
    double? amountCharged,
    DateTime? deliveryDate,
    List<StatusHistory>? statusHistory,
    DateTime? createdAt,
    DateTime? lastModified,
  }) {
    return Order(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      clientId: clientId ?? this.clientId,
      vehicleId: vehicleId ?? this.vehicleId,
      plate: plate ?? this.plate,
      clientName: clientName ?? this.clientName,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      entryDate: entryDate ?? this.entryDate,
      mileage: mileage ?? this.mileage,
      status: status ?? this.status,
      generalObservations: generalObservations ?? this.generalObservations,
      checklist: checklist ?? this.checklist,
      entryPhotos: entryPhotos ?? this.entryPhotos,
      receptorSignature: receptorSignature ?? this.receptorSignature,
      clientSignature: clientSignature ?? this.clientSignature,
      worksDone: worksDone ?? this.worksDone,
      amountCharged: amountCharged ?? this.amountCharged,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      statusHistory: statusHistory ?? this.statusHistory,
      createdAt: createdAt ?? this.createdAt,
      lastModified: lastModified ?? this.lastModified,
    );
  }
}
