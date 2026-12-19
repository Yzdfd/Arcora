import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/providers/supabase_providers.dart';
import 'package:arcora/features/categories/data/category_repository.dart';
import 'package:arcora/features/categories/data/transaction_category.dart';

/// Repository kategori.
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(supabaseProvider)),
);

/// Daftar semua kategori (dipakai form transaksi, filter, dan layar kategori).
final categoriesProvider = FutureProvider.autoDispose<List<TransactionCategory>>(
  (ref) => ref.watch(categoryRepositoryProvider).fetchAll(),
);
