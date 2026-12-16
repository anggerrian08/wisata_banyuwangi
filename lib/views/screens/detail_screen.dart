import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/destination_viewmodel.dart';
import 'form_screen.dart';

/// Tampilan detail destinasi.

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.destinationId});

  final int destinationId;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus destinasi?'),
        content: const Text('Data yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            key: const Key('confirmDeleteButton'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final vm = context.read<DestinationViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final ok = await vm.deleteDestination(destinationId);
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Destinasi berhasil dihapus')));
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(vm.actionError ?? 'Gagal menghapus data')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DestinationViewModel>();
    final d = vm.findById(destinationId);

    if (d == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Destinasi')),
        body: const Center(child: Text('Data tidak ditemukan')),
      );
    }

    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Destinasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(d.name,
                key: const Key('detailName'),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              Chip(label: Text(d.category)),
              Chip(avatar: const Icon(Icons.place, size: 16), label: Text(d.location)),
            ]),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.confirmation_number),
              title: const Text('Harga tiket'),
              subtitle: Text('Rp ${d.ticketPrice}'),
            ),
            const Divider(),
            Text('Deskripsi', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(d.description.isEmpty ? '-' : d.description),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('editButton'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => FormScreen(destination: d)),
                    ),
                    icon: const Icon(Icons.edit),
                    label: const Text('Ubah'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('deleteButton'),
                    style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.error),
                    onPressed: vm.isSaving ? null : () => _confirmDelete(context),
                    icon: const Icon(Icons.delete),
                    label: const Text('Hapus'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}