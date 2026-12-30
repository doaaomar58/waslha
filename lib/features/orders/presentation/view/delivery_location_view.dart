import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/widgets/location_picker_map.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/manager/delivery_location_cubit/delivery_location_cubit.dart';
import 'package:waslha/features/orders/presentation/view/manager/delivery_location_cubit/delivery_location_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';
import 'package:waslha/features/payment/presentation/view/payment_view.dart';

class DeliveryLocationView extends StatefulWidget {
  final Order order;
  final DeliveryType deliveryType;
  final int totalAmount;

  const DeliveryLocationView({
    super.key,
    required this.order,
    required this.deliveryType,
    required this.totalAmount,
  });

  @override
  State<DeliveryLocationView> createState() => _DeliveryLocationViewState();
}

class _DeliveryLocationViewState extends State<DeliveryLocationView> {
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();
  LatLng _mapCenter = LatLng(33.5138, 36.2765);
  LatLng _selected = LatLng(33.5138, 36.2765);

  @override
  void dispose() {
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _openPayment() {
    final isUrgent = widget.deliveryType == DeliveryType.urgent;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentView(
          orderId: widget.order.id,
          amount: widget.totalAmount,
          orderPrice: widget.order.amount,
          isUrgent: isUrgent,
          address: _addressController.text,
          expectedDelivery: isUrgent ? 'خلال ساعتين' : 'خلال اليوم',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DeliveryLocationCubit(context.read<OrderRepository>()),
      child: BlocConsumer<DeliveryLocationCubit, DeliveryLocationState>(
        listener: (context, state) {
          if (state is DeliveryLocationFound) {
            setState(() {
              _mapCenter = LatLng(state.latitude, state.longitude);
              _selected = _mapCenter;
            });
          }
          if (state is DeliveryLocationFailure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
          if (state is DeliveryLocationSaved) {
            _openPayment();
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(child: _map(context)),
                  Flexible(child: _form(context, state)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _map(BuildContext context) {
    return Stack(
      children: [
        LocationPickerMap(
          key: ValueKey(_mapCenter),
          initialLocation: _mapCenter,
          onLocationChanged: (location) => _selected = location,
        ),
        Positioned(
          top: 12,
          right: 16,
          child: IconButton.filled(
            onPressed: () => Navigator.pop(context),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.ink,
            ),
            icon: Icon(Icons.arrow_back),
          ),
        ),
        Positioned(
          bottom: 12,
          left: 16,
            child: ElevatedButton.icon(
            onPressed: context.read<DeliveryLocationCubit>().findMyLocation,
            style: ElevatedButton.styleFrom(minimumSize: Size(0, 44)),
            icon: Icon(Icons.near_me_outlined, color: AppColors.orange),
            label: Text('موقعي الحالي'),
          ),
        ),
      ],
    );
  }

  Widget _form(BuildContext context, DeliveryLocationState state) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'موقع التوصيل',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          TextField(
            controller: _addressController,
            decoration: InputDecoration(
              labelText: 'العنوان التفصيلي',
              hintText: 'مثلاً: المالكي، شارع 6، بناء 12',
              prefixIcon: Icon(
                Icons.location_on_outlined,
                color: AppColors.orange,
              ),
            ),
          ),
          SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
              labelText: 'ملاحظة للسائق (اختياري)',
              hintText: 'مثلاً: الطابق الثالث',
              prefixIcon: Icon(Icons.chat_bubble_outline),
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: state is DeliveryLocationSaving
                  ? null
                  : () => context.read<DeliveryLocationCubit>().save(
                        orderId: widget.order.id,
                        deliveryType: widget.deliveryType,
                        address: _addressController.text,
                        note: _noteController.text,
                        latitude: _selected.latitude,
                        longitude: _selected.longitude,
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                shape: StadiumBorder(),
              ),
              child: Text('تأكيد الموقع'),
            ),
          ),
        ],
      ),
    );
  }
}