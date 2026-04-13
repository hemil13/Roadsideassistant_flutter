
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';
import '../models/foreman_service_model.dart';

class ForemanServiceScreen extends StatefulWidget {
  const ForemanServiceScreen({super.key});

  @override
  State<ForemanServiceScreen> createState() => _ForemanServiceScreenState();
}

class _ForemanServiceScreenState extends State<ForemanServiceScreen> {
  List<ForemanServiceModel> _foremanList = [];
  bool _isLoading = true;
  double _currentLat = 0;
  double _currentLng = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      _currentLat = position.latitude;
      _currentLng = position.longitude;
    } catch (e) {
      // Use default location if GPS fails
    }

    if (!mounted) return;
    if (!await ConnectivityService.checkAndShowDialog(context)) {
      setState(() => _isLoading = false);
      return;
    }

    final result =
        await ApiService.post(ApiConstants.getForemanList, {});

    if (!mounted) return;

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      final type = SessionService.getString(PrefConstants.type);

      // Map incident type to charge key
      String chargeKey = 'other';
      final typeMap = {
        'Accident': 'accident',
        'Battery Jump Start': 'battery',
        'Clutch/Break problem': 'clutch',
        'Fuel Problem': 'fuel',
        'Lost/Locked Key': 'key',
        'Towing': 'towing',
        'Tyre Damage': 'tyre',
        'Other': 'other',
      };
      chargeKey = typeMap[type] ?? 'other';

      List<ForemanServiceModel> list = [];
      for (var item in response) {
        final foreman =
            ForemanServiceModel.fromJson(item as Map<String, dynamic>, chargeKey);

        // Geocode address to get lat/lng
        double driverLat = 0;
        double driverLng = 0;
        try {
          final addr =
              '${foreman.address},${foreman.area},${foreman.city},${foreman.state}';
          final locations = await locationFromAddress(addr);
          if (locations.isNotEmpty) {
            driverLat = locations.first.latitude;
            driverLng = locations.first.longitude;
          }
        } catch (e) {
          // Keep 0,0 if geocoding fails
        }

        // Calculate distance
        double distance = 0;
        if (_currentLat != 0 && driverLat != 0) {
          distance = Geolocator.distanceBetween(
                  _currentLat, _currentLng, driverLat, driverLng) /
              1000;
        }
        foreman.distance = distance.toStringAsFixed(2);
        list.add(foreman);
      }

      // Sort by distance ascending
      list.sort(
          (a, b) => double.parse(a.distance).compareTo(double.parse(b.distance)));

      setState(() {
        _foremanList = list;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      if (result != null) {
        _showToast(result['Message'] ?? 'No foreman found');
      }
    }
  }

  void _selectForeman(ForemanServiceModel foreman) {
    SessionService.setString(PrefConstants.serviceProviderId, foreman.id);
    SessionService.setString(PrefConstants.serviceCharge, foreman.charge);
    Navigator.pushNamed(context, '/maps');
  }

  void _showToast(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Foreman Lists'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _foremanList.isEmpty
              ? const Center(child: Text('No foreman available'))
              : ListView.builder(
                  itemCount: _foremanList.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, index) {
                    final foreman = _foremanList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF1565C0),
                          child:
                              Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          foreman.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${foreman.address}, ${foreman.area}, ${foreman.city}'),
                            Text(
                              'Charge: Rs.${foreman.charge}',
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        trailing: Text(
                          '${foreman.distance} km',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1565C0),
                          ),
                        ),
                        onTap: () => _selectForeman(foreman),
                      ),
                    );
                  },
                ),
    );
  }
}
