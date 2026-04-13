import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';
import '../models/history_model.dart';

class HistoryListWidget extends StatefulWidget {
  const HistoryListWidget({super.key});

  @override
  State<HistoryListWidget> createState() => _HistoryListWidgetState();
}

class _HistoryListWidgetState extends State<HistoryListWidget> {
  List<HistoryModel> _historyList = [];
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

    final result = await ApiService.post(ApiConstants.getHistory, {
      'userId': SessionService.getString(PrefConstants.id),
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _historyList = response
            .map((e) => HistoryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } else if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? 'No history found')),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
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
                                'Order #${h.id}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  SessionService.setString(
                                      PrefConstants.foremanId,
                                      h.serviceProviderId);
                                  Navigator.pushNamed(
                                      context, '/user_map');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(h.status),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    h.status,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Reg No: ${h.regNo}'),
                          Text(
                              'Problem: ${h.problemType} - ${h.problemSubType}'),
                          Text('Address: ${h.address}'),
                          Text('Date: ${h.date}'),
                          Text(
                            'Charge: Rs.${h.charge}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.green,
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
