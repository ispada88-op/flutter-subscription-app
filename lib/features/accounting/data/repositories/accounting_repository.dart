import 'dart:convert';
import 'dart:io';
import '../../domain/entities/financial_record_entity.dart';
import '../../domain/repositories/i_accounting_repository.dart';
import '../sources/local_data_source.dart';

class AccountingRepository implements IAccountingRepository {
  final LocalDataSource localDataSource;

  AccountingRepository(this.localDataSource);

  @override
  Future<void> deleteRecord(String id) async {
    // توجيه أمر الحذف لقاعدة البيانات الفعلية
    await localDataSource.deleteRecord(id);
  }

  @override
  Future<List<FinancialRecordEntity>> getRecords() async {
    // استرجاع السجلات من قاعدة البيانات الفعلية
    return await localDataSource.getRecords();
  }

  @override
  Future<void> saveRecord(FinancialRecordEntity record) async {
    // توجيه أمر الحفظ لقاعدة البيانات الفعلية
    await localDataSource.saveRecord(record);
  }

  @override
  Future<String> getAiAdvice(double income, double expense, double net, List<FinancialRecordEntity> records) async {
    try {
      final url = Uri.parse('http://127.0.0.1:11434/api/generate');
      
      String prompt = 'أنت مستشار مالي خبير. الإيرادات: $income، المصروفات: $expense، الصافي: $net. أعطني نصيحة مالية واحدة ومباشرة وقصيرة جداً (سطرين كحد أقصى) لتحسين الأرباح. أجب باللغة العربية فقط.';

      final requestBody = jsonEncode({
        "model": "qwen2.5",
        "prompt": prompt,
        "stream": false
      });

      final request = await HttpClient().postUrl(url);
      request.headers.set('Content-Type', 'application/json; charset=UTF-8');
      
      List<int> bodyBytes = utf8.encode(requestBody);
      request.headers.set('Content-Length', bodyBytes.length.toString());
      request.add(bodyBytes);
      
      final response = await request.close().timeout(const Duration(seconds: 60));
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody);
        return data['response'];
      } else {
        return 'فشل الاتصال بـ Ollama. كود الخطأ: ${response.statusCode}';
      }
    } catch (e) {
      return 'تعذر الوصول للمحرك المحلي: $e';
    }
  }
}