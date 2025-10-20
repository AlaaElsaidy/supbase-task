import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_task22/supabase-services/supabase-storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SupaBaseStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SupabaseGalleryScreen(),
    );
  }
}

class SupabaseGalleryScreen extends StatefulWidget {
  const SupabaseGalleryScreen({super.key});

  @override
  State<SupabaseGalleryScreen> createState() => _SupabaseGalleryScreenState();
}

class _SupabaseGalleryScreenState extends State<SupabaseGalleryScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _pickedImage;
  bool _isUploading = false;
  bool _isLoadingGallery = false;
  String? _uploadedUrl;
  List<String> _allImages = [];

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path);
      });
    }
  }

  Future<void> _uploadImage() async {
    if (_pickedImage == null) return;
    setState(() => _isUploading = true);
    final url = await SupaBaseStorage.uploadFile(_pickedImage!.path);
    setState(() {
      _uploadedUrl = url;
      _isUploading = false;
    });
    _loadAllImages();
  }

  Future<void> _loadAllImages() async {
    setState(() => _isLoadingGallery = true);
    final images = await SupaBaseStorage.getAllImages();
    setState(() {
      _allImages = images;
      _isLoadingGallery = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadAllImages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            const SizedBox(height: 15),

            _pickedImage != null
                ? Image.file(_pickedImage!, height: 120, fit: BoxFit.cover)
                : Container(
                    height: 120,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: const Center(
                      child: Icon(Icons.image, size: 80, color: Colors.grey),
                    ),
                  ),

            const SizedBox(height: 15),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo),
                  label: const Text("Pick Image"),
                ),
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : _uploadImage,
                  icon: const Icon(Icons.cloud_upload),
                  label: Text(_isUploading ? "Uploading..." : "Upload"),
                ),
              ],
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: _isLoadingGallery ? null : _loadAllImages,
              icon: const Icon(Icons.refresh),
              label: Text(_isLoadingGallery ? "Loading..." : "Load All Images"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: _isLoadingGallery
                  ? const Center(child: CircularProgressIndicator())
                  : _allImages.isEmpty
                  ? const Center(child: Text("No images found"))
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                          ),
                      itemCount: _allImages.length,
                      itemBuilder: (context, index) {
                        return Image.network(
                          _allImages[index],
                          fit: BoxFit.cover,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
