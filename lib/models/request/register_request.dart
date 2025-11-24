class RegisterRequest {
  final String nom;
  final String prenom;
  final String telephone;
  final String email;
  final String codePin;

  RegisterRequest({
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.email,
    required this.codePin,
  });

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
      'email': email,
      'code_pin': codePin,
    };
  }
}