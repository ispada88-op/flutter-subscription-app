import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/ai_advisor_cubit.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_entity.dart';

class AiAdvisorPage extends StatelessWidget {
  final List<Subscription> subscriptions;

  const AiAdvisorPage({super.key, required this.subscriptions});

  List<SubscriptionEntity> _toEntities(List<Subscription> subs) {
    return subs
        .map((s) => SubscriptionEntity(id: s.id, name: s.name, price: s.price, currency: s.currency))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تحليل المستشار الذكي'),
        centerTitle: true,
      ),
      body: BlocBuilder<AiAdvisorCubit, AiAdvisorState>(
        builder: (context, state) {
          if (state is AiAdvisorInitial) {
            return Center(
              child: ElevatedButton.icon(
                onPressed: () => context.read<AiAdvisorCubit>().analyzeSubscriptions(_toEntities(subscriptions)),
                icon: const Icon(Icons.analytics),
                label: const Text('ابدأ التحليل الآن'),
              ),
            );
          } else if (state is AiAdvisorLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('جاري التواصل مع Ollama للتحليل...'),
                ],
              ),
            );
          } else if (state is AiAdvisorLoaded) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.amber),
                        SizedBox(width: 8),
                        Text('نصيحة المستشار:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                      ],
                    ),
                    const Divider(),
                    Text(state.advice, style: const TextStyle(fontSize: 16, height: 1.5)),
                  ],
                ),
              ),
            );
          } else if (state is AiAdvisorError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(state.message, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}