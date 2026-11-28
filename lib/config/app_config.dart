class AppConfig {
  // Desenvolvimento local: o backend Spring Boot roda nesta máquina.
  static const String baseUrl = 'http://localhost:8080';

  // Timeout padrão para requisições HTTP
  static const Duration timeout = Duration(seconds: 10);
}
