import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:ota_update/ota_update.dart';

const anaBasliklar = ['Ürün Aldığım Yerler', 'Ürün Verdiğim Yerler', 'Personel', 'Stok / Kalan Ürünler'];
final anaGorunum = ValueNotifier<List<bool>>(List.filled(anaBasliklar.length, true));
late SharedPreferences tercihler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tercihler = await SharedPreferences.getInstance();
  anaGorunum.value = List.generate(anaBasliklar.length, (i) => tercihler.getBool('home_visible_$i') ?? true);
  runApp(const MMT());
}

class AnaEkranDuzeni extends StatelessWidget {
  const AnaEkranDuzeni({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ANA EKRAN DÜZENİ')),
    body: ValueListenableBuilder<List<bool>>(
      valueListenable: anaGorunum,
      builder: (context, values, _) => ListView(
        children: List.generate(anaBasliklar.length, (i) => SwitchListTile(
          title: Text(anaBasliklar[i]),
          value: values[i],
          activeColor: Colors.green,
          onChanged: (value) async {
            anaGorunum.value = List<bool>.of(anaGorunum.value)..[i] = value;
            await tercihler.setBool('home_visible_$i', value);
          },
        )),
      ),
    ),
  );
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

Widget altYazi() {
  return const SafeArea(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        'M.M.T',
        textAlign: TextAlign.center,
      ),
    ),
  );
}

Widget anaKart(BuildContext context, String baslik, IconData ikon, Color renk) {
  return ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: renk,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    onPressed: () => Navigator.push(context, MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(baslik)),
        body: const Center(child: Text('Bu bölüm henüz hazırlanıyor.')),
      ),
    )),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(ikon, size: 30),
        const SizedBox(height: 8),
        Flexible(child: Text(baslik, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
      ],
    ),
  );
}

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('M M T'),
        actions: [IconButton(icon: const Icon(Icons.settings), tooltip: 'Genel Ayarlar', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GenelAyarlar())))],
      ),
      body: ValueListenableBuilder<List<bool>>(
        valueListenable: anaGorunum,
        builder: (context, values, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              if (values[0]) anaKart(context, 'Ürün Aldığım Yerler', Icons.add_box, const Color(0xFF1565C0)),
              if (values[1]) anaKart(context, 'Ürün Verdiğim Yerler', Icons.local_shipping, const Color(0xFF218838)),
              if (values[2]) anaKart(context, 'Personel', Icons.groups, const Color(0xFF7B1FA2)),
              if (values[3]) anaKart(context, 'Stok / Kalan Ürünler', Icons.inventory_2, const Color(0xFFD97706)),
            ],
          ),
        ],
      ),
      ),
      bottomNavigationBar: altYazi(),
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

  Future<void> guncelle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    void mesaj(String text) {
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
    try {
      mesaj('Yeni sürüm kontrol ediliyor...');
      final response = await http.get(Uri.parse(
        'https://api.github.com/repos/toptasmustafa5844-coder/M.M.T/releases/latest',
      )).timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) {
        throw Exception('GitHub: ${response.statusCode}');
      }
      final release = jsonDecode(response.body) as Map<String, dynamic>;
      final latest = int.parse((release['tag_name'] as String).substring(1));
      final info = await PackageInfo.fromPlatform();
      if (!context.mounted) return;
      if (latest <= int.parse(info.buildNumber)) {
        mesaj('Uygulamanız güncel.');
        return;
      }
      final asset = (release['assets'] as List).firstWhere(
        (a) => a['name'] == 'app-release.apk',
      );
      final approved = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Yeni güncelleme hazır'),
          content: Text('Sürüm $latest indirilsin mi?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Güncelle')),
          ],
        ),
      );
      if (approved != true) return;
      if (!context.mounted) return;
      final progress = ValueNotifier<double>(0);
      final installing = ValueNotifier<bool>(false);
      final navigator = Navigator.of(context, rootNavigator: true);
      final route = DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text('Güncelleme'),
            content: ValueListenableBuilder<bool>(
              valueListenable: installing,
              builder: (_, ready, __) => ValueListenableBuilder<double>(
                valueListenable: progress,
                builder: (_, value, __) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('%${(value * 100).round()}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(value: value),
                    const SizedBox(height: 12),
                    Text(ready ? 'Android yükleme ekranını onaylayın.' : 'Güncelleme indiriliyor...'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      navigator.push(route);
      try {
        await for (final event in OtaUpdate().execute(
          asset['browser_download_url'] as String,
          destinationFilename: 'mmt-update.apk',
        )) {
          if (event.status == OtaStatus.DOWNLOADING) {
            progress.value = ((double.tryParse(event.value ?? '') ?? 0) / 100).clamp(0.0, 1.0).toDouble();
          } else if (event.status == OtaStatus.INSTALLING) {
            progress.value = 1;
            installing.value = true;
            mesaj('Android yükleme ekranını onaylayın.');
            break;
          } else {
            throw Exception(event.status.name);
          }
        }
      } finally {
        if (route.isActive) navigator.removeRoute(route);
        await route.completed;
        progress.dispose();
        installing.dispose();
      }
    } catch (e) {
      mesaj('Güncelleme başarısız: $e');
    }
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
            'Ana Ekran Düzeni',
            Icons.dashboard_customize,
            const Color(0xFF673AB7),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnaEkranDuzeni())),
          ),
          renkliButon(
            'Güncelle',
            Icons.refresh,
            const Color(0xFF1976D2),
            () => guncelle(context),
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
        ],
      ),
      bottomNavigationBar: altYazi(),
    );
  }
}

// MMT
