import '../core/api_service.dart';
import '../core/base_url.dart';
import '../models/api_response.dart';
import '../models/response/compte_response.dart';
import '../models/response/solde_response.dart';
import '../console/console.dart';

class CompteService {
  Future<ApiResponse<CompteResponse>> getMonCompte() async {
    try {
      final response = await ApiService.get(BaseUrl.monCompte);
      final apiResponse = ApiResponse<CompteResponse>.fromJson(
        response,
        (data) => CompteResponse.fromJson(data as Map<String, dynamic>),
      );

      if (!apiResponse.success) {
        print('Erreur: ${apiResponse.message}');
      }

      return apiResponse;
    } catch (e) {
      print('Erreur: $e');
      return ApiResponse<CompteResponse>(
        success: false,
        message: e.toString(),
      );
    }
  }

  Future<ApiResponse<SoldeResponse>> getSolde(String numeroCompte) async {
    try {
      final response = await ApiService.get(BaseUrl.solde(numeroCompte));
      final apiResponse = ApiResponse<SoldeResponse>.fromJson(
        response,
        (data) => SoldeResponse.fromJson(data as Map<String, dynamic>),
      );

      if (!apiResponse.success) {
        print('Erreur: ${apiResponse.message}');
      }

      return apiResponse;
    } catch (e) {
      print('Erreur: $e');
      return ApiResponse<SoldeResponse>(
        success: false,
        message: e.toString(),
      );
    }
  }

}