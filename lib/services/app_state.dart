import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../models/furniture_item.dart';
import '../models/booking_model.dart';
import 'firestore_service.dart';
import 'storage_service.dart';

class CartItem {
  final FurnitureItem item;
  int quantity;

  CartItem({required this.item, this.quantity = 1});

  double get subtotal => item.pricePerDay * quantity;
}

class AppState extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  // Current user & active role
  UserModel? _currentUser;
  String _activeRole = 'client'; // 'client' or 'supplier'
  String _selectedMunicipality = 'Metepec / Toluca';

  // Event Date Range Picker
  DateTime _eventStartDate = DateTime.now().add(const Duration(days: 2));
  DateTime _eventEndDate = DateTime.now().add(const Duration(days: 3));

  // Cart & Quote state
  final List<CartItem> _cart = [];

  // Warehouse status toggle
  bool _isWarehouseOpen = true;

  // Real-time Collections starting CLEAN from 0 data
  List<FurnitureItem> _furnitureItems = [];
  List<BookingModel> _bookings = [];

  // Stream Subscriptions
  StreamSubscription<List<FurnitureItem>>? _furnitureSubscription;
  StreamSubscription<List<BookingModel>>? _bookingsSubscription;

  // Search and Category filters
  String _searchQuery = '';
  String _selectedCategory = 'Todas';

  AppState() {
    // Start cleanly subscribing to real-time Cloud Firestore collections
    _subscribeToFirestoreStreams();
  }

  @override
  void dispose() {
    _furnitureSubscription?.cancel();
    _bookingsSubscription?.cancel();
    super.dispose();
  }

  // Getters
  UserModel? get currentUser => _currentUser;
  String get activeRole => _activeRole;
  String get selectedMunicipality => _selectedMunicipality;
  DateTime get eventStartDate => _eventStartDate;
  DateTime get eventEndDate => _eventEndDate;
  List<CartItem> get cart => List.unmodifiable(_cart);
  bool get isWarehouseOpen => _isWarehouseOpen;
  List<FurnitureItem> get furnitureItems => _furnitureItems;
  List<BookingModel> get bookings => _bookings;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  int get cartTotalQuantity {
    return _cart.fold(0, (sum, item) => sum + item.quantity);
  }

  double get cartSubtotal {
    return _cart.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  double get freightFee => _cart.isEmpty ? 0.0 : 450.0; // Flat freight in MXN
  double get guaranteeDeposit => cartSubtotal * 0.25; // 25% damage guarantee
  double get totalAmount => cartSubtotal + freightFee + guaranteeDeposit;

  // Actions & Setters
  void setActiveRole(String role) {
    _activeRole = role;
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(activeRole: role);
      _firestoreService.saveUserProfile(_currentUser!);
    }
    _subscribeToFirestoreStreams();
    notifyListeners();
  }

  void setSelectedMunicipality(String municipality) {
    _selectedMunicipality = municipality;
    notifyListeners();
  }

  void setEventDates(DateTime start, DateTime end) {
    _eventStartDate = start;
    _eventEndDate = end;
    notifyListeners();
  }

  void setWarehouseOpen(bool isOpen) {
    _isWarehouseOpen = isOpen;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    _subscribeToFirestoreStreams();
    notifyListeners();
  }

  void loginUser(UserModel user) {
    _currentUser = user;
    _activeRole = user.activeRole;
    _subscribeToFirestoreStreams();
    notifyListeners();
  }

  void logoutUser() {
    _currentUser = null;
    _cart.clear();
    _activeRole = 'client';
    _furnitureSubscription?.cancel();
    _bookingsSubscription?.cancel();
    _furnitureItems = [];
    _bookings = [];
    notifyListeners();
  }

  // Real-time Firestore Subscriptions
  void _subscribeToFirestoreStreams() {
    _furnitureSubscription?.cancel();
    _furnitureSubscription = _firestoreService
        .streamFurnitureItems(category: _selectedCategory)
        .listen((items) {
      _furnitureItems = items;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Error en streamFurnitureItems: $e');
    });

    _bookingsSubscription?.cancel();
    final clientId = _activeRole == 'client' ? _currentUser?.uid : null;
    final warehouseId = _activeRole == 'supplier' ? 'bodega_metepec_01' : null;

    _bookingsSubscription = _firestoreService
        .streamBookings(clientId: clientId, warehouseId: warehouseId)
        .listen((bList) {
      _bookings = bList;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Error en streamBookings: $e');
    });
  }

  // Image upload helper
  Future<String?> pickAndUploadImage({
    required String folder,
    ImageSource source = ImageSource.gallery,
  }) async {
    final xFile = await _storageService.pickImage(source: source);
    if (xFile != null) {
      return await _storageService.uploadImage(file: xFile, folderPath: folder);
    }
    return null;
  }

  // Cart operations
  void addToCart(FurnitureItem item) {
    final index = _cart.indexWhere((element) => element.item.id == item.id);
    if (index >= 0) {
      if (_cart[index].quantity < item.availableStock) {
        _cart[index].quantity++;
      }
    } else {
      if (item.availableStock > 0) {
        _cart.add(CartItem(item: item, quantity: 1));
      }
    }
    notifyListeners();
  }

  void removeFromCart(FurnitureItem item) {
    final index = _cart.indexWhere((element) => element.item.id == item.id);
    if (index >= 0) {
      if (_cart[index].quantity > 1) {
        _cart[index].quantity--;
      } else {
        _cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  int getItemQuantityInCart(String itemId) {
    final item = _cart.firstWhere(
      (element) => element.item.id == itemId,
      orElse: () => CartItem(
        item: FurnitureItem(
          id: '',
          name: '',
          category: '',
          description: '',
          pricePerDay: 0,
          totalStock: 0,
          availableStock: 0,
          imageUrl: '',
        ),
        quantity: 0,
      ),
    );
    return item.quantity;
  }

  // Furniture CRUD & Persistence to Cloud Firestore
  Future<void> addFurnitureItem(FurnitureItem newItem) async {
    _furnitureItems.add(newItem);
    notifyListeners();
    await _firestoreService.saveFurnitureItem(newItem);
  }

  Future<void> updateFurnitureItem(FurnitureItem updatedItem) async {
    final index = _furnitureItems.indexWhere((element) => element.id == updatedItem.id);
    if (index >= 0) {
      _furnitureItems[index] = updatedItem;
      notifyListeners();
    }
    await _firestoreService.saveFurnitureItem(updatedItem);
  }

  Future<void> deleteFurnitureItem(String itemId) async {
    _furnitureItems.removeWhere((element) => element.id == itemId);
    notifyListeners();
    await _firestoreService.deleteFurnitureItem(itemId);
  }

  Future<void> adjustFurnitureStock(String itemId, int stockDelta, {int maintenanceDelta = 0}) async {
    final index = _furnitureItems.indexWhere((element) => element.id == itemId);
    if (index >= 0) {
      final current = _furnitureItems[index];
      final newTotal = (current.totalStock + stockDelta).clamp(0, 9999);
      final newMaint = (current.maintenanceStock + maintenanceDelta).clamp(0, newTotal);
      final newAvail = (newTotal - newMaint).clamp(0, newTotal);

      final updated = current.copyWith(
        totalStock: newTotal,
        availableStock: newAvail,
        maintenanceStock: newMaint,
      );
      _furnitureItems[index] = updated;
      notifyListeners();
      await _firestoreService.saveFurnitureItem(updated);
    }
  }

  // Booking Flow & Cloud Firestore Persistence
  BookingModel createBookingFromCart({
    required String deliveryAddress,
    required String municipality,
    required String postalCode,
    required String accessNotes,
    required String paymentMethod,
    required String clientName,
    required String clientPhone,
  }) {
    final folioNum = 1000 + _bookings.length + 1;
    final folio = '#PST-$folioNum';

    final bookingItems = _cart
        .map((c) => BookingItem(
              itemId: c.item.id,
              itemName: c.item.name,
              quantity: c.quantity,
              pricePerUnit: c.item.pricePerDay,
            ))
        .toList();

    final booking = BookingModel(
      id: 'booking_${DateTime.now().millisecondsSinceEpoch}',
      folio: folio,
      clientId: _currentUser?.uid ?? 'client_demo_01',
      clientName: clientName.isNotEmpty ? clientName : (_currentUser?.fullName ?? 'Sofía Valdés'),
      clientPhone: clientPhone.isNotEmpty ? clientPhone : (_currentUser?.phone ?? '+52 722 456 7890'),
      warehouseId: 'bodega_metepec_01',
      warehouseName: 'Bodega Central Metepec / Toluca',
      items: bookingItems,
      eventStartDate: _eventStartDate,
      eventEndDate: _eventEndDate,
      deliveryAddress: deliveryAddress,
      municipality: municipality,
      postalCode: postalCode,
      accessNotes: accessNotes,
      subtotal: cartSubtotal,
      freightFee: freightFee,
      guaranteeDeposit: guaranteeDeposit,
      taxAmount: 0.0,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      isDepositPaid: true,
      isFullPaid: paymentMethod != 'Efectivo al Entregar (50% anticipo)',
      status: BookingStatus.apartado,
      createdAt: DateTime.now(),
    );

    _bookings.insert(0, booking);
    _cart.clear();
    notifyListeners();

    // Persist to Cloud Firestore
    _firestoreService.saveBooking(booking);

    return booking;
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus newStatus) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index >= 0) {
      _bookings[index] = _bookings[index].copyWith(status: newStatus);
      notifyListeners();
    }
    await _firestoreService.updateBookingStatus(bookingId, newStatus);
  }

  Future<void> recordGuaranteeRefund(String bookingId, double refundAmount, String note) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index >= 0) {
      _bookings[index] = _bookings[index].copyWith(
        status: BookingStatus.liquidado,
        refundedGuaranteeAmount: refundAmount,
        damageNote: note,
        isFullPaid: true,
      );
      notifyListeners();
    }
    await _firestoreService.recordGuaranteeRefund(bookingId, refundAmount, note);
  }
}
