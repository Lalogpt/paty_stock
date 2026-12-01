import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/location_header.dart';
import '../../widgets/whatsapp_button.dart';
import '../auth/login_screen.dart';
import 'warehouse_dashboard_screen.dart';
import 'kanban_logistics_screen.dart';
import 'inventory_management_screen.dart';
import 'financial_reports_screen.dart';

class WarehouseMainScreen extends StatefulWidget {
  const WarehouseMainScreen({super.key});

  @override
  State<WarehouseMainScreen> createState() => _WarehouseMainScreenState();
}

class _WarehouseMainScreenState extends State<WarehouseMainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isWideScreen = MediaQuery.of(context).size.width >= 768;

    final pages = [
      const WarehouseDashboardScreen(),
      const KanbanLogisticsScreen(),
      const InventoryManagementScreen(),
      const FinancialReportsScreen(),
      _buildWarehouseProfile(context, appState),
    ];

    if (isWideScreen) {
      return Scaffold(
        body: Row(
          children: [
            // Web / Desktop Navigation Sidebar for Warehouse
            _buildWarehouseWebSidebar(context, appState),
            // Main Content Area
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: pages,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: _selectedIndex == 0 ? const LocationHeader(title: 'PartyStock B2B') : null,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppColors.emerald,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.view_kanban_outlined),
            activeIcon: Icon(Icons.view_kanban),
            label: 'Kanban',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Inventario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Reportes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Bodega',
          ),
        ],
      ),
    );
  }

  Widget _buildWarehouseWebSidebar(BuildContext context, AppState appState) {
    final navItems = [
      {'label': 'Dashboard', 'icon': Icons.dashboard_outlined, 'activeIcon': Icons.dashboard},
      {'label': 'Kanban', 'icon': Icons.view_kanban_outlined, 'activeIcon': Icons.view_kanban},
      {'label': 'Inventario', 'icon': Icons.inventory_2_outlined, 'activeIcon': Icons.inventory_2},
      {'label': 'Reportes', 'icon': Icons.analytics_outlined, 'activeIcon': Icons.analytics},
      {'label': 'Bodega', 'icon': Icons.storefront_outlined, 'activeIcon': Icons.storefront},
    ];

    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.cardBorder, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar Header Brand
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.warehouse, color: AppColors.emerald, size: 24),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'PartyStock B2B',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.emeraldDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, size: 14, color: AppColors.emerald),
                      const SizedBox(width: 4),
                      Text(
                        appState.selectedMunicipality.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.emeraldDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 16),

          // Navigation Links
          Expanded(
            child: ListView.builder(
              itemCount: navItems.length,
              itemBuilder: (ctx, idx) {
                final item = navItems[idx];
                final isSelected = _selectedIndex == idx;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: InkWell(
                    onTap: () => setState(() => _selectedIndex = idx),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.emeraldLight : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected ? (item['activeIcon'] as IconData) : (item['icon'] as IconData),
                            color: isSelected ? AppColors.emerald : AppColors.textSecondary,
                            size: 22,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item['label'] as String,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppColors.emeraldDark : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Footer Role Switcher & Support
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const WhatsAppButton(label: 'Despacho B2B 24/7'),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                    appState.setActiveRole('client');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cambiado a Modo Cliente / Organizador'), backgroundColor: AppColors.primary),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.person, color: AppColors.primary, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Cambiar a Modo Cliente',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarehouseProfile(BuildContext context, AppState appState) {
    final user = appState.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Perfil de Bodega B2B')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.emeraldLight,
                      child: Icon(Icons.warehouse, size: 36, color: AppColors.emerald),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.businessName ?? 'Bodega Central Toluca & Metepec', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          Text('Administrador: ${user?.fullName ?? "Carlos Mendoza"}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Row(
                            children: const [
                              Icon(Icons.verified, color: AppColors.emerald, size: 14),
                              SizedBox(width: 4),
                              Text('Bodega Verificada PartyStock', style: TextStyle(fontSize: 11, color: AppColors.emeraldDark, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.location_on, color: AppColors.emerald),
                    title: const Text('Dirección de la Bodega'),
                    subtitle: Text(user?.warehouseAddress ?? 'Vía José María Morelos 1400, San Salvador Tizatlalli'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.local_shipping, color: AppColors.emerald),
                    title: const Text('Zonas de Cobertura Propia'),
                    subtitle: const Text('Toluca Centro, Metepec Residencial, Lerma, Zinacantepec, Tenango'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.chat, color: Color(0xFF25D366)),
                    title: const Text('Línea Directa de Despacho'),
                    trailing: const WhatsAppButton(label: 'Despacho'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () {
                appState.logoutUser();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text('Cerrar Sesión de Bodega', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
