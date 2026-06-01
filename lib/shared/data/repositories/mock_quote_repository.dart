import '../../domain/entities/quote_request_entity.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/entities/quote_status.dart';
import '../../domain/repositories/quote_repository.dart';

class MockQuoteRepository implements QuoteRepository {
  final List<QuoteRequestEntity> _requests = [];
  final List<QuoteEntity> _quotes = [];

  MockQuoteRepository() {
    _seedData();
  }

  void _seedData() {
    _requests.addAll([
      QuoteRequestEntity(
        id: 'QR-2024-T001',
        customerId: 'CUST-001',
        customerName: 'John Doe',
        category: 'Vehicles',
        vehicleType: 'Car',
        usageType: 'New',
        make: 'Toyota',
        model: 'Fortuner',
        variant: '4x4 Diesel AT',
        fuelType: 'Diesel',
        country: 'India',
        state: 'Karnataka',
        city: 'Bangalore',
        shareOption: 'Both',
        customerPhone: '+91 98765 43210',
        customerEmail: 'john.doe@email.com',
        status: QuoteStatus.newRequest,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        minPrice: '32,00,000',
        maxPrice: '38,00,000',
      ),
      QuoteRequestEntity(
        id: 'QR-2024-H002',
        customerId: 'CUST-002',
        customerName: 'Anonymous Customer',
        category: 'Vehicles',
        vehicleType: 'Car',
        usageType: 'Used',
        make: 'Hyundai',
        model: 'Creta',
        country: 'India',
        state: 'Karnataka',
        city: 'Bangalore',
        shareOption: 'None',
        status: QuoteStatus.newRequest,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        minPrice: '12,00,000',
        maxPrice: '15,00,000',
      ),
      QuoteRequestEntity(
        id: 'QR-2024-K003',
        customerId: 'CUST-003',
        customerName: 'Jane Smith',
        category: 'Vehicles',
        vehicleType: 'Car',
        usageType: 'New',
        make: 'Kia',
        model: 'Seltos',
        country: 'India',
        state: 'Karnataka',
        city: 'Bangalore',
        shareOption: 'Phone',
        customerPhone: '+91 99999 88888',
        status: QuoteStatus.newRequest,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        minPrice: '18,00,000',
        maxPrice: '22,00,000',
      ),
    ]);
  }

  @override
  Future<List<QuoteRequestEntity>> getNewRequestsByLocation(String city, String state) async {
    return _requests.where((r) => r.city == city && r.state == state && r.status == QuoteStatus.newRequest).toList();
  }

  @override
  Future<List<QuoteRequestEntity>> getMyAssignedRequests(String salesmanId) async {
    return _requests.where((r) => r.assignedSalesmanId == salesmanId).toList();
  }

  @override
  Future<void> submitRequest(QuoteRequestEntity request) async {
    _requests.add(request);
  }

  @override
  Future<void> assignRequest(String requestId, String salesmanId) async {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(
        status: QuoteStatus.inProgress,
        assignedSalesmanId: salesmanId,
      );
    }
  }

  @override
  Future<void> submitQuote(QuoteEntity quote) async {
    _quotes.add(quote);
    final index = _requests.indexWhere((r) => r.id == quote.requestId);
    if (index != -1) {
       _requests[index] = _requests[index].copyWith(status: QuoteStatus.sent);
    }
  }

  @override
  Future<List<QuoteEntity>> getQuotesBySalesman(String salesmanId) async {
    return _quotes.where((q) => q.salesmanId == salesmanId).toList();
  }
}
