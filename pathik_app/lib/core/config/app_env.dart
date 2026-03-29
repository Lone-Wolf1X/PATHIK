enum AppEnv { dev, beta, prod }

extension AppEnvExtension on AppEnv {
  String get name {
    switch (this) {
      case AppEnv.dev:
        return 'dev';
      case AppEnv.beta:
        return 'beta';
      case AppEnv.prod:
        return 'prod';
    }
  }

  bool get isDev => this == AppEnv.dev;
  bool get isBeta => this == AppEnv.beta;
  bool get isProd => this == AppEnv.prod;
  bool get isRelease => this == AppEnv.beta || this == AppEnv.prod;
}
