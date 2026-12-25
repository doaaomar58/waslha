import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wasleh/core/theme/app_theme.dart';
import 'package:wasleh/features/admin/repository/admin_repository.dart';
import 'package:wasleh/features/admin/repository_impl/admin_repository_impl.dart';
import 'package:wasleh/features/auth/repository/auth_repository.dart';
import 'package:wasleh/features/auth/repository_impl/auth_repository_impl.dart';
import 'package:wasleh/features/driver/repository/driver_repository.dart';
import 'package:wasleh/features/driver/repository_impl/driver_repository_impl.dart';
import 'package:wasleh/features/orders/repository/order_repository.dart';
import 'package:wasleh/features/orders/repository_impl/order_repository_impl.dart';
import 'package:wasleh/features/payment/repository/payment_repository.dart';
import 'package:wasleh/features/payment/repository_impl/payment_repository_impl.dart';
import 'package:wasleh/features/tracking/repository/tracking_repository.dart';
import 'package:wasleh/features/tracking/repository_impl/tracking_repository_impl.dart';
import 'package:wasleh/features/warehouses/repository/warehouse_repository.dart';
import 'package:wasleh/features/warehouses/repository_impl/warehouse_repository_impl.dart';

void main() {
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => AuthRepositoryImpl()),
        RepositoryProvider<OrderRepository>(create: (_) => OrderRepositoryImpl()),
        RepositoryProvider<WarehouseRepository>(create: (_) => WarehouseRepositoryImpl()),
        RepositoryProvider<PaymentRepository>(create: (_) => PaymentRepositoryImpl()),
        RepositoryProvider<TrackingRepository>(create: (_) => TrackingRepositoryImpl()),
        RepositoryProvider<DriverRepository>(create: (_) => DriverRepositoryImpl()),
        RepositoryProvider<AdminRepository>(create: (_) => AdminRepositoryImpl()),
      ],
      child: const WaslehApp(),
    ),
  );
}

class WaslehApp extends StatelessWidget {
  const WaslehApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('ar'),
      supportedLocales:const [Locale('ar')],
      localizationsDelegates:const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const Scaffold(),
    );
  }
}



