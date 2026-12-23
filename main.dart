import 'package:flutter/material.dart';

void main() {
  runApp(const MMT());
}

class MMT extends StatelessWidget {
  const MMT({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M.M.T',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F4F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF172D50),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const AnaEkran(),
    );
  }
}

Widget renkliButon(
  String baslik,
  IconData ikon,
  Color renk,
  VoidCallback islem,
) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: renk,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 76),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      onPressed: islem,
      child: Row(
        children: [
          Icon(ikon, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              baslik,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  );
}

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mağaza Adı'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          renkliButon(
            'Genel Ayarlar',
            Icons.settings,
            const Color(0xFF673AB7),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GenelAyarlar(),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'M.M.T',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class GenelAyarlar extends StatelessWidget {
  const GenelAyarlar({super.key});

  void bilgi(BuildContext context, String baslik) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(baslik),
        content: const Text(
          'Bu özellik henüz hazırlanıyor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GENEL AYARLAR'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          renkliButon(
            'Güncelle',
            Icons.refresh,
            const Color(0xFF1976D2),
            () => bilgi(context, 'Güncelle'),
          ),
          renkliButon(
            'Sıfırla',
            Icons.restart_alt,
            const Color(0xFFD32F2F),
            () => bilgi(context, 'Sıfırla'),
          ),
          renkliButon(
            'Yedekleme',
            Icons.backup,
            const Color(0xFF218838),
            () => bilgi(context, 'Yedekleme'),
          ),
          renkliButon(
            'Müşteri Ekle',
            Icons.person_add,
            const Color(0xFFE67E22),
            () => bilgi(context, 'Müşteri Ekle'),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'M.M.T',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
