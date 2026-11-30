class OrderItemModel {
  final int id;
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final double subtotal;
  final String? productImageUrl;

  OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subtotal,
    this.productImageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      productId: json['product_id'] is int
          ? json['product_id']
          : int.parse(json['product_id'].toString()),
      productName: json['product_name']?.toString() ?? '',
      price: _toDouble(json['price']),
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.tryParse('${json['quantity']}') ?? 0,
      subtotal: _toDouble(json['subtotal']),
      productImageUrl: json['product_image_url']?.toString(),
    );
  }

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '0') ?? 0;
  }
}

class OrderModel {
  final int id;
  final String invoiceNo;
  final int userId;
  final double totalAmount;
  final String paymentMethod;
  final String status;
  final String? note;
  final String? createdAt;
  final String? customerName;
  final int itemCount;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.invoiceNo,
    required this.userId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    this.note,
    this.createdAt,
    this.customerName,
    this.itemCount = 0,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return OrderModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      invoiceNo: json['invoice_no']?.toString() ?? '',
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse('${json['user_id']}') ?? 0,
      totalAmount: OrderItemModel._toDouble(json['total_amount']),
      paymentMethod: json['payment_method']?.toString() ?? 'cash',
      status: json['status']?.toString() ?? 'pending',
      note: json['note']?.toString(),
      createdAt: json['created_at']?.toString(),
      customerName: json['customer_name']?.toString(),
      itemCount: json['item_count'] is int
          ? json['item_count']
          : int.tryParse('${json['item_count']}') ?? 0,
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map((e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
    );
  }

  String get statusLabel {
    switch (status) {
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return 'Menunggu diproses';
    }
  }

  String get paymentLabel => paymentMethod == 'cash' ? 'Bayar di tempat' : paymentMethod;
}
