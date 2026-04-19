import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:injectable/injectable.dart';
import 'package:synchronized/synchronized.dart';

import '../../core/logging.dart';

import '../../domain/sync/entities/google_account_info.dart';
import '../../domain/sync/google_auth_service.dart';

@LazySingleton(as: GoogleAuthService)
class GoogleAuthServiceImpl implements GoogleAuthService {
  final List<String> _scopes = [calendar.CalendarApi.calendarScope];
  late final GoogleSignIn _googleSignIn;
  late final Future<void> _initFuture;
  GoogleSignInAccount? _currentAccount;
  final _accountLock = Lock();

  GoogleAuthServiceImpl() {
    // Use the singleton instance; scopes are supplied when performing
    // authentication so that we can request calendar access lazily.
    _googleSignIn = GoogleSignIn.instance;
    _initFuture = _googleSignIn.initialize();
    // Subscribe to auth events after initialize() completes (stream is set up there)
    _initFuture.then((_) {
      _googleSignIn.authenticationEvents.listen((event) {
        _accountLock.synchronized(() {
          _currentAccount = switch (event) {
            GoogleSignInAuthenticationEventSignIn(:final user) => user,
            GoogleSignInAuthenticationEventSignOut() => null,
          };
        });
      });
    });
  }

  Future<void> _ensureInitialized() => _initFuture;

  @override
  Future<GoogleAccountInfo?> signIn() async {
    await _ensureInitialized();
    appLogger.d('Attempting Google sign-in with scopes: $_scopes');
    try {
      final account = await _googleSignIn.authenticate(scopeHint: _scopes);
      await account.authorizationClient.authorizeScopes(_scopes);
      await _accountLock.synchronized(() => _currentAccount = account);
      appLogger.i('Signed in as ${account.email}');
      return GoogleAccountInfo(
        displayName: account.displayName,
        email: account.email,
      );
    } on GoogleSignInException catch (e) {
      appLogger.w('Google sign-in failed', error: e);
      // Handle specific error codes (e.g., canceled, reauth failed)
      if (e.description == GoogleSignInExceptionCode.canceled.name) {
        // User cancelled or reauth failed, treat as null result
        return null;
      }
      // For other errors, rethrow
      rethrow;
    } catch (e, st) {
      appLogger.e(
        'Unexpected error during Google sign-in',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Explicitly request calendar access during sign-up.
  /// Returns true if the user granted consent and is signed in, false if cancelled.
  Future<bool> requestCalendarConsentDuringSignUp() async {
    await _ensureInitialized();
    appLogger.d('Requesting calendar consent during sign-up');
    try {
      final account = await _googleSignIn.authenticate(scopeHint: _scopes);
      await account.authorizationClient.authorizeScopes(_scopes);
      await _accountLock.synchronized(() => _currentAccount = account);
      appLogger.i('Calendar consent granted by ${account.email}');
      return true;
    } on GoogleSignInException catch (e) {
      appLogger.w('Calendar consent sign-in failed', error: e);
      if (e.description == GoogleSignInExceptionCode.canceled.name) {
        return false;
      }
      rethrow;
    } catch (e, st) {
      appLogger.e(
        'Unexpected error requesting calendar consent',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await _ensureInitialized();
    await _googleSignIn.signOut();
    await _accountLock.synchronized(() => _currentAccount = null);
  }

  @override
  Future<GoogleAccountInfo?> getCurrentAccount() async {
    await _ensureInitialized();
    try {
      final account = await _accountLock.synchronized(() => _currentAccount);
      if (account != null) {
        return GoogleAccountInfo(
          displayName: account.displayName,
          email: account.email,
        );
      }
      return null;
    } catch (e) {
      appLogger.w('Error getting current Google account', error: e);
      return null;
    }
  }

  @override
  Future<Map<String, String>> getAuthHeaders() async {
    await _ensureInitialized();
    try {
      final account = await _accountLock.synchronized(() => _currentAccount);
      if (account == null) {
        throw Exception('Not signed in');
      }

      // promptIfNecessary: false — never show UI prompts; callers are
      // responsible for ensuring the user is signed in before calling this.
      final headers = await account.authorizationClient
          .authorizationHeaders(_scopes, promptIfNecessary: false);

      if (headers == null) {
        throw Exception('Could not get auth headers');
      }

      appLogger.d('Obtained auth headers');
      return headers;
    } catch (e) {
      appLogger.e('Failed to get auth headers', error: e);
      throw Exception('Failed to get auth headers: $e');
    }
  }

  @override
  Future<void> disconnect() async {
    await _ensureInitialized();
    final account = await _accountLock.synchronized(() => _currentAccount);
    if (account != null) {
      try {
        await _googleSignIn.disconnect();
        appLogger.i('Disconnected from Google account');
      } catch (e) {
        appLogger.w('Error disconnecting Google account', error: e);
      }
    }
    await _accountLock.synchronized(() => _currentAccount = null);
  }
}
