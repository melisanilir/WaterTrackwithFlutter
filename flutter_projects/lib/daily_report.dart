import 'package:flutter/material.dart';

class DailyReportPage extends StatelessWidget {
  final DateTime selectedDate;
  final List<String> activities;

  const DailyReportPage({
    super.key,
    required this.selectedDate,
    required this.activities,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Günlük Rapor - $dateStr'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            tooltip: 'Kapat',
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFA9E4F5),
              Color(0xFFA1E4B9),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: kToolbarHeight + 20),
          child: Column(
            children: [
              // Başlık
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.assessment,
                      size: 50,
                      color: Color(0xFF0096C7),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Günlük Aktivite Raporu',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00508C),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF00508C),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Aktivite sayısı
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.list_alt, color: Color(0xFF0096C7), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${activities.length} aktivite kaydedildi',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00508C),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Aktivite listesi
              Expanded(
                child: activities.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.inbox,
                              size: 80,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Bu gün için kayıtlı aktivite yok',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Takvimden güne tıklayarak aktivite ekleyebilirsiniz',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: activities.length,
                        itemBuilder: (context, index) {
                          final activity = activities[index];
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  // Durum ikonu
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    ),
                                  ),

                                  const SizedBox(width: 16),

                                  // Aktivite bilgisi
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _formatActivity(activity),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Color(0xFF00508C),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _getActivityDescription(activity),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.blueGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Tamamlandı ikonu
                                  const Icon(
                                    Icons.done,
                                    color: Colors.green,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Alt bilgi
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info, color: Color(0xFF0096C7), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Bu rapor o gün kaydettiğiniz aktiviteleri gösterir',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF00508C),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _formatActivity(String activity) {
    // Aktiviteyi daha okunabilir hale getir
    if (activity.contains('Çamaşır makinesi')) {
      return 'Çamaşır Makinesi';
    } else if (activity.contains('Bulaşık makinesi')) {
      return 'Bulaşık Makinesi';
    } else if (activity.contains('Duşta')) {
      return 'Duş';
    } else {
      return activity;
    }
  }

  String _getActivityDescription(String activity) {
    // Aktivite açıklamasını çıkar
    if (activity.contains('Çamaşır makinesi')) {
      final match = RegExp(r'(\d+)').firstMatch(activity);
      if (match != null) {
        return '${match.group(1)} defa çalıştırıldı';
      }
    } else if (activity.contains('Bulaşık makinesi')) {
      final match = RegExp(r'(\d+)').firstMatch(activity);
      if (match != null) {
        return '${match.group(1)} defa çalıştırıldı';
      }
    } else if (activity.contains('Duşta')) {
      final match = RegExp(r'(\d+)').firstMatch(activity);
      if (match != null) {
        return '${match.group(1)} dakika sürdü';
      }
    }
    return 'Tamamlandı';
  }
}
