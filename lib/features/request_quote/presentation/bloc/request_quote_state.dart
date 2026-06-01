part of 'request_quote_bloc.dart';

enum RequestQuoteStep {
  categorySelection,
  vehicleUsageDetails,
  makeModel,
  additionalDetails,
  locationCoverage,
  shareDetails,
  reviewSubmit,
  requestSubmitted,
}

class RequestQuoteState extends Equatable {
  final RequestQuoteStep step;
  
  // Data for each step
  final String? category;
  final String? vehicleType;
  final String? usageType;
  final String? make;
  final String? model;
  final String? variant;
  final String? fuelType;
  final String? transmission;
  final String? minPrice;
  final String? maxPrice;
  final String? additionalRequirements;
  final String? country;
  final String? state;
  final String? city;
  final String? shareOption;
  
  // Submission status
  final bool isSubmitting;
  final String? requestId;
  final String? error;

  const RequestQuoteState({
    this.step = RequestQuoteStep.categorySelection,
    this.category,
    this.vehicleType,
    this.usageType,
    this.make,
    this.model,
    this.variant,
    this.fuelType,
    this.transmission,
    this.minPrice,
    this.maxPrice,
    this.additionalRequirements,
    this.country = 'India',
    this.state,
    this.city,
    this.shareOption,
    this.isSubmitting = false,
    this.requestId,
    this.error,
  });

  RequestQuoteState copyWith({
    RequestQuoteStep? step,
    String? category,
    String? vehicleType,
    String? usageType,
    String? make,
    String? model,
    String? variant,
    String? fuelType,
    String? transmission,
    String? minPrice,
    String? maxPrice,
    String? additionalRequirements,
    String? country,
    String? state,
    String? city,
    String? shareOption,
    bool? isSubmitting,
    String? requestId,
    String? error,
  }) {
    return RequestQuoteState(
      step: step ?? this.step,
      category: category ?? this.category,
      vehicleType: vehicleType ?? this.vehicleType,
      usageType: usageType ?? this.usageType,
      make: make ?? this.make,
      model: model ?? this.model,
      variant: variant ?? this.variant,
      fuelType: fuelType ?? this.fuelType,
      transmission: transmission ?? this.transmission,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      additionalRequirements: additionalRequirements ?? this.additionalRequirements,
      country: country ?? this.country,
      state: state ?? this.state,
      city: city ?? this.city,
      shareOption: shareOption ?? this.shareOption,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      requestId: requestId ?? this.requestId,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        step,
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
        isSubmitting,
        requestId,
        error,
      ];
}
