import 'dart:io';
import '../models/response/compte_response.dart';
import '../models/response/solde_response.dart';
import '../models/response/transaction_response.dart';

class ConsoleViews {
  // ANSI escape codes for colors
  static const String reset = '\x1B[0m';
  static const String red = '\x1B[31m';
  static const String green = '\x1B[32m';
  static const String yellow = '\x1B[33m';
  static const String blue = '\x1B[34m';
  static const String magenta = '\x1B[35m';
  static const String cyan = '\x1B[36m';
  static const String white = '\x1B[37m';
  static const String bold = '\x1B[1m';
  void displayWelcome() {
    print('${cyan}${bold}=== BIENVENUE SUR OM PAY CONSOLE ===${reset}');
  }

  void displayAuthMenu() {
    print('\n${yellow}1. S\'inscrire${reset}');
    print('${yellow}2. Se connecter${reset}');
    print('${yellow}3. Quitter${reset}');
  }

  void displayMainMenu() {
    print('\n${blue}${bold}--- OM Pay Console ---${reset}');
    print('${green}1. Voir mon compte${reset}');
    print('${green}2. Voir solde${reset}');
    print('${green}3. Effectuer transaction${reset}');
    print('${green}4. Lister transactions${reset}');
    print('${green}5. Quitter${reset}');
  }

  void displayTransactionMenu() {
    print('\n${magenta}${bold}=== EFFECTUER UNE TRANSACTION ===${reset}');
    print('${cyan}Types disponibles:${reset}');
    print('${white}1. Transfert${reset}');
    print('${white}2. Paiement marchand${reset}');
    print('${white}3. Dépôt${reset}');
    print('${white}4. Retrait${reset}');
  }

  void displayInputPrompt(String prompt) {
    stdout.write('${bold}$prompt${reset}: ');
  }

  void displayGoodbye() {
    print('${green}Au revoir!${reset}');
  }

  void displayError(String message) {
    print('${red}Erreur: $message${reset}');
  }

  void displayInvalidChoice() {
    print('${red}Choix invalide.${reset}');
  }

  void pause() {
    print('${yellow}Appuyez sur Entrée pour continuer...${reset}');
    stdin.readLineSync();
  }

  // From AuthView
  void afficherInscription() {
    print('\n${cyan}${bold}=== INSCRIPTION OM PAY ===${reset}');
  }

  Map<String, String> saisirInformationsInscription() {
    stdout.write('Nom: ');
    String nom = stdin.readLineSync() ?? '';

    stdout.write('Prénom: ');
    String prenom = stdin.readLineSync() ?? '';

    stdout.write('Téléphone: ');
    String telephone = stdin.readLineSync() ?? '';

    stdout.write('Email: ');
    String email = stdin.readLineSync() ?? '';

    stdout.write('Code PIN (4 chiffres): ');
    String codePin = stdin.readLineSync() ?? '';

    return {
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
      'email': email,
      'codePin': codePin,
    };
  }

  void afficherErreurChampsObligatoires() {
    print('${red}Tous les champs sont obligatoires.${reset}');
  }

  void afficherInscriptionReussie(String email) {
    print('${green}Email envoyé à $email : Votre compte a été créé avec succès.${reset}');
  }

  void afficherConnexion() {
    print('\n${cyan}${bold}=== CONNEXION OM PAY ===${reset}');
  }

  Map<String, String> saisirInformationsConnexion() {
    stdout.write('Téléphone: ');
    String telephone = stdin.readLineSync() ?? '';

    stdout.write('Code PIN: ');
    String codePin = stdin.readLineSync() ?? '';

    return {
      'telephone': telephone,
      'codePin': codePin,
    };
  }

  void afficherErreurConnexion(String error) {
    print('${red}Erreur de connexion: $error${reset}');
  }

  void afficherConnexionReussie() {
    print('${green}Connexion réussie!${reset}');
  }

  void afficherErreur(String e) {
    print('${red}Erreur: $e${reset}');
  }

  // From CompteView
  void afficherCompte(CompteResponse compte) {
    print('\n${blue}${bold}=== MON COMPTE ===${reset}');
    print('${white}Nom: ${compte.nomComplet}${reset}');
    print('${white}Téléphone: ${compte.telephone}${reset}');
    print('${white}Email: ${compte.email}${reset}');
    print('${white}Numéro de compte: ${compte.numeroCompte}${reset}');
    print('${green}Solde: ${compte.solde} FCFA${reset}');
    if (compte.codeQr.isNotEmpty) {
      print('${magenta}Code QR: ${compte.codeQr}${reset}');
    }
    if (compte.transactions.isNotEmpty) {
      print('\n${yellow}--- DERNIÈRES TRANSACTIONS ---${reset}');
      // Afficher les 10 dernières
      final lastTransactions = compte.transactions.take(10).toList();
      for (var transaction in lastTransactions) {
        print('${cyan}Référence: ${transaction.reference} | Type: ${transaction.type} | Montant: ${transaction.montant} FCFA | Date: ${transaction.date} | Statut: ${transaction.statut}${reset}');
        if (transaction.expediteur != null) {
          print('${white}Expéditeur: ${transaction.expediteur}${reset}');
        }
        if (transaction.numeroDestinataire != null) {
          print('${white}Destinataire: ${transaction.numeroDestinataire}${reset}');
        }
      }
    }
  }

  void afficherSolde(SoldeResponse soldeData) {
    print('\n${blue}${bold}=== SOLDE ===${reset}');
    print('${white}Numéro de compte: ${soldeData.numeroCompte}${reset}');
    print('${green}Solde: ${soldeData.solde} FCFA${reset}');
  }

  // From TransactionView
  void afficherTransactions(List<TransactionResponse> transactions) {
    print('\n${blue}${bold}=== TRANSACTIONS ===${reset}');
    if (transactions.isEmpty) {
      print('${red}Aucune transaction trouvée.${reset}');
      return;
    }

    for (var transaction in transactions) {
      print('${yellow}---${reset}');
      print('${cyan}Référence: ${transaction.reference}${reset}');
      print('${cyan}Type: ${transaction.type}${reset}');
      print('${green}Montant: ${transaction.montant} FCFA${reset}');
      print('${cyan}Date: ${transaction.date}${reset}');
      print('${cyan}Statut: ${transaction.statut}${reset}');
      if (transaction.expediteur != null) {
        print('${white}Expéditeur: ${transaction.expediteur}${reset}');
      }
      if (transaction.numeroDestinataire != null) {
        print('${white}Destinataire: ${transaction.numeroDestinataire}${reset}');
      }
    }
  }

  // Additional for transaction input
  String? saisirTypeTransaction() {
    stdout.write('Choisissez le type (1-4): ');
    return stdin.readLineSync();
  }

  String? saisirNumeroTelephone() {
    stdout.write('Numéro de téléphone destinataire (+221...): ');
    return stdin.readLineSync();
  }

  String? saisirCodeMarchand() {
    stdout.write('Code marchand: ');
    return stdin.readLineSync();
  }

  String? saisirMontant() {
    stdout.write('Montant (FCFA): ');
    return stdin.readLineSync();
  }

  void afficherTransactionReussie() {
    print('${green}Transaction effectuée avec succès!${reset}');
  }

  void afficherNumeroTelephoneRequis() {
    print('${red}Numéro de téléphone requis.${reset}');
  }

  void afficherCodeMarchandRequis() {
    print('${red}Code marchand requis.${reset}');
  }

  void afficherMontantInvalide() {
    print('${red}Montant invalide.${reset}');
  }
}