import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';
import '../constants/app_constants.dart';
import '../models/map_vehicle_model.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  GoogleMapController? _mapController;
  late Razorpay _razorpay;
  LatLng _currentPosition = const LatLng(23.0334687, 72.6315633);
  String _address = '';
  String _selectedVehicleType = '';
  final _regNoController = TextEditingController();
  final _modelController = TextEditingController();
  final _otherController = TextEditingController();
  List<MapVehicleModel> _vehicles = [];
  bool _showDetails = false;
  bool _isSubmitting = false;
  int _selectedVehicleIndex = -1;
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _getCurrentLocation();
    _loadVehicles();
  }

  @override
  void dispose() {
    _razorpay.clear();
    _regNoController.dispose();
    _modelController.dispose();
    _otherController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      final latLng = LatLng(position.latitude, position.longitude);

      // Reverse geocode
      try {
        final placemarks = await placemarkFromCoordinates(
            position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          _address =
              '${p.street}, ${p.subLocality}, ${p.locality}, ${p.administrativeArea} ${p.postalCode}, ${p.country}';
        }
      } catch (e) {
        _address = '${position.latitude}, ${position.longitude}';
      }

      setState(() {
        _currentPosition = latLng;
        _markers = {
          Marker(
            markerId: const MarkerId('current'),
            position: latLng,
            infoWindow: const InfoWindow(title: 'Current Position'),
            draggable: true,
            onDragEnd: (newPosition) {
              setState(() => _currentPosition = newPosition);
              _updateAddress(newPosition);
            },
          ),
        };
      });

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: latLng, zoom: 15),
        ),
      );
    } catch (e) {
      // Use default position
    }
  }

  Future<void> _updateAddress(LatLng pos) async {
    try {
      final placemarks =
          await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        setState(() {
          _address =
              '${p.street}, ${p.subLocality}, ${p.locality}, ${p.administrativeArea} ${p.postalCode}, ${p.country}';
        });
      }
    } catch (e) {
      // ignore
    }
  }

  Future<void> _loadVehicles() async {
    if (!await ConnectivityService.isConnected()) return;

    final result = await ApiService.post(ApiConstants.getVehicle, {
      'userId': SessionService.getString(PrefConstants.id),
    });

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _vehicles = response
            .map((e) =>
                MapVehicleModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    }
  }

  Future<void> _submitCase() async {
    if (_selectedVehicleIndex < 0 && _selectedVehicleType.isEmpty) {
      if (_selectedVehicleType.isEmpty) {
        _showToast('Please Select Vehicle Type');
        return;
      }
    }
    if (_regNoController.text.isEmpty) {
      _showToast('Registration No. Required');
      return;
    }
    if (_modelController.text.isEmpty) {
      _showToast('Make/Model Required');
      return;
    }

    if (!await ConnectivityService.checkAndShowDialog(context)) return;

    String chargeStr = SessionService.getString(PrefConstants.serviceCharge);
    double charge = double.tryParse(chargeStr) ?? 0.0;
    
    if (charge <= 0) {
       _processCaseSubmission('NO_PAYMENT');
       return;
    }
    
    var options = {
      'key': 'rzp_test_xsiOz9lYtWKHgF',
      'amount': (charge * 100).toInt(),
      'name': 'Road Side Assistant',
      'description': 'Service Charge',
      'prefill': {
        'email': SessionService.getString(PrefConstants.email),
      }
    };
    
    try {
      _razorpay.open(options);
    } catch (e) {
      _showToast(e.toString());
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _processCaseSubmission(response.paymentId ?? 'SUCCESS');
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _showToast('Payment Failed: ${response.message}');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _showToast('External Wallet: ${response.walletName}');
  }

  Future<void> _processCaseSubmission(String paymentId) async {
    setState(() => _isSubmitting = true);

    String vehicleType = _selectedVehicleType;
    if (_selectedVehicleIndex >= 0) {
      vehicleType = _vehicles[_selectedVehicleIndex].type;
    }

    final result = await ApiService.post(ApiConstants.addCase, {
      'userId': SessionService.getString(PrefConstants.id),
      'type': vehicleType,
      'problemType': SessionService.getString(PrefConstants.type),
      'problemSubType': SessionService.getString(PrefConstants.subType),
      'regNo': _regNoController.text,
      'model': _modelController.text,
      'other': _otherController.text,
      'latitude': _currentPosition.latitude.toString(),
      'longitude': _currentPosition.longitude.toString(),
      'address': _address,
      'service_provider_id':
          SessionService.getString(PrefConstants.serviceProviderId),
      'charge': SessionService.getString(PrefConstants.serviceCharge),
      'payment_id': paymentId,
    });

    setState(() => _isSubmitting = false);

    if (result != null && result['Status'] == 'True') {
      _showToast(result['Message'] ?? 'Case Added Successfully');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/main');
      }
    } else {
      _showToast(result?['Message'] ?? 'Failed to submit');
    }
  }

  void _callAssistance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Call Assistance Center?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              launchUrl(Uri.parse('tel:${AppConstants.assistanceCenterPhone}'));
            },
            child: const Text('CALL'),
          ),
        ],
      ),
    );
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
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition,
              zoom: 15,
            ),
            markers: _markers,
            onMapCreated: (controller) => _mapController = controller,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
          ),

          // Top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              color: const Color(0xFF1565C0),
              padding:
                  EdgeInsets.only(top: MediaQuery.of(context).padding.top),
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    IconButton(
                      icon:
                          const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Select Location',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.call, color: Colors.white),
                      onPressed: _callAssistance,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Address card
          if (!_showDetails)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => setState(() => _showDetails = true),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, -2)),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: Color(0xFF1565C0)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _address.isEmpty
                                  ? 'Fetching address...'
                                  : _address,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Vehicle cards
                      if (_vehicles.isNotEmpty)
                        SizedBox(
                          height: 60,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _vehicles.length,
                            itemBuilder: (context, index) {
                              final v = _vehicles[index];
                              final selected =
                                  _selectedVehicleIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedVehicleIndex = index;
                                    _regNoController.text = v.name;
                                    _modelController.text = v.model;
                                  });
                                },
                                child: Container(
                                  margin:
                                      const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: selected
                                          ? const Color(0xFF1565C0)
                                          : Colors.grey.shade300,
                                      width: selected ? 2 : 1,
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                    color: selected
                                        ? const Color(0xFF1565C0)
                                            .withValues(alpha: 0.1)
                                        : Colors.white,
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Text(v.name,
                                          style: const TextStyle(
                                              fontWeight:
                                                  FontWeight.bold,
                                              fontSize: 13)),
                                      Text(v.model,
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 4),
                      const Text('Tap to add details ▲',
                          style: TextStyle(
                              color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),

          // Details bottom sheet
          if (_showDetails)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, -2)),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showDetails = false),
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      // Vehicle type
                      Row(
                        children: ['2W', '4W', 'CV'].map((type) {
                          final selected =
                              _selectedVehicleType == type;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(
                                  () => _selectedVehicleType = type),
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 4),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFF1565C0)
                                      : Colors.grey.shade200,
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(
                                  type,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _regNoController,
                        decoration: const InputDecoration(
                          labelText: 'Registration No.',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _modelController,
                        decoration: const InputDecoration(
                          labelText: 'Make / Model',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _otherController,
                        decoration: const InputDecoration(
                          labelText: 'Other Details (Optional)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          onPressed:
                              _isSubmitting ? null : _submitCase,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF1565C0),
                            foregroundColor: Colors.white,
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('SUBMIT'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
