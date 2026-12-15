import 'package:flutter/foundation.dart'; // ChangeNotifier saja, TANPA widget/BuildContext.

import '../data/repositories/destination_repository.dart';
import '../models/destination_model.dart';
import '../models/destination_option.dart';

enum ViewState { initial, loading, success, empty, error }

/// ViewModel (Peran 2): state, logika bisnis, dan validasi.
class DestinationViewModel extends ChangeNotifier {
  DestinationViewModel(this._repository);

  final DestinationRepository _repository;

  ViewState _state = ViewState.initial;
  List<DestinationModel> _destinations = [];
  String? _errorMessage; // error saat memuat daftar (state error)
  String? _actionError; // error saat tambah/ubah/hapus/validasi
  Map<String, String> _validationErrors = {};
  bool _isSaving = false;

  ViewState get state => _state;
  List<DestinationModel> get destinations => List.unmodifiable(_destinations);
  String? get errorMessage => _errorMessage;
  String? get actionError => _actionError;
  Map<String, String> get validationErrors => Map.unmodifiable(_validationErrors);
  bool get isSaving => _isSaving;

  // ---- Ringkasan ----
  int get totalCount => _destinations.length;

  int get averagePrice {
    if (_destinations.isEmpty) return 0;
    final sum = _destinations.fold<int>(0, (a, d) => a + d.ticketPrice);
    return sum ~/ _destinations.length;
  }

  Map<String, int> get countByCategory {
    final result = <String, int>{};
    for (final d in _destinations) {
      result[d.category] = (result[d.category] ?? 0) + 1;
    }
    return result;
  }

  DestinationModel? findById(int id) {
    for (final d in _destinations) {
      if (d.id == id) return d;
    }
    return null;
  }

  // ---- Memuat data ----
  Future<void> loadDestinations() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _destinations = await _repository.getAll();
      _state = _destinations.isEmpty ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage = 'Gagal memuat data wisata: $e';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  // ---- Validasi (dipakai langsung oleh validator form) ----
  String? validateName(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Nama destinasi wajib diisi' : null;

  String? validateCategory(String? value) =>
      (value == null || !DestinationOptions.categories.contains(value))
          ? 'Pilih kategori wisata yang valid'
          : null;

  String? validateLocation(String? value) =>
      (value == null || !DestinationOptions.locations.contains(value))
          ? 'Pilih lokasi (kecamatan) yang valid'
          : null;

  String? validatePrice(int? value) =>
      (value == null || value < 0) ? 'Harga tiket tidak boleh negatif' : null;

  String? validatePriceText(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Harga tiket wajib diisi (isi 0 jika gratis)';
    final parsed = int.tryParse(text);
    if (parsed == null) return 'Harga tiket harus berupa angka';
    return validatePrice(parsed);
  }

  /// Mengembalikan map field -> pesan error. Kosong berarti valid.
  Map<String, String> validate(DestinationModel d) {
    final errors = <String, String>{};
    final checks = <String, String?>{
      'name': validateName(d.name),
      'category': validateCategory(d.category),
      'location': validateLocation(d.location),
      'ticketPrice': validatePrice(d.ticketPrice),
    };
    checks.forEach((key, message) {
      if (message != null) errors[key] = message;
    });
    return errors;
  }

  // ---- Aksi CRUD ----
  Future<bool> addDestination(DestinationModel destination) async {
    if (!_passesValidation(destination)) return false;
    final data = _normalize(destination);
    return _perform(() => _repository.add(data));
  }

  Future<bool> updateDestination(DestinationModel destination) async {
    if (destination.id == null) {
      _actionError = 'Data yang diubah tidak memiliki id';
      notifyListeners();
      return false;
    }
    if (!_passesValidation(destination)) return false;
    final data = _normalize(destination);
    return _perform(() => _repository.update(data));
  }

  Future<bool> deleteDestination(int id) => _perform(() => _repository.delete(id));

  // ---- Helper privat ----
  bool _passesValidation(DestinationModel d) {
    _validationErrors = validate(d);
    if (_validationErrors.isEmpty) {
      _actionError = null;
      return true;
    }
    _actionError = _validationErrors.values.first;
    notifyListeners();
    return false;
  }

  DestinationModel _normalize(DestinationModel d) {
    return DestinationModel(
      id: d.id,
      name: d.name.trim(),
      category: d.category,
      location: d.location,
      ticketPrice: d.ticketPrice,
      description: d.description.trim()
    );
  }

  Future<bool> _perform(Future<void> Function() action) async {
    _actionError = null;
    _isSaving = true;
    notifyListeners();
    try {
      await action();
      _destinations = await _repository.getAll();
      _state = _destinations.isEmpty ? ViewState.empty : ViewState.success;
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _actionError = 'Operasi gagal: $e';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }
}
