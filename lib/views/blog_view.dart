import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../widgets/site_nav_links.dart';

class _BlogArticle {
  final String title;
  final String date;
  final String readTime;
  final String summary;
  final List<String> paragraphs;

  const _BlogArticle({
    required this.title,
    required this.date,
    required this.readTime,
    required this.summary,
    required this.paragraphs,
  });
}

class BlogView extends StatelessWidget {
  const BlogView({super.key});

  static const List<_BlogArticle> _articles = [
    _BlogArticle(
      title: 'Why Zero-Based Envelope Budgeting Works',
      date: 'December 3, 2026',
      readTime: '3 min read',
      summary:
          'Giving every dollar a job before you spend it turns vague monthly guesses into calm, predictable decisions.',
      paragraphs: [
        'Traditional expense tracking looks backward: it tells you where your money went after it is already gone. Zero-based envelope budgeting flips the script by assigning every dollar of income to a specific envelope—Rent, Groceries, Utilities, Emergency Fund, or Fun Money—the moment a paycheck arrives.',
        'Because envelopes can never drop below \$0.00, you always know the true cost of an impulse purchase. If you want to spend \$40 more on dining out, you explicitly choose which other envelope covers the difference. That simple moment of intention eliminates silent overspending.',
        'With smart allocation rules like % of Check, \$ Per Check, and Monthly Targets, splitting a paycheck takes seconds instead of spreadsheet gymnastics.',
      ],
    ),
    _BlogArticle(
      title: 'Post-Quantum Hybrid Encryption Explained Simply',
      date: 'December 3, 2026',
      readTime: '4 min read',
      summary:
          'How Post-Quantum Encryption protects your financial history today and decades from now.',
      paragraphs: [
        'Encrypted data intercepted today can be stored and decrypted years later if future quantum computers break classical public-key algorithms. Security researchers call this "harvest now, decrypt later."',
        'StiQRbudget defends against both classical and quantum threats using hybrid Post-Quantum Encryption—combining next-generation quantum-resistant key protection with proven modern encryption. Even if one mathematical assumption weakens in the future, the other still protects your keys.',
        'All encryption happens locally on your device before sync. Cloud storage only ever holds opaque ciphertexts, so neither servers nor third parties can inspect your balances or spending habits.',
      ],
    ),
    _BlogArticle(
      title: 'Offline-First Privacy: Why Your Budget Belongs on Your Device',
      date: 'December 3, 2026',
      readTime: '3 min read',
      summary:
          'Fast local-first interactions, zero bank scraping, and full ownership of your data—even with airplane mode on.',
      paragraphs: [
        'You should never have to wait on a spinner—or hand over your bank password to a third-party scraper—just to log a \$6 coffee. An offline-first budget updates local state immediately and syncs encrypted deltas quietly in the background when a connection is available.',
        'Keeping your ledger local-first also means your financial data stays under your control. You can export clean CSV files at any time at zero cost, collaborate privately with family via QR code, and know your budget works reliably anywhere.',
      ],
    ),
  ];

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
          'StiQRbudget Blog',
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
                    Text(
                      'Notes on zero-based envelope budgeting, offline-first design, and post-quantum privacy.',
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        height: 1.5,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final article in _articles)
                      _buildArticleCard(colors, accent, article),
                    const SizedBox(height: 16),
                    Divider(color: colors.border),
                    const SizedBox(height: 12),
                    const SiteNavLinks(activeRoute: '/blog'),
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

  Widget _buildArticleCard(
    AppColors colors,
    Color accent,
    _BlogArticle article,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.article_outlined, size: 16, color: accent),
              const SizedBox(width: 6),
              Text(
                '${article.date}  •  ${article.readTime}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            article.title,
            style: GoogleFonts.outfit(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            article.summary,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.5,
              color: colors.textPrimary.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 12),
          for (final p in article.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                p,
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  height: 1.6,
                  color: colors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
