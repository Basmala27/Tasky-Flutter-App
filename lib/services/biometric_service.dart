import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'dart:io';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication _localAuth = LocalAuthentication();

  bool _isAvailable = false;
  bool _canCheckBiometrics = false;
  List<BiometricType> _availableBiometrics = [];

  bool get isAvailable => _isAvailable;
  bool get canCheckBiometrics => _canCheckBiometrics;
  List<BiometricType> get availableBiometrics => _availableBiometrics;

  bool get hasFaceId => _availableBiometrics.contains(BiometricType.face);
  bool get hasFingerprint => _availableBiometrics.contains(BiometricType.fingerprint);
  bool get hasIris => _availableBiometrics.contains(BiometricType.iris);

  Future<void> init() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS)) {
      debugPrint('Biometrics not supported on this platform');
      return;
    }

    try {
      _canCheckBiometrics = await _localAuth.canCheckBiometrics;
      _isAvailable = await _localAuth.isDeviceSupported();

      if (_canCheckBiometrics) {
        _availableBiometrics = await _localAuth.getAvailableBiometrics();
      }

      debugPrint('Biometrics available: $_isAvailable');
      debugPrint('Available biometrics: $_availableBiometrics');
    } catch (e) {
      debugPrint('Error initializing biometrics: $e');
      _isAvailable = false;
      _canCheckBiometrics = false;
    }
  }

  Future<bool> authenticate({
    String reason = 'Please authenticate to access Tasky',
    bool biometricOnly = false,
  }) async {
    if (!_isAvailable) {
      debugPrint('Biometrics not available');
      return false;
    }

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: biometricOnly,
          useErrorDialogs: true,
        ),
      );

      if (authenticated) {
        HapticFeedback.mediumImpact();
      }

      return authenticated;
    } on PlatformException catch (e) {
      debugPrint('Biometric authentication error: ${e.message}');
      return false;
    }
  }

  Future<bool> isDeviceSecure() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS)) {
      return false;
    }

    try {
      return await _localAuth.isDeviceSupported();
    } catch (e) {
      debugPrint('Error checking device security: $e');
      return false;
    }
  }

  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } catch (e) {
      debugPrint('Error stopping authentication: $e');
    }
  }

  String getBiometricDescription() {
    if (_availableBiometrics.isEmpty) {
      return 'No biometrics available';
    }

    final types = <String>[];
    if (hasFaceId) types.add('Face ID');
    if (hasFingerprint) types.add('Fingerprint');
    if (hasIris) types.add('Iris');

    return types.join(', ');
  }
}
