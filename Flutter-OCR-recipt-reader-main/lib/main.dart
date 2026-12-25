import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'core/app_preferences.dart';
import 'features/add_expense/presentation/add_expense_screen.dart';
import 'features/add_expense/presentation/review_screen.dart';
import 'features/add_expense/presentation/scan_receipt_screen.dart';
import 'features/budgets/presentation/budgets_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/insights/presentation/insights_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/transactions/presentation/transactions_screen.dart';
import 'generated/l10n/app_localizations.dart';
import 'core/providers.dart';
import 'core/navigation/route_arguments.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } on FirebaseException {
    firebaseReady = false;
  } on PlatformException {
    firebaseReady = false;
  }
  if (firebaseReady) {
    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
      );
    } on FirebaseException {
      firebaseReady = false;
    }
  }
  runApp(
    ProviderScope(
      overrides: [firebaseReadyProvider.overrideWithValue(firebaseReady)],
      child: const ExpenseTrackerApp(),
    ),
  );
}

final _router = GoRouter(
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppNavigation(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/transactions',
              builder: (_, _) => const TransactionsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/insights', builder: (_, _) => const InsightsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/budgets', builder: (_, _) => const BudgetsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/add-text',
      builder: (_, _) => const AddExpenseScreen(),
    ),
    GoRoute(
      path: '/scan',
      builder: (_, _) => const ScanReceiptScreen(),
    ),
    GoRoute(
      path: '/review',
      builder: (context, state) => ReviewScreen(
        parsed: state.extra is ReviewArguments
            ? (state.extra! as ReviewArguments).parsed
            : null,
        remaining: state.extra is ReviewArguments
            ? (state.extra! as ReviewArguments).remaining
            : const [],
        draftId: state.extra is ReviewArguments
            ? (state.extra! as ReviewArguments).draftId
            : null,
        imagePath: state.extra is ReviewArguments
            ? (state.extra! as ReviewArguments).imagePath
            : null,
        rawInput: state.extra is ReviewArguments
            ? (state.extra! as ReviewArguments).rawInput
            : null,
      ),
    ),
  ],
);

class ExpenseTrackerApp extends ConsumerStatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  ConsumerState<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends ConsumerState<ExpenseTrackerApp> {
  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: themeMode,
    routerConfig: _router,
    );
  }
}

class AppNavigation extends StatelessWidget {
  const AppNavigation({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.home,
      l10n.transactions,
      l10n.insights,
      l10n.budgets,
      l10n.settings,
    ];
    final icons = [
      Icons.home_outlined,
      Icons.receipt_long_outlined,
      Icons.insights_outlined,
      Icons.savings_outlined,
      Icons.settings_outlined,
    ];
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        destinations: [
          for (var index = 0; index < labels.length; index++)
            NavigationDestination(icon: Icon(icons[index]), label: labels[index]),
        ],
      ),
    );
  }
}
