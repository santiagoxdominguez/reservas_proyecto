class Validators {
  // ... tus demás validadores (email, requiredField, phone, etc.)

  static const String passwordHint =
      'Mínimo 8 caracteres, 1 mayúscula, 1 número y 1 carácter especial (ej. Contrasena123!)';

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es obligatoria';
    }
    if (value.length < 8) {
      return 'Debe tener al menos 8 caracteres';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Debe incluir al menos una letra mayúscula';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Debe incluir al menos un número';
    }
    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-+=/\\;\[\]~`]').hasMatch(value)) {
      return 'Debe incluir al menos un carácter especial (!@#\$%...)';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    if (value != originalPassword) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }
}