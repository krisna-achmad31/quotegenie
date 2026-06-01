part of 'salesman_quote_bloc.dart';

enum SalesmanQuoteStatus { initial, loading, loaded, error }

class SalesmanQuoteState extends Equatable {
  final SalesmanQuoteStatus status;
  final List<QuoteRequestEntity> newRequests;
  final List<QuoteRequestEntity> assignedRequests;
  final List<QuoteEntity> sentQuotes;
  final String? errorMessage;

  const SalesmanQuoteState({
    this.status = SalesmanQuoteStatus.initial,
    this.newRequests = const [],
    this.assignedRequests = const [],
    this.sentQuotes = const [],
    this.errorMessage,
  });

  SalesmanQuoteState copyWith({
    SalesmanQuoteStatus? status,
    List<QuoteRequestEntity>? newRequests,
    List<QuoteRequestEntity>? assignedRequests,
    List<QuoteEntity>? sentQuotes,
    String? errorMessage,
  }) {
    return SalesmanQuoteState(
      status: status ?? this.status,
      newRequests: newRequests ?? this.newRequests,
      assignedRequests: assignedRequests ?? this.assignedRequests,
      sentQuotes: sentQuotes ?? this.sentQuotes,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, newRequests, assignedRequests, sentQuotes, errorMessage];
}
