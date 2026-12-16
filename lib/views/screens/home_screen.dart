import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/destination_viewmodel.dart';
import '../widgets/destination_card.dart';
import '../widgets/state_view.dart';
import 'detail_screen.dart';
import 'form_screen.dart';

/// Tampilan utama (daftar destinasi).

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DestinationViewModel>().loadDestinations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DestinationViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Wisata Banyuwangi')),
      body: _buildBody(vm),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addButton'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildBody(DestinationViewModel vm) {
    switch (vm.state) {
      case ViewState.initial:
      case ViewState.loading:
        return const LoadingView();
      case ViewState.error:
        return ErrorView(
          message: vm.errorMessage ?? 'Terjadi kesalahan',
          onRetry: vm.loadDestinations,
        );
      case ViewState.empty:
        return const EmptyView();
      case ViewState.success:
        final items = vm.destinations;
        return RefreshIndicator(
          onRefresh: vm.loadDestinations,
          child: ListView.builder(
            key: const Key('destinationList'),
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: items.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    '${vm.totalCount} destinasi',
                    key: const Key('summaryText'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }
              final d = items[index - 1];
              return DestinationCard(
                key: Key('destination_${d.id}'),
                destination: d,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => DetailScreen(destinationId: d.id!)),
                ),
              );
            },
          ),
        );
    }
  }
}