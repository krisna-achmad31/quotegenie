import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/auth_purpose.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../shared/domain/entities/quote_request_entity.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/access_denied_page.dart';
import '../../features/auth/presentation/pages/dealer_login_page.dart';
import '../../features/auth/presentation/pages/email_login_page.dart';
import '../../features/auth/presentation/pages/login_method_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/auth/presentation/pages/phone_input_page.dart';
import '../../features/auth/presentation/pages/salesman_login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/signup_success_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/customer/presentation/customer_dashboard_page.dart';
import '../../features/request_quote/presentation/pages/request_quote_page.dart';
import '../../features/dealership/presentation/pages/dealership_dashboard_page.dart';
import '../../features/salesman/presentation/pages/manage_salesmen_page.dart';
import '../../features/salesman/presentation/pages/prepare_quote_page.dart';
import '../../features/salesman/presentation/pages/review_quote_page.dart';
import '../../features/salesman/presentation/pages/quote_sent_page.dart';
import '../../features/salesman/presentation/pages/quote_status_tracking_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/salesman/presentation/pages/quote_accepted_page.dart';
import '../../features/salesman/presentation/pages/deal_closed_page.dart';
import '../../features/salesman/presentation/pages/add_salesman_page.dart';
import '../../features/salesman/presentation/pages/salesman_dashboard_page.dart';
import '../../features/admin/presentation/admin_dashboard_page.dart';
import '../../shared/domain/entities/quote_entity.dart';
import 'app_routes.dart';

/// Auth-related path prefixes. Dipakai untuk redirect logic.
const _authPathPrefixes = [
  '/welcome',
  '/login',
  '/signup',
  '/dealer/login',
  '/dealer/otp',
  '/dealer/access-denied',
  '/salesman/login',
  '/salesman/otp',
  '/salesman/access-denied',
];

bool _isAuthRoute(String loc) {
  return _authPathPrefixes.any((p) => loc.startsWith(p));
}

GoRouter buildAppRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, routerState) {
      final authState = authBloc.state;
      final loc = routerState.matchedLocation;

      final isBooting =
          authState is AuthInitial || authState is AuthLoading;
      if (isBooting) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      if (authState is AuthAuthenticated) {
        if (loc == AppRoutes.splash || _isAuthRoute(loc)) {
          return _dashboardForRole(authState.user.role);
        }
        return null;
      }

      if (authState is AuthUnauthenticated) {
        if (loc == AppRoutes.splash || !_isAuthRoute(loc)) {
          return AppRoutes.welcome;
        }
        return null;
      }

      return null;
    },
    routes: [
      // ===== Splash & Welcome =====
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, __) => const WelcomePage(),
      ),

      // ===== Customer Auth =====
      GoRoute(
        path: AppRoutes.loginMethod,
        builder: (_, __) => const LoginMethodPage(),
      ),
      GoRoute(
        path: AppRoutes.phoneInput,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>? ?? {};
          return PhoneInputPage(
            purpose: extras['purpose'] as AuthPurpose? ??
                AuthPurpose.customerLogin,
            prefilledName: extras['prefilledName'] as String?,
            prefilledEmail: extras['prefilledEmail'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.otpVerify,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>;
          return OtpVerificationPage(
            phoneNumber: extras['phoneNumber'] as String,
            dialCode: extras['dialCode'] as String,
            countryCode: extras['countryCode'] as String,
            purpose: extras['purpose'] as AuthPurpose? ??
                AuthPurpose.customerLogin,
            prefilledName: extras['prefilledName'] as String?,
            prefilledEmail: extras['prefilledEmail'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.emailLogin,
        builder: (_, __) => const EmailLoginPage(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>;
          return SignupPage(
            phoneNumber: extras['phoneNumber'] as String,
            dialCode: extras['dialCode'] as String,
            countryCode: extras['countryCode'] as String,
            prefilledName: extras['prefilledName'] as String?,
            prefilledEmail: extras['prefilledEmail'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.signupSuccess,
        builder: (_, __) => const SignupSuccessPage(),
      ),

      // ===== Dealer Auth =====
      GoRoute(
        path: AppRoutes.dealerLogin,
        builder: (_, __) => const DealerLoginPage(),
      ),
      GoRoute(
        path: AppRoutes.dealerOtp,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>;
          return OtpVerificationPage(
            phoneNumber: extras['phoneNumber'] as String,
            dialCode: extras['dialCode'] as String,
            countryCode: extras['countryCode'] as String,
            purpose: AuthPurpose.dealerLogin,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.dealerAccessDenied,
        builder: (_, __) => const AccessDeniedPage(),
      ),

      // ===== Salesman Auth =====
      GoRoute(
        path: AppRoutes.salesmanLogin,
        builder: (_, __) => const SalesmanLoginPage(),
      ),
      GoRoute(
        path: AppRoutes.salesmanOtp,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>;
          return OtpVerificationPage(
            phoneNumber: extras['phoneNumber'] as String,
            dialCode: extras['dialCode'] as String,
            countryCode: extras['countryCode'] as String,
            purpose: AuthPurpose.salesmanLogin,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.salesmanAccessDenied,
        builder: (_, __) => const AccessDeniedPage(),
      ),

      // ===== Dashboards & Customer Features =====
      GoRoute(
        path: AppRoutes.customerDashboard,
        builder: (_, __) => const CustomerDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.requestQuote,
        builder: (_, __) => const RequestQuotePage(),
      ),
      GoRoute(
        path: AppRoutes.dealershipDashboard,
        builder: (_, __) => const DealershipDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.dealershipManageSalesmen,
        builder: (_, __) => const ManageSalesmenPage(),
      ),
      GoRoute(
        path: AppRoutes.dealershipAddSalesman,
        builder: (_, __) => const AddSalesmanPage(),
      ),
      GoRoute(
        path: AppRoutes.salesmanDashboard,
        builder: (_, __) => const SalesmanDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.salesmanPrepareQuote,
        builder: (_, state) => PrepareQuotePage(request: state.extra as QuoteRequestEntity),
      ),
      GoRoute(
        path: AppRoutes.salesmanReviewQuote,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>;
          return ReviewQuotePage(
            request: extras['request'] as QuoteRequestEntity,
            quote: extras['quote'] as QuoteEntity,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.salesmanQuoteSent,
        builder: (_, state) => QuoteSentPage(quoteId: state.extra as String),
      ),
      GoRoute(
        path: AppRoutes.salesmanQuoteTracking,
        builder: (_, state) => QuoteStatusTrackingPage(quoteId: state.extra as String),
      ),
      GoRoute(
        path: AppRoutes.salesmanChat,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>;
          return ChatPage(
            quoteId: extras['quoteId'] as String,
            customerName: extras['customerName'] as String,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.salesmanQuoteAccepted,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>;
          return QuoteAcceptedPage(
            customerName: extras['customerName'] as String,
            dealValue: extras['dealValue'] as String,
            dealDate: extras['dealDate'] as DateTime,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.salesmanDealClosed,
        builder: (_, state) {
          final extras = state.extra as Map<String, dynamic>;
          return DealClosedPage(
            customerName: extras['customerName'] as String,
            vehicleName: extras['vehicleName'] as String,
            dealValue: extras['dealValue'] as String,
            dealDate: extras['dealDate'] as DateTime,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (_, __) => const AdminDashboardPage(),
      ),
    ],
  );
}

String _dashboardForRole(UserRole role) {
  switch (role) {
    case UserRole.customer:
      return AppRoutes.customerDashboard;
    case UserRole.dealershipOwner:
      return AppRoutes.dealershipDashboard;
    case UserRole.salesman:
      return AppRoutes.salesmanDashboard;
    case UserRole.admin:
      return AppRoutes.adminDashboard;
    case UserRole.unknown:
      return AppRoutes.welcome;
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (_) => notifyListeners(),
        );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
