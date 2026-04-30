import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  Map<String, dynamic>? _result;
  bool _loading = false;

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        _result = null;
      });
      await _predict();
    }
  }

  Future<void> _predict() async {
    if (_selectedImage == null) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(() => _loading = true);
    try {
      final result = await ApiService.predict(_selectedImage!, auth.token!);
      setState(() => _result = result);
    } catch (e) {
      setState(() => _result = {"result": "Error: $e", "image_b64": null});
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      appBar: CustomAppBar(
        title: "CNN Defect Detection",
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.account_circle, size: 80),
            const SizedBox(height: 16),
            Text("Welcome, ${user?['username'] ?? ''}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text("Email: ${user?['email'] ?? ''}"),
            Text("Role: ${user?['role'] ?? ''}"),
            const SizedBox(height: 32),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Camera"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text("Gallery"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Image preview — annotated image once available, else original.
            // Wrapped in InteractiveViewer for pinch-to-zoom + drag-to-pan.
            if (_result != null && _result!['image_b64'] != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 320,
                  width: double.infinity,
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 6.0,
                    clipBehavior: Clip.hardEdge,
                    child: Image.memory(
                      base64Decode(_result!['image_b64']),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              )
            else if (_selectedImage != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 250,
                  width: double.infinity,
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 6.0,
                    clipBehavior: Clip.hardEdge,
                    child: Image.file(_selectedImage!, fit: BoxFit.cover),
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Loading / Result
            if (_loading) const CircularProgressIndicator(),
            if (_result != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Result: ${_result!['result'] ?? ''}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (user != null) {
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => ChatScreen(chatUserId: user['id']))
            );
          }
        },
        icon: const Icon(Icons.chat),
        label: const Text("Support"),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
