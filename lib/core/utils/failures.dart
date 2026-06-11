sealed class AppFailure {
  final String message;
  const AppFailure(this.message);
}

class NetworkFailure   extends AppFailure { const NetworkFailure()            : super('No internet connection.'); }
class FirestoreFailure extends AppFailure { const FirestoreFailure(super.msg); }
class VoiceFailure     extends AppFailure { const VoiceFailure(super.msg);    }
class GeminiFailure    extends AppFailure { const GeminiFailure(super.msg);   }
class UnknownFailure   extends AppFailure { const UnknownFailure()            : super('Something went wrong. Please try again.'); }
