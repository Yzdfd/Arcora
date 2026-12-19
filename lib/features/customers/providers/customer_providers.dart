import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/providers/supabase_providers.dart';
import 'package:arcora/features/customers/data/customer.dart';
import 'package:arcora/features/customers/data/customer_repository.dart';

/// Repository pelanggan.
final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => CustomerRepository(ref.watch(supabaseProvider)),
);

/// Daftar semua pelanggan.
final customersProvider = FutureProvider.autoDispose<List<Customer>>(
  (ref) => ref.watch(customerRepositoryProvider).fetchAll(),
);
