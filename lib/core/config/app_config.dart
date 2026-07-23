import 'dart:io';

enum Environment { dev, prod }

class AppConfig {
  // Cambiar esta variable para alternar entre entornos
  static Environment environment = Environment.dev;

  static String get baseUrl {
    switch (environment) {
      case Environment.dev:
        // En iOS Simulator usar localhost, en Android usar 10.0.2.2
        if (Platform.isIOS) {
          return 'http://localhost/backend';
        }
        return 'http://10.0.2.2/backend';
      case Environment.prod:
        return 'https://reddyapp.tech/backend';
    }
  }
}
