import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/pb_provider.dart';
import 'providers/shared_prefs_provider.dart';
import 'services/pocketbase_service.dart';
import 'utils/app_theme.dart';
import 'utils/url_strategy.dart';
import 'views/about_view.dart';
import 'views/auth_view.dart';
import 'views/biometric_lock_view.dart';
import 'views/blog_view.dart';
import 'views/dashboard_view.dart';
import 'views/demo_budget_view.dart';
import 'views/landing_view.dart';
import 'views/pricing_view.dart';
import 'views/privacy_policy_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();
  GoogleFonts.config.allowRuntimeFetching = false;
  final prefs = await SharedPreferences.getInstance();
  final pbService = PocketBaseService();
  await pbService.restoreSession();

  runApp(
    ProviderScope(
      overrides: [
        pbServiceProvider.overrideWithValue(pbService),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  static String normalizeRoutePath(String? rawName) {
    if (rawName == null || rawName.isEmpty) return '/';
    final path = Uri.tryParse(rawName)?.path ?? rawName;
    if (path.length > 1 && path.endsWith('/')) {
      return path.substring(0, path.length - 1);
    }
    return path.isEmpty ? '/' : path;
  }

  static Route<dynamic> onGenerateAppRoute(RouteSettings settings) {
    final path = normalizeRoutePath(settings.name);
    Widget page;
    String resolvedName;
    switch (path) {
      case '/budget':
        resolvedName = '/budget';
        page = const _BudgetGate();
        break;
      case '/demo':
        resolvedName = '/demo';
        page = const DemoBudgetView();
        break;
      case '/about':
        resolvedName = '/about';
        page = const AboutView();
        break;
      case '/pricing':
        resolvedName = '/pricing';
        page = const PricingView();
        break;
      case '/blog':
        resolvedName = '/blog';
        page = const BlogView();
        break;
      case '/privacy':
        resolvedName = '/privacy';
        page = const PrivacyPolicyView();
        break;
      case '/':
      default:
        resolvedName = '/';
        page = const _HomeGate();
        break;
    }
    return MaterialPageRoute(
      settings: RouteSettings(name: resolvedName),
      builder: (_) => SelectionArea(child: page),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'StiqrBudget',
      debugShowCheckedModeBanner: false,
      themeMode: settingsState.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      onGenerateRoute: onGenerateAppRoute,
    );
  }
}

class _HomeGate extends ConsumerWidget {
  const _HomeGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final settingsState = ref.watch(settingsProvider);

    if (!authState.isAuthenticated) {
      return const LandingView();
    } else if (settingsState.useBiometrics &&
        !settingsState.isBiometricUnlocked) {
      return const BiometricLockView();
    } else {
      return const DashboardView();
    }
  }
}

class _BudgetGate extends ConsumerWidget {
  const _BudgetGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final settingsState = ref.watch(settingsProvider);

    if (!authState.isAuthenticated) {
      return const AuthView();
    } else if (settingsState.useBiometrics &&
        !settingsState.isBiometricUnlocked) {
      return const BiometricLockView();
    } else {
      return const DashboardView();
    }
  }
}
