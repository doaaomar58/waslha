import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/admin/repository_impl/admin_repository_impl.dart';
import 'package:waslha/features/auth/repository_impl/auth_repository_impl.dart';
import 'package:waslha/features/orders/presentation/view/admin_orders_view.dart';
import 'package:waslha/features/orders/presentation/view/order_details_view.dart';
import 'package:waslha/firebase_options.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';
import 'package:waslha/features/driver/repository/driver_repository.dart';
import 'package:waslha/features/driver/repository_impl/driver_repository_impl.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';
import 'package:waslha/features/orders/repository_impl/order_repository_impl.dart';
import 'package:waslha/features/payment/repository/payment_repository.dart';
import 'package:waslha/features/payment/repository_impl/payment_repository_impl.dart';
import 'package:waslha/features/tracking/repository/tracking_repository.dart';
import 'package:waslha/features/tracking/repository_impl/tracking_repository_impl.dart';
import 'package:waslha/features/warehouses/repository/warehouse_repository.dart';
import 'package:waslha/features/warehouses/repository_impl/warehouse_repository_impl.dart';
import 'package:waslha/features/auth/presentation/view/onboarding_view.dart';
import 'package:waslha/features/tracking/repository/route_repository.dart';
import 'package:waslha/features/tracking/repository_impl/route_repository_impl.dart';

import 'features/admin/repository_impl/mock_admin_repository_impl.dart';
import 'features/orders/repository_impl/mock_order_repository_impl.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GoogleSignIn.instance.initialize();
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepositoryImpl(),
        ),
        RepositoryProvider<OrderRepository>(
          create: (_) => MockOrderRepositoryImpl(),
        ),
        RepositoryProvider<WarehouseRepository>(
          create: (_) => WarehouseRepositoryImpl(),
        ),
        RepositoryProvider<PaymentRepository>(
          create: (_) => PaymentRepositoryImpl(),
        ),
        RepositoryProvider<TrackingRepository>(
          create: (_) => TrackingRepositoryImpl(),
        ),
        RepositoryProvider<RouteRepository>(
          create: (_) => RouteRepositoryImpl(),
        ),
        RepositoryProvider<DriverRepository>(
          create: (context) => DriverRepositoryImpl(context.read<OrderRepository>()),          ),
        RepositoryProvider<AdminRepository>(
          create: (_) => MockAdminRepositoryImpl(),
        ),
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
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
       home: const OnboardingView(),

    );
  }
}
