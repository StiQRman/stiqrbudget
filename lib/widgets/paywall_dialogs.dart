import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';

/// Shows the 3+ Synced Devices paywall dialog with a "View Plans" CTA to `/pricing`.
Future<void> showDeviceLimitPaywallDialog(BuildContext context) {
  final colors = AppColors.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogCtx) => SelectionArea(
      child: AlertDialog(
        backgroundColor: colors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.border),
        ),
        title: Text(
          '3+ Synced Devices',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            fontSize: 19,
            color: colors.textPrimary,
          ),
        ),
        content: Text(
          'Free plan includes up to 2 synced devices. Upgrade to Pro (\$3/mo or \$25/yr) or the 3+ Devices add-on (\$1/mo) to sync unlimited devices.',
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.5,
            color: colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Not Now'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              Navigator.of(context).pushNamed('/pricing');
            },
            icon: const Icon(Icons.workspace_premium_outlined, size: 18),
            label: const Text('View Plans'),
          ),
        ],
      ),
    ),
  );
}
