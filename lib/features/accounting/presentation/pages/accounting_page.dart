import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_record_entity.dart';
import '../cubit/accounting_cubit.dart';
import '../cubit/accounting_state.dart';
import '../cubit/ai_auditor_cubit.dart';
import '../cubit/ai_auditor_state.dart';
import '../../../../core/services/export_service.dart';

class AccountingPage extends StatefulWidget {
  const AccountingPage({super.key});
  @override
  State<AccountingPage> createState() => _AccountingPageState();
}

class _AccountingPageState extends State<AccountingPage> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  TransactionType _selectedType = TransactionType.income;
  
  // إدارة الملفات المتعددة (Workspaces)
  String _selectedProfile = 'بوفيه';
  final List<String> _profiles = ['بوفيه', 'مشروعي الجانبي', 'مصاريف المنزل'];

  void _addRecord() {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (title.isNotEmpty && amount > 0) {
      final record = FinancialRecordEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        type: _selectedType,
        date: DateTime.now(),
        currency: 'SAR',
        profile: _selectedProfile, // ربط العملية بالملف النشط حالياً
      );
      context.read<AccountingCubit>().addRecord(record);
      _titleController.clear();
      _amountController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('المحاسب المالي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF1E293B), // أزرق داكن احترافي
        foregroundColor: Colors.white,
        actions: [
          BlocBuilder<AccountingCubit, AccountingState>(
            builder: (context, state) {
              if (state is AccountingLoaded) {
                // تصفية السجلات للملف النشط فقط للتصدير
                final profileRecords = state.records.where((r) => r.profile == _selectedProfile).toList();
                if (profileRecords.isNotEmpty) {
                  return IconButton(
                    icon: const Icon(Icons.table_chart_outlined),
                    tooltip: 'تصدير بيانات هذا الملف إلى إكسل',
                    onPressed: () async {
                      final path = await ExportService.exportToCSV(profileRecords);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('تم تصدير ملف "$_selectedProfile" بنجاح'),
                          backgroundColor: Colors.green.shade700,
                        ));
                      }
                    },
                  );
                }
              }
              return const SizedBox.shrink();
            },
          )
        ],
      ),
      body: BlocBuilder<AccountingCubit, AccountingState>(
        builder: (context, state) {
          if (state is AccountingLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF1E293B)));
          if (state is AccountingError) return Center(child: Text(state.message));
          
          if (state is AccountingLoaded) {
            // 1. تصفية البيانات حسب الملف النشط وترتيبها (الأحدث أولاً)
            final profileRecords = state.records.where((r) => r.profile == _selectedProfile).toList();
            profileRecords.sort((a, b) => b.date.compareTo(a.date));

            // 2. حساب إحصائيات الملف النشط فقط
            double profileIncome = profileRecords.where((r) => r.type == TransactionType.income).fold(0, (sum, item) => sum + item.amount);
            double profileExpense = profileRecords.where((r) => r.type == TransactionType.expense).fold(0, (sum, item) => sum + item.amount);
            double profileNet = profileIncome - profileExpense;
            
            // 3. حساب نسب الرسم البياني الشريطي
            double totalVolume = profileIncome + profileExpense;
            int incomeFlex = totalVolume == 0 ? 1 : (profileIncome * 100).toInt();
            int expenseFlex = totalVolume == 0 ? 0 : (profileExpense * 100).toInt();

            return Column(
              children: [
                // شريط اختيار الملفات (Workspaces)
                Container(
                  width: double.infinity,
                  color: const Color(0xFF1E293B),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _profiles.map((profile) {
                        final isSelected = _selectedProfile == profile;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: ChoiceChip(
                            label: Text(profile, style: TextStyle(color: isSelected ? Colors.white : Colors.grey.shade400, fontWeight: FontWeight.bold)),
                            selected: isSelected,
                            selectedColor: Colors.teal.shade600,
                            backgroundColor: Colors.white.withOpacity(0.05),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedProfile = profile);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // لوحة الإحصائيات والرسم البياني الاحترافي
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))]),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStat('إيرادات الملف', profileIncome, Colors.green.shade700),
                                  Container(width: 1, height: 40, color: Colors.grey.shade200),
                                  _buildStat('مصروفات الملف', profileExpense, Colors.red.shade700),
                                  Container(width: 1, height: 40, color: Colors.grey.shade200),
                                  _buildStat('صافي الأرباح', profileNet, profileNet >= 0 ? Colors.teal.shade700 : Colors.red.shade900),
                                ],
                              ),
                              const SizedBox(height: 20),
                              // رسم بياني شريطي مدمج (Stacked Bar Chart)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('مؤشر السيولة للملف الحالي', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                                      Text('${totalVolume == 0 ? 0 : ((profileIncome/totalVolume)*100).toStringAsFixed(0)}% إيراد', style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 12,
                                    width: double.infinity,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: Colors.grey.shade200),
                                    child: Row(
                                      children: [
                                        Expanded(flex: incomeFlex, child: Container(decoration: BoxDecoration(color: Colors.green.shade500, borderRadius: BorderRadius.horizontal(right: const Radius.circular(6), left: expenseFlex == 0 ? const Radius.circular(6) : Radius.zero)))),
                                        Expanded(flex: expenseFlex, child: Container(decoration: BoxDecoration(color: Colors.red.shade400, borderRadius: BorderRadius.horizontal(left: const Radius.circular(6), right: incomeFlex == 0 ? const Radius.circular(6) : Radius.zero)))),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // منطقة إدخال البيانات المنظمة
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.teal.shade100, width: 1.5)),
                          child: Row(
                            children: [
                              Expanded(flex: 2, child: TextField(controller: _titleController, decoration: const InputDecoration(hintText: 'وصف العملية', border: InputBorder.none, hintStyle: TextStyle(fontSize: 14)))),
                              Container(width: 1, height: 30, color: Colors.grey.shade300, margin: const EdgeInsets.symmetric(horizontal: 8)),
                              Expanded(flex: 1, child: TextField(controller: _amountController, decoration: const InputDecoration(hintText: 'المبلغ', border: InputBorder.none, hintStyle: TextStyle(fontSize: 14)), keyboardType: TextInputType.number)),
                              Container(width: 1, height: 30, color: Colors.grey.shade300, margin: const EdgeInsets.symmetric(horizontal: 8)),
                              DropdownButtonHideUnderline(
                                child: DropdownButton<TransactionType>(
                                  value: _selectedType,
                                  icon: const Icon(Icons.arrow_drop_down, color: Colors.teal),
                                  items: [
                                    DropdownMenuItem(value: TransactionType.income, child: Text('إيراد', style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold, fontSize: 14))),
                                    DropdownMenuItem(value: TransactionType.expense, child: Text('مصروف', style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 14))),
                                  ],
                                  onChanged: (val) { if (val != null) setState(() => _selectedType = val); },
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: _addRecord,
                                child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.teal, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.add, color: Colors.white, size: 22)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // قائمة العمليات المفلترة
                        Expanded(
                          child: profileRecords.isEmpty 
                            ? Center(child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.folder_open, size: 48, color: Colors.grey.shade300),
                                  const SizedBox(height: 8),
                                  Text('لا توجد سجلات في ملف "$_selectedProfile"', style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
                                ],
                              ))
                            : ListView.builder(
                                itemCount: profileRecords.length,
                                itemBuilder: (context, index) {
                                  final r = profileRecords[index];
                                  final isIncome = r.type == TransactionType.income;
                                  return Card(
                                    elevation: 0,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                                    child: ListTile(
                                      leading: CircleAvatar(backgroundColor: isIncome ? Colors.green.shade50 : Colors.red.shade50, child: Icon(isIncome ? Icons.trending_up : Icons.trending_down, color: isIncome ? Colors.green : Colors.red, size: 20)),
                                      title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                      subtitle: Text('${r.date.year}-${r.date.month.toString().padLeft(2,'0')}-${r.date.day.toString().padLeft(2,'0')} | ${r.date.hour}:${r.date.minute.toString().padLeft(2,'0')}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('${r.amount} ${r.currency}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isIncome ? Colors.green.shade700 : Colors.red.shade700)),
                                          const SizedBox(width: 8),
                                          IconButton(icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20), onPressed: () => context.read<AccountingCubit>().deleteRecord(r.id)),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                        ),
                        const SizedBox(height: 8),
                        
                        // زر المدقق الذكي المخصص للملف
                        BlocBuilder<AiAuditorCubit, AiAuditorState>(
                          builder: (context, aiState) {
                            if (aiState is AiAuditorLoading) return const LinearProgressIndicator(color: Colors.teal);
                            if (aiState is AiAuditorLoaded) return Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blueGrey.shade200)), child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: const [Icon(Icons.psychology, color: Color(0xFF1E293B), size: 18), SizedBox(width: 8), Text('نصيحة qwen2.5:', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)))]),
                                const Divider(),
                                Text(aiState.advice, style: const TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold, height: 1.5, fontSize: 14)),
                              ],
                            ));
                            return ElevatedButton.icon(
                              onPressed: () {
                                if(profileIncome == 0 && profileExpense == 0) return; // منع التحليل للملفات الفارغة
                                context.read<AiAuditorCubit>().analyzeFinances(profileIncome, profileExpense, profileNet, profileRecords);
                              },
                              icon: const Icon(Icons.auto_awesome),
                              label: Text('تحليل الذكاء الاصطناعي لملف "$_selectedProfile"', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: const Color(0xFF1E293B), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStat(String label, double value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value.toStringAsFixed(1), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
      ],
    );
  }
}