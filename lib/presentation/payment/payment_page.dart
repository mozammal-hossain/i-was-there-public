import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/l10n/app_localizations.dart';
import 'package:i_was_there/presentation/payment/widgets/payment_header.dart';
import 'package:i_was_there/presentation/payment/widgets/payment_plan_card.dart';
import 'package:i_was_there/presentation/payment/widgets/payment_trust_row.dart';

class PaymentPage extends StatelessWidget {
  const PaymentPage({
    super.key,
    this.onBack,
    this.onHelp,
    this.onContinue,
  });

  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PaymentHeader(onBack: onBack, onHelp: onHelp),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSize.spacingL,
                  AppSize.spacingXl,
                  AppSize.spacingL,
                  AppSize.spacingXl3,
                ),
                child: Column(
                  children: [
                    PaymentPlanCard(onContinue: onContinue),
                    const SizedBox(height: AppSize.spacingL2),
                    const PaymentTrustRow(),
                    const SizedBox(height: AppSize.spacingXl),
                    Text(
                      loc.paymentTermsFootnote,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
