import 'transaction.dart';

class Compte {
  final String id;
  final String idClient;
  final String numeroCompte;
  final String type;
  final String dateCreation;
  final String statut;
  final Map<String, dynamic>? metadata;
  final String? codeQr;
  final String? nom;
  final String? prenom;
  final String? telephone;
  final double solde;
  final List<Transaction>? transactions;

  Compte({
    required this.id,
    required this.idClient,
    required this.numeroCompte,
    required this.type,
    required this.dateCreation,
    required this.statut,
    this.metadata,
    this.codeQr,
    this.nom,
    this.prenom,
    this.telephone,
    this.transactions,
    this.solde = 0.0,
  });

  factory Compte.fromJson(Map<String, dynamic> json) {
    return Compte(
      id: json['id'],
      idClient: json['id_client'],
      numeroCompte: json['numero_compte'],
      type: json['type'],
      dateCreation: json['date_creation'],
      statut: json['statut'],
      metadata: json['metadata'],
      codeQr: json['code_qr'],
      nom: json['nom'],
      prenom: json['prenom'],
      telephone: json['telephone'],
      transactions: json['transactions'] != null
          ? (json['transactions'] as List).map((t) => Transaction.fromJson(t)).toList()
          : null,
      solde: json['solde'] != null ? double.parse(json['solde'].toString()) : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_client': idClient,
      'numero_compte': numeroCompte,
      'type': type,
      'date_creation': dateCreation,
      'statut': statut,
      'metadata': metadata,
      'code_qr': codeQr,
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
      'transactions': transactions?.map((t) => t.toJson()).toList() ?? [],
      'solde': solde,
    };
  }

  Compte copyWith({
    String? id,
    String? idClient,
    String? numeroCompte,
    String? type,
    String? dateCreation,
    String? statut,
    Map<String, dynamic>? metadata,
    String? codeQr,
    String? nom,
    String? prenom,
    String? telephone,
    double? solde,
    List<Transaction>? transactions,
  }) {
    return Compte(
      id: id ?? this.id,
      idClient: idClient ?? this.idClient,
      numeroCompte: numeroCompte ?? this.numeroCompte,
      type: type ?? this.type,
      dateCreation: dateCreation ?? this.dateCreation,
      statut: statut ?? this.statut,
      metadata: metadata ?? this.metadata,
      codeQr: codeQr ?? this.codeQr,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      telephone: telephone ?? this.telephone,
      transactions: transactions ?? this.transactions,
      solde: solde ?? this.solde,
    );
  }
}