import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// هل الجهاز يدعم البيومتريك؟
  Future<bool> canCheckBiometrics() async {
    try {
      return await _auth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  /// أنواع البيومتريكس المتاحة (FACE, FINGERPRINT, etc.)
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      return <BiometricType>[];
    }
  }

  /// تنفيذ المصادقة. ترجع true لو نجحت.
  Future<bool> authenticate({
    required String reason,
    bool biometricOnly = true,
    bool stickyAuth = true,
  }) async {
    try {
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          biometricOnly: biometricOnly,
          stickyAuth: stickyAuth,
        ),
      );
      return didAuthenticate;
    } catch (e) {
      return false;
    }
  }
}
