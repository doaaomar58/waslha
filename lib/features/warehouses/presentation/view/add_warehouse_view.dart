import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/warehouses/presentation/view/manager/warehouses_cubit/warehouses_cubit.dart';
import 'package:waslha/features/warehouses/presentation/view/manager/warehouses_cubit/warehouses_state.dart';

class AddWarehouseView extends StatefulWidget {
  AddWarehouseView({super.key});

  @override
  State<AddWarehouseView> createState() => _AddWarehouseViewState();
}

class _AddWarehouseViewState extends State<AddWarehouseView> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  LatLng _point = LatLng(33.5045, 36.2466);

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final isSaved = await context.read<WarehousesCubit>().create(
      _name.text,
      _address.text,
      _point.latitude,
      _point.longitude,
    );
    if (isSaved) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('إضافة مستودع')),
      body: BlocListener<WarehousesCubit, WarehousesState>(
        listener: (context, state) {
          if (state is WarehousesFailure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            SizedBox(
              height: 220,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: _point,
                  initialZoom: 14,
                  onTap: (_, point) => setState(() => _point = point),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.waslha',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _point,
                        child: Icon(
                          Icons.location_on,
                          size: 30,
                          color: AppColors.orange,
                        ),
                      ),
                    ],
                  ),
                  SimpleAttributionWidget(
                    source: Text('OpenStreetMap contributors'),
                  ),
                ],
              ),
            ),
            Text('اضغطي على الخريطة لتحديد المكان'),
            SizedBox(height: 16),
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: 'اسم المستودع',
                prefixIcon: Icon(Icons.warehouse_outlined),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _address,
              decoration: InputDecoration(
                labelText: 'العنوان',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _save,
              icon: Icon(Icons.check),
              label: Text('حفظ المستودع'),
            ),
          ],
        ),
      ),
    );
  }
}