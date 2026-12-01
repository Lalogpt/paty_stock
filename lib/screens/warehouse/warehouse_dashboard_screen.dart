import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';
import 'kanban_logistics_screen.dart';
import 'inventory_management_screen.dart';
import 'financial_reports_screen.dart';

class WarehouseDashboardScreen extends StatelessWidget {
  const WarehouseDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final bookings = appState.bookings;

    final activeCount = bookings.where((b) => b.status != BookingStatus.liquidado && b.status != BookingStatus.cancelado).length;
    final totalRevenue = bookings.fold(0.0, (sum, b) => sum + b.totalAmount);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Header with Shift & Operating Switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Panel de Control Operativo',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          Text(
                            'Bodega Central Metepec / Toluca',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ),

                      // Real-time Operating Switch Toggle
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: appState.isWarehouseOpen ? AppColors.emeraldLight : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: appState.isWarehouseOpen ? AppColors.emerald : Colors.red),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: appState.isWarehouseOpen ? AppColors.emerald : Colors.red,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              appState.isWarehouseOpen ? 'TURNO ACTIVO' : 'BODEGA CERRADA',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: appState.isWarehouseOpen ? AppColors.emeraldDark : Colors.red,
                              ),
                            ),
                            Switch(
                              value: appState.isWarehouseOpen,
                              activeTrackColor: AppColors.emeraldLight,
                              activeThumbColor: AppColors.emerald,
                              onChanged: (v) => appState.setWarehouseOpen(v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Top Stats Summary Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _buildStatCard(
                        title: 'Rentas Activas',
                        value: '$activeCount Pedidos',
                        subtitle: 'Toluca & Metepec',
                        icon: Icons.assignment_outlined,
                        color: AppColors.primary,
                        growthPill: '+14.6%',
                      ),
                      _buildStatCard(
                        title: 'Ingresos del Mes',
                        value: '\$${totalRevenue.toStringAsFixed(0)} MXN',
                        subtitle: 'Facturación bruta',
                        icon: Icons.monetization_on_outlined,
                        color: AppColors.emerald,
                        growthPill: '+8.2%',
                      ),
                      _buildStatCard(
                        title: 'Ocupación Stock',
                        value: '82.4%',
                        subtitle: '240/300 Sillas rentadas',
                        icon: Icons.pie_chart_outline,
                        color: Colors.orange.shade800,
                      ),
                      _buildStatCard(
                        title: 'Entregas de Hoy',
                        value: '4 Rutas',
                        subtitle: '2 Choferes en tránsito',
                        icon: Icons.local_shipping_outlined,
                        color: Colors.blue.shade800,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Quick Action Cards
                  const Text(
                    'Acciones Rápidas de Bodega',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionButton(
                          context,
                          title: 'Gestión Inventario',
                          icon: Icons.inventory_2,
                          color: AppColors.emerald,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const InventoryManagementScreen()),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildQuickActionButton(
                          context,
                          title: 'Pedidos Kanban',
                          icon: Icons.view_kanban_outlined,
                          color: AppColors.primary,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const KanbanLogisticsScreen()),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildQuickActionButton(
                          context,
                          title: 'Reporte Financiero',
                          icon: Icons.analytics_outlined,
                          color: Colors.orange.shade800,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const FinancialReportsScreen()),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Últimas Solicitudes y Reservas',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const KanbanLogisticsScreen()),
                          );
                        },
                        child: const Text('Ver Todo el Kanban', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.emerald)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Active bookings list
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final booking = bookings[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(booking.folio, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.emeraldDark)),
                              StatusBadge(status: booking.status),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('Cliente: ${booking.clientName} (${booking.clientPhone})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('Dirección: ${booking.deliveryAddress}, ${booking.municipality}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Monto: \$${booking.totalAmount.toStringAsFixed(0)} MXN', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text(
                                '${booking.items.fold(0, (sum, i) => sum + i.quantity)} piezas en total',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: bookings.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? growthPill,
  }) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 22),
                if (growthPill != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.emeraldLight, borderRadius: BorderRadius.circular(10)),
                    child: Text(growthPill, style: const TextStyle(color: AppColors.emerald, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
