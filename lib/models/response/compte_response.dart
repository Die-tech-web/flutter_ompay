import 'transaction_response.dart';

class CompteResponse {
  final String numeroCompte;
  final String nomComplet;
  final String telephone;
  final String email;
  final double solde;
  final String codeQr;
  final List<TransactionResponse> transactions;

  CompteResponse({
    required this.numeroCompte,
    required this.nomComplet,
    required this.telephone,
    required this.email,
    required this.solde,
    required this.codeQr,
    required this.transactions,
  });

  factory CompteResponse.fromJson(Map<String, dynamic> json) {
    return CompteResponse(
      numeroCompte: json['numero_compte'] ?? '',
      nomComplet: '${json['nom'] ?? ''} ${json['prenom'] ?? ''}'.trim(),
      telephone: json['telephone'] ?? '',
      email: json['email'] ?? '',
      solde: json['solde'] != null ? double.parse(json['solde'].toString()) : 0.0,
      codeQr: json['code_qr'] ?? '',
      transactions: (json['transactions'] as List<dynamic>?)?.map((t) => TransactionResponse.fromJson(t as Map<String, dynamic>)).toList() ?? [],
    );
  }
}