import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/location_header.dart';
import '../../widgets/whatsapp_button.dart';
import '../auth/login_screen.dart';
import 'explore_catalog_screen.dart';
import 'booking_quote_screen.dart';
import 'client_bookings_screen.dart';

class ClientMainScreen extends StatefulWidget {
  const ClientMainScreen({super.key});

  @override
  State<ClientMainScreen> createState() => _ClientMainScreenState();
}

class _ClientMainScreenState extends State<ClientMainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isWideScreen = MediaQuery.of(context).size.width >= 768;

    final pages = [
      const ExploreCatalogScreen(),
      const BookingQuoteScreen(),
      const ClientBookingsScreen(),
      _buildProfileScreen(context, appState),
    ];

    if (isWideScreen) {
      return Scaffold(
        body: Row(
          children: [
            // Web / Desktop Navigation Sidebar
            _buildWebSidebar(context, appState),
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
      appBar: _selectedIndex == 0 ? const LocationHeader(title: 'PartyStock') : null,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_bag_outlined),
                if (appState.cart.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
                    ),
                  ),
              ],
            ),
            activeIcon: const Icon(Icons.shopping_bag),
            label: 'Cotización',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Mis Pedidos',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Mi Perfil',
          ),
        ],
      ),
    );
  }

  Widget _buildWebSidebar(BuildContext context, AppState appState) {
    final navItems = [
      {'label': 'Explorar', 'icon': Icons.explore_outlined, 'activeIcon': Icons.explore},
      {'label': 'Cotización', 'icon': Icons.shopping_bag_outlined, 'activeIcon': Icons.shopping_bag, 'badge': appState.cartTotalQuantity},
      {'label': 'Mis Pedidos', 'icon': Icons.receipt_long_outlined, 'activeIcon': Icons.receipt_long},
      {'label': 'Mi Perfil', 'icon': Icons.person_outline, 'activeIcon': Icons.person},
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
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.event_seat, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'PartyStock',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        appState.selectedMunicipality.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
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
                final badge = item['badge'] as int?;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: InkWell(
                    onTap: () => setState(() => _selectedIndex = idx),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryLight : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected ? (item['activeIcon'] as IconData) : (item['icon'] as IconData),
                            color: isSelected ? AppColors.primary : AppColors.textSecondary,
                            size: 22,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item['label'] as String,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (badge != null && badge > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$badge',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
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
                const WhatsAppButton(label: 'Soporte Web 24/7'),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                    appState.setActiveRole('supplier');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cambiado a Modo Proveedor / Bodega'), backgroundColor: AppColors.emerald),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.emerald.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.storefront, color: AppColors.emerald, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Cambiar a Modo Bodega',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.emeraldDark),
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

  Widget _buildProfileScreen(BuildContext context, AppState appState) {
    final user = appState.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Mi Perfil de Organizador')),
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
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(Icons.person, size: 36, color: AppColors.primary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.fullName ?? 'Sofía Valdés', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(user?.email ?? 'sofia.valdes@example.com', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Text('Zona: ${appState.selectedMunicipality}', style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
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
                    leading: const Icon(Icons.phone, color: AppColors.primary),
                    title: const Text('Teléfono de Contacto'),
                    subtitle: Text(user?.phone ?? '+52 722 456 7890'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.shield, color: AppColors.emerald),
                    title: const Text('Garantía y Reembolsos'),
                    subtitle: const Text('Política de 0 deducible por desgaste normal'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.support_agent, color: Color(0xFF25D366)),
                    title: const Text('Asistencia 24/7 Toluca & Metepec'),
                    trailing: const WhatsAppButton(label: 'Chat'),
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
              label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
