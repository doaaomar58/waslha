import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/tracking/presentation/view/manager/customer_location_cubit/customer_location_cubit.dart';
import 'package:waslha/features/tracking/presentation/view/manager/customer_location_cubit/customer_location_state.dart';

class CustomerLocationView extends StatelessWidget {
  final CustomerLocationCubit? cubit;
  final bool autoFetch;
  final void Function(double latitude, double longitude, String addressNote)?
  onLocationConfirmed;

  const CustomerLocationView({
    super.key,
    this.cubit,
    this.autoFetch = true,
    this.onLocationConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: _CustomerLocationBody(onLocationConfirmed: onLocationConfirmed),
      );
    }

    return BlocProvider(
      create: (_) {
        final controller = CustomerLocationCubit();
        if (autoFetch) {
          controller.fetchCurrentLocation();
        }
        return controller;
      },
      child: _CustomerLocationBody(onLocationConfirmed: onLocationConfirmed),
    );
  }
}

class _CustomerLocationBody extends StatefulWidget {
  final void Function(double latitude, double longitude, String addressNote)?
  onLocationConfirmed;

  const _CustomerLocationBody({required this.onLocationConfirmed});

  @override
  State<_CustomerLocationBody> createState() => _CustomerLocationBodyState();
}

class _CustomerLocationBodyState extends State<_CustomerLocationBody> {
  final MapController _mapController = MapController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _mapController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _moveMapSafely(LatLng point) {
    try {
      final zoom = _mapController.camera.zoom;
      _mapController.move(point, zoom);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تحديد موقع التوصيل'),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'تحديث موقعي',
              onPressed: () {
                context.read<CustomerLocationCubit>().fetchCurrentLocation();
              },
              icon: const Icon(Icons.my_location_rounded),
            ),
          ],
        ),
        body: BlocConsumer<CustomerLocationCubit, CustomerLocationState>(
          listener: (context, state) {
            if (state is CustomerLocationLoaded) {
              _moveMapSafely(LatLng(state.latitude, state.longitude));
            }
          },
          builder: (context, state) {
            if (state is CustomerLocationInitial ||
                state is CustomerLocationLoading) {
              return _LoadingLocationSection(primaryColor: primaryColor);
            }

            if (state is CustomerLocationDisabled) {
              return _LocationDisabledSection(primaryColor: primaryColor);
            }

            if (state is CustomerLocationPermissionDenied) {
              return _PermissionDeniedSection(
                isPermanentlyDenied: state.isPermanentlyDenied,
                primaryColor: primaryColor,
              );
            }

            if (state is CustomerLocationError) {
              return _ErrorLocationSection(
                message: state.message,
                primaryColor: primaryColor,
              );
            }

            final loaded = state as CustomerLocationLoaded;
            final point = LatLng(loaded.latitude, loaded.longitude);

            return Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: point,
                          initialZoom: 15.5,
                          onTap: (_, tappedPoint) {
                            context
                                .read<CustomerLocationCubit>()
                                .selectManualLocation(
                              tappedPoint.latitude,
                              tappedPoint.longitude,
                            );
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.waslha.app',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: point,
                                width: 52,
                                height: 52,
                                child: Icon(
                                  Icons.location_pin,
                                  size: 46,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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
                            color: Colors.white.withAlpha(240),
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
                              Icon(
                                Icons.touch_app_rounded,
                                size: 20,
                                color: primaryColor,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'اضغط على أي نقطة بالخريطة لتعديل موقع التوصيل',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: FloatingActionButton.small(
                          heroTag: 'customer_gps_recenter',
                          backgroundColor: Colors.white,
                          foregroundColor: primaryColor,
                          onPressed: () {
                            context
                                .read<CustomerLocationCubit>()
                                .fetchCurrentLocation();
                          },
                          child: const Icon(Icons.my_location_rounded),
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
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: primaryColor.withAlpha(25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                loaded.isManualSelection
                                    ? Icons.pin_drop_rounded
                                    : Icons.gps_fixed_rounded,
                                color: primaryColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loaded.isManualSelection
                                        ? 'موقع محدّد يدوياً على الخريطة'
                                        : 'تم تحديد موقعك عبر GPS',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${loaded.latitude.toStringAsFixed(5)}, ${loaded.longitude.toStringAsFixed(5)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _noteController,
                          onChanged: (value) {
                            context
                                .read<CustomerLocationCubit>()
                                .updateAddressNote(value);
                          },
                          decoration: InputDecoration(
                            hintText:
                            'تفاصيل إضافية للعنوان (الشارع، البناء، الطابق)...',
                            prefixIcon: const Icon(Icons.edit_location_alt),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            if (widget.onLocationConfirmed != null) {
                              widget.onLocationConfirmed!(
                                loaded.latitude,
                                loaded.longitude,
                                loaded.addressNote.trim(),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم تأكيد موقع التوصيل بنجاح'),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: const Text(
                            'تأكيد موقع التوصيل',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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

class _LoadingLocationSection extends StatelessWidget {
  final Color primaryColor;

  const _LoadingLocationSection({required this.primaryColor});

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
              'جاري تحديد موقعك الحالي...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'يرجى الانتظار لحظات حتى يتم التقاط إشارة الـ GPS',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationDisabledSection extends StatelessWidget {
  final Color primaryColor;

  const _LocationDisabledSection({required this.primaryColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: primaryColor.withAlpha(24),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_off_rounded,
                size: 48,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'الموقع مغلق',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'خدمة الموقع (GPS) غير مفعّلة على جهازك حالياً. يرجى تفعيل الموقع لنتمكن من تحديد عنوان التوصيل بدقة.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  context.read<CustomerLocationCubit>().openLocationSettings();
                },
                icon: const Icon(Icons.settings_rounded),
                label: const Text(
                  'تفعيل الموقع من الإعدادات',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.dark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  context.read<CustomerLocationCubit>().fetchCurrentLocation();
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(
                  'إعادة المحاولة',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                context.read<CustomerLocationCubit>().useDefaultMapLocation();
              },
              icon: const Icon(Icons.map_outlined),
              label: const Text('تحديد الموقع يدوياً على الخريطة'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionDeniedSection extends StatelessWidget {
  final bool isPermanentlyDenied;
  final Color primaryColor;

  const _PermissionDeniedSection({
    required this.isPermanentlyDenied,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.orange.withAlpha(28),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wrong_location_rounded,
                size: 48,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'مطلوب إذن الوصول للموقع',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isPermanentlyDenied
                  ? 'تم رفض إذن الموقع بشكل دائم. يرجى فتح إعدادات التطبيق وتفعيل صلاحية الموقع.'
                  : 'يحتاج التطبيق لإذن الوصول لموقعك لسهولة توصيل طلبك إلى المكان الصحيح.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  final cubit = context.read<CustomerLocationCubit>();
                  if (isPermanentlyDenied) {
                    cubit.openAppSettings();
                  } else {
                    cubit.fetchCurrentLocation();
                  }
                },
                icon: Icon(
                  isPermanentlyDenied
                      ? Icons.app_settings_alt_rounded
                      : Icons.location_on_rounded,
                ),
                label: Text(
                  isPermanentlyDenied ? 'فتح إعدادات التطبيق' : 'السماح بالموقع',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                context.read<CustomerLocationCubit>().useDefaultMapLocation();
              },
              icon: const Icon(Icons.map_outlined),
              label: const Text('تحديد الموقع يدوياً على الخريطة'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorLocationSection extends StatelessWidget {
  final String message;
  final Color primaryColor;

  const _ErrorLocationSection({
    required this.message,
    required this.primaryColor,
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
              ),
              onPressed: () {
                context.read<CustomerLocationCubit>().fetchCurrentLocation();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                context.read<CustomerLocationCubit>().useDefaultMapLocation();
              },
              child: const Text('تحديد الموقع يدوياً على الخريطة'),
            ),
          ],
        ),
      ),
    );
  }
}