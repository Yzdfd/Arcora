import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/errors/app_exception.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/widgets/skeleton.dart';

/// Membungkus [AsyncValue] agar setiap layar punya penanganan loading, error
/// (dengan tombol coba lagi), dan data yang seragam - tanpa kode berulang.
///
/// [DIUBAH v1] Loading kini berupa skeleton shimmer, bukan spinner.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loading = const SkeletonList(),
  });

  /// Hasil provider yang sedang diamati.
  final AsyncValue<T> value;

  /// Membangun UI ketika data tersedia.
  final Widget Function(T data) builder;

  /// Dipanggil saat tombol "Coba lagi" ditekan.
  final VoidCallback? onRetry;

  /// Tampilan saat memuat. Bawaan: daftar skeleton.
  final Widget loading;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: true,
      loading: () => loading,
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, size: 44, color: context.palette.textSecondary),
              const SizedBox(height: 12),
              Text(friendlyError(error), textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 14),
                FilledButton.tonal(
                  onPressed: onRetry,
                  style: FilledButton.styleFrom(foregroundColor: AppColors.primaryDeep),
                  child: const Text('Coba lagi'),
                ),
              ],
            ],
          ),
        ),
      ),
      data: builder,
    );
  }
}
