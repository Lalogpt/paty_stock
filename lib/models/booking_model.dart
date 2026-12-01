class BookingItem {
  final String itemId;
  final String itemName;
  final int quantity;
  final double pricePerUnit;

  BookingItem({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.pricePerUnit,
  });

  double get totalPrice => quantity * pricePerUnit;

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'quantity': quantity,
      'pricePerUnit': pricePerUnit,
    };
  }

  factory BookingItem.fromMap(Map<String, dynamic> map) {
    return BookingItem(
      itemId: map['itemId'] ?? '',
      itemName: map['itemName'] ?? '',
      quantity: map['quantity'] ?? 1,
      pricePerUnit: (map['pricePerUnit'] ?? 0.0).toDouble(),
    );
  }
}

enum BookingStatus {
  apartado, // Reserved / Guarantee pending
  enPreparacion, // Preparing / Cleaning
  enRuta, // In transit to event
  entregado, // Delivered at event location
  pendienteRecoleccion, // Pending pickup after event
  liquidado, // Fully completed & guarantee refunded
  cancelado, // Canceled
}

extension BookingStatusExtension on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.apartado:
        return 'Apartado';
      case BookingStatus.enPreparacion:
        return 'En Preparación';
      case BookingStatus.enRuta:
        return 'En Ruta de Entrega';
      case BookingStatus.entregado:
        return 'Entregado en Evento';
      case BookingStatus.pendienteRecoleccion:
        return 'Pendiente Recolección';
      case BookingStatus.liquidado:
        return 'Liquidado & Finalizado';
      case BookingStatus.cancelado:
        return 'Cancelado';
    }
  }

  int get stepIndex {
    switch (this) {
      case BookingStatus.apartado:
        return 0;
      case BookingStatus.enPreparacion:
        return 1;
      case BookingStatus.enRuta:
        return 2;
      case BookingStatus.entregado:
        return 3;
      case BookingStatus.pendienteRecoleccion:
        return 4;
      case BookingStatus.liquidado:
        return 5;
      case BookingStatus.cancelado:
        return -1;
    }
  }
}

class BookingModel {
  final String id;
  final String folio; // e.g. '#PST-8492'
  final String clientId;
  final String clientName;
  final String clientPhone;
  final String warehouseId;
  final String warehouseName;
  final List<BookingItem> items;
  final DateTime eventStartDate;
  final DateTime eventEndDate;
  final String deliveryAddress;
  final String municipality;
  final String postalCode;
  final String accessNotes;
  final double subtotal;
  final double freightFee;
  final double guaranteeDeposit;
  final double taxAmount;
  final double totalAmount;
  final String paymentMethod; // 'SPEI', 'Tarjeta', 'Efectivo'
  final bool isDepositPaid;
  final bool isFullPaid;
  final BookingStatus status;
  final String driverName;
  final String driverPhone;
  final String vehiclePlates;
  final String? damageNote;
  final double? refundedGuaranteeAmount;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.folio,
    required this.clientId,
    required this.clientName,
    required this.clientPhone,
    required this.warehouseId,
    required this.warehouseName,
    required this.items,
    required this.eventStartDate,
    required this.eventEndDate,
    required this.deliveryAddress,
    required this.municipality,
    required this.postalCode,
    required this.accessNotes,
    required this.subtotal,
    required this.freightFee,
    required this.guaranteeDeposit,
    required this.taxAmount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.isDepositPaid,
    required this.isFullPaid,
    required this.status,
    this.driverName = 'Carlos Mendoza (Flotilla PartyStock)',
    this.driverPhone = '+52 722 987 6543',
    this.vehiclePlates = 'MEX-492-B (ISUZU 3.5T)',
    this.damageNote,
    this.refundedGuaranteeAmount,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'folio': folio,
      'clientId': clientId,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'warehouseId': warehouseId,
      'warehouseName': warehouseName,
      'items': items.map((i) => i.toMap()).toList(),
      'eventStartDate': eventStartDate.toIso8601String(),
      'eventEndDate': eventEndDate.toIso8601String(),
      'deliveryAddress': deliveryAddress,
      'municipality': municipality,
      'postalCode': postalCode,
      'accessNotes': accessNotes,
      'subtotal': subtotal,
      'freightFee': freightFee,
      'guaranteeDeposit': guaranteeDeposit,
      'taxAmount': taxAmount,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'isDepositPaid': isDepositPaid,
      'isFullPaid': isFullPaid,
      'status': status.name,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'vehiclePlates': vehiclePlates,
      'damageNote': damageNote,
      'refundedGuaranteeAmount': refundedGuaranteeAmount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    return BookingModel(
      id: id,
      folio: map['folio'] ?? '#PST-0000',
      clientId: map['clientId'] ?? '',
      clientName: map['clientName'] ?? '',
      clientPhone: map['clientPhone'] ?? '',
      warehouseId: map['warehouseId'] ?? '',
      warehouseName: map['warehouseName'] ?? 'Bodega Toluca / Metepec',
      items: (map['items'] as List? ?? []).map((e) => BookingItem.fromMap(e)).toList(),
      eventStartDate: map['eventStartDate'] != null
          ? DateTime.parse(map['eventStartDate'])
          : DateTime.now(),
      eventEndDate: map['eventEndDate'] != null
          ? DateTime.parse(map['eventEndDate'])
          : DateTime.now().add(const Duration(hours: 24)),
      deliveryAddress: map['deliveryAddress'] ?? '',
      municipality: map['municipality'] ?? 'Metepec',
      postalCode: map['postalCode'] ?? '52140',
      accessNotes: map['accessNotes'] ?? '',
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      freightFee: (map['freightFee'] ?? 0.0).toDouble(),
      guaranteeDeposit: (map['guaranteeDeposit'] ?? 0.0).toDouble(),
      taxAmount: (map['taxAmount'] ?? 0.0).toDouble(),
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      paymentMethod: map['paymentMethod'] ?? 'Transferencia SPEI',
      isDepositPaid: map['isDepositPaid'] ?? true,
      isFullPaid: map['isFullPaid'] ?? false,
      status: BookingStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BookingStatus.apartado,
      ),
      driverName: map['driverName'] ?? 'Carlos Mendoza',
      driverPhone: map['driverPhone'] ?? '+52 722 987 6543',
      vehiclePlates: map['vehiclePlates'] ?? 'MEX-492-B',
      damageNote: map['damageNote'],
      refundedGuaranteeAmount: map['refundedGuaranteeAmount'] != null
          ? (map['refundedGuaranteeAmount']).toDouble()
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  BookingModel copyWith({
    BookingStatus? status,
    String? driverName,
    String? driverPhone,
    String? vehiclePlates,
    String? damageNote,
    double? refundedGuaranteeAmount,
    bool? isFullPaid,
  }) {
    return BookingModel(
      id: id,
      folio: folio,
      clientId: clientId,
      clientName: clientName,
      clientPhone: clientPhone,
      warehouseId: warehouseId,
      warehouseName: warehouseName,
      items: items,
      eventStartDate: eventStartDate,
      eventEndDate: eventEndDate,
      deliveryAddress: deliveryAddress,
      municipality: municipality,
      postalCode: postalCode,
      accessNotes: accessNotes,
      subtotal: subtotal,
      freightFee: freightFee,
      guaranteeDeposit: guaranteeDeposit,
      taxAmount: taxAmount,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      isDepositPaid: isDepositPaid,
      isFullPaid: isFullPaid ?? this.isFullPaid,
      status: status ?? this.status,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      vehiclePlates: vehiclePlates ?? this.vehiclePlates,
      damageNote: damageNote ?? this.damageNote,
      refundedGuaranteeAmount: refundedGuaranteeAmount ?? this.refundedGuaranteeAmount,
      createdAt: createdAt,
    );
  }
}
