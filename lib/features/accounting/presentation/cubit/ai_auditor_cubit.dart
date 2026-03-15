import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_record_entity.dart';
import '../../domain/repositories/i_accounting_repository.dart';
import 'ai_auditor_state.dart';
import 'dart:async';

class AiAuditorCubit extends Cubit<AiAuditorState> {
  final IAccountingRepository repository;

  AiAuditorCubit(this.repository) : super(AiAuditorInitial());

  Future<void> analyzeFinances(double income, double expense, double net, List<FinancialRecordEntity> records) async {
    print('--- بدء عملية التحليل الذكي ---');
    emit(AiAuditorLoading());

    try {
      final result = await repository.getAiAdvice(income, expense, net, records)
          .timeout(const Duration(seconds: 20));
      
      print('--- تم استلام الرد بنجاح ---');
      emit(AiAuditorLoaded(result));
    } on TimeoutException {
      print('--- خطأ: انتهت مهلة الانتظار (Timeout) ---');
      emit(AiAuditorError('خادم الذكاء الاصطناعي استغرق وقتاً طويلاً. تأكد من الإنترنت وحاول ثانية.'));
    } catch (e) {
      print('--- خطأ تقني: $e ---');
      emit(AiAuditorError('حدث خطأ أثناء الاتصال بالمدقق: $e'));
    }
  }
}
