import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

sealed class NewOrderState {}

final class NewOrderInitial extends NewOrderState {}

final class NewOrderLoading extends NewOrderState {}

final class NewOrderSuccess extends NewOrderState {
  final Order order;
  NewOrderSuccess(this.order);
}

final class NewOrderFailure extends NewOrderState {
  final String message;
  NewOrderFailure(this.message);
}

class NewOrderCubit extends Cubit<NewOrderState> {
  final OrderRepository _repository;

  NewOrderCubit(this._repository) : super(NewOrderInitial());

  Future<void> create(
      String name,
      String phone,
      String amount,
      bool isUrgent,
      ) async {
    emit(NewOrderLoading());
    try {
      emit(NewOrderSuccess(await _repository.createOrder(
        name: name,
        phone: phone,
        amount: amount,
        isUrgent: isUrgent,
      )));
    } catch (e) {
      emit(NewOrderFailure(e.toString()));
    }
  }
}