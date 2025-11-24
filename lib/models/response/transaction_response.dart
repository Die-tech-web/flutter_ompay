class TransactionResponse {
  final String type;
  final double montant;
  final String date;
  final String statut;
  final String? expediteur;
  final String? numeroDestinataire;
  final String reference;

  TransactionResponse({
    required this.type,
    required this.montant,
    required this.date,
    required this.statut,
    this.expediteur,
    this.numeroDestinataire,
    required this.reference,
  });

  factory TransactionResponse.fromJson(Map<String, dynamic> json) {
    return TransactionResponse(
      type: json['type'] ?? '',
      montant: json['montant'] != null ? double.parse(json['montant'].toString()) : 0.0,
      date: json['date_transaction'] ?? '',
      statut: json['statut'] ?? '',
      expediteur: json['expediteur'],
      numeroDestinataire: json['numero_destinataire'],
      reference: json['reference'] ?? '',
    );
  }
}