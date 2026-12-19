class Validators {
  static String? required(String? v, [String label = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email address';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    return v.length < 6 ? 'Password must be at least 6 characters' : null;
  }

  static String? confirmPassword(String? v, String original) =>
      v == original ? null : 'Passwords do not match';

  /// Times are stored as "HH:mm". Returns null when end is after start.
  static String? endAfterStart(String? start, String? end) {
    if (start == null || end == null) return 'Select a time';
    return end.compareTo(start) > 0 ? null : 'End time must be after start time';
  }
}
