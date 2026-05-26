# PROJECT_CONTEXT.md
## App Taller AUTOTEC - Guía Completa para Claude Code

---

## 📋 DESCRIPCIÓN DEL PROYECTO

**Nombre:** App Taller AUTOTEC  
**Objetivo:** App móvil para administrar recepción y seguimiento de vehículos en un taller de enderezado, pintura y mecánica.

**Features Principales:**
- Sistema de login con Firebase Auth
- Recibir vehículos con checklist digital completo
- Cambiar estado de órdenes (7 estados diferentes)
- Tomar fotos y capturar firmas digitales
- Buscar órdenes por placa, cliente o número
- Ver historial completo de clientes

**Stack Tecnológico:**
- Flutter (UI)
- Firebase (Firestore, Auth, Storage)
- Provider (State Management)
- Patrón: MVVM + Clean Architecture

---

## 🏗️ ARQUITECTURA COMPLETA DEL PROYECTO

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── utils/
│       └── validators.dart
│
├── models/
│   ├── user.dart
│   ├── client.dart
│   ├── vehicle.dart
│   ├── order.dart
│   └── index.dart (exporta todos)
│
├── services/
│   ├── firebase_service.dart (Singleton base)
│   ├── auth_service.dart
│   ├── clients_service.dart
│   ├── vehicles_service.dart
│   ├── orders_service.dart
│   ├── storage_service.dart
│   └── index.dart (exporta todos)
│
├── viewmodels/
│   ├── app_state.dart (Estado global)
│   ├── orders_viewmodel.dart
│   ├── clients_viewmodel.dart
│   ├── vehicles_viewmodel.dart
│   └── index.dart (exporta todos)
│
├── screens/
│   ├── auth/
│   │   └── login_screen.dart
│   ├── dashboard/
│   │   └── dashboard_screen.dart
│   ├── orders/
│   │   ├── nueva_orden/
│   │   │   ├── paso1_cliente.dart
│   │   │   ├── paso2_vehiculo.dart
│   │   │   └── paso3_recepcion.dart
│   │   ├── detalle_orden.dart
│   │   └── lista_ordenes.dart
│   └── clientes/
│       └── lista_clientes.dart
│
├── widgets/
│   ├── orden_card.dart
│   ├── estado_badge.dart
│   ├── checklist_item.dart
│   ├── firma_pad.dart
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   └── image_picker_widget.dart
│
├── main.dart
└── firebase_options.dart (Auto-generado por flutterfire)
```

---

## 📚 MODELOS (ENTITIES)

### User Model
```dart
class User {
  final String id;
  final String name;
  final String email;
  final String role; // 'admin' or 'receptionist'
  final bool active;
  final DateTime createdAt;
  
  // Métodos: fromMap(), toMap()
}
```

### Client Model
```dart
class Client {
  final String id;
  final String name;
  final String phone;
  final String email;
  final List<String> vehicles; // vehicle IDs
  final DateTime createdAt;
  final bool active;
  
  // Métodos: fromMap(), toMap()
}
```

### Vehicle Model
```dart
class Vehicle {
  final String id;
  final String clientId;
  final String plate; // unique
  final String brand;
  final String model;
  final String year;
  final String color;
  final int mileage;
  final DateTime createdAt;
  final bool active;
  
  // Métodos: fromMap(), toMap()
}
```

### Order Model (COMPLEJO)
```dart
enum OrderStatus {
  received,      // 🔵 Recibido
  waiting,       // ⏸️ En espera
  straightening, // 🔨 Enderezando
  painting,      // 🎨 Pintando
  ready,         // 🟢 Listo
  delivered,     // ⚫ Entregado
  cancelled,     // 🔴 Cancelado
}

class Checklist {
  // DOCUMENTOS
  bool keyIncluded;
  bool spareTire;
  bool keyChains;
  bool tools;
  bool antenna;
  
  // LÁMPARAS Y EXTERIOR
  String brokeLights;    // "OK" o descripción
  String plates;
  String rims;
  String bolts;
  String fenders;
  String coverChicote;
  String windshield;
  String sunshadeFillets;
  
  // INTERIOR
  String radio;
  String radioSpeakers;
  String horn;
  String lighter;
  String upholsteryCondition;
  String carpets;
  String panelSensors;
  String brokenWindows;
  String tinting;
  
  // FUNCIONAMIENTO
  String windowsFunctionality;
  String centralLock;
  String wipersFunctionality;
  String acFunctionality;
  String dashboardLights;
  String mirrorsFunctionality;
  String externalLights;
  String fogLights;
  String interiorLights;
  String keyControl;
  String batteryBrand;
  
  // CAJUELA
  String sunroof;
  String basket;
  
  // OBSERVACIONES
  String additionalObservations;
  
  // Métodos: fromMap(), toMap()
}

class StatusHistory {
  final OrderStatus status;
  final DateTime date;
  final String note;
  
  // Métodos: fromMap(), toMap()
}

class Order {
  final String id;
  final String orderNumber; // OT-001, OT-002, etc.
  final String clientId;
  final String vehicleId;
  final String plate;        // denormalized
  final String clientName;   // denormalized
  final String vehicleModel; // denormalized
  
  final DateTime entryDate;
  final int mileage;
  
  final OrderStatus status;
  final String generalObservations;
  final Checklist checklist;
  
  final List<String> entryPhotos; // URLs from Storage
  final String? receptorSignature; // URL
  final String? clientSignature;   // URL
  
  final String? worksDone;
  final double? amountCharged;
  final DateTime? deliveryDate;
  
  final List<StatusHistory> statusHistory;
  
  final DateTime createdAt;
  final DateTime lastModified;
  
  // Métodos: fromMap(), toMap()
}
```

---

## 🔧 SERVICIOS (FIREBASE LOGIC)

### FirebaseService (Singleton base)
```dart
// Proporciona acceso a Firestore, Auth, Storage
// Un punto central para todas las conexiones
```

### AuthService (Singleton)
```dart
Future<User?> login(String email, String password)
Future<void> logout()
Future<User?> getCurrentUser()
```

### ClientsService (Singleton)
```dart
Future<String> createClient(Client client)
Future<Client?> getClient(String clientId)
Future<List<Client>> getAllClients()
Future<List<Client>> searchClients(String query)
Future<void> updateClient(String clientId, Client client)
Future<void> deactivateClient(String clientId)
```

### VehiclesService (Singleton)
```dart
Future<String> createVehicle(Vehicle vehicle)
Future<Vehicle?> getVehicle(String vehicleId)
Future<List<Vehicle>> getVehiclesByClient(String clientId)
Future<Vehicle?> getVehicleByPlate(String plate)
Future<void> updateVehicle(String vehicleId, Vehicle vehicle)
Future<void> deactivateVehicle(String vehicleId)
```

### OrdersService (Singleton)
```dart
Future<String> _generateOrderNumber()
Future<String> createOrder(Order order)
Future<Order?> getOrder(String orderId)
Future<List<Order>> getActiveOrders()
Future<List<Order>> getOrdersByClient(String clientId)
Future<List<Order>> searchOrders(String query)
Future<void> updateOrderStatus(String orderId, OrderStatus newStatus, String note)
Future<void> completeOrder(String orderId, String worksDone, double amountCharged)
Future<void> addPhotosToOrder(String orderId, List<String> photoUrls)
Future<void> cancelOrder(String orderId, String reason)
```

### StorageService (Singleton)
```dart
Future<String> uploadPhoto(String orderId, String filePath, String type)
Future<String> uploadSignature(String orderId, String filePath, String type)
Future<void> deletePhoto(String photoUrl)
Future<void> deleteSignature(String signatureUrl)
Future<String> getPhotoUrl(String orderId, String photoPath)
```

---

## 🎯 VIEWMODELS (STATE MANAGEMENT)

### AppState (Global - extends ChangeNotifier)
**Responsabilidades:** Usuario logueado, órdenes activas, navegación global

```dart
// Getters
User? currentUser
List<Order> activeOrders
bool isLoading
String? errorMessage
bool isLoggedIn

// Métodos
Future<bool> login(String email, String password)
Future<void> logout()
Future<void> checkCurrentUser()
Future<void> refreshOrders()
Future<bool> updateOrderStatus(String orderId, OrderStatus newStatus, String note)
Future<bool> completeOrder(String orderId, String worksDone, double amountCharged)
Future<List<Order>> searchOrders(String query)
void clearError()
```

### OrdersViewModel (extends ChangeNotifier)
```dart
// Getters
Order? currentOrder
List<Order> orders
bool isLoading
String? errorMessage

// Métodos
Future<void> loadOrder(String orderId)
Future<String?> createOrder(Order order)
Future<String?> uploadPhoto(String orderId, String filePath)
Future<String?> uploadSignature(String orderId, String filePath, String type)
Future<bool> changeStatus(OrderStatus newStatus, String note)
Future<bool> finishOrder(String worksDone, double amount)
Future<bool> cancelOrder(String reason)
Future<List<Order>> searchOrders(String query)
Future<List<Order>> getOrdersByClient(String clientId)
void clearError()
void clearCurrentOrder()
```

### ClientsViewModel (extends ChangeNotifier)
```dart
// Getters
Client? currentClient
List<Client> clients
List<Vehicle> clientVehicles
bool isLoading
String? errorMessage

// Métodos
Future<void> loadAllClients()
Future<void> loadClient(String clientId)
Future<List<Client>> searchClients(String query)
Future<String?> createClient({required String name, required String phone, required String email})
Future<bool> updateClient({required String clientId, required String name, required String phone, required String email})
Future<void> loadClientVehicles(String clientId)
void clearCurrentClient()
void clearError()
```

### VehiclesViewModel (extends ChangeNotifier)
```dart
// Getters
Vehicle? currentVehicle
List<Vehicle> vehicles
bool isLoading
String? errorMessage

// Métodos
Future<void> loadVehicle(String vehicleId)
Future<Vehicle?> searchVehicleByPlate(String plate)
Future<List<Vehicle>> getClientVehicles(String clientId)
Future<String?> createVehicle({required String clientId, required String plate, required String brand, required String model, required String year, required String color, required int mileage})
Future<bool> updateVehicle({required String vehicleId, required String plate, required String brand, required String model, required String year, required String color, required int mileage})
void clearCurrentVehicle()
void clearError()
```

---

## 📱 PANTALLAS (SCREENS)

### 1. LoginScreen ✅ (YA EXISTE)
**Archivo:** `lib/screens/auth/login_screen.dart`

**Componentes:**
- TextField para email
- TextField para password
- Botón "Ingresar"
- Mensaje de error si falla
- Spinner durante carga

**ViewModel:** AppState

---

### 2. DashboardScreen 🔴 (POR CREAR)
**Archivo:** `lib/screens/dashboard/dashboard_screen.dart`

**Componentes:**
- AppBar con:
  - Título "Dashboard"
  - Nombre del usuario
  - Botón logout
- Resumen de órdenes (6 cards):
  - 🔵 Recibidas: X
  - ⏸️ En espera: X
  - 🔨 Enderezando: X
  - 🎨 Pintando: X
  - 🟢 Listos: X
  - Total activas: X
- Buscador rápido (top)
  - Buscar por placa, cliente o número
  - Resultados en tiempo real
- Lista de órdenes (OrdenCards)
  - Scroll vertical
  - Pull-to-refresh
- FloatingActionButton ➕
  - Navega a Paso1ClienteScreen

**ViewModel:** AppState, OrdersViewModel

---

### 3. Paso1ClienteScreen 🔴 (POR CREAR)
**Archivo:** `lib/screens/orders/nueva_orden/paso1_cliente.dart`

**Componentes:**
- AppBar: "Nueva Orden - Paso 1/3"
- Buscador de cliente
  - TextField con debounce
  - Busca por nombre o teléfono
- Lista de clientes encontrados
  - Tap para seleccionar
- Botón "Crear nuevo cliente"
  - Abre diálogo con:
    - TextField nombre
    - TextField teléfono
    - TextField email
    - Botón guardar
- Botón "Siguiente" (habilitado si cliente seleccionado)
- Botón "Cancelar"

**ViewModel:** ClientsViewModel

**Validaciones:**
- Cliente requerido

**Navegación:**
- Siguiente → Paso2VehiculoScreen (pasa clientId)
- Cancelar → Dashboard

---

### 4. Paso2VehiculoScreen 🔴 (POR CREAR)
**Archivo:** `lib/screens/orders/nueva_orden/paso2_vehiculo.dart`

**Componentes:**
- AppBar: "Nueva Orden - Paso 2/3"
- Resumen cliente (read-only)
- **Opción A: Si cliente tiene vehículos**
  - RadioButton list de vehículos
  - Botón "Registrar nuevo vehículo"
- **Opción B: Si es cliente nuevo**
  - Form con campos:
    - Placa (requerido)
    - Marca (requerido)
    - Modelo (requerido)
    - Año (requerido)
    - Color
    - Kilometraje (número)
  - Botón "Registrar"
- Botón "Siguiente" (habilitado si vehículo seleccionado)
- Botón "Atrás"

**ViewModel:** VehiclesViewModel, ClientsViewModel

**Validaciones:**
- Placa requerida y única
- Todos los campos requeridos
- Kilometraje debe ser número

**Navegación:**
- Siguiente → Paso3RecepcionScreen (pasa vehicleId)
- Atrás → Paso1ClienteScreen

---

### 5. Paso3RecepcionScreen 🔴 (POR CREAR)
**Archivo:** `lib/screens/orders/nueva_orden/paso3_recepcion.dart`

**Componentes (scrollable):**
- AppBar: "Nueva Orden - Paso 3/3"
- Resumen (read-only):
  - Cliente, Vehículo, Fecha/Hora, Km
- **Sección CHECKLIST:**
  - **Documentos** (expandible):
    - ChecklistItem para cada uno (checkbox)
  - **Lámparas y Exterior** (expandible):
    - ChecklistItem para cada uno (text field)
  - **Interior** (expandible):
    - ChecklistItem para cada uno (text field)
  - **Funcionamiento** (expandible):
    - ChecklistItem para cada uno (text field)
  - **Cajuela** (expandible):
    - ChecklistItem para cada uno (text field)
  - **Observaciones generales:**
    - TextArea grande
- **Sección FOTOS:**
  - Botón "Tomar foto"
  - Botón "Subir foto"
  - Galería de fotos (grid)
  - Contador: "X/4 fotos mínimo"
  - Botón X en cada foto para eliminar
- **Sección FIRMAS:**
  - "Firma del Receptor"
    - FirmaPad
    - Botones: Limpiar, Confirmar
  - "Firma del Cliente"
    - FirmaPad
    - Botones: Limpiar, Confirmar
- Botón "Crear Orden" (habilitado si:
  - Mínimo 4 fotos ✅
  - Ambas firmas ✅
  - Checklist completo)
- Botón "Atrás"

**ViewModel:** OrdersViewModel, StorageService

**Validaciones:**
- Mínimo 4 fotos requeridas
- Ambas firmas obligatorias
- Checklist debe estar completo

**Flujo al guardar:**
1. Sube fotos a Storage → obtiene URLs
2. Sube firmas a Storage → obtiene URLs
3. Crea Order en Firestore
4. Muestra "Orden creada exitosamente: OT-XXX"
5. Navega a DashboardScreen

**Navegación:**
- Atrás → Paso2VehiculoScreen

---

### 6. DetalleOrdenScreen 🔴 (POR CREAR)
**Archivo:** `lib/screens/orders/detalle_orden.dart`

**Componentes (scrollable):**
- AppBar: 
  - "OT-045" (número de orden)
  - Menu: Eliminar (solo admin)
- **Información General:**
  - Cliente: nombre, teléfono
  - Vehículo: placa, marca, modelo, color
  - Fecha ingreso, Kilometraje
- **Cambiar Estado:**
  - Dropdown con estados
  - Al cambiar: TextArea para "Nota"
  - Botón "Confirmar cambio"
- **Checklist (read-only, expandible):**
  - Muestra todo igual que en recepción
  - Colores: verde si OK, rojo si hay daño
- **Galería de fotos:**
  - Grid de fotos
  - Tap para ver en full screen
- **Trabajos realizados:**
  - TextArea editable
  - Placeholder: "Ej: Enderezado faro izquierdo, pintura bumper"
- **Monto cobrado:**
  - TextField número
  - Decimales permitidos
- **Historial de estados:**
  - Timeline con todos los cambios
  - Muestra: estado, fecha, hora, nota
- **Botones:**
  - "Guardar" (actualiza trabajos y monto)
  - "Eliminar" (solo admin, solo si estado != entregado)

**ViewModel:** OrdersViewModel, AppState

**Navegación:**
- Atrás → DashboardScreen o ListaOrdenesScreen (depende de dónde vino)

---

### 7. ListaOrdenesScreen 🔴 (POR CREAR)
**Archivo:** `lib/screens/orders/lista_ordenes.dart`

**Componentes:**
- AppBar: "Mis Órdenes"
- Buscador (placa, cliente, número)
- Filtros (Chips):
  - Todos
  - Recibidas
  - En espera
  - Enderezando
  - Pintando
  - Listos
  - Entregadas
- Lista de OrdenCards (filtradas)
- Pull-to-refresh

**ViewModel:** AppState, OrdersViewModel

**Navegación:**
- Tap orden → DetalleOrdenScreen

---

### 8. ListaClientesScreen 🔴 (POR CREAR)
**Archivo:** `lib/screens/clientes/lista_clientes.dart`

**Componentes:**
- AppBar: "Clientes"
- Buscador (nombre o teléfono)
- Lista de clientes:
  - Nombre
  - Teléfono
  - Cantidad de vehículos
  - Última orden (fecha)
- Tap en cliente:
  - Abre DetalleClienteDialog con:
    - Info del cliente
    - Lista de vehículos
    - Historial de órdenes
    - Botón "Nueva orden con este cliente"

**ViewModel:** ClientsViewModel, OrdersViewModel

---

## 🎨 WIDGETS REUTILIZABLES

### OrdenCard
```dart
// Props:
// - Order order
// - VoidCallback onTap

// Muestra:
// - Número de orden (OT-045)
// - Placa y marca/modelo (P-686147 | MAZDA CX5)
// - Cliente
// - Estado con color y badge
// - Fecha ingreso
```

### EstadoBadge
```dart
// Props:
// - OrderStatus status

// Muestra: Color + icono + texto
// Recibido (🔵 Blue), En espera (⏸️ Orange), etc.
```

### ChecklistItem
```dart
// Props:
// - String label
// - dynamic value (bool o String)
// - Function(dynamic) onChanged

// Renderiza:
// - Si bool: Checkbox
// - Si String: TextField
```

### FirmaPad
```dart
// Props:
// - Function(String) onSave (recibe base64 de firma)
// - String label

// Muestra:
// - Canvas para dibujar
// - Botón "Limpiar"
// - Botón "Confirmar"
```

### CustomButton
```dart
// Props:
// - String label
// - VoidCallback onPressed
// - bool isLoading (default: false)
// - Color color (default: primary)
// - double width (default: max)

// Muestra botón con spinner si isLoading
```

### CustomTextField
```dart
// Props:
// - String label
// - String hint
// - TextEditingController controller
// - String? Function(String?)? validator
// - TextInputType keyboardType
// - int maxLines (default: 1)
// - bool obscureText (default: false)

// Muestra TextField con validación en tiempo real
```

### ImagePickerWidget
```dart
// Props:
// - List<String> imageUrls (URLs o paths)
// - Function(String) onImagePicked
// - Function(String) onImageRemoved
// - int minImages (default: 1)

// Muestra:
// - Grid de imágenes
// - Botón "Tomar foto" y "Galería"
// - Botón X para eliminar
```

---

## 🎨 THEME Y COLORES

### Paleta Principal
```dart
Primary: #2196F3 (Blue)
Secondary: #03DAC6 (Teal)
Error: #B00020 (Red)
Background: #FFFFFF
Surface: #F5F5F5
```

### Estados de Orden (Colors)
```dart
received:      #2196F3 (🔵 Blue)
waiting:       #FF9800 (⏸️ Orange)
straightening: #9C27B0 (🔨 Purple)
painting:      #00BCD4 (🎨 Cyan)
ready:         #4CAF50 (🟢 Green)
delivered:     #757575 (⚫ Grey)
cancelled:     #F44336 (🔴 Red)
```

### Typography
```dart
Headline1: 32pt, Bold
Headline2: 28pt, Bold
Subtitle1: 16pt, Medium
Subtitle2: 14pt, Medium
Body1: 14pt, Regular
Body2: 12pt, Regular
Button: 14pt, Medium
Caption: 10pt, Regular
```

---

## ✅ ESTÁNDARES DE CÓDIGO

### 1. Imports (en orden)
```dart
// Dart
import 'dart:io';

// Flutter
import 'package:flutter/material.dart';

// Packages
import 'package:provider/provider.dart';

// Project
import 'package:app_taller_autotec/models/index.dart';
```

### 2. Nomenclatura
- Archivos: `snake_case`
- Clases: `PascalCase`
- Variables: `camelCase`
- Constantes: `camelCase` con prefijo `k` (ej: `kPrimaryColor`)
- Booleanos: `isXxx`, `hasXxx`, `shouldXxx`

### 3. Estructura de Screens
```dart
class MyScreen extends StatefulWidget {
  const MyScreen({Key? key}) : super(key: key);
  
  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  /// Documentación de qué hace la pantalla
  
  @override
  void initState() {
    super.initState();
    // Cargar datos aquí
  }
  
  @override
  void dispose() {
    // Limpiar aquí
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ...
    );
  }
}
```

### 4. Documentación
```dart
/// Descripción breve de qué hace el método
/// Información adicional importante
/// Retorna: qué retorna
Future<void> myMethod() async {
  // Comentarios para lógica compleja
}
```

### 5. Error Handling
```dart
try {
  // código
  notifyListeners();
} catch (e) {
  _errorMessage = e.toString();
  notifyListeners();
} finally {
  _setLoading(false);
}
```

---

## 🗄️ FIREBASE COLLECTIONS

### users/
```
{
  name: string
  email: string
  role: 'admin' | 'receptionist'
  active: boolean
  createdAt: timestamp
}
```

### clients/
```
{
  name: string
  phone: string
  email: string
  vehicles: [string] // IDs
  active: boolean
  createdAt: timestamp
}
```

### vehicles/
```
{
  clientId: string (reference)
  plate: string (unique)
  brand: string
  model: string
  year: string
  color: string
  mileage: number
  active: boolean
  createdAt: timestamp
}
```

### orders/
```
{
  orderNumber: string
  clientId: string
  vehicleId: string
  plate: string
  clientName: string
  vehicleModel: string
  entryDate: timestamp
  mileage: number
  status: string
  generalObservations: string
  checklist: object (Checklist)
  entryPhotos: [string] // URLs
  receptorSignature: string (URL)
  clientSignature: string (URL)
  worksDone: string
  amountCharged: number
  deliveryDate: timestamp
  statusHistory: [{status, date, note}]
  createdAt: timestamp
  lastModified: timestamp
}
```

---

## 🚀 PRIORIDAD DE DESARROLLO

1. ✅ **Models** (User, Client, Vehicle, Order, Checklist, StatusHistory)
2. ✅ **Services** (Firebase, Auth, Clients, Vehicles, Orders, Storage)
3. ✅ **ViewModels** (AppState, Orders, Clients, Vehicles)
4. ✅ **Login Screen** (ya existe)
5. 🔴 **Widgets reutilizables** (todos)
6. 🔴 **Dashboard Screen**
7. 🔴 **Nueva Orden - 3 Pasos**
8. 🔴 **Detalle Orden**
9. 🔴 **Listas (Órdenes, Clientes)**
10. 🔴 **Routing / Navegación**
11. 🔴 **Testing & Refinamiento**

---

## 📝 REGLAS IMPORTANTES

1. **Siempre validar input** del usuario
2. **Siempre usar try-catch** en operaciones async
3. **Siempre llamar notifyListeners()** en ViewModels
4. **Siempre mostrar spinners** durante carga
5. **Siempre manejar errores** con mensajes claros
6. **Usar `///` para documentación pública**
7. **Nombres descriptivos** en variables y métodos
8. **Componentes pequeños** en widgets/
9. **No repetir código** - reutilizar widgets
10. **Tests** cuando sea posible

---

## 🔐 RESTRICCIONES Y LIMITACIONES

- ✅ Permitido: Crear archivos, modificar código existente
- ✅ Permitido: Instalar paquetes con `flutter pub add`
- ❌ No eliminar: Models, Services, ViewModels existentes
- ❌ No cambiar: Estructura base del proyecto
- ✅ Permitido: Mejorar código existente
- ⚠️ Avisar si: Necesitas instalar un paquete no listado

---

## 🎯 OBJETIVO FINAL

Crear una app funcional con:
- ✅ Login y autenticación
- ✅ Recepción de vehículos con checklist
- ✅ 7 estados diferentes de órdenes
- ✅ Fotos y firmas digitales
- ✅ Búsqueda y filtrado
- ✅ Historial completo
- ✅ UI clean y responsive
- ✅ Manejo de errores robusto

---

**Versión:** 2.0  
**Última actualización:** 11 de Mayo de 2026  
**Estado:** Lista para Claude Code