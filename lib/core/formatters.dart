import 'package:flutter/material.dart';

import 'constants.dart';
import 'strings.dart';

const _compactBase = 1000;
const _suffixes = ['', 'K', 'M', 'B', 'T'];

String formatCoins(double coins) {
  if (!coins.isFinite || coins <= 0) return '0';
  var value = coins.floorToDouble();
  if (value < _compactBase) return value.toStringAsFixed(0);

  var group = 0;
  do {
    value /= _compactBase;
    group++;
  } while (value >= _compactBase);

  if ((value * 10).round() == _compactBase * 10) {
    value = 1;
    group++;
  }
  final suffix =
      group < _suffixes.length ? _suffixes[group] : _extraSuffix(group);
  return '${_trimDecimal(value.toStringAsFixed(1))}$suffix';
}

String _extraSuffix(int group) {
  const alphabet = 'abcdefghijklmnopqrstuvwxyz';
  var number = group - _suffixes.length + alphabet.length + 1;
  var result = '';
  while (number > 0) {
    number--;
    result = '${alphabet[number % alphabet.length]}$result';
    number ~/= alphabet.length;
  }
  return result;
}

String _trimDecimal(String number) =>
    number.endsWith('.0') ? number.substring(0, number.length - 2) : number;

String formatRate(double rate) => rate < _compactBase
    ? _trimDecimal(rate.toStringAsFixed(1))
    : formatCoins(rate);

String groupDigits(int number) => number
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '\u00a0');

String formatDuration(int totalSeconds) {
  final minutes = totalSeconds ~/ Duration.secondsPerMinute;
  final seconds = totalSeconds % Duration.secondsPerMinute;
  return '${_pad(minutes)}:${_pad(seconds)}';
}

String formatAwayTime(Duration duration) => AppStrings.offlineTime(
      duration.inHours,
      _pad(duration.inMinutes % Duration.minutesPerHour),
    );

String _pad(int value) => value.toString().padLeft(2, '0');

String localDateKey(DateTime time) =>
    '${time.year}-${_pad(time.month)}-${_pad(time.day)}';

String normalizeCatName(String input) {
  final name = input
      .trim()
      .characters
      .take(GameConstants.maxNameLength)
      .toString()
      .trimRight();
  return name.isEmpty ? AppStrings.catNameHint : name;
}
