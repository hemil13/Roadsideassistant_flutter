import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';

class UserMapScreen extends StatefulWidget {
  const UserMapScreen({super.key});

  @override
  State<UserMapScreen> createState() => _UserMapScreenState();
}

class _UserMapScreenState extends State<UserMapScreen> {
  GoogleMapController? _mapController;
  LatLng _position = const LatLng(23.0334687, 72.6315633);
  Set<Marker> _markers = {};
  bool _isLoading = true;
  String _title = 'Location';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadLocation();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _loadLocation();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadLocation() async {
    final userType = SessionService.getString(PrefConstants.userType);

    if (userType == 'User') {
      // User sees foreman location
      _title = 'Foreman Location';
      if (!await ConnectivityService.isConnected()) {
        setState(() => _isLoading = false);
        return;
      }

      final result = await ApiService.post(ApiConstants.getForemanLocation, {
        'driverId': SessionService.getString(PrefConstants.foremanId),
      });

      if (result != null && result['Status'] == 'True') {
        final response = result['response'] as List<dynamic>;
        if (response.isNotEmpty) {
          final data = response.last as Map<String, dynamic>;
          final lat = double.tryParse(data['latitude']?.toString() ?? '0') ?? 0;
          final lng =
              double.tryParse(data['longitude']?.toString() ?? '0') ?? 0;

          setState(() {
            _position = LatLng(lat, lng);
            _markers = {
              Marker(
                markerId: const MarkerId('foreman'),
                position: _position,
                infoWindow: const InfoWindow(title: 'Foreman Marker'),
              ),
            };
            _isLoading = false;
          });

          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: _position, zoom: 15),
            ),
          );
        }
      } else {
        setState(() => _isLoading = false);
      }
    } else {
      // Foreman sees customer location
      _title = 'Customer Location';
      final lat = double.tryParse(
              SessionService.getString(PrefConstants.userLatitude)) ??
          0;
      final lng = double.tryParse(
              SessionService.getString(PrefConstants.userLongitude)) ??
          0;

      setState(() {
        _position = LatLng(lat, lng);
        _markers = {
          Marker(
            markerId: const MarkerId('customer'),
            position: _position,
            infoWindow: const InfoWindow(title: 'Customer Location'),
          ),
        };
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _position,
                zoom: 15,
              ),
              markers: _markers,
              onMapCreated: (controller) {
                _mapController = controller;
              },
              minMaxZoomPreference: const MinMaxZoomPreference(10, 20),
            ),
    );
  }
}
