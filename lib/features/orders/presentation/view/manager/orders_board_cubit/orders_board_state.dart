import 'package:waslha/features/orders/data/orders_board.dart';

sealed class OrdersBoardState {}

final class OrdersBoardLoading extends OrdersBoardState {}

final class OrdersBoardSuccess extends OrdersBoardState {
  final OrdersBoard board;
  OrdersBoardSuccess(this.board);
}

final class OrdersBoardFailure extends OrdersBoardState {
  final String message;
  OrdersBoardFailure(this.message);
}