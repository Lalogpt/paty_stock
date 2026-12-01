import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/furniture_item.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';

class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({super.key});

  @override
  State<InventoryManagementScreen> createState() => _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Todas';

  final List<String> _categories = [
    'Todas',
    'Sillas',
    'Mesas',
    'Carpas',
    'Mantelería',
    'Pistas & Iluminación',
    'Vajillas & Cristalería',
  ];

  void _showAddEditModal(BuildContext context, AppState appState, {FurnitureItem? itemToEdit}) {
    final nameController = TextEditingController(text: itemToEdit?.name ?? '');
    final categoryValue = itemToEdit?.category ?? 'Sillas';
    final priceController = TextEditingController(text: itemToEdit != null ? itemToEdit.pricePerDay.toStringAsFixed(0) : '50');
    final stockController = TextEditingController(text: itemToEdit != null ? itemToEdit.totalStock.toString() : '100');
    final feeController = TextEditingController(text: itemToEdit != null ? itemToEdit.replacementFee.toStringAsFixed(0) : '600');
    final descController = TextEditingController(text: itemToEdit?.description ?? '');
    final imageUrlController = TextEditingController(text: itemToEdit?.imageUrl ?? '');

    String selectedCat = categoryValue;
    bool isUploadingImage = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    itemToEdit == null ? 'Nuevo Mobiliario en Bodega' : 'Editar Artículo',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 16),

                  // Image Preview & Upload Button to Firebase Storage
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.inputFill,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: imageUrlController.text.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    imageUrlController.text,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, _, __) => const Icon(Icons.event_seat, size: 40, color: AppColors.emerald),
                                  ),
                                )
                              : const Icon(Icons.add_a_photo, size: 36, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 8),
                        if (isUploadingImage)
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.emerald),
                            ),
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () async {
                                  setModalState(() => isUploadingImage = true);
                                  final url = await appState.pickAndUploadImage(
                                    folder: 'furniture',
                                    source: ImageSource.gallery,
                                  );
                                  setModalState(() {
                                    isUploadingImage = false;
                                    if (url != null) imageUrlController.text = url;
                                  });
                                },
                                icon: const Icon(Icons.photo_library, size: 16),
                                label: const Text('Galería', style: TextStyle(fontSize: 12)),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  setModalState(() => isUploadingImage = true);
                                  final url = await appState.pickAndUploadImage(
                                    folder: 'furniture',
                                    source: ImageSource.camera,
                                  );
                                  setModalState(() {
                                    isUploadingImage = false;
                                    if (url != null) imageUrlController.text = url;
                                  });
                                },
                                icon: const Icon(Icons.camera_alt, size: 16),
                                label: const Text('Cámara', style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nombre del Artículo / Modelo', prefixIcon: Icon(Icons.event_seat)),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _categories.contains(selectedCat) ? selectedCat : 'Sillas',
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items: _categories.where((c) => c != 'Todas').map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) {
                      if (v != null) selectedCat = v;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Precio / Día (MXN)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: stockController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Stock Total'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: feeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Reposición por Daño (MXN)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    text: itemToEdit == null ? 'Guardar en Bodega & Cloud' : 'Actualizar Cambios',
                    isEmerald: true,
                    width: double.infinity,
                    onPressed: () async {
                      if (nameController.text.isEmpty) return;

                      final stock = int.tryParse(stockController.text) ?? 10;
                      final price = double.tryParse(priceController.text) ?? 50.0;
                      final fee = double.tryParse(feeController.text) ?? 500.0;
                      final fallbackUrl = imageUrlController.text.isNotEmpty
                          ? imageUrlController.text
                          : 'https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&fit=crop&q=80&w=400';

                      if (itemToEdit == null) {
                        final newItem = FurnitureItem(
                          id: 'item_${DateTime.now().millisecondsSinceEpoch}',
                          name: nameController.text.trim(),
                          category: selectedCat,
                          description: descController.text.trim(),
                          pricePerDay: price,
                          totalStock: stock,
                          availableStock: stock,
                          replacementFee: fee,
                          imageUrl: fallbackUrl,
                        );
                        await appState.addFurnitureItem(newItem);
                      } else {
                        final updated = itemToEdit.copyWith(
                          name: nameController.text.trim(),
                          category: selectedCat,
                          description: descController.text.trim(),
                          pricePerDay: price,
                          totalStock: stock,
                          replacementFee: fee,
                          imageUrl: fallbackUrl,
                        );
                        await appState.updateFurnitureItem(updated);
                      }

                      if (context.mounted) Navigator.pop(ctx);
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final items = appState.furnitureItems.where((i) {
      final matchesSearch = i.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCat = _selectedCategory == 'Todas' || i.category == _selectedCategory;
      return matchesSearch && matchesCat;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Gestión de Inventario & Stock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.emerald, size: 28),
            onPressed: () => _showAddEditModal(context, appState),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    hintText: 'Buscar mobiliario en bodega...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppColors.emerald,
                          labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary),
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedCategory = cat);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textMuted),
                          const SizedBox(height: 16),
                          const Text(
                            'No hay mobiliario registrado en esta bodega aún',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Presiona el botón "+" o "Nuevo Mobiliario" para publicar tu primer artículo.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                          const SizedBox(height: 20),
                          CustomButton(
                            text: 'Agregar Primer Mobiliario',
                            isEmerald: true,
                            icon: Icons.add,
                            onPressed: () => _showAddEditModal(context, appState),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    itemBuilder: (ctx, idx) {
                      final item = items[idx];
                      final rentedCount = item.totalStock - item.availableStock - item.maintenanceStock;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  item.imageUrl,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, _, __) => const Icon(Icons.event_seat, size: 40, color: AppColors.emerald),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    Text('\$${item.pricePerDay.toStringAsFixed(0)} MXN / día • Reposición \$${item.replacementFee.toStringAsFixed(0)} MXN', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        _buildStockBadge('Total: ${item.totalStock}', Colors.grey),
                                        const SizedBox(width: 4),
                                        _buildStockBadge('Disp: ${item.availableStock}', AppColors.emerald),
                                        const SizedBox(width: 4),
                                        _buildStockBadge('Rent: $rentedCount', AppColors.primary),
                                        const SizedBox(width: 4),
                                        _buildStockBadge('Rep: ${item.maintenanceStock}', Colors.orange.shade800),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20, color: AppColors.primary),
                                    onPressed: () => _showAddEditModal(context, appState, itemToEdit: item),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.remove_circle, size: 20, color: Colors.red),
                                        onPressed: () => appState.adjustFurnitureStock(item.id, -1),
                                      ),
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.add_circle, size: 20, color: AppColors.emerald),
                                        onPressed: () => appState.adjustFurnitureStock(item.id, 1),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditModal(context, appState),
        backgroundColor: AppColors.emerald,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nuevo Mobiliario', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStockBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
