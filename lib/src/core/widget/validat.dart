class MyValidators {
  static String? displayNameValidator(String? value) =>
      (value?.trim().length ?? 0) < 3
      ? 'Name must have at least 3 characters'
      : null;
  static String? emailValidator(String? value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Enter a valid email address';

  static String mobile(String input) {
    final digits = input
        .replaceAllMapped(
          RegExp(r'[٠-٩۰-۹]'),
          (m) => (m[0]!.codeUnitAt(0) & 15).toString(),
        )
        .replaceAll(RegExp(r'[\s()\-\u200e\u200f\u061c]'), '');
    return digits.replaceFirst(RegExp(r'^(?:\+20|0020|20)0?(?=1\d{9}$)'), '0');
  }

  static String? phoneValidator(String? value) =>
      RegExp(r'^01[0125][0-9]{8}$').hasMatch(mobile(value ?? ''))
      ? null
      : 'Enter an Egyptian mobile, e.g. 01000000000 or +20 1000000000';
  static String? passwordValidator(String? value) =>
      (value?.length ?? 0) >= 8 ? null : 'Use at least 8 characters';
}
