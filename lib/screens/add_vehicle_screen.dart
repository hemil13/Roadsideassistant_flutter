import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  String _selectedType = '';
  final _regNoController = TextEditingController();
  final _modelController = TextEditingController();
  final _subModelController = TextEditingController();
  final _colorController = TextEditingController();
  final _vinController = TextEditingController();

  List<String> _models = [];
  List<String> _subModels = [];
  List<String> _years = [];
  String _selectedYear = '';
  bool _isLoading = false;
  bool _isUpdate = false;

  @override
  void initState() {
    super.initState();
    _isUpdate = SessionService.getString(PrefConstants.addVehicleAddUpdate) ==
        'Update';
    if (_isUpdate) {
      _selectedType =
          SessionService.getString(PrefConstants.addVehicleType);
      _regNoController.text =
          SessionService.getString(PrefConstants.addVehicleRegistrationNo);
      _modelController.text =
          SessionService.getString(PrefConstants.addVehicleModel);
      _subModelController.text =
          SessionService.getString(PrefConstants.addVehicleModelSp);
      _colorController.text =
          SessionService.getString(PrefConstants.addVehicleColour);
      _selectedYear =
          SessionService.getString(PrefConstants.addVehicleYear);
      _vinController.text =
          SessionService.getString(PrefConstants.addVehicleVin);

      if (_selectedType.isNotEmpty) {
        _loadModels(_selectedType);
      }
    }
    _loadYears();
  }

  @override
  void dispose() {
    _regNoController.dispose();
    _modelController.dispose();
    _subModelController.dispose();
    _colorController.dispose();
    _vinController.dispose();
    super.dispose();
  }

  Future<void> _loadModels(String type) async {
    if (!await ConnectivityService.isConnected()) return;

    final result = await ApiService.post(ApiConstants.getModel, {
      'type': type,
    });

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _models = response
            .map((e) => (e as Map<String, dynamic>)['model']?.toString() ?? '')
            .where((m) => m.isNotEmpty)
            .toList();
      });
    }
  }

  Future<void> _loadSubModels(String model) async {
    if (!await ConnectivityService.isConnected()) return;

    final result = await ApiService.post(ApiConstants.getSubModel, {
      'model': model,
    });

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _subModels = response
            .map((e) =>
                (e as Map<String, dynamic>)['sub_model']?.toString() ?? '')
            .where((m) => m.isNotEmpty)
            .toList();
      });
    }
  }

  Future<void> _loadYears() async {
    if (!await ConnectivityService.isConnected()) return;

    final result = await ApiService.post(ApiConstants.getYear, {});

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _years = response
            .map((e) => (e as Map<String, dynamic>)['year']?.toString() ?? '')
            .where((y) => y.isNotEmpty)
            .toList();
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedType.isEmpty) {
      _showToast('Please Select Vehicle Type');
      return;
    }
    if (_regNoController.text.isEmpty) {
      _showToast('Registration No. Required');
      return;
    }
    if (_modelController.text.isEmpty) {
      _showToast('Make/Model Required');
      return;
    }
    if (_colorController.text.isEmpty) {
      _showToast('Colour Required');
      return;
    }
    if (_selectedYear.isEmpty) {
      _showToast('Year Required');
      return;
    }

    if (!await ConnectivityService.checkAndShowDialog(context)) return;

    setState(() => _isLoading = true);

    final params = {
      'userId': SessionService.getString(PrefConstants.id),
      'vehicleType': _selectedType,
      'regNo': _regNoController.text,
      'vehicleModel': _modelController.text,
      'vehicleSubModel': _subModelController.text,
      'colour': _colorController.text,
      'year': _selectedYear,
      'vin': _vinController.text,
    };

    String url;
    if (_isUpdate) {
      params['vehicleId'] =
          SessionService.getString(PrefConstants.addVehicleId);
      url = ApiConstants.updateVehicle;
    } else {
      url = ApiConstants.addVehicle;
    }

    final result = await ApiService.post(url, params);

    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      _showToast(result['Message'] ?? 'Vehicle Saved');
      if (mounted) {
        Navigator.pop(context);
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
        title: Text(_isUpdate ? 'Update Vehicle' : 'Add Vehicle'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Vehicle type
            const Text('Vehicle Type',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: ['2W', '4W', 'CV'].map((type) {
                final selected = _selectedType == type;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedType = type;
                        _models = [];
                        _subModels = [];
                        _modelController.clear();
                        _subModelController.clear();
                      });
                      _loadModels(type);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF1565C0)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        type,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Registration No
            TextField(
              controller: _regNoController,
              decoration: InputDecoration(
                labelText: 'Registration No.',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Make/Model dropdown
            _models.isNotEmpty
                ? Autocomplete<String>(
                    optionsBuilder: (textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return _models;
                      }
                      return _models.where((m) => m
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase()));
                    },
                    onSelected: (selection) {
                      _modelController.text = selection;
                      _loadSubModels(selection);
                    },
                    fieldViewBuilder:
                        (context, controller, focusNode, onEditingComplete) {
                      controller.text = _modelController.text;
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          labelText: 'Make / Model',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onChanged: (value) {
                          _modelController.text = value;
                        },
                      );
                    },
                  )
                : TextField(
                    controller: _modelController,
                    decoration: InputDecoration(
                      labelText: 'Make / Model',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
            const SizedBox(height: 12),

            // Sub Model
            _subModels.isNotEmpty
                ? DropdownButtonFormField<String>(
                    initialValue: _subModels.contains(_subModelController.text)
                        ? _subModelController.text
                        : null,
                    items: _subModels
                        .map((m) =>
                            DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (value) {
                      setState(() => _subModelController.text = value ?? '');
                    },
                    decoration: InputDecoration(
                      labelText: 'Sub Model',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  )
                : TextField(
                    controller: _subModelController,
                    decoration: InputDecoration(
                      labelText: 'Sub Model',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
            const SizedBox(height: 12),

            // Color
            TextField(
              controller: _colorController,
              decoration: InputDecoration(
                labelText: 'Colour',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Year
            _years.isNotEmpty
                ? DropdownButtonFormField<String>(
                    initialValue:
                        _years.contains(_selectedYear) ? _selectedYear : null,
                    items: _years
                        .map((y) =>
                            DropdownMenuItem(value: y, child: Text(y)))
                        .toList(),
                    onChanged: (value) {
                      setState(() => _selectedYear = value ?? '');
                    },
                    decoration: InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  )
                : TextField(
                    onChanged: (v) => _selectedYear = v,
                    decoration: InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
            const SizedBox(height: 12),

            // VIN
            TextField(
              controller: _vinController,
              decoration: InputDecoration(
                labelText: 'VIN (Optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Submit
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isUpdate ? 'UPDATE' : 'ADD VEHICLE',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
