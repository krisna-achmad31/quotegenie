import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/salesman.dart';
import '../../domain/usecases/salesman_usecases.dart';

part 'manage_salesmen_event.dart';
part 'manage_salesmen_state.dart';

class ManageSalesmenBloc
    extends Bloc<ManageSalesmenEvent, ManageSalesmenState> {
  final GetSalesmen getSalesmen;
  final ToggleSalesmanStatus toggleStatus;
  final RemoveSalesman removeSalesman;
  final ResendInvitation resendInvitation;

  ManageSalesmenBloc({
    required this.getSalesmen,
    required this.toggleStatus,
    required this.removeSalesman,
    required this.resendInvitation,
  }) : super(const ManageSalesmenState()) {
    on<ManageSalesmenLoaded>(_onLoaded);
    on<ManageSalesmenRefreshed>(_onRefreshed);
    on<ManageSalesmenSearchChanged>(_onSearchChanged);
    on<ManageSalesmenStatusToggled>(_onStatusToggled);
    on<ManageSalesmenRemoved>(_onRemoved);
  }

  Future<void> _fetch(
    String dealershipId,
    Emitter<ManageSalesmenState> emit, {
    bool isRefresh = false,
  }) async {
    if (!isRefresh) emit(state.copyWith(status: ManageSalesmenStatus.loading));
    final result = await getSalesmen(
      GetSalesmenParams(dealershipId: dealershipId),
    );
    result.fold(
      (failure) => emit(state.copyWith(
        status: ManageSalesmenStatus.error,
        errorMessage: failure.message,
      )),
      (list) => emit(state.copyWith(
        status: ManageSalesmenStatus.loaded,
        salesmen: list,
        dealershipId: dealershipId,
      )),
    );
  }

  Future<void> _onLoaded(
    ManageSalesmenLoaded event,
    Emitter<ManageSalesmenState> emit,
  ) =>
      _fetch(event.dealershipId, emit);

  Future<void> _onRefreshed(
    ManageSalesmenRefreshed event,
    Emitter<ManageSalesmenState> emit,
  ) =>
      _fetch(state.dealershipId, emit, isRefresh: true);

  void _onSearchChanged(
    ManageSalesmenSearchChanged event,
    Emitter<ManageSalesmenState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onStatusToggled(
    ManageSalesmenStatusToggled event,
    Emitter<ManageSalesmenState> emit,
  ) async {
    final result = await toggleStatus(ToggleSalesmanStatusParams(
      salesmanId: event.salesmanId,
      activate: event.activate,
    ));
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (updated) {
        final updatedList = state.salesmen
            .map((s) => s.id == updated.id ? updated : s)
            .toList();
        emit(state.copyWith(salesmen: updatedList));
      },
    );
  }

  Future<void> _onRemoved(
    ManageSalesmenRemoved event,
    Emitter<ManageSalesmenState> emit,
  ) async {
    final result =
        await removeSalesman(RemoveSalesmanParams(salesmanId: event.salesmanId));
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (_) {
        final filtered =
            state.salesmen.where((s) => s.id != event.salesmanId).toList();
        emit(state.copyWith(salesmen: filtered));
      },
    );
  }
}
