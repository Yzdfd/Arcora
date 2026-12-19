import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/providers/supabase_providers.dart';
import 'package:arcora/features/categories/providers/category_providers.dart';
import 'package:arcora/features/orders/data/order.dart';
import 'package:arcora/features/orders/data/order_repository.dart';
import 'package:arcora/features/orders/data/payment_sync.dart';

/// Penyinkron status pembayaran pesanan.
final paymentSyncProvider = Provider<PaymentSync>(
  (ref) => PaymentSync(ref.watch(supabaseProvider)),
);

/// Repository pesanan.
final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => OrderRepository(
    ref.watch(supabaseProvider),
    ref.watch(paymentSyncProvider),
    ref.watch(categoryRepositoryProvider),
  ),
);

/// Daftar seluruh pesanan.
final ordersProvider = FutureProvider.autoDispose<List<Order>>(
  (ref) => ref.watch(orderRepositoryProvider).fetchAll(),
);

/// Satu pesanan berdasarkan ID (untuk layar detail & form pembayaran).
final orderByIdProvider = FutureProvider.autoDispose.family<Order, String>(
  (ref, id) => ref.watch(orderRepositoryProvider).fetchById(id),
);
