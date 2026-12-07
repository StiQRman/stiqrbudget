import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:budget_app/models/category.dart';
import 'package:budget_app/providers/auth_provider.dart';
import 'package:budget_app/providers/budgets_provider.dart';
import 'package:budget_app/providers/categories_provider.dart';
import 'package:budget_app/providers/pb_provider.dart';
import 'package:budget_app/providers/shared_prefs_provider.dart';
import 'package:budget_app/services/pocketbase_service.dart';
import 'package:budget_app/views/dashboard_view.dart';

class _InMemoryPocketBaseService extends PocketBaseService {
  final List<Category> _storedCategories;
  int _nextId = 1;

  _InMemoryPocketBaseService(List<Category> initialCategories)
      : _storedCategories = List<Category>.from(initialCategories);

  @override
  bool get isAuthenticated => true;

  @override
  String? get currentUserId => 'user_1';

  @override
  String? get currentUserPubAddress => 'pub_user_1';

  @override
  Future<List<Category>> fetchCategories({String? budgetId}) async {
    if (budgetId == null) return List<Category>.from(_storedCategories);
    return _storedCategories.where((c) => c.budgetId == budgetId).toList();
  }

  @override
  Future<Category> createCategory(Category category, {bool syncImmediately = true}) async {
    final created = category.copyWith(id: 'cat_${_nextId++}');
    _storedCategories.add(created);
    return created;
  }

  @override
  Future<Category> updateCategory(Category category, {bool syncImmediately = true}) async {
    final idx = _storedCategories.indexWhere((c) => c.id == category.id);
    if (idx != -1) {
      _storedCategories[idx] = category;
    }
    return category;
  }

  @override
  Future<void> syncVaultToCloud({bool force = false}) async {}
}

class _StaticAuthNotifier extends AuthNotifier {
  _StaticAuthNotifier(super.ref) {
    state = AuthState(isAuthenticated: true, isLoading: false);
  }
}

class _StaticBudgetIdNotifier extends ActiveBudgetIdNotifier {
  _StaticBudgetIdNotifier(String budgetId) : super(null, null, true) {
    state = budgetId;
  }
}

class _StaticCategoriesNotifier extends CategoriesNotifier {
  _StaticCategoriesNotifier(super.ref, List<Category> initial) {
    state = initial;
  }
}

void main() {
  group('Fresh budget starting cash pool math', () {
    test('assigning \$600 + \$300 from \$1,000 Total Cash Pool keeps Total Cash Pool at \$1,000 with \$100 Unallocated', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final unallocated = Category(
        id: 'cat_unalloc',
        name: 'Unallocated',
        balance: 1000.0,
        colorHex: '#64748B',
        iconName: 'inbox',
        allocationType: AllocationType.manual,
        allocationValue: 0.0,
        user: 'user_1',
        budgetId: 'budget_fresh',
      );
      final pb = _InMemoryPocketBaseService([unallocated]);

      final container = ProviderContainer(
        overrides: [
          pbServiceProvider.overrideWithValue(pb),
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith((ref) => _StaticAuthNotifier(ref)),
          activeBudgetIdProvider.overrideWith((ref) => _StaticBudgetIdNotifier('budget_fresh')),
          categoriesProvider.overrideWith((ref) => _StaticCategoriesNotifier(ref, [unallocated])),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(categoriesProvider.notifier);

      final rent = await notifier.addCategory(
        name: 'Rent',
        balance: 600.0,
        colorHex: '#6366F1',
        iconName: 'home',
        allocationType: AllocationType.manual,
        allocationValue: 0.0,
      );
      expect(rent, isNotNull);
      expect(rent!.balance, 600.0);

      final groceries = await notifier.addCategory(
        name: 'Groceries',
        balance: 300.0,
        colorHex: '#10B981',
        iconName: 'shopping_cart',
        allocationType: AllocationType.manual,
        allocationValue: 0.0,
      );
      expect(groceries, isNotNull);
      expect(groceries!.balance, 300.0);

      final cats = container.read(categoriesProvider);
      final totalCashPool = cats.fold<double>(0.0, (sum, c) => sum + c.balance);
      final remainingUnalloc = cats.firstWhere((c) => c.isUnallocated).balance;

      expect(totalCashPool, 1000.0);
      expect(remainingUnalloc, 100.0);

      // Attempting to assign more than the remaining $100 Unallocated must be rejected
      final overAssigned = await notifier.addCategory(
        name: 'Dining Out',
        balance: 150.0,
        colorHex: '#F59E0B',
        iconName: 'restaurant',
        allocationType: AllocationType.manual,
        allocationValue: 0.0,
      );
      expect(overAssigned, isNull);

      final catsAfter = container.read(categoriesProvider);
      expect(catsAfter.fold<double>(0.0, (sum, c) => sum + c.balance), 1000.0);
      expect(catsAfter.firstWhere((c) => c.isUnallocated).balance, 100.0);
    });

    testWidgets('New Envelope modal hides editable Cash Balance, uses hintText placeholders, and creates envelope at \$0.00', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final unallocated = Category(
        id: 'cat_unalloc',
        name: 'Unallocated',
        balance: 1000.0,
        colorHex: '#64748B',
        iconName: 'inbox',
        allocationType: AllocationType.manual,
        allocationValue: 0.0,
        user: 'user_1',
        budgetId: 'budget_fresh',
      );
      final pb = _InMemoryPocketBaseService([unallocated]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pbServiceProvider.overrideWithValue(pb),
            sharedPreferencesProvider.overrideWithValue(prefs),
            authProvider.overrideWith((ref) => _StaticAuthNotifier(ref)),
            activeBudgetIdProvider.overrideWith((ref) => _StaticBudgetIdNotifier('budget_fresh')),
            categoriesProvider.overrideWith((ref) => _StaticCategoriesNotifier(ref, [unallocated])),
          ],
          child: const MaterialApp(
            home: DashboardView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open New Envelope modal
      await tester.tap(find.text('New Envelope'));
      await tester.pumpAndSettle();

      // Editable Current Cash Balance & live cash-pool validation are removed
      expect(find.text('Current Cash Balance'), findsNothing);
      expect(find.text('Remaining Cash Pool / Unallocated:'), findsNothing);
      expect(
        find.text('Balance is managed via Transfers, Paycheck Split, and Expenses.'),
        findsOneWidget,
      );

      // Only Envelope Name field is shown when rule is Manual
      expect(find.byType(TextFormField), findsOneWidget);

      // Switch Income Allocation Rule to Percent of incoming check (%)
      await tester.tap(find.text('Manual (Distribute yourself)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Percent of incoming check (%)').last);
      await tester.pumpAndSettle();

      // Rule value field is empty (no pre-filled '0.0'/'0.00') and uses hintText '0.00'
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(2));
      final ruleField = tester.widget<TextFormField>(fields.at(1));
      expect(ruleField.controller?.text, isEmpty);
      expect(find.text('0.00'), findsOneWidget);

      // Enter envelope name and rule value and save
      await tester.enterText(fields.at(0), 'Rent');
      await tester.enterText(fields.at(1), '25');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create Envelope'));
      await tester.tap(find.text('Create Envelope'));
      await tester.pumpAndSettle();

      final stored = await pb.fetchCategories(budgetId: 'budget_fresh');
      final createdRent = stored.firstWhere((c) => c.name == 'Rent');
      expect(createdRent.balance, 0.0);
      expect(createdRent.allocationType, AllocationType.percentCheck);
      expect(createdRent.allocationValue, 25.0);
      expect(stored.firstWhere((c) => c.isUnallocated).balance, 1000.0);
    });
  });
}
