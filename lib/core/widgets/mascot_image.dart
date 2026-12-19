import 'package:flutter/material.dart';

/// Pose maskot tukang las (dipotong dari lembar maskot pada PRD).
enum MascotPose {
  thumbsUp('mascot_thumbs_up'),
  welding('mascot_welding'),
  armsCrossed('mascot_arms_crossed'),
  tablet('mascot_tablet'),
  laptop('mascot_laptop'),
  wrench('mascot_wrench'),
  backpack('mascot_backpack'),
  helmet('mascot_helmet');

  const MascotPose(this.fileName);

  final String fileName;

  /// Path aset gambar.
  String get assetPath => 'assets/images/$fileName.png';
}

/// Menampilkan gambar maskot dengan tinggi tertentu.
class MascotImage extends StatelessWidget {
  const MascotImage({super.key, required this.pose, this.height = 160});

  final MascotPose pose;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(pose.assetPath, height: height, fit: BoxFit.contain);
  }
}

/// Logo aplikasi (segitiga kuning-gelap).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 36});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/images/logo.png', height: height, fit: BoxFit.contain);
  }
}
