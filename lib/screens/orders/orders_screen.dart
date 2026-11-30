import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';

class OrdersScreen extends StatefulWidget {
  final bool embedded;
  const OrdersScreen({super.key, this.embedded = false});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchAll();
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return AppTheme.success;
      case 'cancelled':
        return AppTheme.error;
      default:
        return AppTheme.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final op = context.watch<OrderProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    final body = op.loading
          ? const LoadingWidget()
          : op.error != null && op.items.isEmpty
          ? ErrorState(message: op.error!, onRetry: () => op.fetchAll())
          : op.items.isEmpty
          ? const EmptyState(
              message: 'Belum ada pesanan',
              subtitle: 'Pesanan yang Anda buat akan tampil di sini.',
              icon: Icons.receipt_long_outlined,
            )
          : RefreshIndicator(
              onRefresh: () => op.fetchAll(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: op.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) {
                  final order = op.items[i];
                  return Card(
                    child: InkWell(
                      onTap: () => Navigator.pushNamed(
                        ctx,
                        AppRoutes.orderDetail,
                        arguments: order.id,
                      ),
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    order.invoiceNo,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(order.status)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    order.statusLabel,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _statusColor(order.status),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${formatTanggal(order.createdAt)} · ${order.itemCount} barang'
                              '${isAdmin && order.customerName != null ? ' · ${order.customerName}' : ''}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Spacer(),
                                Text(
                                  formatRupiah(order.totalAmount),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );

    if (widget.embedded) return Scaffold(body: SafeArea(child: body));

    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Semua Pesanan' : 'Pesanan Saya'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => op.fetchAll(),
          ),
        ],
      ),
      body: body,
    );
  }
}
