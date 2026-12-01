import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/location_header.dart';
import 'client_bookings_screen.dart';

class BookingQuoteScreen extends StatefulWidget {
  const BookingQuoteScreen({super.key});

  @override
  State<BookingQuoteScreen> createState() => _BookingQuoteScreenState();
}

class _BookingQuoteScreenState extends State<BookingQuoteScreen> {
  final _formKey = GlobalKey<FormState>();

  final _addressController = TextEditingController(text: 'Av. Tecnológico 1250, Col. Providencia');
  final _postalCodeController = TextEditingController(text: '52140');
  final _phoneController = TextEditingController(text: '+52 722 456 7890');
  final _contactNameController = TextEditingController(text: 'Sofía Valdés');
  final _accessNotesController = TextEditingController(text: 'Jardín trasero plano. Subida directa por portón lateral sin escalones.');

  String _selectedMunicipality = 'Metepec';
  String _selectedPaymentMethod = 'Transferencia SPEI';
  bool _includeTax = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _addressController.dispose();
    _postalCodeController.dispose();
    _phoneController.dispose();
    _contactNameController.dispose();
    _accessNotesController.dispose();
    super.dispose();
  }

  void _confirmBooking(AppState appState) async {
    if (appState.cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tu cotización está vacía. Selecciona mobiliario primero.')),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      await Future.delayed(const Duration(milliseconds: 800));

      final newBooking = appState.createBookingFromCart(
        deliveryAddress: _addressController.text.trim(),
        municipality: _selectedMunicipality,
        postalCode: _postalCodeController.text.trim(),
        accessNotes: _accessNotesController.text.trim(),
        paymentMethod: _selectedPaymentMethod,
        clientName: _contactNameController.text.trim(),
        clientPhone: _phoneController.text.trim(),
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      // Show Success Dialog with Generated Folio
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(color: AppColors.emeraldLight, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: AppColors.emerald, size: 54),
              ),
              const SizedBox(height: 16),
              const Text('¡Reserva Confirmada!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(
                'Folio generado: ${newBooking.folio}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              const Text(
                'Hemos enviado la ficha de pago y comprobante de reserva a tu WhatsApp. Tu mobiliario queda apartado.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Ver Mis Pedidos & Rastrear',
                width: double.infinity,
                onPressed: () {
                  Navigator.pop(ctx); // Close dialog
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ClientBookingsScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    final subtotal = appState.cartSubtotal;
    final freight = appState.freightFee;
    final guarantee = appState.guaranteeDeposit;
    final tax = _includeTax ? subtotal * 0.16 : 0.0;
    final total = subtotal + freight + guarantee + tax;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const LocationHeader(title: 'Cotización y Reserva', showBack: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Stepper Header (PASO 2 DE 3)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.primary,
                      child: Text('2', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'PASO 2 DE 3: LOGÍSTICA & CONFIRMACIÓN DE DEPOSITO',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Event Duration & Logistics Card Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.event_available, color: AppColors.primary),
                          SizedBox(width: 8),
                          Text('Resumen de Duración y Bodega', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Inicio de Montaje', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              Text(
                                '${appState.eventStartDate.day}/${appState.eventStartDate.month}/${appState.eventStartDate.year} (09:00 AM)',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('Recolección', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              Text(
                                '${appState.eventEndDate.day}/${appState.eventEndDate.month}/${appState.eventEndDate.year} (11:00 AM)',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.inputFill,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.store, size: 16, color: AppColors.emerald),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Bodega Asignada: Bodega Central Metepec / Toluca (Flete 100% Bonificado)',
                                style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Selected Items List
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Mobiliario Seleccionado', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      if (appState.cart.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: Text('No has seleccionado mobiliario', style: TextStyle(color: AppColors.textMuted))),
                        )
                      else
                        ...appState.cart.map((cartItem) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.inputFill,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    cartItem.item.imageUrl,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, _, __) => const Icon(Icons.event_seat, size: 30, color: AppColors.primary),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cartItem.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      Text(
                                        '\$${cartItem.item.pricePerDay.toStringAsFixed(0)} MXN c/u',
                                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, size: 20, color: AppColors.primary),
                                      onPressed: () => appState.removeFromCart(cartItem.item),
                                    ),
                                    Text('${cartItem.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, size: 20, color: AppColors.primary),
                                      onPressed: () => appState.addToCart(cartItem.item),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Delivery Address Form
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Dirección de Entrega y Contacto', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 14),

                        TextFormField(
                          controller: _contactNameController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre de la Persona que Recibe',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Ingresa el nombre del contacto' : null,
                        ),

                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Teléfono de Contacto en Evento (+52)',
                            prefixIcon: Icon(Icons.phone),
                          ),
                          validator: (val) => val == null || val.length < 10 ? 'Ingresa teléfono válido' : null,
                        ),

                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            labelText: 'Calle, Número Exterior e Interior',
                            prefixIcon: Icon(Icons.home),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Ingresa la dirección de entrega' : null,
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedMunicipality,
                                decoration: const InputDecoration(labelText: 'Municipio'),
                                items: ['Metepec', 'Toluca', 'Lerma', 'Zinacantepec', 'Tenango'].map((m) {
                                  return DropdownMenuItem(value: m, child: Text(m));
                                }).toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _selectedMunicipality = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _postalCodeController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Código Postal'),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _accessNotesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Instrucciones de Acceso / Montaje',
                            prefixIcon: Icon(Icons.notes),
                            hintText: 'Ej. Planta baja, elevador de carga, jardín trasero...',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Guarantee Deposit Refundable Explanation Callout Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.emeraldLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.shield_outlined, color: AppColors.emerald, size: 36),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Garantía contra Daños 100% Reembolsable',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.emeraldDark),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'El depósito de garantía (\$${787} MXN apróx.) se devuelve a tu cuenta en cuanto el chofer recolecta el mobiliario completo.',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Detailed Price Breakdown Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Desglose Financiero', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _buildPriceRow('Subtotal Mobiliario', '\$${subtotal.toStringAsFixed(2)} MXN'),
                      _buildPriceRow('Flete y Logística ($_selectedMunicipality)', '\$${freight.toStringAsFixed(2)} MXN'),
                      _buildPriceRow(
                        'Depósito de Garantía (Reembolsable)',
                        '\$${guarantee.toStringAsFixed(2)} MXN',
                        isHighlight: true,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Requerir Factura (IVA 16%)', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          Switch(
                            value: _includeTax,
                            activeTrackColor: AppColors.primaryLight,
                            activeThumbColor: AppColors.primary,
                            onChanged: (val) => setState(() => _includeTax = val),
                          ),
                        ],
                      ),
                      if (_includeTax) _buildPriceRow('IVA (16%)', '\$${tax.toStringAsFixed(2)} MXN'),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL A LIQUIDAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          Text(
                            '\$${total.toStringAsFixed(2)} MXN',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Payment Method Selector Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Método de Pago', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _buildPaymentOption(
                        title: 'Transferencia SPEI (Recomendado)',
                        subtitle: 'Paga mediante CLABE interbancaria de respuesta instantánea.',
                        icon: Icons.account_balance,
                        value: 'Transferencia SPEI',
                      ),
                      if (_selectedPaymentMethod == 'Transferencia SPEI')
                        Container(
                          margin: const EdgeInsets.only(top: 8, bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: AppColors.inputFill, borderRadius: BorderRadius.circular(8)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('CLABE STP PartyStock:', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              SizedBox(height: 2),
                              Text('646180111122223334', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                              Text('Banco: STP • Beneficiario: PartyStock S.A. de C.V.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      _buildPaymentOption(
                        title: 'Tarjeta de Crédito / Débito',
                        subtitle: 'Pago seguro en línea con Visa, Mastercard o AMEX.',
                        icon: Icons.credit_card,
                        value: 'Tarjeta de Crédito/Débito',
                      ),
                      _buildPaymentOption(
                        title: 'Efectivo al Entregar (50% anticipo)',
                        subtitle: 'Liquida la mitad con el chofer al recibir en tu banquete.',
                        icon: Icons.payments_outlined,
                        value: 'Efectivo al Entregar (50% anticipo)',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              CustomButton(
                text: 'Confirmar Reserva y Generar Folio',
                width: double.infinity,
                isLoading: _isLoading,
                onPressed: () => _confirmBooking(appState),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, String amount, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isHighlight ? AppColors.emeraldDark : AppColors.textSecondary,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
              color: isHighlight ? AppColors.emeraldDark : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _selectedPaymentMethod == value;
    return InkWell(
      onTap: () => setState(() => _selectedPaymentMethod = value),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isSelected ? AppColors.primaryDark : AppColors.textPrimary)),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
