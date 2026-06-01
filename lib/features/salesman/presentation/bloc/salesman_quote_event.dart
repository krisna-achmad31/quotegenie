part of 'salesman_quote_bloc.dart';

sealed class SalesmanQuoteEvent extends Equatable {
  const SalesmanQuoteEvent();

  @override
  List<Object?> get props => [];
}

class SalesmanLoadRequests extends SalesmanQuoteEvent {
  final String salesmanId;
  final String city;
  final String state;

  const SalesmanLoadRequests({
    required this.salesmanId,
    required this.city,
    required this.state,
  });

  @override
  List<Object?> get props => [salesmanId, city, state];
}

class SalesmanAssignRequest extends SalesmanQuoteEvent {
  final String requestId;
  final String salesmanId;
  final String city;
  final String state;

  const SalesmanAssignRequest({
    required this.requestId,
    required this.salesmanId,
    required this.city,
    required this.state,
  });

  @override
  List<Object?> get props => [requestId, salesmanId, city, state];
}

class SalesmanSubmitQuote extends SalesmanQuoteEvent {
  final QuoteEntity quote;
  const SalesmanSubmitQuote(this.quote);

  @override
  List<Object?> get props => [quote];
}
