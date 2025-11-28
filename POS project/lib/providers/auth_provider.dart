import 'package:flutter/foundation.dart';
import '../models/merchant.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  Merchant? _currentMerchant;
  bool _isAuthenticated = false;
  bool _isLoading = false;

  Merchant? get currentMerchant => _currentMerchant;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final user = _authService.currentUser;
    if (user != null) {
      _isAuthenticated = true;
      _currentMerchant = Merchant(
        id: user.uid,
        email: user.email ?? '',
        businessName: 'Business', // Fetch from database
        walletAddress: '0x...', // Fetch from database
        createdAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentMerchant = await _authService.signInWithEmailPassword(email, password);
      _isAuthenticated = _currentMerchant != null;
      return _isAuthenticated;
    } catch (e) {
      debugPrint('Sign in error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String businessName,
    required String walletAddress,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentMerchant = await _authService.registerWithEmailPassword(
        email: email,
        password: password,
        businessName: businessName,
        walletAddress: walletAddress,
      );
      _isAuthenticated = _currentMerchant != null;
      return _isAuthenticated;
    } catch (e) {
      debugPrint('Registration error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentMerchant = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<bool> authenticateWithBiometrics() async {
    return await _authService.authenticateWithBiometrics();
  }

  Future<bool> isBiometricAvailable() async {
    return await _authService.isBiometricAvailable();
  }
}
