import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:autotecapp/core/constants/app_constants.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/services/orders_service.dart';
import 'package:autotecapp/viewmodels/index.dart';
import 'package:autotecapp/widgets/checklist_item.dart';
import 'package:autotecapp/widgets/custom_button.dart';
import 'package:autotecapp/widgets/firma_pad.dart';
import 'package:autotecapp/widgets/imagen_picker_widget.dart';

/// Step 3 of 3: Checklist, photos and signatures for the new order
class Paso3RecepcionScreen extends StatefulWidget {
  final Client client;
  final Vehicle vehicle;

  const Paso3RecepcionScreen({
    super.key,
    required this.client,
    required this.vehicle,
  });

  @override
  State<Paso3RecepcionScreen> createState() => _Paso3RecepcionScreenState();
}

class _Paso3RecepcionScreenState extends State<Paso3RecepcionScreen> {
  late Map<String, dynamic> _checklistData;
  final _observationsCtrl = TextEditingController();
  final _mileageCtrl = TextEditingController();
  final List<String> _photoPaths = [];
  List<int>? _receptorSignatureBytes;
  List<int>? _clientSignatureBytes;
  bool _receptorSigned = false;
  bool _clientSigned = false;
  bool _isSubmitting = false;

  // Checklist section definitions: (fieldKey, label, isBool)
  static const _documentosItems = [
    ('keyIncluded', 'Llave incluida', true),
    ('spareTire', 'Llanta de repuesto', true),
    ('keyChains', 'Llavero', true),
    ('tools', 'Herramientas', true),
    ('antenna', 'Antena', true),
  ];

  static const _exteriorItems = [
    ('brokeLights', 'Luces rotas', false),
    ('plates', 'Placas', false),
    ('rims', 'Rines', false),
    ('bolts', 'Tornillos', false),
    ('fenders', 'Guardafangos', false),
    ('coverChicote', 'Tapa chicote', false),
    ('windshield', 'Parabrisas', false),
    ('sunshadeFillets', 'Filetes parasol', false),
  ];

  static const _interiorItems = [
    ('radio', 'Radio', false),
    ('radioSpeakers', 'Bocinas', false),
    ('horn', 'Bocina/claxon', false),
    ('lighter', 'Encendedor', false),
    ('upholsteryCondition', 'Tapicería', false),
    ('carpets', 'Alfombras', false),
    ('panelSensors', 'Sensores panel', false),
    ('brokenWindows', 'Ventanas rotas', false),
    ('tinting', 'Polarizado', false),
  ];

  static const _funcionamientoItems = [
    ('windowsFunctionality', 'Ventanas (func.)', false),
    ('centralLock', 'Seguro central', false),
    ('wipersFunctionality', 'Limpiaparabrisas', false),
    ('acFunctionality', 'Aire acondicionado', false),
    ('dashboardLights', 'Luces tablero', false),
    ('mirrorsFunctionality', 'Espejos (func.)', false),
    ('externalLights', 'Luces externas', false),
    ('fogLights', 'Luces de niebla', false),
    ('interiorLights', 'Luces interiores', false),
    ('keyControl', 'Control de llave', false),
    ('batteryBrand', 'Marca batería', false),
  ];

  static const _cajuelaItems = [
    ('sunroof', 'Quemacocos', false),
    ('basket', 'Canastilla', false),
  ];

  @override
  void initState() {
    super.initState();
    _checklistData = Checklist().toMap();
    _mileageCtrl.text = widget.vehicle.mileage.toString();
  }

  @override
  void dispose() {
    _observationsCtrl.dispose();
    _mileageCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _photoPaths.length >= AppConstants.minPhotosRequired &&
      _receptorSigned &&
      _clientSigned;

  void _updateChecklist(String key, dynamic value) {
    setState(() => _checklistData[key] = value);
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    final ordersVm = context.read<OrdersViewModel>();
    final ordersService = OrdersService();

    try {
      final order = Order(
        id: '',
        orderNumber: '',
        clientId: widget.client.id,
        vehicleId: widget.vehicle.id,
        plate: widget.vehicle.plate,
        clientName: widget.client.name,
        vehicleModel: '${widget.vehicle.brand} ${widget.vehicle.model}',
        entryDate: DateTime.now(),
        mileage: int.tryParse(_mileageCtrl.text) ?? widget.vehicle.mileage,
        status: OrderStatus.received,
        generalObservations: _observationsCtrl.text,
        checklist: Checklist.fromMap(_checklistData),
        entryPhotos: [],
        statusHistory: [
          StatusHistory(
            status: OrderStatus.received,
            date: DateTime.now(),
            note: 'Orden recibida',
          ),
        ],
        createdAt: DateTime.now(),
        lastModified: DateTime.now(),
      );

      final orderId = await ordersVm.createOrder(order);
      if (orderId == null || !mounted) return;

      // Upload photos
      final photoUrls = <String>[];
      for (final path in _photoPaths) {
        final url = await ordersVm.uploadPhoto(orderId, path);
        if (url != null) photoUrls.add(url);
      }

      // Upload signatures
      String? receptorSigUrl;
      String? clientSigUrl;
      if (_receptorSignatureBytes != null) {
        receptorSigUrl = await ordersVm.uploadSignatureBytes(
            orderId, _receptorSignatureBytes!, 'receptor');
      }
      if (_clientSignatureBytes != null) {
        clientSigUrl = await ordersVm.uploadSignatureBytes(
            orderId, _clientSignatureBytes!, 'cliente');
      }

      // Attach media to the order
      await ordersService.updateOrderMedia(
          orderId, photoUrls, receptorSigUrl, clientSigUrl);

      if (!mounted) return;

      // Fetch the generated order number for the success message
      final created = await ordersService.getOrder(orderId);
      final orderNumber = created?.orderNumber ?? orderId;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Orden $orderNumber creada exitosamente!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      // Return to dashboard
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al crear la orden: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Orden - Paso 3/3')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Summary card
          _SummaryCard(
            client: widget.client,
            vehicle: widget.vehicle,
            mileageCtrl: _mileageCtrl,
          ),
          const SizedBox(height: 14),

          // Checklist sections
          const Text('Checklist de Recepción',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          _ChecklistSection(
            title: 'Documentos',
            items: _documentosItems,
            checklistData: _checklistData,
            onChanged: _updateChecklist,
          ),
          _ChecklistSection(
            title: 'Lámparas y Exterior',
            items: _exteriorItems,
            checklistData: _checklistData,
            onChanged: _updateChecklist,
          ),
          _ChecklistSection(
            title: 'Interior',
            items: _interiorItems,
            checklistData: _checklistData,
            onChanged: _updateChecklist,
          ),
          _ChecklistSection(
            title: 'Funcionamiento',
            items: _funcionamientoItems,
            checklistData: _checklistData,
            onChanged: _updateChecklist,
          ),
          _ChecklistSection(
            title: 'Cajuela',
            items: _cajuelaItems,
            checklistData: _checklistData,
            onChanged: _updateChecklist,
          ),

          // General observations
          const SizedBox(height: 10),
          const Text('Observaciones Generales',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _observationsCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Ingrese observaciones generales...',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
          const SizedBox(height: 18),

          // Photos section
          const Text('Fotos del Vehículo',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ImagePickerWidget(
            imagePaths: _photoPaths,
            minImages: AppConstants.minPhotosRequired,
            onImagePicked: (path) => setState(() => _photoPaths.add(path)),
            onImageRemoved: (path) => setState(() => _photoPaths.remove(path)),
          ),
          const SizedBox(height: 18),

          // Signatures section
          const Text('Firmas',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          FirmaPad(
            label: 'Firma del Receptor',
            signed: _receptorSigned,
            onSave: (bytes) {
              setState(() {
                _receptorSignatureBytes = bytes;
                _receptorSigned = true;
              });
            },
          ),
          const SizedBox(height: 16),
          FirmaPad(
            label: 'Firma del Cliente',
            signed: _clientSigned,
            onSave: (bytes) {
              setState(() {
                _clientSignatureBytes = bytes;
                _clientSigned = true;
              });
            },
          ),
          const SizedBox(height: 20),

          // Requirements checklist
          _RequirementsBanner(
            photosCount: _photoPaths.length,
            minPhotos: AppConstants.minPhotosRequired,
            receptorSigned: _receptorSigned,
            clientSigned: _clientSigned,
          ),
          const SizedBox(height: 12),

          // Submit button
          Consumer<OrdersViewModel>(
            builder: (context, vm, child) => CustomButton(
              label: 'Crear Orden',
              onPressed: _canSubmit && !_isSubmitting ? _submit : null,
              isLoading: _isSubmitting || vm.isLoading,
              icon: Icons.check,
              color: Colors.green.shade700,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final Client client;
  final Vehicle vehicle;
  final TextEditingController mileageCtrl;

  const _SummaryCard({
    required this.client,
    required this.vehicle,
    required this.mileageCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.blue.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(Icons.person, 'Cliente', client.name),
          _InfoRow(Icons.directions_car, 'Vehículo',
              '${vehicle.plate} · ${vehicle.brand} ${vehicle.model}'),
          _InfoRow(Icons.calendar_today, 'Fecha/Hora',
              DateTime.now().toString().substring(0, 16)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.speed, size: 16, color: Colors.blue),
              const SizedBox(width: 6),
              const Text('Km al ingreso: ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              SizedBox(
                width: 100,
                child: TextFormField(
                  controller: mileageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.blue.shade600),
          const SizedBox(width: 6),
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _ChecklistSection extends StatelessWidget {
  final String title;
  final List<(String, String, bool)> items;
  final Map<String, dynamic> checklistData;
  final void Function(String, dynamic) onChanged;

  const _ChecklistSection({
    required this.title,
    required this.items,
    required this.checklistData,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ExpansionTile(
        title:
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        initiallyExpanded: false,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              children: items.map((item) {
                final (key, label, isBool) = item;
                final value = checklistData[key] ??
                    (isBool ? false : 'OK');
                return ChecklistItem(
                  label: label,
                  value: value,
                  onChanged: (v) => onChanged(key, v),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequirementsBanner extends StatelessWidget {
  final int photosCount;
  final int minPhotos;
  final bool receptorSigned;
  final bool clientSigned;

  const _RequirementsBanner({
    required this.photosCount,
    required this.minPhotos,
    required this.receptorSigned,
    required this.clientSigned,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (photosCount >= minPhotos, 'Mínimo $minPhotos fotos ($photosCount adjuntas)'),
      (receptorSigned, 'Firma del receptor'),
      (clientSigned, 'Firma del cliente'),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Requerimientos para crear la orden:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          ...items.map((item) {
            final (done, label) = item;
            return Row(
              children: [
                Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? Colors.green : Colors.grey,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        color: done ? Colors.green.shade700 : Colors.grey)),
              ],
            );
          }),
        ],
      ),
    );
  }
}
