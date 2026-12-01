import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../warehouse/warehouse_main_screen.dart';

class SupplierRegisterScreen extends StatefulWidget {
  const SupplierRegisterScreen({super.key});

  @override
  State<SupplierRegisterScreen> createState() => _SupplierRegisterScreenState();
}

class _SupplierRegisterScreenState extends State<SupplierRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _businessNameController = TextEditingController(text: 'Bodega Central Toluca & Metepec');
  final _ownerNameController = TextEditingController(text: 'Carlos Mendoza');
  final _emailController = TextEditingController(text: 'bodega.metepec@partystock.mx');
  final _phoneController = TextEditingController(text: '+52 722 987 6543');
  final _passwordController = TextEditingController(text: 'BodegaPass123!');
  final _warehouseAddressController = TextEditingController(text: 'Vía José María Morelos 1400, San Salvador Tizatlalli');

  final List<String> _availableZones = ['Toluca Centro', 'Metepec Residencial', 'Lerma', 'Zinacantepec', 'Tenango'];
  final List<String> _selectedZones = ['Toluca Centro', 'Metepec Residencial', 'Lerma'];

  int _selectedVolume = 500;
  bool _isLoading = false;

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _warehouseAddressController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final authService = AuthService();
      final newUser = await authService.signUpWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        fullName: _ownerNameController.text.trim(),
        phone: _phoneController.text.trim(),
        role: 'supplier',
        businessName: _businessNameController.text.trim(),
        warehouseAddress: _warehouseAddressController.text.trim(),
        coverageZones: _selectedZones,
        estimatedInventory: _selectedVolume,
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      final appState = Provider.of<AppState>(context, listen: false);
      appState.loginUser(
        newUser ??
            UserModel(
              uid: 'supplier_${DateTime.now().millisecondsSinceEpoch}',
              email: _emailController.text.trim(),
              fullName: _ownerNameController.text.trim(),
              phone: _phoneController.text.trim(),
              role: 'supplier',
              businessName: _businessNameController.text.trim(),
              warehouseAddress: _warehouseAddressController.text.trim(),
              coverageZones: _selectedZones,
              estimatedInventory: _selectedVolume,
              isVerifiedSupplier: true,
            ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WarehouseMainScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Registro de Bodega / Proveedor'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.emerald.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified, color: AppColors.emerald, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Onboarding B2B de Bodega Verificada',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.emeraldDark),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Publica tu inventario de sillas, mesas y carpas. Recibe reservas con depósito garantizado.',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Business Name
                TextFormField(
                  controller: _businessNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Negocio / Bodega',
                    prefixIcon: Icon(Icons.storefront, color: AppColors.emerald),
                    hintText: 'Ej. Alquiladora Toluca Express',
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Ingresa el nombre del negocio' : null,
                ),

                const SizedBox(height: 16),

                // Owner Name
                TextFormField(
                  controller: _ownerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Administrador / Dueño',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Ingresa el nombre del dueño' : null,
                ),

                const SizedBox(height: 16),

                // Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo Corporativo',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (val) => val == null || !val.contains('@') ? 'Correo inválido' : null,
                ),

                const SizedBox(height: 16),

                // WhatsApp Dispatch Phone
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp de Despacho & Rutas (+52)',
                    prefixIcon: Icon(Icons.phone_android, color: AppColors.emerald),
                  ),
                  validator: (val) => val == null || val.length < 10 ? 'Ingresa teléfono válido' : null,
                ),

                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña de Acceso Operativo',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (val) => val == null || val.length < 6 ? 'Mínimo 6 caracteres' : null,
                ),

                const SizedBox(height: 16),

                // Warehouse Address
                TextFormField(
                  controller: _warehouseAddressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Dirección de Bodega de Carga',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Ingresa dirección de la bodega' : null,
                ),

                const SizedBox(height: 24),

                // Coverage Zones Chips
                const Text(
                  'Zonas de Cobertura con Flotilla Propia',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableZones.map((zone) {
                    final isSelected = _selectedZones.contains(zone);
                    return FilterChip(
                      label: Text(zone),
                      selected: isSelected,
                      selectedColor: AppColors.emeraldLight,
                      checkmarkColor: AppColors.emerald,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.emeraldDark : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedZones.add(zone);
                          } else {
                            _selectedZones.remove(zone);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Inventory Volume Dropdown
                const Text(
                  'Volumen Estimado de Inventario',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),

                DropdownButtonFormField<int>(
                  initialValue: _selectedVolume,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 100, child: Text('Pequeño (100 - 300 piezas)')),
                    DropdownMenuItem(value: 500, child: Text('Mediano (300 - 1,000 piezas)')),
                    DropdownMenuItem(value: 2000, child: Text('Grande (+1,000 piezas)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedVolume = val);
                  },
                ),

                const SizedBox(height: 30),

                CustomButton(
                  text: 'Registrar mi Negocio / Bodega',
                  isEmerald: true,
                  isLoading: _isLoading,
                  width: double.infinity,
                  onPressed: _handleRegister,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
