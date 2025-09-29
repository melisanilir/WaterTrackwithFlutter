import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_data.dart';

class GorevPage extends StatelessWidget {
  const GorevPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppData>(
      builder: (context, appData, child) {
        return _GorevPageContent(appData: appData);
      },
    );
  }
}

class _GorevPageContent extends StatefulWidget {
  final AppData appData;

  const _GorevPageContent({required this.appData});

  @override
  State<_GorevPageContent> createState() => _GorevPageState();
}

class _GorevPageState extends State<_GorevPageContent> {
  final List<WaterWasteTask> _tasks = const [
    WaterWasteTask(
      title: 'Diş fırçalarken musluğu kapat',
      description:
          'Diş fırçalarken musluğu kapatarak yılda 10.000 litre su tasarrufu yapabilirsiniz.',
      points: 50,
    ),
    WaterWasteTask(
      title: 'Duş süresini kısalt',
      description:
          'Duş süresini 1 dakika kısaltarak yılda 7.000 litre su tasarrufu sağlayabilirsiniz.',
      points: 70,
    ),
    WaterWasteTask(
      title: 'Tam dolu çamaşır makinesi kullan',
      description:
          'Makineyi tam dolu çalıştırarak her yıkamada 50 litre su tasarrufu yapabilirsiniz.',
      points: 60,
    ),
    WaterWasteTask(
      title: 'Sebzeleri su dolu kapta yıka',
      description:
          'Sebzeleri akan su yerine su dolu kapta yıkayarak %75 su tasarrufu yapabilirsiniz.',
      points: 40,
    ),
    WaterWasteTask(
      title: 'Su kaçaklarını kontrol et',
      description:
          'Evdeki su kaçaklarını düzenli kontrol ederek büyük su kayıplarını önleyebilirsiniz.',
      points: 80,
    ),
  ];

  void _completeTask(AppData appData, WaterWasteTask task) {
    if (!appData.isWasteTaskCompleted(task.title)) {
      appData.completeWasteTask(task.title, task.points);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tebrikler! +${task.points} puan kazandınız 🎉'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appData = widget.appData;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Su Tasarrufu'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFA9E4F5), Color(0xFFA1E4B9)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: kToolbarHeight + 20),
          child: Column(
            children: [
              // Puan Bilgisi
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text(
                          'Toplam Puan',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF00508C),
                          ),
                        ),
                        Text(
                          '${appData.wasteTotalPoints}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0096C7),
                          ),
                        ),
                      ],
                    ),
                    const Column(
                      children: [
                        Icon(Icons.eco, size: 40, color: Colors.green),
                        Text(
                          'Çevre Kahramanı',
                          style: TextStyle(fontSize: 12, color: Colors.green),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Başlık
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Su Tasarrufu Görevleri',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00508C),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Açıklama
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Bu görevleri tamamlayarak hem su tasarrufu yapın hem de puan kazanın!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    return _buildTaskCard(appData, _tasks[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(AppData appData, WaterWasteTask task) {
    final isCompleted = appData.isWasteTaskCompleted(task.title);
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Görev Durumu
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isCompleted
                    ? Colors.green.withOpacity(0.2)
                    : Colors.blue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.water_drop,
                color: isCompleted ? Colors.green : const Color(0xFF0096C7),
              ),
            ),

            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isCompleted ? Colors.grey : const Color(0xFF00508C),
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isCompleted ? Colors.grey : Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        '+${task.points} puan',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tamamla Butonu
            if (!isCompleted)
              ElevatedButton(
                onPressed: () => _completeTask(appData, task),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0096C7),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Tamamla'),
              ),
          ],
        ),
      ),
    );
  }
}

class WaterWasteTask {
  final String title;
  final String description;
  final int points;

  const WaterWasteTask({
    required this.title,
    required this.description,
    required this.points,
  });
}
