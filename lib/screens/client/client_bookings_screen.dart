import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/whatsapp_button.dart';
import 'booking_detail_screen.dart';

class ClientBookingsScreen extends StatefulWidget {
  const ClientBookingsScreen({super.key});

  @override
  State<ClientBookingsScreen> createState() => _ClientBookingsScreenState();
}

class _ClientBookingsScreenState extends State<ClientBookingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final allBookings = appState.bookings;

    final activeBookings = allBookings
        .where((b) =>
            b.status == BookingStatus.apartado ||
            b.status == BookingStatus.enPreparacion ||
            b.status == BookingStatus.enRuta ||
            b.status == BookingStatus.entregado ||
            b.status == BookingStatus.pendienteRecoleccion)
        .toList();

    final completedBookings = allBookings.where((b) => b.status == BookingStatus.liquidado).toList();

    final canceledBookings = allBookings.where((b) => b.status == BookingStatus.cancelado).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mis Pedidos y Rentas'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            Tab(text: 'Activos (${activeBookings.length})'),
            Tab(text: 'Completados (${completedBookings.length})'),
            Tab(text: 'Cancelados (${canceledBookings.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBookingsList(context, activeBookings, appState),
          _buildBookingsList(context, completedBookings, appState),
          _buildBookingsList(context, canceledBookings, appState),
        ],
      ),
    );
  }

  Widget _buildBookingsList(BuildContext context, List<BookingModel> bookings, AppState appState) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textMuted),
            SizedBox(height: 16),
            Text('No tienes reservas en esta sección', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
            SizedBox(height: 4),
            Text('Cotiza mobiliario en el catálogo para generar un folio.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Folio & Status Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          booking.folio,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${booking.eventStartDate.day}/${booking.eventStartDate.month}/${booking.eventStartDate.year}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    StatusBadge(status: booking.status),
                  ],
                ),

                const Divider(height: 20),

                // Address & Logistics Info
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${booking.deliveryAddress}, ${booking.municipality}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Items summary
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: booking.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('• ${item.quantity}x ${item.itemName}', style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                            Text('\$${item.totalPrice.toStringAsFixed(0)} MXN', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 12),

                // Financial Summary
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total: \$${booking.totalAmount.toStringAsFixed(2)} MXN',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                        ),
                        Text(
                          'Garantía: \$${booking.guaranteeDeposit.toStringAsFixed(0)} MXN (${booking.refundedGuaranteeAmount != null ? "Devuelta" : "Retenida"})',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: booking.refundedGuaranteeAmount != null ? AppColors.emerald : AppColors.statusApartado,
                          ),
                        ),
                      ],
                    ),
                    const WhatsAppButton(label: 'Bodega WhatsApp'),
                  ],
                ),

                const SizedBox(height: 16),

                // Quick Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Ver Detalles / Rastrear',
                        isSecondary: true,
                        icon: Icons.local_shipping_outlined,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookingDetailScreen(booking: booking),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
