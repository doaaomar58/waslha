import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/manager/delivery_location_cubit/delivery_location_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class DeliveryLocationCubit extends Cubit<DeliveryLocationState> {
  final OrderRepository _orderRepository;

  DeliveryLocationCubit(this._orderRepository)
      : super(DeliveryLocationInitial());

  Future<void> findMyLocation() async {
    try {
      final (latitude, longitude) = await _orderRepository.getCurrentLocation();
      emit(DeliveryLocationFound(latitude, longitude));
    } catch (e) {
      emit(DeliveryLocationFailure('تعذر تحديد موقعك'));
    }
  }

  Future<void> save({
    required String orderId,
    required DeliveryType deliveryType,
    required String address,
    required String note,
    required double latitude,
    required double longitude,
  }) async {
    emit(DeliveryLocationSaving());
    try {
      await _orderRepository.saveDelivery(
        orderId: orderId,
        deliveryType: deliveryType,
        address: address,
        note: note,
        latitude: latitude,
        longitude: longitude,
      );
      emit(DeliveryLocationSaved());
    } catch (e) {
      emit(DeliveryLocationFailure('تعذر الحفظ، تأكد من كتابة العنوان'));
    }
  }
}