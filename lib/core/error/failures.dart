abstract class Failure {
  final String message;
  Failure(this.message);
}

// خطأ خاص بفشل الاتصال بالخادم أو Ollama
class ServerFailure extends Failure {
  ServerFailure(String message) : super(message);
}

// خطأ خاص ببيانات المستخدم أو التنسيق
class CacheFailure extends Failure {
  CacheFailure(String message) : super(message);
}