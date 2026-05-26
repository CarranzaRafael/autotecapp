import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/viewmodels/index.dart';
import 'package:autotecapp/core/utils/validators.dart';
import 'package:autotecapp/widgets/custom_button.dart';
import 'package:autotecapp/widgets/custom_text_field.dart';
import 'package:autotecapp/screens/orders/nueva_orden/paso2_vehiculo.dart';

/// Step 1 of 3: Select or create a client for the new order
class Paso1ClienteScreen extends StatefulWidget {
  const Paso1ClienteScreen({super.key});

  @override
  State<Paso1ClienteScreen> createState() => _Paso1ClienteScreenState();
}

class _Paso1ClienteScreenState extends State<Paso1ClienteScreen> {
  final _searchController = TextEditingController();
  List<Client> _searchResults = [];
  Client? _selectedClient;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadAllClients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllClients() async {
    final vm = context.read<ClientsViewModel>();
    await vm.loadAllClients();
    setState(() => _searchResults = vm.clients);
  }

  Future<void> _onSearchChanged(String query) async {
    setState(() => _isSearching = true);
    final results =
        await context.read<ClientsViewModel>().searchClients(query);
    setState(() {
      _searchResults = results;
      _isSearching = false;
    });
  }

  void _selectClient(Client client) {
    setState(() => _selectedClient = client);
  }

  void _goToNext() {
    if (_selectedClient == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Paso2VehiculoScreen(client: _selectedClient!),
      ),
    );
  }

  Future<void> _showCreateClientDialog() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Cliente'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  label: 'Nombre completo',
                  hint: 'Juan Pérez',
                  controller: nameCtrl,
                  validator: (v) => Validators.required(v, fieldName: 'Nombre'),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Teléfono',
                  hint: '555-1234',
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Email',
                  hint: 'cliente@email.com',
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          Consumer<ClientsViewModel>(
            builder: (_, vm, _) => ElevatedButton(
              onPressed: vm.isLoading
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      final id = await vm.createClient(
                        name: nameCtrl.text,
                        phone: phoneCtrl.text,
                        email: emailCtrl.text,
                      );
                      if (id != null && ctx.mounted) {
                        Navigator.pop(ctx, true);
                      }
                    },
              child: vm.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child:
                          CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Guardar'),
            ),
          ),
        ],
      ),
    );

    if (created == true) {
      await _loadAllClients();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Orden - Paso 1/3'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Buscar cliente por nombre o teléfono...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            })
                        : null,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _showCreateClientDialog,
                  icon: const Icon(Icons.person_add_outlined),
                  label: const Text('Crear nuevo cliente'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                  ),
                ),
                if (_selectedClient != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      border: Border.all(color: Colors.green.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_selectedClient!.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text(_selectedClient!.phone,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () =>
                              setState(() => _selectedClient = null),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Clientes (${_searchResults.length})',
                style: const TextStyle(
                    fontSize: 13, color: Colors.black54),
              ),
            ),
          ),
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                    ? const Center(
                        child: Text('No se encontraron clientes',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        itemCount: _searchResults.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final client = _searchResults[index];
                          final isSelected =
                              _selectedClient?.id == client.id;
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isSelected
                                  ? Colors.green
                                  : Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 0.15),
                              child: Icon(
                                isSelected
                                    ? Icons.check
                                    : Icons.person,
                                color: isSelected
                                    ? Colors.white
                                    : Theme.of(context)
                                        .colorScheme
                                        .primary,
                                size: 20,
                              ),
                            ),
                            title: Text(client.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                            subtitle: Text(client.phone,
                                style: const TextStyle(fontSize: 12)),
                            trailing: Text(
                              '${client.vehicles.length} veh.',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                            ),
                            selected: isSelected,
                            onTap: () => _selectClient(client),
                          );
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: CustomButton(
              label: 'Siguiente',
              onPressed: _selectedClient != null ? _goToNext : null,
              icon: Icons.arrow_forward,
            ),
          ),
        ],
      ),
    );
  }
}
