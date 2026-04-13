import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';
import '../constants/api_constants.dart';

class ForemanSignupScreen extends StatefulWidget {
  const ForemanSignupScreen({super.key});

  @override
  State<ForemanSignupScreen> createState() => _ForemanSignupScreenState();
}

class _ForemanSignupScreenState extends State<ForemanSignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  bool _isLoading = false;
  final String _emailPattern = r'[a-zA-Z0-9._-]+@[a-z]+\.[a-z]+';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (_nameController.text.trim().isEmpty) {
      _showToast('Name Required');
      return;
    }
    if (_emailController.text.trim().isEmpty) {
      _showToast('Email Id Required');
      return;
    }
    if (!RegExp(_emailPattern).hasMatch(_emailController.text.trim())) {
      _showToast('Valid Email Id Required');
      return;
    }
    if (_passwordController.text.trim().isEmpty) {
      _showToast('Password Required');
      return;
    }

    if (!await ConnectivityService.checkAndShowDialog(context)) return;

    setState(() => _isLoading = true);

    final result = await ApiService.post(ApiConstants.signup, {
      'userType': 'Foreman',
      'name': _nameController.text.trim(),
      'password': _passwordController.text.trim(),
      'email': _emailController.text.trim(),
      'address': _addressController.text.trim(),
      'area': _areaController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'status': 'Pending',
    });

    setState(() => _isLoading = false);

    if (result == null) {
      _showToast('Server error. Please try again.');
      return;
    }

    if (result['Status'] == 'True') {
      _showToast(result['Message'] ?? 'Signup Successful');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } else {
      _showToast(result['Message'] ?? 'Signup Failed');
    }
  }

  void _showToast(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Foreman Signup'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              _buildTextField(_nameController, 'Name', Icons.person),
              const SizedBox(height: 16),
              _buildTextField(
                  _emailController, 'Email Id', Icons.email,
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              _buildTextField(_passwordController, 'Password', Icons.lock,
                  obscure: true),
              const SizedBox(height: 16),
              _buildTextField(
                  _addressController, 'Address', Icons.location_on),
              const SizedBox(height: 16),
              _buildTextField(_areaController, 'Area', Icons.map),
              const SizedBox(height: 16),
              _buildTextField(
                  _cityController, 'City', Icons.location_city),
              const SizedBox(height: 16),
              _buildTextField(_stateController, 'State', Icons.flag),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('SIGN UP',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
