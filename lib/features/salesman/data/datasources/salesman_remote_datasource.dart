import 'dart:math';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/salesman_profile.dart';
import '../models/salesman_model.dart';

abstract class SalesmanRemoteDataSource {
  Future<List<SalesmanModel>> getSalesmen(String dealershipId);
  Future<SalesmanModel> addSalesman({
    required String dealershipId,
    required String fullName,
    required String phoneNumber,
    required String dialCode,
    required String countryCode,
    String? email,
  });
  Future<SalesmanModel> toggleStatus(String salesmanId, bool activate);
  Future<void> removeSalesman(String salesmanId);
  Future<void> resendInvitation(String salesmanId);
}

/// In-memory mock dengan state — Phase 1 cukup untuk simulasi CRUD.
class SalesmanMockDataSource implements SalesmanRemoteDataSource {
  final _random = Random();

  // Seed data sesuai Image 2 screen #6 (Rahul, Amit, Neha)
  final List<SalesmanModel> _storage = [
    SalesmanModel(
      id: 'sm_001',
      salesmanCode: 'SM1001',
      fullName: 'Rahul Sharma',
      phoneNumber: '+919876511111',
      dialCode: '+91',
      countryCode: 'IN',
      email: 'rahul@sunshinemotors.com',
      status: SalesmanStatus.active,
      quotesSent: 32,
      responsesReceived: 18,
      dealsWon: 6,
      addedAt: DateTime.now().subtract(const Duration(days: 45)),
      activatedAt: DateTime.now().subtract(const Duration(days: 45)),
    ),
    SalesmanModel(
      id: 'sm_002',
      salesmanCode: 'SM1002',
      fullName: 'Amit Verma',
      phoneNumber: '+919876522222',
      dialCode: '+91',
      countryCode: 'IN',
      email: 'amit@sunshinemotors.com',
      status: SalesmanStatus.active,
      quotesSent: 22,
      responsesReceived: 11,
      dealsWon: 4,
      addedAt: DateTime.now().subtract(const Duration(days: 30)),
      activatedAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    SalesmanModel(
      id: 'sm_003',
      salesmanCode: 'SM1003',
      fullName: 'Neha Patel',
      phoneNumber: '+919876533333',
      dialCode: '+91',
      countryCode: 'IN',
      email: 'neha@sunshinemotors.com',
      status: SalesmanStatus.inactive,
      quotesSent: 8,
      responsesReceived: 3,
      dealsWon: 1,
      addedAt: DateTime.now().subtract(const Duration(days: 15)),
      activatedAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  Future<void> _delay({int min = 400, int max = 900}) async {
    final ms = min + _random.nextInt(max - min);
    await Future.delayed(Duration(milliseconds: ms));
  }

  @override
  Future<List<SalesmanModel>> getSalesmen(String dealershipId) async {
    await _delay();
    return List.from(_storage);
  }

  @override
  Future<SalesmanModel> addSalesman({
    required String dealershipId,
    required String fullName,
    required String phoneNumber,
    required String dialCode,
    required String countryCode,
    String? email,
  }) async {
    await _delay();
    // Duplicate phone check
    final dup = _storage
        .where((s) => s.phoneNumber == '$dialCode$phoneNumber')
        .firstOrNull;
    if (dup != null) {
      throw ServerException(
        message:
            'A salesman with this phone number already exists in your dealership.',
        statusCode: 409,
      );
    }
    final newSm = SalesmanModel(
      id: 'sm_${_random.nextInt(99999)}',
      salesmanCode: 'SM${1004 + _storage.length}',
      fullName: fullName,
      phoneNumber: '$dialCode$phoneNumber',
      dialCode: dialCode,
      countryCode: countryCode,
      email: email,
      status: SalesmanStatus.pendingActivation,
      addedAt: DateTime.now(),
    );
    _storage.add(newSm);
    return newSm;
  }

  @override
  Future<SalesmanModel> toggleStatus(
      String salesmanId, bool activate) async {
    await _delay();
    final idx = _storage.indexWhere((s) => s.id == salesmanId);
    if (idx == -1) {
      throw ServerException(message: 'Salesman not found', statusCode: 404);
    }
    final old = _storage[idx];
    final updated = SalesmanModel(
      id: old.id,
      salesmanCode: old.salesmanCode,
      fullName: old.fullName,
      phoneNumber: old.phoneNumber,
      dialCode: old.dialCode,
      countryCode: old.countryCode,
      email: old.email,
      profilePhotoUrl: old.profilePhotoUrl,
      status: activate ? SalesmanStatus.active : SalesmanStatus.inactive,
      quotesSent: old.quotesSent,
      responsesReceived: old.responsesReceived,
      dealsWon: old.dealsWon,
      addedAt: old.addedAt,
      activatedAt: old.activatedAt ?? (activate ? DateTime.now() : null),
    );
    _storage[idx] = updated;
    return updated;
  }

  @override
  Future<void> removeSalesman(String salesmanId) async {
    await _delay();
    _storage.removeWhere((s) => s.id == salesmanId);
  }

  @override
  Future<void> resendInvitation(String salesmanId) async {
    await _delay();
    // No-op untuk mock
  }
}
