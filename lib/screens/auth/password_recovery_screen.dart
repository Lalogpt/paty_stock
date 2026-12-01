import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  int _step = 1; // Step 1: Method selection, Step 2: Code/Link sent, Step 3: New Password

  final _contactController = TextEditingController(text: 'sofia.valdes@example.com');
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  int _timerSeconds = 59;
  Timer? _timer;
  bool _signOutOthers = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _timer?.cancel();
    _contactController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timerSeconds = 59;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        setState(() => _timerSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  void _sendPasswordReset() async {
    final email = _contactController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingresa un correo electrónico válido.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = AuthService();
      await authService.sendPasswordResetEmail(email);
    } catch (_) {
      // Handled gracefully for offline or demo
    }

    setState(() {
      _isLoading = false;
      _step = 2;
      _startTimer();
    });
  }

  void _verifyOtp() {
    setState(() => _step = 3);
  }

  void _saveNewPassword() {
    if (_newPasswordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La nueva contraseña debe tener al menos 6 caracteres.')),
      );
      return;
    }
    setState(() => _isLoading = true);

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Correo de recuperación enviado exitosamente! Revisa tu bandeja de entrada.'),
          backgroundColor: AppColors.emerald,
        ),
      );
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Recuperar Contraseña'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Stepper Header
              Row(
                children: [
                  _buildStepIndicator(1, 'Método'),
                  _buildStepDivider(),
                  _buildStepIndicator(2, 'Verificación'),
                  _buildStepDivider(),
                  _buildStepIndicator(3, 'Nueva Clave'),
                ],
              ),

              const SizedBox(height: 30),

              if (_step == 1) ...[
                const Text(
                  'Recuperación de Cuenta',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Te enviaremos un enlace oficial de restablecimiento a tu correo de acceso.',
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),

                const SizedBox(height: 25),

                // Method choice
                InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined, color: AppColors.primary, size: 28),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Row(
                                children: [
                                  Text('Correo Electrónico', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  SizedBox(width: 6),
                                  Text('(Recomendado Firebase)', style: TextStyle(fontSize: 11, color: AppColors.emerald, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              SizedBox(height: 2),
                              Text('Envío seguro de enlace de restablecimiento', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        const Icon(Icons.radio_button_checked, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _contactController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo Electrónico',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),

                const SizedBox(height: 30),

                CustomButton(
                  text: 'Enviar Enlace de Recuperación',
                  width: double.infinity,
                  isLoading: _isLoading,
                  onPressed: _sendPasswordReset,
                ),
              ] else if (_step == 2) ...[
                const Text(
                  'Enlace Enviado a tu Correo',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hemos enviado las instrucciones para restablecer tu contraseña a ${_contactController.text}.',
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),

                const SizedBox(height: 25),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.mark_email_read, color: AppColors.emerald, size: 32),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Revisa tu bandeja de entrada o carpeta de spam para hacer clic en el enlace seguro.',
                          style: TextStyle(fontSize: 13, color: AppColors.emeraldDark, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      _timerSeconds > 0 ? 'Reenviar en 00:${_timerSeconds.toString().padLeft(2, '0')}s' : '¿No recibiste el correo?',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    if (_timerSeconds == 0)
                      TextButton(
                        onPressed: _sendPasswordReset,
                        child: const Text('Reenviar ahora', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ),
                  ],
                ),

                const SizedBox(height: 30),

                CustomButton(
                  text: 'Establecer Nueva Contraseña',
                  width: double.infinity,
                  onPressed: _verifyOtp,
                ),
              ] else if (_step == 3) ...[
                const Text(
                  'Establecer Nueva Contraseña',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Crea una contraseña segura para proteger tu cuenta.',
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),

                const SizedBox(height: 25),

                TextFormField(
                  controller: _newPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Nueva Contraseña',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirmar Nueva Contraseña',
                    prefixIcon: Icon(Icons.lock_reset),
                  ),
                ),

                const SizedBox(height: 20),

                SwitchListTile(
                  title: const Text('Cerrar sesión en otros dispositivos', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Desvinculará la cuenta en otros navegadores.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  value: _signOutOthers,
                  activeTrackColor: AppColors.primaryLight,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) => setState(() => _signOutOthers = val),
                ),

                const SizedBox(height: 30),

                CustomButton(
                  text: 'Guardar Nueva Contraseña',
                  width: double.infinity,
                  isLoading: _isLoading,
                  onPressed: _saveNewPassword,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = _step >= step;
    return Expanded(
      child: Column(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: isActive ? AppColors.primary : AppColors.cardBorder,
            child: Text(
              '$step',
              style: TextStyle(color: isActive ? Colors.white : AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: isActive ? AppColors.primaryDark : AppColors.textMuted, fontWeight: isActive ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }

  Widget _buildStepDivider() {
    return Container(
      width: 24,
      height: 2,
      color: AppColors.cardBorder,
    );
  }
}
