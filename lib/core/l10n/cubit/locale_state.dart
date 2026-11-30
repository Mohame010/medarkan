import 'dart:ui';
import 'package:equatable/equatable.dart';

final class LocaleState extends Equatable {
  const LocaleState(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  @override
  List<Object?> get props => [locale];
}
