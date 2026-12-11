import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const AutoReplyApp());

class AutoReplyApp extends StatelessWidget {
  const AutoReplyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'ردّاد', theme: ThemeData(
      useMaterial3: true, fontFamily: 'Roboto', colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff6558d3), brightness: Brightness.light),
      scaffoldBackgroundColor: const Color(0xfff6f5fb), cardTheme: const CardThemeData(color: Colors.white, elevation: 0, margin: EdgeInsets.zero),
    ), home: const HomePage());
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  static const channel = MethodChannel('app.raddad/control');
  bool enabled = false, sms = true, whatsapp = true, saveUnknown = false, busy = true;
  String mode = 'جاهز', reply = 'مرحباً! وصلتني رسالتك، سأرد عليك في أقرب وقت.';
  String ignored = '';
  final templates = <String>['مرحباً! وصلتني رسالتك، سأرد عليك في أقرب وقت.','أنا مشغول حالياً، سأتواصل معك لاحقاً.','شكراً لرسالتك، سأعود إليك قريباً.'];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { try { final m = await channel.invokeMapMethod<String,dynamic>('getConfig') ?? {}; if (!mounted) return; setState(() { enabled=m['enabled']==true; sms=m['sms']!=false; whatsapp=m['whatsapp']!=false; saveUnknown=m['saveUnknown']==true; mode=(m['mode']??'جاهز').toString(); reply=(m['reply']??reply).toString(); ignored=(m['ignored']??'').toString(); busy=false; }); } catch (_) { if(mounted)setState(()=>busy=false); } }
  Future<void> _save() async { await channel.invokeMethod('saveConfig', {'enabled':enabled,'sms':sms,'whatsapp':whatsapp,'saveUnknown':saveUnknown,'mode':mode,'reply':reply,'ignored':ignored}); }
  Future<void> _permission(String method) async { try { await channel.invokeMethod(method); } on PlatformException catch(e) { if(mounted) _notice(e.message ?? 'تعذر تنفيذ الطلب'); } }
  void _notice(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s), behavior: SnackBarBehavior.floating));
  Widget _card({required Widget child}) => Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)), child: Padding(padding: const EdgeInsets.all(17), child: child));
  Widget _switch(String title,String subtitle, bool value, ValueChanged<bool> change, IconData icon) => SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, secondary: CircleAvatar(backgroundColor: const Color(0xfff0edff), child: Icon(icon,color: const Color(0xff6558d3))), title: Text(title,style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(subtitle,style: const TextStyle(fontSize: 12,color: Colors.black54)), value:value,onChanged:(v){change(v);_save();});
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Row(children:[Icon(Icons.bolt_rounded,color:Color(0xff6558d3)),SizedBox(width:8),Text('ردّاد',style:TextStyle(fontWeight:FontWeight.w900))]), backgroundColor: const Color(0xfff6f5fb), actions:[IconButton(onPressed:_load,icon:const Icon(Icons.refresh_rounded))]),
    body: busy ? const Center(child:CircularProgressIndicator()) : ListView(padding:const EdgeInsets.fromLTRB(16,8,16,28), children:[
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff6558d3),Color(0xff887be9)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius:BorderRadius.circular(26)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[const Expanded(child:Text('خلّ رسائلك ما تنتظر',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900))),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:Colors.white24,borderRadius:BorderRadius.circular(30)),child:Text(enabled?'يعمل':'متوقف',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)))]),
        const SizedBox(height:8),const Text('رد تلقائي على الرسائل الواردة حتى عندما تكون مشغولاً.',style:TextStyle(color:Colors.white70)),const SizedBox(height:18),
        Row(children:[Expanded(child:FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:const Color(0xff6558d3)),onPressed:()async{setState(()=>enabled=!enabled);await _save();if(enabled){await _permission('requestSmsPermissions');await _permission('openNotificationSettings');}},icon:Icon(enabled?Icons.pause_rounded:Icons.play_arrow_rounded),label:Text(enabled?'إيقاف الرد التلقائي':'تشغيل الرد التلقائي'))),]),
      ]),
      const SizedBox(height:16),_card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('قنوات الرد',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),const SizedBox(height:8),_switch('رسائل SMS','الرد على الرسائل النصية الواردة',sms,(v)=>setState(()=>sms=v),Icons.sms_outlined),const Divider(height:1),_switch('واتساب','الرد من إشعار واتساب عند توفر زر الرد السريع',whatsapp,(v)=>setState(()=>whatsapp=v),Icons.chat_bubble_outline)])),
      const SizedBox(height:14),_card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('طريقة الرد',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),const SizedBox(height:10),Wrap(spacing:8,children:[ChoiceChip(label:const Text('رد جاهز'),selected:mode=='جاهز',onSelected:(_){setState(()=>mode='جاهز');_save();}),ChoiceChip(label:const Text('ذكي محلي'),selected:mode=='ذكي',onSelected:(_){setState(()=>mode='ذكي');_save();})]),const SizedBox(height:10),TextField(controller:TextEditingController(text:reply)..selection=TextSelection.collapsed(offset:reply.length),minLines:2,maxLines:4,decoration:InputDecoration(labelText:'نص الرد التلقائي',hintText:'اكتب رسالتك هنا',filled:true,fillColor:const Color(0xfff7f6fc),border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none)),onChanged:(v){reply=v;_save();}),const SizedBox(height:10),const Text('ردود جاهزة',style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:6),...templates.map((t)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,title:Text(t,style:const TextStyle(fontSize:12)),trailing:IconButton(icon:const Icon(Icons.check_circle_outline,color:Color(0xff6558d3)),onPressed:(){setState(()=>reply=t);_save();}))) ])),
      const SizedBox(height:14),_card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('الخصوصية والاستثناءات',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),_switch('حفظ الأرقام المجهولة','إضافة الرقم غير المسجل إلى جهات الاتصال',saveUnknown,(v)async{setState(()=>saveUnknown=v);await _save();if(v)await _permission('requestContactsPermission');},Icons.person_add_alt_1),const SizedBox(height:8),TextField(controller:TextEditingController(text:ignored)..selection=TextSelection.collapsed(offset:ignored.length),minLines:1,maxLines:3,decoration:InputDecoration(labelText:'أرقام مستثناة',hintText:'مثال: +9677xxxxxxx, 77xxxxxxx',helperText:'افصل بين الأرقام بفاصلة، ولن يتم الرد عليها.',filled:true,fillColor:const Color(0xfff7f6fc),border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none)),onChanged:(v){ignored=v;_save();})])),
      const SizedBox(height:14),_card(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('تفعيل الصلاحيات',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),const SizedBox(height:8),ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.sms,color:Color(0xff6558d3)),title:const Text('صلاحية الرسائل SMS'),subtitle:const Text('مطلوبة لاستقبال الرسائل وإرسال الرد'),trailing:TextButton(onPressed:()=>_permission('requestSmsPermissions'),child:const Text('تفعيل'))),ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.notifications_active_outlined,color:Color(0xff6558d3)),title:const Text('الوصول إلى إشعارات واتساب'),subtitle:const Text('فعّل ردّاد من إعدادات الوصول للإشعارات'),trailing:TextButton(onPressed:()=>_permission('openNotificationSettings'),child:const Text('فتح')))])),
      const SizedBox(height:12),const Text('ملاحظة: الذكاء المحلي يعتمد على قواعد وكلمات مفتاحية وليس نموذجاً مدرّباً. يمكن ربط API لاحقاً. لا يرد واتساب إلا إذا أتاح الإشعار إجراء الرد السريع.',textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:Colors.black54,height:1.5))
    ])));
}
