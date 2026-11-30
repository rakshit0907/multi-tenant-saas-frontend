String _titleCase(String? value) {
  if (value == null || value.trim().isEmpty) {
    return '';
  }

  return value
      .trim()
      .split(RegExp(r'[_\s]'))
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
      .join(' ');
}

String statusLabel(String? value) => _titleCase(value);
String priorityLabel(String? value) => _titleCase(value);
String roleLabel(String? value) => _titleCase(value);
