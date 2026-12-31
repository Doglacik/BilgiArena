part of 'main.dart';

const siteUrl='https://doglacik.github.io/Quizvion/';
const privacyUrl='${siteUrl}privacy.html';
const termsUrl='${siteUrl}terms.html';
const storeUrl='https://play.google.com/store/apps/details?id=com.doglacik.quizvion';
const supportEmail='doglacik@gmail.com';
const releaseChannel=MethodChannel('com.doglacik.quizvion/links');

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key,required this.size});
  @override Widget build(BuildContext context)=>ClipRRect(borderRadius:BorderRadius.circular(size*.23),
    child:Image.asset('assets/branding/logo.png',width:size,height:size,fit:BoxFit.cover,semanticLabel:'Quizvion'));
}

class WelcomePage extends StatelessWidget{
  final Future<void> Function() onFinish;
  const WelcomePage({super.key,required this.onFinish});
  @override Widget build(BuildContext context)=>Scaffold(
    body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(
      constraints:const BoxConstraints(maxWidth:440),child:Column(children:[
        const BrandMark(size:122),const SizedBox(height:22),
        const Text('Quizvion',style:TextStyle(fontSize:36,letterSpacing:-1.2,fontWeight:FontWeight.w900)),
        const SizedBox(height:8),Text('Bilgini keşfet, kendi rekorunu aş.',textAlign:TextAlign.center,style:TextStyle(fontSize:16,color:Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height:23),
        const Tile(child:Column(children:[
          WelcomeFeature(icon:Icons.quiz_rounded,color:violet,title:'2.000 soru',subtitle:'12 kategori, görseller ve farklı oyun modları'),
          Divider(height:25),
          WelcomeFeature(icon:Icons.emoji_events_rounded,color:gold,title:'Her gün yeni mücadele',subtitle:'XP, jeton, rozetler ve günlük yarışmalar'),
          Divider(height:25),
          WelcomeFeature(icon:Icons.insights_rounded,color:mint,title:'Kendi ilerlemeni izle',subtitle:'Yanlışlarını tekrar çöz ve gelişimini takip et'),
        ])),
        const SizedBox(height:24),
        SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:onFinish,icon:const Icon(Icons.play_arrow_rounded),label:const Text('Quizvion’a başla'))),
        const SizedBox(height:10),
        Wrap(alignment:WrapAlignment.center,children:[
          TextButton(onPressed:()=>openLegal(context,true),child:const Text('Gizlilik politikası')),
          TextButton(onPressed:()=>openLegal(context,false),child:const Text('Kullanım koşulları')),
        ]),
      ]))))));
}
class WelcomeFeature extends StatelessWidget{
  final IconData icon;final Color color;final String title,subtitle;
  const WelcomeFeature({super.key,required this.icon,required this.color,required this.title,required this.subtitle});
  @override Widget build(BuildContext context)=>Row(children:[
    Container(width:45,height:45,decoration:BoxDecoration(color:color.withValues(alpha:.16),borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:color,size:25)),
    const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w800)),
      Text(subtitle,style:TextStyle(color:Theme.of(context).colorScheme.onSurfaceVariant,fontSize:12)),
    ])),
  ]);
}
Future<void> launchLink(BuildContext context,String url,{String method='open'}) async{
  try{
    final success=await releaseChannel.invokeMethod<bool>(method,{'value':url});
    if(success==true)return;
  }catch(_){}
  await Clipboard.setData(ClipboardData(text:url));
  if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bağlantı panoya kopyalandı.')));
}
void openLegal(BuildContext context,bool privacy)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LegalPage(privacy:privacy)));
class LegalPage extends StatelessWidget{
  final bool privacy;
  const LegalPage({super.key,required this.privacy});
  @override Widget build(BuildContext context){
    final title=privacy?'Gizlilik politikası':'Kullanım koşulları',url=privacy?privacyUrl:termsUrl;
    return Scaffold(appBar:AppBar(title:Text(title)),body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
      FilledButton.icon(onPressed:()=>launchLink(context,url),icon:const Icon(Icons.open_in_new),label:const Text('Tarayıcıda aç')),
      const SizedBox(height:8),OutlinedButton.icon(onPressed:()async{
        await Clipboard.setData(ClipboardData(text:url));
        if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bağlantı kopyalandı.')));
      },icon:const Icon(Icons.copy),label:const Text('Bağlantıyı kopyala')),
      const SizedBox(height:18),
      FutureBuilder<String>(future:rootBundle.loadString(privacy?'assets/legal/privacy.txt':'assets/legal/terms.txt'),builder:(context,snapshot){
        if(snapshot.hasError)return const Text('Çevrimdışı belge okunamadı. Tarayıcı bağlantısını kullanabilirsin.');
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        return SelectableText(snapshot.data!,style:const TextStyle(fontSize:14,height:1.6));
      }),
    ])));
  }
}
class ReleaseLinks extends StatelessWidget{
  final ArenaAds ads;
  const ReleaseLinks({super.key,required this.ads});
  @override Widget build(BuildContext context)=>Tile(padding:EdgeInsets.zero,child:Column(children:[
    ValueListenableBuilder<String>(valueListenable:ads.privacyStatus,builder:(context,status,_)=>ListTile(
      leading:const Icon(Icons.privacy_tip_outlined),title:const Text('Reklam izinleri'),subtitle:Text(status),
      trailing:const Icon(Icons.chevron_right_rounded),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ConsentPage(ads:ads))))),
    const Divider(height:1),
    ListTile(leading:const Icon(Icons.policy_outlined),title:const Text('Gizlilik politikası'),onTap:()=>openLegal(context,true)),
    const Divider(height:1),
    ListTile(leading:const Icon(Icons.description_outlined),title:const Text('Kullanım koşulları'),onTap:()=>openLegal(context,false)),
    const Divider(height:1),
    ListTile(leading:const Icon(Icons.share_outlined),title:const Text('Quizvion’u paylaş'),onTap:()=>launchLink(context,'Quizvion – 2.000 soruyla bilgini test et! $siteUrl',method:'share')),
    const Divider(height:1),
    ListTile(leading:const Icon(Icons.star_outline_rounded),title:const Text('Google Play’de değerlendir'),subtitle:const Text(ArenaAds.live?'Quizvion mağaza sayfası':'Yayın sürümünde etkinleşir'),onTap:ArenaAds.live?()=>launchLink(context,storeUrl):null),
    const Divider(height:1),
    ListTile(leading:const Icon(Icons.public),title:const Text('Web sitesi'),onTap:()=>launchLink(context,siteUrl)),
    const Divider(height:1),
    ListTile(leading:const Icon(Icons.mail_outline_rounded),title:const Text('Destek'),subtitle:const Text(supportEmail),onTap:()=>launchLink(context,'mailto:$supportEmail?subject=Quizvion%20destek')),
  ]));
}

class ConsentPage extends StatelessWidget{
  final ArenaAds ads;
  const ConsentPage({super.key,required this.ads});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Reklam izinleri')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
    Tile(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Icon(Icons.privacy_tip_outlined,color:violet,size:34),const SizedBox(height:13),
      const Text('Reklam ve gizlilik tercihleri',style:TextStyle(fontSize:21,fontWeight:FontWeight.w900)),
      const SizedBox(height:10),
      ValueListenableBuilder<String>(valueListenable:ads.privacyStatus,builder:(context,status,_)=>Text(status,style:const TextStyle(fontWeight:FontWeight.w700))),
      const SizedBox(height:9),
      const Text(ArenaAds.demo?'Bu APK yalnızca Google test reklamlarını kullanır. Canlı uygulama kimliği ve AdMob gizlilik mesajı yapılandırılınca gerçek izin akışı test edilebilir.':'Google izinleri kontrol eder. Gerekli izin ekranı tamamlanmadan reklam isteği yapılmaz. Yarışmalar reklamsız da oynanabilir.'),
      if(!ArenaAds.demo)...[
        const SizedBox(height:15),SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>unawaited(ads.refreshConsent(options:true)),child:const Text('İzinleri yönet / tekrar dene'))),
      ],
    ])),
    const SizedBox(height:12),TextButton(onPressed:()=>openLegal(context,true),child:const Text('Gizlilik politikasını incele')),
  ])));
}
