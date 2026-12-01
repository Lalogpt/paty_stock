import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../services/app_state.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../client/client_main_screen.dart';

class ClientRegisterScreen extends StatefulWidget {
  const ClientRegisterScreen({super.key});

  @override
  State<ClientRegisterScreen> createState() => _ClientRegisterScreenState();
}

class _ClientRegisterScreenState extends State<ClientRegisterScreen> {
  int _currentStep = 1; // Step 1: Contact, Step 2: Preferences
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(text: '+52 ');
  final _passwordController = TextEditingController();
  final _postalCodeController = TextEditingController(text: '52140');

  String _selectedMunicipality = 'Metepec';
  final List<String> _eventTypes = ['Bodas', 'Cumpleaños infantiles', 'Graduaciones', 'Eventos corporativos', 'Bautizos'];
  final List<String> _selectedEventTypes = ['Bodas'];

  bool _acceptTerms = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  double _calculatePasswordStrength(String password) {
    if (password.isEmpty) return 0.0;
    double score = 0.0;
    if (password.length >= 6) score += 0.33;
    if (password.contains(RegExp(r'[A-Z]'))) score += 0.33;
    if (password.contains(RegExp(r'[0-9]')) || password.contains(RegExp(r'[!@#$%^&*()]'))) score += 0.34;
    return score;
  }

  void _handleRegister() async {
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes aceptar las políticas de garantía y términos.')),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final authService = AuthService();
      final newUser = await authService.signUpWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        role: 'client',
        municipality: _selectedMunicipality,
        postalCode: _postalCodeController.text.trim(),
        preferredEventTypes: _selectedEventTypes,
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      final appState = Provider.of<AppState>(context, listen: false);
      appState.loginUser(
        newUser ??
            UserModel(
              uid: 'new_client_${DateTime.now().millisecondsSinceEpoch}',
              email: _emailController.text.trim(),
              fullName: _nameController.text.trim().isNotEmpty ? _nameController.text.trim() : 'Nuevo Cliente',
              phone: _phoneController.text.trim(),
              role: 'client',
              municipality: _selectedMunicipality,
              postalCode: _postalCodeController.text.trim(),
              preferredEventTypes: _selectedEventTypes,
            ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const ClientMainScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strength = _calculatePasswordStrength(_passwordController.text);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Crea tu cuenta en PartyStock'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Stepper Header Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          '$_currentStep',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentStep == 1 ? 'PASO 1 DE 2: CONTACTO & ACCESO' : 'PASO 2 DE 2: PREFERENCIAS DE EVENTO',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _currentStep == 1 ? 'Tus datos para confirmaciones de reserva' : 'Ubicación y tipos de fiesta que realizas',
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                if (_currentStep == 1) ...[
                  // Full Name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.person_outline),
                      hintText: 'Ej. Sofía Valdés',
                    ),
                    validator: (val) => val == null || val.isEmpty ? 'Ingresa tu nombre' : null,
                  ),

                  const SizedBox(height: 16),

                  // Email
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                      hintText: 'cliente@ejemplo.com',
                    ),
                    validator: (val) => val == null || !val.contains('@') ? 'Correo no válido' : null,
                  ),

                  const SizedBox(height: 16),

                  // WhatsApp Phone
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono celular / WhatsApp',
                      prefixIcon: Icon(Icons.phone_android),
                      hintText: '+52 722 123 4567',
                    ),
                    validator: (val) => val == null || val.length < 10 ? 'Ingresa tu teléfono a 10 dígitos' : null,
                  ),

                  const SizedBox(height: 16),

                  // Password with strength meter
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Contraseña segura',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (val) => val == null || val.length < 6 ? 'Mínimo 6 caracteres' : null,
                  ),

                  const SizedBox(height: 8),

                  // Strength meter bar
                  Row(
                    children: [
                      const Text('Seguridad: ', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: strength,
                            backgroundColor: AppColors.cardBorder,
                            color: strength > 0.7
                                ? AppColors.emerald
                                : strength > 0.3
                                    ? Colors.orange
                                    : Colors.red,
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        strength > 0.7
                            ? 'Fuerte'
                            : strength > 0.3
                                ? 'Media'
                                : 'Débil',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: strength > 0.7
                              ? AppColors.emerald
                              : strength > 0.3
                                  ? Colors.orange
                                  : Colors.red,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  CustomButton(
                    text: 'Continuar a Preferencias',
                    width: double.infinity,
                    icon: Icons.arrow_forward,
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        setState(() => _currentStep = 2);
                      }
                    },
                  ),
                ] else ...[
                  // Step 2: Preferences & Location
                  const Text(
                    'Zona Principal de Entregas',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),

                  DropdownButtonFormField<String>(
                    initialValue: _selectedMunicipality,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.location_city),
                    ),
                    items: ['Metepec', 'Toluca', 'Lerma', 'Zinacantepec', 'Tenango'].map((m) {
                      return DropdownMenuItem(value: m, child: Text(m));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedMunicipality = val);
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _postalCodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Código Postal',
                      prefixIcon: Icon(Icons.markunread_mailbox_outlined),
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    '¿Qué tipo de eventos organizas con frecuencia?',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _eventTypes.map((type) {
                      final isSelected = _selectedEventTypes.contains(type);
                      return FilterChip(
                        label: Text(type),
                        selected: isSelected,
                        selectedColor: AppColors.primaryLight,
                        checkmarkColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedEventTypes.add(type);
                            } else {
                              _selectedEventTypes.remove(type);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Terms & Guarantee Acceptance
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _acceptTerms,
                        activeColor: AppColors.primary,
                        onChanged: (val) => setState(() => _acceptTerms = val ?? true),
                      ),
                      const Expanded(
                        child: Text(
                          'Acepto los Términos de Servicio y la Política de Garantía Reembolsable contra Daños de PartyStock.',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Regresar',
                          isSecondary: true,
                          onPressed: () => setState(() => _currentStep = 1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: CustomButton(
                          text: 'Registrarme como Cliente',
                          isLoading: _isLoading,
                          onPressed: _handleRegister,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
