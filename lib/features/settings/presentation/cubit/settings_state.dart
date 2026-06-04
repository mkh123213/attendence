class SettingsState {
  final bool isDark;
  final bool isArabic;

  const SettingsState({
    this.isDark = true,
    this.isArabic = false,
  });

  SettingsState copyWith({bool? isDark, bool? isArabic}) => SettingsState(
        isDark: isDark ?? this.isDark,
        isArabic: isArabic ?? this.isArabic,
      );
}
