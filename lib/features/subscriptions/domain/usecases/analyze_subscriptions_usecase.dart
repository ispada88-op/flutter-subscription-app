import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/subscription.dart';
import '../repositories/ai_advisor_repository.dart';

class AnalyzeSubscriptionsUseCase {
  final AiAdvisorRepository repository;

  AnalyzeSubscriptionsUseCase(this.repository);

  /// تنفيذ عملية التحليل عبر المستودع (Repository)
  Future<Either<Failure, String>> call(List<Subscription> subscriptions) async {
    return await repository.analyzeSubscriptions(subscriptions);
  }
}
