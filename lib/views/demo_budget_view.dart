import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/budgets_provider.dart';
import '../providers/categories_provider.dart';
import '../providers/demo_mode_provider.dart';
import '../providers/entitlements_provider.dart';
import '../providers/pb_provider.dart';
import '../providers/transactions_provider.dart';
import '../services/demo_pocketbase_service.dart';
import '../utils/app_theme.dart';
import 'dashboard_view.dart';

/// Runs the exact real [DashboardView] and full StiQRbudget app experience
/// inside an isolated, 100% in-memory [ProviderScope] backed by
/// [DemoPocketBaseService].
///
/// Never reads or writes `SharedPreferences`, `FlutterSecureStorage`, or
/// `StiQRcloud` / PocketBase. Resets cleanly on page refresh or via Reset.
class DemoBudgetView extends StatefulWidget {
  const DemoBudgetView({super.key});

  @override
  State<DemoBudgetView> createState() => _DemoBudgetViewState();
}

class _DemoTourStep {
  final String title;
  final String description;
  final IconData icon;
  final Alignment alignment;

  const _DemoTourStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.alignment,
  });
}

const List<_DemoTourStep> _demoTourSteps = [
  _DemoTourStep(
    title: 'Meet Your Envelopes',
    description:
        'Every dollar gets a job. Tap any envelope to view its balance and rule.',
    icon: Icons.account_balance_wallet_outlined,
    alignment: Alignment.bottomCenter,
  ),
  _DemoTourStep(
    title: 'Auto-Split a Paycheck',
    description:
        'Tap Add Income below to split a paycheck across every envelope in one tap.',
    icon: Icons.add_card_outlined,
    alignment: Alignment.topCenter,
  ),
  _DemoTourStep(
    title: 'Log an Expense',
    description:
        'Tap Log Expense below to record spending — overdraws cover cleanly.',
    icon: Icons.payments_outlined,
    alignment: Alignment.topCenter,
  ),
  _DemoTourStep(
    title: 'Ledger & Instant Undo',
    description:
        'Tap the top-right history icon to open the ledger and Undo any entry.',
    icon: Icons.history_outlined,
    alignment: Alignment.bottomCenter,
  ),
  _DemoTourStep(
    title: "You're Ready!",
    description:
        'Explore freely — resets on refresh. Ready for your own private budget?',
    icon: Icons.rocket_launch_outlined,
    alignment: Alignment.bottomCenter,
  ),
];

class _DemoBudgetViewState extends State<DemoBudgetView> {
  late DemoPocketBaseService _demoPbService;
  int _resetCounter = 0;
  bool _showTour = true;
  int _tourStep = 0;

  @override
  void initState() {
    super.initState();
    _demoPbService = DemoPocketBaseService();
  }

  void _resetDemo() {
    setState(() {
      _demoPbService = DemoPocketBaseService();
      _resetCounter++;
    });
  }

  void _openTour() {
    setState(() {
      _showTour = true;
      _tourStep = 0;
    });
  }

  void _dismissTour() {
    setState(() {
      _showTour = false;
    });
  }

  void _nextTourStep() {
    if (_tourStep >= _demoTourSteps.length - 1) return;
    setState(() {
      _tourStep++;
    });
  }

  void _prevTourStep() {
    if (_tourStep <= 0) return;
    setState(() {
      _tourStep--;
    });
  }

  void _navigateToCreateAccount() {
    Navigator.of(context, rootNavigator: true).pushNamed('/budget');
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      body: Column(
        children: [
          // Slim top demo banner
          Material(
            color: colors.surfaceSecondary,
            child: SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: accent.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.science_outlined,
                          size: 16,
                          color: accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Live Demo — Resets on refresh',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton.icon(
                          onPressed: _openTour,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Icons.explore_outlined, size: 15),
                          label: const Text(
                            'Tour',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                        const SizedBox(width: 4),
                        TextButton.icon(
                          onPressed: _resetDemo,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Icons.refresh, size: 15),
                          label: const Text(
                            'Reset',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilledButton(
                          onPressed: _navigateToCreateAccount,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Create Account',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Exact real StiQRbudget app shell inside an isolated in-memory ProviderScope
          Expanded(
            child: Stack(
              children: [
                ProviderScope(
                  key: ValueKey<int>(_resetCounter),
                  overrides: [
                    isDemoModeProvider.overrideWithValue(true),
                    entitlementsProvider.overrideWith(
                      (ref) => EntitlementsNotifier(const Entitlements.pro()),
                    ),
                    pbServiceProvider.overrideWithValue(_demoPbService),
                    authProvider.overrideWith((ref) => AuthNotifier(ref)),
                    activeBudgetIdProvider.overrideWith(
                      (ref) => ActiveBudgetIdNotifier(ref, null, true),
                    ),
                    budgetsListProvider.overrideWith(
                      (ref) => BudgetsListNotifier(ref, null, true),
                    ),
                    categoriesProvider.overrideWith(
                      (ref) => CategoriesNotifier(ref),
                    ),
                    transactionsProvider.overrideWith(
                      (ref) => TransactionsNotifier(ref),
                    ),
                    expectedIncomeProvider.overrideWith(
                      (ref) => ExpectedIncomeNotifier(
                        ref,
                        DemoPocketBaseService.demoBudgetId,
                        null,
                        true,
                      ),
                    ),
                    paychecksPerMonthProvider.overrideWith(
                      (ref) => PaychecksPerMonthNotifier(
                        ref,
                        DemoPocketBaseService.demoBudgetId,
                        null,
                        true,
                      ),
                    ),
                  ],
                  child: Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => const DashboardView(),
                    ),
                  ),
                ),
                if (_showTour)
                  Positioned.fill(
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 76),
                        child: AnimatedAlign(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          alignment: _demoTourSteps[_tourStep].alignment,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: _buildTourCard(colors, accent),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTourCard(AppColors colors, Color accent) {
    final step = _demoTourSteps[_tourStep];
    final totalSteps = _demoTourSteps.length;
    final isFirst = _tourStep == 0;
    final isLast = _tourStep == totalSteps - 1;

    return Material(
      color: Colors.transparent,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accent.withValues(alpha: 0.45),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Step X of 5 + progress dots + close (x) button
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Step ${_tourStep + 1} of $totalSteps',
                    style: GoogleFonts.inter(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(totalSteps, (index) {
                    final isActive = index == _tourStep;
                    final isDone = index < _tourStep;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 3),
                      height: 5,
                      width: isActive ? 14 : 5,
                      decoration: BoxDecoration(
                        color: isActive || isDone ? accent : colors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _dismissTour,
                  tooltip: 'Close tour',
                  icon: Icon(
                    Icons.close,
                    size: 16,
                    color: colors.textSecondary,
                  ),
                  padding: const EdgeInsets.all(2),
                  constraints: const BoxConstraints(),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 1),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(step.icon, size: 16, color: accent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        step.description,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          height: 1.32,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Action bar: Skip Tour on left, Back + Next (or Keep Exploring + Create Account) on right
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  TextButton(
                    onPressed: _dismissTour,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Skip Tour',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton(
                        onPressed: isFirst ? null : _prevTourStep,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Back',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (!isLast)
                        FilledButton(
                          onPressed: _nextTourStep,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Next',
                            style: TextStyle(fontSize: 12),
                          ),
                        )
                      else ...[
                        OutlinedButton(
                          onPressed: _dismissTour,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Keep Exploring',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilledButton(
                          onPressed: _navigateToCreateAccount,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Create Account',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
