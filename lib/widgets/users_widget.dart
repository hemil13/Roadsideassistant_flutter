import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../models/user_model.dart';

class UsersWidget extends StatefulWidget {
  const UsersWidget({super.key});

  @override
  State<UsersWidget> createState() => _UsersWidgetState();
}

class _UsersWidgetState extends State<UsersWidget> {
  List<UserModel> _userList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    if (!await ConnectivityService.isConnected()) {
      if (mounted) {
        ConnectivityService.showNoInternetDialog(context);
      }
      setState(() => _isLoading = false);
      return;
    }

    final result = await ApiService.post(ApiConstants.getUserList, {});

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      final response = result['response'] as List<dynamic>;
      setState(() {
        _userList = response
            .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    } else if (result != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['Message'] ?? 'No users found')),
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

  Future<void> _deleteUser(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: const Text('Are you sure you want to delete this user?'),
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

    final result = await ApiService.post(ApiConstants.deleteUser, {
      'id': id,
    });

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['Status'] == 'True') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['Message'] ?? 'User Deleted')),
      );
      setState(() {
        _userList.removeWhere((u) => u.id == id);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result?['Message'] ?? 'Failed to delete user')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _userList.isEmpty
            ? const Center(child: Text('No users found'))
            : ListView.builder(
                itemCount: _userList.length,
                padding: const EdgeInsets.all(8),
                itemBuilder: (context, index) {
                  final u = _userList[index];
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
                                  u.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text('Email: ${u.email}'),
                                Text('Type: ${u.userType}'),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteUser(u.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
  }
}
