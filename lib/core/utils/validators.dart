/// Input validation utilities.
class Validators {
  Validators._();

  /// Validate model name.
  static String? validateModelName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Model name is required';
    }
    if (value.length < 2) {
      return 'Model name must be at least 2 characters';
    }
    if (value.length > 100) {
      return 'Model name must be less than 100 characters';
    }
    return null;
  }

  /// Validate message content.
  static String? validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Message cannot be empty';
    }
    if (value.length > 10000) {
      return 'Message is too long (max 10,000 characters)';
    }
    return null;
  }

  /// Validate URL.
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return 'URL is required';
    }
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return 'Please enter a valid URL';
    }
    return null;
  }

  /// Validate file path.
  static String? validateFilePath(String? value) {
    if (value == null || value.isEmpty) {
      return 'File path is required';
    }
    // Basic path validation
    if (value.contains('..')) {
      return 'Invalid file path';
    }
    return null;
  }

  /// Validate positive integer.
  static String? validatePositiveInt(
    String? value, {
    String fieldName = 'Value',
  }) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    final parsed = int.tryParse(value);
    if (parsed == null) {
      return '$fieldName must be a number';
    }
    if (parsed <= 0) {
      return '$fieldName must be positive';
    }
    return null;
  }

  /// Validate percentage (0-100).
  static String? validatePercentage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Percentage is required';
    }
    final parsed = double.tryParse(value);
    if (parsed == null) {
      return 'Must be a valid number';
    }
    if (parsed < 0 || parsed > 100) {
      return 'Must be between 0 and 100';
    }
    return null;
  }
}
