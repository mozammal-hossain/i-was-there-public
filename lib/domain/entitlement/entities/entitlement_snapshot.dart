/// Persisted subscription facts used by [computeEntitlements].
///
/// Raw store/provider strings stay mappable in the data layer; the domain only
/// keeps fields needed to decide tier and status.
class EntitlementSnapshot {
  const EntitlementSnapshot({
    this.activeUntil,
    this.productId,
    this.provider,
    this.lastVerifiedAt,
  });

  /// End of the current paid access window, if any.
  final DateTime? activeUntil;
  final String? productId;
  final String? provider;
  final DateTime? lastVerifiedAt;

  static const empty = EntitlementSnapshot();
}
