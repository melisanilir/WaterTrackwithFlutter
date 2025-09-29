import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'daily_report.dart';
import 'app_data.dart';

class DailyActivityPage extends StatelessWidget {
  final DateTime selectedDate;

  const DailyActivityPage({super.key, required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppData>(
      builder: (context, appData, child) {
        return _DailyActivityPageContent(
          selectedDate: selectedDate,
          appData: appData,
        );
      },
    );
  }
}

class _DailyActivityPageContent extends StatefulWidget {
  final DateTime selectedDate;
  final AppData appData;

  const _DailyActivityPageContent({
    required this.selectedDate,
    required this.appData,
  });

  @override
  State<_DailyActivityPageContent> createState() => _DailyActivityPageState();
}

class _DailyActivityPageState extends State<_DailyActivityPageContent> {
  final List<String> _availableActivities = [
    'Diş fırçaladım',
    'Sebze yıkadım',
    'Araba yıkadım',
    'Bahçe suladım',
  ];

  List<String> get _selectedActivities {
    final normalizedDate = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    return widget.appData.getActivitiesForDate(normalizedDate);
  }

  int get _laundryCount {
    final normalizedDate = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    final counters = widget.appData.getCountersForDate(normalizedDate);
    return counters['laundry'] ?? 0;
  }

  int get _dishwasherCount {
    final normalizedDate = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    final counters = widget.appData.getCountersForDate(normalizedDate);
    return counters['dishwasher'] ?? 0;
  }

  int get _showerMinutes {
    final normalizedDate = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    final counters = widget.appData.getCountersForDate(normalizedDate);
    return counters['shower'] ?? 0;
  }

  void _toggleActivity(String activity) {
    final normalizedDate = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );

    if (_selectedActivities.contains(activity)) {
      // Aktiviteyi kaldır
      final currentActivities = List<String>.from(_selectedActivities);
      currentActivities.remove(activity);
      widget.appData.setActivities(currentActivities);
    } else {
      // Aktiviteyi ekle
      final currentActivities = List<String>.from(_selectedActivities);
      currentActivities.add(activity);
      widget.appData.setActivities(currentActivities);
    }
  }

  void _incrementLaundry() {
    widget.appData.incrementCounter('laundry');
  }

  void _decrementLaundry() {
    widget.appData.decrementCounter('laundry');
  }

  void _incrementDishwasher() {
    widget.appData.incrementCounter('dishwasher');
  }

  void _decrementDishwasher() {
    widget.appData.decrementCounter('dishwasher');
  }

  void _incrementShower() {
    widget.appData.incrementCounter('shower', 5);
  }

  void _decrementShower() {
    widget.appData.decrementCounter('shower', 5);
  }

  void _saveActivities() {
    final normalizedDate = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );

    List<String> activitiesToSave = List.from(_selectedActivities);

    activitiesToSave.removeWhere(
      (activity) =>
          activity.startsWith('Çamaşır makinesi') ||
          activity.startsWith('Bulaşık makinesi') ||
          activity.startsWith('Duşta'),
    );

    if (_laundryCount > 0) {
      activitiesToSave.add('Çamaşır makinesi $_laundryCount defa çalıştırdım');
    }
    if (_dishwasherCount > 0) {
      activitiesToSave.add(
        'Bulaşık makinesi $_dishwasherCount defa çalıştırdım',
      );
    }
    if (_showerMinutes > 0) {
      activitiesToSave.add('Duşta $_showerMinutes dakika kaldım');
    }

    widget.appData.setActivities(activitiesToSave);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${activitiesToSave.length} aktivite kaydedildi! ✅'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  void _showReport() {
    final normalizedDate = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    final activities = widget.appData.getActivitiesForDate(normalizedDate);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => DailyReportPage(
              selectedDate: widget.selectedDate,
              activities: activities,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${widget.selectedDate.day}/${widget.selectedDate.month}/${widget.selectedDate.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text('Günlük Aktiviteler - $dateStr'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _saveActivities,
            icon: const Icon(Icons.save),
            tooltip: 'Kaydet',
          ),
        ],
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: kToolbarHeight + 20),

                // Rapor kutusu
                GestureDetector(
                  onTap: _showReport,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.5)),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.today,
                          size: 40,
                          color: Color(0xFF0096C7),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Bugün Neler Yaptınız?',
                          style: const TextStyle(
                            fontSize: 20,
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
                ),

                // Sayaçlar
                _buildCounterSection(),
                const SizedBox(height: 20),

                // Aktivite listesi
                ..._availableActivities.map((activity) {
                  final isSelected = _selectedActivities.contains(activity);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      leading: Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isSelected ? Colors.green : Colors.grey,
                      ),
                      title: Text(
                        activity,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color:
                              isSelected
                                  ? Colors.green
                                  : const Color(0xFF00508C),
                        ),
                      ),
                      onTap: () => _toggleActivity(activity),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),

      // Alt buton sabit
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _saveActivities,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0096C7),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: const Text(
            'Aktiviteleri Kaydet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildCounterSection() {
    return Column(
      children: [
        _buildCounterCard(
          'Çamaşır Makinesi',
          Icons.local_laundry_service,
          _laundryCount,
          _incrementLaundry,
          _decrementLaundry,
          'defa',
        ),
        const SizedBox(height: 10),
        _buildCounterCard(
          'Bulaşık Makinesi',
          Icons.kitchen,
          _dishwasherCount,
          _incrementDishwasher,
          _decrementDishwasher,
          'defa',
        ),
        const SizedBox(height: 10),
        _buildCounterCard(
          'Duş Süresi',
          Icons.shower,
          _showerMinutes,
          _incrementShower,
          _decrementShower,
          'dakika',
        ),
      ],
    );
  }

  Widget _buildCounterCard(
    String title,
    IconData icon,
    int count,
    VoidCallback onIncrement,
    VoidCallback onDecrement,
    String unit,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color:
                    count > 0
                        ? Colors.green.withOpacity(0.2)
                        : Colors.blue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                count > 0 ? Icons.check : icon,
                color: count > 0 ? Colors.green : const Color(0xFF0096C7),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: count > 0 ? Colors.green : const Color(0xFF00508C),
                    ),
                  ),
                  Text(
                    '$count $unit',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: onDecrement,
                  icon: const Icon(Icons.remove, color: Colors.red),
                ),
                IconButton(
                  onPressed: onIncrement,
                  icon: const Icon(Icons.add, color: Colors.green),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
