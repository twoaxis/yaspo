String? validateName(String? input, {bool isSubmitted = true}) {
  if (!isSubmitted) return null;

  if (input == null || input.trim().isEmpty) {
    return 'Name is required.';
  }
  var nameRegex = RegExp(r'^[a-zA-Z\s]+$');

  if (!nameRegex.hasMatch(input)) {
    return 'Name can contain letters only.';
  }
  if (input.trim().length < 2) {
    return 'Name must be at least 2 characters.';
  }

  return null;
}
String? validateEmail(String? input, {bool isSubmitted = true}) {
  if (!isSubmitted) return null;
  
  if (input == null || input.isEmpty) {
    return 'Email address is required.';
  }
  
  var emailRegex = RegExp(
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
String? validateConfirmPassword(
    String? input,
    String password, {
      bool isSubmitted = true,
    }) {
  if (!isSubmitted) return null;

  if (input == null || input.isEmpty) {
    return 'Confirm password is required.';
  }

  if (input != password) {
    return 'Passwords do not match.';
  }

  return null;
}
