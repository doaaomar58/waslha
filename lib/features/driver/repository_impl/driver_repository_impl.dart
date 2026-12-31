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
import 'package:waslha/features/orders/repository/order_repository.dart';
import 'package:waslha/features/payment/data/payment_model.dart';
import 'package:waslha/features/tracking/data/driver_location.dart';

class DriverRepositoryImpl implements DriverRepository {
  DriverRepositoryImpl(this._orderRepository);

  final OrderRepository _orderRepository;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _driverName = '';
  String _driverPhone = '';
  String? _routeDriverId;
  List<Order> _route = [];
  Order? _offerOrder;
  final Set<String> _ignored = {};
  final Set<String> _checked = {};
  final Map<String, int> _received = {};
  final Map<String, int> _collected = {};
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
  StreamSubscription<List<Order>>? _routeSubscription;
  StreamSubscription<List<Order>>? _offerSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _cashSubscription;
  Timer? _offerTimer;
  Timer? _waitTimer;
  Timer? _locationTimer;
  int _secondsLeft = 0;

  @override
  Stream<DriverHome> watchHome(String driverId) async* {
    final user = await _firestore.collection('users').doc(driverId).get();
    _driverName = user.data()!['name'] as String;
    _driverPhone = user.data()!['phone'] as String? ?? '';
    await _saveAvailability(driverId, _snapshot().isAvailable);
    _listenToRoute(driverId);
    yield _snapshot();
    yield* _home.stream;
  }

  @override
  Stream<DriverRoute> watchDriverRoute(String driverId) async* {
    _listenToRoute(driverId);
    yield _routeSnapshot();
    yield* _driverRoute.stream;
  }

  @override
  Stream<DriverCollection> watchCollection(String driverId) async* {
    _listenToRoute(driverId);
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
    return _orderRepository.watchOrders();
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
    final order = _offerOrder;
    if (order == null) {
      return;
    }
    _stopOffers();
    try {
      await _orderRepository.claimOrder(order.id);
      _change(DriverStatus.busy);
    } catch (e) {
      _search();
      rethrow;
    }
  }

  @override
  Future<void> ignoreOffer(String driverId) async {
    final order = _offerOrder;
    if (order != null) {
      _ignored.add(order.id);
    }
    _stopOffers();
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
    for (final order in _pending) {
      await _orderRepository.updateStatus(order.id, OrderStatus.delivering);
    }
  }

  @override
  Future<void> confirmPickup(String orderId) async {
    _checked.add(orderId);
    _driverRoute.add(_routeSnapshot());
  }

  @override
  Future<void> confirmDelivery(String orderId) => _finish(orderId, 0);

  @override
  Future<void> confirmCashCollected(String orderId, int amount) async {
    await _collectPayment(orderId, amount);
    await _finish(orderId, amount);
  }

  @override
  Future<void> reportCashDifference(
    String orderId,
    int receivedAmount,
    String reason,
  ) async {
    final order = _route.firstWhere((order) => order.id == orderId);
    if (receivedAmount < 0 || receivedAmount >= _due(order)) {
      throw Exception('أدخلي مبلغاً أقل من المطلوب');
    }
    if (reason.isEmpty) {
      throw Exception('اختاري السبب');
    }
    await _collectPayment(orderId, receivedAmount);
    DriverMockServer.alerts.add(
      AdminAlert(
        orderCode: order.code,
        receivedAmount: receivedAmount,
        reason: reason,
      ),
    );
    _notify('أُرسل تنبيه للأدمن', '${order.code} · $reason');
    await _finish(orderId, receivedAmount);
  }

   @override
  Future<void> confirmNotDelivered(String orderId) async {
    await _orderRepository.updateStatus(orderId, OrderStatus.cancelled);
    _route.removeWhere((order) => order.id == orderId);
    _driverRoute.add(_routeSnapshot());
    _collection.add(_collectionSnapshot());
    if (_pending.isEmpty && _status == DriverStatus.busy) {
      _search();
    } else {
      _home.add(_snapshot());
    }
  }
  
  @override
  Future<void> handoverCash(String driverId) async {
    _notify('سلّم المبلغ للأدمن', 'بيتحدث رصيدك بعد تأكيد الأدمن');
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

  bool get _pickedUp =>
      _route.isNotEmpty &&
      _pending.every((order) => order.status == OrderStatus.delivering);

  int _cashInHand() =>
      _collected.values.fold<int>(0, (total, value) => total + value);

  int _due(Order order) {
    if (order.deliveryType == DeliveryType.urgent) {
      return order.amount * 3 ~/ 2;
    }
    return order.amount;
  }

  void _listenToRoute(String driverId) {
    if (_routeDriverId == driverId) {
      return;
    }
    _routeDriverId = driverId;
    _routeSubscription?.cancel();
    _cashSubscription?.cancel();
    _route = [];
    _ignored.clear();
    _checked.clear();
    _received.clear();
    _collected.clear();
    _notifications.clear();
    _receipt = null;
    _routeSubscription = _orderRepository.watchOrders().listen(
      _updateRoute,
      onError: (_) => _routeDriverId = null,
    );
    _cashSubscription = _firestore
        .collection('payments')
        .where('driverId', isEqualTo: driverId)
        .where('status', isEqualTo: PaymentStatus.collected.name)
        .snapshots()
        .listen(_updateCash, onError: (_) => _routeDriverId = null);
  }

  void _updateCash(QuerySnapshot<Map<String, dynamic>> snapshot) {
    _collected.clear();
    for (final document in snapshot.docs) {
      final amount = document.data()['collectedAmount'] as num;
      _collected[document.id] = amount.toInt();
    }
    _collection.add(_collectionSnapshot());
  }

  Future<void> _collectPayment(String orderId, int amount) async {
    try {
      await _firestore.collection('payments').doc(orderId).update({
        'status': PaymentStatus.collected.name,
        'driverId': _routeDriverId,
        'collectedAmount': amount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      throw Exception('تعذر تسجيل القبض، تأكد أن الزبون اختار الكاش');
    }
  }

  void _updateRoute(List<Order> orders) {
    _route = orders.where((order) {
      return order.status == OrderStatus.preparing ||
          order.status == OrderStatus.delivering ||
          _received.containsKey(order.id);
    }).toList();
    _route.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final isSearching =
        _status == DriverStatus.searching ||
        _status == DriverStatus.offer ||
        _status == DriverStatus.offerMissed;
    if (_pending.isNotEmpty && isSearching) {
      _stopOffers();
      _status = DriverStatus.busy;
    }

    _home.add(_snapshot());
    _driverRoute.add(_routeSnapshot());
    _collection.add(_collectionSnapshot());
  }

  Future<void> _saveAvailability(String driverId, bool available) async {
    await _firestore.collection('users').doc(driverId).update({
      'isAvailable': available,
    });
  }

  Future<void> _finish(String orderId, int received) async {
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
    await _orderRepository.updateStatus(orderId, OrderStatus.delivered);
    if (_pending.isEmpty && _status == DriverStatus.busy) {
      _search();
    }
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
           for (final order in _pending) {
        await _firestore.collection('orders').doc(order.id).update({
          'driverLatitude': position.latitude,
          'driverLongitude': position.longitude,
          'driverName': _driverName,
          'driverPhone': _driverPhone,
          'locationUpdatedAt': FieldValue.serverTimestamp(),
        });
      }
    } on LocationServiceDisabledException {
      _stopTimers();
      _change(DriverStatus.locationOff);
    } catch (_) {}
  }

  void _search() {
    _stopOffers();
    if (_pending.isNotEmpty) {
      _change(DriverStatus.busy);
      return;
    }
    _change(DriverStatus.searching);
    _offerSubscription = _orderRepository.watchAvailableOrders().listen(
      _showOffer,
    );
  }

  void _showOffer(List<Order> orders) {
    final available = orders.where((order) => !_ignored.contains(order.id));
    final shown = _offerOrder;
    if (shown != null) {
      if (available.any((order) => order.id == shown.id)) {
        return;
      }
      _offerTimer?.cancel();
      _offerOrder = null;
      _change(DriverStatus.searching);
    }
    if (available.isEmpty) {
      return;
    }
    _offerOrder = available.first;
    _secondsLeft = DriverMockData.offerSeconds;
    _change(DriverStatus.offer);
    _notify('طلب جديد', available.first.code);
    _offerTimer = Timer.periodic(Duration(seconds: 1), (_) {
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        ignoreOffer('');
      } else {
        _change(DriverStatus.offer);
      }
    });
  }

  void _stopOffers() {
    _offerSubscription?.cancel();
    _offerTimer?.cancel();
    _waitTimer?.cancel();
    _offerOrder = null;
  }

  void _stopTimers() {
    _stopOffers();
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
      offer: _status == DriverStatus.offer && _offerOrder != null
          ? _offer(_offerOrder!)
          : null,
      summary: _route.isNotEmpty ? _summary() : null,
    );
  }

  OrderOffer _offer(Order order) {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return OrderOffer(
      code: order.code,
      amount: _due(order),
      isUrgent: order.deliveryType == DeliveryType.urgent,
      from: DriverMockData.offerFrom,
      to: order.address ?? 'العنوان لم يحدد بعد',
      details: order.customerName,
      timeLeft: '$minutes:$seconds',
      progress: _secondsLeft / DriverMockData.offerSeconds,
    );
  }

  RouteSummary _summary() {
    final done = _received.length;
    final cash = _route.fold<int>(0, (total, o) => total + _due(o));
    return RouteSummary(
      title: 'استلام + ${_route.length} توصيلات',
      doneText: '$done من ${_route.length}',
      progress: done / _route.length,
      cashTotal: cash,
    );
  }

  DriverCollection _collectionSnapshot() {
    final collected = _route
        .where((order) => _received.containsKey(order.id))
        .length;
    return DriverCollection(
      cashInHand: _cashInHand(),
      summaryText: 'محصّل $collected من ${_route.length} توصيلات نقدية',
      remaining: _pending.fold<int>(0, (total, order) => total + _due(order)),
      canHandover: _cashInHand() > 0,
      reasons: DriverMockData.differenceReasons,
      receipt: _receipt,
      items: [
        for (final order in _route)
          CollectionItem(
            code: order.code,
            customerName: order.customerName,
            amount: _received[order.id] ?? _due(order),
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
            subtitle: '${order.customerName} · ${_address(order)}',
            isChecked: _checked.contains(order.id),
          ),
      ],
      checkedText:
          '${_pending.where((o) => _checked.contains(o.id)).length} من ${_pending.length}',
      canConfirm:
          _pending.isNotEmpty &&
          _pending.every((order) => _checked.contains(order.id)),
      isPickedUp: _pickedUp,
      current: _current(),
    );
  }

  String _address(Order order) => order.address ?? 'بدون عنوان';

  RouteStop _stop(int index, Order order) {
    return RouteStop(
      number: '${index + 1}',
      title: '${order.customerName} · ${_address(order)}',
      subtitle: order.code,
      badge: 'كاش ${MoneyFormatter.format(_due(order))}',
      phone: order.customerPhone,
      latitude: order.latitude ?? DriverMockData.warehouse.$1,
      longitude: order.longitude ?? DriverMockData.warehouse.$2,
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
    return CurrentDelivery(
      orderId: order.id,
      title: '${order.customerName} · ${order.code}',
      amount: _due(order),
      isPaid: false,
      actionLabel: 'وصلت · تحصيل ${MoneyFormatter.format(_due(order))}',
    );
  }
}
