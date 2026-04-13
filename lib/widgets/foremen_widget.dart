import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';

class ForemenWidget extends StatefulWidget {
  const ForemenWidget({super.key});

  @override
  State<ForemenWidget> createState() => _ForemenWidgetState();
}

class _ForemenWidgetState extends State<ForemenWidget> {
  List<Map<String, dynamic>> _foremanList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadForemen();
  }

  Future<void> _loadForemen() async {
    if (!await ConnectivityService.isConnected()) {
      if (mounted) {
        ConnectivityService.showNoInternetDialog(context);
      }
      setState(() => _isLoading = false);
      return;
    }

    final result = await ApiService.post(ApiConstants.getForemanList, {});

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _foremanList = response.map((e) => e as Map<String, dynamic>).toList();
      });
    } else if (result != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['Message'] ?? 'No foremen found')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to connect to API or parse response. Check IP and Firewall.')),
        );
      }
    }
  }

  Future<void> _deleteForeman(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Foreman'),
        content: const Text('Are you sure you want to delete this foreman?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('DELETE'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    if (!await ConnectivityService.checkAndShowDialog(context)) return;

    setState(() => _isLoading = true);

    final result = await ApiService.post(ApiConstants.deleteForeman, {
      'id': id,
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? 'Foreman Deleted')),
      );
      setState(() {
        _foremanList.removeWhere((f) => f['id'].toString() == id);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result?['Message'] ?? 'Failed to delete foreman')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _foremanList.isEmpty
            ? const Center(child: Text('No foremen found'))
            : ListView.builder(
                itemCount: _foremanList.length,
                padding: const EdgeInsets.all(8),
                itemBuilder: (context, index) {
                  final f = _foremanList[index];
                  final id = f['id']?.toString() ?? '';
                  final name = f['name'] ?? 'Unknown';
                  final email = f['email'] ?? '';
                  final city = f['city'] ?? '';
                  
                  return Card(
                    margin: const EdgeInsets.symmetric(
                        vertical: 4, horizontal: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (email.isNotEmpty) Text('Email: $email'),
                                if (city.isNotEmpty) Text('City: $city'),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteForeman(id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
  }
}
