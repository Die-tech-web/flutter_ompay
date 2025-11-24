import 'dart:io';
import '../di.dart';
import '../service/AuthService.dart';
import '../service/CompteService.dart';
import '../service/TransactionService.dart';
import '../core/api_service.dart';
import '../models/api_response.dart';
import 'console.dart';
import '../validation/AuthValidation.dart';
import '../validation/TransactionValidation.dart';

class ConsoleService {
  final AuthService authService = getIt<AuthService>();
  final CompteService compteService = getIt<CompteService>();
  final TransactionService transactionService = getIt<TransactionService>();

  Future<void> registerAccount() async {
    ConsoleViews consoleViews = ConsoleViews();
    consoleViews.afficherInscription();

    final data = consoleViews.saisirInformationsInscription();

    String? validationError = AuthValidation.validateRegistrationData(data);
    if (validationError != null) {
      consoleViews.afficherErreurChampsObligatoires();
      return;
    }

    final apiResponse = await authService.register(data);

    if (apiResponse.success) {
      consoleViews.afficherInscriptionReussie(data['email']!);
    } else {
      consoleViews.afficherErreur(apiResponse.message);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> login() async {
    ConsoleViews consoleViews = ConsoleViews();
    consoleViews.afficherConnexion();

    final data = consoleViews.saisirInformationsConnexion();

    String? validationError = AuthValidation.validateLoginData(data);
    if (validationError != null) {
      consoleViews.afficherErreur(validationError);
      return ApiResponse<Map<String, dynamic>>(success: false, message: validationError);
    }

    final apiResponse = await authService.login(data);

    if (apiResponse.success) {
      consoleViews.afficherConnexionReussie();
    } else {
      consoleViews.afficherErreurConnexion(apiResponse.message);
    }

    // Convert to Map for backward compatibility with ConsoleApp
    return ApiResponse<Map<String, dynamic>>(
      success: apiResponse.success,
      message: apiResponse.message,
      data: apiResponse.data?.toJson(),
    );
  }

  Future<void> logout() async {
    ApiService.clearToken();
    print('Déconnexion réussie. Au revoir!');
  }

  Future<void> viewAccount() async {
    final apiResponse = await compteService.getMonCompte();
    if (apiResponse.success && apiResponse.data != null) {
      ConsoleViews().afficherCompte(apiResponse.data!);
    } else {
      ConsoleViews().displayError(apiResponse.message.isNotEmpty
          ? apiResponse.message
          : 'Impossible de récupérer les informations du compte.');
    }
  }

  Future<void> checkBalance(String numeroCompte) async {
    final apiResponse = await compteService.getSolde(numeroCompte);
    if (apiResponse.success && apiResponse.data != null) {
      ConsoleViews().afficherSolde(apiResponse.data!);
    } else {
      ConsoleViews().displayError(apiResponse.message.isNotEmpty
          ? apiResponse.message
          : 'Impossible de récupérer le solde.');
    }
  }

  Future<void> transactionHistory(String numeroCompte) async {
    final apiResponse = await transactionService.getTransactions(numeroCompte);
    if (apiResponse.success && apiResponse.data != null) {
      ConsoleViews().afficherTransactions(apiResponse.data!);
    } else {
      ConsoleViews().displayError(apiResponse.message.isNotEmpty
          ? apiResponse.message
          : 'Impossible de récupérer l\'historique des transactions.');
    }
  }

  Future<void> effectuerTransaction(String numeroCompte) async {
    ConsoleViews consoleViews = ConsoleViews();
    consoleViews.displayTransactionMenu();

    String? choixType = consoleViews.saisirTypeTransaction();

    String type;
    Map<String, dynamic> data = {};

    switch (choixType) {
      case '1':
        type = 'transfert';
        String? numeroTelephone = consoleViews.saisirNumeroTelephone();
        data['numero_telephone'] = numeroTelephone!;
        break;
      case '2':
        type = 'paiement';
        String? codeMarchand = consoleViews.saisirCodeMarchand();
        data['code_marchand'] = codeMarchand!;
        break;
      case '3':
        type = 'depot';
        break;
      case '4':
        type = 'retrait';
        break;
      default:
        consoleViews.displayInvalidChoice();
        return;
    }

    String? montantStr = consoleViews.saisirMontant();
    double? montant = double.tryParse(montantStr ?? '');
    data['montant_transaction'] = montant!;

    String? validationError = TransactionValidation.validateTransactionData(type, data);
    if (validationError != null) {
      consoleViews.displayError(validationError);
      return;
    }

    final apiResponse = await transactionService.effectuerTransaction(numeroCompte, type, data);

    if (apiResponse.success) {
      consoleViews.afficherTransactionReussie();
    } else {
      consoleViews.displayError(apiResponse.message);
    }
  }
}

class ConsoleApp {
  late final ConsoleService consoleService = ConsoleService();

  Future<void> run() async {
    ConsoleViews().displayWelcome();

    // Phase d'authentification
    String? token;
    while (token == null) {
      ConsoleViews().displayAuthMenu();
      String? choice = _getUserInput('Votre choix');
      if (choice == null) continue;

      switch (choice) {
        case '1':
          await consoleService.registerAccount();
          break;
        case '2':
          final loginResponse = await consoleService.login();
          if (loginResponse.success && loginResponse.data != null) {
            token = loginResponse.data!['access_token'];
          }
          break;
        case '3':
          ConsoleViews().displayGoodbye();
          return;
        default:
          ConsoleViews().displayInvalidChoice();
      }
      ConsoleViews().pause();
    }

    // Récupérer les informations du compte pour le menu
    String numeroCompte = '';
    final apiResponse = await consoleService.compteService.getMonCompte();
    if (apiResponse.success && apiResponse.data != null) {
      numeroCompte = apiResponse.data!.numeroCompte;
    } else {
      ConsoleViews().displayError(apiResponse.message.isNotEmpty
          ? apiResponse.message
          : 'Impossible de récupérer les informations du compte.');
      return;
    }

    // Menu principal
    while (true) {
      ConsoleViews().displayMainMenu();
      String? choice = _getUserInput('Votre choix');
      if (choice == null) continue;

      switch (choice) {
        case '1':
          await consoleService.viewAccount();
          break;
        case '2':
          await consoleService.checkBalance(numeroCompte);
          break;
        case '3':
          await consoleService.effectuerTransaction(numeroCompte);
          break;
        case '4':
          await consoleService.transactionHistory(numeroCompte);
          break;
        case '5':
          await consoleService.logout();
          return;
        default:
          ConsoleViews().displayInvalidChoice();
      }
      ConsoleViews().pause();
    }
  }

  String? _getUserInput(String prompt) {
    ConsoleViews().displayInputPrompt(prompt);
    return stdin.readLineSync();
  }
}