import 'package:equatable/equatable.dart';
import 'quote_status.dart';

class QuoteRequestEntity extends Equatable {
  final String id;
  final String customerId;
  final String customerName;
  final String category;
  final String vehicleType;
  final String usageType;
  final String make;
  final String model;
  final String? variant;
  final String? fuelType;
  final String? transmission;
  final String? minPrice;
  final String? maxPrice;
  final String? additionalRequirements;
  final String country;
  final String state;
  final String city;
  final String shareOption; // Phone, Email, Both, None
  final String? customerPhone;
  final String? customerEmail;
  final QuoteStatus status;
  final DateTime createdAt;
  final String? assignedSalesmanId;

  const QuoteRequestEntity({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.category,
    required this.vehicleType,
    required this.usageType,
    required this.make,
    required this.model,
    required this.country,
    required this.state,
    required this.city,
    required this.shareOption,
    required this.status,
    required this.createdAt,
    this.variant,
    this.fuelType,
    this.transmission,
    this.minPrice,
    this.maxPrice,
    this.additionalRequirements,
    this.customerPhone,
    this.customerEmail,
    this.assignedSalesmanId,
  });

  QuoteRequestEntity copyWith({
    QuoteStatus? status,
    String? assignedSalesmanId,
  }) {
    return QuoteRequestEntity(
      id: id,
      customerId: customerId,
      customerName: customerName,
      category: category,
      vehicleType: vehicleType,
      usageType: usageType,
      make: make,
      model: model,
      country: country,
      state: state,
      city: city,
      shareOption: shareOption,
      status: status ?? this.status,
      createdAt: createdAt,
      variant: variant,
      fuelType: fuelType,
      transmission: transmission,
      minPrice: minPrice,
      maxPrice: maxPrice,
      additionalRequirements: additionalRequirements,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      assignedSalesmanId: assignedSalesmanId ?? this.assignedSalesmanId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        customerName,
        category,
        vehicleType,
        usageType,
        make,
        model,
        variant,
        fuelType,
        transmission,
        minPrice,
        maxPrice,
        additionalRequirements,
        country,
        state,
        city,
        shareOption,
        customerPhone,
        customerEmail,
        status,
        createdAt,
        assignedSalesmanId,
      ];
}
