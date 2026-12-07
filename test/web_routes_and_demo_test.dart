import 'dart:convert';
import 'package:budget_app/main.dart';
import 'package:budget_app/providers/entitlements_provider.dart';
import 'package:budget_app/providers/pb_provider.dart';
import 'package:budget_app/providers/shared_prefs_provider.dart';
import 'package:budget_app/services/pocketbase_service.dart';
import 'package:budget_app/utils/app_theme.dart';
import 'package:budget_app/views/about_view.dart';
import 'package:budget_app/views/blog_view.dart';
import 'package:budget_app/views/dashboard_view.dart';
import 'package:budget_app/views/demo_budget_view.dart';
import 'package:budget_app/views/landing_view.dart';
import 'package:budget_app/views/pricing_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthPocketBaseService extends PocketBaseService {
  @override
  bool get isAuthenticated => true;

  @override
  String? get currentUserId => 'user_test_123';
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('MyApp wraps top-level content in SelectionArea', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final pbService = PocketBaseService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pbServiceProvider.overrideWithValue(pbService),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SelectionArea), findsOneWidget);
    expect(find.byType(LandingView), findsOneWidget);
  });

  test('MyApp.normalizeRoutePath handles trailing slashes and queries', () {
    expect(MyApp.normalizeRoutePath('/'), '/');
    expect(MyApp.normalizeRoutePath('/about/'), '/about');
    expect(MyApp.normalizeRoutePath('/blog?ref=ai'), '/blog');
    expect(MyApp.normalizeRoutePath('/pricing'), '/pricing');
    expect(MyApp.normalizeRoutePath('/demo'), '/demo');
    expect(MyApp.normalizeRoutePath(''), '/');
    expect(MyApp.normalizeRoutePath(null), '/');
  });

  testWidgets('LandingView shows Try Live Demo and does not claim 100% free', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LandingView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Try Live Demo (No Account)'), findsOneWidget);
    expect(find.textContaining('100% free'), findsNothing);
    expect(find.textContaining('completely free'), findsNothing);
    expect(find.textContaining('ML-KEM-768'), findsNothing);
    expect(find.textContaining('AES-256-GCM'), findsNothing);
  });

  testWidgets('AboutView renders privacy-first and PQE mission', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final pbService = PocketBaseService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pbServiceProvider.overrideWithValue(pbService),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          onGenerateRoute: MyApp.onGenerateAppRoute,
          initialRoute: '/about',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AboutView), findsOneWidget);
    expect(find.text('About StiQRbudget'), findsOneWidget);
    expect(find.textContaining('ML-KEM-768'), findsOneWidget);
  });

  testWidgets('BlogView renders starter articles', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final pbService = PocketBaseService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pbServiceProvider.overrideWithValue(pbService),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          onGenerateRoute: MyApp.onGenerateAppRoute,
          initialRoute: '/blog',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BlogView), findsOneWidget);
    expect(
      find.text('Why Zero-Based Envelope Budgeting Works'),
      findsOneWidget,
    );
    expect(
      find.text('Post-Quantum Hybrid Encryption Explained Simply'),
      findsOneWidget,
    );
    expect(
      find.text('Offline-First Privacy: Why Your Budget Belongs on Your Device'),
      findsOneWidget,
    );
    expect(find.textContaining('ML-KEM-768'), findsNothing);
    expect(find.textContaining('AES-256-GCM'), findsNothing);
  });

  testWidgets(
    'DemoBudgetView renders real DashboardView in-memory without touching SharedPreferences and supports Reset',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final pbService = PocketBaseService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pbServiceProvider.overrideWithValue(pbService),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            onGenerateRoute: MyApp.onGenerateAppRoute,
            initialRoute: '/demo',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SelectionArea), findsOneWidget);
      expect(find.byType(DemoBudgetView), findsOneWidget);
      expect(find.byType(DashboardView), findsOneWidget);
      expect(find.text('Live Demo — Resets on refresh'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);

      // Lived-in Sample Household Budget envelopes
      expect(find.text('Rent / Mortgage'), findsOneWidget);
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Utilities'), findsOneWidget);
      expect(find.text('Gas & Transit'), findsOneWidget);
      expect(find.text('Emergency Fund'), findsOneWidget);
      expect(find.text('Dining & Fun'), findsOneWidget);

      // Total initial balance: 1450 + 420 + 185 + 140 + 1250 + 115 = $3,560.00
      expect(find.text('\$3,560.00'), findsOneWidget);

      // Verify zero persistence / isolation: SharedPreferences must remain empty
      expect(prefs.getKeys(), isEmpty);

      // Tap Reset and verify state stays clean and isolated
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(find.byType(DashboardView), findsOneWidget);
      expect(find.text('\$3,560.00'), findsOneWidget);
      expect(prefs.getKeys(), isEmpty);
    },
  );

  testWidgets(
    'DemoBudgetView shows skippable Guided Walkthrough Tour, advances Next, skips, and reopens via Tour',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final pbService = PocketBaseService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pbServiceProvider.overrideWithValue(pbService),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            onGenerateRoute: MyApp.onGenerateAppRoute,
            initialRoute: '/demo',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Walkthrough appears on Step 1 of 5
      expect(find.byType(SelectionArea), findsOneWidget);
      expect(find.text('Step 1 of 5'), findsOneWidget);
      expect(find.text('Meet Your Envelopes'), findsOneWidget);
      expect(find.text('Skip Tour'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Tour'), findsOneWidget);

      // Advance through steps 2 -> 5 via Next
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 5'), findsOneWidget);
      expect(find.text('Auto-Split a Paycheck'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 5'), findsOneWidget);
      expect(find.text('Log an Expense'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 4 of 5'), findsOneWidget);
      expect(find.text('Ledger & Instant Undo'), findsOneWidget);

      // Verify Back moves back a step, then Next returns to Step 5
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 5'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 5 of 5'), findsOneWidget);
      expect(find.text("You're Ready!"), findsOneWidget);
      expect(find.text('Keep Exploring'), findsOneWidget);
      expect(find.text('Create Account'), findsNWidgets(2));

      // Skip Tour closes the coach card
      await tester.tap(find.text('Skip Tour'));
      await tester.pumpAndSettle();
      expect(find.text('Step 5 of 5'), findsNothing);
      expect(find.text('Skip Tour'), findsNothing);

      // Reopen via banner Tour button
      await tester.tap(find.text('Tour'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 5'), findsOneWidget);
      expect(find.text('Meet Your Envelopes'), findsOneWidget);
      expect(find.byType(SelectionArea), findsOneWidget);
    },
  );

  testWidgets('PricingView renders Free, Pro (\$3/mo), Pick Just 1 (\$1/mo), and compare footer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final pbService = PocketBaseService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pbServiceProvider.overrideWithValue(pbService),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          onGenerateRoute: MyApp.onGenerateAppRoute,
          initialRoute: '/pricing',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SelectionArea), findsOneWidget);
    expect(find.byType(PricingView), findsOneWidget);
    expect(find.text('Simple, Honest Pricing'), findsOneWidget);
    expect(find.text('\$0'), findsOneWidget);
    expect(find.text('Up to 2 synced devices (always free!)'), findsOneWidget);
    expect(find.text('\$3/mo'), findsOneWidget);
    expect(find.text('All 3 Upgrades'), findsOneWidget);
    expect(find.text('Only need one?'), findsOneWidget);
    expect(find.text('Pick Just 1 · \$1/mo or \$10/yr'), findsOneWidget);
    expect(find.text('Unlimited Budgets'), findsOneWidget);
    expect(find.text('Advanced Spending Reports'), findsOneWidget);
    expect(find.text('3+ Synced Devices'), findsOneWidget);
    expect(find.text('Pro — Coming Soon'), findsOneWidget);
    expect(find.text('Coming Soon'), findsNWidgets(3));
    expect(find.textContaining('(Test)'), findsNothing);
    expect(find.textContaining('ML-KEM-768'), findsNothing);
    expect(find.textContaining('AES-256-GCM'), findsNothing);
    expect(find.text('Start Free'), findsOneWidget);
    expect(find.text('Try Live Demo'), findsNWidgets(2));
    expect(find.text('vs YNAB'), findsOneWidget);
    expect(find.text('vs EveryDollar'), findsOneWidget);
    expect(find.text('vs Goodbudget'), findsOneWidget);
    expect(find.text('vs Spreadsheets'), findsOneWidget);
  });

  testWidgets('PricingView Pro and Coming Soon buttons are disabled', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final pbService = PocketBaseService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pbServiceProvider.overrideWithValue(pbService),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          onGenerateRoute: MyApp.onGenerateAppRoute,
          initialRoute: '/pricing',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final proFinder = find.widgetWithText(FilledButton, 'Pro — Coming Soon');
    expect(proFinder, findsOneWidget);
    expect(tester.widget<FilledButton>(proFinder).onPressed, isNull);

    final addonFinders = find.widgetWithText(OutlinedButton, 'Coming Soon');
    expect(addonFinders, findsNWidgets(3));
    for (final widget in tester.widgetList<OutlinedButton>(addonFinders)) {
      expect(widget.onPressed, isNull);
    }
  });

  testWidgets('PricingView posts plan and user_id when pendingCheckoutPlanProvider is set and authenticated', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final pbService = _FakeAuthPocketBaseService();
    Map<String, dynamic>? capturedBody;

    final mockClient = MockClient((request) async {
      capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({'url': ''}), 200);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pbServiceProvider.overrideWithValue(pbService),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pendingCheckoutPlanProvider.overrideWith((ref) => 'monthly'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: PricingView(httpClient: mockClient),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedBody, {'plan': 'monthly', 'user_id': 'user_test_123'});
  });
}
