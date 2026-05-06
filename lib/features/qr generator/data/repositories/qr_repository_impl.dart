import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart'; // Gal use kar rahe hain toh images ke liye best hai
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/entities/qr_entity.dart';
import '../../domain/repositories/qr_repository.dart';

class QRRepositoryImpl implements QRRepository {

  @override
  Future<String> generateQRCode(QREntity qrEntity) async {
    return qrEntity.content;
  }

  // --- FIX: UI se aane wale Screenshot Bytes ko save karne ke liye ---
  @override
  Future<bool> saveQRCodeImage(Uint8List imageBytes) async {
    try {
      // 1. Permission check karein
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        await Gal.requestAccess();
      }

      // 2. Direct bytes save karein (Screenshot se poora QR mil raha hai)
      await Gal.putImageBytes(imageBytes);
      return true;
    } catch (e) {
      debugPrint("Save Image Error: $e");
      return false;
    }
  }

  // --- FIX: UI se aane wale Screenshot Bytes ko share karne ke liye ---
  @override
  Future<void> shareQRCodeImage(Uint8List imageBytes) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/qr_share_${DateTime.now().millisecondsSinceEpoch}.png').create();
      await file.writeAsBytes(imageBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Generated via Atmospheric Utility QR',
      );
    } catch (e) {
      debugPrint("Share Image Error: $e");
    }
  }

  // Purane methods (Legacy support ke liye agar kahin use ho rahe hon)
  @override
  Future<bool> saveQRCode(String qrData) async => false;

  @override
  Future<void> shareQRCode(String qrData) async {}
}