import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../providers/entitlements_provider.dart';
import '../providers/pb_provider.dart';
import '../utils/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../widgets/site_nav_links.dart';

class PricingView extends ConsumerStatefulWidget {
  const PricingView({super.key, this.httpClient});

  final http.Client? httpClient;

  @override
  ConsumerState<PricingView> createState() => _PricingViewState();
}

class _PricingViewState extends ConsumerState<PricingView> {
  String? _loadingPlan;
  late final bool _proTestSuccess;

  @override
  void initState() {
    super.initState();
    _proTestSuccess = Uri.base.queryParameters['pro_test'] == 'success';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_proTestSuccess) {
        ref.read(entitlementsProvider.notifier).unlockProSession();
      }
      final pendingPlan = ref.read(pendingCheckoutPlanProvider);
      if (pendingPlan != null && pendingPlan.isNotEmpty) {
        final pbService = ref.read(pbServiceProvider);
        final userId = pbService.currentUserId;
        if (pbService.isAuthenticated && userId != null && userId.isNotEmpty) {
          ref.read(pendingCheckoutPlanProvider.notifier).state = null;
          _startTestCheckout(pendingPlan, userId);
        }
      }
    });
  }

  Future<void> _startTestCheckout(String plan, String userId) async {
    if (_loadingPlan != null) return;
    setState(() => _loadingPlan = plan);
    try {
      final endpoint = Uri.base.resolve('/api/create-pro-checkout');
      final body = jsonEncode({'plan': plan, 'user_id': userId});
      const headers = {'Content-Type': 'application/json'};
      final response = widget.httpClient != null
          ? await widget.httpClient!.post(endpoint, headers: headers, body: body)
          : await http.post(endpoint, headers: headers, body: body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Checkout endpoint returned ${response.statusCode}');
      }
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final checkoutUrl = payload['url'] as String?;
      if (checkoutUrl == null || checkoutUrl.isEmpty) {
        throw Exception('Missing checkout URL in response');
      }
      final launched = await launchUrl(
        Uri.parse(checkoutUrl),
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: '_self',
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open Stripe Checkout URL.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Test checkout unavailable: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loadingPlan = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
          tooltip: 'Back',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacementNamed('/');
            }
          },
        ),
        title: Text(
          'Pricing',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: colors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = ResponsiveBreakpoints.isNarrow(
              constraints.maxWidth,
            );
            final isWideCards = constraints.maxWidth >= 720;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isNarrow ? 16 : 24,
                vertical: 16,
              ),
              child: ResponsiveCenter(
                maxWidth: 880,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_proTestSuccess)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: colors.success.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: colors.success.withValues(alpha: 0.6),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              color: colors.success,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Test Payment Succeeded — Pro Unlocked (Sandbox)!',
                                style: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: colors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Hero intro
                    Container(
                      padding: const EdgeInsets.all(20),
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        color: colors.surfaceSecondary,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Simple, Honest Pricing',
                            style: GoogleFonts.outfit(
                              fontSize: isNarrow ? 22 : 26,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Everything you need to run a private zero-based envelope budget solo—including up to 2 synced devices—is Free (\$0). Upgrade to Pro (\$3/mo or \$25/yr flat per household — saves vs. buying all 3 individually) for all 3 upgrades, or pick just one for \$1/mo (\$10/yr).',
                            style: GoogleFonts.inter(
                              fontSize: 14.5,
                              height: 1.6,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Plan cards
                    if (isWideCards)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _buildFreeCard(context, colors, accent),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: _buildProCard(context, colors, accent),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      _buildFreeCard(context, colors, accent),
                      const SizedBox(height: 18),
                      _buildProCard(context, colors, accent),
                    ],

                    const SizedBox(height: 20),
                    _buildPickJustOneSection(
                      context,
                      colors,
                      accent,
                      isWideCards,
                    ),

                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        'Zero ads · Zero bank-login scraping · Free CSV export anytime',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Divider(color: colors.border),
                    const SizedBox(height: 12),
                    const SiteNavLinks(activeRoute: '/pricing'),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFreeCard(
    BuildContext context,
    AppColors colors,
    Color accent,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.success.withValues(alpha: 0.45),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Free',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Solo Forever',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: colors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '\$0',
                style: GoogleFonts.outfit(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '/ forever',
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Full privacy-first envelope budgeting for individuals.',
            style: GoogleFonts.inter(
              fontSize: 13.5,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Divider(color: colors.border),
          const SizedBox(height: 14),
          _featureRow(
            colors,
            colors.success,
            'Up to 2 synced devices (always free!)',
          ),
          _featureRow(colors, colors.success, '1 solo budget'),
          _featureRow(
            colors,
            colors.success,
            'Unlimited envelopes & transactions',
          ),
          _featureRow(
            colors,
            colors.success,
            'Paycheck auto-split rules (% & \$)',
          ),
          _featureRow(colors, colors.success, 'Post-Quantum Encryption'),
          _featureRow(colors, colors.success, 'Offline-first local speed'),
          _featureRow(colors, colors.success, 'Free CSV export anytime'),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pushNamed('/budget'),
                icon: const Icon(Icons.rocket_launch_outlined, size: 18),
                label: const Text('Start Free'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pushNamed('/demo'),
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Try Live Demo'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProCard(
    BuildContext context,
    AppColors colors,
    Color accent,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Text(
                'StiQRbudget Pro',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'All 3 Upgrades',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '\$3/mo',
                style: GoogleFonts.outfit(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                'or \$25/yr · all 3 upgrades, saves vs. buying individually',
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Built for couples, families, and multi-budget setups — no per-seat fee.',
            style: GoogleFonts.inter(
              fontSize: 13.5,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Divider(color: colors.border),
          const SizedBox(height: 14),
          _featureRow(colors, accent, 'Everything in Free, plus all 3 upgrades:'),
          _featureRow(
            colors,
            accent,
            'Unlimited Budgets (Personal, Household, Business)',
          ),
          _featureRow(
            colors,
            accent,
            '3+ Synced Devices (sync & share across unlimited devices, no per-seat fee)',
          ),
          _featureRow(
            colors,
            accent,
            'Advanced Spending Reports (date filters, 6-month trends, daily average, savings rate & top expenses)',
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.schedule_outlined, size: 18),
                label: const Text('Pro — Coming Soon'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pushNamed('/demo'),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Try Live Demo'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPickJustOneSection(
    BuildContext context,
    AppColors colors,
    Color accent,
    bool isWideCards,
  ) {
    final addons = [
      (
        icon: Icons.folder_copy_outlined,
        title: 'Unlimited Budgets',
        subtitle: 'Personal, Household, Business',
      ),
      (
        icon: Icons.insights_outlined,
        title: 'Advanced Spending Reports',
        subtitle:
            'Date filters, 6-month trends, daily average, savings rate & top expenses',
      ),
      (
        icon: Icons.devices_rounded,
        title: '3+ Synced Devices',
        subtitle: 'Sync & share across unlimited devices, no per-seat fee',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceSecondary,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Text(
                'Only need one?',
                style: GoogleFonts.outfit(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Pick Just 1 · \$1/mo or \$10/yr',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Pick any single upgrade individually if you do not need the full Pro bundle.',
            style: GoogleFonts.inter(
              fontSize: 13.5,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          if (isWideCards)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < addons.length; i++) ...[
                    Expanded(
                      child: _buildSingleAddonCard(
                        colors: colors,
                        accent: accent,
                        icon: addons[i].icon,
                        title: addons[i].title,
                        subtitle: addons[i].subtitle,
                      ),
                    ),
                    if (i < addons.length - 1) const SizedBox(width: 12),
                  ],
                ],
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < addons.length; i++) ...[
                  _buildSingleAddonCard(
                    colors: colors,
                    accent: accent,
                    icon: addons[i].icon,
                    title: addons[i].title,
                    subtitle: addons[i].subtitle,
                  ),
                  if (i < addons.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSingleAddonCard({
    required AppColors colors,
    required Color accent,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  height: 1.4,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '\$1/mo or \$10/yr',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: null,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: const Icon(Icons.schedule_outlined, size: 14),
            label: const Text('Coming Soon'),
          ),
        ],
      ),
    );
  }

  Widget _featureRow(AppColors colors, Color checkColor, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_outline,
              size: 17,
              color: checkColor,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                height: 1.4,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
