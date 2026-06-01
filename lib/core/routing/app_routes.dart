/// Centralized route paths.
class AppRoutes {
  AppRoutes._();

  // Splash
  static const String splash = '/';

  // Welcome / Role Picker
  static const String welcome = '/welcome';

  // ==== Customer Auth ====
  static const String loginMethod = '/login/method';
  static const String phoneInput = '/login/phone';
  static const String otpVerify = '/login/otp';
  static const String emailLogin = '/login/email';
  static const String signup = '/signup';
  static const String addressAutocomplete = '/signup/address';
  static const String signupSuccess = '/signup/success';

  // ==== Dealer Auth ====
  static const String dealerLogin = '/dealer/login';
  static const String dealerOtp = '/dealer/otp';
  static const String dealerAccessDenied = '/dealer/access-denied';

  // ==== Salesman Auth ====
  static const String salesmanLogin = '/salesman/login';
  static const String salesmanOtp = '/salesman/otp';
  static const String salesmanAccessDenied = '/salesman/access-denied';

  // ==== Dashboards ====
  static const String customerDashboard = '/customer/dashboard';
  static const String requestQuote = '/customer/request-quote';
  static const String dealershipDashboard = '/dealership/dashboard';
  static const String dealershipManageSalesmen = '/dealership/salesmen';
  static const String dealershipAddSalesman = '/dealership/salesmen/add';
  static const String salesmanDashboard = '/salesman/dashboard';
  static const String salesmanPrepareQuote = '/salesman/prepare-quote';
  static const String salesmanReviewQuote = '/salesman/review-quote';
  static const String salesmanQuoteSent = '/salesman/quote-sent';
  static const String salesmanQuoteTracking = '/salesman/quote-tracking';
  static const String salesmanChat = '/salesman/chat';
  static const String salesmanQuoteAccepted = '/salesman/quote-accepted';
  static const String salesmanDealClosed = '/salesman/deal-closed';
  static const String adminDashboard = '/admin/dashboard';
}
