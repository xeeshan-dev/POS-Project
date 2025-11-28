import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/merchant.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<Merchant?> signInWithEmailPassword(String email, String password) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Return merchant data (would fetch from Firestore in real app)
        return Merchant(
          id: credential.user!.uid,
          email: email,
          businessName: 'Business Name', // Fetch from database
          walletAddress: '0x...', // Fetch from database
          createdAt: DateTime.now(),
        );
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('Sign in error: ${e.message}');
      throw _handleAuthException(e);
    }
  }

  // Register with email and password
  Future<Merchant?> registerWithEmailPassword({
    required String email,
    required String password,
    required String businessName,
    required String walletAddress,
  }) async {
    try {
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final merchant = Merchant(
          id: credential.user!.uid,
          email: email,
          businessName: businessName,
          walletAddress: walletAddress,
          createdAt: DateTime.now(),
        );

        // Save merchant data to Firestore
        // await FirebaseFirestore.instance
        //     .collection('merchants')
        //     .doc(merchant.id)
        //     .set(merchant.toJson());

        return merchant;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('Registration error: ${e.message}');
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    await _secureStorage.deleteAll();
  }

  // Check if biometric authentication is available
  Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      debugPrint('Biometric check error: $e');
      return false;
    }
  }

  // Authenticate with biometrics
  Future<bool> authenticateWithBiometrics() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access Crypto POS',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      debugPrint('Biometric authentication error: $e');
      return false;
    }
  }

  // Enable 2FA
  Future<void> enable2FA(String userId) async {
    // Store 2FA secret securely
    await _secureStorage.write(
      key: '2fa_enabled_$userId',
      value: 'true',
    );
  }

  // Disable 2FA
  Future<void> disable2FA(String userId) async {
    await _secureStorage.delete(key: '2fa_enabled_$userId');
  }

  // Check if 2FA is enabled
  Future<bool> is2FAEnabled(String userId) async {
    final result = await _secureStorage.read(key: '2fa_enabled_$userId');
    return result == 'true';
  }

  // Verify 2FA code
  Future<bool> verify2FACode(String userId, String code) async {
    // Implement TOTP verification logic
    // This is a placeholder
    return code.length == 6 && int.tryParse(code) != null;
  }

  // Handle auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid email address.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }

  // Store encrypted data
  Future<void> storeSecureData(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  // Retrieve encrypted data
  Future<String?> getSecureData(String key) async {
    return await _secureStorage.read(key: key);
  }

  // Delete secure data
  Future<void> deleteSecureData(String key) async {
    await _secureStorage.delete(key: key);
  }
}
