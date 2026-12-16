import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/destination_model.dart';
import '../../models/destination_option.dart';
import '../../viewmodels/destination_viewmodel.dart';

// Tampilan form tambah/ubah destinasi.
// Form tambah (destination == null) dan ubah (destination terisi).
class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.destination});

  final DestinationModel? destination;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _descCtrl;
  String? _category;
  String? _location;

  bool get _isEdit => widget.destination != null;

  @override
  void initState() {
    super.initState();
    final d = widget.destination;
    _nameCtrl = TextEditingController(text: d?.name ?? '');
    _priceCtrl = TextEditingController(text: d == null ? '' : '${d.ticketPrice}');
    _descCtrl = TextEditingController(text: d?.description ?? '');
    _category = DestinationOptions.categories.contains(d?.category) ? d?.category : null;
    _location = DestinationOptions.locations.contains(d?.location) ? d?.location : null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final vm = context.read<DestinationViewModel>();

    if (!_formKey.currentState!.validate()) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Periksa kembali isian formulir')),
      );
      return;
    }

    final model = DestinationModel(
      id: widget.destination?.id,
      name: _nameCtrl.text,
      category: _category!,
      location: _location!,
      ticketPrice: int.parse(_priceCtrl.text.trim()),
      description: _descCtrl.text,
    );

    final ok = _isEdit ? await vm.updateDestination(model) : await vm.addDestination(model);
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(
        content: Text(_isEdit
            ? 'Destinasi berhasil diubah'
            : 'Destinasi berhasil ditambahkan'),
      ));
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(vm.actionError ?? 'Gagal menyimpan data')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DestinationViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Destinasi' : 'Tambah Destinasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('nameField'),
                controller: _nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nama destinasi', border: OutlineInputBorder()),
                validator: vm.validateName,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const Key('categoryField'),
                // ignore: deprecated_member_use
                value: _category,
                decoration: const InputDecoration(
                    labelText: 'Kategori', border: OutlineInputBorder()),
                items: DestinationOptions.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v),
                validator: vm.validateCategory,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const Key('locationField'),
                // ignore: deprecated_member_use
                value: _location,
                decoration: const InputDecoration(
                    labelText: 'Lokasi (kecamatan)', border: OutlineInputBorder()),
                items: DestinationOptions.locations
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) => setState(() => _location = v),
                validator: vm.validateLocation,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('priceField'),
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Harga tiket (Rp)', border: OutlineInputBorder()),
                validator: vm.validatePriceText,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('descriptionField'),
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                    labelText: 'Deskripsi', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('saveButton'),
                onPressed: vm.isSaving ? null : _submit,
                icon: const Icon(Icons.save),
                label: Text(vm.isSaving ? 'Menyimpan...' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
