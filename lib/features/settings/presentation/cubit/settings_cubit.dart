import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repository, super.initial);

  final SettingsRepository _repository;

  Future<void> setTheme(AppThemePreference theme) async {
    await _repository.saveTheme(theme);
    emit(AppSettings(theme: theme, prayerReminders: state.prayerReminders));
  }
}
