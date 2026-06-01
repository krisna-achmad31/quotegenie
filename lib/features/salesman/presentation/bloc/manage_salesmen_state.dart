part of 'manage_salesmen_bloc.dart';

enum ManageSalesmenStatus { initial, loading, loaded, error }

class ManageSalesmenState extends Equatable {
  final ManageSalesmenStatus status;
  final String dealershipId;
  final List<Salesman> salesmen;
  final String searchQuery;
  final String? errorMessage;

  const ManageSalesmenState({
    this.status = ManageSalesmenStatus.initial,
    this.dealershipId = '',
    this.salesmen = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  /// Filtered berdasar search query.
  List<Salesman> get filteredSalesmen {
    if (searchQuery.trim().isEmpty) return salesmen;
    final q = searchQuery.toLowerCase();
    return salesmen.where((s) {
      return s.fullName.toLowerCase().contains(q) ||
          s.phoneNumber.toLowerCase().contains(q) ||
          s.salesmanCode.toLowerCase().contains(q) ||
          (s.email?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  ManageSalesmenState copyWith({
    ManageSalesmenStatus? status,
    String? dealershipId,
    List<Salesman>? salesmen,
    String? searchQuery,
    String? errorMessage,
  }) {
    return ManageSalesmenState(
      status: status ?? this.status,
      dealershipId: dealershipId ?? this.dealershipId,
      salesmen: salesmen ?? this.salesmen,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, dealershipId, salesmen, searchQuery, errorMessage];
}
