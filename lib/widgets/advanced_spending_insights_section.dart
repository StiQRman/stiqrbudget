import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../providers/demo_mode_provider.dart';
import '../providers/entitlements_provider.dart';
import '../utils/app_theme.dart';

enum InsightsRange {
  days30('30 Days'),
  days90('90 Days'),
  ytd('Year to Date'),
  allTime('All Time');

  final String label;
  const InsightsRange(this.label);
}

class BasicAndAdvancedSpendingSection extends ConsumerStatefulWidget {
  final List<Category> categories;
  final List<TransactionModel> transactions;

  const BasicAndAdvancedSpendingSection({
    super.key,
    required this.categories,
    required this.transactions,
  });

  @override
  ConsumerState<BasicAndAdvancedSpendingSection> createState() =>
      _BasicAndAdvancedSpendingSectionState();
}

class _BasicAndAdvancedSpendingSectionState
    extends ConsumerState<BasicAndAdvancedSpendingSection> {
  InsightsRange _selectedRange = InsightsRange.days30;
  final _currency = NumberFormat.simpleCurrency();

  DateTime? _rangeStart(DateTime now) {
    switch (_selectedRange) {
      case InsightsRange.days30:
        return now.subtract(const Duration(days: 30));
      case InsightsRange.days90:
        return now.subtract(const Duration(days: 90));
      case InsightsRange.ytd:
        return DateTime(now.year, 1, 1);
      case InsightsRange.allTime:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final entitlements = ref.watch(entitlementsProvider);
    final hasAdvanced =
        AppConfig.isPlayStore ||
        entitlements.isPro ||
        entitlements.hasAdvancedReports;

    final now = DateTime.now();
    // Free tier always uses current month / 30-day window for basic summary
    final effectiveStart = hasAdvanced
        ? _rangeStart(now)
        : DateTime(now.year, now.month, 1);

    final filtered = widget.transactions.where((t) {
      if (effectiveStart == null) return true;
      return !t.date.isBefore(effectiveStart);
    }).toList();

    double totalSpent = 0;
    double totalIncome = 0;
    final Map<String, double> spentByCategory = {};
    final List<TransactionModel> expenses = [];

    for (final t in filtered) {
      if (t.type == TransactionType.expense) {
        final expenseAmount = t.amount.abs();
        totalSpent += expenseAmount;
        final catId = t.category ?? 'uncategorized';
        spentByCategory[catId] = (spentByCategory[catId] ?? 0) + expenseAmount;
        expenses.add(t);
      } else if (t.type == TransactionType.income) {
        totalIncome += t.amount;
      }
    }

    final netSaved = totalIncome - totalSpent;
    final categoryNames = {
      for (final c in widget.categories) c.id: c.name,
    };

    final sortedBreakdown = spentByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // --- BASIC SPENDING REPORT (ALWAYS FREE) ---
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.pie_chart_outline_rounded,
                      color: colors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Spending Summary',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      hasAdvanced ? _selectedRange.label : 'This Month · Free',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _summaryMetricTile(
                      colors,
                      label: 'Total Spent',
                      value: _currency.format(totalSpent),
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _summaryMetricTile(
                      colors,
                      label: 'Total Income',
                      value: _currency.format(totalIncome),
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _summaryMetricTile(
                      colors,
                      label: 'Net Saved',
                      value: _currency.format(netSaved),
                      color: netSaved >= 0
                          ? const Color(0xFF6366F1)
                          : const Color(0xFFF59E0B),
                    ),
                  ),
                ],
              ),
              if (sortedBreakdown.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Per-Envelope Spending Breakdown',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ...sortedBreakdown.take(6).map((entry) {
                  final name = categoryNames[entry.key] ?? 'Envelope';
                  final pct = totalSpent > 0 ? entry.value / totalSpent : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${_currency.format(entry.value)} (${(pct * 100).toStringAsFixed(0)}%)',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct.clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: colors.border,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(colors.primary),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // --- ADVANCED SPENDING INSIGHTS (PRO) OR LOCKED PREVIEW ---
        if (!hasAdvanced)
          _buildLockedProCard(context, colors)
        else
          _buildAdvancedProSection(
            colors,
            now: now,
            effectiveStart: effectiveStart,
            totalSpent: totalSpent,
            totalIncome: totalIncome,
            netSaved: netSaved,
            expenses: expenses,
            categoryNames: categoryNames,
          ),
      ],
    );
  }

  Widget _summaryMetricTile(
    AppColors colors, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedProCard(BuildContext context, AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF6366F1).withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFF6366F1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Advanced Spending Insights (Pro)',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Unlock multi-range filters (30D / 90D / YTD / All Time), Month-over-Month spending trend charts, Daily Average Spend, Savings Rate %, and Top Expenses insights.',
            style: GoogleFonts.inter(
              fontSize: 13,
              height: 1.45,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).pushNamed('/pricing'),
              icon: const Icon(Icons.workspace_premium_outlined, size: 18),
              label: const Text('Unlock Pro'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedProSection(
    AppColors colors, {
    required DateTime now,
    required DateTime? effectiveStart,
    required double totalSpent,
    required double totalIncome,
    required double netSaved,
    required List<TransactionModel> expenses,
    required Map<String, String> categoryNames,
  }) {
    final daysInRange = effectiveStart == null
        ? (widget.transactions.isEmpty
            ? 30
            : now
                .difference(widget.transactions
                    .map((t) => t.date)
                    .reduce((a, b) => a.isBefore(b) ? a : b))
                .inDays
                .clamp(1, 36500))
        : now.difference(effectiveStart).inDays.clamp(1, 36500);

    final dailyAvg = totalSpent / daysInRange;
    final savingsRate =
        totalIncome > 0 ? ((netSaved / totalIncome) * 100) : 0.0;

    // Month-over-Month spending trend (last 6 months)
    final monthFormat = DateFormat('MMM');
    final List<({String label, double amount})> monthlyTrend = [];
    for (int i = 5; i >= 0; i--) {
      final mDate = DateTime(now.year, now.month - i, 1);
      final mTotal = widget.transactions
          .where((t) =>
              t.type == TransactionType.expense &&
              t.date.year == mDate.year &&
              t.date.month == mDate.month)
          .fold<double>(0.0, (sum, t) => sum + t.amount.abs());
      monthlyTrend.add((label: monthFormat.format(mDate), amount: mTotal));
    }
    final maxMonthly = monthlyTrend.fold<double>(
      1.0,
      (m, e) => e.amount > m ? e.amount : m,
    );

    final topExpenses = List<TransactionModel>.from(expenses)
      ..sort((a, b) => b.amount.abs().compareTo(a.amount.abs()));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF6366F1).withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.insights_rounded,
                  color: Color(0xFF6366F1), size: 20),
              const SizedBox(width: 8),
              Text(
                'Advanced Spending Insights',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  ref.watch(isDemoModeProvider) ? 'PRO · Demo Preview' : 'PRO',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF6366F1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Date Range Filter Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: InsightsRange.values.map((range) {
              final selected = _selectedRange == range;
              return ChoiceChip(
                label: Text(range.label),
                selected: selected,
                onSelected: (_) => setState(() => _selectedRange = range),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Daily Average Spend & Savings Rate %
          Row(
            children: [
              Expanded(
                child: _summaryMetricTile(
                  colors,
                  label: 'Daily Average Spend',
                  value: '${_currency.format(dailyAvg)}/day',
                  color: const Color(0xFF06B6D4),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryMetricTile(
                  colors,
                  label: 'Savings Rate',
                  value: '${savingsRate.toStringAsFixed(1)}%',
                  color: savingsRate >= 0
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Month-over-Month Spending Trend
          Text(
            'Month-over-Month Spending Trend',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 110,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: monthlyTrend.map((m) {
                final ratio = (m.amount / maxMonthly).clamp(0.05, 1.0);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          m.amount > 0 ? '\$${m.amount.toStringAsFixed(0)}' : '\$0',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: colors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 64 * ratio,
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.label,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Largest Expenses / Top Spending Insights
          if (topExpenses.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Largest Expenses',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ...topExpenses.take(3).map((tx) {
              final catName = categoryNames[tx.category] ?? 'Envelope';
              final desc = tx.description.trim().isNotEmpty
                  ? tx.description.trim()
                  : catName;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '$desc · $catName',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      _currency.format(tx.amount.abs()),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
