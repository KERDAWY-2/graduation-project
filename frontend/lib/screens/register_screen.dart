import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_app_bar.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _secondNameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _secondNameController.dispose();
    _nationalIdController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() { _loading = true; _error = null; });
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    final success = await auth.register(
      _usernameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _secondNameController.text.trim(),
      _nationalIdController.text.trim(),
      _mobileController.text.trim(),
      _addressController.text.trim(),
    );
    
    if (success) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      setState(() { _error = "Registration failed. Username/Email/ID/Mobile may already exist."; });
    }
    setState(() { _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: "Register"),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_error != null) ...[
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                ],
                
                TextFormField(
                  controller: _usernameController, 
                  decoration: const InputDecoration(labelText: "Username", border: OutlineInputBorder()),
                  validator: (val) => valueIsEmpty(val) ? 'Username is required' : null,
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: _secondNameController, 
                  decoration: const InputDecoration(labelText: "Second Name", border: OutlineInputBorder()),
                  validator: (val) => valueIsEmpty(val) ? 'Second name is required' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _nationalIdController, 
                  decoration: const InputDecoration(labelText: "National ID", border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  validator: (val) {
                    if (valueIsEmpty(val)) return 'National ID is required';
                    if (val!.length != 14) return 'National ID must be exactly 14 digits';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _mobileController, 
                  decoration: const InputDecoration(labelText: "Mobile Number", border: OutlineInputBorder()),
                  keyboardType: TextInputType.phone,
                  validator: (val) => valueIsEmpty(val) ? 'Mobile number is required' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _emailController, 
                  decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    if (valueIsEmpty(val)) return 'Email is required';
                    if (!val!.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _addressController, 
                  decoration: const InputDecoration(labelText: "Address", border: OutlineInputBorder()),
                  validator: (val) => valueIsEmpty(val) ? 'Address is required' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _passwordController, 
                  decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()), 
                  obscureText: true,
                  validator: (val) {
                    if (valueIsEmpty(val)) return 'Password is required';
                    if (val!.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(onPressed: _register, child: const Text("Register")),
                ),
                const SizedBox(height: 12),
                
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                  child: const Text("Already have an account? Login"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool valueIsEmpty(String? val) {
    return val == null || val.trim().isEmpty;
  }
}
