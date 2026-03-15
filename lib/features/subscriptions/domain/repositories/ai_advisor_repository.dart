import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/subscription.dart';

abstract class AiAdvisorRepository {
  /// تعريف الوظيفة: استقبال قائمة اشتراكات وإرجاع تحليل نصي أو فشل
  Future<Either<Failure, String>> analyzeSubscriptions(List<Subscription> subscriptions);
}