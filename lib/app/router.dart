import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:arcora/app/main_shell.dart';
import 'package:arcora/core/providers/supabase_providers.dart';
import 'package:arcora/features/auth/data/app_user.dart';
import 'package:arcora/features/auth/presentation/login_screen.dart';
import 'package:arcora/features/auth/presentation/splash_screen.dart';
import 'package:arcora/features/categories/presentation/categories_screen.dart';
import 'package:arcora/features/customers/presentation/customers_screen.dart';
import 'package:arcora/features/home/presentation/home_screen.dart';
import 'package:arcora/features/orders/data/order.dart';
import 'package:arcora/features/orders/presentation/order_detail_screen.dart';
import 'package:arcora/features/orders/presentation/order_form_screen.dart';
import 'package:arcora/features/orders/presentation/orders_screen.dart';
import 'package:arcora/features/profile/presentation/account_screen.dart';
import 'package:arcora/features/profile/presentation/profile_screen.dart';
import 'package:arcora/features/reports/presentation/reports_screen.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';
import 'package:arcora/features/transactions/presentation/transaction_detail_screen.dart';
import 'package:arcora/features/transactions/presentation/transaction_form_screen.dart';
import 'package:arcora/features/transactions/presentation/transaction_success_screen.dart';
import 'package:arcora/features/transactions/presentation/transactions_screen.dart';
import 'package:arcora/features/users/presentation/admin_form_screen.dart';
import 'package:arcora/features/users/presentation/users_screen.dart';

/// Daftar path rute agar tidak ada string path tersebar di kode.
abstract final class AppRoutes {
  // Awal & auth
  static const String splash = '/splash';
  static const String login = '/login';

  // Tab utama
  static const String home = '/home';
  static const String transactions = '/transactions';
  static const String reports = '/reports';
  static const String profile = '/profile';

  // Transaksi
  static const String transactionNew = '/transaction/new';
  static const String transactionForm = '/transaction/form';
  static const String transactionSuccess = '/transaction/success';
  static String transactionDetail(String id) => '/transaction/$id';

  // Pesanan / invoice
  static const String orders = '/orders';
  static const String orderForm = '/order/form';
  static String orderDetail(String id) => '/order/$id';

  // Lainnya
  static const String customers = '/customers';
  static const String categories = '/categories';
  static const String account = '/account';
  static const String users = '/users';
  static const String userForm = '/users/form';
}

/// Menjembatani stream status login Supabase ke `refreshListenable` GoRouter,
/// sehingga redirect dievaluasi ulang tiap login/logout.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Stream<AuthState> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Halaman dengan transisi geser + pudar yang halus untuk layar yang di-push.
/// Halaman lama ikut bergeser sedikit ke kiri sehingga terasa berlapis.
/// [DITAMBAH v1] Menggantikan transisi bawaan yang terasa kaku.
CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final enter = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      final exit = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      return SlideTransition(
        position: Tween<Offset>(begin: Offset.zero, end: const Offset(-0.08, 0)).animate(exit),
        child: FadeTransition(
          opacity: Tween<double>(begin: 0, end: 1).animate(enter),
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.14, 0), end: Offset.zero).animate(enter),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Halaman dengan transisi pudar + zoom tipis (splash -> login, berhasil login).
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 500),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: Tween<double>(begin: 0.97, end: 1).animate(curved), child: child),
      );
    },
  );
}

/// Router aplikasi. Guard: belum login -> halaman login; sudah login tetapi
/// membuka login -> beranda. Splash selalu boleh (ia yang memutuskan tujuan).
///
/// Catatan keamanan: guard ini hanya UX. Pembatasan data sebenarnya dijaga RLS
/// database (aturan PRD: akses dibatasi di backend, bukan hanya di Flutter).
final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(supabaseProvider).auth;
  final refresh = _AuthRefreshNotifier(auth.onAuthStateChange);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == AppRoutes.splash) return null;
      final loggedIn = auth.currentSession != null;
      if (!loggedIn && location != AppRoutes.login) return AppRoutes.login;
      if (loggedIn && location == AppRoutes.login) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, pageBuilder: (_, s) => _fadePage(s, const SplashScreen())),
      GoRoute(path: AppRoutes.login, pageBuilder: (_, s) => _fadePage(s, const LoginScreen())),
      StatefulShellRoute(
        builder: (_, __, shell) => MainShell(navigationShell: shell),
        // Perpindahan tab memakai efek pudar halus, bukan lompat langsung.
        navigatorContainerBuilder: (_, shell, children) =>
            FadeBranchContainer(currentIndex: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.transactions, builder: (_, __) => const TransactionsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.reports, builder: (_, __) => const ReportsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),
      // Rute statis harus didaftarkan SEBELUM rute berparameter (":id").
      GoRoute(
        path: AppRoutes.transactionNew,
        pageBuilder: (_, s) => _slidePage(s, const TransactionFormScreen(args: TransactionFormArgs())),
      ),
      GoRoute(
        path: AppRoutes.transactionForm,
        pageBuilder: (_, s) => _slidePage(s, TransactionFormScreen(args: s.extra! as TransactionFormArgs)),
      ),
      GoRoute(
        path: AppRoutes.transactionSuccess,
        pageBuilder: (_, s) => _fadePage(s, TransactionSuccessScreen(transaction: s.extra! as CashTransaction)),
      ),
      GoRoute(
        path: '/transaction/:id',
        pageBuilder: (_, s) => _slidePage(s, TransactionDetailScreen(id: s.pathParameters['id']!)),
      ),
      GoRoute(path: AppRoutes.orders, pageBuilder: (_, s) => _slidePage(s, const OrdersScreen())),
      GoRoute(
        path: AppRoutes.orderForm,
        pageBuilder: (_, s) => _slidePage(s, OrderFormScreen(existing: s.extra as Order?)),
      ),
      GoRoute(
        path: '/order/:id',
        pageBuilder: (_, s) => _slidePage(s, OrderDetailScreen(id: s.pathParameters['id']!)),
      ),
      GoRoute(path: AppRoutes.customers, pageBuilder: (_, s) => _slidePage(s, const CustomersScreen())),
      GoRoute(path: AppRoutes.categories, pageBuilder: (_, s) => _slidePage(s, const CategoriesScreen())),
      GoRoute(path: AppRoutes.account, pageBuilder: (_, s) => _slidePage(s, const AccountScreen())),
      GoRoute(path: AppRoutes.users, pageBuilder: (_, s) => _slidePage(s, const UsersScreen())),
      GoRoute(
        path: AppRoutes.userForm,
        pageBuilder: (_, s) => _slidePage(s, AdminFormScreen(existing: s.extra as AppUser?)),
      ),
    ],
  );
});
