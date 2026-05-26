import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:autotecapp/models/index.dart';
import 'package:autotecapp/viewmodels/index.dart';
import 'package:autotecapp/core/utils/validators.dart';
import 'package:autotecapp/widgets/custom_button.dart';
import 'package:autotecapp/widgets/custom_text_field.dart';
import 'package:autotecapp/screens/orders/nueva_orden/paso3_recepcion.dart';

/// Step 2 of 3: Select or register a vehicle for the order
class Paso2VehiculoScreen extends StatefulWidget {
  final Client client;

  const Paso2VehiculoScreen({super.key, required this.client});

  @override
  State<Paso2VehiculoScreen> createState() => _Paso2VehiculoScreenState();
}

class _Paso2VehiculoScreenState extends State<Paso2VehiculoScreen> {
  List<Vehicle> _clientVehicles = [];
  Vehicle? _selectedVehicle;
  bool _showNewVehicleForm = false;
  bool _isLoading = false;

  // New vehicle form controllers
  final _formKey = GlobalKey<FormState>();
  final _plateCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  final _mileageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  @override
  void dispose() {
    _plateCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _colorCtrl.dispose();
    _mileageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadVehicles() async {
    setState(() => _isLoading = true);
    try {
      final vm = context.read<VehiclesViewModel>();
      _clientVehicles =
          await vm.getClientVehicles(widget.client.id);
      // If client has no vehicles, show the form directly
      if (_clientVehicles.isEmpty) {
        _showNewVehicleForm = true;
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _registerVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<VehiclesViewModel>();
    final vehicleId = await vm.createVehicle(
      clientId: widget.client.id,
      plate: _plateCtrl.text,
      brand: _brandCtrl.text,
      model: _modelCtrl.text,
      year: _yearCtrl.text,
      color: _colorCtrl.text,
      mileage: int.tryParse(_mileageCtrl.text) ?? 0,
    );

    if (vehicleId != null && mounted) {
      await _loadVehicles();
      setState(() {
        _selectedVehicle = vm.currentVehicle;
        _showNewVehicleForm = false;
      });
    } else if (vm.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _goToNext() {
    if (_selectedVehicle == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Paso3RecepcionScreen(
          client: widget.client,
          vehicle: _selectedVehicle!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Orden - Paso 2/3')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Client summary
                Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    border: Border.all(color: Colors.blue.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person, color: Colors.blue),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.client.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          Text(widget.client.phone,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Existing vehicles
                        if (_clientVehicles.isNotEmpty) ...[
                          const Text('Vehículos registrados',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 8),
                          RadioGroup<Vehicle?>(
                            groupValue: _selectedVehicle,
                            onChanged: (val) => setState(() {
                              _selectedVehicle = val;
                              _showNewVehicleForm = false;
                            }),
                            child: Column(
                              children: _clientVehicles.map((v) {
                                final isSelected = _selectedVehicle?.id == v.id;
                                return RadioListTile<Vehicle>(
                                  value: v,
                                  title: Text(v.plate,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Text(
                                      '${v.brand} ${v.model} (${v.year}) - ${v.color}',
                                      style:
                                          const TextStyle(fontSize: 12)),
                                  secondary: isSelected
                                      ? const Icon(Icons.check_circle,
                                          color: Colors.green)
                                      : null,
                                );
                              }).toList(),
                            ),
                          ),
                          const Divider(height: 20),
                        ],
                        // New vehicle toggle
                        OutlinedButton.icon(
                          onPressed: () => setState(
                            () {
                              _showNewVehicleForm = !_showNewVehicleForm;
                              if (_showNewVehicleForm) {
                                _selectedVehicle = null;
                              }
                            },
                          ),
                          icon: Icon(_showNewVehicleForm
                              ? Icons.expand_less
                              : Icons.add),
                          label: const Text('Registrar nuevo vehículo'),
                          style: OutlinedButton.styleFrom(
                            minimumSize:
                                const Size(double.infinity, 44),
                          ),
                        ),
                        // New vehicle form
                        if (_showNewVehicleForm) ...[
                          const SizedBox(height: 14),
                          const Text('Datos del vehículo',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          const SizedBox(height: 12),
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                CustomTextField(
                                  label: 'Placa *',
                                  hint: 'ABC-1234',
                                  controller: _plateCtrl,
                                  validator: Validators.plate,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Marca *',
                                        hint: 'Toyota',
                                        controller: _brandCtrl,
                                        validator: (v) =>
                                            Validators.required(v,
                                                fieldName: 'Marca'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Modelo *',
                                        hint: 'Corolla',
                                        controller: _modelCtrl,
                                        validator: (v) =>
                                            Validators.required(v,
                                                fieldName: 'Modelo'),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Año *',
                                        hint: '2022',
                                        controller: _yearCtrl,
                                        keyboardType: TextInputType.number,
                                        validator: (v) =>
                                            Validators.required(v,
                                                fieldName: 'Año'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Color',
                                        hint: 'Rojo',
                                        controller: _colorCtrl,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                CustomTextField(
                                  label: 'Kilometraje',
                                  hint: '45000',
                                  controller: _mileageCtrl,
                                  keyboardType: TextInputType.number,
                                  validator: (v) =>
                                      Validators.positiveNumber(v,
                                          fieldName: 'Kilometraje'),
                                ),
                                const SizedBox(height: 12),
                                Consumer<VehiclesViewModel>(
                                  builder: (_, vm, _) => CustomButton(
                                    label: 'Registrar Vehículo',
                                    onPressed: _registerVehicle,
                                    isLoading: vm.isLoading,
                                    icon: Icons.directions_car,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: CustomButton(
                    label: 'Siguiente',
                    onPressed: _selectedVehicle != null ? _goToNext : null,
                    icon: Icons.arrow_forward,
                  ),
                ),
              ],
            ),
    );
  }
}
