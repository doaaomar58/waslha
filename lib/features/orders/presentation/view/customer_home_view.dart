import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/manager/get_orders_cubit/get_orders_cubit.dart';
import 'package:waslha/features/orders/presentation/view/manager/get_orders_cubit/get_orders_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class CustomerHomeView extends StatelessWidget {
  final OrderRepository orderRepository;
  final String customerName;
  final VoidCallback? onEnterInvoiceCodeTap;
  final VoidCallback? onTrackOrderTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onViewAllOrdersTap;
  final ValueChanged<Order>? onOrderTap;
  final ValueChanged<int>? onBottomNavTap;

  const CustomerHomeView({
    super.key,
    required this.orderRepository,
    this.customerName = 'ليلى',
    this.onEnterInvoiceCodeTap,
    this.onTrackOrderTap,
    this.onNotificationsTap,
    this.onViewAllOrdersTap,
    this.onOrderTap,
    this.onBottomNavTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetOrdersCubit(orderRepository)..watchOrders(),
      child: _CustomerHomeBody(
        customerName: customerName,
        onEnterInvoiceCodeTap: onEnterInvoiceCodeTap,
        onTrackOrderTap: onTrackOrderTap,
        onNotificationsTap: onNotificationsTap,
        onViewAllOrdersTap: onViewAllOrdersTap,
        onOrderTap: onOrderTap,
        onBottomNavTap: onBottomNavTap,
      ),
    );
  }
}

class _CustomerHomeBody extends StatelessWidget {
  final String customerName;
  final VoidCallback? onEnterInvoiceCodeTap;
  final VoidCallback? onTrackOrderTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onViewAllOrdersTap;
  final ValueChanged<Order>? onOrderTap;
  final ValueChanged<int>? onBottomNavTap;

  const _CustomerHomeBody({
    required this.customerName,
    this.onEnterInvoiceCodeTap,
    this.onTrackOrderTap,
    this.onNotificationsTap,
    this.onViewAllOrdersTap,
    this.onOrderTap,
    this.onBottomNavTap,
  });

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
              AppColors.orangeSoft.withValues(alpha: 0.55),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeaderSection(
                      customerName: customerName,
                      onNotificationsTap: onNotificationsTap,
                    ),
                    const SizedBox(height: 18),
                    _SearchBar(
                      onChanged: (value) =>
                          context.read<GetOrdersCubit>().searchOrders(value),
                    ),
                    const SizedBox(height: 18),
                    _QuickActionsRow(
                      onEnterInvoiceCodeTap: onEnterInvoiceCodeTap,
                      onTrackOrderTap: onTrackOrderTap,
                    ),
                    const SizedBox(height: 24),
                    BlocBuilder<GetOrdersCubit, GetOrdersState>(
                      builder: (context, state) {
                        if (state is GetOrdersLoading ||
                            state is GetOrdersInitial) {
                          return const _HomeLoadingSkeleton();
                        }

                        if (state is GetOrdersFailure) {
                          return _ErrorCard(
                            message: state.message,
                            onRetry: () =>
                                context.read<GetOrdersCubit>().watchOrders(),
                          );
                        }

                        if (state is GetOrdersSuccess) {
                          final currentOrder = state.currentOrder;
                          final recentOrders = state.recentOrders;

                          if (currentOrder == null && recentOrders.isEmpty) {
                            return _EmptyOrdersCard(
                              onEnterInvoiceCodeTap: onEnterInvoiceCodeTap,
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (currentOrder != null) ...[
                                const Text(
                                  'الطلب الحالي',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _CurrentOrderCard(
                                  order: currentOrder,
                                  onTap: () => onOrderTap?.call(currentOrder),
                                ),
                                const SizedBox(height: 24),
                              ],
                              if (recentOrders.isNotEmpty) ...[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'آخر الطلبات',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: onViewAllOrdersTap,
                                      child: const Text(
                                        'عرض الكل',
                                        style: TextStyle(
                                          color: AppColors.orange,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ...recentOrders
                                    .take(5)
                                    .map(
                                      (order) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: _RecentOrderTile(
                                          order: order,
                                          onTap: () => onOrderTap?.call(order),
                                        ),
                                      ),
                                    ),
                              ],
                            ],
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 20,
                child: _FloatingBottomNavBar(
                  currentIndex: 0,
                  onTabSelected: (index) => onBottomNavTap?.call(index),
                  onCenterActionTap: onEnterInvoiceCodeTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final String customerName;
  final VoidCallback? onNotificationsTap;

  const _HeaderSection({required this.customerName, this.onNotificationsTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppColors.orangeSoft,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.orange, width: 1.5),
          ),
          child: const Icon(
            Icons.person_rounded,
            color: AppColors.orange,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'أهلاً بيك',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              Text(
                customerName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onNotificationsTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.line),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.ink,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: const InputDecoration(
        hintText: 'ابحث برقم الطلب',
        hintStyle: TextStyle(color: AppColors.muted, fontSize: 14),
        prefixIcon: Icon(Icons.search_rounded, color: AppColors.muted),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  final VoidCallback? onEnterInvoiceCodeTap;
  final VoidCallback? onTrackOrderTap;

  const _QuickActionsRow({this.onEnterInvoiceCodeTap, this.onTrackOrderTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            title: 'أدخل كود\nالفاتورة',
            icon: Icons.vpn_key_rounded,
            iconBgColor: AppColors.orangeSoft,
            iconColor: AppColors.orange,
            onTap: onEnterInvoiceCodeTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            title: 'تتبع\nطلبك',
            icon: Icons.local_shipping_outlined,
            iconBgColor: AppColors.line,
            iconColor: AppColors.ink,
            onTap: onTrackOrderTap,
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentOrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;

  const _CurrentOrderCard({required this.order, this.onTap});

  @override
  Widget build(BuildContext context) {
    final activeStep = _statusToStep(order.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.code,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                _StatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${order.deliveryType == DeliveryType.urgent ? 'توصيل مستعجل' : 'توصيل عادي'} • ${_formatMoney(order.amount)} ل.س',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            _OrderProgressTracker(activeStep: activeStep),
                        const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset('assets/images/box.png', width: 90),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderProgressTracker extends StatelessWidget {
  final int activeStep;

  const _OrderProgressTracker({required this.activeStep});

  static const _steps = ['الدفع', 'التجهيز', 'التوصيل', 'التسليم'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_steps.length, (index) {
        final isCompleted = index <= activeStep;
        final isLast = index == _steps.length - 1;

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: isCompleted ? AppColors.orange : AppColors.line,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCompleted ? Icons.check_rounded : Icons.circle,
                      size: isCompleted ? 14 : 6,
                      color: isCompleted ? Colors.white : AppColors.muted,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        height: 2.5,
                        color: index < activeStep
                            ? AppColors.orange
                            : AppColors.line,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  _steps[index],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isCompleted ? FontWeight.w700 : FontWeight.w500,
                    color: isCompleted ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _RecentOrderTile extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;

  const _RecentOrderTile({required this.order, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.orangeSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.orange,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.code,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatMoney(order.amount)} ل.س',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            _StatusBadge(status: order.status),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bgColor, textColor) = switch (status) {
      OrderStatus.awaitingPayment => (
        'بانتظار الدفع',
        AppColors.yellow,
        AppColors.yellowText,
      ),
      OrderStatus.preparing => (
        'قيد التجهيز',
        AppColors.orangeSoft,
        AppColors.orange,
      ),
      OrderStatus.delivering => (
        'قيد التوصيل',
        AppColors.orangeSoft,
        AppColors.orange,
      ),
      OrderStatus.delivered => (
        'تم التسليم',
        AppColors.greenSoft,
        AppColors.green,
      ),
      OrderStatus.cancelled => ('ملغي', AppColors.redSoft, AppColors.red),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _HomeLoadingSkeleton extends StatelessWidget {
  const _HomeLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 150,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 76,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ],
    );
  }
}

class _EmptyOrdersCard extends StatelessWidget {
  final VoidCallback? onEnterInvoiceCodeTap;

  const _EmptyOrdersCard({this.onEnterInvoiceCodeTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 48,
            color: AppColors.muted,
          ),
          const SizedBox(height: 12),
          const Text(
            'ما في طلبات لسا',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'أول ما يوصلك كود فاتورة من البائع، دخله وبيظهر طلبك هون.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onEnterInvoiceCodeTap,
            child: const Text('أدخل كود الفاتورة'),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.redSoft),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.red,
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.ink, fontSize: 14),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}

class _FloatingBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onCenterActionTap;

  const _FloatingBottomNavBar({
    required this.currentIndex,
    required this.onTabSelected,
    this.onCenterActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.dark,
            borderRadius: BorderRadius.circular(34),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'الرئيسية',
                isActive: currentIndex == 0,
                onTap: () => onTabSelected(0),
              ),
              _NavItem(
                icon: Icons.inventory_2_outlined,
                label: 'طلباتي',
                isActive: currentIndex == 1,
                onTap: () => onTabSelected(1),
              ),
              const SizedBox(width: 56),
              _NavItem(
                icon: Icons.local_shipping_outlined,
                label: 'التتبع',
                isActive: currentIndex == 2,
                onTap: () => onTabSelected(2),
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                label: 'حسابي',
                isActive: currentIndex == 3,
                onTap: () => onTabSelected(3),
              ),
            ],
          ),
        ),
        Positioned(
          top: -16,
          child: GestureDetector(
            onTap: onCenterActionTap,
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: AppColors.orange,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.orange.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.vpn_key_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? Colors.white : AppColors.muted;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

int _statusToStep(OrderStatus status) {
  return switch (status) {
    OrderStatus.awaitingPayment => 0,
    OrderStatus.preparing => 1,
    OrderStatus.delivering => 2,
    OrderStatus.delivered => 3,
    OrderStatus.cancelled => 0,
  };
}

String _formatMoney(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(',');
    }
  }
  return buffer.toString();
}
