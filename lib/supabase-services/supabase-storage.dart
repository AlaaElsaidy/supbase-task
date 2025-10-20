import 'dart:io';
import 'package:supabase/supabase.dart';

class SupaBaseStorage {
  static late SupabaseClient _supabase;

  static const String _supabaseUrl = "https://acttkwzrxstmhuqxtmjy.supabase.co";
  static const String _supabaseKey =
      "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFjdHRrd3pyeHN0bWh1cXh0bWp5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA4MTY0ODQsImV4cCI6MjA3NjM5MjQ4NH0.WwO1CroXSE6HFnNuOE8QPO_bsZdl2qBhW28PMZJp2Dk";

  static void init() {
    _supabase = SupabaseClient(_supabaseUrl, _supabaseKey);
  }

  static Future<String?> uploadFile(String path) async {
    try {
      final file = File(path);
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";

      final result = await _supabase.storage
          .from('images')
          .upload(fileName, file);

      final publicUrl = _supabase.storage.from('images').getPublicUrl(fileName);
      print('Uploaded: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('Upload exception: $e');
      return null;
    }
  }

  static Future<List<String>> getAllImages() async {
    try {
      final response = await _supabase.storage.from('images').list();

      if (response.isEmpty) {
        print("No images found in bucket.");
        return [];
      }

      final urls = response.map((file) {
        return _supabase.storage.from('images').getPublicUrl(file.name);
      }).toList();

      return urls;
    } catch (e) {
      print("Fetch images exception: $e");
      return [];
    }
  }
}
