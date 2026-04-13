import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/session_service.dart';
import '../constants/pref_constants.dart';
import '../constants/app_constants.dart';
import '../widgets/vehicle_list_widget.dart';
import '../widgets/history_list_widget.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedType = '';
  String _selectedSubType = '';
  bool _showFuelOptions = false;
  bool _showTyreOptions = false;
  String _currentView = 'incident'; // incident, vehicle, history

  @override
  void initState() {
    super.initState();
    SessionService.setString(PrefConstants.count, 'No');
  }

  void _selectIncident(String type) {
    setState(() {
      _selectedType = type;
      _showFuelOptions = type == 'Fuel Problem';
      _showTyreOptions = type == 'Tyre Damage';
      _selectedSubType = '';
    });
    SessionService.setString(PrefConstants.count, 'Yes');
    SessionService.setString(PrefConstants.type, type);
    SessionService.setString(PrefConstants.subType, '');
  }

  void _onContinue() {
    if (SessionService.getString(PrefConstants.count) != 'Yes') {
      _showToast('Please Select Any One Option');
      return;
    }

    final type = SessionService.getString(PrefConstants.type);
    if (type == 'Fuel Problem' && _selectedSubType.isEmpty) {
      _showToast('Please Select Fuel Problem Type');
      return;
    }
    if (type == 'Tyre Damage' && _selectedSubType.isEmpty) {
      _showToast('Please Select Tyre Damage Type');
      return;
    }

    Navigator.pushNamed(context, '/foreman_service');
  }

  void _callAssistance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Call Assistance Center?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              launchUrl(Uri.parse('tel:${AppConstants.assistanceCenterPhone}'));
            },
            child: const Text('CALL'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    SessionService.clear();
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentView != 'incident') {
          setState(() => _currentView = 'incident');
          return;
        }
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(AppConstants.appName),
            content: const Text('Are You Sure Want To Exit!'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).pop();
                },
                child: const Text('Yes'),
              ),
            ],
          ),
        );
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _buildDrawer(),
        body: Column(
          children: [
            _buildAppBar(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      color: const Color(0xFF1565C0),
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            Expanded(
              child: Text(
                _currentView == 'incident'
                    ? 'Incident'
                    : _currentView == 'vehicle'
                        ? 'Vehicles'
                        : 'History',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.call, color: Colors.white),
              onPressed: _callAssistance,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF1565C0)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.account_circle, size: 60, color: Colors.white),
                const SizedBox(height: 8),
                Text(
                  SessionService.getString(PrefConstants.name),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.report_problem, color: Color(0xFF1565C0)),
            title: const Text('Submit Incident'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentView = 'incident');
            },
          ),
          ListTile(
            leading: const Icon(Icons.directions_car, color: Color(0xFF1565C0)),
            title: const Text('Vehicles'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentView = 'vehicle');
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: Color(0xFF1565C0)),
            title: const Text('History'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentView = 'history');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentView) {
      case 'vehicle':
        return const VehicleListWidget();
      case 'history':
        return const HistoryListWidget();
      default:
        return _buildIncidentView();
    }
  }

  Widget _buildIncidentView() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                        child: _buildIncidentCard(
                            'Accident', Icons.car_crash, 'Accident')),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildIncidentCard('Battery\nJump Start',
                            Icons.battery_charging_full, 'Battery Jump Start')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _buildIncidentCard('Clutch/Break\nProblem',
                            Icons.build, 'Clutch/Break problem')),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildIncidentCard(
                            'Fuel\nProblem', Icons.local_gas_station, 'Fuel Problem')),
                  ],
                ),
                if (_showFuelOptions)
                  _buildSubOptions(['Petrol', 'Diesel', 'CNG']),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _buildIncidentCard('Lost/Locked\nKey',
                            Icons.vpn_key, 'Lost/Locked Key')),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildIncidentCard(
                            'Towing', Icons.rv_hookup, 'Towing')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _buildIncidentCard('Tyre\nDamage',
                            Icons.tire_repair, 'Tyre Damage')),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildIncidentCard(
                            'Other', Icons.more_horiz, 'Other')),
                  ],
                ),
                if (_showTyreOptions)
                  _buildSubOptions(['Flat Tyre', 'Puncture']),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _onContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child:
                  const Text('CONTINUE', style: TextStyle(fontSize: 16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIncidentCard(String label, IconData icon, String type) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => _selectIncident(type),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.red : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? Colors.red.shade50 : Colors.white,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 32,
                color: isSelected ? Colors.red : const Color(0xFF1565C0)),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.red : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubOptions(List<String> options) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: options.map((option) {
          final isSelected = _selectedSubType == option;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedSubType = option);
                SessionService.setString(PrefConstants.subType, option);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color:
                      isSelected ? const Color(0xFF1565C0) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  option,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
