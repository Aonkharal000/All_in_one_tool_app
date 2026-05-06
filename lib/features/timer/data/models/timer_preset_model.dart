import 'package:hive/hive.dart';
import '../../domain/entities/timer_entity.dart';

// Is file ko generate karne ke liye: flutter pub run build_runner build
part 'timer_preset_model.g.dart';

@HiveType(typeId: 3) // Unique ID for Timer Presets
class TimerPresetModel extends TimerPresetEntity {

  @HiveField(0)
  @override
  final String title;

  @HiveField(1)
  @override
  final int durationInSeconds;

  @HiveField(2)
  @override
  final String iconPath;

  TimerPresetModel({
    required this.title,
    required this.durationInSeconds,
    required this.iconPath,
  }) : super(
    title: title,
    durationInSeconds: durationInSeconds,
    iconPath: iconPath,
  );

  // JSON handling agar aap API ya local assets se default presets load kar rahe hain
  factory TimerPresetModel.fromJson(Map<String, dynamic> json) {
    return TimerPresetModel(
      title: json['title'] ?? 'Custom Timer',
      durationInSeconds: json['durationInSeconds'] ?? 0,
      iconPath: json['iconPath'] ?? 'assets/icons/timer.png',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'durationInSeconds': durationInSeconds,
      'iconPath': iconPath,
    };
  }
}