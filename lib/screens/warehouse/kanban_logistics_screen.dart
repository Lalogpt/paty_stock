import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_badge.dart';

class KanbanLogisticsScreen extends StatefulWidget {
  const KanbanLogisticsScreen({super.key});

  @override
  State<KanbanLogisticsScreen> createState() => _KanbanLogisticsScreenState();
}

class _KanbanLogisticsScreenState extends State<KanbanLogisticsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showDriverAssignmentModal(BuildContext context, BookingModel booking, AppState appState) {
    String selectedDriver = 'Jorge Ramírez (Chofer Asignado)';
    String selectedVehicle = 'MEX-882-A (Camión Isuzu 3.5T)';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Asignar Ruta & Chofer (${booking.folio})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: selectedDriver,
              decoration: const InputDecoration(labelText: 'Chofer de Flotilla'),
              items: const [
                DropdownMenuItem(value: 'Jorge Ramírez (Chofer Asignado)', child: Text('Jorge Ramírez')),
                DropdownMenuItem(value: 'Carlos Mendoza', child: Text('Carlos Mendoza')),
                DropdownMenuItem(value: 'Mario Fuentes', child: Text('Mario Fuentes')),
              ],
              onChanged: (v) {
                if (v != null) selectedDriver = v;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: selectedVehicle,
              decoration: const InputDecoration(labelText: 'Unidad de Carga'),
              items: const [
                DropdownMenuItem(value: 'MEX-882-A (Camión Isuzu 3.5T)', child: Text('Isuzu 3.5T (MEX-882-A)')),
                DropdownMenuItem(value: 'TOL-492-B (Nissan NP300)', child: Text('Nissan NP300 (TOL-492-B)')),
              ],
              onChanged: (v) {
                if (v != null) selectedVehicle = v;
              },
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Despachar a Ruta de Entrega',
              isEmerald: true,
              width: double.infinity,
              onPressed: () {
                appState.updateBookingStatus(booking.id, BookingStatus.enRuta);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Pedido ${booking.folio} despachado a ruta.'), backgroundColor: AppColors.emerald),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showGuaranteeRefundModal(BuildContext context, BookingModel booking, AppState appState) {
    final noteController = TextEditingController(text: 'Mobiliario recibido en excelente estado. Sin roturas ni manchas.');
    final amountController = TextEditingController(text: booking.guaranteeDeposit.toStringAsFixed(0));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Devolución de Garantía (${booking.folio})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Verifica la inspección física realizada por el chofer al recolectar.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monto a Reembolsar (MXN)', prefixIcon: Icon(Icons.attach_money)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: noteController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Notas de Inspección de Recolección', prefixIcon: Icon(Icons.fact_check_outlined)),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Aprobar Reembolso & Liquidar Folio',
              isEmerald: true,
              width: double.infinity,
              onPressed: () {
                final refund = double.tryParse(amountController.text) ?? booking.guaranteeDeposit;
                appState.recordGuaranteeRefund(booking.id, refund, noteController.text.trim());
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Garantía de ${booking.folio} devuelta y folio liquidado.'), backgroundColor: AppColors.emerald),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final bookings = appState.bookings;

    final porConfirmar = bookings.where((b) => b.status == BookingStatus.apartado).toList();
    final enPreparacion = bookings.where((b) => b.status == BookingStatus.enPreparacion).toList();
    final enRuta = bookings.where((b) => b.status == BookingStatus.enRuta).toList();
    final entregados = bookings.where((b) => b.status == BookingStatus.entregado).toList();
    final pendientesRecoleccion = bookings.where((b) => b.status == BookingStatus.pendienteRecoleccion).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pedidos Kanban & Logística'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.emerald,
          labelColor: AppColors.emeraldDark,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            Tab(text: 'Por Confirmar (${porConfirmar.length})'),
            Tab(text: 'En Limpieza (${enPreparacion.length})'),
            Tab(text: 'En Ruta (${enRuta.length})'),
            Tab(text: 'En Evento (${entregados.length})'),
            Tab(text: 'Pend. Recolección (${pendientesRecoleccion.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildKanbanColumn(context, porConfirmar, appState),
          _buildKanbanColumn(context, enPreparacion, appState),
          _buildKanbanColumn(context, enRuta, appState),
          _buildKanbanColumn(context, entregados, appState),
          _buildKanbanColumn(context, pendientesRecoleccion, appState),
        ],
      ),
    );
  }

  Widget _buildKanbanColumn(BuildContext context, List<BookingModel> list, AppState appState) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.inbox, size: 48, color: AppColors.textMuted),
            SizedBox(height: 12),
            Text('No hay pedidos en este estado', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (ctx, idx) {
        final b = list[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(b.folio, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.emeraldDark)),
                    StatusBadge(status: b.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Cliente: ${b.clientName} (${b.clientPhone})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text('Lugar: ${b.deliveryAddress}, ${b.municipality}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text('Notas: ${b.accessNotes.isNotEmpty ? b.accessNotes : "Sin observaciones"}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),

                const Divider(height: 20),

                // Pipeline Quick Advance Action Buttons
                if (b.status == BookingStatus.apartado)
                  CustomButton(
                    text: 'Aprobar & Pasar a Preparación / Limpieza',
                    isEmerald: true,
                    width: double.infinity,
                    onPressed: () => appState.updateBookingStatus(b.id, BookingStatus.enPreparacion),
                  )
                else if (b.status == BookingStatus.enPreparacion)
                  CustomButton(
                    text: 'Asignar Chofer & Despachar a Ruta',
                    width: double.infinity,
                    onPressed: () => _showDriverAssignmentModal(context, b, appState),
                  )
                else if (b.status == BookingStatus.enRuta)
                  CustomButton(
                    text: 'Marcar Entregado en Evento',
                    isEmerald: true,
                    width: double.infinity,
                    onPressed: () => appState.updateBookingStatus(b.id, BookingStatus.entregado),
                  )
                else if (b.status == BookingStatus.entregado)
                  CustomButton(
                    text: 'Solicitar Recolección',
                    isSecondary: true,
                    width: double.infinity,
                    onPressed: () => appState.updateBookingStatus(b.id, BookingStatus.pendienteRecoleccion),
                  )
                else if (b.status == BookingStatus.pendienteRecoleccion)
                  CustomButton(
                    text: 'Registrar Recolección & Devolver Garantía',
                    isEmerald: true,
                    width: double.infinity,
                    onPressed: () => _showGuaranteeRefundModal(context, b, appState),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
