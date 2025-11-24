class LoginRequest {
  final String telephone;
  final String codePin;

  LoginRequest({
    required this.telephone,
    required this.codePin,
  });

  Map<String, dynamic> toJson() {
    return {
      'telephone': telephone,
      'code_pin': codePin,
    };
  }
}