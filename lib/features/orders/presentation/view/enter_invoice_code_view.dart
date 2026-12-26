import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/orders/data/order_model.dart';
 import 'package:waslha/features/orders/repository/order_repository.dart';

import 'invoice_details_view.dart';

class EnterInvoiceCodeView extends StatefulWidget {
  const EnterInvoiceCodeView({super.key});

  @override
  State<EnterInvoiceCodeView> createState() => _EnterInvoiceCodeViewState();
}

class _EnterInvoiceCodeViewState extends State<EnterInvoiceCodeView> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  bool _hasError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      setState(() => _hasError = true);
      return;
    }

    final fullCode = raw.toUpperCase().startsWith('TKA-')
        ? raw.toUpperCase()
        : 'TKA-${raw.toUpperCase()}';

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final orderRepo = context.read<OrderRepository>();
      final Order? order = await orderRepo.getOrderByCode(fullCode);

      if (!mounted) return;

      if (order == null) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
        return;
      }

      setState(() => _isLoading = false);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => InvoiceDetailsView(order: order),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [
              AppColors.orangeSoft.withValues(alpha: 0.6),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.line),
                        ),
                        child: const Icon(
                          Icons.chevron_left_rounded,
                          color: AppColors.ink,
                          size: 24,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'كود الفاتورة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 42),
                  ],
                ),
                const SizedBox(height: 36),
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: (_hasError ? AppColors.red : AppColors.orange)
                              .withValues(alpha: 0.12),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      _hasError
                          ? Icons.error_outline_rounded
                          : Icons.inventory_2_rounded,
                      size: 40,
                      color: _hasError ? AppColors.red : AppColors.orange,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _hasError ? 'تأكد من الكود' : 'أدخل كود فاتورتك',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _hasError
                      ? 'الكود المكتوب ما لقيناه ممكن في حرف غلط.'
                      : 'الكود وصلك على واتساب من البائع، وبعدو بتشوف تفاصيل طلبك.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Container(
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _hasError ? AppColors.red : AppColors.line,
                        width: _hasError ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            border: Border(
                              right: BorderSide(color: AppColors.line),
                            ),
                          ),
                          child: const Text(
                            'TKA-',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              color: AppColors.ink,
                            ),
                            decoration: const InputDecoration(
                              hintText: '4821',
                              hintStyle: TextStyle(
                                color: AppColors.line,
                                letterSpacing: 3,
                              ),
                              border: InputBorder.none,
                              contentPadding:
                              EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onChanged: (_) {
                              if (_hasError) {
                                setState(() => _hasError = false);
                              }
                            },
                            onSubmitted: (_) => _onSubmit(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_hasError)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.redSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.red,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'الكود غير صحيح أو منتهي. تأكد منه أو تواصل مع البائع.',
                            style: TextStyle(
                              color: AppColors.red,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const Text(
                    'اكتب الكود زي ما وصلك على واتساب',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                const Spacer(),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Text(
                      'متابعة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {},
                  child: const Text.rich(
                    TextSpan(
                      text: 'ما وصلك كود؟ ',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                      children: [
                        TextSpan(
                          text: 'تواصل مع البائع',
                          style: TextStyle(
                            color: AppColors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}