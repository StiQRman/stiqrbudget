import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../widgets/site_nav_links.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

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
          'About StiQRbudget',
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
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isNarrow ? 16 : 24,
                vertical: 16,
              ),
              child: ResponsiveCenter(
                maxWidth: 760,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.shield_outlined,
                                  color: accent,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  'Your Money, Your Keys.',
                                  style: GoogleFonts.outfit(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'StiQRbudget is an offline-first, zero-knowledge envelope budgeting app built for people who want clarity over their spending without handing over bank logins or financial history to third parties.',
                            style: GoogleFonts.inter(
                              fontSize: 14.5,
                              height: 1.6,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildSection(
                      colors,
                      'Privacy-First Mission',
                      'Most modern budgeting apps monetize your financial life through bank-scraping aggregators, behavioral profiling, or targeted credit offers. StiQRbudget takes the opposite approach: zero bank scraping, zero ad SDKs, zero tracking pixels, and zero access to your plaintext numbers.',
                    ),
                    _buildSection(
                      colors,
                      'Zero-Knowledge Architecture',
                      'Every envelope name, balance, paycheck split, and transaction note is encrypted directly on your device before it ever touches the network. When you enable multi-device sync or share a budget with a partner via QR code, our servers only ever store unreadable ciphertexts.',
                    ),
                    _buildSection(
                      colors,
                      'Post-Quantum Hybrid Encryption',
                      'Financial records deserve long-term protection against "harvest now, decrypt later" threats. StiQRbudget protects your data with NIST FIPS 203 ML-KEM-768 + X25519 hybrid key exchange paired with AES-256-GCM authenticated encryption, PBKDF2-SHA256 local key derivation, and Ed25519 request signatures.',
                    ),
                    _buildSection(
                      colors,
                      'Zero-Based Envelope Budgeting',
                      'Give every dollar a clear job before you spend it. Automate paycheck splits with % of Check, \$ Per Check, and Monthly Target rules, keep every envelope strictly non-negative, and export your data to CSV at any time at zero cost.',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/demo'),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Try Live Demo (No Account)'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/budget'),
                          icon: const Icon(Icons.login_rounded),
                          label: const Text('Sign In / Get Started'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Divider(color: colors.border),
                    const SizedBox(height: 12),
                    const SiteNavLinks(activeRoute: '/about'),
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

  Widget _buildSection(AppColors colors, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.6,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
