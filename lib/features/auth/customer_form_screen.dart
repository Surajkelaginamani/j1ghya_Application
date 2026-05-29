import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key});

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers match your React state exactly
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _roomController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _roomController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      _showError("Passwords do not match!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Create the user in Firebase Auth
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      final uid = userCredential.user!.uid;

      // Prepare data maps so we can retry individual writes if needed
      final userData = {
        'uid': uid,
        'email': _emailController.text.trim(),
        'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      };

      final customerData = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'location': _locationController.text.trim(),
        'roomNumber': _roomController.text.trim(),
      };

      final batch = FirebaseFirestore.instance.batch();
      batch.set(
        FirebaseFirestore.instance.collection('users').doc(uid),
        userData,
      );
      batch.set(
        FirebaseFirestore.instance.collection('customers').doc(uid),
        customerData,
      );

      try {
        await batch.commit();
      } on TimeoutException {
        // If the batch operation times out, retry individual writes without forcing a timeout.
        try {
          await FirebaseFirestore.instance.collection('users').doc(uid).set(userData);
          await FirebaseFirestore.instance.collection('customers').doc(uid).set(customerData);
        } catch (_) {
          await FirebaseAuth.instance.signOut();
          await userCredential.user?.delete();
          rethrow;
        }
      } catch (_) {
        await FirebaseAuth.instance.signOut();
        await userCredential.user?.delete();
        rethrow;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account Created Successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // TODO: Navigate to Customer Dashboard
    } on FirebaseAuthException catch (e) {
      _showError('${e.message ?? "Registration failed"} (${e.code})');
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable') {
        _showError(
          "Cannot reach Firestore. Check your internet/Firebase setup and try again.",
        );
      } else {
        _showError(
          e.message ?? "Could not save your profile. Please try again.",
        );
      }
    } on TimeoutException {
      _showError("Firestore is taking too long to respond. Please try again.");
    } catch (e) {
      _showError("Could not create your profile. Please try again.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEA580C).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Color(0xFFEA580C),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Customer Registration',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create your account to start ordering',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),

                  _buildInput('Full Name', _nameController, TextInputType.name),
                  _buildInput(
                    'Email Address',
                    _emailController,
                    TextInputType.emailAddress,
                  ),
                  _buildInput(
                    'Mobile Number',
                    _phoneController,
                    TextInputType.phone,
                  ),
                  _buildInput(
                    'Hostel / Building Name',
                    _locationController,
                    TextInputType.text,
                  ),
                  _buildInput(
                    'Room Number',
                    _roomController,
                    TextInputType.text,
                  ),
                  _buildInput(
                    'Password',
                    _passwordController,
                    TextInputType.text,
                    isPassword: true,
                  ),
                  _buildInput(
                    'Confirm Password',
                    _confirmPasswordController,
                    TextInputType.text,
                    isPassword: true,
                  ),

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEA580C),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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

  Widget _buildInput(
    String label,
    TextEditingController controller,
    TextInputType type, {
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: type,
            obscureText: isPassword,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFEA580C),
                  width: 2,
                ),
              ),
            ),
            validator: (value) => value!.isEmpty ? 'Required field' : null,
          ),
        ],
      ),
    );
  }
}
