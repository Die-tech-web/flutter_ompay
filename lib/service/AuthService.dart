import '../core/api_service.dart';
import '../core/base_url.dart';
import '../models/api_response.dart';
import '../models/request/register_request.dart';
import '../models/request/login_request.dart';
import '../models/response/register_response.dart';
import '../models/response/login_response.dart';

class AuthService {
  Future<ApiResponse<RegisterResponse>> register(Map<String, String> data) async {
    final request = RegisterRequest(
      nom: data['nom']!,
      prenom: data['prenom']!,
      telephone: data['telephone']!,
      email: data['email']!,
      // accept both keys 'code_pin' and 'codePin'
      codePin: data['code_pin'] ?? data['codePin'] ?? '',
    );

    try {
      final response = await ApiService.post(BaseUrl.register, request.toJson());
      final apiResponse = ApiResponse<RegisterResponse>.fromJson(
        response,
        (data) => RegisterResponse.fromJson(data as Map<String, dynamic>),
      );

      return apiResponse;
    } catch (e) {
      return ApiResponse<RegisterResponse>(success: false, message: e.toString());
    }
  }

  Future<ApiResponse<LoginResponse>> login(Map<String, String> data) async {
    final request = LoginRequest(
      telephone: data['telephone']!,
      // accept both keys 'code_pin' and 'codePin'
      codePin: data['code_pin'] ?? data['codePin'] ?? '',
    );

    try {
      final response = await ApiService.post(BaseUrl.login, request.toJson());
      final apiResponse = ApiResponse<LoginResponse>.fromJson(
        response,
        (data) => LoginResponse.fromJson(data as Map<String, dynamic>),
      );

      if (apiResponse.success && apiResponse.data != null && apiResponse.data!.accessToken != null) {
        String token = apiResponse.data!.accessToken!;
        ApiService.setToken(token);
      }

      return apiResponse;
    } catch (e) {
      return ApiResponse<LoginResponse>(success: false, message: e.toString());
    }
  }
}

