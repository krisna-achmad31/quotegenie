/// AuthPurpose — differentiator untuk OTP & login flow.
///
/// PhoneInputBloc & OtpBloc tidak perlu tahu role-specific logic;
/// mereka cukup carry purpose ini dan pass ke use case.
/// Use case yang akan branch logic berdasar purpose.
enum AuthPurpose {
  /// Customer login/signup — boleh new user, fallback ke signup form
  customerLogin,

  /// Dealer login — phone harus sudah ter-register sebagai dealer
  /// + status approved. Tidak boleh new user.
  dealerLogin,

  /// Salesman login — phone harus sudah di-add oleh dealer
  /// + status active. Tidak boleh new user.
  salesmanLogin,

  /// Salesman activation OTP (saat di-add dealer pertama kali,
  /// dealer trigger Send Invitation → salesman verify → activate)
  salesmanActivation,
}

extension AuthPurposeX on AuthPurpose {
  String get displayTitle {
    switch (this) {
      case AuthPurpose.customerLogin:
        return 'Welcome Back!';
      case AuthPurpose.dealerLogin:
        return 'Dealer Login';
      case AuthPurpose.salesmanLogin:
        return 'Salesman Login';
      case AuthPurpose.salesmanActivation:
        return 'Activate Your Account';
    }
  }

  String get hintMessage {
    switch (this) {
      case AuthPurpose.customerLogin:
        return 'Enter your phone number to login';
      case AuthPurpose.dealerLogin:
        return 'Enter mobile number registered\nwith your dealership';
      case AuthPurpose.salesmanLogin:
        return 'Enter mobile number registered\nby your dealership';
      case AuthPurpose.salesmanActivation:
        return 'Verify OTP to activate your salesman account';
    }
  }

  bool get allowsSelfSignup => this == AuthPurpose.customerLogin;
}
