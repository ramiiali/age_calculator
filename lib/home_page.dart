import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onLanguageToggle;

  const HomePage({
    super.key,
    required this.isArabic,
    required this.onLanguageToggle,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final TextEditingController birthDateController = TextEditingController();
  final TextEditingController currentDateController = TextEditingController();

  String ageResult = '';
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    birthDateController.dispose();
    currentDateController.dispose();
    super.dispose();
  }

  String formatNumber(String input, bool isArabic) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    if (isArabic) {
      for (int i = 0; i < 10; i++) {
        input = input.replaceAll(english[i], arabic[i]);
      }
    }
    return input;
  }

  void _calculateAge() {
    try {
      final birthParts = birthDateController.text.split('/');
      final currentParts = currentDateController.text.split('/');

      if (birthParts.length != 3 || currentParts.length != 3) {
        setState(() {
          ageResult = widget.isArabic
              ? "⚠️ الرجاء إدخال التواريخ بالصيغة يوم/شهر/سنة"
              : "⚠️ Please enter dates as DD/MM/YYYY";
        });
        return;
      }

      int bDay = int.parse(birthParts[0]);
      int bMonth = int.parse(birthParts[1]);
      int bYear = int.parse(birthParts[2]);

      int cDay = int.parse(currentParts[0]);
      int cMonth = int.parse(currentParts[1]);
      int cYear = int.parse(currentParts[2]);

      final birthDate = DateTime(bYear, bMonth, bDay);
      final currentDate = DateTime(cYear, cMonth, cDay);

      if (birthDate.isAfter(currentDate)) {
        setState(() {
          ageResult = widget.isArabic
              ? "❌ تاريخ الميلاد بعد التاريخ الحالي!"
              : "❌ Birth date is after current date!";
        });
        return;
      }

      int years = cYear - bYear;
      int months = cMonth - bMonth;
      int days = cDay - bDay;

      if (days < 0) {
        months--;
        days += DateTime(cYear, cMonth, 0).day;
      }
      if (months < 0) {
        years--;
        months += 12;
      }

      String result = widget.isArabic
          ? "العمر: $years سنة، $months شهر، $days يوم\nتاريخ الميلاد: ${birthDateController.text}\nالتاريخ الحالي: ${currentDateController.text}"
          : "Age: $years years, $months months, $days days\nBirth Date: ${birthDateController.text}\nCurrent Date: ${currentDateController.text}";

      setState(() {
        ageResult = formatNumber(result, widget.isArabic);
      });
    } catch (_) {
      setState(() {
        ageResult = widget.isArabic
            ? "⚠️ الرجاء إدخال تواريخ صحيحة"
            : "⚠️ Please enter valid dates";
      });
    }
  }

  String getText(String ar, String en) => widget.isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            getText('حاسبة العمر', 'Age Calculator'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.language),
              tooltip: getText('تبديل اللغة', 'Toggle Language'),
              onPressed: widget.onLanguageToggle,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              FadeTransition(
                opacity: _fadeIn,
                child: Image.asset(
                  'assets/age_transition.png',
                  height: 140,
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: birthDateController,
                keyboardType: TextInputType.datetime,
                decoration: InputDecoration(
                  labelText: getText(
                    'أدخل تاريخ الميلاد (يوم/شهر/سنة)',
                    'Enter Birth Date (DD/MM/YYYY)',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: currentDateController,
                keyboardType: TextInputType.datetime,
                decoration: InputDecoration(
                  labelText: getText(
                    'أدخل التاريخ الحالي (يوم/شهر/سنة)',
                    'Enter Current Date (DD/MM/YYYY)',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _calculateAge,
                    child: Text(
                      getText('احسب العمر', 'Calculate Age'),
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        birthDateController.clear();
                        currentDateController.clear();
                        ageResult = '';
                      });
                    },
                    child: Text(
                      getText('مسح', 'Clear'),
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                ageResult,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
