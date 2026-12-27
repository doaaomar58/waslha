import 'package:waslha/features/orders/data/order_model.dart';

abstract class GetOrderByCodeState {}

class GetOrderByCodeInitial extends GetOrderByCodeState {}

class GetOrderByCodeLoading extends GetOrderByCodeState {}

class GetOrderByCodeSuccess extends GetOrderByCodeState {
  final Order order;

  GetOrderByCodeSuccess(this.order);
}

class GetOrderByCodeError extends GetOrderByCodeState {
  final String message;

  GetOrderByCodeError(this.message);
}