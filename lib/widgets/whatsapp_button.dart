import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class WhatsAppButton extends StatelessWidget {
  final String label;
  final String phoneNumber;
  final bool isFloating;

  const WhatsAppButton({
    super.key,
    this.label = 'Soporte WhatsApp 24/7',
    this.phoneNumber = '+52 722 123 4567',
    this.isFloating = false,
  });

  void _showWhatsAppDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.chat_bubble, color: Color(0xFF25D366)),
            SizedBox(width: 8),
            Text('Atención WhatsApp PartyStock', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Asistencia inmediata para cotizaciones, logística y dudas en Toluca & Metepec.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.phone, color: Color(0xFF25D366), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    phoneNumber,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.emeraldDark),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Abriendo chat con WhatsApp ($phoneNumber)...'),
                  backgroundColor: const Color(0xFF25D366),
                ),
              );
            },
            icon: const Icon(Icons.send, size: 16),
            label: const Text('Iniciar Chat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isFloating) {
      return FloatingActionButton.extended(
        onPressed: () => _showWhatsAppDialog(context),
        backgroundColor: const Color(0xFF25D366),
        icon: const Icon(Icons.chat, color: Colors.white),
        label: const Text('WhatsApp 24/7', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      );
    }

    return InkWell(
      onTap: () => _showWhatsAppDialog(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.chat, color: Color(0xFF16A34A), size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF15803D),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
