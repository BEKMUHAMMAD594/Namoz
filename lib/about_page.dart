import 'package:flutter/material.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:namoz/providers/light_dark_mode.dart';

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTheme = ref.watch(themeProvider);
    final isDarkMode = selectedTheme == AppTheme.dark;
    final color = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black87 : Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent.shade700,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back, color: Colors.white),
            ),
            Expanded(child: SizedBox()),
            Text("О программе", style: TextStyle(color: Colors.white)),
            Expanded(child: SizedBox()),
          ],
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 30),
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.blueAccent.shade100,
            child: Icon(
              Icons.menu_book_rounded,
              size: 50,
              color: Colors.blueAccent.shade700,
            ),
          ),
          SizedBox(height: 20),
          // ⛔  гирифта шуд аз ин Text:
          Text(
            "Ҳазрати Ёсину Таборак",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Версия: 5.2",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              "Ин барнома барои қироат, шунидан ва нусхабардории сураҳои муқаддаси Қуръони Карим сохта шудааст. "
              "Шумо метавонед сураҳоро бо як клик гӯш кунед ва бо дигарон мубодила кунед.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.6, color: color),
            ),
          ),
          SizedBox(height: 40),
          ListTile(
            leading: Icon(Icons.person, color: Colors.blueAccent.shade700),
            title: Text("Барномасоз", style: TextStyle(color: color)),
            subtitle: Text(
              "Инобат Шоимардонова",
              style: TextStyle(color: color),
            ),
          ),
          ListTile(
            leading: Icon(Icons.email, color: Colors.blueAccent.shade700),
            title: Text("Email", style: TextStyle(color: color)),
            subtitle: GestureDetector(
              onTap: () => _launchEmail,
              child: Text(
                "bekmuhamads@gmail.com",
                style: TextStyle(
                  color: color,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          Spacer(),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _launchEmail,
              icon: Icon(Icons.mail_outline, color: Colors.white),
              label: Text(
                "Ба мо нависед",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent.shade700,
                minimumSize: Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchEmail() async {
    final Email email = Email(
      body: '',
      subject: '',
      recipients: ['bekmuhamads@gmail.com'],
      isHTML: false,
    );

    try {
      await FlutterEmailSender.send(email);
    } catch (e) {
      print('Натавонист email фиристад: $e');
    }
  }
}
