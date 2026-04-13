import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';
import '../constants/pref_constants.dart';
import '../widgets/new_foreman_service_widget.dart';
import '../widgets/history_foreman_service_widget.dart';

class ForemanDashboardScreen extends StatefulWidget {
  const ForemanDashboardScreen({super.key});

  @override
  State<ForemanDashboardScreen> createState() =>
      _ForemanDashboardScreenState();
}

class _ForemanDashboardScreenState extends State<ForemanDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _sendLocation();
  }

  @override
  void dispose() {
    _tabController.dispose();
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

  void _logout() {
    SessionService.clear();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          // Exit the app
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Foreman Dashboard'),
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'charges') {
                  Navigator.pushNamed(context, '/service_charge');
                } else if (value == 'logout') {
                  _logout();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'charges',
                  child: Text('Service Charges'),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Text('Logout'),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'New'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: const [
            NewForemanServiceWidget(),
            HistoryForemanServiceWidget(),
          ],
        ),
      ),
    );
  }
}
