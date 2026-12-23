import 'package:flutter/material.dart';
void main() => runApp(const Mmt());
class Mmt extends StatelessWidget {
  const Mmt({super.key});
  @override Widget build(BuildContext context) => MaterialApp(title:'M.M.T',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,colorSchemeSeed:const Color(0xff172d50)),home:const Home());
}
Widget tile(String label, IconData icon, Color color, VoidCallback action) => Padding(padding:const EdgeInsets.only(bottom:12),child:FilledButton(style:FilledButton.styleFrom(backgroundColor:color,foregroundColor:Colors.white,minimumSize:const Size.fromHeight(72),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12))),onPressed:action,child:Row(children:[Icon(icon,size:30),const SizedBox(width:16),Expanded(child:Text(label,style:const TextStyle(fontSize:20))),const Icon(Icons.chevron_right)])));
class Home extends StatelessWidget {
 const Home({super.key});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Mağaza Adı'),centerTitle:true,backgroundColor:const Color(0xff172d50),foregroundColor:Colors.white),body:Padding(padding:const EdgeInsets.all(16),child:tile('Genel Ayarlar',Icons.settings,const Color(0xff1976d2),()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const Settings())))),bottomNavigationBar:const SafeArea(child:Padding(padding:EdgeInsets.all(16),child:Text('M.M.T',textAlign:TextAlign.center))));
}
class Settings extends StatelessWidget {
 const Settings({super.key});
 void pending(BuildContext context,String label)=>showDialog<void>(context:context,builder:(c)=>AlertDialog(title:Text(label),content:const Text('Bu özellik henüz geliştirilmedi.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Tamam'))]));
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('GENEL AYARLAR'),backgroundColor:const Color(0xff172d50),foregroundColor:Colors.white),body:ListView(padding:const EdgeInsets.all(16),children:[tile('Güncelle',Icons.refresh,const Color(0xff1976d2),()=>pending(context,'Güncelle')),tile('Sıfırla',Icons.restart_alt,const Color(0xffd32f2f),()=>pending(context,'Sıfırla')),tile('Yedekleme',Icons.backup,const Color(0xff218838),()=>pending(context,'Yedekleme')),tile('Müşteri Ekle',Icons.person_add,const Color(0xffe67e22),()=>pending(context,'Müşteri Ekle'))]),bottomNavigationBar:const SafeArea(child:Padding(padding:EdgeInsets.all(16),child:Text('M.M.T',textAlign:TextAlign.center))));
}
