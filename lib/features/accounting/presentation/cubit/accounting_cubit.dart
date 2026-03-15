import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_record_entity.dart';
import '../../domain/repositories/i_accounting_repository.dart';
import 'accounting_state.dart';

class AccountingCubit extends Cubit<AccountingState> {
  final IAccountingRepository repository;

  AccountingCubit(this.repository) : super(AccountingInitial());

  // تحميل السجلات من قاعدة البيانات عند فتح التطبيق
  Future<void> loadRecords() async {
    emit(AccountingLoading());
    try {
      final records = await repository.getRecords();
      emit(AccountingLoaded(records: records));
    } catch (e) {
      emit(AccountingError(message: "فشل تحميل البيانات: $e"));
    }
  }

  // إضافة سجل جديد مع الحفظ الفوري في SQLite
  Future<void> addRecord(FinancialRecordEntity record) async {
    final currentState = state;
    if (currentState is AccountingLoaded) {
      try {
        await repository.saveRecord(record);
        final updatedRecords = List<FinancialRecordEntity>.from(currentState.records)..add(record);
        emit(AccountingLoaded(records: updatedRecords));
      } catch (e) {
        emit(AccountingError(message: "حدث خطأ أثناء الحفظ: $e"));
      }
    }
  }

  // حذف سجل من قاعدة البيانات والواجهة
  Future<void> deleteRecord(String id) async {
    final currentState = state;
    if (currentState is AccountingLoaded) {
      try {
        await repository.deleteRecord(id);
        final updatedRecords = currentState.records.where((r) => r.id != id).toList();
        emit(AccountingLoaded(records: updatedRecords));
      } catch (e) {
        emit(AccountingError(message: "فشل حذف السجل: $e"));
      }
    }
  }
}