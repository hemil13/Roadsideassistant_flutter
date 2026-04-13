import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';
import '../models/new_foreman_service_model.dart';

class HistoryForemanServiceWidget extends StatefulWidget {
  const HistoryForemanServiceWidget({super.key});

  @override
  State<HistoryForemanServiceWidget> createState() =>
      _HistoryForemanServiceWidgetState();
}

class _HistoryForemanServiceWidgetState
    extends State<HistoryForemanServiceWidget> {
  List<NewForemanServiceModel> _historyList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    if (!await ConnectivityService.isConnected()) {
      if (mounted) {
        ConnectivityService.showNoInternetDialog(context);
      }
      setState(() => _isLoading = false);
      return;
    }

    final result = await ApiService.post(ApiConstants.getForemanHistory, {
      'service_provider_id': SessionService.getString(PrefConstants.id),
      'status': 'Accepted',
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _historyList = response
            .map((e) =>
                NewForemanServiceModel.fromJson(e as Map<String, dynamic>))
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
        : _historyList.isEmpty
            ? const Center(child: Text('No history found'))
            : ListView.builder(
                itemCount: _historyList.length,
                padding: const EdgeInsets.all(8),
                itemBuilder: (context, index) {
                  final h = _historyList[index];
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
                                'ID: ${h.id}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: h.status == 'Accepted'
                                      ? Colors.green
                                      : Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  h.status,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('Name: ${h.name}'),
                          Text('Reg No: ${h.regNo}'),
                          Text(
                              'Service: ${h.problemType} - ${h.problemSubType}'),
                          Text('Address: ${h.address}'),
                          Text('Date: ${h.date}'),
                          Text(
                            'Charge: Rs.${h.charge}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
  }
}
