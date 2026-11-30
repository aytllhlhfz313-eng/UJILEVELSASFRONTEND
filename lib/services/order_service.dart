import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import '../models/order_model.dart';

class OrderService {
  final Dio _dio = ApiClient.instance.dio;

  Future<OrderModel> create({
    required List<({int productId, int quantity})> items,
    String? note,
  }) async {
    try {
      final res = await _dio.post(ApiConstants.orders, data: {
        'items': [
          for (final item in items)
            {'product_id': item.productId, 'quantity': item.quantity},
        ],
        'note': ?(note != null && note.trim().isNotEmpty ? note.trim() : null),
      });
      final data = res.data as Map<String, dynamic>;
      return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.handleError(e);
    }
  }

  Future<List<OrderModel>> getAll() async {
    try {
      final res = await _dio.get(ApiConstants.orders);
      final data = res.data as Map<String, dynamic>;
      final list = data['data'] as List;
      return list
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiClient.handleError(e);
    }
  }

  Future<OrderModel> getById(int id) async {
    try {
      final res = await _dio.get('${ApiConstants.orders}/$id');
      final data = res.data as Map<String, dynamic>;
      return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.handleError(e);
    }
  }

  Future<OrderModel> updateStatus(int id, String status) async {
    try {
      final res = await _dio.patch(
        '${ApiConstants.orders}/$id/status',
        data: {'status': status},
      );
      final data = res.data as Map<String, dynamic>;
      return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiClient.handleError(e);
    }
  }
}
