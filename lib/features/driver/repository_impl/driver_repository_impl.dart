import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/features/driver/data/driver_collection.dart';
import 'package:waslha/features/driver/data/driver_home.dart';
import 'package:waslha/features/driver/repository_impl/driver_mock_data.dart';
import 'package:waslha/features/driver/repository_impl/driver_mock_server.dart';
import 'package:waslha/features/driver/data/driver_notification.dart';
import 'package:waslha/features/driver/data/driver_route.dart';
import 'package:waslha/features/driver/repository/driver_repository.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/tracking/data/driver_location.dart';

class DriverRepositoryImpl implements DriverRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _driverName = '';
  final List<Order> _route = List<Order>.of(DriverMockData.route);
  final Set<String> _checked = {};
  final Map<String, int> _received = {};
  final List<DriverNotification> _notifications = [];
  final StreamController<DriverHome> _home =
      StreamController<DriverHome>.broadcast();
  final StreamController<DriverRoute> _driverRoute =
      StreamController<DriverRoute>.broadcast();
  final StreamController<DriverCollection> _collection =
      StreamController<DriverCollection>.broadcast();
  final StreamController<List<DriverNotification>> _notificationsStream =
      StreamController<List<DriverNotification>>.broadcast();

  DriverStatus _status = DriverStatus.unavailable;
  DriverLocation? lastLocation;
  DeliveryReceipt? _receipt;
  Timer? _offerTimer;
  Timer? _waitTimer;
  Timer? _locationTimer;
  int _secondsLeft = 0;
  int _handed = 0;
  bool _hasRoute = false;
  bool _pickedUp = false;

  @override
  Stream<DriverHome> watchHome(String driverId) async* {
    final user = await _firestore.collection('users').doc(driverId).get();
    _driverName = user.data()!['name'] as String;
    await _saveAvailability(driverId, _snapshot().isAvailable);
    yield _snapshot();
    yield* _home.stream;
  }

  @override
  Stream<DriverRoute> watchDriverRoute(String driverId) async* {
    yield _routeSnapshot();
    yield* _driverRoute.stream;
  }

  @override
  Stream<DriverCollection> watchCollection(String driverId) async* {
    yield _collectionSnapshot();
    yield* _collection.stream;
  }

  @override
  Stream<List<DriverNotification>> watchNotifications(String driverId) async* {
    yield List.of(_notifications);
    yield* _notificationsStream.stream;
  }

  @override
  Stream<List<Order>> watchRoute(String driverId) {
    return Stream.value(List<Order>.of(_route));
  }

  @override
  Future<void> setAvailable(String driverId, bool available) async {
    _stopTimers();
    if (!available) {
      _change(DriverStatus.unavailable);
      await _saveAvailability(driverId, false);
      return;
    }
    if (!await _canUseLocation()) {
      _change(DriverStatus.locationOff);
      await _saveAvailability(driverId, false);
      return;
    }
    await _saveAvailability(driverId, true);
    _search();
    _locationTimer = Timer.periodic(
      Duration(seconds: 15),
      (_) => _sendLocation(driverId),
    );
    unawaited(_sendLocation(driverId));
  }

  @override
  Future<void> acceptOffer(String driverId) async {
    _offerTimer?.cancel();
    _route.add(DriverMockData.offer);
    _pickedUp = false;
    _change(DriverStatus.busy);
    _driverRoute.add(_routeSnapshot());
    _collection.add(_collectionSnapshot());
  }

  @override
  Future<void> ignoreOffer(String driverId) async {
    _offerTimer?.cancel();
    _change(DriverStatus.offerMissed);
    _waitTimer = Timer(Duration(seconds: 4), _search);
  }

  @override
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  @override
  Future<void> toggleParcel(String orderId) async {
    if (!_checked.remove(orderId)) {
      _checked.add(orderId);
    }
    _driverRoute.add(_routeSnapshot());
  }

  @override
  Future<void> confirmWarehousePickup(String driverId) async {
    if (_pending.any((order) => !_checked.contains(order.id))) {
      throw Exception('علّمي كل الطرود أولاً');
    }
    _pickedUp = true;
    _driverRoute.add(_routeSnapshot());
  }

  @override
  Future<void> confirmPickup(String orderId) async {
    _checked.add(orderId);
    _driverRoute.add(_routeSnapshot());
  }

  @override
  Future<void> confirmDelivery(String orderId) async => _finish(orderId, 0);

  @override
  Future<void> confirmCashCollected(String orderId, int amount) async =>
      _finish(orderId, amount);

  @override
  Future<void> reportCashDifference(
    String orderId,
    int receivedAmount,
    String reason,
  ) async {
    final order = _route.firstWhere((order) => order.id == orderId);
    if (receivedAmount < 0 || receivedAmount >= order.amount) {
      throw Exception('أدخلي مبلغاً أقل من المطلوب');
    }
    if (reason.isEmpty) {
      throw Exception('اختاري السبب');
    }
    DriverMockServer.alerts.add(
      AdminAlert(
        orderCode: order.code,
        receivedAmount: receivedAmount,
        reason: reason,
      ),
    );
    _notify('أُرسل تنبيه للأدمن', '${order.code} · $reason');
    _finish(orderId, receivedAmount);
  }

  @override
  Future<void> handoverCash(String driverId) async {
    _handed += _cashInHand();
    _collection.add(_collectionSnapshot());
  }

  @override
  Future<void> callCustomer(String phone) =>
      _open(Uri(scheme: 'tel', path: phone));

  @override
  Future<void> openWhatsapp(String phone) =>
      _open(Uri.parse('https://wa.me/${phone.replaceAll('+', '')}'));

  @override
  Future<void> navigateTo(double latitude, double longitude) => _open(
    Uri.parse(
      'https://www.openstreetmap.org/directions?to=$latitude%2C$longitude',
    ),
  );

  @override
  Future<void> navigateToCurrent(String driverId) async {
    final current = _routeSnapshot().stops.where(
      (stop) => stop.state == StopState.current,
    );
    if (current.isEmpty) {
      throw Exception('لا توجد محطة حالية');
    }
    await navigateTo(current.first.latitude, current.first.longitude);
  }

  List<Order> get _pending =>
      _route.where((order) => !_received.containsKey(order.id)).toList();

  List<Order> get _cashOrders => _route
      .where((order) => !DriverMockData.paidOrderIds.contains(order.id))
      .toList();

  int _cashInHand() =>
      _received.values.fold<int>(0, (total, value) => total + value) - _handed;

  Future<void> _saveAvailability(String driverId, bool available) async {
    await _firestore.collection('users').doc(driverId).update({
      'isAvailable': available,
    });
  }

  void _finish(String orderId, int received) {
    if (_received.containsKey(orderId)) {
      return;
    }
    _received[orderId] = received;
    final order = _route.firstWhere((order) => order.id == orderId);
    final now = DateTime.now();
    _receipt = DeliveryReceipt(
      code: order.code,
      amount: received,
      time: '${now.hour}:${now.minute.toString().padLeft(2, '0')}',
      remainingText: 'باقي لك ${_pending.length} توصيلات',
    );
    _home.add(_snapshot());
    _driverRoute.add(_routeSnapshot());
    _collection.add(_collectionSnapshot());
  }

  void _notify(String title, String body) {
    final now = DateTime.now();
    _notifications.insert(
      0,
      DriverNotification(
        title: title,
        body: body,
        time: '${now.hour}:${now.minute.toString().padLeft(2, '0')}',
      ),
    );
    _notificationsStream.add(List.of(_notifications));
  }

  Future<void> _open(Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('تعذر فتح الرابط');
    }
  }

  Future<bool> _canUseLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return false;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<void> _sendLocation(String driverId) async {
    try {
      final position = await Geolocator.getCurrentPosition();
      lastLocation = DriverLocation(
        driverId: driverId,
        latitude: position.latitude,
        longitude: position.longitude,
        updatedAt: DateTime.now(),
      );
      DriverMockServer.locations.add(lastLocation!);
    } on LocationServiceDisabledException {
      _stopTimers();
      _change(DriverStatus.locationOff);
    } catch (_) {}
  }

  void _search() {
    _change(DriverStatus.searching);
    _waitTimer = Timer(Duration(seconds: 3), _showOffer);
  }

  void _showOffer() {
    _hasRoute = true;
    if (_route.any((order) => order.id == DriverMockData.offer.id)) {
      _change(DriverStatus.busy);
      return;
    }
    _secondsLeft = DriverMockData.offerSeconds;
    _change(DriverStatus.offer);
    _notify('طلب جديد', DriverMockData.offer.code);
    _offerTimer = Timer.periodic(Duration(seconds: 1), (_) {
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        ignoreOffer('');
      } else {
        _change(DriverStatus.offer);
      }
    });
  }

  void _stopTimers() {
    _offerTimer?.cancel();
    _waitTimer?.cancel();
    _locationTimer?.cancel();
  }

  void _change(DriverStatus status) {
    _status = status;
    _home.add(_snapshot());
  }

  DriverHome _snapshot() {
    return DriverHome(
      driverName: _driverName,
      status: _status,
      isAvailable:
          _status != DriverStatus.unavailable &&
          _status != DriverStatus.locationOff,
      offer: _status == DriverStatus.offer ? _offer() : null,
      summary: _hasRoute ? _summary() : null,
    );
  }

  OrderOffer _offer() {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return OrderOffer(
      code: DriverMockData.offer.code,
      amount: DriverMockData.offer.amount,
      isUrgent: DriverMockData.offer.deliveryType == DeliveryType.urgent,
      from: DriverMockData.offerFrom,
      to: DriverMockData.offerTo,
      details: DriverMockData.offerDetails,
      timeLeft: '$minutes:$seconds',
      progress: _secondsLeft / DriverMockData.offerSeconds,
    );
  }

  RouteSummary _summary() {
    final done = _received.length;
    final cash = _cashOrders.fold<int>(0, (total, o) => total + o.amount);
    return RouteSummary(
      title: 'استلام + ${_route.length} توصيلات',
      doneText: '$done من ${_route.length}',
      progress: done / _route.length,
      cashTotal: cash,
    );
  }

  DriverCollection _collectionSnapshot() {
    final collected = _cashOrders
        .where((order) => _received.containsKey(order.id))
        .length;
    return DriverCollection(
      cashInHand: _cashInHand(),
      summaryText: 'محصّل $collected من ${_cashOrders.length} توصيلات نقدية',
      remaining: _pending
          .where((order) => !DriverMockData.paidOrderIds.contains(order.id))
          .fold<int>(0, (total, order) => total + order.amount),
      canHandover: _cashInHand() > 0,
      reasons: DriverMockData.differenceReasons,
      receipt: _receipt,
      items: [
        for (final order in _cashOrders)
          CollectionItem(
            code: order.code,
            customerName: order.customerName,
            amount: _received[order.id] ?? order.amount,
            isCollected: _received.containsKey(order.id),
          ),
      ],
    );
  }

  DriverRoute _routeSnapshot() {
    return DriverRoute(
      warehouseName: DriverMockData.warehouseName,
      stops: [
        RouteStop(
          number: '',
          title: 'استلام من ${DriverMockData.warehouseName}',
          subtitle: '${_route.length} طرود',
          badge: '',
          phone: '',
          latitude: DriverMockData.warehouse.$1,
          longitude: DriverMockData.warehouse.$2,
          state: _pickedUp ? StopState.done : StopState.current,
        ),
        for (final (index, order) in _route.indexed) _stop(index, order),
      ],
      parcels: [
        for (final order in _pending)
          Parcel(
            orderId: order.id,
            code: order.code,
            subtitle:
                '${order.customerName} · ${DriverMockData.places[order.id]!.$1}',
            isChecked: _checked.contains(order.id),
          ),
      ],
      checkedText:
          '${_pending.where((o) => _checked.contains(o.id)).length} من ${_pending.length}',
      canConfirm: _pending.every((order) => _checked.contains(order.id)),
      isPickedUp: _pickedUp,
      current: _current(),
    );
  }

  RouteStop _stop(int index, Order order) {
    final place = DriverMockData.places[order.id]!;
    final isPaid = DriverMockData.paidOrderIds.contains(order.id);
    return RouteStop(
      number: '${index + 1}',
      title: '${order.customerName} · ${place.$1}',
      subtitle: order.code,
      badge: isPaid ? 'مدفوع' : 'كاش ${MoneyFormatter.format(order.amount)}',
      phone: order.customerPhone,
      latitude: place.$2,
      longitude: place.$3,
      state: _received.containsKey(order.id)
          ? StopState.done
          : _pickedUp && order.id == _pending.first.id
          ? StopState.current
          : StopState.pending,
    );
  }

  CurrentDelivery? _current() {
    if (!_pickedUp || _pending.isEmpty) {
      return null;
    }
    final order = _pending.first;
    final isPaid = DriverMockData.paidOrderIds.contains(order.id);
    return CurrentDelivery(
      orderId: order.id,
      title: '${order.customerName} · ${order.code}',
      amount: order.amount,
      isPaid: isPaid,
      actionLabel: isPaid
          ? 'وصلت · تأكيد التسليم'
          : 'وصلت · تحصيل ${MoneyFormatter.format(order.amount)}',
    );
  }
}