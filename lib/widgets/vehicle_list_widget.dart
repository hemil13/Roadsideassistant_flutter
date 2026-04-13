import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';
import '../models/vehicle_model.dart';

class VehicleListWidget extends StatefulWidget {
  const VehicleListWidget({super.key});

  @override
  State<VehicleListWidget> createState() => _VehicleListWidgetState();
}

class _VehicleListWidgetState extends State<VehicleListWidget> {
  List<VehicleModel> _vehicles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    if (!await ConnectivityService.isConnected()) {
      if (mounted) {
        ConnectivityService.showNoInternetDialog(context);
      }
      setState(() => _isLoading = false);
      return;
    }

    final result = await ApiService.post(ApiConstants.getVehicle, {
      'userId': SessionService.getString(PrefConstants.id),
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _vehicles = response
            .map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } else if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? 'No vehicles found')),
      );
    }
  }

  void _addVehicle() {
    SessionService.setString(PrefConstants.addVehicleAddUpdate, 'Add');
    SessionService.setString(PrefConstants.addVehicleType, '');
    SessionService.setString(PrefConstants.addVehicleRegistrationNo, '');
    SessionService.setString(PrefConstants.addVehicleModel, '');
    SessionService.setString(PrefConstants.addVehicleModelSp, '');
    SessionService.setString(PrefConstants.addVehicleColour, '');
    SessionService.setString(PrefConstants.addVehicleYear, '');
    SessionService.setString(PrefConstants.addVehicleVin, '');
    Navigator.pushNamed(context, '/add_vehicle').then((_) => _loadVehicles());
  }

  void _editVehicle(VehicleModel vehicle) {
    SessionService.setString(PrefConstants.addVehicleAddUpdate, 'Update');
    SessionService.setString(PrefConstants.addVehicleId, vehicle.id);
    SessionService.setString(PrefConstants.addVehicleType, vehicle.type);
    SessionService.setString(PrefConstants.addVehicleRegistrationNo, vehicle.name);
    SessionService.setString(PrefConstants.addVehicleModel, vehicle.model);
    SessionService.setString(PrefConstants.addVehicleModelSp, vehicle.modelSP);
    SessionService.setString(PrefConstants.addVehicleColour, vehicle.color);
    SessionService.setString(PrefConstants.addVehicleYear, vehicle.year);
    SessionService.setString(PrefConstants.addVehicleVin, vehicle.vin);
    Navigator.pushNamed(context, '/add_vehicle').then((_) => _loadVehicles());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _vehicles.isEmpty
              ? const Center(child: Text('No vehicles added yet'))
              : ListView.builder(
                  itemCount: _vehicles.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, index) {
                    final v = _vehicles[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF1565C0),
                          child: Icon(
                            v.type == '2W'
                                ? Icons.two_wheeler
                                : v.type == '4W'
                                    ? Icons.directions_car
                                    : Icons.local_shipping,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          v.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Model: ${v.model}'),
                            Text('Sub Model: ${v.modelSP}'),
                            Text('Color: ${v.color} | Year: ${v.year}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit,
                              color: Color(0xFF1565C0)),
                          onPressed: () => _editVehicle(v),
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addVehicle,
        backgroundColor: const Color(0xFF1565C0),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
