import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/whatsapp_button.dart';

class BookingDetailScreen extends StatelessWidget {
  final BookingModel booking;

  const BookingDetailScreen({super.key, required this.booking});

  void _showPdfContractDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.picture_as_pdf, color: Colors.red),
            SizedBox(width: 8),
            Text('Contrato Digital PartyStock', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Folio de Contrato: CONTRATO-${booking.folio}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            Text('Cliente: ${booking.clientName}', style: const TextStyle(fontSize: 12)),
            Text('Bodega Emisora: ${booking.warehouseName}', style: const TextStyle(fontSize: 12)),
            Text('Ubicación de Entrega: ${booking.deliveryAddress}', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.inputFill, borderRadius: BorderRadius.circular(8)),
              child: const Text(
                'Cláusula de Garantía: El arrendatario declara recibir el mobiliario desinfectado en óptimas condiciones y acepta el depósito reembolsable de garantía.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Descargando PDF del Contrato en el dispositivo...')),
              );
            },
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Descargar PDF'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    // Get live updated version if exists
    final liveBooking = appState.bookings.firstWhere((b) => b.id == booking.id, orElse: () => booking);

    final currentStepIndex = liveBooking.status.stepIndex;

    final steps = [
      {'title': 'Reserva Confirmada', 'desc': 'Anticipo o SPEI verificado por Bodega'},
      {'title': 'Asignado a Ruta', 'desc': 'Unidad Isuzu asignada con chofer'},
      {'title': 'En Tránsito', 'desc': 'Repartidor en camino a tu domicilio'},
      {'title': 'Entregado en Evento', 'desc': 'Mobiliario instalado en sitio'},
      {'title': 'Recolectado', 'desc': 'Inventario recogido por la bodega'},
      {'title': 'Garantía Devuelta', 'desc': 'Reembolso sin daños procesado'},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Folio ${liveBooking.folio}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: AppColors.primary),
            tooltip: 'Descargar Contrato',
            onPressed: () => _showPdfContractDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          liveBooking.folio,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Creación: ${liveBooking.createdAt.day}/${liveBooking.createdAt.month}/${liveBooking.createdAt.year}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    StatusBadge(status: liveBooking.status),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Driver Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.local_shipping, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text('Chofer y Unidad Asignada', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.primaryLight,
                          child: Icon(Icons.person, color: AppColors.primary, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(liveBooking.driverName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text('Placas: ${liveBooking.vehiclePlates}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        WhatsAppButton(label: 'Llamar Chofer', phoneNumber: liveBooking.driverPhone),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Timeline Step Tracker Vertical Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Estado de Entrega en Tiempo Real', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ...List.generate(steps.length, (idx) {
                      final isDone = idx <= currentStepIndex;
                      final isCurrent = idx == currentStepIndex;
                      final stepData = steps[idx];

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: isCurrent
                                    ? AppColors.primary
                                    : isDone
                                        ? AppColors.emerald
                                        : AppColors.cardBorder,
                                child: Icon(
                                  isDone ? Icons.check : Icons.circle,
                                  size: 12,
                                  color: isDone || isCurrent ? Colors.white : AppColors.textMuted,
                                ),
                              ),
                              if (idx < steps.length - 1)
                                Container(
                                  width: 2,
                                  height: 36,
                                  color: idx < currentStepIndex ? AppColors.emerald : AppColors.cardBorder,
                                ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    stepData['title']!,
                                    style: TextStyle(
                                      fontWeight: isCurrent || isDone ? FontWeight.bold : FontWeight.normal,
                                      fontSize: 14,
                                      color: isCurrent
                                          ? AppColors.primary
                                          : isDone
                                              ? AppColors.textPrimary
                                              : AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    stepData['desc']!,
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Items Breakdown Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Desglose de Artículos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...liveBooking.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${item.quantity}x ${item.itemName}', style: const TextStyle(fontSize: 13)),
                            Text('\$${item.totalPrice.toStringAsFixed(0)} MXN', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      );
                    }),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Pagado:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(
                          '\$${liveBooking.totalAmount.toStringAsFixed(2)} MXN',
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            CustomButton(
              text: 'Descargar Comprobante PDF',
              width: double.infinity,
              isSecondary: true,
              icon: Icons.picture_as_pdf,
              onPressed: () => _showPdfContractDialog(context),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
