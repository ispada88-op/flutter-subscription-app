import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'features/subscriptions/data/datasources/ai_advisor_remote_data_source.dart';
import 'features/subscriptions/data/repositories/subscription_repository_impl.dart';
import 'features/subscriptions/domain/repositories/subscription_repository.dart';
import 'features/subscriptions/domain/usecases/get_ai_advice.dart';
import 'features/subscriptions/presentation/cubit/ai_advisor_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Cubit
  sl.registerFactory(() => AiAdvisorCubit(getAiAdvice: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetAiAdvice(sl()));

  // Repository
  sl.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<AiAdvisorRemoteDataSource>(
    () => AiAdvisorRemoteDataSourceImpl(dio: sl()),
  );

  // External
  sl.registerLazySingleton(() => Dio());
}
