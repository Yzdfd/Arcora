import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/providers/supabase_providers.dart';
import 'package:arcora/features/orders/providers/order_providers.dart';
import 'package:arcora/features/transactions/data/cash_transaction.dart';
import 'package:arcora/features/transactions/data/transaction_filter.dart';
import 'package:arcora/features/transactions/data/transaction_repository.dart';

/// Repository transaksi.
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(
    ref.watch(supabaseProvider),
    ref.watch(paymentSyncProvider),
  ),
);

/// Filter yang aktif di layar Transaksi.
final transactionFilterProvider = StateProvider<TransactionFilter>(
  (ref) => TransactionFilter.thisMonth(),
);

/// Kata kunci pencarian di layar Transaksi (disaring di sisi aplikasi).
final transactionSearchProvider = StateProvider<String>((ref) => '');

/// Filter yang aktif di layar Laporan (terpisah agar tidak saling mengganggu).
final reportFilterProvider = StateProvider<TransactionFilter>(
  (ref) => TransactionFilter.thisMonth(),
);

/// Transaksi menurut filter tertentu (dipakai layar Transaksi & Laporan).
final transactionsByFilterProvider =
    FutureProvider.autoDispose.family<List<CashTransaction>, TransactionFilter>(
  (ref, filter) => ref.watch(transactionRepositoryProvider).fetch(filter),
);

/// Transaksi terbaru untuk beranda.
final recentTransactionsProvider = FutureProvider.autoDispose<List<CashTransaction>>(
  (ref) => ref
      .watch(transactionRepositoryProvider)
      .fetchRecent(AppConstants.recentTransactionLimit),
);

/// Ringkasan kas seluruh waktu untuk kartu saldo beranda.
final overallSummaryProvider = FutureProvider.autoDispose<FinanceSummary>(
  (ref) => ref.watch(transactionRepositoryProvider).fetchSummary(),
);

/// Satu transaksi berdasarkan ID (layar detail).
final transactionByIdProvider = FutureProvider.autoDispose.family<CashTransaction, String>(
  (ref, id) => ref.watch(transactionRepositoryProvider).fetchById(id),
);
