class TransactionRequest {
  final String type;
  final double montantTransaction;

  TransactionRequest({
    required this.type,
    required this.montantTransaction,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'montant_transaction': montantTransaction,
    };
  }
}