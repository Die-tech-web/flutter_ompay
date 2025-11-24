class AuthValidation {
  static String? validateRegistrationData(Map<String, String> data) {
    String nom = data['nom'] ?? '';
    String prenom = data['prenom'] ?? '';
    String telephone = data['telephone'] ?? '';
    String email = data['email'] ?? '';
    String codePin = data['codePin'] ?? '';

    if (nom.isEmpty || prenom.isEmpty || telephone.isEmpty || email.isEmpty || codePin.isEmpty) {
      return 'Champs obligatoires manquants';
    }

    // Additional validations can be added here, e.g., email format, phone format, etc.

    return null; // Valid
  }

  static String? validateLoginData(Map<String, String> data) {
    String telephone = data['telephone'] ?? '';
    String codePin = data['codePin'] ?? '';

    if (telephone.isEmpty || codePin.isEmpty) {
      return 'Téléphone et code PIN sont obligatoires.';
    }

    return null; // Valid
  }
}