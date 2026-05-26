import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:autotecapp/core/theme/app_theme.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/viewmodels/index.dart';
import 'package:autotecapp/widgets/checklist_item.dart';
import 'package:autotecapp/widgets/custom_button.dart';
import 'package:autotecapp/widgets/estado_badge.dart';

/// Detailed view of a work order with status change, edits, and history
class DetalleOrdenScreen extends StatefulWidget {
  final String orderId;

  const DetalleOrdenScreen({super.key, required this.orderId});

  @override
  State<DetalleOrdenScreen> createState() => _DetalleOrdenScreenState();
}

class _DetalleOrdenScreenState extends State<DetalleOrdenScreen> {
  final _worksDoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _statusNoteCtrl = TextEditingController();
  OrderStatus? _selectedNewStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrder();
    });
  }

  @override
  void dispose() {
    _worksDoneCtrl.dispose();
    _amountCtrl.dispose();
    _statusNoteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadOrder() async {
    final vm = context.read<OrdersViewModel>();
    await vm.loadOrder(widget.orderId);
    if (!mounted) return;
    final order = vm.currentOrder;
    if (order != null) {
      _worksDoneCtrl.text = order.worksDone ?? '';
      _amountCtrl.text = order.amountCharged?.toString() ?? '';
    }
  }

  Future<void> _confirmStatusChange(OrdersViewModel vm) async {
    if (_selectedNewStatus == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar cambio de estado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nuevo estado: ${_selectedNewStatus!.label}'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _statusNoteCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Nota (opcional)',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await vm.changeStatus(widget.orderId, _selectedNewStatus!, _statusNoteCtrl.text);
    if (mounted) {
      _statusNoteCtrl.clear();
      setState(() => _selectedNewStatus = null);
    }
  }

  Future<void> _saveDetails(OrdersViewModel vm) async {
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    final success =
        await vm.updateDetails(widget.orderId, _worksDoneCtrl.text, amount);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Guardado exitosamente' : 'Error al guardar'),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> _deleteOrder(OrdersViewModel vm, AppState appState) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Orden'),
        content: const Text(
            '¿Está seguro de eliminar esta orden? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final success = await vm.deleteOrder(widget.orderId);
    if (!mounted) return;
    if (success) {
      await appState.refreshOrders();
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<OrdersViewModel, AppState>(
      builder: (context, vm, appState, child) {
        final order = vm.currentOrder;

        if (vm.isLoading && order == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (order == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle de Orden')),
            body: const Center(child: Text('Orden no encontrada')),
          );
        }

        final isAdmin = appState.currentUser?.isAdmin ?? false;
        final canDelete = isAdmin && order.status != OrderStatus.delivered;
        final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

        return Scaffold(
          appBar: AppBar(
            title: Text(order.orderNumber),
            actions: [
              if (canDelete)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Eliminar orden',
                  onPressed: () => _deleteOrder(vm, appState),
                ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _loadOrder,
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                // Status badge
                Center(child: EstadoBadge(status: order.status)),
                const SizedBox(height: 14),

                // General info card
                _SectionCard(
                  title: 'Información General',
                  child: Column(
                    children: [
                      _InfoRow(Icons.person, 'Cliente', order.clientName),
                      _InfoRow(Icons.directions_car, 'Placa', order.plate),
                      _InfoRow(Icons.car_rental, 'Vehículo', order.vehicleModel),
                      _InfoRow(Icons.calendar_today, 'Ingreso',
                          dateFormat.format(order.entryDate)),
                      _InfoRow(Icons.speed, 'Kilometraje',
                          '${order.mileage} km'),
                      if (order.generalObservations.isNotEmpty)
                        _InfoRow(Icons.notes, 'Observaciones',
                            order.generalObservations),
                    ],
                  ),
                ),

                // Status change
                if (order.status != OrderStatus.delivered &&
                    order.status != OrderStatus.cancelled) ...[
                  const SizedBox(height: 10),
                  _SectionCard(
                    title: 'Cambiar Estado',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<OrderStatus>(
                          initialValue: _selectedNewStatus,
                          hint: const Text('Seleccionar nuevo estado'),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                          items: OrderStatus.values
                              .where((s) => s != order.status)
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Row(
                                      children: [
                                        Icon(statusIcon(s),
                                            color: statusColor(s), size: 18),
                                        const SizedBox(width: 8),
                                        Text(s.label),
                                      ],
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedNewStatus = v),
                        ),
                        const SizedBox(height: 10),
                        CustomButton(
                          label: 'Confirmar Cambio',
                          onPressed: _selectedNewStatus != null
                              ? () => _confirmStatusChange(vm)
                              : null,
                          isLoading: vm.isLoading,
                          color: Colors.orange.shade700,
                        ),
                      ],
                    ),
                  ),
                ],

                // Checklist (read-only)
                const SizedBox(height: 10),
                _SectionCard(
                  title: 'Checklist',
                  child: _ReadOnlyChecklist(checklist: order.checklist),
                ),

                // Photos
                if (order.entryPhotos.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _SectionCard(
                    title: 'Fotos (${order.entryPhotos.length})',
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                      ),
                      itemCount: order.entryPhotos.length,
                      itemBuilder: (context, i) => GestureDetector(
                        onTap: () => _viewPhoto(context, order.entryPhotos[i]),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            order.entryPhotos[i],
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                // Works done & amount
                const SizedBox(height: 10),
                _SectionCard(
                  title: 'Trabajos y Cobro',
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _worksDoneCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Trabajos realizados',
                          hintText:
                              'Ej: Enderezado faro izquierdo, pintura bumper...',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Monto cobrado',
                          prefixText: '\$ ',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 10),
                      CustomButton(
                        label: 'Guardar',
                        onPressed: () => _saveDetails(vm),
                        isLoading: vm.isLoading,
                        icon: Icons.save_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ),

                // Status history
                const SizedBox(height: 10),
                _SectionCard(
                  title: 'Historial de Estados',
                  child: _StatusTimeline(history: order.statusHistory),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _viewPhoto(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        child: GestureDetector(
          onTap: () => Navigator.pop(ctx),
          child: InteractiveViewer(
            child: Image.network(url, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15)),
            const Divider(height: 16),
            child,
          ],
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: Colors.grey),
          const SizedBox(width: 6),
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.visible),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyChecklist extends StatelessWidget {
  final Checklist checklist;

  const _ReadOnlyChecklist({required this.checklist});

  @override
  Widget build(BuildContext context) {
    final map = checklist.toMap();
    final boolFields = [
      ('keyIncluded', 'Llave incluida'),
      ('spareTire', 'Llanta de repuesto'),
      ('keyChains', 'Llavero'),
      ('tools', 'Herramientas'),
      ('antenna', 'Antena'),
    ];
    final stringFields = [
      ('brokeLights', 'Luces rotas'),
      ('plates', 'Placas'),
      ('rims', 'Rines'),
      ('windshield', 'Parabrisas'),
      ('radio', 'Radio'),
      ('horn', 'Bocina'),
      ('upholsteryCondition', 'Tapicería'),
      ('windowsFunctionality', 'Ventanas'),
      ('centralLock', 'Seguro central'),
      ('acFunctionality', 'A/C'),
      ('externalLights', 'Luces ext.'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Documentos',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ...boolFields.map((f) => ChecklistItem(
              label: f.$2,
              value: map[f.$1] ?? false,
              onChanged: (_) {},
              readOnly: true,
            )),
        const SizedBox(height: 8),
        const Text('Estado del vehículo',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ...stringFields.map((f) => ChecklistItem(
              label: f.$2,
              value: map[f.$1] ?? 'OK',
              onChanged: (_) {},
              readOnly: true,
            )),
        if (checklist.additionalObservations.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Observaciones: ${checklist.additionalObservations}',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ],
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final List<StatusHistory> history;

  const _StatusTimeline({required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const Text('Sin historial',
          style: TextStyle(color: Colors.grey, fontSize: 13));
    }

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final sorted = [...history]..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      children: sorted.asMap().entries.map((entry) {
        final h = entry.value;
        final isLast = entry.key == sorted.length - 1;
        final color = statusColor(h.status);

        return IntrinsicHeight(
          child: Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                        color: color, shape: BoxShape.circle),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(width: 2, color: Colors.grey.shade300),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.status.label,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      Text(dateFormat.format(h.date),
                          style: const TextStyle(
                              fontSize: 11, color: Colors.black45)),
                      if (h.note.isNotEmpty)
                        Text(h.note,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black54)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
