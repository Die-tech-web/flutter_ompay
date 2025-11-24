import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class Config {
  static String? _apiBaseUrl;

  static String get apiBaseUrl {
    _apiBaseUrl ??= _loadApiBaseUrl();
    return _apiBaseUrl!;
  }

  static String _loadApiBaseUrl() {
    // Pour le web, utiliser directement la valeur par défaut car Platform.environment n'est pas supporté
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }

    // Essayer de charger depuis les variables d'environnement
    final envVar = Platform.environment['API_BASE_URL'];
    if (envVar != null && envVar.isNotEmpty) {
      return envVar;
    }

    // Essayer de charger depuis le fichier .env
    try {
      final envFile = File('.env');
      if (envFile.existsSync()) {
        final lines = envFile.readAsLinesSync();
        for (final line in lines) {
          if (line.trim().isEmpty || line.startsWith('#')) continue;
          final parts = line.split('=');
          if (parts.length == 2 && parts[0].trim() == 'API_BASE_URL') {
            final value = parts[1].trim();
            if (value.isNotEmpty) {
              return value;
            }
          }
        }
      }
    } catch (e) {
      // En cas d'erreur, utiliser la valeur par défaut
      print('Erreur lors du chargement du fichier .env: $e');
    }

    // Valeur par défaut
    return 'http://localhost:8000/api';
  }

  static void initialize() {
    // Forcer le chargement lors de l'initialisation
    _apiBaseUrl = _loadApiBaseUrl();
  }
}