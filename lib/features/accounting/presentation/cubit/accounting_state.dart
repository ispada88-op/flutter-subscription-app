import '../../domain/entities/financial_record_entity.dart';

abstract class AccountingState {}

class AccountingInitial extends AccountingState {}

class AccountingLoading extends AccountingState {}

class AccountingLoaded extends AccountingState {
  final List<FinancialRecordEntity> records;

  AccountingLoaded({required this.records});

  // الحسابات تتم هنا تلقائياً لضمان الدقة وعدم تكرار الأخطاء
  double get totalIncome => records
      .where((r) => r.type == TransactionType.income)
      .fold(0, (sum, item) => sum + item.amount);

  double get totalExpense => records
      .where((r) => r.type == TransactionType.expense)
      .fold(0, (sum, item) => sum + item.amount);

  double get netBalance => totalIncome - totalExpense;
}

class AccountingError extends AccountingState {
  final String message;
  AccountingError({required this.message});
}