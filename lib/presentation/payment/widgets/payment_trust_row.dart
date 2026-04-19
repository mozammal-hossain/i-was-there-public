import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/l10n/app_localizations.dart';

class PaymentTrustRow extends StatelessWidget {
  const PaymentTrustRow({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: _TrustCard(
            icon: Icons.verified_user,
            label: loc.paymentSecurePayment,
            iconColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: AppSize.spacingM),
        Expanded(
          child: _TrustCard(
            icon: Icons.cancel_outlined,
            label: loc.paymentCancelAnytime,
            iconColor: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    );
  }
}

class _TrustCard extends StatelessWidget {
  const _TrustCard({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.spacingM3,
        vertical: AppSize.spacingL,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSize.radiusXl),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: AppSize.spacingS),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: AppSize.letterSpacingMd,
            ),
          ),
        ],
      ),
    );
  }
}
