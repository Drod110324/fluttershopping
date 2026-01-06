import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';

enum PaymentMethod { bank, mastercard, cod }

class PaymentScreen extends StatefulWidget {
  final double total;
  final List<CartItem> items;
  final bool fromCart;
  const PaymentScreen({
    super.key,
    required this.total,
    required this.items,
    this.fromCart = true,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _voucherController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cardNameController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardExpiryController = TextEditingController();
  final TextEditingController _cardCvvController = TextEditingController();
  final GlobalKey<FormState> _customerFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _cardFormKey = GlobalKey<FormState>();

  PaymentMethod _selectedMethod = PaymentMethod.bank;
  double _discount = 0;

  double get _baseTotal => widget.total;
  List<CartItem> get _displayItems => widget.items;
  bool get _useCart => widget.fromCart;
  String? _bankOrderCode;

  @override
  void dispose() {
    _voucherController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    super.dispose();
  }

  void _applyVoucher() {
    final code = _voucherController.text.trim().toUpperCase();
    setState(() {
      if (code == 'SALE10') {
        _discount = 0.1;
        _showSnack('Áp dụng mã giảm 10% thành công', Colors.green);
      } else {
        _discount = 0;
        _showSnack('Mã giảm giá không hợp lệ', Colors.red);
      }
    });
  }

  void _showSnack(String msg, Color color) {
    final overlay = Overlay.of(context);

    final entry = OverlayEntry(
      builder: (ctx) {
        final top = MediaQuery.of(ctx).padding.top + 12;
        return Positioned(
          top: top,
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      msg,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
    });
  }

  double get _discountAmount => _baseTotal * _discount;
  double get _payable => _baseTotal - _discountAmount;

  void _ensureBankOrderCode() {
    if (_bankOrderCode != null) return;
    final rand = Random();
    final number = rand.nextInt(900000) + 100000; // 6 chữ số
    _bankOrderCode = 'DH$number';
  }

  void _submitPayment() {
    if (!_customerFormKey.currentState!.validate()) return;
    if (_selectedMethod == PaymentMethod.mastercard) {
      if (!_cardFormKey.currentState!.validate()) return;
    }
    final cart = context.read<CartProvider>();
    final methodLabel = switch (_selectedMethod) {
      PaymentMethod.bank => 'Chuyển khoản ngân hàng',
      PaymentMethod.mastercard => 'Thẻ Mastercard',
      PaymentMethod.cod => 'Thanh toán khi nhận',
    };
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    if (_useCart) {
      cart.addOrderFromCart(
        methodLabel,
        customerName: name,
        customerPhone: phone,
        customerAddress: address,
        orderId: _selectedMethod == PaymentMethod.bank ? _bankOrderCode : null,
      );
      cart.clear();
    } else {
      cart.addOrderDirect(
        items: _displayItems,
        total: _payable,
        paymentMethod: methodLabel,
        customerName: name,
        customerPhone: phone,
        customerAddress: address,
        orderId: _selectedMethod == PaymentMethod.bank ? _bankOrderCode : null,
      );
    }
    _showSnack(
      'Thanh toán thành công (${_selectedMethod.name.toUpperCase()})',
      Colors.blue,
    );
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedMethod == PaymentMethod.bank) {
      _ensureBankOrderCode();
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Thanh toán',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildItems(),
            const SizedBox(height: 12),
            _buildCustomerForm(),
            const SizedBox(height: 12),
            _buildTotalCard(),
            const SizedBox(height: 16),
            _buildVoucher(),
            const SizedBox(height: 16),
            _buildMethods(),
            const SizedBox(height: 16),
            if (_selectedMethod == PaymentMethod.mastercard) _buildCardForm(),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _submitPayment,
                child: const Text(
                  'Xác nhận thanh toán',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItems() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sản phẩm',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...widget.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.product.image,
                        height: 48,
                        width: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image_not_supported, size: 32),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'x${item.quantity}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${item.totalPrice.toStringAsFixed(0)} VNĐ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tóm tắt',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            _row('Tạm tính', '${widget.total.toStringAsFixed(0)} VNĐ'),
            _row('Giảm giá', '- ${_discountAmount.toStringAsFixed(0)} VNĐ'),
            const Divider(),
            _row('Thanh toán', '${_payable.toStringAsFixed(0)} VNĐ',
                isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerForm() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _customerFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thông tin khách hàng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Vui lòng nhập số điện thoại';
                  }
                  final cleaned = v.replaceAll(RegExp(r'\\s+'), '');
                  if (cleaned.length < 9) return 'Số điện thoại không hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Địa chỉ giao hàng',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Vui lòng nhập địa chỉ' : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoucher() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _voucherController,
                decoration: const InputDecoration(
                  labelText: 'Mã giảm giá',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _applyVoucher,
              child: const Text('Áp dụng'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethods() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Phương thức thanh toán',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _methodChip(PaymentMethod.bank, 'Chuyển khoản ngân hàng'),
                _methodChip(PaymentMethod.mastercard, 'Thẻ Mastercard'),
                _methodChip(PaymentMethod.cod, 'Thanh toán khi nhận'),
              ],
            ),
            if (_selectedMethod == PaymentMethod.bank) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5F3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.cyan, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin chuyển khoản',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Ngân hàng: Vietcombank - Chi nhánh TP.HCM',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Text(
                      'Số tài khoản: 0123456789',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Text(
                      'Chủ tài khoản: NGUYEN VAN A',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Nội dung: ${_bankOrderCode ?? ''}',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _methodChip(PaymentMethod method, String label) {
    final isActive = _selectedMethod == method;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedMethod = method;
          if (method == PaymentMethod.bank) {
            _ensureBankOrderCode();
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE8F5F3) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? Colors.cyan : Colors.grey.shade200,
            width: isActive ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildCardForm() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _cardFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thông tin thẻ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cardNameController,
                decoration: const InputDecoration(
                  labelText: 'Tên in trên thẻ',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nhập tên thẻ' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cardNumberController,
                decoration: const InputDecoration(
                  labelText: 'Số thẻ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (v == null || v.trim().length < 12) ? 'Số thẻ không hợp lệ' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cardExpiryController,
                      decoration: const InputDecoration(
                        labelText: 'MM/YY',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (v == null || !RegExp(r'^\\d{2}/\\d{2}\$').hasMatch(v.trim()))
                              ? 'Nhập MM/YY'
                              : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _cardCvvController,
                      decoration: const InputDecoration(
                        labelText: 'CVV',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      validator: (v) =>
                          (v == null || v.trim().length < 3) ? 'CVV không hợp lệ' : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: isBold ? Colors.red : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

