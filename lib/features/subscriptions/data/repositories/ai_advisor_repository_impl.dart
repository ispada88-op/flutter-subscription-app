import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/repositories/ai_advisor_repository.dart';
import '../datasources/ai_advisor_remote_data_source.dart';

class AiAdvisorRepositoryImpl implements AiAdvisorRepository {
  final AiAdvisorRemoteDataSource remoteDataSource;

  AiAdvisorRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, String>> analyzeSubscriptions(List<Subscription> subscriptions) async {
    try {
      final entities = subscriptions
          .map((s) => SubscriptionEntity(id: s.id, name: s.name, price: s.price, currency: s.currency))
          .toList();
      final remoteAdvice = await remoteDataSource.getAIAdvice(entities);
      return Right(remoteAdvice);
    } catch (e) {
      // في حال حدوث أي خطأ في الاتصال أو المعالجة
      return Left(ServerFailure("فشل المستشار الذكي في تحليل بياناتك. تأكد من تشغيل خادم Ollama المحلي."));
    }
  }
}