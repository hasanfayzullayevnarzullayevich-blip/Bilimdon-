import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const BilimAiApp());

class BilimAiApp extends StatefulWidget {
  const BilimAiApp({super.key});
  @override
  State<BilimAiApp> createState() => _BilimAiAppState();
}

class _BilimAiAppState extends State<BilimAiApp> {
  ThemeMode mode = ThemeMode.dark;
  String locale = 'uz';
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'BilimAI',
    themeMode: mode,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff527cff), brightness: Brightness.light), useMaterial3: true),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff7898ff), brightness: Brightness.dark), useMaterial3: true),
    home: HomeShell(
      locale: locale,
      mode: mode,
      onLocale: (v) => setState(() => locale = v),
      onTheme: (v) => setState(() => mode = v),
    ),
  );
}

const strings = {
  'uz': {'home':'Bosh sahifa','tutor':'AI ustoz','subjects':'Fanlar','progress':'Natijalar','hello':'Salom!','welcome':'BilimAI ga xush kelibsiz','subtitle':'Bugun nimani o‘rganamiz?','ask':'Savolingizni yozing...','send':'Yuborish','popular':'Ommabop fanlar','goal':'Bugungi maqsad','topics':'O‘rganilgan mavzular','empty':'Savolingizni yozing — AI ustoz javob beradi.','demo':'Demo javob','completed':'Bajarildi','mark':'Mavzuni bajarildi deb belgilang','choose':'Fanni tanlang','hint':'Masalan: Fotosintez nima?','error':'Javob olishda xatolik. Keyinroq urinib ko‘ring.','disclaimer':'Ta’limiy javoblarni muhim qarorlar oldidan tekshiring.'},
  'ru': {'home':'Главная','tutor':'AI учитель','subjects':'Предметы','progress':'Прогресс','hello':'Привет!','welcome':'Добро пожаловать в BilimAI','subtitle':'Что будем изучать сегодня?','ask':'Введите вопрос...','send':'Отправить','popular':'Популярные предметы','goal':'Цель на сегодня','topics':'Изученные темы','empty':'Введите вопрос — AI учитель ответит.','demo':'Демо-ответ','completed':'Готово','mark':'Отметить тему выполненной','choose':'Выберите предмет','hint':'Например: Что такое фотосинтез?','error':'Не удалось получить ответ. Попробуйте позже.','disclaimer':'Проверяйте учебные ответы перед важными решениями.'},
  'en': {'home':'Home','tutor':'AI Tutor','subjects':'Subjects','progress':'Progress','hello':'Hello!','welcome':'Welcome to BilimAI','subtitle':'What shall we learn today?','ask':'Type your question...','send':'Send','popular':'Popular subjects','goal':"Today's goal",'topics':'Topics learned','empty':'Ask a question and your AI tutor will respond.','demo':'Demo reply','completed':'Completed','mark':'Mark topic as completed','choose':'Choose a subject','hint':'For example: What is photosynthesis?','error':'Could not get a reply. Please try again.','disclaimer':'Verify educational answers before important decisions.'}
};

class HomeShell extends StatefulWidget {
  final String locale;
  final ThemeMode mode;
  final ValueChanged<String> onLocale;
  final ValueChanged<ThemeMode> onTheme;
  const HomeShell({super.key, required this.locale, required this.mode, required this.onLocale, required this.onTheme});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  bool completed = false;
  String selected = 'Matematika';
  Map<String,String> get t => strings[widget.locale]!;
  final subjects = const [
    ('Matematika','Mathematics','Математика',Icons.calculate_outlined),
    ('Fizika','Physics','Физика',Icons.science_outlined),
    ('Biologiya','Biology','Биология',Icons.biotech_outlined),
    ('Ingliz tili','English','Английский',Icons.translate),
    ('Tarix','History','История',Icons.account_balance_outlined),
    ('Informatika','Computer science','Информатика',Icons.code),
    ('Kimyo','Chemistry','Химия',Icons.bubble_chart_outlined),
    ('Geografiya','Geography','География',Icons.public),
  ];
  String subjectName((String,String,String,IconData) s) => widget.locale == 'en' ? s.$2 : widget.locale == 'ru' ? s.$3 : s.$1;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(),
      TutorPage(locale: widget.locale, subject: selected),
      _subjects(),
      _progress(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [Icon(Icons.auto_awesome, color: Color(0xff7898ff)), SizedBox(width: 8), Text('BilimAI', style: TextStyle(fontWeight: FontWeight.w800))]),
        actions: [
          PopupMenuButton<String>(initialValue: widget.locale, onSelected: widget.onLocale, itemBuilder: (_) => const [PopupMenuItem(value:'uz', child:Text('O‘zbekcha')),PopupMenuItem(value:'ru',child:Text('Русский')),PopupMenuItem(value:'en',child:Text('English'))], icon: const Icon(Icons.language)),
          IconButton(tooltip:'Theme', onPressed:()=>widget.onTheme(widget.mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark), icon: Icon(widget.mode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode)),
        ],
      ),
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: NavigationBar(selectedIndex:index, onDestinationSelected:(v)=>setState(()=>index=v), destinations:[
        NavigationDestination(icon:const Icon(Icons.home_outlined),label:t['home']!),
        NavigationDestination(icon:const Icon(Icons.smart_toy_outlined),label:t['tutor']!),
        NavigationDestination(icon:const Icon(Icons.menu_book_outlined),label:t['subjects']!),
        NavigationDestination(icon:const Icon(Icons.insights_outlined),label:t['progress']!),
      ]),
    );
  }

  Widget _home() => ListView(padding: const EdgeInsets.all(20), children:[
    Text(t['hello']!, style:TextStyle(color:Theme.of(context).colorScheme.primary,fontWeight:FontWeight.w600)),
    const SizedBox(height:8),
    Text(t['welcome']!,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w800)),
    const SizedBox(height:6), Text(t['subtitle']!,style:Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height:20),
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff263f86),Color(0xff6650a4)]),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Icon(Icons.psychology_alt_outlined,color:Colors.white,size:36),
      const SizedBox(height:12),const Text('Your Knowledge. Your Future.',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),Text(t['subtitle']!,style:const TextStyle(color:Colors.white70)),
      const SizedBox(height:14),FilledButton.tonal(onPressed:()=>setState(()=>index=1),child:Text(t['tutor']!)),
    ])),
    const SizedBox(height:24),Text(t['popular']!,style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),
    const SizedBox(height:12),
    GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:4,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:1.35),itemBuilder:(c,i)=>Card(child:InkWell(borderRadius:BorderRadius.circular(12),onTap:(){setState(()=>selected=subjects[i].$1);setState(()=>index=2);},child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Icon(subjects[i].$4,color:Theme.of(context).colorScheme.primary,size:28),const SizedBox(height:8),Text(subjectName(subjects[i]),style:const TextStyle(fontWeight:FontWeight.bold))]))))),
    const SizedBox(height:18),Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t['goal']!,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:10),LinearProgressIndicator(value:completed?1:0.2),const SizedBox(height:6),Text(completed?'100%':'20%  •  Demo progress')]))),
  ]);

  Widget _subjects() => ListView(padding:const EdgeInsets.all(16),children:[
    Text(t['choose']!,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),
    const SizedBox(height:12),
    ...subjects.map((s)=>Card(child:ListTile(leading:Icon(s.$4,color:Theme.of(context).colorScheme.primary),title:Text(subjectName(s)),subtitle:Text(s.$1),trailing:selected==s.$1?const Icon(Icons.check_circle):const Icon(Icons.chevron_right),onTap:()=>setState(()=>selected=s.$1)))),
    const SizedBox(height:12),FilledButton.icon(onPressed:()=>setState(()=>index=1),icon:const Icon(Icons.chat),label:Text(t['tutor']!)),
  ]);

  Widget _progress() => ListView(padding:const EdgeInsets.all(20),children:[
    Text(t['progress']!,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),
    const SizedBox(height:16),Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(t['topics']!,style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:14),
      Text(completed?'1 / 1':'0 / 1',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold)),
      const SizedBox(height:10),LinearProgressIndicator(value:completed?1:0),
      const SizedBox(height:12),Text('$selected • ${completed?t['completed']:t['mark']}'),
      const SizedBox(height:12),FilledButton(onPressed:()=>setState(()=>completed=!completed),child:Text(completed?'Reset demo progress':t['mark']!)),
    ]))),
  ]);
}

class TutorPage extends StatefulWidget {
  final String locale;
  final String subject;
  const TutorPage({super.key,required this.locale,required this.subject});
  @override
  State<TutorPage> createState()=>_TutorPageState();
}
class _TutorPageState extends State<TutorPage> {
  final controller=TextEditingController();
  final scroll=ScrollController();
  final List<(String,String)> messages=[];
  bool loading=false;
  // Set true after configuring the FastAPI backend. Never embed provider secrets here.
  static const bool useBackend=false;
  static const String apiBaseUrl='https://bilimdon-jfqc.onrender.com';

  Future<void> send() async {
    final q=controller.text.trim();
    if(q.isEmpty||loading)return;
    setState(() { messages.add((q, '')); loading = true; });
    controller.clear();
    String answer;
    try {
      if(useBackend) {
        final response=await http.post(Uri.parse('$apiBaseUrl/chat'),headers:{'Content-Type':'application/json'},body:jsonEncode({'question':q,'subject':widget.subject,'language':widget.locale}));
        if(response.statusCode!=200) throw Exception('API ${response.statusCode}');
        answer=(jsonDecode(response.body) as Map<String,dynamic>)['answer'] as String;
      } else {
        await Future.delayed(const Duration(milliseconds:500));
        answer=widget.locale=='uz'
          ? 'Bu BilimAI demo javobi. “$q” savolini tushuntirish uchun avval asosiy tushunchalarni aniqlaymiz, keyin misol va mashq bilan mustahkamlaymiz. Haqiqiy AI javoblari uchun backend ulanishini yoqing.'
          : widget.locale=='ru'
          ? 'Это демонстрационный ответ BilimAI. Чтобы разобрать вопрос «$q», сначала определим ключевые понятия, затем закрепим их примером и упражнением. Для настоящих ответов подключите backend.'
          : 'This is a BilimAI demo response. To explore “$q”, first identify the key ideas, then reinforce them with an example and practice. Connect the backend for real AI responses.';
      }
    } catch (_) {
      answer=strings[widget.locale]!['error']!;
    }
    if (mounted) setState(() { messages[messages.length - 1] = (q, answer); loading = false; });
  }
  @override
  void dispose(){controller.dispose();scroll.dispose();super.dispose();}
  @override
  Widget build(BuildContext context)=>Column(children:[
    Padding(padding:const EdgeInsets.fromLTRB(16,16,16,8),child:Row(children:[CircleAvatar(backgroundColor:Theme.of(context).colorScheme.primaryContainer,child:const Icon(Icons.psychology_alt)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('BilimAI Tutor',style:TextStyle(fontWeight:FontWeight.bold)),Text(widget.subject,style:Theme.of(context).textTheme.bodySmall)])),const Chip(label:Text('MVP'))])),
    Expanded(child:messages.isEmpty?Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.forum_outlined,size:54,color:Theme.of(context).colorScheme.primary),const SizedBox(height:12),Text(strings[widget.locale]!['empty']!,textAlign:TextAlign.center)]))):ListView.builder(controller:scroll,padding:const EdgeInsets.all(16),itemCount:messages.length,itemBuilder:(c,i)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Align(alignment:Alignment.centerRight,child:Container(padding:const EdgeInsets.all(12),margin:const EdgeInsets.only(bottom:8),decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(16)),child:Text(messages[i].$1))),
      if(messages[i].$2.isNotEmpty) Card(child:Padding(padding:const EdgeInsets.all(14),child:Text(messages[i].$2))),
      if(messages[i].$2.isEmpty&&loading) const Align(alignment:Alignment.centerLeft,child:Padding(padding:EdgeInsets.all(12),child:CircularProgressIndicator())),
    ]))),
    Padding(padding:const EdgeInsets.fromLTRB(12,8,12,12),child:Row(children:[Expanded(child:TextField(controller:controller,minLines:1,maxLines:4,textInputAction:TextInputAction.send,onSubmitted:(_)=>send(),decoration:InputDecoration(hintText:strings[widget.locale]!['ask'],border:OutlineInputBorder(borderRadius:BorderRadius.circular(18)),contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:12)))),const SizedBox(width:8),IconButton.filled(onPressed:loading?null:send,icon:const Icon(Icons.send))])),
    Padding(padding:const EdgeInsets.only(bottom:8),child:Text(strings[widget.locale]!['disclaimer']!,style:Theme.of(context).textTheme.bodySmall,textAlign:TextAlign.center)),
  ]);
}
