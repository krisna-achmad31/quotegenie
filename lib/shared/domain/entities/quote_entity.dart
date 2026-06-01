import 'package:equatable/equatable.dart';
import 'quote_status.dart';

class QuoteEntity extends Equatable {
  final String id;
  final String requestId;
  final String salesmanId;
  final double exShowroomPrice;
  final double rtoCharges;
  final double insuranceCharges;
  final double otherCharges;
  final double discount;
  final double onRoadPrice;
  final DateTime offerValidity;
  final QuoteStatus status;
  final DateTime createdAt;

  const QuoteEntity({
    required this.id,
    required this.requestId,
    required this.salesmanId,
    required this.exShowroomPrice,
    required this.rtoCharges,
    required this.insuranceCharges,
    required this.onRoadPrice,
    required this.offerValidity,
    required this.status,
    required this.createdAt,
    this.otherCharges = 0,
    this.discount = 0,
  });

  @override
  List<Object?> get props => [
        id,
        requestId,
        salesmanId,
        exShowroomPrice,
        rtoCharges,
        insuranceCharges,
        otherCharges,
        discount,
        onRoadPrice,
        offerValidity,
        status,
        createdAt,
      ];
}
