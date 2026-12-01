import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final BookingStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;

    switch (status) {
      case BookingStatus.apartado:
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFFD97706);
        break;
      case BookingStatus.enPreparacion:
        bg = const Color(0xFFE0E7FF);
        text = const Color(0xFF4338CA);
        break;
      case BookingStatus.enRuta:
        bg = const Color(0xFFDBEAFE);
        text = const Color(0xFF1D4ED8);
        break;
      case BookingStatus.entregado:
        bg = const Color(0xFFD1FAE5);
        text = const Color(0xFF047857);
        break;
      case BookingStatus.pendienteRecoleccion:
        bg = const Color(0xFFFFEDD5);
        text = const Color(0xFFC2410C);
        break;
      case BookingStatus.liquidado:
        bg = const Color(0xFFDCFCE7);
        text = AppColors.emerald;
        break;
      case BookingStatus.cancelado:
        bg = const Color(0xFFFEE2E2);
        text = const Color(0xFFB91C1C);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: text,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
