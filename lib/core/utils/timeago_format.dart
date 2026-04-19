import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' show ArMessages, EnMessages, LookupMessages;

/// `intl` / [DateFormat] locale id aligned with app language ([localeProvider]).
String intlDateLocaleId(Locale locale) {
  final code = locale.languageCode.toLowerCase();
  return code == 'ar' ? 'ar' : 'en';
}

final LookupMessages _kTimeagoEn = EnMessages();
final LookupMessages _kTimeagoAr = ArMessages();

/// Same branching as [timeago.format], but uses [LookupMessages] directly so we
/// never depend on the package global locale registry (avoids English fallback).
String _formatRelative(
  DateTime date,
  LookupMessages messages, {
  DateTime? clock,
  bool allowFromNow = false,
}) {
  final reference = clock ?? DateTime.now();
  var elapsed = reference.millisecondsSinceEpoch - date.millisecondsSinceEpoch;

  late final String prefix;
  late final String suffix;
  if (allowFromNow && elapsed < 0) {
    elapsed = date.isBefore(reference) ? elapsed : elapsed.abs();
    prefix = messages.prefixFromNow();
    suffix = messages.suffixFromNow();
  } else {
    prefix = messages.prefixAgo();
    suffix = messages.suffixAgo();
  }

  final num seconds = elapsed / 1000;
  final num minutes = seconds / 60;
  final num hours = minutes / 60;
  final num days = hours / 24;
  final num months = days / 30;
  final num years = days / 365;

  final String result;
  if (seconds < 45) {
    result = messages.lessThanOneMinute(seconds.round());
  } else if (seconds < 90) {
    result = messages.aboutAMinute(minutes.round());
  } else if (minutes < 45) {
    result = messages.minutes(minutes.round());
  } else if (minutes < 90) {
    result = messages.aboutAnHour(minutes.round());
  } else if (hours < 24) {
    result = messages.hours(hours.round());
  } else if (hours < 48) {
    result = messages.aDay(hours.round());
  } else if (days < 30) {
    result = messages.days(days.round());
  } else if (days < 60) {
    result = messages.aboutAMonth(days.round());
  } else if (days < 365) {
    result = messages.months(months.round());
  } else if (years < 2) {
    result = messages.aboutAYear(months.round());
  } else {
    result = messages.years(years.round());
  }

  return [prefix, result, suffix]
      .where((str) => str.isNotEmpty)
      .join(messages.wordSeparator());
}

/// Formats relative time for the app locale (English / Arabic) without relying
/// on [timeago] global [setLocaleMessages] registration.
String formatTimeAgo(DateTime date, Locale locale) {
  final messages =
      intlDateLocaleId(locale) == 'ar' ? _kTimeagoAr : _kTimeagoEn;
  return _formatRelative(date, messages);
}
