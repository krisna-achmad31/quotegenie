import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../../../shared/domain/entities/quote_request_entity.dart';
import '../../../../shared/domain/entities/quote_status.dart';
import '../../../../shared/domain/repositories/quote_repository.dart';

part 'request_quote_event.dart';
part 'request_quote_state.dart';

class RequestQuoteBloc extends Bloc<RequestQuoteEvent, RequestQuoteState> {
  final QuoteRepository quoteRepository;

  RequestQuoteBloc({required this.quoteRepository}) : super(const RequestQuoteState()) {
    on<RequestQuoteNextStep>(_onNextStep);
    on<RequestQuotePreviousStep>(_onPreviousStep);
    on<RequestQuoteCategorySelected>(_onCategorySelected);
    on<RequestQuoteVehicleDetailsChanged>(_onVehicleDetailsChanged);
    on<RequestQuoteMakeModelChanged>(_onMakeModelChanged);
    on<RequestQuoteAdditionalDetailsChanged>(_onAdditionalDetailsChanged);
    on<RequestQuoteLocationChanged>(_onLocationChanged);
    on<RequestQuoteShareOptionChanged>(_onShareOptionChanged);
    on<RequestQuoteSubmitted>(_onSubmitted);
  }

  void _onNextStep(RequestQuoteNextStep event, Emitter<RequestQuoteState> emit) {
    final nextIndex = state.step.index + 1;
    if (nextIndex < RequestQuoteStep.values.length) {
      emit(state.copyWith(step: RequestQuoteStep.values[nextIndex]));
    }
  }

  void _onPreviousStep(RequestQuotePreviousStep event, Emitter<RequestQuoteState> emit) {
    final prevIndex = state.step.index - 1;
    if (prevIndex >= 0) {
      emit(state.copyWith(step: RequestQuoteStep.values[prevIndex]));
    }
  }

  void _onCategorySelected(RequestQuoteCategorySelected event, Emitter<RequestQuoteState> emit) {
    emit(state.copyWith(category: event.category));
    add(RequestQuoteNextStep());
  }

  void _onVehicleDetailsChanged(RequestQuoteVehicleDetailsChanged event, Emitter<RequestQuoteState> emit) {
    emit(state.copyWith(
      vehicleType: event.vehicleType,
      usageType: event.usageType,
    ));
  }

  void _onMakeModelChanged(RequestQuoteMakeModelChanged event, Emitter<RequestQuoteState> emit) {
    emit(state.copyWith(
      make: event.make,
      model: event.model,
    ));
  }

  void _onAdditionalDetailsChanged(RequestQuoteAdditionalDetailsChanged event, Emitter<RequestQuoteState> emit) {
    emit(state.copyWith(
      variant: event.variant,
      fuelType: event.fuelType,
      transmission: event.transmission,
      minPrice: event.minPrice,
      maxPrice: event.maxPrice,
      additionalRequirements: event.additionalRequirements,
    ));
  }

  void _onLocationChanged(RequestQuoteLocationChanged event, Emitter<RequestQuoteState> emit) {
    emit(state.copyWith(
      country: event.country,
      state: event.state,
      city: event.city,
    ));
  }

  void _onShareOptionChanged(RequestQuoteShareOptionChanged event, Emitter<RequestQuoteState> emit) {
    emit(state.copyWith(shareOption: event.shareOption));
  }

  Future<void> _onSubmitted(RequestQuoteSubmitted event, Emitter<RequestQuoteState> emit) async {
    emit(state.copyWith(isSubmitting: true));
    
    final id = 'QR-2024-${const Uuid().v4().substring(0, 6).toUpperCase()}';
    
    final request = QuoteRequestEntity(
      id: id,
      customerId: 'CUST-CURRENT', // Mock
      customerName: 'You (Current User)',
      category: state.category ?? 'Vehicles',
      vehicleType: state.vehicleType ?? 'Car',
      usageType: state.usageType ?? 'New',
      make: state.make ?? 'Toyota',
      model: state.model ?? 'Unknown',
      variant: state.variant,
      fuelType: state.fuelType,
      transmission: state.transmission,
      minPrice: state.minPrice,
      maxPrice: state.maxPrice,
      additionalRequirements: state.additionalRequirements,
      country: state.country ?? 'India',
      state: state.state ?? 'Karnataka',
      city: state.city ?? 'Bangalore',
      shareOption: state.shareOption ?? 'None',
      status: QuoteStatus.newRequest,
      createdAt: DateTime.now(),
    );

    try {
      await quoteRepository.submitRequest(request);
      
      emit(state.copyWith(
        isSubmitting: false,
        requestId: id,
        step: RequestQuoteStep.requestSubmitted,
      ));
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, error: e.toString()));
    }
  }
}
