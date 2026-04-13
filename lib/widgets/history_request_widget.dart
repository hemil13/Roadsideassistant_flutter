import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../models/new_request_model.dart';

class HistoryRequestWidget extends StatefulWidget {
  const HistoryRequestWidget({super.key});

  @override
  State<HistoryRequestWidget> createState() => _HistoryRequestWidgetState();
}

class _HistoryRequestWidgetState extends State<HistoryRequestWidget> {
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

    // Get all non-pending foreman registrations
    final result = await ApiService.post(ApiConstants.getForeman, {
      'status': 'Accepted',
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
        SnackBar(content: Text(result['Message'] ?? 'No history found')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _requestList.isEmpty
            ? const Center(child: Text('No history found'))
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
                        ],
                      ),
                    ),
                  );
                },
              );
  }
}
