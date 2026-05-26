import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/viewmodels/index.dart';
import 'package:autotecapp/core/theme/app_theme.dart';
import 'package:autotecapp/widgets/orden_card.dart';
import 'package:autotecapp/screens/auth/login_screen.dart';
import 'package:autotecapp/screens/orders/detalle_orden.dart';
import 'package:autotecapp/screens/orders/lista_ordenes.dart';
import 'package:autotecapp/screens/orders/nueva_orden/paso1_cliente.dart';
import 'package:autotecapp/screens/clientes/lista_clientes.dart';

/// Main dashboard screen showing summary and active orders
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchController = TextEditingController();
  List<Order>? _searchResults;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = null;
        _isSearching = false;
      });
      return;
    }
    setState(() => _isSearching = true);
    final appState = context.read<AppState>();
    final results = await appState.searchOrders(query);
    if (!mounted) return;
    setState(() {
      _searchResults = results;
      _isSearching = false;
    });
  }

  Future<void> _logout() async {
    // Capture before any await
    final appState = context.read<AppState>();
    final navigator = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Desea salir de la aplicación?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Salir')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await appState.logout();
    if (!mounted) return;
    navigator.pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          Consumer<AppState>(
            builder: (_, state, _) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Text(
                  state.currentUser?.name ?? '',
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: 'Clientes',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ListaClientesScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: 'Todas las órdenes',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ListaOrdenesScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Salir',
            onPressed: _logout,
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (_, state, _) {
          return RefreshIndicator(
            onRefresh: state.refreshOrders,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search bar
                        TextField(
                          controller: _searchController,
                          onChanged: _onSearch,
                          decoration: InputDecoration(
                            hintText: 'Buscar por placa, cliente o número...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();
                                      _onSearch('');
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 16),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Summary cards
                        if (_searchResults == null) ...[
                          _SummaryGrid(state: state),
                          const SizedBox(height: 14),
                          const Text(
                            'Órdenes Activas',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ] else
                          Text(
                            _isSearching
                                ? 'Buscando...'
                                : '${_searchResults!.length} resultado(s)',
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey.shade600),
                          ),
                      ],
                    ),
                  ),
                ),
                // Loading
                if (state.isLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                // Search results
                else if (_searchResults != null)
                  _OrdersList(
                    orders: _searchResults!,
                    onTap: (o) => _openOrder(o),
                  )
                // Active orders
                else if (state.activeOrders.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox, size: 64, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('No hay órdenes activas',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                else
                  _OrdersList(
                    orders: state.activeOrders,
                    onTap: (o) => _openOrder(o),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final appState = context.read<AppState>();
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const Paso1ClienteScreen()),
          );
          if (!mounted) return;
          appState.refreshOrders();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva Orden'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Future<void> _openOrder(Order order) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => DetalleOrdenScreen(orderId: order.id)),
    );
    if (!mounted) return;
    context.read<AppState>().refreshOrders();
  }
}

class _SummaryGrid extends StatelessWidget {
  final AppState state;
  const _SummaryGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    final items = [
      (OrderStatus.received, 'Recibidos'),
      (OrderStatus.waiting, 'En espera'),
      (OrderStatus.straightening, 'Enderezando'),
      (OrderStatus.painting, 'Pintando'),
      (OrderStatus.ready, 'Listos'),
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 1.4,
      padding: EdgeInsets.zero,
      children: [
        ...items.map(
          (item) => _SummaryCard(
            count: state.countByStatus(item.$1),
            label: item.$2,
            color: statusColor(item.$1),
          ),
        ),
        _SummaryCard(
          count: state.activeOrders.length,
          label: 'Total activas',
          color: Colors.blueGrey,
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int count;
  final String label;
  final Color color;

  const _SummaryCard(
      {required this.count, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$count',
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(fontSize: 10, color: color),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  final List<Order> orders;
  final void Function(Order) onTap;

  const _OrdersList({required this.orders, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => OrdenCard(
          order: orders[index],
          onTap: () => onTap(orders[index]),
        ),
        childCount: orders.length,
      ),
    );
  }
}
