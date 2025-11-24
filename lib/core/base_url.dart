import 'config.dart';

class BaseUrl {
  static String get api => Config.apiBaseUrl;

  static const String register = "/register";
  static const String login = "/login";

  static const String monCompte = "/mon-compte";
  static String solde(String numeroCompte) => "/comptes/$numeroCompte/solde";
  static String transactions(String numeroCompte) => "/comptes/$numeroCompte/transactions";
  static String effectuerTransaction(String numeroCompte) => "/comptes/$numeroCompte/transactions";
}