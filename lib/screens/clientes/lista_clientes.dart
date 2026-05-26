import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/viewmodels/index.dart';
import 'package:autotecapp/screens/orders/nueva_orden/paso2_vehiculo.dart';

/// Searchable list of clients with details dialog
class ListaClientesScreen extends StatefulWidget {
  const ListaClientesScreen({super.key});

  @override
  State<ListaClientesScreen> createState() => _ListaClientesScreenState();
}

class _ListaClientesScreenState extends State<ListaClientesScreen> {
  final _searchController = TextEditingController();
  List<Client> _clients = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClients() async {
    setState(() => _isLoading = true);
    try {
      final vm = context.read<ClientsViewModel>();
      final results =
          await vm.searchClients(_searchController.text);
      setState(() => _clients = results);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showClientDetails(Client client) async {
    final vehiclesVm = context.read<VehiclesViewModel>();
    final ordersVm = context.read<OrdersViewModel>();

    // Load vehicles and orders in parallel
    final futures = await Future.wait([
      vehiclesVm.getClientVehicles(client.id),
      ordersVm.getOrdersByClient(client.id),
    ]);

    if (!mounted) return;

    final vehicles = futures[0] as List<Vehicle>;
    final orders = futures[1] as List<Order>;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, scrollController) => _ClientDetailsSheet(
          client: client,
          vehicles: vehicles,
          orders: orders,
          scrollController: scrollController,
          onNewOrder: () {
            Navigator.pop(ctx);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Paso2VehiculoScreen(client: client),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _loadClients(),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o teléfono...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadClients();
                        })
                    : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 10, horizontal: 16),
              ),
            ),
          ),

          // Client count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('${_clients.length} cliente(s)',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ),
          ),

          // Client list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _clients.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline,
                                size: 60, color: Colors.grey),
                            SizedBox(height: 10),
                            Text('No hay clientes',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadClients,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          itemCount: _clients.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final client = _clients[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.15),
                                child: Text(
                                  client.name.isNotEmpty
                                      ? client.name[0].toUpperCase()
                                      : '?',
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(client.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500)),
                              subtitle: Text(client.phone,
                                  style: const TextStyle(fontSize: 12)),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('${client.vehicles.length}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                  const Text('veh.',
                                      style: TextStyle(
                                          fontSize: 10, color: Colors.grey)),
                                ],
                              ),
                              onTap: () => _showClientDetails(client),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _ClientDetailsSheet extends StatelessWidget {
  final Client client;
  final List<Vehicle> vehicles;
  final List<Order> orders;
  final ScrollController scrollController;
  final VoidCallback onNewOrder;

  const _ClientDetailsSheet({
    required this.client,
    required this.vehicles,
    required this.orders,
    required this.scrollController,
    required this.onNewOrder,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        // Handle bar
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),

        // Client header
        Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
              child: Text(
                client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(client.name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(client.phone,
                      style: const TextStyle(
                          fontSize: 13, color: Colors.black54)),
                  if (client.email.isNotEmpty)
                    Text(client.email,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black45)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // New order button
        ElevatedButton.icon(
          onPressed: onNewOrder,
          icon: const Icon(Icons.add),
          label: const Text('Nueva Orden con este Cliente'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 44),
          ),
        ),
        const SizedBox(height: 16),

        // Vehicles section
        Text('Vehículos (${vehicles.length})',
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (vehicles.isEmpty)
          const Text('Sin vehículos registrados',
              style: TextStyle(color: Colors.grey, fontSize: 13))
        else
          ...vehicles.map((v) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  leading: const Icon(Icons.directions_car),
                  title: Text(v.plate,
                      style:
                          const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${v.brand} ${v.model} (${v.year}) - ${v.color}',
                      style: const TextStyle(fontSize: 12)),
                  trailing: Text('${v.mileage} km',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.grey)),
                ),
              )),

        const SizedBox(height: 16),

        // Orders history
        Text('Historial de Órdenes (${orders.length})',
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (orders.isEmpty)
          const Text('Sin órdenes previas',
              style: TextStyle(color: Colors.grey, fontSize: 13))
        else
          ...orders.map((o) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  leading: Icon(Icons.assignment,
                      color: Theme.of(context).colorScheme.primary),
                  title: Text(o.orderNumber,
                      style:
                          const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${o.plate} · ${o.status.label}',
                      style: const TextStyle(fontSize: 12)),
                  trailing: Text(dateFormat.format(o.entryDate),
                      style: const TextStyle(
                          fontSize: 11, color: Colors.grey)),
                ),
              )),

        const SizedBox(height: 20),
      ],
    );
  }
}
