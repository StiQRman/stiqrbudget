import 'package:budget_app/models/category.dart';
import 'package:budget_app/models/transaction_model.dart';
import 'package:budget_app/providers/entitlements_provider.dart';
import 'package:budget_app/widgets/advanced_spending_insights_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.now();

  final categories = [
    Category(
      id: 'cat_rent',
      name: 'Rent',
      balance: 0,
      colorHex: '#EF4444',
      iconName: 'home',
      allocationType: AllocationType.manual,
      allocationValue: 0,
      user: 'user1',
    ),
    Category(
      id: 'cat_utilities',
      name: 'Utilities',
      balance: 0,
      colorHex: '#3B82F6',
      iconName: 'bolt',
      allocationType: AllocationType.manual,
      allocationValue: 0,
      user: 'user1',
    ),
    Category(
      id: 'cat_groceries',
      name: 'Groceries',
      balance: 0,
      colorHex: '#10B981',
      iconName: 'shopping_cart',
      allocationType: AllocationType.manual,
      allocationValue: 0,
      user: 'user1',
    ),
  ];

  final transactions = [
    TransactionModel(
      id: 'tx_income',
      description: 'Paycheck',
      amount: 4400.0,
      type: TransactionType.income,
      date: now,
      user: 'user1',
    ),
    TransactionModel(
      id: 'tx_groceries',
      description: 'Weekly Groceries',
      amount: -197.0,
      type: TransactionType.expense,
      category: 'cat_groceries',
      date: now,
      user: 'user1',
    ),
    TransactionModel(
      id: 'tx_rent',
      description: 'Monthly Rent',
      amount: -1450.0,
      type: TransactionType.expense,
      category: 'cat_rent',
      date: now,
      user: 'user1',
    ),
    TransactionModel(
      id: 'tx_utilities',
      description: 'Electric & Water',
      amount: -232.20,
      type: TransactionType.expense,
      category: 'cat_utilities',
      date: now,
      user: 'user1',
    ),
  ];

  testWidgets(
      'Basic Spending Summary uses positive expense magnitudes for Total Spent, Net Saved, and envelope percentages',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BasicAndAdvancedSpendingSection(
                categories: categories,
                transactions: transactions,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('\$1,879.20'), findsOneWidget);
    expect(find.text('\$4,400.00'), findsOneWidget);
    expect(find.text('\$2,520.80'), findsOneWidget);

    // Per-envelope breakdown amounts and non-zero percentages
    expect(find.text('\$1,450.00 (77%)'), findsOneWidget);
    expect(find.text('\$232.20 (12%)'), findsOneWidget);
    expect(find.text('\$197.00 (10%)'), findsOneWidget);

    // Sorted largest -> smallest vertically
    final rentY = tester.getTopLeft(find.text('Rent')).dy;
    final utilitiesY = tester.getTopLeft(find.text('Utilities')).dy;
    final groceriesY = tester.getTopLeft(find.text('Groceries')).dy;
    expect(rentY, lessThan(utilitiesY));
    expect(utilitiesY, lessThan(groceriesY));

    // Progress bars are non-zero
    final indicators = tester
        .widgetList<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .toList();
    expect(indicators.length, 3);
    expect(indicators[0].value, closeTo(1450.0 / 1879.20, 0.001));
    expect(indicators[1].value, closeTo(232.20 / 1879.20, 0.001));
    expect(indicators[2].value, closeTo(197.0 / 1879.20, 0.001));
  });

  testWidgets(
      'Advanced Spending Insights (Pro) uses positive expense magnitudes for Daily Avg, Savings Rate, 6-Month Trend, and Largest Expenses',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementsProvider.overrideWith(
            (ref) => EntitlementsNotifier(const Entitlements.pro()),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BasicAndAdvancedSpendingSection(
                categories: categories,
                transactions: transactions,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Basic summary values
    expect(find.text('\$1,879.20'), findsOneWidget);
    expect(find.text('\$2,520.80'), findsOneWidget);

    // Daily Average Spend (1879.20 / 30 = 62.64) & Savings Rate (2520.80 / 4400 * 100 = 57.3%)
    expect(find.text('\$62.64/day'), findsOneWidget);
    expect(find.text('57.3%'), findsOneWidget);

    // 6-Month Spending Trend current month label
    expect(find.text('\$1879'), findsOneWidget);

    // Largest Expenses sorted largest -> smallest with positive amounts
    expect(find.text('\$1,450.00'), findsOneWidget);
    expect(find.text('\$232.20'), findsOneWidget);
    expect(find.text('\$197.00'), findsOneWidget);

    final largestRentY =
        tester.getTopLeft(find.text('Monthly Rent · Rent')).dy;
    final largestUtilitiesY =
        tester.getTopLeft(find.text('Electric & Water · Utilities')).dy;
    final largestGroceriesY =
        tester.getTopLeft(find.text('Weekly Groceries · Groceries')).dy;
    expect(largestRentY, lessThan(largestUtilitiesY));
    expect(largestUtilitiesY, lessThan(largestGroceriesY));
  });
}
