// Stub file for non-web platforms
// This file is used when dart:html is not available (iOS, Android, etc.)

class _Window {
  final localStorage = <String, String>{};
}

final window = _Window();
