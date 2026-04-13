import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';
import '../models/new_foreman_service_model.dart';

class NewForemanServiceWidget extends StatefulWidget {
  const NewForemanServiceWidget({super.key});

  @override
  State<NewForemanServiceWidget> createState() =>
      _NewForemanServiceWidgetState();
}

class _NewForemanServiceWidgetState extends State<NewForemanServiceWidget> {
  List<NewForemanServiceModel> _serviceList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    if (!await ConnectivityService.isConnected()) {
      if (mounted) {
        ConnectivityService.showNoInternetDialog(context);
      }
      setState(() => _isLoading = false);
      return;
    }

    final result = await ApiService.post(ApiConstants.getNewService, {
      'service_provider_id': SessionService.getString(PrefConstants.id),
      'status': 'Pending',
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _serviceList = response
            .map((e) =>
                NewForemanServiceModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } else if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? 'No services found')),
      );
    }
  }

  Future<void> _updateStatus(String id, String status, String fcmId) async {
    if (!await ConnectivityService.checkAndShowDialog(context)) return;

    _showLoading();

    final result =
        await ApiService.post(ApiConstants.updateForemanServiceStatus, {
      'id': id,
      'fcmId': fcmId,
      'status': status,
    });

    if (!mounted) return;
    Navigator.pop(context); // dismiss loading

    if (result != null && result['Status'] == 'True') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? 'Status Updated')),
      );
      Navigator.pushReplacementNamed(context, '/foreman_dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result?['Message'] ?? 'Failed')),
      );
    }
  }

  void _showLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _serviceList.isEmpty
            ? const Center(child: Text('No pending services'))
            : ListView.builder(
                itemCount: _serviceList.length,
                padding: const EdgeInsets.all(8),
                itemBuilder: (context, index) {
                  final s = _serviceList[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                        vertical: 4, horizontal: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'ID: ${s.id}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Tentitive Rs.${s.charge}',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('Name: ${s.name}'),
                          Text('Reg No: ${s.regNo}'),
                          Text(
                              'Service: ${s.problemType}\n${s.problemSubType}'),
                          Text('Address: ${s.address}'),
                          Text('Date: ${s.date}'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _updateStatus(
                                      s.id, 'Accepted', s.fcmId),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('CONFIRM'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _updateStatus(
                                      s.id, 'Cancelled', s.fcmId),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('CANCEL'),
                                ),
                              ),
                            ],
                          ),
                          // View customer location
                          TextButton(
                            onPressed: () {
                              SessionService.setString(
                                  PrefConstants.userLatitude, s.latitude);
                              SessionService.setString(
                                  PrefConstants.userLongitude, s.longitude);
                              Navigator.pushNamed(context, '/user_map');
                            },
                            child: const Text('View Customer Location'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
  }
}
