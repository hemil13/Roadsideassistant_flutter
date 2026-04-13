import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class ConnectivityService {
  static Future<bool> isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return !connectivityResult.contains(ConnectivityResult.none);
  }

  static void showNoInternetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No Internet Connection'),
        content: const Text(
            'Please check your internet connection and try again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Checks connectivity and shows dialog if not connected.
  /// Returns true if connected, false otherwise.
  static Future<bool> checkAndShowDialog(BuildContext context) async {
    final connected = await isConnected();
    if (!connected && context.mounted) {
      showNoInternetDialog(context);
    }
    return connected;
  }
}
