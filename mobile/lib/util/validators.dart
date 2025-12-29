String? validateEmail(String? input, {bool isSubmitted = true}) {
  if (!isSubmitted) return null;
  
  if (input == null || input.isEmpty) {
    return 'Email address is required.';
  }
  
  final emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  
  if (!emailRegex.hasMatch(input)) {
    return 'Please enter a valid email address.';
  }
  
  return null;
}

String? validatePassword(String? input, {bool isSubmitted = true}) {
  if (!isSubmitted) return null;

  if (input == null || input.isEmpty) {
    return 'Password is required.';
  }
  
  if (input.length < 6) {
    return 'Password must be at least 6 characters.';
  }
  
  return null;
}

String? validateRequired(String? input, String fieldName, {bool isSubmitted = true}) {
  if (!isSubmitted) return null;

  if (input == null || input.trim().isEmpty) {
    return '$fieldName is required.';
  }
  
  return null;
}
