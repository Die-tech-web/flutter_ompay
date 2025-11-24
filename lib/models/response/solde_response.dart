class SoldeResponse {
  final String numeroCompte;
  final double solde;

  SoldeResponse({
    required this.numeroCompte,
    required this.solde,
  });

  factory SoldeResponse.fromJson(Map<String, dynamic> json) {
    return SoldeResponse(
      numeroCompte: json['numero_compte'] ?? '',
      solde: json['solde'] != null ? double.parse(json['solde'].toString()) : 0.0,
    );
  }
}