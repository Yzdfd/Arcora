import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/core/models/enums.dart';
import 'package:arcora/core/theme/app_colors.dart';
import 'package:arcora/core/utils/category_icons.dart';
import 'package:arcora/core/widgets/app_card.dart';
import 'package:arcora/core/widgets/app_dialogs.dart';
import 'package:arcora/core/widgets/async_body.dart';
import 'package:arcora/core/widgets/empty_state.dart';
import 'package:arcora/core/widgets/fade_slide_in.dart';
import 'package:arcora/features/categories/data/transaction_category.dart';
import 'package:arcora/features/categories/providers/category_providers.dart';

/// Layar kelola kategori transaksi (owner & admin sesuai PRD).
///
/// [DIPERBAIKI v1] Error saat tambah kategori: `TextEditingController` sebelumnya
/// di-`dispose()` tepat setelah dialog ditutup, padahal animasi penutupan dialog
/// masih memakainya. Kini controller dimiliki dialog sendiri ([_CategoryNameDialog]).
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  TransactionType _type = TransactionType.pemasukan;

  /// Menampilkan dialog nama, lalu menyimpan (tambah) atau mengganti nama (ubah).
  Future<void> _showForm({TransactionCategory? existing}) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _CategoryNameDialog(
        title: existing == null ? 'Kategori ${_type.label} Baru' : 'Ubah Nama Kategori',
        initialName: existing?.name ?? '',
      ),
    );
    if (name == null || name.isEmpty) return;

    try {
      final repo = ref.read(categoryRepositoryProvider);
      if (existing == null) {
        await repo.create(name: name, type: _type);
      } else {
        await repo.rename(id: existing.id, name: name);
      }
      ref.invalidate(categoriesProvider);
      if (mounted) showAppSnackBar(context, existing == null ? 'Kategori ditambahkan' : 'Kategori diperbarui');
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    }
  }

  /// Menghapus kategori setelah konfirmasi. Ditolak database bila sudah dipakai.
  Future<void> _delete(TransactionCategory category) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus kategori?',
      message: 'Kategori "${category.name}" akan dihapus. Kategori yang sudah dipakai transaksi tidak bisa dihapus.',
    );
    if (!ok) return;
    try {
      await ref.read(categoryRepositoryProvider).delete(category.id);
      ref.invalidate(categoriesProvider);
    } catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori Transaksi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<TransactionType>(
              showSelectedIcon: false,
              segments: [
                for (final type in TransactionType.values) ButtonSegment(value: type, label: Text(type.label)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: AppColors.primary,
                selectedForegroundColor: AppColors.onPrimary,
              ),
            ),
          ),
          Expanded(
            child: AsyncBody(
              value: categories,
              onRetry: () => ref.invalidate(categoriesProvider),
              builder: (all) {
                final list = all.where((c) => c.type == _type).toList();
                if (list.isEmpty) {
                  return const EmptyState(
                    title: 'Belum ada kategori',
                    subtitle: 'Tekan tombol Tambah untuk membuat kategori.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final c = list[i];
                    return FadeSlideIn(
                      index: i,
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        radius: 18,
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: p.primarySoft,
                              child: Icon(CategoryIcons.forName(c.name), color: AppColors.primaryDeep),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                            PopupMenuButton<String>(
                              onSelected: (v) => v == 'edit' ? _showForm(existing: c) : _delete(c),
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text('Ubah nama')),
                                PopupMenuItem(value: 'delete', child: Text('Hapus')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog input nama kategori. Controller dimiliki State dialog ini sehingga
/// di-dispose dengan benar setelah dialog benar-benar hilang.
class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog({required this.title, required this.initialName});

  final String title;
  final String initialName;

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Menutup dialog dengan nama yang sudah dirapikan (kosong = batal).
  void _submit() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.palette.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(hintText: 'Nama kategori'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        TextButton(
          onPressed: _submit,
          child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
