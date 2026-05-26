/// Common input validation utilities
class Validators {
  /// Validates that a field is not empty
  static String? required(String? value, {String fieldName = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es requerido';
    }
    return null;
  }

  /// Validates email format
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'El email es requerido';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value)) return 'Email inválido';
    return null;
  }

  /// Validates that a value is a non-negative number
  static String? positiveNumber(String? value,
      {String fieldName = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es requerido';
    }
    final number = num.tryParse(value);
    if (number == null) return '$fieldName debe ser un número';
    if (number < 0) return '$fieldName debe ser positivo';
    return null;
  }

  /// Validates phone number format
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'El teléfono es requerido';
    if (value.replaceAll(RegExp(r'\D'), '').length < 7) {
      return 'Teléfono inválido';
    }
    return null;
  }

  /// Validates vehicle plate
  static String? plate(String? value) {
    if (value == null || value.trim().isEmpty) return 'La placa es requerida';
    if (value.trim().length < 4) return 'Placa inválida (mínimo 4 caracteres)';
    return null;
  }

  /// Validates password length
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'La contraseña es requerida';
    if (value.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
    return null;
  }
}
