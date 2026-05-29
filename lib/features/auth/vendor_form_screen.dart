import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VendorFormScreen extends StatefulWidget {
  const VendorFormScreen({super.key});

  @override
  State<VendorFormScreen> createState() => _VendorFormScreenState();
}

class _VendorFormScreenState extends State<VendorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _termsAccepted = false;

  final _businessNameController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _serviceAreaController = TextEditingController();
  final _monthlyFeeController = TextEditingController();
  final _halfTiffinController = TextEditingController();
  final _singleTiffinController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Dropdown States
  String? _serviceType;
  String? _foodType;
  String? _deliveryType;

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      _showError("Passwords do not match!");
      return;
    }
    if (!_termsAccepted) {
      _showError("Please agree to the Terms and Conditions.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final uid = userCredential.user!.uid;

      // Core routing
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'email': _emailController.text.trim(),
        'role': 'vendor',
        'isApproved': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Vendor Profile
      await FirebaseFirestore.instance.collection('vendors').doc(uid).set({
        'businessName': _businessNameController.text.trim(),
        'ownerName': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'serviceArea': _serviceAreaController.text.trim(),
        'serviceType': _serviceType,
        'foodType': _foodType,
        'deliveryType': _deliveryType,
        'pricing': {
          'monthlyFull': int.tryParse(_monthlyFeeController.text.trim()) ?? 0,
          'monthlyHalf': int.tryParse(_halfTiffinController.text.trim()) ?? 0,
          'singleTiffin': int.tryParse(_singleTiffinController.text.trim()) ?? 0,
        },
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vendor Account Submitted for Approval!'), backgroundColor: Colors.green),
      );
      
      // TODO: Navigate to Vendor Dashboard

    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.redAccent));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black87), onPressed: () => Navigator.pop(context)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 5))],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFF16A34A).withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.storefront_rounded, color: Color(0xFF16A34A), size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text('Vendor Registration', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),

                  _buildInput('Business Name', _businessNameController, TextInputType.text),
                  _buildInput('Contact Person', _nameController, TextInputType.text),
                  _buildInput('Mobile Number', _phoneController, TextInputType.phone),
                  _buildInput('Email', _emailController, TextInputType.emailAddress),
                  
                  _buildDropdown('Service Type', ['Daily Tiffin', 'Homemade Products', 'Both'], (val) => _serviceType = val),
                  _buildInput('Service Area', _serviceAreaController, TextInputType.text),
                  _buildDropdown('Food Type', ['Pure Veg', 'Non-Veg Only', 'Veg & Non-Veg'], (val) => _foodType = val),
                  _buildDropdown('Delivery Type', ['Home Delivery', 'Pickup Only', 'Delivery & Pickup'], (val) => _deliveryType = val),
                  
                  _buildInput('Monthly Full Tiffin Fee (₹)', _monthlyFeeController, TextInputType.number),
                  _buildInput('Half Tiffin Monthly Price (₹)', _halfTiffinController, TextInputType.number),
                  _buildInput('Single Tiffin Price (₹)', _singleTiffinController, TextInputType.number),
                  
                  _buildInput('Password', _passwordController, TextInputType.text, isPassword: true),
                  _buildInput('Confirm Password', _confirmPasswordController, TextInputType.text, isPassword: true),

                  // Terms Checkbox
                  CheckboxListTile(
                    title: const Text("I agree to the Terms and Conditions", style: TextStyle(fontSize: 14)),
                    value: _termsAccepted,
                    activeColor: const Color(0xFF16A34A),
                    onChanged: (val) => setState(() => _termsAccepted = val ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Create Vendor Account', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController controller, TextInputType type, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: type,
            obscureText: isPassword,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF16A34A), width: 2)),
            ),
            validator: (value) => value!.isEmpty ? 'Required' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF16A34A), width: 2)),
            ),
            items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
            onChanged: onChanged,
            validator: (value) => value == null ? 'Required' : null,
          ),
        ],
      ),
    );
  }
}