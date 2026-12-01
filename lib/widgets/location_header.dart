import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_colors.dart';

class LocationHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;

  const LocationHeader({
    super.key,
    this.title = 'PartyStock',
    this.showBack = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  void _showLocationPicker(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final zones = ['Metepec / Toluca', 'Toluca Centro', 'Metepec Residencial', 'Lerma / San Mateo', 'Zinacantepec', 'Tenango del Valle'];
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Seleccionar Zona de Cobertura', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 10),
              const Text('Nuestras bodegas locales garantizan entrega puntual en el Valle de Toluca.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 15),
              ...zones.map((zone) => ListTile(
                    leading: const Icon(Icons.location_on, color: AppColors.primary),
                    title: Text(zone, style: TextStyle(fontWeight: appState.selectedMunicipality == zone ? FontWeight.bold : FontWeight.normal)),
                    trailing: appState.selectedMunicipality == zone ? const Icon(Icons.check_circle, color: AppColors.emerald) : null,
                    onTap: () {
                      appState.setSelectedMunicipality(zone);
                      Navigator.pop(ctx);
                    },
                  )),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isSupplierMode = appState.activeRole == 'supplier';

    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.surface,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            )
          : Container(
              margin: const EdgeInsets.only(left: 16),
              child: Image.network(
                'https://cdn-icons-png.flaticon.com/512/3132/3132693.png',
                width: 28,
                height: 28,
                errorBuilder: (ctx, _, __) => const Icon(Icons.inventory_2, color: AppColors.primary, size: 28),
              ),
            ),
      title: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _showLocationPicker(context, appState),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSupplierMode ? AppColors.emeraldLight : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 13,
                    color: isSupplierMode ? AppColors.emerald : AppColors.primary,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    appState.selectedMunicipality.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isSupplierMode ? AppColors.emeraldDark : AppColors.primaryDark,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down, size: 14, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        // Role toggle chip
        InkWell(
          onTap: () {
            final newRole = isSupplierMode ? 'client' : 'supplier';
            appState.setActiveRole(newRole);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  newRole == 'supplier' ? 'Cambiado a Modo Proveedor / Bodega' : 'Cambiado a Modo Cliente / Organizador',
                ),
                backgroundColor: newRole == 'supplier' ? AppColors.emerald : AppColors.primary,
                duration: const Duration(seconds: 2),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSupplierMode ? AppColors.emerald.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isSupplierMode ? AppColors.emerald : AppColors.primary, width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  isSupplierMode ? Icons.storefront : Icons.person,
                  size: 14,
                  color: isSupplierMode ? AppColors.emerald : AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  isSupplierMode ? 'BODEGA' : 'CLIENTE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSupplierMode ? AppColors.emerald : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
