import 'dart:math';

import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/geolocation_service.dart';
import '../../../dealership/domain/entities/dealership_profile.dart';
import '../../../salesman/domain/entities/salesman_profile.dart';
import '../../domain/entities/auth_purpose.dart';
import '../../domain/entities/auth_result.dart';
import '../../domain/entities/user.dart';
import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

/// Mock datasource untuk Phase 1.
///
/// === DUMMY PHONE NUMBER MAPPING ===
/// (OTP selalu 123456 untuk semua)
///
/// CUSTOMER:
///   9999999999 → existing customer (John Doe)
///   any other  → new user (lanjut signup)
///
/// DEALER (purpose: dealerLogin):
///   8888888888 → APPROVED dealer (Sunshine Motors, login sukses)
///   8888880001 → PENDING dealer (access denied)
///   8888880002 → REJECTED dealer (access denied)
///   8888880003 → SUSPENDED dealer (access denied)
///   any other  → phone not registered as dealer (access denied)
///
/// SALESMAN (purpose: salesmanLogin):
///   7777777777 → ACTIVE salesman (Rahul Sharma)
///   7777770001 → PENDING_ACTIVATION (need to verify via dealer invite)
///   7777770002 → INACTIVE (disabled)
///   7777770003 → REMOVED
///   any other  → not associated with any dealership
///
class AuthMockDataSource implements AuthRemoteDataSource {
  final GeolocationService geolocationService;
  final _random = Random();

  AuthMockDataSource({required this.geolocationService});

  Future<void> _delay({int min = 600, int max = 1200}) async {
    final ms = min + _random.nextInt(max - min);
    await Future.delayed(Duration(milliseconds: ms));
  }

  @override
  Future<DetectedCountry> detectCountry() async {
    await _delay(min: 300, max: 600);
    return geolocationService.detectCountry();
  }

  @override
  Future<void> sendOtp({
    required String phoneNumber,
    required String dialCode,
    required AuthPurpose purpose,
  }) async {
    await _delay();
    if (phoneNumber == '0000000000') {
      throw ServerException(
        message: 'Failed to send OTP. Please try again.',
        statusCode: 500,
      );
    }
    // sukses untuk semua purpose
  }

  @override
  Future<AuthResult> verifyOtp({
    required String phoneNumber,
    required String dialCode,
    required String otp,
    required AuthPurpose purpose,
  }) async {
    await _delay();

    if (otp != '123456') {
      throw InvalidOtpException(message: 'Invalid OTP. Use 123456 for demo.');
    }

    switch (purpose) {
      case AuthPurpose.customerLogin:
        return _resolveCustomer(phoneNumber, dialCode);
      case AuthPurpose.dealerLogin:
        return _resolveDealer(phoneNumber, dialCode);
      case AuthPurpose.salesmanLogin:
        return _resolveSalesman(phoneNumber, dialCode);
      case AuthPurpose.salesmanActivation:
        return _resolveSalesmanActivation(phoneNumber, dialCode);
    }
  }

  // ===== CUSTOMER RESOLUTION =====
  AuthResult _resolveCustomer(String phone, String dial) {
    if (phone == '9999999999') {
      final user = UserModel(
        id: 'cust_001',
        fullName: 'John Doe',
        phoneNumber: '$dial$phone',
        email: 'john.doe@gmail.com',
        role: UserRole.customer,
        countryCode: _countryFromDial(dial),
        dialCode: dial,
        isPhoneVerified: true,
        isEmailVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      );
      return AuthResultExistingUser(
        user: user,
        authToken: 'dummy_token_${user.id}',
      );
    }
    return AuthResultNewUser(
      phoneNumber: phone,
      countryCode: _countryFromDial(dial),
      dialCode: dial,
    );
  }

  // ===== DEALER RESOLUTION =====
  AuthResult _resolveDealer(String phone, String dial) {
    // Approved dealer
    if (phone == '8888888888') {
      final user = UserModel(
        id: 'dealer_001',
        fullName: 'John Doe',
        phoneNumber: '$dial$phone',
        email: 'john@sunshinemotors.com',
        role: UserRole.dealershipOwner,
        countryCode: _countryFromDial(dial),
        dialCode: dial,
        isPhoneVerified: true,
        isEmailVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
        dealershipProfile: const DealershipProfile(
          id: 'dlrsp_001',
          dealershipName: 'Sunshine Motors',
          status: DealershipStatus.approved,
          dealershipAddress: 'MG Road, Bangalore',
          city: 'Bangalore',
          state: 'Karnataka',
          activeSalesmenCount: 5,
          totalQuotesSent: 124,
          pendingRequestsCount: 12,
        ),
      );
      return AuthResultExistingUser(
        user: user,
        authToken: 'dummy_token_${user.id}',
      );
    }

    // Pending dealer
    if (phone == '8888880001') {
      return const AuthResultAccessDenied(
        reason: AccessDeniedReason.dealerPendingApproval,
        message:
            'Your dealership is pending approval.\nPlease contact admin.',
        contactInfo: 'admin@quotegenie.com',
      );
    }
    // Rejected
    if (phone == '8888880002') {
      return const AuthResultAccessDenied(
        reason: AccessDeniedReason.dealerRejected,
        message:
            'Your dealership application was rejected.\nContact admin for details.',
        contactInfo: 'admin@quotegenie.com',
      );
    }
    // Suspended
    if (phone == '8888880003') {
      return const AuthResultAccessDenied(
        reason: AccessDeniedReason.dealerSuspended,
        message:
            'Your dealership account is suspended.\nPlease contact admin.',
        contactInfo: 'admin@quotegenie.com',
      );
    }

    // Not registered as dealer
    return const AuthResultAccessDenied(
      reason: AccessDeniedReason.phoneNotRegistered,
      message:
          'This phone number is not registered as a dealership.\nPlease contact admin to register.',
      contactInfo: 'admin@quotegenie.com',
    );
  }

  // ===== SALESMAN RESOLUTION =====
  AuthResult _resolveSalesman(String phone, String dial) {
    // Active salesman
    if (phone == '7777777777') {
      final user = UserModel(
        id: 'sm_001',
        fullName: 'Rahul Sharma',
        phoneNumber: '$dial$phone',
        email: 'rahul@sunshinemotors.com',
        role: UserRole.salesman,
        countryCode: _countryFromDial(dial),
        dialCode: dial,
        isPhoneVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
        salesmanProfile: SalesmanProfile(
          id: 'sm_001',
          salesmanCode: 'SM1001',
          parentDealershipId: 'dlrsp_001',
          parentDealershipName: 'Sunshine Motors',
          status: SalesmanStatus.active,
          quotesSent: 32,
          responsesReceived: 18,
          dealsWon: 6,
          conversionRate: 18.75,
          activatedAt: DateTime.now().subtract(const Duration(days: 45)),
        ),
      );
      return AuthResultExistingUser(
        user: user,
        authToken: 'dummy_token_${user.id}',
      );
    }

    if (phone == '7777770001') {
      return const AuthResultAccessDenied(
        reason: AccessDeniedReason.salesmanPendingActivation,
        message:
            'Your account is not yet activated.\nPlease verify the OTP sent by your dealership.',
      );
    }
    if (phone == '7777770002') {
      return const AuthResultAccessDenied(
        reason: AccessDeniedReason.salesmanInactive,
        message:
            'Your account has been deactivated.\nPlease contact your dealership owner.',
      );
    }
    if (phone == '7777770003') {
      return const AuthResultAccessDenied(
        reason: AccessDeniedReason.salesmanRemoved,
        message: 'You are no longer associated with any dealership.',
      );
    }

    return const AuthResultAccessDenied(
      reason: AccessDeniedReason.salesmanNotFound,
      message:
          'You are not associated with any\nactive dealership or your account is inactive.',
    );
  }

  // ===== SALESMAN ACTIVATION (dari invitation OTP) =====
  AuthResult _resolveSalesmanActivation(String phone, String dial) {
    final user = UserModel(
      id: 'sm_new_${_random.nextInt(9999)}',
      fullName: 'New Salesman',
      phoneNumber: '$dial$phone',
      role: UserRole.salesman,
      countryCode: _countryFromDial(dial),
      dialCode: dial,
      isPhoneVerified: true,
      createdAt: DateTime.now(),
      salesmanProfile: SalesmanProfile(
        id: 'sm_new',
        salesmanCode: 'SM${1000 + _random.nextInt(999)}',
        parentDealershipId: 'dlrsp_001',
        parentDealershipName: 'Sunshine Motors',
        status: SalesmanStatus.active,
        activatedAt: DateTime.now(),
      ),
    );
    return AuthResultExistingUser(
      user: user,
      authToken: 'dummy_token_${user.id}',
    );
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    await _delay(min: 800, max: 1500);
    return const AuthResultPhoneNotVerified(
      providerEmail: 'john.doe@gmail.com',
      providerDisplayName: 'John Doe',
    );
  }

  @override
  Future<AuthResult> signInWithApple() async {
    await _delay(min: 800, max: 1500);
    return const AuthResultPhoneNotVerified(
      providerEmail: 'john.doe@privaterelay.appleid.com',
      providerDisplayName: 'John Doe',
    );
  }

  @override
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _delay();
    if (password.length < 6) {
      throw ServerException(
        message: 'Invalid email or password',
        statusCode: 401,
      );
    }
    return AuthResultPhoneNotVerified(
      providerEmail: email,
      providerDisplayName: email.split('@').first,
    );
  }

  @override
  Future<UserModel> completeSignup({
    required String fullName,
    required String phoneNumber,
    required String dialCode,
    required String countryCode,
    String? email,
    String? address,
  }) async {
    await _delay();
    return UserModel(
      id: 'usr_${_random.nextInt(999999)}',
      fullName: fullName,
      phoneNumber: '$dialCode$phoneNumber',
      email: email,
      address: address,
      role: UserRole.customer,
      countryCode: countryCode,
      dialCode: dialCode,
      isPhoneVerified: true,
      isEmailVerified: email != null,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> resendOtp({
    required String phoneNumber,
    required String dialCode,
    required AuthPurpose purpose,
  }) async {
    await _delay(min: 400, max: 800);
  }

  String _countryFromDial(String d) {
    switch (d) {
      case '+91':
        return 'IN';
      case '+61':
        return 'AU';
      case '+62':
        return 'ID';
      default:
        return 'IN';
    }
  }
}
