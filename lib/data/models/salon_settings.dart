import 'package:flutter/material.dart';

class SalonSettings {
  const SalonSettings({
    this.salonName = 'Atelier Botánico',
    this.languageCode = 'es',
    this.themeMode = ThemeMode.light,
    this.openHour = 9,
    this.closeHour = 21,
    this.currencySymbol = '€',
  });

  final String salonName;
  final String languageCode;
  final ThemeMode themeMode;
  final int openHour;
  final int closeHour;
  final String currencySymbol;

  SalonSettings copyWith({
    String? salonName,
    String? languageCode,
    ThemeMode? themeMode,
    int? openHour,
    int? closeHour,
    String? currencySymbol,
  }) {
    return SalonSettings(
      salonName: salonName ?? this.salonName,
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      openHour: openHour ?? this.openHour,
      closeHour: closeHour ?? this.closeHour,
      currencySymbol: currencySymbol ?? this.currencySymbol,
    );
  }
}
