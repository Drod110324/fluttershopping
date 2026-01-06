import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'order_detail_screen.dart';

class OrderStatusScreen extends StatelessWidget {
  final bool withScaffold;
  const OrderStatusScreen({super.key, this.withScaffold = true});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<CartProvider>().orders;

    Widget content;
    if (!auth.isAuthenticated) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 64, color: Colors.cyan),
              const SizedBox(height: 16),
              const Text(
                'Vui lòng đăng nhập để xem đơn hàng.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
                  child: const Text('Đăng nhập'),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (orders.isEmpty) {
      content = const Center(
        child: Text('Chưa có đơn hàng nào.'),
      );
    } else {
          content = ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 2,
            child: ListTile(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(order: order),
                  ),
                );
              },
              title: Text(
                order.id,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  Text('Trạng thái: ${order.status}'),
                  const SizedBox(height: 4),
                  Text(
                    'Ngày đặt: ${order.createdAt.toLocal()}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Phương thức: ${order.paymentMethod}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  if (order.customerName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Khách: ${order.customerName}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                  if (order.customerPhone.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'SĐT: ${order.customerPhone}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                  if (order.customerAddress.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Địa chỉ: ${order.customerAddress}',
                      style: const TextStyle(color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
              trailing: Text(
                '${order.total.toStringAsFixed(0)} VNĐ',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
            ),
          );
        },
      );
    }

    if (!withScaffold) return content;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trạng thái đơn hàng',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: content,
    );
  }
}

