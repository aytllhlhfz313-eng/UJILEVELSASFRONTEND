import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product_model.dart';

/// Keranjang belanja yang hidup selama aplikasi berjalan.
///
/// Sengaja tidak disimpan ke penyimpanan lokal: keranjang adalah pilihan sesi,
/// dan stok tetap diperiksa ulang oleh backend saat checkout.
class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  double get total => _items.fold(0.0, (sum, i) => sum + i.subtotal);

  int quantityOf(int productId) {
    for (final item in _items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  /// Menambah produk. Jumlah dibatasi oleh stok yang tersedia.
  bool add(ProductModel product, {int quantity = 1}) {
    if (product.stock <= 0) return false;

    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index == -1) {
      _items.add(
        CartItem(
          product: product,
          quantity: quantity.clamp(1, product.stock),
        ),
      );
    } else {
      final current = _items[index];
      final next = (current.quantity + quantity).clamp(1, product.stock);
      if (next == current.quantity) return false;
      _items[index] = current.copyWith(quantity: next);
    }
    notifyListeners();
    return true;
  }

  /// Mengubah jumlah satu baris. Nol atau kurang menghapus baris tersebut.
  void setQuantity(int productId, int quantity) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index == -1) return;
    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      final item = _items[index];
      _items[index] = item.copyWith(
        quantity: quantity.clamp(1, item.product.stock),
      );
    }
    notifyListeners();
  }

  void remove(int productId) {
    _items.removeWhere((i) => i.product.id == productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  /// Dipakai setelah checkout sukses untuk menyesuaikan sisa stok lokal.
  void syncStock(Map<int, int> stockByProductId) {
    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      final stock = stockByProductId[item.product.id];
      if (stock != null && item.quantity > stock) {
        _items[i] = item.copyWith(quantity: stock);
      }
    }
    _items.removeWhere((i) => i.quantity <= 0);
    notifyListeners();
  }
}
