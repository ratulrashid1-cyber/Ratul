import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'core/quit_metrics.dart';

const bg = Color(0xFF080D12), panel = Color(0xFF111A23), mint = Color(0xFF75EBC0), muted = Color(0xFF91A39F);
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(QuitlyApp(prefs: await SharedPreferences.getInstance()));
}
class QuitlyApp extends StatelessWidget {
  final SharedPreferences prefs;
  const QuitlyApp({super.key, required this.prefs});
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'QUITLY',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: mint, secondary: mint, surface: panel),
      textTheme: ThemeData.dark().textTheme.apply(bodyColor: const Color(0xFFF2F7F5), displayColor: const Color(0xFFF2F7F5)),
      appBarTheme: const AppBarTheme(backgroundColor: bg, elevation: 0, centerTitle: false, titleTextStyle: TextStyle(color: Color(0xFFF2F7F5), fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 3)),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: const Color(0xFF0D151D), indicatorColor: mint.withOpacity(.14), labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(fontSize: 11, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500, color: states.contains(WidgetState.selected) ? mint : muted))),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: panel, labelStyle: const TextStyle(color: muted), hintStyle: const TextStyle(color: muted), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(.06))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: mint, width: 1.2))),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: Color(0xFF1B2B32)),
    ),
    home: LaunchGate(prefs: prefs));
}

class LaunchGate extends StatelessWidget {
  final SharedPreferences prefs;
  const LaunchGate({super.key, required this.prefs});
  @override
  Widget build(BuildContext context) => prefs.getBool('profileComplete') == true
      ? HomePage(prefs: prefs)
      : SetupPage(prefs: prefs);
}

class SetupPage extends StatefulWidget {
  final SharedPreferences prefs;
  const SetupPage({super.key, required this.prefs});
  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final name = TextEditingController();
  final daily = TextEditingController(text: '8');
  final price = TextEditingController(text: '300');
  final pack = TextEditingController(text: '20');
  final reason = TextEditingController();
  DateTime quitDate = DateTime.now();
  final triggers = <String>{};
  bool saving = false;

  @override
  void dispose() {
    name.dispose(); daily.dispose(); price.dispose(); pack.dispose(); reason.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    final perDay = int.tryParse(daily.text.trim());
    final packPrice = int.tryParse(price.text.trim());
    final packSize = int.tryParse(pack.text.trim());
    if (perDay == null || perDay < 1 || perDay > 100 ||
        packPrice == null || packPrice < 1 || packPrice > 100000 ||
        packSize == null || packSize < 1 || packSize > 100) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please enter valid numbers in all three fields.')));
      return;
    }
    setState(() => saving = true);
    final p = widget.prefs;
    await p.setString('displayName', name.text.trim());
    await p.setInt('perDay', perDay);
    await p.setInt('packPrice', packPrice);
    await p.setInt('packSize', packSize);
    await p.setString('quitDate', quitDate.toIso8601String());
    await p.setBool('quitDateSet', true);
    await p.setString('quitReason', reason.text.trim());
    await p.setStringList('quitTriggers', triggers.toList());
    await p.setBool('profileComplete', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => HomePage(prefs: p)));
  }

  Widget field(TextEditingController c, String label, {TextInputType type = TextInputType.text}) =>
      TextField(controller: c, keyboardType: type, decoration: InputDecoration(labelText: label));

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(22, 28, 22, 30), children: [
      const Row(children: [
        Icon(Icons.spa, color: mint, size: 30), SizedBox(width: 10),
        Text('QUITLY', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 4))
      ]),
      const SizedBox(height: 30),
      const Text('A NEW BEGINNING', style: TextStyle(color: mint, letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 11)),
      const SizedBox(height: 10),
      const Text('Let’s make your quit plan personal.',
        style: TextStyle(fontSize: 29, height: 1.15, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      const Text('A few details help QUITLY understand your habits. You can change them anytime.',
        style: TextStyle(color: muted, height: 1.5)),
      const SizedBox(height: 24),
      _section('ABOUT YOU', Icons.person_outline),
      field(name, 'Your name (optional)'),
      const SizedBox(height: 12),
      _section('YOUR SMOKING HABIT', Icons.smoking_rooms_outlined),
      field(daily, 'Cigarettes per day', type: TextInputType.number),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: field(price, 'Pack price (৳)', type: TextInputType.number)),
        const SizedBox(width: 10),
        Expanded(child: field(pack, 'Cigarettes / pack', type: TextInputType.number)),
      ]),
      const SizedBox(height: 20),
      _section('YOUR QUIT JOURNEY', Icons.flag_outlined),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(foregroundColor: mint, padding: const EdgeInsets.all(15),
          side: BorderSide(color: mint.withOpacity(.35)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        onPressed: () async {
          final d = await showDatePicker(context: context, initialDate: quitDate,
            firstDate: DateTime(2020), lastDate: DateTime.now());
          if (d != null) setState(() => quitDate = d);
        },
        icon: const Icon(Icons.calendar_month),
        label: Text('Quit start date: ${quitDate.day}/${quitDate.month}/${quitDate.year}'),
      ),
      const SizedBox(height: 18),
      _section('WHEN DO YOU FEEL THE URGE?', Icons.bolt),
      Wrap(spacing: 8, runSpacing: 6, children: [
        for (final trigger in ['After meals', 'With tea/coffee', 'Stress', 'With friends', 'Boredom', 'Anytime'])
          FilterChip(
            label: Text(trigger), selected: triggers.contains(trigger),
            onSelected: (v) => setState(() { if (v) { triggers.add(trigger); } else { triggers.remove(trigger); } }),
            selectedColor: mint.withOpacity(.2), checkmarkColor: mint,
            side: BorderSide(color: triggers.contains(trigger) ? mint.withOpacity(.6) : Colors.white12),
          ),
      ]),
      const SizedBox(height: 18),
      _section('YOUR REASON TO QUIT', Icons.favorite_outline),
      field(reason, 'What matters most to you? (optional)'),
      const SizedBox(height: 26),
      SizedBox(width: double.infinity, child: FilledButton(
        onPressed: saving ? null : finish,
        style: FilledButton.styleFrom(backgroundColor: mint, foregroundColor: bg,
          padding: const EdgeInsets.symmetric(vertical: 17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: Text(saving ? 'SAVING…' : 'CREATE MY QUIT PLAN',
          style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
      )),
      const SizedBox(height: 12),
      const Text('Your answers stay on this device. QUITLY is a support tool, not a medical diagnosis.',
        textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11, height: 1.5)),
    ])),
  );

  Widget _section(String title, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Icon(icon, color: mint, size: 18), const SizedBox(width: 8),
      Text(title, style: const TextStyle(color: mint, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.2)),
    ]),
  );
}

class HomePage extends StatefulWidget {
  final SharedPreferences prefs;
  const HomePage({super.key, required this.prefs});
  @override State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  late DateTime quitDate;
  late int perDay, packPrice, packSize;
  bool quitDateSet = false;
  bool bn = true; int tab = 0, sos = 0; Timer? timer;
  List<Map<String,dynamic>> logs = [];
  List<Map<String,dynamic>> cravings = [];
  String t(String a, String b) => bn ? a : b;
  @override void initState() {
    super.initState(); final p = widget.prefs;
    quitDateSet = p.getBool('quitDateSet') ?? false;
    quitDate = DateTime.tryParse(p.getString('quitDate') ?? '') ?? DateTime.now();
    perDay = p.getInt('perDay') ?? 10; packPrice = p.getInt('packPrice') ?? 15; packSize = p.getInt('packSize') ?? 20;
    try { logs = List<Map<String,dynamic>>.from((jsonDecode(p.getString('quitly_logs') ?? '[]') as List).map((e)=>Map<String,dynamic>.from(e))); } catch (_) {}
    try { cravings = List<Map<String,dynamic>>.from((jsonDecode(p.getString('quitly_cravings') ?? '[]') as List).map((e)=>Map<String,dynamic>.from(e))); } catch (_) {}
  }
  int get days => !quitDateSet ? 0 : DateTime.now().difference(DateTime(quitDate.year, quitDate.month, quitDate.day)).inDays.clamp(0, 99999).toInt();
  int get cigarettesLoggedSinceQuit => logs.where((e) => (e['date'] as String).compareTo(quitDate.toIso8601String().substring(0,10)) >= 0).fold<int>(0, (sum,e) => sum + ((e['count'] as int?) ?? 0));
  int get avoided => quitDateSet ? calculateAvoidedCigarettes(baselinePerDay: perDay, dailyCounts: trackedDailyCounts, fromDate: quitDate.toIso8601String().substring(0, 10), throughDate: DateTime.now().toIso8601String().substring(0, 10)) : 0;
  int get saved => (avoided / (packSize <= 0 ? 20 : packSize) * packPrice).floor();
  Map<String, int> get trackedDailyCounts {
    final counts = <String, int>{};
    for (final entry in logs) {
      final date = entry['date'] as String;
      counts.update(date, (value) => value + (entry['count'] as int), ifAbsent: () => entry['count'] as int);
    }
    return counts;
  }
  Future<void> save() async { final p=widget.prefs; await p.setString('quitDate',quitDate.toIso8601String()); await p.setBool('quitDateSet',quitDateSet); await p.setInt('perDay',perDay); await p.setInt('packPrice',packPrice); await p.setInt('packSize',packSize); }
  @override void dispose(){ timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final pages=[dashboard(), challenge(), tracker(), friends(), settings()];
    return Scaffold(appBar: AppBar(title: const Text('QUITLY',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:3)),
      actions:[TextButton(onPressed:()=>setState(()=>bn=!bn),child:Text(bn?'EN':'বাং',style:const TextStyle(color:mint)))]),
      body:SafeArea(child:pages[tab]),
      bottomNavigationBar:NavigationBar(backgroundColor:panel,indicatorColor:mint.withOpacity(.16),selectedIndex:tab,
        onDestinationSelected:(v)=>setState(()=>tab=v),destinations:[
          NavigationDestination(icon:const Icon(Icons.home_outlined),label:t('হোম','Home')),
          NavigationDestination(icon:const Icon(Icons.flag_outlined),label:t('চ্যালেঞ্জ','Challenge')),
          NavigationDestination(icon:const Icon(Icons.edit_note),label:t('হিসাব','Tracker')),
          NavigationDestination(icon:const Icon(Icons.groups_outlined),label:t('বন্ধু','Friends')),
          NavigationDestination(icon:const Icon(Icons.tune),label:t('সেটিংস','Settings'))]));
  }
  int countForDay(DateTime day) {
    final key=day.toIso8601String().substring(0,10);
    return logs.where((e)=>e['date']==key).fold<int>(0,(sum,e)=>sum+((e['count'] as int?)??0));
  }
  Widget weeklySummary()=>card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(t('গত ৭ দিনের হিসাব','LAST 7 DAYS'),style:const TextStyle(fontWeight:FontWeight.bold,letterSpacing:1)),
    const SizedBox(height:12),
    for(int i=6;i>=0;i--) Builder(builder:(context){
      final day=DateTime.now().subtract(Duration(days:i));
      final key=day.toIso8601String().substring(0,10);
      final hasLog=logs.any((e)=>e['date']==key);
      final count=countForDay(day);
      final maxValue=[perDay,count,1].reduce((a,b)=>a>b?a:b);
      return Padding(padding:const EdgeInsets.only(bottom:9),child:Row(children:[
        SizedBox(width:42,child:Text(['Sun','Mon','Tue','Wed','Thu','Fri','Sat'][day.weekday%7],style:const TextStyle(color:Colors.white60,fontSize:11))),
        Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:hasLog?count/maxValue:0,minHeight:8,backgroundColor:Colors.white10,color:count==0?mint:const Color(0xFFE4A35B)))),
        const SizedBox(width:10),SizedBox(width:24,child:Text(hasLog?'$count':'—',textAlign:TextAlign.end,style:const TextStyle(fontSize:11,color:Colors.white70)))
      ]));
    }),
    Text(t('যে দিনের লগ নেই, সেটি অজানা—০ নয়।','No log means unknown, not zero.'),style:const TextStyle(color:Colors.white38,fontSize:10))
  ]));
  Widget dashboard()=>ListView(padding:const EdgeInsets.all(18),children:[
    Text(t('প্রতিটি দিনই একটি জয়।','Every smoke-free day is a win.'),style:const TextStyle(color:Colors.white70,fontSize:16)),
    const SizedBox(height:18),
    Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(
      gradient:const LinearGradient(colors:[Color(0xFF183A36),Color(0xFF172432)]),
      borderRadius:BorderRadius.circular(24),border:Border.all(color:mint.withOpacity(.25))),
      child:Column(children:[const Icon(Icons.spa,color:mint,size:34),const SizedBox(height:10),
        Text(t('সিগারেট ছাড়া','SMOKE FREE'),style:const TextStyle(color:mint,letterSpacing:2,fontWeight:FontWeight.bold)),
        Text(quitDateSet ? '$days' : '—',style:const TextStyle(fontSize:68,fontWeight:FontWeight.w900)),
        Text(quitDateSet ? t('দিন','DAYS') : t('Quit Date সেট করো','SET YOUR QUIT DATE'),style:const TextStyle(color:Colors.white70,letterSpacing:2)),
        const SizedBox(height:14),Text(t('তুমি পারছো। চালিয়ে যাও!','You are doing it. Keep going!'))])),
    const SizedBox(height:14),Row(children:[
      Expanded(child:stat(Icons.savings_outlined,t('টাকা বেঁচেছে','MONEY SAVED'),'৳$saved')),
      const SizedBox(width:12),Expanded(child:stat(Icons.smoke_free,t('এড়ানো সিগারেট','CIGARETTES AVOIDED'),'$avoided'))]),
    const SizedBox(height:12),weeklySummary(),
    const SizedBox(height:20),Text(t('CRAVING হলে','WHEN A CRAVING HITS'),style:const TextStyle(fontWeight:FontWeight.bold)),
    const SizedBox(height:10),card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(t('ধীরে শ্বাস নাও, পানি খাও, ইচ্ছেটা কেটে যেতে একটু সময় দাও।','Breathe slowly, drink water, and give the urge time to pass.'),style:const TextStyle(color:Colors.white70)),
      const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(
        style:FilledButton.styleFrom(backgroundColor:mint,foregroundColor:bg,padding:const EdgeInsets.all(14)),
        onPressed:craving,icon:const Icon(Icons.favorite),label:Text(t('Craving SOS','CRAVING SOS'))))])),
    const SizedBox(height:12),Text(quitDateSet ? t('শুরু: ${quitDate.day}/${quitDate.month}/${quitDate.year}','Started: ${quitDate.day}/${quitDate.month}/${quitDate.year}') : t('প্রোফাইল থেকে Quit Date সেট করো।','Set your quit date in Settings.'),style:const TextStyle(color:Colors.white38))
  ]);

  Future<void> saveLogs() async { await widget.prefs.setString('quitly_logs', jsonEncode(logs)); }
  Future<void> saveCravings() async { await widget.prefs.setString('quitly_cravings', jsonEncode(cravings)); }
  double get cigarettePrice => packSize > 0 ? packPrice / packSize : 0;
  int get resistedCravings => cravings.where((e) => e['outcome'] == 'resisted').length;
  int get smokedAfterCraving => cravings.where((e) => e['outcome'] == 'smoked').fold<int>(0, (sum, e) => sum + ((e['cigarettes'] as int?) ?? 1));
  Widget tracker()=>ListView(padding:const EdgeInsets.all(18),children:[
    Text(t('সিগারেটের হিসাব','CIGARETTE TRACKER'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
    const SizedBox(height:8),Text(t('আজকের লগ: ','Today logged: ')+logs.where((e)=>e['date']==DateTime.now().toIso8601String().substring(0,10)).fold<int>(0,(s,e)=>s+(e['count'] as int)).toString(),style:const TextStyle(color:mint)),
    const SizedBox(height:12),FilledButton.icon(onPressed:()=>editLog(),icon:const Icon(Icons.add),label:Text(t('নতুন লগ যোগ','ADD LOG'))),
    const SizedBox(height:12),if(logs.isEmpty) card(Text(t('এখনো কোনো লগ নেই।','No logs yet.'))) else ...logs.reversed.map((e)=>card(ListTile(title:Text((e['count'] as int).toString()+' cigarettes'),subtitle:Text(e['date'] as String),trailing:PopupMenuButton<String>(onSelected:(v){if(v=='edit')editLog(entry:e);if(v=='delete')setState(()=>logs.remove(e));saveLogs();},itemBuilder:(_)=>[PopupMenuItem(value:'edit',child:Text(t('Edit','Edit'))),PopupMenuItem(value:'delete',child:Text(t('Delete','Delete')))])))),
    const SizedBox(height:24),
    Text(t('CRAVING DIARY','CRAVING DIARY'),style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold,letterSpacing:1)),
    const SizedBox(height:6),
    Text(t('কখন ইচ্ছা হলো, কী কারণে হলো, আর তুমি জিতলে নাকি সিগারেট খেলে—সব লিখে রাখো।','Track when the urge hit, what triggered it, and whether you resisted or smoked.'),style:const TextStyle(color:Colors.white60,fontSize:12,height:1.5)),
    const SizedBox(height:12),
    card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(t('প্রতি সিগারেটের দাম','PRICE PER CIGARETTE'),style:const TextStyle(color:Colors.white60,fontSize:10,letterSpacing:1))),Text('৳${cigarettePrice.toStringAsFixed(2)}',style:const TextStyle(color:mint,fontSize:20,fontWeight:FontWeight.bold))]),
      const SizedBox(height:10),
      Row(children:[Expanded(child:Text(t('জয়: $resistedCravings বার','RESISTED: $resistedCravings'),style:const TextStyle(color:mint,fontWeight:FontWeight.bold))),Expanded(child:Text(t('খেয়েছ: $smokedAfterCraving পিস','SMOKED: $smokedAfterCraving pcs'),textAlign:TextAlign.end,style:const TextStyle(color:Colors.white70)))]),
      const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:addCraving,icon:const Icon(Icons.bolt),label:Text(t('Craving-এর বিস্তারিত লিখি','LOG A CRAVING'))))
    ])),
    const SizedBox(height:12),
    if(cravings.isEmpty) card(Text(t('এখনো craving log নেই। ইচ্ছা হলেই এখানে লিখবে।','No craving entries yet. Log one whenever an urge hits.'),style:const TextStyle(color:Colors.white60)))
    else ...cravings.reversed.take(20).map((e){
      final when=DateTime.tryParse('${e['time']}')?.toLocal();
      final smoked=e['outcome']=='smoked';
      final mood=e['mood'] as String? ?? 'Not recorded';
      final qty=(e['cigarettes'] as int?)??1;
      final cost=smoked?cigarettePrice*qty:0;
      return Padding(padding:const EdgeInsets.only(bottom:8),child:card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Text('${when==null?'':when.toString().substring(0,16)} • ${e['trigger']??''}',style:const TextStyle(fontWeight:FontWeight.bold))),Text(smoked?t('খেয়েছ','SMOKED'):t('জিতেছ','RESISTED'),style:TextStyle(color:smoked?const Color(0xFFE4A35B):mint,fontWeight:FontWeight.bold,fontSize:11))]),
        const SizedBox(height:6),Text(t('মুড: $mood','Mood: $mood'),style:const TextStyle(color:mint,fontSize:12)),
        Text(t('ইচ্ছার তীব্রতা: ${e['intensity']}/10 • অপেক্ষা: ${e['delayMinutes']} মিনিট','Intensity: ${e['intensity']}/10 • Delay: ${e['delayMinutes']} min'),style:const TextStyle(color:Colors.white60,fontSize:12)),
        if(smoked && e['smokedAt']!=null) Text(t('সিগারেট খাওয়ার সময়: ${e['smokedAt']}','Smoking time: ${e['smokedAt']}'),style:const TextStyle(color:Colors.white54,fontSize:11)),
        if(smoked) Text(t('${qty} পিস • খরচ ৳${cost.toStringAsFixed(2)}','${qty} pcs • Cost ৳${cost.toStringAsFixed(2)}'),style:const TextStyle(color:Color(0xFFE4A35B),fontSize:12)),
        if((e['note'] as String? ?? '').isNotEmpty) Text(e['note'] as String,style:const TextStyle(color:Colors.white54,fontSize:12))
      ])));
    }),
  ]);
  Future<void> addCraving() async {
    final note=TextEditingController();
    final delay=TextEditingController(text:'0');
    final quantity=TextEditingController(text:'1');
    final triggers=['After meals','Tea / coffee','Stress','With friends','Boredom','After waking','Before sleep','Other'];
    final moods=['Calm','Happy','Stressed','Angry','Lonely','Sad','Bored','Anxious'];
    String trigger=triggers.first;
    String mood='Calm';
    String outcome='resisted';
    int intensity=7;
    int minutes=0;
    await showDialog(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
      backgroundColor:panel,title:Text(t('Craving Diary','Craving Diary')),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(t('কখন ইচ্ছা হয়েছিল: এখনকার সময় অটো সেভ হবে','Time of urge: current time is saved automatically'),style:const TextStyle(color:Colors.white60,fontSize:12)),
        const SizedBox(height:12),DropdownButtonFormField<String>(value:trigger,decoration:InputDecoration(labelText:t('কী কারণে ইচ্ছা হলো?','What triggered it?')),items:triggers.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){if(v!=null)refresh(()=>trigger=v);}),
        const SizedBox(height:12),DropdownButtonFormField<String>(value:mood,decoration:InputDecoration(labelText:t('তখন মনের অবস্থা কেমন ছিল?','How were you feeling?')),items:moods.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){if(v!=null)refresh(()=>mood=v);}),
        const SizedBox(height:14),Text(t('ইচ্ছার তীব্রতা: $intensity/10','Craving intensity: $intensity/10')),
        Slider(value:intensity.toDouble(),min:1,max:10,divisions:9,activeColor:mint,onChanged:(v)=>refresh(()=>intensity=v.round())),
        TextField(controller:delay,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:t('কত মিনিট অপেক্ষা করেছ?','Minutes you delayed'))),
        const SizedBox(height:12),Text(t('শেষ পর্যন্ত কী হলো?','What happened in the end?')),
        RadioListTile<String>(dense:true,value:'resisted',groupValue:outcome,title:Text(t('খাইনি—নিজেকে আটকেছি','Resisted — did not smoke')),onChanged:(v)=>refresh(()=>outcome=v??'resisted')),
        RadioListTile<String>(dense:true,value:'smoked',groupValue:outcome,title:Text(t('সিগারেট খেয়েছি','Smoked')),onChanged:(v)=>refresh(()=>outcome=v??'smoked')),
        if(outcome=='smoked') TextField(controller:quantity,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:t('কয় পিস খেয়েছ?','How many pieces?'))),
        const SizedBox(height:8),TextField(controller:note,maxLength:100,decoration:InputDecoration(labelText:t('তখন কী মনে হচ্ছিল? (ঐচ্ছিক)','What were you feeling? (optional)')))
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(t('বাতিল','Cancel'))),FilledButton(onPressed:(){
        minutes=int.tryParse(delay.text.trim())??0;
        final qty=int.tryParse(quantity.text.trim())??1;
        if(minutes<0||minutes>1440|| (outcome=='smoked'&&(qty<1||qty>100)))return;
        final now=DateTime.now();
        final item={'time':now.toIso8601String(),'smokedAt':outcome=='smoked'?now.toLocal().toString().substring(0,16):null,'trigger':trigger,'mood':mood,'intensity':intensity,'delayMinutes':minutes,'outcome':outcome,'cigarettes':outcome=='smoked'?qty:0,'note':note.text.trim()};
        setState((){cravings.add(item);if(outcome=='smoked'){logs.add({'count':qty,'date':DateTime.now().toIso8601String().substring(0,10),'note':'Craving: $trigger'});}});saveCravings();if(outcome=='smoked')saveLogs();Navigator.pop(ctx);
      },child:Text(t('সেভ','Save')))])));
    note.dispose();delay.dispose();quantity.dispose();
  }

  Future<void> editLog({Map<String,dynamic>? entry}) async {
    final ctrl=TextEditingController(text:'${entry?['count']??1}');
    final note=TextEditingController(text:'${entry?['note']??''}');
    DateTime selected=DateTime.tryParse('${entry?['date']??DateTime.now().toIso8601String().substring(0,10)}')??DateTime.now();
    await showDialog(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
      backgroundColor:panel,title:Text(entry==null?t('সিগারেট লগ যোগ','Add cigarette log'):t('লগ পরিবর্তন','Edit cigarette log')),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:ctrl,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:t('কয়টি সিগারেট?','How many cigarettes?'))),
        TextField(controller:note,maxLength:80,decoration:InputDecoration(labelText:t('নোট (ঐচ্ছিক)','Note (optional)'))),
        TextButton.icon(onPressed:()async{final d=await showDatePicker(context:ctx,initialDate:selected,firstDate:DateTime(2020),lastDate:DateTime.now());if(d!=null)refresh(()=>selected=d);},icon:const Icon(Icons.calendar_today),label:Text(selected.toIso8601String().substring(0,10)))
      ]),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(t('বাতিল','Cancel'))),
        FilledButton(onPressed:(){final n=int.tryParse(ctrl.text);if(n==null||n<0)return;
          setState((){final v={'count':n,'date':selected.toIso8601String().substring(0,10),'note':note.text.trim()};if(entry==null)logs.add(v);else{final i=logs.indexOf(entry);if(i>=0)logs[i]=v;}});
          saveLogs();Navigator.pop(ctx);
        },child:Text(t('সেভ','Save')))
      ])));
  }
  Widget friends()=>ListView(padding:const EdgeInsets.all(18),children:[
    Text('QUIT TOGETHER',style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
    Text(t('বন্ধুদের সঙ্গে ধূমপান ছাড়ার যাত্রা।','Quit together, support each other.'),style:const TextStyle(color:Colors.white60)),
    card(ListTile(title:const Text('FOUNDING MEMBER CODE'),subtitle:const Text('RATUL • FIRST USER'),trailing:IconButton(icon:const Icon(Icons.copy,color:mint),onPressed:()=>Clipboard.setData(const ClipboardData(text:'Q-RATUL-0001'))))),
    card(ListTile(leading:const Icon(Icons.link,color:mint),title:Text(t('Invite Link Share','Invite Link Share')),subtitle:Text(t('বন্ধুদের আমন্ত্রণ জানাও','Invite your friends')),onTap:()=>Clipboard.setData(const ClipboardData(text:'I’m joining QUITLY to quit smoking. Join me — Quit Smoking. Take Back Your Life.')))),
    card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t('FOUNDING FRIENDS','FOUNDING FRIENDS'),style:const TextStyle(color:mint,fontWeight:FontWeight.bold)),const SizedBox(height:10),const Text('Ratul  •  Rafi  •  Ayan',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),Text(t('The first three. The beginning of QUITLY.','The first three. The beginning of QUITLY.'),style:const TextStyle(color:Colors.white60))])),
    Text(t('Friend search, contacts sync ও live groups পরবর্তী Online Backend ধাপে যুক্ত হবে।','Friend search, contacts sync and live groups require the online backend phase.'),style:const TextStyle(color:Colors.white38,fontSize:11))
  ]);

  Widget challenge() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      Text(t('৩০ দিনের চ্যালেঞ্জ', '30-DAY CHALLENGE'),
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(t('ছোট ছোট ধাপেই বড় পরিবর্তন।', 'Small steps create big change.'),
        style: const TextStyle(color: Colors.white60)),
      const SizedBox(height: 18),
      for (final d in [1, 3, 7, 14, 21, 30, 60, 90])
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: card(
            Row(children: [
              CircleAvatar(
                backgroundColor: days >= d ? mint : Colors.white12,
                child: Icon(days >= d ? Icons.check : Icons.flag,
                  color: days >= d ? bg : Colors.white70),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$d ${t('দিন', 'days')}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    days >= d ? t('সম্পন্ন হয়েছে', 'Completed')
                      : t('তোমার পরবর্তী লক্ষ্য', 'Your next milestone'),
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              )),
              if (days >= d) const Icon(Icons.verified, color: mint),
            ]),
          ),
        ),
      const SizedBox(height: 10),
      card(Text(
        t('Slip হলে সব শেষ নয়। আবার শুরু করাই আসল.',
          'A slip is not failure. Starting again matters.'),
        style: const TextStyle(color: Colors.white70),
      )),
    ],
  );
  Widget settings()=>ListView(padding:const EdgeInsets.all(18),children:[
    Text(t('তোমার হিসাব','YOUR DETAILS'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
    const SizedBox(height:16),numberField(t('প্রতিদিন কয়টি সিগারেট খেতে?','Cigarettes per day'),perDay,(v)=>perDay=v),
    const SizedBox(height:12),numberField(t('এক প্যাকেটের দাম (৳)','Price per pack (৳)'),packPrice,(v)=>packPrice=v),
    const SizedBox(height:12),numberField(t('এক প্যাকেটে কয়টি?','Cigarettes per pack'),packSize,(v)=>packSize=v),
    const SizedBox(height:16),SizedBox(width:double.infinity,child:FilledButton(
      style:FilledButton.styleFrom(backgroundColor:mint,foregroundColor:bg,padding:const EdgeInsets.all(15)),
      onPressed:()async{await save();if(mounted){setState((){});ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('সেভ হয়েছে','Saved'))));}},
      child:Text(t('সেভ করুন','SAVE CHANGES')))),
    const SizedBox(height:18),card(ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.restart_alt,color:Colors.orange),
      title:Text(t('Quit date রিসেট','Reset quit date')),subtitle:Text(t('নতুন করে শুরু করতে','Start again')),onTap:resetDate)),
    const SizedBox(height:14),Text(t('তথ্য শুধু এই ফোনেই সেভ থাকে।','Your data stays on this phone.'),style:const TextStyle(color:Colors.white38))]);
  Widget numberField(String label,int value,ValueChanged<int> changed){
    final c=TextEditingController(text:'$value');
    return TextField(controller:c,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:label),
      onChanged:(s){final n=int.tryParse(s);if(n!=null)changed(n);});
  }
  Widget stat(IconData icon,String label,String value)=>card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(icon,color:mint,size:25),const SizedBox(height:12),Text(value,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),
    const SizedBox(height:4),Text(label,style:const TextStyle(color:Colors.white54,fontSize:10,letterSpacing:1))]));
  Widget card(Widget child)=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF17232D),Color(0xFF101820)]),borderRadius:BorderRadius.circular(20),border:Border.all(color:Colors.white.withOpacity(.055)),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.12),blurRadius:16,offset:const Offset(0,6))]),child:child);
  void craving(){
    timer?.cancel();setState(()=>sos=60);
    timer=Timer.periodic(const Duration(seconds:1),(x){if(sos<=1){x.cancel();setState(()=>sos=0);}else{setState(()=>sos--);}});
    showDialog(context:context,builder:(ctx)=>AlertDialog(backgroundColor:panel,
      title:Text(t('একটু থামো ❤️','Pause for a moment ❤️')),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        Text(t('ধীরে শ্বাস নাও। এক গ্লাস পানি খাও। ইচ্ছেটা কেটে যেতে সময় দাও।','Breathe slowly. Drink water. Let the urge pass.'),textAlign:TextAlign.center),
        const SizedBox(height:20),Text(sos>0?'$sos s':t('তুমি পেরেছো!','You made it!'),style:const TextStyle(fontSize:32,color:mint,fontWeight:FontWeight.bold))]),
      actions:[TextButton(onPressed:(){timer?.cancel();if(mounted)setState(()=>sos=0);Navigator.pop(ctx);},child:Text(t('বন্ধ','CLOSE')))]));
  }
  Future<void> resetDate()async{
    final d=await showDatePicker(context:context,initialDate:DateTime.now(),firstDate:DateTime(2020),lastDate:DateTime.now());
    if(d!=null){setState(() { quitDate=d; quitDateSet=true; });await save();}
  }
}
