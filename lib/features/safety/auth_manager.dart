import 'package:flutter/widgets.dart';
import 'package:local_auth/local_auth.dart';

class AuthManager {
  AuthManager._();
  static final AuthManager instance = AuthManager._();

  final _localAuth = LocalAuthentication();
  bool _mustReauth = false;

  Future<void> initialize() async {
    _mustReauth = true;
  }

  Future<bool> authenticate() async {
    final canCheck = await _localAuth.canCheckBiometrics;
    final supported = await _localAuth.isDeviceSupported();
    if (!canCheck || !supported) {
      // For emulator/dev fallback.
      _mustReauth = false;
      return true;
    }

    final ok = await _localAuth.authenticate(
      localizedReason: 'Unlock Lens to access your secure sanctuary.',
      options: const AuthenticationOptions(
        biometricOnly: true,
        stickyAuth: true,
      ),
    );

    _mustReauth = !ok;
    return ok;
  }

  void onLifecycleChanged(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _mustReauth = true;
    }
  }

  bool get requiresReauth => _mustReauth;
}
