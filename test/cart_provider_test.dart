import 'package:flutter_test/flutter_test.dart';
import 'package:contre_store/models/product_model.dart';
import 'package:contre_store/providers/cart_provider.dart';

ProductModel _produk({int id = 1, double price = 3000, int stock = 5}) {
  return ProductModel(
    id: id,
    categoryId: 1,
    name: 'Produk $id',
    price: price,
    stock: stock,
  );
}

void main() {
  group('CartProvider', () {
    test('menambah produk membuat satu baris dengan jumlah 1', () {
      final cart = CartProvider();
      expect(cart.add(_produk()), isTrue);
      expect(cart.items.length, 1);
      expect(cart.itemCount, 1);
    });

    test('menambah produk yang sama menaikkan jumlah, bukan menambah baris', () {
      final cart = CartProvider();
      final p = _produk();
      cart.add(p);
      cart.add(p);
      expect(cart.items.length, 1);
      expect(cart.quantityOf(1), 2);
    });

    test('jumlah tidak melebihi stok yang tersedia', () {
      final cart = CartProvider();
      final p = _produk(stock: 3);
      expect(cart.add(p, quantity: 10), isTrue);
      expect(cart.quantityOf(1), 3);
      // Menambah lagi sudah di batas stok: ditolak.
      expect(cart.add(p), isFalse);
      expect(cart.quantityOf(1), 3);
    });

    test('produk tanpa stok tidak dapat dimasukkan ke keranjang', () {
      final cart = CartProvider();
      expect(cart.add(_produk(stock: 0)), isFalse);
      expect(cart.isEmpty, isTrue);
    });

    test('setQuantity 0 menghapus baris, dan total mengikuti jumlah', () {
      final cart = CartProvider();
      cart.add(_produk(id: 1, price: 3000));
      cart.add(_produk(id: 2, price: 2500));
      expect(cart.total, 5500);
      cart.setQuantity(1, 3);
      expect(cart.total, 11500);
      cart.setQuantity(2, 0);
      expect(cart.items.length, 1);
      expect(cart.total, 9000);
    });

    test('clear mengosongkan keranjang', () {
      final cart = CartProvider();
      cart.add(_produk());
      cart.clear();
      expect(cart.isEmpty, isTrue);
      expect(cart.total, 0);
    });

    test('syncStock menurunkan jumlah yang melebihi stok baru', () {
      final cart = CartProvider();
      cart.add(_produk(stock: 10), quantity: 5);
      cart.syncStock({1: 2});
      expect(cart.quantityOf(1), 2);
    });
  });
}
