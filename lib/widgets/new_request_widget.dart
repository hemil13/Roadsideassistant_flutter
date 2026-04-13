import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../models/new_request_model.dart';

class NewRequestWidget extends StatefulWidget {
  const NewRequestWidget({super.key});

  @override
  State<NewRequestWidget> createState() => _NewRequestWidgetState();
}

class _NewRequestWidgetState extends State<NewRequestWidget> {
  List<NewRequestModel> _requestList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    if (!await ConnectivityService.isConnected()) {
      if (mounted) {
        ConnectivityService.showNoInternetDialog(context);
      }
      setState(() => _isLoading = false);
      return;
    }

    final result = await ApiService.post(ApiConstants.getForeman, {
      'status': 'Pending',
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _requestList = response
            .map((e) =>
                NewRequestModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } else if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? 'No requests found')),
      );
    }
  }

  Future<void> _updateStatus(String id, String status) async {
    if (!await ConnectivityService.checkAndShowDialog(context)) return;

    _showLoading();

    final result = await ApiService.post(ApiConstants.updateForemanStatus, {
      'id': id,
      'status': status,
    });

    if (!mounted) return;
    Navigator.pop(context); // dismiss loading

    if (result != null && result['Status'] == 'True') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? 'Status Updated')),
      );
      Navigator.pushReplacementNamed(context, '/admin_dashboard');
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
        : _requestList.isEmpty
            ? const Center(child: Text('No pending requests'))
            : ListView.builder(
                itemCount: _requestList.length,
                padding: const EdgeInsets.all(8),
                itemBuilder: (context, index) {
                  final r = _requestList[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                        vertical: 4, horizontal: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('Email: ${r.email}'),
                          Text(
                              'Address: ${r.address}\n${r.area}\n${r.city}\n${r.state}'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _updateStatus(r.id, 'Accepted'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('ACCEPT'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _updateStatus(r.id, 'Cancelled'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('DENIED'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
  }
}
