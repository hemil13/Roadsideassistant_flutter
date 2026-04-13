import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';

class ServiceChargeScreen extends StatefulWidget {
  const ServiceChargeScreen({super.key});

  @override
  State<ServiceChargeScreen> createState() => _ServiceChargeScreenState();
}

class _ServiceChargeScreenState extends State<ServiceChargeScreen> {
  final _accidentController = TextEditingController();
  final _batteryController = TextEditingController();
  final _clutchController = TextEditingController();
  final _fuelController = TextEditingController();
  final _keyController = TextEditingController();
  final _towingController = TextEditingController();
  final _tyreController = TextEditingController();
  final _otherController = TextEditingController();
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCharges();
    _sendLocation();
  }

  @override
  void dispose() {
    _accidentController.dispose();
    _batteryController.dispose();
    _clutchController.dispose();
    _fuelController.dispose();
    _keyController.dispose();
    _towingController.dispose();
    _tyreController.dispose();
    _otherController.dispose();
    super.dispose();
  }

  Future<void> _sendLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high));
      if (await ConnectivityService.isConnected()) {
        await ApiService.post(ApiConstants.addDriverLocation, {
          'latitude': position.latitude.toString(),
          'longitude': position.longitude.toString(),
          'driverId': SessionService.getString(PrefConstants.id),
        });
      }
    } catch (e) {
      // GPS not available
    }
  }

  Future<void> _loadCharges() async {
    if (!await ConnectivityService.isConnected()) {
      setState(() => _isLoading = false);
      return;
    }

    final result = await ApiService.post(ApiConstants.getCharge, {
      'service_provider_id': SessionService.getString(PrefConstants.id),
    });

    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      if (response.isNotEmpty) {
        final data = response.first as Map<String, dynamic>;
        _accidentController.text = data['accident'] ?? '';
        _batteryController.text = data['battery'] ?? '';
        _clutchController.text = data['clutch'] ?? '';
        _fuelController.text = data['fuel'] ?? '';
        _keyController.text = data['key'] ?? '';
        _towingController.text = data['towing'] ?? '';
        _tyreController.text = data['tyre'] ?? '';
        _otherController.text = data['other'] ?? '';
      }
    }
  }

  Future<void> _submit() async {
    if (_accidentController.text.isEmpty) {
      _showToast('Accident Charge Required');
      return;
    }
    if (_batteryController.text.isEmpty) {
      _showToast('Battery Jump Start Charge Required');
      return;
    }
    if (_clutchController.text.isEmpty) {
      _showToast('Clutch/Break Problem Charge Required');
      return;
    }
    if (_fuelController.text.isEmpty) {
      _showToast('Fuel Problem Charge Required');
      return;
    }
    if (_keyController.text.isEmpty) {
      _showToast('Lost/Locked Key Charge Required');
      return;
    }
    if (_towingController.text.isEmpty) {
      _showToast('Towing Charge Required');
      return;
    }
    if (_tyreController.text.isEmpty) {
      _showToast('Tyre Damage Charge Required');
      return;
    }
    if (_otherController.text.isEmpty) {
      _showToast('Other Charge Required');
      return;
    }

    if (!await ConnectivityService.checkAndShowDialog(context)) return;

    setState(() => _isSubmitting = true);

    final result = await ApiService.post(ApiConstants.addCharge, {
      'service_provider_id': SessionService.getString(PrefConstants.id),
      'accident': _accidentController.text,
      'battery': _batteryController.text,
      'clutch': _clutchController.text,
      'fuel': _fuelController.text,
      'key': _keyController.text,
      'towing': _towingController.text,
      'tyre': _tyreController.text,
      'other': _otherController.text,
    });

    setState(() => _isSubmitting = false);

    if (result != null && result['Status'] == 'True') {
      _showToast(result['Message'] ?? 'Charges Updated');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/foreman_dashboard');
      }
    } else {
      _showToast(result?['Message'] ?? 'Failed');
    }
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
        title: const Text('Service Charges'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildChargeField(_accidentController, 'Accident Charge'),
                  _buildChargeField(
                      _batteryController, 'Battery Jump Start Charge'),
                  _buildChargeField(
                      _clutchController, 'Clutch/Break Problem Charge'),
                  _buildChargeField(_fuelController, 'Fuel Problem Charge'),
                  _buildChargeField(
                      _keyController, 'Lost/Locked Key Charge'),
                  _buildChargeField(_towingController, 'Towing Charge'),
                  _buildChargeField(
                      _tyreController, 'Tyre Damage Charge'),
                  _buildChargeField(_otherController, 'Other Charge'),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('SUBMIT',
                              style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildChargeField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          prefixText: 'Rs. ',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
