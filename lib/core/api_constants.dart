class ApiConstants {
  static const String baseUrl = 'http://back.stoneempireegypt.com/api/';

  // Auth
  static const String login = 'login';
  static const String register = 'register';
  static const String logout = 'logout';
  static const String forgotPassword = 'forgot-password';
  static const String validateOtp = 'validateOtpForPasswordReset';
  static const String resetPassword = 'reset-password';

  // Pharmacy
  static const String medicines = 'medicines';
  static const String mainCategories = 'categories/main';
  static const String subCategories =
      'categories'; // هيتضاف عليها /:id/subcategories
  static const String products = 'categories'; // هيتضاف عليها /:id/products
  static const String banners = 'banners';
}
