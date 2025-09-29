import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import 'daily_activity.dart';
import 'app_data.dart';

class TakvimPage extends StatefulWidget {
  const TakvimPage({super.key});

  @override
  State<TakvimPage> createState() => _TakvimPageState();
}

class _TakvimPageState extends State<TakvimPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // ----------------- BUILD -----------------
  @override
  Widget build(BuildContext context) {
    return Consumer<AppData>(
      builder: (context, appData, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Center(child: Text('Takvim ve İstatistikler')),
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
                  _buildStatisticsCards(),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildCalendar(),
                          const SizedBox(height: 20),
                          _buildWeeklyChart(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ----------------- İSTATİSTİK KARTLARI -----------------
  Widget _buildStatisticsCards() {
    final stats = _statistics;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Bu Hafta',
                  '${(stats['weeklyTotal'] / 1000).toStringAsFixed(1)}L',
                  Icons.timeline,
                  const Color(0xFF0096C7),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  'Bu Ay',
                  '${(stats['monthlyTotal'] / 1000).toStringAsFixed(1)}L',
                  Icons.calendar_today,
                  const Color(0xFF00A86B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Günlük Ort.',
                  '${stats['dailyAverage'].toStringAsFixed(0)}ml',
                  Icons.water_drop,
                  const Color(0xFFFF6B35),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  'Tasarruf',
                  '${(stats['savedWater'] / 1000).toStringAsFixed(1)}L',
                  Icons.eco,
                  const Color(0xFF4CAF50),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00508C),
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------- TAKVİM -----------------
  Widget _buildCalendar() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TableCalendar(
          locale: 'tr_TR',
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDay,
          calendarFormat: _calendarFormat,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });

            // Gün seçildiğinde DailyActivityPage'e yönlendir
            print('Gün seçildi: $selectedDay'); // Debug için
            _openDailyActivityPage(selectedDay);
          },

          onPageChanged:
              (focusedDay) => setState(() => _focusedDay = focusedDay),
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00508C),
            ),
          ),
          calendarStyle: const CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Color(0xFFDDF4FF),
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Color(0xFF0096C7),
              shape: BoxShape.circle,
            ),
            defaultTextStyle: TextStyle(color: Color(0xFF00508C)),
            weekendTextStyle: TextStyle(color: Color(0xFF00508C)),
          ),
        ),
      ),
    );
  }

  // ----------------- HAFTALIK GRAFİK -----------------
  Widget _buildWeeklyChart() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bu Haftanın Su Tüketimi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00508C),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(height: 100, child: _buildBarChart()),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    final appData = Provider.of<AppData>(context, listen: false);
    final now = DateTime.now();
    final firstDayOfWeek = now.subtract(Duration(days: now.weekday - 1));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (index) {
        final date = firstDayOfWeek.add(Duration(days: index));
        final normalizedDate = DateTime(date.year, date.month, date.day);
        final consumed = appData.getWaterIntakeForDate(normalizedDate);
        final target = appData.dailyGoal;

        final dayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
        return _buildBar(dayNames[index], consumed, target);
      }),
    );
  }

  Widget _buildBar(String day, int consumed, int target) {
    final percentage = (consumed / target).clamp(0.0, 1.0);
    final isGoalAchieved = consumed >= target;

    return Column(
      children: [
        Text(
          day,
          style: const TextStyle(fontSize: 10, color: Color(0xFF00508C)),
        ),
        const SizedBox(height: 5),
        Container(
          width: 20,
          height: 60 * percentage,
          decoration: BoxDecoration(
            color: isGoalAchieved ? Colors.green : Colors.orange,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${consumed ~/ 1000}L',
          style: TextStyle(
            fontSize: 8,
            color: isGoalAchieved ? Colors.green : Colors.orange,
          ),
        ),
      ],
    );
  }

  // ----------------- GÜNE TIKLANCA -----------------
  void _openDailyActivityPage(DateTime selectedDay) {
    final normalizedDate = DateTime(
      selectedDay.year,
      selectedDay.month,
      selectedDay.day,
    );

    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DailyActivityPage(selectedDate: normalizedDate),
        ),
      ).then((_) {
        setState(() {}); // Takvimi güncelle
      });
    } catch (e) {
      print('Navigator hatası: $e');
    }
  }

  // ----------------- İSTATİSTİK HESAPLAMA -----------------
  Map<String, dynamic> get _statistics {
    final appData = Provider.of<AppData>(context, listen: false);
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final firstDayOfWeek = now.subtract(Duration(days: now.weekday - 1));

    int weeklyTotal = 0;
    int monthlyTotal = 0;
    int daysWithData = 0;

    // AppData'dan su verilerini al
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final normalizedDate = DateTime(date.year, date.month, date.day);
      final waterIntake = appData.getWaterIntakeForDate(normalizedDate);

      if (waterIntake > 0) {
        if (date.isAfter(firstDayOfWeek.subtract(const Duration(days: 1)))) {
          weeklyTotal += waterIntake;
        }
        if (date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1)))) {
          monthlyTotal += waterIntake;
          daysWithData++;
        }
      }
    }

    final dailyAverage = daysWithData > 0 ? monthlyTotal / daysWithData : 0.0;

    int savedWater = 0;
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final normalizedDate = DateTime(date.year, date.month, date.day);
      final waterIntake = appData.getWaterIntakeForDate(normalizedDate);
      final target = appData.dailyGoal;

      if (waterIntake < target) {
        savedWater += (target - waterIntake);
      }
    }

    return {
      'weeklyTotal': weeklyTotal,
      'monthlyTotal': monthlyTotal,
      'dailyAverage': dailyAverage,
      'savedWater': savedWater,
    };
  }
}
