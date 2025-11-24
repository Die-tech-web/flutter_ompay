import '../models/api_response.dart';

class TransactionValidation {
  static String? validateTransactionData(String type, Map<String, dynamic> data) {
    switch (type) {
      case 'transfert':
        String? numeroTelephone = data['numero_telephone'];
        if (numeroTelephone == null || numeroTelephone.isEmpty) {
          return 'Numéro de téléphone requis.';
        }
        break;
      case 'paiement':
        String? codeMarchand = data['code_marchand'];
        if (codeMarchand == null || codeMarchand.isEmpty) {
          return 'Code marchand requis.';
        }
        break;
      case 'depot':
      case 'retrait':
        // No additional data required
        break;
      default:
        return 'Type de transaction invalide.';
    }

    double? montant = data['montant_transaction'];
    if (montant == null || montant <= 0) {
      return 'Montant invalide.';
    }

    return null; // Valid
  }
}