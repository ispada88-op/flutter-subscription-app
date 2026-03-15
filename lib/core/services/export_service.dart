import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import '../../features/accounting/domain/entities/financial_record_entity.dart';

class ExportService {
  static Future<String> exportToCSV(List<FinancialRecordEntity> records) async {
    StringBuffer buffer = StringBuffer();
    
    // العناوين
    buffer.writeln('ID,Title,Amount,Type,Date,Currency');
    
    for (var r in records) {
      String cleanTitle = r.title.replaceAll('"', '""');
      String id = 'ID_${r.id.split('.')[0].replaceAll(':', '-')}';
      String date = r.date.toString().split(' ')[0];
      buffer.writeln('$id,"$cleanTitle",${r.amount},${r.type.name},$date,${r.currency}');
    }
    
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/buffet_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);

    // تحويل النص إلى بايتات UTF-8
    final bytes = utf8.encode(buffer.toString());
    
    // حقن علامة BOM (0xEF, 0xBB, 0xBF) يدوياً في بداية مصفوفة البايتات
    // هذا يضمن لبرنامج إكسيل أن الملف هو UTF-8 حقيقي
    final bom = [0xEF, 0xBB, 0xBF];
    await file.writeAsBytes([...bom, ...bytes]);
    
    return path;
  }
}
