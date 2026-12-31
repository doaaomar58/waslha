import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/tracking/presentation/view/manager/track_driver_cubit/track_driver_cubit.dart';
import 'package:waslha/features/tracking/presentation/view/manager/track_driver_cubit/track_driver_state.dart';
import 'package:waslha/features/tracking/presentation/view/widgets/road_route_map.dart';
import 'package:waslha/features/tracking/repository/tracking_repository.dart';

class TrackDriverView extends StatelessWidget {
  final String driverId;
  final String driverName;
  final String driverPhone;
  final String? orderCode;
  final double? customerLatitude;
  final double? customerLongitude;
  final TrackingRepository? repository;

  const TrackDriverView({
    super.key,
    this.driverId = 'driver_1',
    this.driverName = 'السائق',
    this.driverPhone = '+963900000000',
    this.orderCode,
    this.customerLatitude,
    this.customerLongitude,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      TrackDriverCubit(repository: repository)..startTracking(driverId),
      child: _TrackDriverBody(
        driverId: driverId,
        driverName: driverName,
        driverPhone: driverPhone,
        orderCode: orderCode,
        customerLatitude: customerLatitude,
        customerLongitude: customerLongitude,
      ),
    );
  }
}

class _TrackDriverBody extends StatelessWidget {
  final String driverId;
  final String driverName;
  final String driverPhone;
  final String? orderCode;
  final double? customerLatitude;
  final double? customerLongitude;

  const _TrackDriverBody({
    required this.driverId,
    required this.driverName,
    required this.driverPhone,
    required this.orderCode,
    required this.customerLatitude,
    required this.customerLongitude,
  });

  String _formatTime(DateTime time) {
    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');
    final seconds = time.second.toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} متر';
    }
    return '${(meters / 1000).toStringAsFixed(1)} كم';
  }

  String _normalizeWhatsAppNumber(String phone) {
    var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0') && digits.length == 10) {
      digits = '963${digits.substring(1)}';
    }
    return digits;
  }

  Future<void> _callDriver(BuildContext context) async {
    final cleanedPhone = driverPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanedPhone.isEmpty) {
      _showMessage(context, 'رقم هاتف السائق غير متوفر حالياً');
      return;
    }

    final uri = Uri(scheme: 'tel', path: cleanedPhone);
    try {
      final launched = await launchUrl(uri);
      if (!launched && context.mounted) {
        _showMessage(context, 'تعذّر فتح تطبيق الاتصال');
      }
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, 'تعذّر فتح تطبيق الاتصال');
      }
    }
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final whatsappNumber = _normalizeWhatsAppNumber(driverPhone);
    if (whatsappNumber.isEmpty) {
      _showMessage(context, 'رقم واتساب السائق غير متوفر حالياً');
      return;
    }

    final text = orderCode != null && orderCode!.trim().isNotEmpty
        ? 'مرحباً، أتواصل معك بخصوص الطلب رقم $orderCode في تطبيق وصلها.'
        : 'مرحباً، أتواصل معك بخصوص طلبي في تطبيق وصلها.';
    final uri = Uri.parse(
      'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(text)}',
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showMessage(context, 'تعذّر فتح واتساب');
      }
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, 'تعذّر فتح واتساب');
      }
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تتبع السائق'),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'تحديث الموقع',
              onPressed: () {
                context.read<TrackDriverCubit>().startTracking(driverId);
              },
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: BlocBuilder<TrackDriverCubit, TrackDriverState>(
          builder: (context, state) {
            if (state is TrackDriverInitial || state is TrackDriverLoading) {
              return _LoadingSection(primaryColor: primaryColor);
            }

            if (state is TrackDriverError) {
              return _ErrorSection(
                message: state.message,
                primaryColor: primaryColor,
                onRetry: () {
                  context.read<TrackDriverCubit>().startTracking(driverId);
                },
              );
            }

            final loaded = state as TrackDriverLoaded;
            final location = loaded.driverLocation;
            final driverPoint = LatLng(location.latitude, location.longitude);

            final markers = <Marker>[
              Marker(
                point: driverPoint,
                width: 52,
                height: 52,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(45),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.delivery_dining_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ];

            double? distanceMeters;
            if (customerLatitude != null && customerLongitude != null) {
              markers.add(
                Marker(
                  point: LatLng(customerLatitude!, customerLongitude!),
                  width: 48,
                  height: 48,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.dark,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(40),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.home_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              );

              distanceMeters = Geolocator.distanceBetween(
                location.latitude,
                location.longitude,
                customerLatitude!,
                customerLongitude!,
              );
            }

            return Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      RoadRouteMap(markers: markers),
                      Positioned(
                        top: 12,
                        left: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(242),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(20),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  distanceMeters != null
                                      ? 'السائق في طريقه إليك • المسافة ${_formatDistance(distanceMeters)}'
                                      : 'جاري تتبع موقع السائق مباشرة',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ),
                              Text(
                                _formatTime(location.updatedAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(18),
                        blurRadius: 14,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: primaryColor.withAlpha(25),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.person_rounded,
                                color: primaryColor,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    driverName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  if (orderCode != null &&
                                      orderCode!.trim().isNotEmpty) ...[
                                    Text(
                                      'طلب رقم $orderCode',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                  ],
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        driverPhone,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withAlpha(25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'في الطريق',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () => _callDriver(context),
                                icon: const Icon(Icons.call_rounded),
                                label: const Text(
                                  'اتصال',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF25D366),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () => _openWhatsApp(context),
                                icon: const Icon(Icons.chat_rounded),
                                label: const Text(
                                  'واتساب',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  final Color primaryColor;

  const _LoadingSection({required this.primaryColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: primaryColor),
            const SizedBox(height: 18),
            const Text(
              'جاري الاتصال بموقع السائق...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'لحظات وسيظهر موقع السائق المباشر على الخريطة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorSection extends StatelessWidget {
  final String message;
  final Color primaryColor;
  final VoidCallback onRetry;

  const _ErrorSection({
    required this.message,
    required this.primaryColor,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 54, color: primaryColor),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}