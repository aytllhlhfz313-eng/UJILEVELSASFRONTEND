import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import '../core/network/api_exception.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _service = OrderService();

  List<OrderModel> _items = [];
  OrderModel? _selected;
  bool _loading = false;
  bool _submitting = false;
  String? _error;

  List<OrderModel> get items => _items;
  OrderModel? get selected => _selected;
  bool get loading => _loading;
  bool get submitting => _submitting;
  String? get error => _error;

  Future<OrderModel?> checkout({
    required List<({int productId, int quantity})> items,
    String? note,
  }) async {
    _submitting = true;
    _error = null;
    notifyListeners();
    try {
      final order = await _service.create(items: items, note: note);
      _items = [order, ..._items];
      _selected = order;
      return order;
    } on ApiException catch (e) {
      _error = e.message;
      return null;
    } catch (e) {
      _error = 'Terjadi kesalahan';
      return null;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  Future<void> fetchAll() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _service.getAll();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Terjadi kesalahan';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> fetchById(int id) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _selected = await _service.getById(id);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Terjadi kesalahan';
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> updateStatus(int id, String status) async {
    try {
      final updated = await _service.updateStatus(id, status);
      final index = _items.indexWhere((o) => o.id == id);
      if (index != -1) _items[index] = updated;
      if (_selected?.id == id) _selected = updated;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Terjadi kesalahan';
      notifyListeners();
      return false;
    }
  }

  void clearSelected() {
    _selected = null;
    notifyListeners();
  }
}
