import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'main.dart';
import 'app_data.dart';

class QuestionPages extends StatefulWidget {
  const QuestionPages({super.key});

  @override
  State<QuestionPages> createState() => _QuestionPagesState();
}

class _QuestionPagesState extends State<QuestionPages> {
  int _currentQuestionIndex = 0;
  final PageController _pageController = PageController();

  // Sorular ve cevaplar
  final List<QuestionData> _questions = [
    QuestionData(
      title: 'İsminiz',
      subtitle: 'Lütfen adınızı giriniz',
      icon: Icons.person,
      type: QuestionType.text,
      placeholder: 'İsminiz',
    ),
    QuestionData(
      title: 'Günlük Su Hedefi',
      subtitle: 'Günde kaç ml su içmeyi hedefliyorsunuz?',
      icon: Icons.water_drop,
      type: QuestionType.number,
      placeholder: 'Günlük Su Hedefi (ml)',
    ),
    QuestionData(
      title: 'Çamaşır Makinesi',
      subtitle: 'Haftada kaç defa çamaşır makinesi kullanıyorsunuz?',
      icon: Icons.local_laundry_service,
      type: QuestionType.number,
      placeholder: 'Haftalık kullanım sayısı',
    ),
    QuestionData(
      title: 'Bulaşık Makinesi',
      subtitle: 'Haftada kaç defa bulaşık makinesi kullanıyorsunuz?',
      icon: Icons.kitchen,
      type: QuestionType.number,
      placeholder: 'Haftalık kullanım sayısı',
    ),
    QuestionData(
      title: 'Duş Süresi',
      subtitle: 'Duşta ortalama kaç dakika vakit geçiriyorsunuz?',
      icon: Icons.shower,
      type: QuestionType.number,
      placeholder: 'Duş süresi (dakika)',
    ),
  ];

  final List<String> _answers = ['', '', '', '', ''];
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      _questions.length,
      (index) => TextEditingController(text: _answers[index]),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishQuestions();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _finishQuestions() {
    // AppData'ya kullanıcı bilgilerini kaydet
    final appData = Provider.of<AppData>(context, listen: false);
    appData.setUserInfo(
      name: _controllers[0].text.trim(),
      goal:
          _controllers[1].text.isEmpty
              ? null
              : int.tryParse(_controllers[1].text),
      laundryPerWeek:
          _controllers[2].text.isEmpty
              ? null
              : int.tryParse(_controllers[2].text),
      dishwasherPerWeek:
          _controllers[3].text.isEmpty
              ? null
              : int.tryParse(_controllers[3].text),
      showerMinutes:
          _controllers[4].text.isEmpty
              ? null
              : int.tryParse(_controllers[4].text),
    );

    // Ana sayfaya geç
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFA9E4F5), Color(0xFFA1E4B9)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // İlerleme göstergesi
              _buildProgressIndicator(),

              // Soru sayfaları
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _questions.length,
                  itemBuilder: (context, index) {
                    return _buildQuestionPage(_questions[index], index);
                  },
                ),
              ),

              // Navigasyon butonları
              _buildNavigationButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Soru ${_currentQuestionIndex + 1}/${_questions.length}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF00508C),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${((_currentQuestionIndex + 1) / _questions.length * 100).round()}%',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF0096C7),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _questions.length,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0096C7)),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionPage(QuestionData question, int index) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // İkon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 2,
              ),
            ),
            child: Icon(
              question.icon,
              size: 50,
              color: const Color(0xFF0096C7),
            ),
          ),

          const SizedBox(height: 30),

          // Başlık
          Text(
            question.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00508C),
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 15),

          // Alt başlık
          Text(
            question.subtitle,
            style: const TextStyle(fontSize: 16, color: Colors.blueGrey),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 40),

          // Input alanı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _controllers[index],
              onChanged: (value) {
                setState(() {
                  _answers[index] = value;
                });
              },
              keyboardType:
                  question.type == QuestionType.number
                      ? TextInputType.number
                      : TextInputType.text,
              inputFormatters:
                  question.type == QuestionType.number
                      ? [FilteringTextInputFormatter.digitsOnly]
                      : [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-ZçğıöşüÇĞIİÖŞÜ\s]'),
                        ),
                      ],
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withOpacity(0.9),
                labelText: question.placeholder,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                prefixIcon: Icon(question.icon, color: const Color(0xFF0096C7)),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Bilgilendirme ve uyarı mesajları
          _buildValidationMessage(index),
        ],
      ),
    );
  }

  Widget _buildValidationMessage(int index) {
    final value = _controllers[index].text;
    if (value.isEmpty) return const SizedBox.shrink();

    String message = '';
    Color messageColor = Colors.blue;
    IconData messageIcon = Icons.info;

    switch (index) {
      case 1: // Günlük Su Hedefi
        final waterGoal = int.tryParse(value);
        if (waterGoal != null) {
          if (waterGoal < 1500) {
            message =
                '⚠️ Çok az! Sağlık uzmanları günde en az 2-2.5L su öneriyor.';
            messageColor = Colors.orange;
            messageIcon = Icons.warning;
          } else if (waterGoal < 2000) {
            message = '💡 Biraz daha artırabilirsiniz. Önerilen miktar 2-2.5L.';
            messageColor = Colors.amber;
            messageIcon = Icons.lightbulb;
          } else if (waterGoal > 4000) {
            message = '⚠️ Çok fazla! Aşırı su tüketimi zararlı olabilir.';
            messageColor = Colors.red;
            messageIcon = Icons.warning;
          } else {
            message = '✅ Mükemmel! Bu sağlıklı bir hedef.';
            messageColor = Colors.green;
            messageIcon = Icons.check_circle;
          }
        }
        break;

      case 2: // Çamaşır Makinesi
        final laundryCount = int.tryParse(value);
        if (laundryCount != null) {
          if (laundryCount > 5) {
            message =
                '💧 Çok sık kullanıyorsunuz! Su tasarrufu için daha az yıkama yapabilirsiniz.';
            messageColor = Colors.orange;
            messageIcon = Icons.water_drop;
          } else if (laundryCount > 3) {
            message =
                '💡 Orta seviye kullanım. Tam dolu makine ile yıkama yapın.';
            messageColor = Colors.blue;
            messageIcon = Icons.info;
          } else {
            message = '✅ Çevre dostu kullanım! Su tasarrufu yapıyorsunuz.';
            messageColor = Colors.green;
            messageIcon = Icons.eco;
          }
        }
        break;

      case 3: // Bulaşık Makinesi
        final dishwasherCount = int.tryParse(value);
        if (dishwasherCount != null) {
          if (dishwasherCount > 7) {
            message =
                '💧 Çok sık kullanıyorsunuz! Su tasarrufu için daha az yıkama yapabilirsiniz.';
            messageColor = Colors.orange;
            messageIcon = Icons.water_drop;
          } else if (dishwasherCount > 4) {
            message =
                '💡 Orta seviye kullanım. Tam dolu makine ile yıkama yapın.';
            messageColor = Colors.blue;
            messageIcon = Icons.info;
          } else {
            message = '✅ Çevre dostu kullanım! Su tasarrufu yapıyorsunuz.';
            messageColor = Colors.green;
            messageIcon = Icons.eco;
          }
        }
        break;

      case 4: // Duş Süresi
        final showerMinutes = int.tryParse(value);
        if (showerMinutes != null) {
          if (showerMinutes > 35) {
            message =
                '💧 Çok uzun duş! 15-20 dakika yeterli. Su tasarrufu için kısaltın.';
            messageColor = Colors.red;
            messageIcon = Icons.warning;
          } else if (showerMinutes > 24) {
            message = '💡 Biraz uzun. 15-20 dakika ideal süre.';
            messageColor = Colors.orange;
            messageIcon = Icons.timer;
          } else if (showerMinutes < 10) {
            message = '⚠️ Çok kısa! Hijyen için en az 15-20 dakika duş alın.';
            messageColor = Colors.amber;
            messageIcon = Icons.warning;
          } else {
            message = '✅ Mükemmel süre! Su tasarrufu yapıyorsunuz.';
            messageColor = Colors.green;
            messageIcon = Icons.check_circle;
          }
        }
        break;
    }

    if (message.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: messageColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: messageColor.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(messageIcon, color: messageColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: messageColor,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Geri butonu
          if (_currentQuestionIndex > 0)
            Expanded(
              child: ElevatedButton(
                onPressed: _previousQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.3),
                  foregroundColor: const Color(0xFF00508C),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Geri'),
              ),
            ),

          if (_currentQuestionIndex > 0) const SizedBox(width: 16),

          // İleri/Bitir butonu
          Expanded(
            flex: _currentQuestionIndex > 0 ? 1 : 2,
            child: ElevatedButton(
              onPressed:
                  _controllers[_currentQuestionIndex].text.isNotEmpty
                      ? _nextQuestion
                      : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0096C7),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                _currentQuestionIndex == _questions.length - 1
                    ? 'Bitir'
                    : 'İleri',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class QuestionData {
  final String title;
  final String subtitle;
  final IconData icon;
  final QuestionType type;
  final String placeholder;

  QuestionData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.type,
    required this.placeholder,
  });
}

enum QuestionType { text, number }
