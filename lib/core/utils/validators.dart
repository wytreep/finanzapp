import '../constants/app_constants.dart';

class Validators {
  Validators._();

  // ───── Email ─────

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo electronico es obligatorio';
    }

    final trimmed = value.trim();

    // RFC 5322 simplified pattern
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$',
    );

    if (!emailRegex.hasMatch(trimmed)) {
      return 'Ingresa un correo electronico valido';
    }

    return null;
  }

  // ───── Password ─────

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contrasena es obligatoria';
    }

    if (value.length < 8) {
      return 'La contrasena debe tener al menos 8 caracteres';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Debe contener al menos una letra mayuscula';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Debe contener al menos una letra minuscula';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Debe contener al menos un numero';
    }

    return null;
  }

  /// Validates that a confirmation password matches the original.
  static String? confirmPassword(String? value, String original) {
    final baseError = password(value);
    if (baseError != null) return baseError;

    if (value != original) {
      return 'Las contrasenas no coinciden';
    }

    return null;
  }

  /// Simple non-empty password check (for login forms).
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contrasena es obligatoria';
    }
    return null;
  }

  // ───── Amount ─────

  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El monto es obligatorio';
    }

    // Allow comma as decimal separator
    final sanitised = value.trim().replaceAll(',', '.');

    final parsed = double.tryParse(sanitised);

    if (parsed == null) {
      return 'Ingresa un monto valido';
    }

    if (parsed <= 0) {
      return 'El monto debe ser mayor a cero';
    }

    if (parsed > AppConstants.maxTransactionAmount) {
      return 'El monto maximo es \$${AppConstants.maxTransactionAmount.toStringAsFixed(2)}';
    }

    // Ensure at most 2 decimal places
    final parts = sanitised.split('.');
    if (parts.length == 2 && parts[1].length > AppConstants.decimalDigits) {
      return 'Maximo ${AppConstants.decimalDigits} decimales permitidos';
    }

    return null;
  }

  /// Parses a user-entered amount string to a [double].
  /// Returns `null` when the input is not a valid number.
  static double? parseAmount(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final sanitised = value.trim().replaceAll(',', '.');
    return double.tryParse(sanitised);
  }

  // ───── Description ─────

  static String? description(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La descripcion es obligatoria';
    }

    if (value.trim().length < 2) {
      return 'La descripcion debe tener al menos 2 caracteres';
    }

    if (value.trim().length > AppConstants.maxDescriptionLength) {
      return 'Maximo ${AppConstants.maxDescriptionLength} caracteres';
    }

    return null;
  }

  /// Optional description — only validates length when a value is provided.
  static String? optionalDescription(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return description(value);
  }

  // ───── Generic Helpers ─────

  /// Validates that the field is not empty.
  static String? required(String? value, [String fieldName = 'Este campo']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es obligatorio';
    }
    return null;
  }

  /// Validates minimum length.
  static String? minLength(String? value, int min, [String? message]) {
    if (value == null || value.trim().length < min) {
      return message ?? 'Debe tener al menos $min caracteres';
    }
    return null;
  }

  /// Validates maximum length.
  static String? maxLength(String? value, int max, [String? message]) {
    if (value != null && value.trim().length > max) {
      return message ?? 'Maximo $max caracteres';
    }
    return null;
  }

  /// Validates a category name.
  static String? categoryName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre de la categoria es obligatorio';
    }

    if (value.trim().length > AppConstants.maxCategoryNameLength) {
      return 'Maximo ${AppConstants.maxCategoryNameLength} caracteres';
    }

    return null;
  }

  /// Validates a budget limit amount.
  static String? budgetLimit(String? value) {
    final amountError = amount(value);
    if (amountError != null) return amountError;
    return null;
  }
}
