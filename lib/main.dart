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
      builder: (_) => baslik == anaBasliklar[0] ? const AlimFirmaIsimleri() : Scaffold(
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
          Row(children: [
            Expanded(child: renkliButon('Ürün Alınan Yeri Tanımla', Icons.store, Colors.blue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FirmaListesi(alim: true))))),
            const SizedBox(width: 8),
            Expanded(child: renkliButon('Ürün Verilen Yeri Tanımla', Icons.store, Colors.green, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FirmaListesi(alim: false))))),
          ]),
          Row(children: [
            Expanded(child: renkliButon('Güncelle', Icons.refresh, Colors.blue, () => guncelle(context))),
            const SizedBox(width: 8),
            Expanded(child: renkliButon('Yedekle', Icons.backup, Colors.orange, () => bilgi(context, 'Yedekleme'))),
          ]),
          renkliButon('Sıfırla', Icons.restart_alt, Colors.red, () => bilgi(context, 'Sıfırla')),
        ],
      ),
      bottomNavigationBar: altYazi(),
    );
  }
}

// MMT

const firmaAlanlari = ['Firma Adı','Yetkili Kişi','Yetkili Kişi Numarası','Firmanın Bulunduğu Adres','Vergi Dairesi','Vergi Numarası'];
const urunAlanlari = ['Ürün Adı','Ölçü Birimi','Alış Birim Fiyatı','KDV Oranı','Ürün Açıklaması'];

Future<bool> silOnay(BuildContext context) async => await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Kayıt silinsin mi?'), actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: const Text('Vazgeç')), TextButton(onPressed: () => Navigator.pop(c,true), child: const Text('Sil'))])) ?? false;

class FirmaListesi extends StatefulWidget {
  final bool alim;
  const FirmaListesi({super.key, required this.alim});
  @override
  State<FirmaListesi> createState() => _FirmaListesiState();
}
class _FirmaListesiState extends State<FirmaListesi> {
  late List<Map<String,dynamic>> firmalar;
  String ara = '';
  String get anahtar => widget.alim ? 'alim_firmalari_v21' : 'verim_firmalari_v21';
  @override
  void initState() {
    super.initState();
    firmalar = (jsonDecode(tercihler.getString(anahtar) ?? '[]') as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
  }
  Future<void> kaydet() async { await tercihler.setString(anahtar,jsonEncode(firmalar)); }
  Future<void> ac(int? i) async {
    final sonuc = await Navigator.push<Map<String,dynamic>>(context, MaterialPageRoute(builder: (_) => KayitEkrani(urun:false, veri:i == null ? {} : firmalar[i], otomatikKaydet: widget.alim ? (veri) async { if (i == null) { firmalar.add(veri); } else { firmalar[i] = veri; } await kaydet(); } : null)));
    if (!mounted || sonuc == null) return;
    setState(() { if(i == null) { if (!firmalar.contains(sonuc)) firmalar.add(sonuc); } else { firmalar[i]=sonuc; } });
    await kaydet();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.alim ? 'ÜRÜN ALINAN YERLER' : 'ÜRÜN VERİLEN YERLER')),
    body: ListView(padding: const EdgeInsets.all(12), children: [
      renkliButon('Firma Ekle', Icons.add, Colors.blue, () => ac(null)),
      TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search),hintText:'Firma ara...'),onChanged:(v)=>setState(()=>ara=v)),
      const SizedBox(height:12),
      GridView.count(crossAxisCount:2, shrinkWrap:true, physics:const NeverScrollableScrollPhysics(), crossAxisSpacing:8,mainAxisSpacing:8, children:[
        for(int i=0;i<firmalar.length;i++) if((firmalar[i]['Firma Adı'] ?? '').toString().toLowerCase().contains(ara.toLowerCase()))
          Card(color:Colors.blue.shade700, child: InkWell(onTap:()=>ac(i),child:Column(children:[
            Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
              IconButton(color:Colors.white,onPressed:()=>ac(i),icon:const Icon(Icons.edit)),
              IconButton(color:Colors.white,onPressed:() async {if(await silOnay(context) && mounted){setState(()=>firmalar.removeAt(i));await kaydet();}},icon:const Icon(Icons.delete)),
            ]),
            Expanded(child:Center(child:Text(firmalar[i]['Firma Adı'].toString(),textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold)))),
          ]))),
      ]),
    ]),bottomNavigationBar:altYazi());
}
class KayitEkrani extends StatefulWidget {
  final bool urun;
  final Map<String,dynamic> veri;
  final Future<void> Function(Map<String,dynamic>)? otomatikKaydet;
  const KayitEkrani({super.key,required this.urun,required this.veri,this.otomatikKaydet});
  @override
  State<KayitEkrani> createState()=>_KayitEkraniState();
}
class _KayitEkraniState extends State<KayitEkrani> {
  final form=GlobalKey<FormState>();
  late Map<String,TextEditingController> alanlar;
  late List<Map<String,dynamic>> urunler;
  @override
  void initState(){
    super.initState();
    alanlar={for(final a in widget.urun ? urunAlanlari : firmaAlanlari) a:TextEditingController(text:widget.veri[a]?.toString() ?? '')};
    urunler=(widget.veri['urunler'] as List? ?? []).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  }
  @override
  void dispose(){for(final c in alanlar.values){c.dispose();}super.dispose();}
  Future<void> urunAc(int? i) async {
    final sonuc=await Navigator.push<Map<String,dynamic>>(context,MaterialPageRoute(builder:(_)=>KayitEkrani(urun:true,veri:i==null?{}:urunler[i])));
    if(!mounted || sonuc==null)return;
    setState((){if(i==null){urunler.add(sonuc);}else{urunler[i]=sonuc;}});
    if (widget.otomatikKaydet != null && form.currentState!.validate()) {
      final veri = <String,dynamic>{for(final a in alanlar.keys)a:alanlar[a]!.text.trim(),'urunler':urunler};
      await widget.otomatikKaydet!(veri);
      if (mounted) Navigator.pop(context, veri);
    }
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.veri[widget.urun?'Ürün Adı':'Firma Adı']?.toString() ?? (widget.urun?'ÜRÜN EKLE':'FİRMA EKLE'))),
    body:Form(key:form,child:ListView(padding:const EdgeInsets.all(16),children:[
      for(final a in alanlar.keys)
        Padding(padding:const EdgeInsets.only(bottom:12),child:
          a=='Ölçü Birimi'||a=='KDV Oranı' ? DropdownButtonFormField<String>(
            value:alanlar[a]!.text.isEmpty?null:alanlar[a]!.text,
            decoration:InputDecoration(labelText:a,border:const OutlineInputBorder()),
            items:(a=='Ölçü Birimi'?['Kilogram (kg)','Gram (g)','Adet','Litre','Koli','Paket','Çuval','Kasa']:['%0','%1','%10','%20']).map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
            onChanged:(v)=>alanlar[a]!.text=v??'',
          ):TextFormField(controller:alanlar[a],decoration:InputDecoration(labelText:a,border:const OutlineInputBorder()),maxLines:a.contains('Adres')||a.contains('Açıklama')?2:1,
            keyboardType:a.contains('Numarası')?TextInputType.phone:a.contains('Fiyat')?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,
            validator:(v)=>a==(widget.urun?'Ürün Adı':'Firma Adı')&&(v==null||v.trim().isEmpty)?'Bu alan zorunlu':null)),
      if(!widget.urun)...[
        const Text('Firmadan Alınan Ürünler',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
        renkliButon('Ürün Ekle',Icons.add,Colors.blue,()=>urunAc(null)),
        for(int i=0;i<urunler.length;i++) ListTile(title:Text(urunler[i]['Ürün Adı'].toString()),onTap:()=>urunAc(i),trailing:Row(mainAxisSize:MainAxisSize.min,children:[
          IconButton(onPressed:()=>urunAc(i),icon:const Icon(Icons.edit)),
          IconButton(onPressed:()async{if(await silOnay(context)&&mounted)setState(()=>urunler.removeAt(i));},icon:const Icon(Icons.delete,color:Colors.red)),
        ])),
      ],
      renkliButon('Kaydet',Icons.save,Colors.green,(){if(form.currentState!.validate()){Navigator.pop(context,<String,dynamic>{for(final a in alanlar.keys)a:alanlar[a]!.text.trim(),if(!widget.urun)'urunler':urunler});}}),
    ])),bottomNavigationBar:altYazi());
}

class AlimFirmaIsimleri extends StatelessWidget {
  const AlimFirmaIsimleri({super.key});
  @override
  Widget build(BuildContext context) {
    final firmalar = (jsonDecode(tercihler.getString('alim_firmalari_v21') ?? '[]') as List)
        .map((e) => Map<String,dynamic>.from(e as Map)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Ürün Aldığım Yerler')),
      body: GridView.count(
        padding: const EdgeInsets.all(12),
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2,
        children: [
          for (final firma in firmalar)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const [
                  Color(0xFF1565C0), Color(0xFF218838), Color(0xFF7B1FA2),
                  Color(0xFFB45309), Color(0xFFAD1457), Color(0xFF00796B),
                  Color(0xFFC62828), Color(0xFF455A64),
                ][firmalar.indexOf(firma) % 8],
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => AlimFirmaMenu(ad: firma['Firma Adı'].toString(), firma: firma),
              )),
              child: Text(firma['Firma Adı'].toString(), textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}

class AlimFirmaMenu extends StatelessWidget {
  final String ad;
  final Map<String,dynamic> firma;
  const AlimFirmaMenu({super.key, required this.ad, required this.firma});
  @override
  Widget build(BuildContext context) {
    const basliklar = ['Ürün Al', 'Geçmiş Alınmış Ürünler', 'Tahsilat Yap', 'Geçmiş Tahsilat', 'Ürün İadesi', 'Hesap Özeti Alacak Verecek'];
    const renkler = [Color(0xFF1565C0), Color(0xFF218838), Color(0xFFB45309), Color(0xFF7B1FA2), Color(0xFFC62828), Color(0xFF00796B)];
    return Scaffold(
      appBar: AppBar(title: Text(ad)),
      body: GridView.count(
        padding: const EdgeInsets.all(12),
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.8,
        children: [
          for (int i = 0; i < basliklar.length; i++)
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: renkler[i], foregroundColor: Colors.white, padding: const EdgeInsets.all(8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: Text(basliklar[i])), body: i == 0 ? ListView(children: [for (final u in (firma['urunler'] as List? ?? [])) ListTile(title: Text(u['Ürün Adı'].toString()), subtitle: Text(u['Ölçü Birimi']?.toString() ?? ''), trailing: Text(u['Alış Birim Fiyatı']?.toString() ?? ''))]) : const Center(child: Text('Bu bölüm henüz hazırlanıyor.'))))),
              child: Text(basliklar[i], textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
