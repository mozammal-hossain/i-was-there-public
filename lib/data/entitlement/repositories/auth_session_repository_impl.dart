import 'package:injectable/injectable.dart';

import '../../../domain/entitlement/repositories/auth_session_repository.dart';

/// Stub until Firebase/email identity exists (IMPLEMENTATION_PLAN §5.2).
@LazySingleton(as: AuthSessionRepository)
class AuthSessionRepositoryImpl implements AuthSessionRepository {
  @override
  Future<bool> isRegisteredForPaid() async => false;
}
