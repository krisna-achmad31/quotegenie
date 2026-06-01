part of 'request_quote_bloc.dart';

sealed class RequestQuoteEvent extends Equatable {
  const RequestQuoteEvent();

  @override
  List<Object?> get props => [];
}

class RequestQuoteNextStep extends RequestQuoteEvent {}

class RequestQuotePreviousStep extends RequestQuoteEvent {}

class RequestQuoteCategorySelected extends RequestQuoteEvent {
  final String category;
  const RequestQuoteCategorySelected(this.category);
  @override
  List<Object?> get props => [category];
}

class RequestQuoteVehicleDetailsChanged extends RequestQuoteEvent {
  final String? vehicleType;
  final String? usageType;
  const RequestQuoteVehicleDetailsChanged({this.vehicleType, this.usageType});
  @override
  List<Object?> get props => [vehicleType, usageType];
}

class RequestQuoteMakeModelChanged extends RequestQuoteEvent {
  final String? make;
  final String? model;
  const RequestQuoteMakeModelChanged({this.make, this.model});
  @override
  List<Object?> get props => [make, model];
}

class RequestQuoteAdditionalDetailsChanged extends RequestQuoteEvent {
  final String? variant;
  final String? fuelType;
  final String? transmission;
  final String? minPrice;
  final String? maxPrice;
  final String? additionalRequirements;

  const RequestQuoteAdditionalDetailsChanged({
    this.variant,
    this.fuelType,
    this.transmission,
    this.minPrice,
    this.maxPrice,
    this.additionalRequirements,
  });

  @override
  List<Object?> get props => [
        variant,
        fuelType,
        transmission,
        minPrice,
        maxPrice,
        additionalRequirements,
      ];
}

class RequestQuoteLocationChanged extends RequestQuoteEvent {
  final String? country;
  final String? state;
  final String? city;
  const RequestQuoteLocationChanged({this.country, this.state, this.city});
  @override
  List<Object?> get props => [country, state, city];
}

class RequestQuoteShareOptionChanged extends RequestQuoteEvent {
  final String shareOption;
  const RequestQuoteShareOptionChanged(this.shareOption);
  @override
  List<Object?> get props => [shareOption];
}

class RequestQuoteSubmitted extends RequestQuoteEvent {}
