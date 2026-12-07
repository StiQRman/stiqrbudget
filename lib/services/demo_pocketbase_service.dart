import 'dart:typed_data';
import 'package:pocketbase/pocketbase.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import 'pocketbase_service.dart';

/// 100% in-memory [PocketBaseService] implementation used exclusively by `/demo`.
///
/// Guarantees:
/// - Zero `SharedPreferences` reads or writes.
/// - Zero `FlutterSecureStorage` reads or writes.
/// - Zero `StiQRcloud` / PocketBase network calls.
/// - Enforces non-negative envelope balances (`balance >= 0.0`).
/// - Resets cleanly on refresh or via [resetDemo].
class DemoPocketBaseService extends PocketBaseService {
  static const String demoBudgetId = 'demo_budget_1';
  static const String demoBudgetName = 'Sample Household Budget';
  static const String demoUserId = 'demo_user';
  static const String demoEmail = 'demo@stiqrbudget.com';
  static const String demoPubAddress = 'demo_pub_address';

  List<Category> _demoCategories = [];
  List<TransactionModel> _demoTransactions = [];
  int _nextId = 100;

  DemoPocketBaseService() {
    resetDemo();
  }

  /// Restores the initial lived-in Sample Household Budget state in memory.
  void resetDemo() {
    final now = DateTime.now();
    _nextId = 100;

    _demoCategories = [
      Category(
        id: 'demo_unallocated',
        name: 'Unallocated',
        balance: 0.0,
        colorHex: '#64748B',
        iconName: 'inbox',
        allocationType: AllocationType.manual,
        allocationValue: 0.0,
        user: demoUserId,
        budgetId: demoBudgetId,
      ),
      Category(
        id: 'demo_rent',
        name: 'Rent / Mortgage',
        balance: 1450.00,
        colorHex: '#6366F1',
        iconName: 'home',
        allocationType: AllocationType.fixedCheck,
        allocationValue: 725.00,
        user: demoUserId,
        budgetId: demoBudgetId,
      ),
      Category(
        id: 'demo_groceries',
        name: 'Groceries',
        balance: 420.00,
        colorHex: '#10B981',
        iconName: 'shopping_cart',
        allocationType: AllocationType.fixedCheck,
        allocationValue: 250.00,
        user: demoUserId,
        budgetId: demoBudgetId,
      ),
      Category(
        id: 'demo_utilities',
        name: 'Utilities',
        balance: 185.00,
        colorHex: '#F59E0B',
        iconName: 'bolt',
        allocationType: AllocationType.fixedCheck,
        allocationValue: 95.00,
        user: demoUserId,
        budgetId: demoBudgetId,
      ),
      Category(
        id: 'demo_gas',
        name: 'Gas & Transit',
        balance: 140.00,
        colorHex: '#3B82F6',
        iconName: 'directions_car',
        allocationType: AllocationType.percentCheck,
        allocationValue: 8.0,
        user: demoUserId,
        budgetId: demoBudgetId,
      ),
      Category(
        id: 'demo_emergency',
        name: 'Emergency Fund',
        balance: 1250.00,
        colorHex: '#14B8A6',
        iconName: 'savings',
        allocationType: AllocationType.percentCheck,
        allocationValue: 10.0,
        user: demoUserId,
        budgetId: demoBudgetId,
      ),
      Category(
        id: 'demo_dining',
        name: 'Dining & Fun',
        balance: 115.00,
        colorHex: '#EC4899',
        iconName: 'restaurant',
        allocationType: AllocationType.fixedCheck,
        allocationValue: 75.00,
        user: demoUserId,
        budgetId: demoBudgetId,
      ),
    ];

    _demoTransactions = [
      TransactionModel(
        id: 'demo_tx_1',
        description: 'Bi-Weekly Paycheck Deposit',
        amount: 2200.00,
        type: TransactionType.income,
        category: 'demo_unallocated',
        date: now.subtract(const Duration(days: 17)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_2',
        description: 'Monthly Rent Payment',
        amount: -1450.00,
        type: TransactionType.expense,
        category: 'demo_rent',
        date: now.subtract(const Duration(days: 15)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_3',
        description: 'Trader Joe\'s Weekly Run',
        amount: -112.40,
        type: TransactionType.expense,
        category: 'demo_groceries',
        date: now.subtract(const Duration(days: 13)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_4',
        description: 'City Electric & Water Bill',
        amount: -92.50,
        type: TransactionType.expense,
        category: 'demo_utilities',
        date: now.subtract(const Duration(days: 10)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_5',
        description: 'Shell Fuel Station',
        amount: -48.20,
        type: TransactionType.expense,
        category: 'demo_gas',
        date: now.subtract(const Duration(days: 8)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_6',
        description: 'Friday Pizza & Movie Night',
        amount: -42.00,
        type: TransactionType.expense,
        category: 'demo_dining',
        date: now.subtract(const Duration(days: 6)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_7',
        description: 'Bi-Weekly Paycheck Deposit',
        amount: 2200.00,
        type: TransactionType.income,
        category: 'demo_unallocated',
        date: now.subtract(const Duration(days: 3)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_8',
        description: 'Fresh Market Groceries',
        amount: -84.60,
        type: TransactionType.expense,
        category: 'demo_groceries',
        date: now.subtract(const Duration(days: 2)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_9',
        description: 'Metro Transit Pass Reload',
        amount: -35.00,
        type: TransactionType.expense,
        category: 'demo_gas',
        date: now.subtract(const Duration(days: 1)),
        user: demoUserId,
      ),
      TransactionModel(
        id: 'demo_tx_10',
        description: 'Local Coffee & Bakery',
        amount: -14.50,
        type: TransactionType.expense,
        category: 'demo_dining',
        date: now,
        user: demoUserId,
      ),
    ];
  }

  @override
  bool get isAuthenticated => true;

  @override
  String? get currentUserId => demoUserId;

  @override
  String? get currentUserEmail => demoEmail;

  @override
  String? get currentUserPubAddress => demoPubAddress;

  @override
  bool get hasLoadedRemoteOnce => true;

  @override
  bool get isSyncing => false;

  @override
  List<Category> get categories => List.unmodifiable(_demoCategories);

  @override
  List<TransactionModel> get transactions =>
      List.unmodifiable(_demoTransactions);

  @override
  List<BudgetDescriptor> get availableBudgets => [
        BudgetDescriptor(
          localBudgetId: demoBudgetId,
          name: demoBudgetName,
          sharedBudgetKey: 'demo_key',
          ownerPubAddress: demoPubAddress,
          budgetDek: Uint8List(32),
          role: 'owner',
        ),
      ];

  @override
  BudgetDescriptor? getBudgetDescriptor(String localBudgetId) {
    if (localBudgetId == demoBudgetId) return availableBudgets.first;
    return null;
  }

  @override
  bool isBudgetReadOnly(String localBudgetId) => false;

  @override
  void addMetadataListener(void Function() listener) {}

  @override
  void removeMetadataListener(void Function() listener) {}

  @override
  void markBudgetMetaDirty(String localBudgetId) {}

  @override
  String generateRecordId() => 'demo_rec_${_nextId++}';

  @override
  Future<void> syncVaultToCloud() async {}

  @override
  Future<bool> pullFromCloud({bool notifyChanges = true}) async => false;

  @override
  Future<void> registerOrRenameLocalBudget(
    String localBudgetId,
    String name,
  ) async {}

  @override
  Future<void> deleteBudget(String localBudgetId) async {}

  @override
  Future<void> subscribeCategories(
    void Function(RecordSubscriptionEvent e) callback,
  ) async {}

  @override
  Future<void> unsubscribeCategories() async {}

  @override
  Future<void> subscribeTransactions(
    void Function(RecordSubscriptionEvent e) callback,
  ) async {}

  @override
  Future<void> unsubscribeTransactions() async {}

  @override
  Future<List<Category>> fetchCategories() async {
    return List<Category>.from(_demoCategories);
  }

  @override
  Future<Category> createCategory(
    Category category, {
    bool syncImmediately = true,
  }) async {
    if (category.isUnallocated) {
      final existing = _demoCategories
          .where((c) => c.budgetId == category.budgetId && c.isUnallocated)
          .toList();
      if (existing.isNotEmpty) return existing.first;
    }
    final newId = category.id.isNotEmpty ? category.id : generateRecordId();
    final safeCents = (category.balance * 100).round();
    final created = category.copyWith(
      id: newId,
      balance: safeCents < 0 ? 0.0 : safeCents / 100.0,
      user: demoUserId,
    );
    _demoCategories = [
      ..._demoCategories.where((c) => c.id != newId),
      created,
    ];
    return created;
  }

  @override
  Future<Category> updateCategory(
    Category category, {
    bool syncImmediately = true,
  }) async {
    final safeCents = (category.balance * 100).round();
    final updated = category.copyWith(
      balance: safeCents < 0 ? 0.0 : safeCents / 100.0,
      user: demoUserId,
    );
    bool found = false;
    _demoCategories = _demoCategories.map((c) {
      if (c.id == updated.id) {
        found = true;
        return updated;
      }
      return c;
    }).toList();
    if (!found) {
      _demoCategories = [..._demoCategories, updated];
    }
    return updated;
  }

  @override
  Future<void> deleteCategory(
    String id, {
    bool syncImmediately = true,
  }) async {
    _demoCategories = _demoCategories.where((c) => c.id != id).toList();
  }

  @override
  Future<List<TransactionModel>> fetchTransactions() async {
    final sorted = List<TransactionModel>.from(_demoTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  @override
  TransactionModel? getTransactionById(String id) {
    for (final tx in _demoTransactions) {
      if (tx.id == id) return tx;
    }
    return null;
  }

  @override
  Future<TransactionModel> createTransaction(
    TransactionModel transaction, {
    bool syncImmediately = true,
  }) async {
    final newId =
        transaction.id.isNotEmpty ? transaction.id : generateRecordId();
    final created = TransactionModel(
      id: newId,
      description: transaction.description,
      amount: transaction.amount,
      type: transaction.type,
      category: transaction.category,
      sourceCategory: transaction.sourceCategory,
      destinationCategory: transaction.destinationCategory,
      date: transaction.date,
      user: demoUserId,
      reportedBalance: transaction.reportedBalance,
      balanceDiscrepancy: transaction.balanceDiscrepancy,
      hasBalanceWarning: transaction.hasBalanceWarning,
      statementEmailSender: transaction.statementEmailSender,
      rawEmailSnippet: transaction.rawEmailSnippet,
    );
    _demoTransactions = [
      created,
      ..._demoTransactions.where((t) => t.id != newId),
    ];
    return created;
  }

  @override
  Future<TransactionModel> updateTransaction(
    TransactionModel transaction, {
    bool syncImmediately = true,
    bool clearCategory = false,
  }) async {
    bool found = false;
    _demoTransactions = _demoTransactions.map((t) {
      if (t.id == transaction.id) {
        found = true;
        return transaction;
      }
      return t;
    }).toList();
    if (!found) {
      _demoTransactions = [transaction, ..._demoTransactions];
    }
    return transaction;
  }

  @override
  Future<void> deleteTransaction(
    String id, {
    bool syncImmediately = true,
  }) async {
    _demoTransactions = _demoTransactions.where((t) => t.id != id).toList();
  }

  @override
  Future<TransactionModel> logExpense(
    TransactionModel transaction,
    Category category, {
    bool syncImmediately = true,
  }) async {
    final currentCat = _demoCategories.firstWhere(
      (c) => c.id == category.id,
      orElse: () => category,
    );
    final catCents = (currentCat.balance * 100).round();
    final deltaCents = (transaction.amount * 100).round();
    final newCents = catCents + deltaCents;
    if (newCents < 0) {
      throw Exception('Category has insufficient funds');
    }
    final created = await createTransaction(transaction, syncImmediately: false);
    await updateCategory(
      currentCat.copyWith(balance: newCents / 100.0),
      syncImmediately: false,
    );
    return created;
  }

  @override
  Future<TransactionModel> logTransfer(
    TransactionModel transaction,
    Category source,
    Category destination, {
    bool syncImmediately = true,
  }) async {
    final currentSource = _demoCategories.firstWhere(
      (c) => c.id == source.id,
      orElse: () => source,
    );
    final currentDest = _demoCategories.firstWhere(
      (c) => c.id == destination.id,
      orElse: () => destination,
    );
    final amountCents = (transaction.amount.abs() * 100).round();
    final sourceCents = (currentSource.balance * 100).round();
    final destCents = (currentDest.balance * 100).round();
    if (sourceCents < amountCents) {
      throw Exception('Source category has insufficient funds');
    }
    final created = await createTransaction(transaction, syncImmediately: false);
    await updateCategory(
      currentSource.copyWith(balance: (sourceCents - amountCents) / 100.0),
      syncImmediately: false,
    );
    await updateCategory(
      currentDest.copyWith(balance: (destCents + amountCents) / 100.0),
      syncImmediately: false,
    );
    return created;
  }

  @override
  Future<List<TransactionModel>> logIncomeAndDistribute(
    TransactionModel incomeTx,
    Category unallocatedCategory,
    List<Map<String, dynamic>> distributions, {
    bool syncImmediately = true,
  }) async {
    final freshUnalloc = _demoCategories.firstWhere(
      (c) => c.id == unallocatedCategory.id,
      orElse: () => unallocatedCategory,
    );
    final startUnallocCents =
        (freshUnalloc.balance * 100).round() + (incomeTx.amount * 100).round();
    int totalDistCents = 0;
    for (final dist in distributions) {
      final targetCat = dist['category'] as Category;
      final amt = (dist['amount'] as num).toDouble();
      if (amt <= 0 || targetCat.isUnallocated) continue;
      totalDistCents += (amt * 100).round();
    }
    if (startUnallocCents < totalDistCents) {
      throw Exception('Distributions exceed available unallocated funds');
    }

    final List<TransactionModel> createdTransactions = [];
    final createdIncome = await createTransaction(
      incomeTx,
      syncImmediately: false,
    );
    createdTransactions.add(createdIncome);

    for (final dist in distributions) {
      final targetCat = dist['category'] as Category;
      final amt = (dist['amount'] as num).toDouble();
      if (amt <= 0 || targetCat.isUnallocated) continue;

      final currentTarget = _demoCategories.firstWhere(
        (c) => c.id == targetCat.id,
        orElse: () => targetCat,
      );
      final targetCents = (currentTarget.balance * 100).round();
      final addCents = (amt * 100).round();
      await updateCategory(
        currentTarget.copyWith(balance: (targetCents + addCents) / 100.0),
        syncImmediately: false,
      );

      final transferTx = await createTransaction(
        TransactionModel(
          id: '',
          description: 'Allocated to ${currentTarget.name}',
          amount: amt,
          type: TransactionType.transfer,
          sourceCategory: freshUnalloc.id,
          destinationCategory: currentTarget.id,
          date: incomeTx.date,
          user: demoUserId,
        ),
        syncImmediately: false,
      );
      createdTransactions.add(transferTx);
    }

    await updateCategory(
      freshUnalloc.copyWith(
        balance: (startUnallocCents - totalDistCents) / 100.0,
      ),
      syncImmediately: false,
    );

    return createdTransactions;
  }
}
