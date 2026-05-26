import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/viewmodels/index.dart';
import 'package:autotecapp/core/theme/app_theme.dart';
import 'package:autotecapp/widgets/orden_card.dart';
import 'package:autotecapp/screens/orders/detalle_orden.dart';

/// Filterable list of all orders with search and status chips
class ListaOrdenesScreen extends StatefulWidget {
  const ListaOrdenesScreen({super.key});

  @override
  State<ListaOrdenesScreen> createState() => _ListaOrdenesScreenState();
}

class _ListaOrdenesScreenState extends State<ListaOrdenesScreen> {
  final _searchController = TextEditingController();
  OrderStatus? _filterStatus;
  List<Order> _allOrders = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    try {
      final results = await context
          .read<OrdersViewModel>()
          .searchOrders(_searchController.text);
      setState(() => _allOrders = results);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<Order> get _filteredOrders {
    if (_filterStatus == null) return _allOrders;
    return _allOrders.where((o) => o.status == _filterStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Órdenes')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _loadOrders(),
              decoration: InputDecoration(
                hintText: 'Buscar por placa, cliente o número...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadOrders();
                        })
                    : null,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 10, horizontal: 16),
              ),
            ),
          ),

          // Status filter chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _FilterChip(
                  label: 'Todos',
                  isSelected: _filterStatus == null,
                  color: Colors.blueGrey,
                  onTap: () => setState(() => _filterStatus = null),
                ),
                ...OrderStatus.values.map((s) => _FilterChip(
                      label: s.label,
                      isSelected: _filterStatus == s,
                      color: statusColor(s),
                      onTap: () => setState(() => _filterStatus = s),
                    )),
              ],
            ),
          ),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${_filteredOrders.length} orden(es)',
                style:
                    const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
          ),

          // Orders list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredOrders.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox, size: 60, color: Colors.grey),
                            SizedBox(height: 10),
                            Text('No hay órdenes',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadOrders,
                        child: ListView.builder(
                          itemCount: _filteredOrders.length,
                          itemBuilder: (context, index) => OrdenCard(
                            order: _filteredOrders[index],
                            onTap: () => _openOrder(_filteredOrders[index]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _openOrder(Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => DetalleOrdenScreen(orderId: order.id)),
    ).then((_) => _loadOrders());
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            border: Border.all(
                color: isSelected ? color : Colors.grey.shade400),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}
