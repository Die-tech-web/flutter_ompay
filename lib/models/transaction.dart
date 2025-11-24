class Transaction {
  final String id;
  final String compteId;
  final String type;
  final double montant;
  final String? libelle;
  final String? description;
  final String? numeroDestinataire;
  final String? codeMarchand;
  final String reference;
  final String dateTransaction;
  final String statut;
  final String? expediteur;

  Transaction({
    required this.id,
    required this.compteId,
    required this.type,
    required this.montant,
    this.libelle,
    this.description,
    this.numeroDestinataire,
    this.codeMarchand,
    required this.reference,
    required this.dateTransaction,
    required this.statut,
    this.expediteur,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      compteId: json['compte_id'],
      type: json['type'],
      montant: double.parse(json['montant'].toString()),
      libelle: json['libelle'],
      description: json['description'],
      numeroDestinataire: json['numero_destinataire'],
      codeMarchand: json['code_marchand'],
      reference: json['reference'],
      dateTransaction: json['date_transaction'],
      statut: json['statut'],
      expediteur: json['expediteur'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'compte_id': compteId,
      'type': type,
      'montant': montant,
      'libelle': libelle,
      'description': description,
      'numero_destinataire': numeroDestinataire,
      'code_marchand': codeMarchand,
      'reference': reference,
      'date_transaction': dateTransaction,
      'statut': statut,
      'expediteur': expediteur,
    };
  }
}