import 'package:injectable/injectable.dart';

import '../../../domain/entitlement/repositories/google_account_entitlement_port.dart';
import '../../../domain/sync/google_auth_service.dart';

@LazySingleton(as: GoogleAccountEntitlementPort)
class GoogleAccountEntitlementPortImpl implements GoogleAccountEntitlementPort {
  GoogleAccountEntitlementPortImpl(this._googleAuth);

  final GoogleAuthService _googleAuth;

  @override
  Future<bool> hasGoogleAccountForCalendar() async =>
      (await _googleAuth.getCurrentAccount()) != null;
}
