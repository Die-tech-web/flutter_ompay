class RegisterResponse {
  final int? id;
  final String? nom;
  final String? prenom;
  final String? telephone;
  final String? email;
  final String? codePin;
  final String? createdAt;

  RegisterResponse({
    this.id,
    this.nom,
    this.prenom,
    this.telephone,
    this.email,
    this.codePin,
    this.createdAt,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      id: json['id'] as int?,
      nom: json['nom'] as String?,
      prenom: json['prenom'] as String?,
      telephone: json['telephone'] as String?,
      email: json['email'] as String?,
      codePin: json['code_pin'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
      'email': email,
      'code_pin': codePin,
      'created_at': createdAt,
    };
  }
}