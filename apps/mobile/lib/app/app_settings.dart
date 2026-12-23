import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettings {
  const AppSettings({this.redMode = false, this.reduceMotion = false});
  final bool redMode;
  final bool reduceMotion;
  AppSettings copyWith({bool? redMode, bool? reduceMotion}) => AppSettings(
    redMode: redMode ?? this.redMode,
    reduceMotion: reduceMotion ?? this.reduceMotion,
  );
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();
  void setRedMode(bool value) => state = state.copyWith(redMode: value);
  void setReduceMotion(bool value) =>
      state = state.copyWith(reduceMotion: value);
}
