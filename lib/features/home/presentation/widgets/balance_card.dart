import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/core/money/money_formatter.dart';
import 'package:pocket_wallet/core/widgets/brand_card.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const BalanceCard({required final Money balance, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BrandCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.homeBalanceLabel,
                  style: textTheme.titleSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
              Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              balance.format(
                languageCode: Localizations.localeOf(context).languageCode,
              ),
              textDirection: TextDirection.ltr,
              style: textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
