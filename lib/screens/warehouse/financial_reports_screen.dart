import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';

class FinancialReportsScreen extends StatefulWidget {
  const FinancialReportsScreen({super.key});

  @override
  State<FinancialReportsScreen> createState() => _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends State<FinancialReportsScreen> {
  String _selectedRange = 'Este mes';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final bookings = appState.bookings;

    final grossRevenue = bookings.fold(0.0, (sum, b) => sum + b.totalAmount);
    final totalGuaranteesHeld = bookings.fold(0.0, (sum, b) => sum + (b.refundedGuaranteeAmount == null ? b.guaranteeDeposit : 0.0));
    final totalGuaranteesRefunded = bookings.fold(0.0, (sum, b) => sum + (b.refundedGuaranteeAmount ?? 0.0));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Reportes Financieros & Garantías'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Resumen Financiero', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                DropdownButton<String>(
                  value: _selectedRange,
                  items: ['Esta semana', 'Este mes', 'Personalizado'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedRange = v);
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Financial Metrics Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _buildFinanceCard(
                  title: 'Ingresos Brutos MXN',
                  amount: '\$${grossRevenue.toStringAsFixed(2)}',
                  subtitle: 'Rentas de mobiliario + fletes',
                  color: AppColors.emerald,
                  icon: Icons.payments,
                ),
                _buildFinanceCard(
                  title: 'Garantías Retenidas',
                  amount: '\$${totalGuaranteesHeld.toStringAsFixed(2)}',
                  subtitle: 'Pendientes por evento activo',
                  color: AppColors.statusApartado,
                  icon: Icons.lock_clock,
                ),
                _buildFinanceCard(
                  title: 'Garantías Reembolsadas',
                  amount: '\$${totalGuaranteesRefunded.toStringAsFixed(2)}',
                  subtitle: 'Devueltas a clientes',
                  color: AppColors.primary,
                  icon: Icons.history,
                ),
                _buildFinanceCard(
                  title: 'Gastos de Mantenimiento',
                  amount: '\$1,250.00',
                  subtitle: 'Limpieza y barnizado',
                  color: Colors.red.shade700,
                  icon: Icons.cleaning_services_outlined,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Revenue breakdown by Category
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ingresos por Categoría de Mobiliario', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    _buildCategoryBar('Sillas Crossback & Tiffany', 0.45, '\$6,420.00 MXN', AppColors.primary),
                    _buildCategoryBar('Mesas Parota & Redondas', 0.30, '\$4,280.00 MXN', AppColors.emerald),
                    _buildCategoryBar('Carpas Arquitectónicas', 0.15, '\$3,400.00 MXN', Colors.orange.shade800),
                    _buildCategoryBar('Pistas & Mantelería', 0.10, '\$1,450.00 MXN', Colors.blue.shade800),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Guarantee Refund Manager List
            const Text('Administrador de Depósitos de Garantía', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 12),

            ...bookings.map((booking) {
              final isRefunded = booking.refundedGuaranteeAmount != null;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(booking.folio, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isRefunded ? AppColors.emeraldLight : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              isRefunded ? 'Garantía Devuelta' : 'Depósito Retenido',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isRefunded ? AppColors.emeraldDark : Colors.orange.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Cliente: ${booking.clientName}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text('Garantía Registrada: \$${booking.guaranteeDeposit.toStringAsFixed(2)} MXN', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      if (isRefunded && booking.damageNote != null) ...[
                        const SizedBox(height: 4),
                        Text('Inspección: ${booking.damageNote}', style: const TextStyle(fontSize: 11, color: AppColors.emeraldDark, fontWeight: FontWeight.w600)),
                      ],
                      if (!isRefunded) ...[
                        const SizedBox(height: 10),
                        CustomButton(
                          text: 'Aprobar & Devolver Depósito',
                          isEmerald: true,
                          width: double.infinity,
                          onPressed: () {
                            appState.recordGuaranteeRefund(
                              booking.id,
                              booking.guaranteeDeposit,
                              'Devolución aprobada desde módulo financiero.',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Garantía de ${booking.folio} transferida al cliente.'), backgroundColor: AppColors.emerald),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceCard({
    required String title,
    required String amount,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 22),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(amount, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
                Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBar(String category, double pct, String amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              Text(amount, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: AppColors.inputFill,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
