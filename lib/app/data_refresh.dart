import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/features/customers/providers/customer_providers.dart';
import 'package:arcora/features/orders/providers/order_providers.dart';
import 'package:arcora/features/transactions/providers/transaction_providers.dart';

/// Memuat ulang semua data keuangan yang di-cache provider.
///
/// Dipanggil setiap kali ada tambah/ubah/hapus transaksi, pesanan, atau
/// pelanggan agar tagihan, beranda, dan analisis selalu konsisten (PRD:
/// "perubahan transaksi harus tercermin dalam perhitungan analisis").
void invalidateFinanceData(WidgetRef ref) {
  ref.invalidate(transactionsByFilterProvider);
  ref.invalidate(recentTransactionsProvider);
  ref.invalidate(overallSummaryProvider);
  ref.invalidate(transactionByIdProvider);
  ref.invalidate(ordersProvider);
  ref.invalidate(orderByIdProvider);
  ref.invalidate(customersProvider);
}
