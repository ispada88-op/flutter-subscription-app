part of 'ai_advisor_cubit.dart';

abstract class AiAdvisorState {}

class AiAdvisorInitial extends AiAdvisorState {}

class AiAdvisorLoading extends AiAdvisorState {}

class AiAdvisorSuccess extends AiAdvisorState {
  final String advice;
  AiAdvisorSuccess({required this.advice});
}

class AiAdvisorError extends AiAdvisorState {
  final String message;
  AiAdvisorError({required this.message});
}