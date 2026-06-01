import '../entities/quote_request_entity.dart';
import '../entities/quote_entity.dart';

abstract class QuoteRepository {
  Future<List<QuoteRequestEntity>> getNewRequestsByLocation(String city, String state);
  Future<List<QuoteRequestEntity>> getMyAssignedRequests(String salesmanId);
  Future<void> submitRequest(QuoteRequestEntity request);
  Future<void> assignRequest(String requestId, String salesmanId);
  Future<void> submitQuote(QuoteEntity quote);
  Future<List<QuoteEntity>> getQuotesBySalesman(String salesmanId);
}
