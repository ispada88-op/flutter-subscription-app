import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/accounting/data/repositories/accounting_repository.dart';
import 'features/accounting/data/sources/local_data_source.dart';
import 'features/accounting/presentation/cubit/accounting_cubit.dart';
import 'features/accounting/presentation/cubit/ai_auditor_cubit.dart';
import 'features/accounting/presentation/pages/accounting_page.dart';

void main() {
  // التأكد من تهيئة روابط فلاتر مع النظام
  WidgetsFlutterBinding.ensureInitialized();
  
  // إنشاء كائنات البيانات (بدون استدعاء دالة init غير الموجودة)
  final localDataSource = LocalDataSource();
  final repository = AccountingRepository(localDataSource);

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final AccountingRepository repository;
  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AccountingCubit(repository)..loadRecords(),
        ),
        BlocProvider(
          create: (context) => AiAuditorCubit(repository),
        ),
      ],
      child: MaterialApp(
        title: 'المحاسب المالي',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const AccountingPage(),
      ),
    );
  }
}