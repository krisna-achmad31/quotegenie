import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../shared/domain/entities/quote_request_entity.dart';
import '../../../../shared/domain/entities/quote_entity.dart';
import '../../../../shared/domain/repositories/quote_repository.dart';

part 'salesman_quote_event.dart';
part 'salesman_quote_state.dart';

class SalesmanQuoteBloc extends Bloc<SalesmanQuoteEvent, SalesmanQuoteState> {
  final QuoteRepository quoteRepository;

  SalesmanQuoteBloc({required this.quoteRepository}) : super(const SalesmanQuoteState()) {
    on<SalesmanLoadRequests>(_onLoadRequests);
    on<SalesmanAssignRequest>(_onAssignRequest);
    on<SalesmanSubmitQuote>(_onSubmitQuote);
  }

  Future<void> _onLoadRequests(SalesmanLoadRequests event, Emitter<SalesmanQuoteState> emit) async {
    emit(state.copyWith(status: SalesmanQuoteStatus.loading));
    try {
      final newRequests = await quoteRepository.getNewRequestsByLocation(event.city, event.state);
      final assignedRequests = await quoteRepository.getMyAssignedRequests(event.salesmanId);
      final sentQuotes = await quoteRepository.getQuotesBySalesman(event.salesmanId);
      
      emit(state.copyWith(
        status: SalesmanQuoteStatus.loaded,
        newRequests: newRequests,
        assignedRequests: assignedRequests,
        sentQuotes: sentQuotes,
      ));
    } catch (e) {
      emit(state.copyWith(status: SalesmanQuoteStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onAssignRequest(SalesmanAssignRequest event, Emitter<SalesmanQuoteState> emit) async {
    try {
      await quoteRepository.assignRequest(event.requestId, event.salesmanId);
      add(SalesmanLoadRequests(salesmanId: event.salesmanId, city: event.city, state: event.state));
    } catch (e) {
      emit(state.copyWith(status: SalesmanQuoteStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onSubmitQuote(SalesmanSubmitQuote event, Emitter<SalesmanQuoteState> emit) async {
    emit(state.copyWith(status: SalesmanQuoteStatus.loading));
    try {
      await quoteRepository.submitQuote(event.quote);
      // Refresh to update dashboard tabs
      // Since we don't have city/state in this event, we might need a better refresh strategy 
      // or just emit success state. For mock, we refresh manually later.
      emit(state.copyWith(status: SalesmanQuoteStatus.loaded));
    } catch (e) {
      emit(state.copyWith(status: SalesmanQuoteStatus.error, errorMessage: e.toString()));
    }
  }
}
