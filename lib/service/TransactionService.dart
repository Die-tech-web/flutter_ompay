import '../core/api_service.dart';
import '../core/base_url.dart';
import '../models/api_response.dart';
import '../models/response/transaction_response.dart';
import '../console/console.dart';

class TransactionService {
  Future<ApiResponse<List<TransactionResponse>>> getTransactions(String numeroCompte) async {
    try {
      final response = await ApiService.get(BaseUrl.transactions(numeroCompte));
      final apiResponse = ApiResponse<List<TransactionResponse>>.fromJson(
        response,
        (data) => (data as List<dynamic>).map((json) => TransactionResponse.fromJson(json)).toList(),
      );

      if (!apiResponse.success) {
        print('Erreur: ${apiResponse.message}');
      }

      return apiResponse;
    } catch (e) {
      print('Erreur: $e');
      return ApiResponse<List<TransactionResponse>>(success: false, message: e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> effectuerTransaction(String numeroCompte, String type, Map<String, dynamic> data) async {
    // Format phone number for transfert
    if (type == 'transfert') {
      String numeroTelephone = data['numero_telephone'];
      if (!numeroTelephone.startsWith('+221')) {
        numeroTelephone = '+221$numeroTelephone';
      }
      data['numero_telephone'] = numeroTelephone;
    }

    data['type'] = type;

    try {
      // Some backends expect different key names for amount (e.g. "montant_transaction").
      // Ensure we provide both common variants so validation passes.
      if (data.containsKey('montant')) {
        data['montant_transaction'] = data['montant'];
      }

      final response = await ApiService.post(BaseUrl.effectuerTransaction(numeroCompte), data);
      final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
        response,
        (data) => data,
      );

      return apiResponse;
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(success: false, message: e.toString());
    }
  }

  void afficherTransactions(List<TransactionResponse> transactions) {
    ConsoleViews().afficherTransactions(transactions);
  }
}