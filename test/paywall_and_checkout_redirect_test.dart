import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:budget_app/main.dart';
import 'package:budget_app/providers/entitlements_provider.dart';
import 'package:budget_app/providers/pb_provider.dart';
import 'package:budget_app/providers/shared_prefs_provider.dart';
import 'package:budget_app/services/pocketbase_service.dart';
import 'package:budget_app/utils/app_theme.dart';
import 'package:budget_app/views/auth_view.dart';
import 'package:budget_app/views/collaborators_modal.dart';
import 'package:budget_app/views/landing_view.dart';
import 'package:budget_app/views/pricing_view.dart';
import 'package:budget_app/views/settings_view.dart';
import 'package:budget_app/views/spending_report_view.dart';

class _FakeAuthPocketBaseService extends PocketBaseService {
  bool _authed;
  List<BudgetCollaborator> fakeCollaborators;

  _FakeAuthPocketBaseService({
    bool authed = true,
    this.fakeCollaborators = const [],
  }) : _authed = authed;

  @override
  bool get isAuthenticated => _authed;

  @override
  String? get currentUserId => _authed ? 'user_test_456' : null;

  @override
  String? get currentUserEmail => _authed ? 'test@example.com' : null;

  @override
  Future<void> login(String email, String password) async {
    _authed = true;
  }

  @override
  List<BudgetCollaborator> getCollaboratorsForBudget(String localBudgetId) {
    return fakeCollaborators;
  }

  @override
  void logout() {
    _authed = false;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'PricingView shows Coming Soon buttons and authenticated PricingView auto-launches checkout when pendingCheckoutPlanProvider is set',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final unauthPb = PocketBaseService();
      final container = ProviderContainer(
        overrides: [
          pbServiceProvider.overrideWithValue(unauthPb),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            onGenerateRoute: MyApp.onGenerateAppRoute,
            initialRoute: '/pricing',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pro — Coming Soon'), findsOneWidget);
      expect(find.text('Coming Soon'), findsNWidgets(3));
      expect(find.textContaining('(Test)'), findsNothing);

      // Now mount PricingView while authenticated with pendingCheckoutPlanProvider set
      Map<String, dynamic>? capturedBody;
      final mockClient = MockClient((request) async {
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'url': ''}), 200);
      });
      final authPb = _FakeAuthPocketBaseService();
      final authContainer = ProviderContainer(
        overrides: [
          pbServiceProvider.overrideWithValue(authPb),
          sharedPreferencesProvider.overrideWithValue(prefs),
          pendingCheckoutPlanProvider.overrideWith((ref) => 'annual'),
        ],
      );
      addTearDown(authContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: UniqueKey(),
          container: authContainer,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: PricingView(httpClient: mockClient),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(authContainer.read(pendingCheckoutPlanProvider), isNull);
      expect(capturedBody, {'plan': 'annual', 'user_id': 'user_test_456'});
    },
  );

  testWidgets(
    'SettingsView shows Plan & Devices tile, gates Manage Budgets on Free tier, allows Public Key QR when Free, and unlocks Manage Budgets when Pro',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final authPb = _FakeAuthPocketBaseService();
      final container = ProviderContainer(
        overrides: [
          pbServiceProvider.overrideWithValue(authPb),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            onGenerateRoute: MyApp.onGenerateAppRoute,
            home: const SettingsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Plan & Devices tile in Free tier
      await tester.scrollUntilVisible(
        find.text('Plan & Devices'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Plan & Devices'), findsOneWidget);
      expect(find.text('Free Plan · Up to 2 synced devices'), findsOneWidget);
      expect(find.text('Upgrade'), findsOneWidget);

      // Manage Budgets is paywalled when Free
      final manageBudgetsTile = find.text('Manage Budgets');
      await tester.scrollUntilVisible(
        manageBudgetsTile,
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(manageBudgetsTile);
      await tester.pumpAndSettle();
      expect(find.text('Unlimited Budgets'), findsOneWidget);
      expect(find.text('View Plans'), findsOneWidget);
      await tester.tap(find.text('Not Now'));
      await tester.pumpAndSettle();

      // Public Key QR & Budget Collaborators is NOT blocked when Free
      final qrTile = find.text('Public Key QR & Budget Collaborators');
      await tester.scrollUntilVisible(
        qrTile,
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(qrTile);
      await tester.pumpAndSettle();
      expect(find.byType(CollaboratorsModal), findsOneWidget);
      Navigator.of(tester.element(find.byType(CollaboratorsModal))).pop();
      await tester.pumpAndSettle();

      // Unlock Pro session -> tile updates live & Manage Budgets opens modal
      container.read(entitlementsProvider.notifier).unlockProSession();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Plan & Devices'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Pro Active · Unlimited devices'), findsOneWidget);

      await tester.scrollUntilVisible(
        manageBudgetsTile,
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(manageBudgetsTile);
      await tester.pumpAndSettle();
      expect(find.text('Unlimited Budgets'), findsNothing);
    },
  );

  testWidgets(
    '3rd device sign-in triggers 3+ Synced Devices paywall when Free and is allowed when Pro',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        PocketBaseService.deviceIdPrefKey: 'dev_third_device',
        '${PocketBaseService.knownDevicesPrefKeyPrefix}user_test_456': [
          'dev_first_device',
          'dev_second_device',
        ],
      });
      final prefs = await SharedPreferences.getInstance();
      final authPb = _FakeAuthPocketBaseService(authed: false);
      final container = ProviderContainer(
        overrides: [
          pbServiceProvider.overrideWithValue(authPb),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            onGenerateRoute: MyApp.onGenerateAppRoute,
            home: const AuthView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'test@example.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'password123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('3+ Synced Devices'), findsOneWidget);
      expect(find.text('View Plans'), findsOneWidget);
      expect(authPb.isAuthenticated, isFalse);

      await tester.tap(find.text('Not Now'));
      await tester.pumpAndSettle();

      // Now unlock Pro -> 3rd device sign-in is allowed
      container.read(entitlementsProvider.notifier).unlockProSession();
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('3+ Synced Devices'), findsNothing);
      expect(authPb.isAuthenticated, isTrue);
    },
  );

  testWidgets(
    '3rd device QR join / collaborator add triggers 3+ Synced Devices paywall when Free',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final authPb = _FakeAuthPocketBaseService(
        authed: true,
        fakeCollaborators: const [
          BudgetCollaborator(
            pubAddress: 'pub_1',
            x25519Pub: 'x1',
            label: 'Device 1',
            role: 'edit',
            addedAt: '2026-01-01',
          ),
          BudgetCollaborator(
            pubAddress: 'pub_2',
            x25519Pub: 'x2',
            label: 'Device 2',
            role: 'edit',
            addedAt: '2026-01-02',
          ),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          pbServiceProvider.overrideWithValue(authPb),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            onGenerateRoute: MyApp.onGenerateAppRoute,
            home: const Scaffold(body: CollaboratorsModal()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scanQrBtn = find.text('Scan QR Code');
      await tester.scrollUntilVisible(
        scanQrBtn,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(scanQrBtn);
      await tester.pumpAndSettle();

      expect(find.text('3+ Synced Devices'), findsOneWidget);
      expect(find.text('View Plans'), findsOneWidget);
    },
  );

  testWidgets('Log Out in SettingsView navigates back to Home (/) LandingView', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final authPb = _FakeAuthPocketBaseService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pbServiceProvider.overrideWithValue(authPb),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          initialRoute: '/settings',
          onGenerateRoute: (settings) {
            if (settings.name == '/settings') {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => const SettingsView(),
              );
            }
            return MyApp.onGenerateAppRoute(settings);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final logoutTile = find.text('Log Out');
    await tester.scrollUntilVisible(
      logoutTile,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(logoutTile);
    await tester.pumpAndSettle();

    expect(find.byType(LandingView), findsOneWidget);
  });

  testWidgets(
    'SpendingReportView shows Basic Summary + locked Pro preview when Free, and unlocks Advanced Insights when Pro',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final authPb = _FakeAuthPocketBaseService();
      final container = ProviderContainer(
        overrides: [
          pbServiceProvider.overrideWithValue(authPb),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            onGenerateRoute: MyApp.onGenerateAppRoute,
            home: const SpendingReportView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Free tier: Basic summary + locked Pro card
      expect(find.text('Spending Summary'), findsOneWidget);
      expect(find.text('Total Spent'), findsOneWidget);
      expect(find.text('Total Income'), findsOneWidget);
      expect(find.text('Net Saved'), findsOneWidget);
      expect(find.text('Advanced Spending Insights (Pro)'), findsOneWidget);
      expect(find.text('Unlock Pro'), findsOneWidget);

      // Unlock Pro -> Advanced Spending Insights unlocked
      container.read(entitlementsProvider.notifier).unlockProSession();
      await tester.pumpAndSettle();

      expect(find.text('Advanced Spending Insights (Pro)'), findsNothing);
      expect(find.text('Advanced Spending Insights'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, '30 Days'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, '90 Days'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Year to Date'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'All Time'), findsOneWidget);
      expect(find.text('Daily Average Spend'), findsOneWidget);
      expect(find.text('Savings Rate'), findsOneWidget);
      expect(find.text('Month-over-Month Spending Trend'), findsOneWidget);
    },
  );
}
