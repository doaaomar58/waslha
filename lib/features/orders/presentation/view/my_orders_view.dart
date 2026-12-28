import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/manager/get_orders_cubit/get_orders_cubit.dart';
import 'package:waslha/features/orders/presentation/view/manager/get_orders_cubit/get_orders_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class MyOrdersView extends StatelessWidget {
  final OrderRepository? orderRepository;
  final ValueChanged<Order>? onOrderTap;
  final VoidCallback? onAddInvoiceTap;

  const MyOrdersView({
    super.key,
    this.orderRepository,
    this.onOrderTap,
    this.onAddInvoiceTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = _MyOrdersBody(
      onOrderTap: onOrderTap,
      onAddInvoiceTap: onAddInvoiceTap,
    );

    if (orderRepository != null) {
      return BlocProvider(
        create: (_) => GetOrdersCubit(orderRepository!)..watchOrders(),
        child: content,
      );
    }

    return content;
  }
}

class _MyOrdersBody extends StatelessWidget {
  final ValueChanged<Order>? onOrderTap;
  final VoidCallback? onAddInvoiceTap;

  const _MyOrdersBody({
    this.onOrderTap,
    this.onAddInvoiceTap,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text(
              'طلباتي',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            actions: [
              if (onAddInvoiceTap != null)
                IconButton(
                  onPressed: onAddInvoiceTap,
                  tooltip: 'إضافة فاتورة',
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
            ],
          ),
          body: BlocBuilder<GetOrdersCubit, GetOrdersState>(
            builder: (context, state) {
              if (state is GetOrdersInitial || state is GetOrdersLoading) {
                return const _LoadingOrdersView();
              }

              if (state is GetOrdersFailure) {
                return _ErrorOrdersView(
                  message: state.message,
                  onRetry: () => context.read<GetOrdersCubit>().watchOrders(),
                );
              }

              if (state is GetOrdersSuccess) {
                if (state.orders.isEmpty) {
                  return _EmptyOrdersView(
                    onAddInvoiceTap: onAddInvoiceTap,
                    onRefresh: () =>
                        context.read<GetOrdersCubit>().watchOrders(),
                  );
                }

                final allOrders = state.filteredOrders;
                final activeOrders = allOrders
                    .where(
                      (o) =>
                  o.status != OrderStatus.delivered &&
                      o.status != OrderStatus.cancelled,
                )
                    .toList();
                final pastOrders = allOrders
                    .where(
                      (o) =>
                  o.status == OrderStatus.delivered ||
                      o.status == OrderStatus.cancelled,
                )
                    .toList();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: TextField(
                        onChanged: (value) =>
                            context.read<GetOrdersCubit>().searchOrders(value),
                        textInputAction: TextInputAction.search,
                        decoration: const InputDecoration(
                          hintText: 'ابحث برقم الفاتورة أو اسم الزبون...',
                          hintStyle: TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: AppColors.muted,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: TabBar(
                          indicator: BoxDecoration(
                            color: AppColors.orange,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          labelColor: Colors.white,
                          unselectedLabelColor: AppColors.muted,
                          labelStyle: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                          unselectedLabelStyle: const TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          tabs: [
                            Tab(text: 'الكل (${allOrders.length})'),
                            Tab(text: 'الحالية (${activeOrders.length})'),
                            Tab(text: 'السابقة (${pastOrders.length})'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _OrdersList(
                            orders: allOrders,
                            emptyTitle: 'لا توجد نتائج مطابقة',
                            emptySubtitle:
                            'جرّب البحث بكود فاتورة آخر أو تأكّد من الكود المدخل.',
                            onOrderTap: onOrderTap,
                          ),
                          _OrdersList(
                            orders: activeOrders,
                            emptyTitle: 'لا توجد طلبات حالية',
                            emptySubtitle:
                            'ما عندك طلبات قيد التجهيز أو التوصيل بالوقت الحالي.',
                            onOrderTap: onOrderTap,
                          ),
                          _OrdersList(
                            orders: pastOrders,
                            emptyTitle: 'لا توجد طلبات سابقة',
                            emptySubtitle:
                            'الطلبات المسلّمة أو الملغاة رح تظهر هون.',
                            onOrderTap: onOrderTap,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  final List<Order> orders;
  final String emptyTitle;
  final String emptySubtitle;
  final ValueChanged<Order>? onOrderTap;

  const _OrdersList({
    required this.orders,
    required this.emptyTitle,
    required this.emptySubtitle,
    this.onOrderTap,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: AppColors.orangeSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.orange,
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                emptyTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.muted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.orange,
      onRefresh: () async {
        context.read<GetOrdersCubit>().watchOrders();
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];
          return _OrderCard(
            order: order,
            onTap: onOrderTap == null ? null : () => onOrderTap!(order),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;

  const _OrderCard({
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusStyle = _statusStyle(order.status);
    final isUrgent = order.deliveryType == DeliveryType.urgent;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '#${order.code}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isUrgent
                          ? AppColors.orangeSoft
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isUrgent
                              ? Icons.bolt_rounded
                              : Icons.local_shipping_outlined,
                          size: 14,
                          color: isUrgent ? AppColors.orange : AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isUrgent ? 'مستعجل' : 'عادي',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                            isUrgent ? AppColors.orange : AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusStyle.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusStyle.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: statusStyle.foreground,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDate(order.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: AppColors.line),
              ),
              Row(
                children: [
                  const Text(
                    'قيمة الطلب',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatAmount(order.amount),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.orange,
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.muted,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  _StatusStyle _statusStyle(OrderStatus status) {
    switch (status) {
      case OrderStatus.awaitingPayment:
        return const _StatusStyle(
          label: 'بانتظار الدفع',
          background: AppColors.yellow,
          foreground: AppColors.yellowText,
        );
      case OrderStatus.preparing:
        return const _StatusStyle(
          label: 'قيد التجهيز',
          background: AppColors.orangeSoft,
          foreground: AppColors.orange,
        );
      case OrderStatus.delivering:
        return const _StatusStyle(
          label: 'قيد التوصيل',
          background: AppColors.orangeSoft,
          foreground: AppColors.orange,
        );
      case OrderStatus.delivered:
        return const _StatusStyle(
          label: 'تم التسليم',
          background: AppColors.greenSoft,
          foreground: AppColors.green,
        );
      case OrderStatus.cancelled:
        return const _StatusStyle(
          label: 'ملغي',
          background: AppColors.redSoft,
          foreground: AppColors.red,
        );
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$year/$month/$day - $hour:$minute';
  }

  String _formatAmount(int amount) {
    final isNegative = amount < 0;
    final str = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final reverseIndex = str.length - i;
      buffer.write(str[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    final formatted = isNegative ? '-${buffer.toString()}' : buffer.toString();
    return '$formatted ل.س';
  }
}

class _StatusStyle {
  final String label;
  final Color background;
  final Color foreground;

  const _StatusStyle({
    required this.label,
    required this.background,
    required this.foreground,
  });
}

class _EmptyOrdersView extends StatelessWidget {
  final VoidCallback? onAddInvoiceTap;
  final VoidCallback onRefresh;

  const _EmptyOrdersView({
    required this.onRefresh,
    this.onAddInvoiceTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.orangeSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  size: 40,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'لا توجد طلبات حالياً',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'ما عندك أي طلبات مسجّلة حتى الآن.\nأدخل كود فاتورتك لتتبع طلبك بكل سهولة.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.muted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              if (onAddInvoiceTap != null) ...[
                ElevatedButton.icon(
                  onPressed: onAddInvoiceTap,
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: const Text('إدخال كود الفاتورة'),
                ),
                const SizedBox(height: 10),
              ],
              TextButton.icon(
                onPressed: onRefresh,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.orange,
                ),
                label: const Text(
                  'تحديث الطلبات',
                  style: TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingOrdersView extends StatelessWidget {
  const _LoadingOrdersView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppColors.orange),
          SizedBox(height: 14),
          Text(
            'جاري تحميل طلباتك...',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorOrdersView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorOrdersView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.redSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.red,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}