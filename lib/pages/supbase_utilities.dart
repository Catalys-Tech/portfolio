// lib/pages/supbase_utilities.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

final supabase = Supabase.instance.client;
final _uuid = const Uuid();

/// Upload bytes (web). Returns public URL.
Future<String> uploadBytesToSupabase(Uint8List bytes, String bucket, String prefix) async {
  final ext = '.jpg';
  final filename = '$prefix-${DateTime.now().millisecondsSinceEpoch}-${_uuid.v4()}$ext';
  final path = 'uploads/$filename';

  try {
    await supabase.storage.from(bucket).uploadBinary(path, bytes);
    final publicUrl = supabase.storage.from(bucket).getPublicUrl(path);
    return publicUrl;
  } catch (e) {
    throw Exception('Upload failed: $e');
  }
}

/// Upload File (mobile). Returns public URL.
Future<String> uploadFileToSupabase(File file, String bucket, String prefix) async {
  final parts = file.path.split('.');
  final ext = parts.length > 1 ? '.${parts.last}' : '.bin';
  final filename = '$prefix-${DateTime.now().millisecondsSinceEpoch}-${_uuid.v4()}$ext';
  final path = 'uploads/$filename';

  try {
    await supabase.storage.from(bucket).upload(path, file);
    final publicUrl = supabase.storage.from(bucket).getPublicUrl(path);
    return publicUrl;
  } catch (e) {
    throw Exception('Upload failed: $e');
  }
}