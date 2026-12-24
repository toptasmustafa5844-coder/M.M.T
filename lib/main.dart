import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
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
      builder: (_) => baslik == anaBasliklar[0] ? const AlimFirmaIsimleri() : baslik == anaBasliklar[1] ? const VerimFirmaIsimleri() : baslik == anaBasliklar[3] ? const AlimStok() : Scaffold(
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
          renkliButon('Güncelle', Icons.refresh, Colors.blue, () => guncelle(context)),
          renkliButon('Sıfırla', Icons.restart_alt, Colors.red, () => mmtSifirla(context)),
        ],
      ),
      bottomNavigationBar: altYazi(),
    );
  }
}

// MMT

const firmaAlanlari = ['Firma Adı','Yetkili Kişi','Yetkili Kişi Numarası','Firmanın Bulunduğu Adres','Vergi Dairesi','Vergi Numarası'];
const urunAlanlari = ['Ürün Adı','Ölçü Birimi','KDV Oranı','Ürün Açıklaması'];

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
    final sonuc = await Navigator.push<Map<String,dynamic>>(context, MaterialPageRoute(builder: (_) => KayitEkrani(urun:false, alim:widget.alim, veri:i == null ? {} : firmalar[i], otomatikKaydet: (veri) async { if (i == null) { firmalar.add(veri); } else { firmalar[i] = veri; } await kaydet(); })));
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
  final bool alim;
  final Map<String,dynamic> veri;
  final Future<void> Function(Map<String,dynamic>)? otomatikKaydet;
  const KayitEkrani({super.key,required this.urun,required this.veri,this.alim=true,this.otomatikKaydet});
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
        Text(widget.alim?'Firmadan Alınan Ürünler':'Firmaya Verilen Ürünler',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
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
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => i == 0 ? AlimKayit(firma: firma) : i == 1 ? AlimGecmis(ad: ad) : i == 2 ? AlimOdeme(ad: ad) : i == 3 ? AlimOdemeGecmis(ad: ad) : i == 4 ? AlimIade(ad: ad) : i == 5 ? AlimHesap(ad: ad) : Scaffold(appBar: AppBar(title: Text(basliklar[i])), body: const Center(child: Text('Bu bölüm henüz hazırlanıyor.'))))),
              child: Text(basliklar[i], textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}

List<Map<String,dynamic>> alimKayitlari() => (jsonDecode(tercihler.getString('alim_islemleri') ?? '[]') as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
double alimToplam(Map<String,dynamic> r) => (r['toplam'] as num).toDouble() * (r['iade']==true ? -1 : 1);
class AlimKayit extends StatefulWidget {
 final Map<String,dynamic> firma;
 const AlimKayit({super.key,required this.firma});
 @override State<AlimKayit> createState()=>_AlimKayitState();
}
class _AlimKayitState extends State<AlimKayit> {
 int? secim;
 final miktar=TextEditingController(), fiyat=TextEditingController();
 final List<Map<String,dynamic>> liste=[];
 bool busy=false;
 double get toplam=>liste.fold(0.0,(s,e)=>s+alimToplam(e));
 double? sayi(String s)=>double.tryParse(s.trim().replaceAll(',','.'));
 @override void dispose(){miktar.dispose();fiyat.dispose();super.dispose();}
 @override Widget build(BuildContext context){
 final urunler=widget.firma['urunler'] as List? ?? [];
 return Scaffold(appBar:AppBar(title:Text('${widget.firma['Firma Adı']} — Ürün Al')),body:ListView(padding:const EdgeInsets.all(16),children:[
 DropdownButtonFormField<int>(value:secim,isExpanded:true,decoration:const InputDecoration(labelText:'Ürün seç'),items:[for(int i=0;i<urunler.length;i++) DropdownMenuItem(value:i,child:Text('${urunler[i]['Ürün Adı']} — ${urunler[i]['Ölçü Birimi']}'))],onChanged:busy?null:(v)=>setState(()=>secim=v)),
 TextField(controller:miktar,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Miktar')),
 TextField(controller:fiyat,inputFormatters: [TlGirisFormatter()],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Birim fiyatı (TL)',hintText:'1.500,50')),
 const SizedBox(height:12),
 ElevatedButton(onPressed:busy?null:(){
 final q=sayi(miktar.text),p=tlOku(fiyat.text);
 if(secim==null||q==null||p==null||!q.isFinite||!p.isFinite||q<=0||p<=0||!(q*p).isFinite){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ürün, miktar ve fiyat girin.')));return;}
 final u=urunler[secim!];
 setState((){liste.add({'urun':u['Ürün Adı'],'birim':u['Ölçü Birimi'],'miktar':q,'fiyat':p,'toplam':q*p});miktar.clear();fiyat.clear();secim=null;});
 },child:const Text('Listeye Ekle')),
 for(int i=0;i<liste.length;i++) ListTile(title:Text(liste[i]['urun'].toString()),subtitle:Text('${liste[i]['miktar']} ${liste[i]['birim']}'),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Text('${tlYazi(alimToplam(liste[i]))}'),IconButton(onPressed:busy?null:()=>setState(()=>liste.removeAt(i)),icon:const Icon(Icons.delete))])),
 Text('Genel Toplam: ${tlYazi(toplam)}',style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
 ElevatedButton(onPressed:busy||liste.isEmpty?null:() async {
 setState(()=>busy=true);
 try{
 final kayitlar=alimKayitlari();
 final tarih=DateTime.now().toIso8601String();
 kayitlar.addAll(liste.map((e)=>{...e,'firma':widget.firma['Firma Adı'],'tarih':tarih}));
 if(!await tercihler.setString('alim_islemleri',jsonEncode(kayitlar)))throw Exception('Kayıt başarısız');
 if(!mounted)return;
 setState((){liste.clear();secim=null;miktar.clear();fiyat.clear();});
 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kayıt başarılı')));
 }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Kayıt başarısız: $e')));}
 finally{if(mounted)setState(()=>busy=false);}
 },child:const Text('Kaydet'))
 ]));
 }
}
class AlimGecmis extends StatelessWidget {
 final String ad;
 const AlimGecmis({super.key,required this.ad});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Geçmiş Alınmış Ürünler')),body:ListView(children:[for(final r in alimKayitlari().reversed.where((r)=>r['firma']==ad)) ListTile(title:Text(r['iade']==true ? 'İade — ${r['urun']}' : r['urun'].toString(),style:TextStyle(color:r['iade']==true?Colors.red:null)),subtitle:Text('${r['miktar']} ${r['birim']} — ${r['tarih']}'),trailing:Text('${tlYazi(alimToplam(r))}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.green)))]));
}
class AlimHesap extends StatelessWidget {
 final String ad;
 const AlimHesap({super.key,required this.ad});
 @override Widget build(BuildContext context){
 final borc=odemeBakiye(ad);
 return Scaffold(appBar:AppBar(title:const Text('Hesap Özeti')),body:ListView(children:[ListTile(title:const Text('Alacaklıyım'),trailing:Text('${tlYazi(borc<0?-borc:0.0)}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.green))),ListTile(title:const Text('Verecekliyim'),trailing:Text('${tlYazi(borc>0?borc:0.0)}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.red)))]));
 }
}
class AlimStok extends StatelessWidget {
 const AlimStok({super.key});
 @override Widget build(BuildContext context){
 final stok=<String,double>{};
 for(final r in alimKayitlari()){final k='${r['urun']} — ${r['birim']}';stok[k]=(stok[k]??0)+(r['miktar'] as num).toDouble()*(r['iade']==true?-1:1);}
 for(final r in verimKayitlari()){final k='${r['urun']} — ${r['birim']}';stok[k]=(stok[k]??0)-(r['miktar'] as num).toDouble()*(r['iade']==true?-1:1);}
 return Scaffold(appBar:AppBar(title:const Text('Stok / Kalan Ürünler')),body:ListView(children:[for(final e in stok.entries) ListTile(title:Text(e.key),trailing:Text(e.value.toString()))]));
 }
}

class AlimIade extends StatefulWidget {
 final String ad;
 const AlimIade({super.key,required this.ad});
 @override State<AlimIade> createState()=>_AlimIadeState();
}
class _AlimIadeState extends State<AlimIade>{
 bool busy=false;
 Future<void> duzenle(int index, {required bool yeni}) async {
 if(busy)return;
 final records=alimKayitlari();
 final r=records[index];
 final q=TextEditingController(text:yeni?'':r['miktar'].toString());
 final p=TextEditingController(text:tlYazi(r['fiyat'] as num, ek:false));
 String? hata;
 final result=await showDialog<Map<String,dynamic>>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,ss)=>AlertDialog(title:Text(yeni?'Ürün İadesi':'İade Düzenle'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
 Text('${r['urun']} — ${r['birim']}'),
 TextField(controller:q,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'İade miktarı')),
 TextField(controller:p,inputFormatters: [TlGirisFormatter()],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Birim fiyatı (TL)',hintText:'1.500,50')),
 if(hata!=null)Text(hata!,style:const TextStyle(color:Colors.red))
 ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Vazgeç')),TextButton(onPressed:(){
 final a=double.tryParse(q.text.replaceAll(',','.')),b=tlOku(p.text);
 if(a==null||b==null||!a.isFinite||!b.isFinite||a<=0||b<=0||!(a*b).isFinite){ss(()=>hata='Geçerli miktar ve fiyat girin.');return;}
 double kalan=0;
 for(int j=0;j<records.length;j++){final x=records[j];if(!yeni&&j==index)continue;if(x['firma']==widget.ad&&x['urun']==r['urun']&&x['birim']==r['birim'])kalan+=(x['miktar'] as num).toDouble()*(x['iade']==true?-1:1);}
 if(a>kalan+0.0000001){ss(()=>hata='İade miktarı kalan alım miktarını aşamaz.');return;}
 Navigator.pop(ctx,<String,dynamic>{...r,'iade':true,'miktar':a,'fiyat':b,'toplam':a*b,'tarih':yeni?DateTime.now().toIso8601String():r['tarih'],'duzenleme':DateTime.now().toIso8601String()});
 },child:const Text('Kaydet'))])));
 if(!mounted||result==null)return;
 setState(()=>busy=true);
 try{if(yeni){records.add(result);}else{records[index]=result;}
 if(!await tercihler.setString('alim_islemleri',jsonEncode(records)))throw Exception('Kayıt başarısız');
 if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('İade kaydedildi')));
 }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Kayıt başarısız: $e')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context){
 final records=alimKayitlari();
 return Scaffold(appBar:AppBar(title:const Text('Ürün İadesi')),body:ListView(children:[
 const ListTile(title:Text('İade edilecek alış kaydını seçin')),
 for(int i=0;i<records.length;i++)if(records[i]['firma']==widget.ad&&records[i]['iade']!=true)ListTile(title:Text(records[i]['urun'].toString()),subtitle:Text('${records[i]['miktar']} ${records[i]['birim']} — ${records[i]['tarih']}'),trailing:TextButton(onPressed:busy?null:()=>duzenle(i,yeni:true),child:const Text('İade Et'))),
 const Divider(),const ListTile(title:Text('Geçmiş İadeler')),
 for(int i=0;i<records.length;i++)if(records[i]['firma']==widget.ad&&records[i]['iade']==true)ListTile(title:Text(records[i]['urun'].toString(),style:const TextStyle(color:Colors.red)),subtitle:Text('${records[i]['miktar']} ${records[i]['birim']} — ${tlYazi(alimToplam(records[i]))}'),trailing:IconButton(onPressed:busy?null:()=>duzenle(i,yeni:false),icon:const Icon(Icons.edit)))
 ]));
 }
}

List<Map<String,dynamic>> odemeler()=> (jsonDecode(tercihler.getString('alim_odemeler')??'[]') as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
double odemeBakiye(String ad)=>alimKayitlari().where((r)=>r['firma']==ad).fold<double>(0,(s,r)=>s+alimToplam(r))-odemeler().where((r)=>r['firma']==ad).fold<double>(0,(s,r)=>s+(r['tutar'] as num).toDouble());
String odemeBakiyeYazi(double b)=>'${b<0?'Alacaklıyım':'Verecekliyim'}: ${tlYazi(b.abs())}';
class AlimOdeme extends StatefulWidget {
 final String ad; final int? index;
 const AlimOdeme({super.key,required this.ad,this.index});
 @override State<AlimOdeme> createState()=>_AlimOdemeState();
}
class _AlimOdemeState extends State<AlimOdeme>{
 final tutar=TextEditingController(), not=TextEditingController();
 String yontem='Nakit'; bool busy=false; late String tarih; double eski=0;
 @override void initState(){super.initState(); tarih=DateTime.now().toIso8601String(); if(widget.index!=null){final r=odemeler()[widget.index!]; eski=(r['tutar'] as num).toDouble();tutar.text=tlYazi(eski, ek:false);not.text=r['not']?.toString()??'';yontem=r['yontem'].toString();tarih=r['tarih'].toString();}}
 @override void dispose(){tutar.dispose();not.dispose();super.dispose();}
 double? get miktar=>tlOku(tutar.text);
 Future<void> kaydet() async {
 if(busy)return; final v=miktar;
 if(v==null||!v.isFinite||v<0.01||v>1000000000000){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Geçerli tutar girin.')));return;}
 setState(()=>busy=true);
 try{final records=odemeler();final r=<String,dynamic>{'firma':widget.ad,'tutar':(v*100).round()/100,'yontem':yontem,'not':not.text.trim(),'tarih':widget.index==null?DateTime.now().toIso8601String():tarih};
 if(widget.index==null){records.add(r);}else{records[widget.index!]=r;}
 if(!await tercihler.setString('alim_odemeler',jsonEncode(records)))throw Exception('Kayıt başarısız');
 if(mounted)Navigator.pop(context,true);
 }catch(e){if(mounted){setState(()=>busy=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Kayıt başarısız: $e')));}}
 }
 @override Widget build(BuildContext context){final b=odemeBakiye(widget.ad);final v=miktar;final preview=v!=null&&v.isFinite&&v>0&&v<=1000000000000?(v*100).round()/100:0.0;
 return Scaffold(appBar:AppBar(title:Text(widget.index==null?'Tahsilat Yap':'Tahsilat Düzenle')),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text(widget.ad),Text(tarih.replaceFirst('T',' ').split('.').first),Text(odemeBakiyeYazi(b),style:const TextStyle(fontSize:22)),
 TextField(controller:tutar,inputFormatters: [TlGirisFormatter()],enabled:!busy,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Tahsilat tutarı (TL)',hintText:'1.500,50'),onChanged:(_)=>setState((){})),
 DropdownButtonFormField<String>(value:yontem,decoration:const InputDecoration(labelText:'Ödeme şekli'),items:['Nakit','Kart','Havale / EFT'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:busy?null:(v)=>setState(()=>yontem=v!)),
 TextField(controller:not,enabled:!busy,decoration:const InputDecoration(labelText:'Açıklama (isteğe bağlı)')),
 const SizedBox(height:16),Text('İşlem sonrası — ${odemeBakiyeYazi(b+eski-preview)}'),ElevatedButton(onPressed:busy?null:kaydet,child:const Text('Kaydet'))]));}
}
class AlimOdemeGecmis extends StatefulWidget {
 final String ad; const AlimOdemeGecmis({super.key,required this.ad});
 @override State<AlimOdemeGecmis> createState()=>_AlimOdemeGecmisState();
}
class _AlimOdemeGecmisState extends State<AlimOdemeGecmis>{
 bool busy=false;
 Future<void> sil(int i) async {
 if(busy)return;setState(()=>busy=true);
 try{final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Tahsilat silinsin mi?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Vazgeç')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Sil'))]));
 if(yes!=true||!mounted)return;final records=odemeler();records.removeAt(i);
 if(!await tercihler.setString('alim_odemeler',jsonEncode(records)))throw Exception('Silinemedi');
 }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context){final records=odemeler();return Scaffold(appBar:AppBar(title:const Text('Geçmiş Tahsilat')),body:ListView(children:[
 ListTile(title:Text.rich(TextSpan(children:[TextSpan(text:odemeBakiye(widget.ad)<0?'Alacaklıyım: ':'Verecekliyim: '),TextSpan(text:tlYazi(odemeBakiye(widget.ad).abs()),style:TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:odemeBakiye(widget.ad)<0?Colors.green:Colors.red))]))),
 for(int i=records.length-1;i>=0;i--)if(records[i]['firma']==widget.ad)ListTile(title:Text.rich(TextSpan(children:[TextSpan(text:tlYazi(records[i]['tutar'] as num),style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.green)),TextSpan(text:' — ${records[i]['yontem']}')])),subtitle:Text('${records[i]['tarih']}\n${records[i]['not']??''}'),trailing:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(icon:const Icon(Icons.edit),onPressed:busy?null:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>AlimOdeme(ad:widget.ad,index:i)));if(mounted)setState((){});}),IconButton(icon:const Icon(Icons.delete),onPressed:busy?null:()=>sil(i))]))]));}
}

class VerimFirmaIsimleri extends StatelessWidget {
  const VerimFirmaIsimleri({super.key});
  @override
  Widget build(BuildContext context) {
    final firmalar = (jsonDecode(tercihler.getString('verim_firmalari_v21') ?? '[]') as List)
        .map((e) => Map<String,dynamic>.from(e as Map)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Ürün Verdiğim Yerler')),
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
                builder: (_) => VerimFirmaMenu(ad: firma['Firma Adı'].toString(), firma: firma),
              )),
              child: Text(firma['Firma Adı'].toString(), textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}

class VerimFirmaMenu extends StatelessWidget {
  final String ad;
  final Map<String,dynamic> firma;
  const VerimFirmaMenu({super.key, required this.ad, required this.firma});
  @override
  Widget build(BuildContext context) {
    const basliklar = ['Ürün Ver', 'Geçmiş Verilmiş Ürünler', 'Tahsilat Yap', 'Geçmiş Tahsilat', 'Ürün İadesi', 'Hesap Özeti Alacak Verecek'];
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
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => i == 0 ? VerimKayit(firma: firma) : i == 1 ? VerimGecmis(ad: ad) : i == 2 ? VerimOdeme(ad: ad) : i == 3 ? VerimOdemeGecmis(ad: ad) : i == 4 ? VerimIade(ad: ad) : i == 5 ? VerimHesap(ad: ad) : Scaffold(appBar: AppBar(title: Text(basliklar[i])), body: const Center(child: Text('Bu bölüm henüz hazırlanıyor.'))))),
              child: Text(basliklar[i], textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}

List<Map<String,dynamic>> verimKayitlari() => (jsonDecode(tercihler.getString('verim_islemleri') ?? '[]') as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
double verimToplam(Map<String,dynamic> r) => (r['toplam'] as num).toDouble() * (r['iade']==true ? -1 : 1);
class VerimKayit extends StatefulWidget {
 final Map<String,dynamic> firma;
 const VerimKayit({super.key,required this.firma});
 @override State<VerimKayit> createState()=>_VerimKayitState();
}
class _VerimKayitState extends State<VerimKayit> {
 int? secim;
 final miktar=TextEditingController(), fiyat=TextEditingController();
 final List<Map<String,dynamic>> liste=[];
 bool busy=false;
 double get toplam=>liste.fold(0.0,(s,e)=>s+verimToplam(e));
 double? sayi(String s)=>double.tryParse(s.trim().replaceAll(',','.'));
 @override void dispose(){miktar.dispose();fiyat.dispose();super.dispose();}
 @override Widget build(BuildContext context){
 final urunler=widget.firma['urunler'] as List? ?? [];
 return Scaffold(appBar:AppBar(title:Text('${widget.firma['Firma Adı']} — Ürün Ver')),body:ListView(padding:const EdgeInsets.all(16),children:[
 DropdownButtonFormField<int>(value:secim,isExpanded:true,decoration:const InputDecoration(labelText:'Ürün seç'),items:[for(int i=0;i<urunler.length;i++) DropdownMenuItem(value:i,child:Text('${urunler[i]['Ürün Adı']} — ${urunler[i]['Ölçü Birimi']}'))],onChanged:busy?null:(v)=>setState(()=>secim=v)),
 TextField(controller:miktar,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Miktar')),
 TextField(controller:fiyat,inputFormatters: [TlGirisFormatter()],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Birim fiyatı (TL)',hintText:'1.500,50')),
 const SizedBox(height:12),
 ElevatedButton(onPressed:busy?null:(){
 final q=sayi(miktar.text),p=tlOku(fiyat.text);
 if(secim==null||q==null||p==null||!q.isFinite||!p.isFinite||q<=0||p<=0||!(q*p).isFinite){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ürün, miktar ve fiyat girin.')));return;}
 final u=urunler[secim!];
 setState((){liste.add({'urun':u['Ürün Adı'],'birim':u['Ölçü Birimi'],'miktar':q,'fiyat':p,'toplam':q*p});miktar.clear();fiyat.clear();secim=null;});
 },child:const Text('Listeye Ekle')),
 for(int i=0;i<liste.length;i++) ListTile(title:Text(liste[i]['urun'].toString()),subtitle:Text('${liste[i]['miktar']} ${liste[i]['birim']}'),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Text('${tlYazi(verimToplam(liste[i]))}'),IconButton(onPressed:busy?null:()=>setState(()=>liste.removeAt(i)),icon:const Icon(Icons.delete))])),
 Text('Genel Toplam: ${tlYazi(toplam)}',style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
 ElevatedButton(onPressed:busy||liste.isEmpty?null:() async {
 setState(()=>busy=true);
 try{
 final kayitlar=verimKayitlari();
 final tarih=DateTime.now().toIso8601String();
 kayitlar.addAll(liste.map((e)=>{...e,'firma':widget.firma['Firma Adı'],'tarih':tarih}));
 if(!await tercihler.setString('verim_islemleri',jsonEncode(kayitlar)))throw Exception('Kayıt başarısız');
 if(!mounted)return;
 setState((){liste.clear();secim=null;miktar.clear();fiyat.clear();});
 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kayıt başarılı')));
 }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Kayıt başarısız: $e')));}
 finally{if(mounted)setState(()=>busy=false);}
 },child:const Text('Kaydet'))
 ]));
 }
}
class VerimGecmis extends StatelessWidget {
 final String ad;
 const VerimGecmis({super.key,required this.ad});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Geçmiş Verilmiş Ürünler')),body:ListView(children:[for(final r in verimKayitlari().reversed.where((r)=>r['firma']==ad)) ListTile(title:Text(r['iade']==true ? 'İade — ${r['urun']}' : r['urun'].toString(),style:TextStyle(color:r['iade']==true?Colors.red:null)),subtitle:Text('${r['miktar']} ${r['birim']} — ${r['tarih']}'),trailing:Text('${tlYazi(verimToplam(r))}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.green)))]));
}
class VerimHesap extends StatelessWidget {
 final String ad;
 const VerimHesap({super.key,required this.ad});
 @override Widget build(BuildContext context){
 final borc=verimOdemeBakiye(ad);
 return Scaffold(appBar:AppBar(title:const Text('Hesap Özeti')),body:ListView(children:[ListTile(title:const Text('Alacaklıyım'),trailing:Text('${tlYazi(borc>0?borc:0.0)}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.green))),ListTile(title:const Text('Verecekliyim'),trailing:Text('${tlYazi(borc<0?-borc:0.0)}',style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.red)))]));
 }
}
class VerimIade extends StatefulWidget {
 final String ad;
 const VerimIade({super.key,required this.ad});
 @override State<VerimIade> createState()=>_VerimIadeState();
}
class _VerimIadeState extends State<VerimIade>{
 bool busy=false;
 Future<void> duzenle(int index, {required bool yeni}) async {
 if(busy)return;
 final records=verimKayitlari();
 final r=records[index];
 final q=TextEditingController(text:yeni?'':r['miktar'].toString());
 final p=TextEditingController(text:tlYazi(r['fiyat'] as num, ek:false));
 String? hata;
 final result=await showDialog<Map<String,dynamic>>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,ss)=>AlertDialog(title:Text(yeni?'Ürün İadesi':'İade Düzenle'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
 Text('${r['urun']} — ${r['birim']}'),
 TextField(controller:q,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'İade miktarı')),
 TextField(controller:p,inputFormatters: [TlGirisFormatter()],keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Birim fiyatı (TL)',hintText:'1.500,50')),
 if(hata!=null)Text(hata!,style:const TextStyle(color:Colors.red))
 ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Vazgeç')),TextButton(onPressed:(){
 final a=double.tryParse(q.text.replaceAll(',','.')),b=tlOku(p.text);
 if(a==null||b==null||!a.isFinite||!b.isFinite||a<=0||b<=0||!(a*b).isFinite){ss(()=>hata='Geçerli miktar ve fiyat girin.');return;}
 double kalan=0;
 for(int j=0;j<records.length;j++){final x=records[j];if(!yeni&&j==index)continue;if(x['firma']==widget.ad&&x['urun']==r['urun']&&x['birim']==r['birim'])kalan+=(x['miktar'] as num).toDouble()*(x['iade']==true?-1:1);}
 if(a>kalan+0.0000001){ss(()=>hata='İade miktarı kalan satış miktarını aşamaz.');return;}
 Navigator.pop(ctx,<String,dynamic>{...r,'iade':true,'miktar':a,'fiyat':b,'toplam':a*b,'tarih':yeni?DateTime.now().toIso8601String():r['tarih'],'duzenleme':DateTime.now().toIso8601String()});
 },child:const Text('Kaydet'))])));
 if(!mounted||result==null)return;
 setState(()=>busy=true);
 try{if(yeni){records.add(result);}else{records[index]=result;}
 if(!await tercihler.setString('verim_islemleri',jsonEncode(records)))throw Exception('Kayıt başarısız');
 if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('İade kaydedildi')));
 }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Kayıt başarısız: $e')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context){
 final records=verimKayitlari();
 return Scaffold(appBar:AppBar(title:const Text('Ürün İadesi')),body:ListView(children:[
 const ListTile(title:Text('İade edilecek satış kaydını seçin')),
 for(int i=0;i<records.length;i++)if(records[i]['firma']==widget.ad&&records[i]['iade']!=true)ListTile(title:Text(records[i]['urun'].toString()),subtitle:Text('${records[i]['miktar']} ${records[i]['birim']} — ${records[i]['tarih']}'),trailing:TextButton(onPressed:busy?null:()=>duzenle(i,yeni:true),child:const Text('İade Et'))),
 const Divider(),const ListTile(title:Text('Geçmiş İadeler')),
 for(int i=0;i<records.length;i++)if(records[i]['firma']==widget.ad&&records[i]['iade']==true)ListTile(title:Text(records[i]['urun'].toString(),style:const TextStyle(color:Colors.red)),subtitle:Text('${records[i]['miktar']} ${records[i]['birim']} — ${tlYazi(verimToplam(records[i]))}'),trailing:IconButton(onPressed:busy?null:()=>duzenle(i,yeni:false),icon:const Icon(Icons.edit)))
 ]));
 }
}

List<Map<String,dynamic>> verimOdemeler()=> (jsonDecode(tercihler.getString('verim_verimOdemeler')??'[]') as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
double verimOdemeBakiye(String ad)=>verimKayitlari().where((r)=>r['firma']==ad).fold<double>(0,(s,r)=>s+verimToplam(r))-verimOdemeler().where((r)=>r['firma']==ad).fold<double>(0,(s,r)=>s+(r['tutar'] as num).toDouble());
String verimOdemeBakiyeYazi(double b)=>'${b>0?'Alacaklıyım':'Verecekliyim'}: ${tlYazi(b.abs())}';
class VerimOdeme extends StatefulWidget {
 final String ad; final int? index;
 const VerimOdeme({super.key,required this.ad,this.index});
 @override State<VerimOdeme> createState()=>_VerimOdemeState();
}
class _VerimOdemeState extends State<VerimOdeme>{
 final tutar=TextEditingController(), not=TextEditingController();
 String yontem='Nakit'; bool busy=false; late String tarih; double eski=0;
 @override void initState(){super.initState(); tarih=DateTime.now().toIso8601String(); if(widget.index!=null){final r=verimOdemeler()[widget.index!]; eski=(r['tutar'] as num).toDouble();tutar.text=tlYazi(eski, ek:false);not.text=r['not']?.toString()??'';yontem=r['yontem'].toString();tarih=r['tarih'].toString();}}
 @override void dispose(){tutar.dispose();not.dispose();super.dispose();}
 double? get miktar=>tlOku(tutar.text);
 Future<void> kaydet() async {
 if(busy)return; final v=miktar;
 if(v==null||!v.isFinite||v<0.01||v>1000000000000){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Geçerli tutar girin.')));return;}
 setState(()=>busy=true);
 try{final records=verimOdemeler();final r=<String,dynamic>{'firma':widget.ad,'tutar':(v*100).round()/100,'yontem':yontem,'not':not.text.trim(),'tarih':widget.index==null?DateTime.now().toIso8601String():tarih};
 if(widget.index==null){records.add(r);}else{records[widget.index!]=r;}
 if(!await tercihler.setString('verim_verimOdemeler',jsonEncode(records)))throw Exception('Kayıt başarısız');
 if(mounted)Navigator.pop(context,true);
 }catch(e){if(mounted){setState(()=>busy=false);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Kayıt başarısız: $e')));}}
 }
 @override Widget build(BuildContext context){final b=verimOdemeBakiye(widget.ad);final v=miktar;final preview=v!=null&&v.isFinite&&v>0&&v<=1000000000000?(v*100).round()/100:0.0;
 return Scaffold(appBar:AppBar(title:Text(widget.index==null?'Tahsilat Yap':'Tahsilat Düzenle')),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text(widget.ad),Text(tarih.replaceFirst('T',' ').split('.').first),Text(verimOdemeBakiyeYazi(b),style:const TextStyle(fontSize:22)),
 TextField(controller:tutar,inputFormatters: [TlGirisFormatter()],enabled:!busy,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Tahsilat tutarı (TL)',hintText:'1.500,50'),onChanged:(_)=>setState((){})),
 DropdownButtonFormField<String>(value:yontem,decoration:const InputDecoration(labelText:'Ödeme şekli'),items:['Nakit','Kart','Havale / EFT'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:busy?null:(v)=>setState(()=>yontem=v!)),
 TextField(controller:not,enabled:!busy,decoration:const InputDecoration(labelText:'Açıklama (isteğe bağlı)')),
 const SizedBox(height:16),Text('İşlem sonrası — ${verimOdemeBakiyeYazi(b+eski-preview)}'),ElevatedButton(onPressed:busy?null:kaydet,child:const Text('Kaydet'))]));}
}
class VerimOdemeGecmis extends StatefulWidget {
 final String ad; const VerimOdemeGecmis({super.key,required this.ad});
 @override State<VerimOdemeGecmis> createState()=>_VerimOdemeGecmisState();
}
class _VerimOdemeGecmisState extends State<VerimOdemeGecmis>{
 bool busy=false;
 Future<void> sil(int i) async {
 if(busy)return;setState(()=>busy=true);
 try{final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Tahsilat silinsin mi?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Vazgeç')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Sil'))]));
 if(yes!=true||!mounted)return;final records=verimOdemeler();records.removeAt(i);
 if(!await tercihler.setString('verim_verimOdemeler',jsonEncode(records)))throw Exception('Silinemedi');
 }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}
 finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context){final records=verimOdemeler();return Scaffold(appBar:AppBar(title:const Text('Geçmiş Tahsilat')),body:ListView(children:[
 ListTile(title:Text.rich(TextSpan(children:[TextSpan(text:verimOdemeBakiye(widget.ad)>0?'Alacaklıyım: ':'Verecekliyim: '),TextSpan(text:tlYazi(verimOdemeBakiye(widget.ad).abs()),style:TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:verimOdemeBakiye(widget.ad)>0?Colors.green:Colors.red))]))),
 for(int i=records.length-1;i>=0;i--)if(records[i]['firma']==widget.ad)ListTile(title:Text.rich(TextSpan(children:[TextSpan(text:tlYazi(records[i]['tutar'] as num),style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:Colors.green)),TextSpan(text:' — ${records[i]['yontem']}')])),subtitle:Text('${records[i]['tarih']}\n${records[i]['not']??''}'),trailing:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(icon:const Icon(Icons.edit),onPressed:busy?null:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>VerimOdeme(ad:widget.ad,index:i)));if(mounted)setState((){});}),IconButton(icon:const Icon(Icons.delete),onPressed:busy?null:()=>sil(i))]))]));}
}


Future<void> mmtSifirla(BuildContext context) async {
  final secim = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Sıfırlama'),
      content: const Text('Firma, ürün, alım, ödeme ve diğer kayıtlar silinecektir. Bu işlem geri alınamaz.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Vazgeç')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Veri Yedekle ve Sıfırla')),
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Yedeklemeden Sıfırla', style: TextStyle(color: Colors.red))),
      ],
    ),
  );
  if (secim == null || !context.mounted) return;
  final onay = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Son Onay'),
      content: const Text('Tüm işlem ve tanım kayıtları silinsin mi?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Evet, Sıfırla')),
      ],
    ),
  );
  if (onay != true || !context.mounted) return;
  try {
    final keys = tercihler.getKeys().where((k) => !k.startsWith('home_visible_')).toList();
    if (secim) {
      final data = {for (final k in keys) k: tercihler.get(k)};
      final bytes = Uint8List.fromList(utf8.encode(jsonEncode({'format': 'MMT-1', 'date': DateTime.now().toIso8601String(), 'data': data})));
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'MMT yedeğini kaydet',
        fileName: 'MMT-yedek-${DateTime.now().millisecondsSinceEpoch}.json',
        bytes: bytes,
      );
      if (path == null) return;
    }
    for (final k in keys) {
      if (!await tercihler.remove(k)) throw Exception('Kayıt silinemedi');
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sıfırlama tamamlandı')));
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('İşlem tamamlanamadı: $e')));
  }
}

String tlYazi(num deger, {bool ek = true}) {
  final parcalar = deger.abs().toStringAsFixed(2).split('.');
  final tam = parcalar[0];
  final sonuc = StringBuffer();
  for (var i = 0; i < tam.length; i++) {
    if (i > 0 && (tam.length - i) % 3 == 0) sonuc.write('.');
    sonuc.write(tam[i]);
  }
  final kurus = parcalar[1] == '00' ? '' : ',' + parcalar[1];
  final eksi = deger < 0 && (tam != '0' || kurus.isNotEmpty) ? '-' : '';
  return eksi + sonuc.toString() + kurus + (ek ? ' TL' : '');
}

double? tlOku(String metin) {
  final s = metin.trim();
  if (!RegExp(r'^(?:[0-9]+|[0-9]{1,3}(?:\.[0-9]{3})+)(?:,[0-9]{1,2})?$').hasMatch(s)) return null;
  return double.tryParse(s.replaceAll('.', '').replaceAll(',', '.'));
}

class TlGirisFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (!newValue.composing.isCollapsed) return newValue;
    var raw = newValue.text.replaceAll('.', '');
    if (!RegExp(r'^[0-9]*(?:,[0-9]{0,2})?$').hasMatch(raw)) return oldValue;
    if (raw.startsWith(',')) raw = '0' + raw;
    final parts = raw.split(',');
    final whole = parts[0];
    final out = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) out.write('.');
      out.write(whole[i]);
    }
    if (parts.length > 1) out.write(',' + parts[1]);
    final formatted = out.toString();
    final offset = newValue.selection.extentOffset.clamp(0, newValue.text.length).toInt();
    final count = newValue.text.substring(0, offset).replaceAll('.', '').length;
    var cursor = 0;
    var seen = 0;
    while (cursor < formatted.length && seen < count) {
      if (formatted[cursor] != '.') seen++;
      cursor++;
    }
    if (offset == newValue.text.length) cursor = formatted.length;
    return TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: cursor));
  }
}
