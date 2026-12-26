import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

part 'form_page.dart';

const native = MethodChannel('calendar_alarm/platform');
const green = Color(0xFF008768);
const ink = Color(0xFF0A1730);
const muted = Color(0xFF626E81);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CalendarAlarm());
}

class Event {
  Event({
    required this.id,
    required this.title,
    required this.due,
    this.category = 'Other',
    this.sound = 'Classic',
    this.duration = 0,
    this.unit = 'days',
    this.note = '',
    this.completedAt,
    this.snoozeUntil,
  });

  String id, title, category, sound, unit, note;
  DateTime due;
  int duration;
  DateTime? completedAt, snoozeUntil;

  bool get completed => completedAt != null;

  factory Event.fromJson(Map<String, dynamic> j) => Event(
        id: j['id'] as String? ?? '',
        title: j['title'] as String? ?? '',
        due: DateTime.tryParse(j['due'] as String? ?? '') ?? DateTime.now(),
        category: j['category'] as String? ?? 'Other',
        sound: j['sound'] as String? ?? 'Classic',
        duration: (j['duration'] as num?)?.toInt() ?? 0,
        unit: j['unit'] as String? ?? 'days',
        note: j['note'] as String? ?? '',
        completedAt: DateTime.tryParse(j['completedAt'] as String? ?? ''),
        snoozeUntil: DateTime.tryParse(j['snoozeUntil'] as String? ?? ''),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'due': due.toIso8601String(),
        'category': category,
        'sound': sound,
        'duration': duration,
        'unit': unit,
        'note': note,
        'completedAt': completedAt?.toIso8601String(),
        'snoozeUntil': snoozeUntil?.toIso8601String(),
      };
}

DateTime addDuration(DateTime start, int amount, String unit) {
  if (unit == 'days' || unit == 'weeks') {
    return DateTime(
      start.year,
      start.month,
      start.day + amount * (unit == 'weeks' ? 7 : 1),
      start.hour,
      start.minute,
    );
  }

  final months =
      start.year * 12 + start.month - 1 + amount * (unit == 'years' ? 12 : 1);
  final year = months ~/ 12;
  final month = months % 12 + 1;
  final last = DateTime(year, month + 1, 0).day;

  return DateTime(
    year,
    month,
    start.day.clamp(1, last),
    start.hour,
    start.minute,
  );
}

String clock(DateTime d) =>
    '${d.hour % 12 == 0 ? 12 : d.hour % 12}:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';

String dateLabel(DateTime d) => '${const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ][d.month - 1]} ${d.day}, ${d.year}';

const strings = <String, Map<String, String>>{
  'English': {
    'home': 'Home',
    'completed': 'Completed',
    'settings': 'Settings',
    'welcome': 'Welcome to Calendar Alarm',
    'subtitle': 'Your days, thoughtfully remembered.',
    'start': 'Get started',
    'greeting': 'Good afternoon',
    'reminders': 'Your reminders',
    'upcoming': 'Upcoming',
    'seeAll': 'See all',
    'add': 'Add Reminder',
    'edit': 'Edit Reminder',
    'save': 'Save reminder',
    'title': 'What should we remember?',
    'category': 'Category',
    'date': 'Due date',
    'time': 'Alarm time',
    'validity': 'Validity',
    'customDate': 'Choose date',
    'duration': 'Set validity',
    'note': 'Notes (optional)',
    'sound': 'Alarm sound',
    'preview': 'Preview',
    'dayBefore': 'The day-before notice is always silent.',
    'empty': 'Nothing coming up yet',
    'emptyCompleted': 'No completed reminders yet',
    'done': 'Mark done',
    'snooze': 'Snooze 10 min',
    'delete': 'Delete reminder',
    'renew': 'Renew',
    'language': 'Language',
    'evening': 'Evening notice time',
    'vibration': 'Vibration',
    'permissions': 'Notification & alarm permissions',
    'lockTitle': 'Show Event Title on Lock Screen',
    'lockDescription': 'When off, lock-screen alerts hide event details.',
    'genericNoticeTitle': 'Calendar reminder',
    'genericNoticeBody': 'An event is due tomorrow. Tap to view.',
    'genericAlarmTitle': 'Calendar alarm',
    'genericAlarmBody': 'An event is due now.',
    'creator': 'Created by',
    'designed': 'Designed & made by',
    'privacy': 'Offline. No account. No ads.',
    'notice': 'A silent notice arrives the evening before.',
    'alarm': 'Alarm',
    'pending': 'Upcoming',
    'all': 'All reminders',
    'cancel': 'Cancel',
    'choose': 'Choose',
    'required': 'Enter a title',
    'future': 'Choose a future date and time',
    'notification': 'Notification permission needed',
    'exact': 'Exact alarm permission needed',
    'open': 'Open settings',
    'alert': 'Alarm sound and time',
    'appearance': 'Preferences',
    'about': 'About',
    'deleteConfirm': 'Delete this reminder?',
    'yesDelete': 'Delete',
    'tryAgain': 'Try again',
    'tomorrow': 'Due tomorrow',
  },
  'Roman Hindi': {
    'home': 'Home',
    'completed': 'Completed',
    'settings': 'Settings',
    'welcome': 'Calendar Alarm mein welcome',
    'subtitle': 'Har zaroori din yaad rahe.',
    'start': 'Shuru karein',
    'greeting': 'Good afternoon',
    'reminders': 'Aapke reminders',
    'upcoming': 'Aane wale',
    'seeAll': 'Sab dekhein',
    'add': 'Reminder jodein',
    'edit': 'Reminder badlein',
    'save': 'Save karein',
    'title': 'Kya yaad rakhna hai?',
    'category': 'Category',
    'date': 'Due date',
    'time': 'Alarm time',
    'validity': 'Validity',
    'customDate': 'Date chunein',
    'duration': 'Validity set karein',
    'note': 'Notes (optional)',
    'sound': 'Alarm sound',
    'preview': 'Sun kar dekhein',
    'dayBefore': 'Ek din pehle notice hamesha silent hoga.',
    'empty': 'Abhi koi reminder nahi',
    'emptyCompleted': 'Abhi kuch complete nahi hua',
    'done': 'Ho gaya',
    'snooze': '10 min baad',
    'delete': 'Delete karein',
    'renew': 'Renew karein',
    'language': 'Language',
    'evening': 'Shaam ka notice time',
    'vibration': 'Vibration',
    'permissions': 'Notification aur alarm permission',
    'lockTitle': 'Lock screen par event title dikhayein',
    'lockDescription':
        'Band hone par lock screen par event ki jaankari chhupegi.',
    'genericNoticeTitle': 'Calendar reminder',
    'genericNoticeBody': 'Kal ek event hai. Dekhne ke liye tap karein.',
    'genericAlarmTitle': 'Calendar alarm',
    'genericAlarmBody': 'Ab ek event ka samay hai.',
    'creator': 'Banaya hai',
    'designed': 'Design aur development',
    'privacy': 'Offline. Account nahi. Ads nahi.',
    'notice': 'Ek din pehle shaam ko silent notice aayega.',
    'alarm': 'Alarm',
    'pending': 'Aane wale',
    'all': 'Saare reminders',
    'cancel': 'Cancel',
    'choose': 'Chunein',
    'required': 'Title likhein',
    'future': 'Aage ki date aur time chunein',
    'notification': 'Notification permission chahiye',
    'exact': 'Exact alarm permission chahiye',
    'open': 'Settings kholein',
    'alert': 'Alarm sound aur time',
    'appearance': 'Preferences',
    'about': 'About',
    'deleteConfirm': 'Reminder delete karein?',
    'yesDelete': 'Delete',
    'tryAgain': 'Dobara koshish',
    'tomorrow': 'Kal due hai',
  },
  'हिन्दी': {
    'home': 'होम',
    'completed': 'पूरे हुए',
    'settings': 'सेटिंग्स',
    'welcome': 'कैलेंडर अलार्म में स्वागत है',
    'subtitle': 'हर ज़रूरी दिन याद रहे।',
    'start': 'शुरू करें',
    'greeting': 'नमस्ते',
    'reminders': 'आपके रिमाइंडर',
    'upcoming': 'आने वाले',
    'seeAll': 'सभी देखें',
    'add': 'रिमाइंडर जोड़ें',
    'edit': 'रिमाइंडर बदलें',
    'save': 'सहेजें',
    'title': 'क्या याद रखना है?',
    'category': 'श्रेणी',
    'date': 'तारीख',
    'time': 'अलार्म समय',
    'validity': 'अवधि',
    'customDate': 'तारीख चुनें',
    'duration': 'अवधि चुनें',
    'note': 'नोट (वैकल्पिक)',
    'sound': 'अलार्म ध्वनि',
    'preview': 'सुनें',
    'dayBefore': 'एक दिन पहले की सूचना हमेशा मौन होगी।',
    'empty': 'अभी कोई रिमाइंडर नहीं',
    'emptyCompleted': 'अभी कोई पूरा नहीं हुआ',
    'done': 'पूरा हुआ',
    'snooze': '10 मिनट बाद',
    'delete': 'हटाएँ',
    'renew': 'फिर से सेट करें',
    'language': 'भाषा',
    'evening': 'शाम की सूचना का समय',
    'vibration': 'कंपन',
    'permissions': 'सूचना और अलार्म अनुमति',
    'lockTitle': 'लॉक स्क्रीन पर इवेंट का शीर्षक दिखाएँ',
    'lockDescription': 'बंद होने पर लॉक स्क्रीन पर इवेंट की जानकारी छिपेगी।',
    'genericNoticeTitle': 'कैलेंडर रिमाइंडर',
    'genericNoticeBody': 'कल एक इवेंट है। देखने के लिए टैप करें।',
    'genericAlarmTitle': 'कैलेंडर अलार्म',
    'genericAlarmBody': 'अब एक इवेंट का समय है।',
    'creator': 'निर्माता',
    'designed': 'डिज़ाइन और निर्माण',
    'privacy': 'ऑफ़लाइन। खाता नहीं। विज्ञापन नहीं।',
    'notice': 'एक दिन पहले शाम को मौन सूचना मिलेगी।',
    'alarm': 'अलार्म',
    'pending': 'आने वाले',
    'all': 'सभी रिमाइंडर',
    'cancel': 'रद्द',
    'choose': 'चुनें',
    'required': 'शीर्षक लिखें',
    'future': 'आने वाली तारीख और समय चुनें',
    'notification': 'सूचना अनुमति चाहिए',
    'exact': 'सटीक अलार्म अनुमति चाहिए',
    'open': 'सेटिंग्स खोलें',
    'alert': 'अलार्म ध्वनि और समय',
    'appearance': 'पसंद',
    'about': 'जानकारी',
    'deleteConfirm': 'रिमाइंडर हटाएँ?',
    'yesDelete': 'हटाएँ',
    'tryAgain': 'फिर कोशिश करें',
    'tomorrow': 'कल देय है',
  },
  'اردو': {
    'home': 'ہوم',
    'completed': 'مکمل',
    'settings': 'ترتیبات',
    'welcome': 'کیلنڈر الارم میں خوش آمدید',
    'subtitle': 'ہر اہم دن یاد رہے۔',
    'start': 'شروع کریں',
    'greeting': 'آداب',
    'reminders': 'آپ کی یاد دہانیاں',
    'upcoming': 'آنے والے',
    'seeAll': 'سب دیکھیں',
    'add': 'یاد دہانی شامل کریں',
    'edit': 'یاد دہانی بدلیں',
    'save': 'محفوظ کریں',
    'title': 'کیا یاد رکھنا ہے؟',
    'category': 'قسم',
    'date': 'تاریخ',
    'time': 'الارم کا وقت',
    'validity': 'مدت',
    'customDate': 'تاریخ چنیں',
    'duration': 'مدت مقرر کریں',
    'note': 'نوٹ (اختیاری)',
    'sound': 'الارم کی آواز',
    'preview': 'سنیں',
    'dayBefore': 'ایک دن پہلے کا نوٹس ہمیشہ خاموش ہوگا۔',
    'empty': 'ابھی کوئی یاد دہانی نہیں',
    'emptyCompleted': 'ابھی کچھ مکمل نہیں',
    'done': 'مکمل',
    'snooze': '10 منٹ بعد',
    'delete': 'حذف کریں',
    'renew': 'دوبارہ مقرر کریں',
    'language': 'زبان',
    'evening': 'شام کے نوٹس کا وقت',
    'vibration': 'وائبریشن',
    'permissions': 'اطلاع اور الارم کی اجازت',
    'lockTitle': 'لاک اسکرین پر ایونٹ کا عنوان دکھائیں',
    'lockDescription': 'بند ہونے پر لاک اسکرین پر ایونٹ کی تفصیل چھپی رہے گی۔',
    'genericNoticeTitle': 'کیلنڈر یاد دہانی',
    'genericNoticeBody': 'کل ایک ایونٹ ہے۔ دیکھنے کے لیے ٹیپ کریں۔',
    'genericAlarmTitle': 'کیلنڈر الارم',
    'genericAlarmBody': 'اب ایک ایونٹ کا وقت ہے۔',
    'creator': 'تخلیق کار',
    'designed': 'ڈیزائن اور تیاری',
    'privacy': 'آف لائن۔ کوئی اکاؤنٹ نہیں۔ کوئی اشتہار نہیں۔',
    'notice': 'ایک دن پہلے شام کو خاموش اطلاع آئے گی۔',
    'alarm': 'الارم',
    'pending': 'آنے والے',
    'all': 'سب یاد دہانیاں',
    'cancel': 'منسوخ',
    'choose': 'چنیں',
    'required': 'عنوان لکھیں',
    'future': 'آئندہ کی تاریخ اور وقت چنیں',
    'notification': 'اطلاع کی اجازت درکار ہے',
    'exact': 'الارم کی اجازت درکار ہے',
    'open': 'ترتیبات کھولیں',
    'alert': 'آواز اور وقت',
    'appearance': 'ترجیحات',
    'about': 'تعارف',
    'deleteConfirm': 'یاد دہانی حذف کریں؟',
    'yesDelete': 'حذف',
    'tryAgain': 'دوبارہ کوشش',
    'tomorrow': 'کل موعد ہے',
  },
  'العربية': {
    'home': 'الرئيسية',
    'completed': 'المكتملة',
    'settings': 'الإعدادات',
    'welcome': 'مرحبًا بك في منبه التقويم',
    'subtitle': 'تذكر كل يوم مهم.',
    'start': 'ابدأ',
    'greeting': 'مرحبًا',
    'reminders': 'تذكيراتك',
    'upcoming': 'القادمة',
    'seeAll': 'عرض الكل',
    'add': 'إضافة تذكير',
    'edit': 'تعديل التذكير',
    'save': 'حفظ التذكير',
    'title': 'ماذا تريد أن تتذكر؟',
    'category': 'الفئة',
    'date': 'تاريخ الاستحقاق',
    'time': 'وقت المنبه',
    'validity': 'المدة',
    'customDate': 'اختر التاريخ',
    'duration': 'حدد المدة',
    'note': 'ملاحظات (اختياري)',
    'sound': 'صوت المنبه',
    'preview': 'استماع',
    'dayBefore': 'إشعار اليوم السابق صامت دائمًا.',
    'empty': 'لا توجد تذكيرات قادمة',
    'emptyCompleted': 'لا توجد تذكيرات مكتملة',
    'done': 'تم',
    'snooze': 'تأجيل 10 دقائق',
    'delete': 'حذف التذكير',
    'renew': 'تجديد',
    'language': 'اللغة',
    'evening': 'وقت إشعار المساء',
    'vibration': 'اهتزاز',
    'permissions': 'أذونات الإشعارات والمنبه',
    'lockTitle': 'إظهار عنوان الحدث على شاشة القفل',
    'lockDescription': 'عند الإيقاف، تُخفى تفاصيل الحدث على شاشة القفل.',
    'genericNoticeTitle': 'تذكير التقويم',
    'genericNoticeBody': 'يوجد حدث غدًا. اضغط لعرضه.',
    'genericAlarmTitle': 'منبه التقويم',
    'genericAlarmBody': 'حان موعد حدث الآن.',
    'creator': 'صُنع بواسطة',
    'designed': 'تصميم وتطوير',
    'privacy': 'دون إنترنت. دون حساب. دون إعلانات.',
    'notice': 'إشعار صامت مساء اليوم السابق.',
    'alarm': 'منبه',
    'pending': 'القادمة',
    'all': 'كل التذكيرات',
    'cancel': 'إلغاء',
    'choose': 'اختر',
    'required': 'أدخل عنوانًا',
    'future': 'اختر تاريخًا ووقتًا في المستقبل',
    'notification': 'يلزم إذن الإشعارات',
    'exact': 'يلزم إذن المنبه الدقيق',
    'open': 'فتح الإعدادات',
    'alert': 'صوت المنبه ووقته',
    'appearance': 'التفضيلات',
    'about': 'حول التطبيق',
    'deleteConfirm': 'حذف هذا التذكير؟',
    'yesDelete': 'حذف',
    'tryAgain': 'أعد المحاولة',
    'tomorrow': 'موعده غدًا',
  },
};

class CalendarAlarm extends StatefulWidget {
  const CalendarAlarm({super.key});

  @override
  State<CalendarAlarm> createState() => _CalendarAlarmState();
}

class _CalendarAlarmState extends State<CalendarAlarm>
    with WidgetsBindingObserver {
  final navigatorKey = GlobalKey<NavigatorState>();
  BuildContext get appContext => navigatorKey.currentState!.overlay!.context;

  List<Event> events = [];

  String language = 'English';
  String defaultSound = 'Classic';

  int eveningHour = 18;
  int eveningMinute = 0;
  int page = 0;

  bool vibration = true;
  bool showEventTitleOnLockScreen = false;
  bool privacySaving = false;
  bool onboarded = false;
  bool ready = false;

  String? alarmId;

  String t(String key) =>
      strings[language]?[key] ?? strings['English']![key] ?? key;

  bool get rtl => language == 'اردو' || language == 'العربية';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    native.setMethodCallHandler((call) async {
      if (call.method == 'alarmOpened' && mounted) {
        setState(() {
          alarmId = call.arguments as String?;
        });
      }
    });

    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final raw = await native.invokeMethod<String>('loadState') ?? '{}';
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final pending = await native.invokeMethod<String>('initialAlarm');

      if (!mounted) return;

      setState(() {
        // Sirf first load par Home select karo. Permission screen se
        // wapas aane par current tab unnecessarily reset nahi hoga.
        if (!ready) page = 0;

        events = ((j['events'] as List?) ?? [])
            .map(
              (e) => Event.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();

        language = (j['language'] as String?) ?? 'English';
        defaultSound = (j['defaultSound'] as String?) ?? 'Classic';

        eveningHour = (j['eveningHour'] as num?)?.toInt() ?? 18;
        eveningMinute = (j['eveningMinute'] as num?)?.toInt() ?? 0;

        vibration = j['vibration'] as bool? ?? true;
        showEventTitleOnLockScreen =
            j['showEventTitleOnLockScreen'] as bool? ?? false;
        onboarded = j['onboarded'] as bool? ?? false;

        if (pending != null && pending.isNotEmpty) {
          alarmId = pending;
        }

        ready = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          ready = true;
        });
      }
    }
  }

  Future<void> save() async {
    final raw = jsonEncode({
      'events': events.map((e) => e.toJson()).toList(),
      'language': language,
      'defaultSound': defaultSound,
      'eveningHour': eveningHour,
      'eveningMinute': eveningMinute,
      'vibration': vibration,
      'showEventTitleOnLockScreen': showEventTitleOnLockScreen,
      'onboarded': onboarded,
    });

    try {
      await native.invokeMethod('saveState', raw);
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(appContext).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'Unable to save'),
          ),
        );
      }
    }
  }

  void update(void Function() fn) {
    setState(fn);
    save();
  }

  Future<void> changeLockScreenPrivacy(bool enabled) async {
    if (privacySaving) return;
    final previous = showEventTitleOnLockScreen;
    setState(() {
      showEventTitleOnLockScreen = enabled;
      privacySaving = true;
    });
    try {
      await native.invokeMethod<void>('setLockScreenPrivacy', enabled);
    } on PlatformException catch (e) {
      if (mounted) {
        setState(() => showEventTitleOnLockScreen = previous);
        ScaffoldMessenger.of(appContext).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Unable to save')),
        );
      }
    } finally {
      if (mounted) setState(() => privacySaving = false);
    }
  }

  Future<void> openForm([Event? event]) async {
    final result = await navigatorKey.currentState!.push<Event>(
      MaterialPageRoute(
        builder: (_) => FormPage(
          event: event,
          sound: defaultSound,
          t: t,
          rtl: rtl,
        ),
      ),
    );

    if (result != null) {
      update(() {
        events.removeWhere((e) => e.id == result.id);
        events.add(result);
      });
    }
  }

  Future<void> complete(Event e) async {
    e.completedAt = DateTime.now();
    e.snoozeUntil = null;
    await save();
    await native.invokeMethod('stopAlarm');
    if (mounted) setState(() => alarmId = null);
  }

  Future<void> snooze(Event e) async {
    e.snoozeUntil = DateTime.now().add(const Duration(minutes: 10));
    await save();
    await native.invokeMethod('stopAlarm');
    if (mounted) setState(() => alarmId = null);
  }

  Future<void> remove(Event e) async {
    final yes = await showDialog<bool>(
      context: appContext,
      builder: (ctx) => AlertDialog(
        title: Text(t('deleteConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('yesDelete')),
          ),
        ],
      ),
    );

    if (yes == true) {
      update(() => events.removeWhere((item) => item.id == e.id));
    }
  }

  void renew(Event e) {
    update(() {
      e.completedAt = null;
      e.snoozeUntil = null;
      e.due = e.duration > 0
          ? addDuration(DateTime.now(), e.duration, e.unit)
          : DateTime.now().add(const Duration(days: 1));
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = language == 'اردو'
        ? 'ur'
        : language == 'العربية'
            ? 'ar'
            : language == 'हिन्दी'
                ? 'hi'
                : 'en';

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Calendar Alarm',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: rtl ? 'NotoSansArabic' : 'NotoSans',
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF2FBF6),
      ),
      locale: Locale(locale),
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('ur'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: !ready
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : !onboarded
              ? Welcome(
                  t: t,
                  onStart: () async {
                    // Pehle Welcome complete karke Home dikhao.
                    setState(() {
                      onboarded = true;
                      page = 0;
                    });

                    // Permission dialog kholne se pehle state save hone do.
                    await save();

                    if (mounted) {
                      await native.invokeMethod('requestPermissions');
                    }
                  },
                )
              : alarmId != null &&
                      events.any((e) => e.id == alarmId && !e.completed)
                  ? AlarmPage(
                      event: events.firstWhere((e) => e.id == alarmId),
                      hideEventDetails: !showEventTitleOnLockScreen,
                      onDone: complete,
                      onSnooze: snooze,
                      t: t,
                    )
                  : MintBackground(
                      child: Scaffold(
                        backgroundColor: Colors.transparent,
                        body: SafeArea(
                          child: page == 0
                              ? home()
                              : page == 1
                                  ? completed()
                                  : settings(),
                        ),
                        bottomNavigationBar: NavigationBar(
                          backgroundColor: const Color(0xEFFFFFFF),
                          indicatorColor: const Color(0xFFD6F5E9),
                          selectedIndex: page,
                          onDestinationSelected: (i) {
                            setState(() {
                              page = i;
                            });
                          },
                          destinations: [
                            NavigationDestination(
                              icon: const Icon(Icons.home_outlined),
                              selectedIcon: const Icon(Icons.home),
                              label: t('home'),
                            ),
                            NavigationDestination(
                              icon: const Icon(
                                Icons.check_circle_outline,
                              ),
                              selectedIcon: const Icon(Icons.check_circle),
                              label: t('completed'),
                            ),
                            NavigationDestination(
                              icon: const Icon(Icons.settings_outlined),
                              selectedIcon: const Icon(Icons.settings),
                              label: t('settings'),
                            ),
                          ],
                        ),
                      ),
                    ),
    );
  }

  List<Event> get upcoming => events.where((e) => !e.completed).toList()
    ..sort((a, b) => a.due.compareTo(b.due));

  Widget home() => Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/ca_logo.png',
                      width: 48,
                      height: 48,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Calendar Alarm',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 46),
                Text(
                  t('greeting'),
                  style: const TextStyle(color: muted, fontSize: 20),
                ),
                Text(
                  t('reminders'),
                  style: const TextStyle(
                    color: ink,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 26),
                if (upcoming.isNotEmpty)
                  EventCard(
                    event: upcoming.first,
                    t: t,
                    featured: true,
                    onTap: () => openDetail(upcoming.first),
                    eveningHour: eveningHour,
                    eveningMinute: eveningMinute,
                  ),
                const SizedBox(height: 27),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t('upcoming'),
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: ink,
                      ),
                    ),
                    TextButton(
                      onPressed: () => navigatorKey.currentState!.push(
                        MaterialPageRoute(
                          builder: (_) => AllPage(
                            events: upcoming,
                            t: t,
                            onTap: openDetail,
                          ),
                        ),
                      ),
                      child: Text(t('seeAll')),
                    ),
                  ],
                ),
                if (upcoming.isEmpty)
                  Glass(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Center(child: Text(t('empty'))),
                    ),
                  ),
                for (final e in upcoming.skip(1).take(4)) ...[
                  const SizedBox(height: 14),
                  EventCard(
                    event: e,
                    t: t,
                    onTap: () => openDetail(e),
                    eveningHour: eveningHour,
                    eveningMinute: eveningMinute,
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: GreenButton(
              label: t('add'),
              icon: Icons.add,
              onTap: () => openForm(),
            ),
          ),
        ],
      );

  Widget completed() {
    final list = events.where((e) => e.completed).toList()
      ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        PageHeading(title: t('completed')),
        const SizedBox(height: 24),
        if (list.isEmpty)
          Glass(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Center(child: Text(t('emptyCompleted'))),
            ),
          ),
        for (final e in list) ...[
          EventCard(
            event: e,
            t: t,
            onTap: () => openDetail(e),
            eveningHour: eveningHour,
            eveningMinute: eveningMinute,
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  void openDetail(Event e) => navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (_) => DetailPage(
            event: e,
            t: t,
            onEdit: () async {
              navigatorKey.currentState!.pop();
              await openForm(e);
            },
            onDone: () async {
              await complete(e);
              if (mounted) navigatorKey.currentState!.pop();
            },
            onDelete: () async {
              navigatorKey.currentState!.pop();
              await remove(e);
            },
            onRenew: () async {
              renew(e);
              navigatorKey.currentState!.pop();
            },
          ),
        ),
      );

  Widget settings() => ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
        children: [
          PageHeading(title: t('settings')),
          const SizedBox(height: 24),
          Text(
            t('appearance').toUpperCase(),
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          Glass(
            child: Column(
              children: [
                ListTile(
                  leading: const CircleIcon(Icons.language),
                  title: Text(t('language')),
                  subtitle: Text(language),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showModalBottomSheet(
                    context: appContext,
                    showDragHandle: true,
                    builder: (ctx) => SafeArea(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final lang in strings.keys)
                            ListTile(
                              title: Text(lang),
                              trailing: language == lang
                                  ? const Icon(Icons.check, color: green)
                                  : null,
                              onTap: () {
                                update(() => language = lang);
                                Navigator.pop(ctx);
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleIcon(Icons.notifications_none),
                  title: Text(t('evening')),
                  subtitle: Text(
                    clock(
                      DateTime(
                        2026,
                        1,
                        1,
                        eveningHour,
                        eveningMinute,
                      ),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final value = await showTimePicker(
                      context: appContext,
                      initialTime: TimeOfDay(
                        hour: eveningHour,
                        minute: eveningMinute,
                      ),
                    );
                    if (value != null) {
                      update(() {
                        eveningHour = value.hour;
                        eveningMinute = value.minute;
                      });
                    }
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const CircleIcon(Icons.vibration),
                  title: Text(t('vibration')),
                  value: vibration,
                  onChanged: (v) => update(() => vibration = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const CircleIcon(Icons.visibility_off_outlined),
                  title: Text(t('lockTitle')),
                  subtitle: Text(t('lockDescription')),
                  value: showEventTitleOnLockScreen,
                  onChanged: privacySaving ? null : changeLockScreenPrivacy,
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            t('alert').toUpperCase(),
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          Glass(
            child: Column(
              children: [
                ListTile(
                  leading: const CircleIcon(Icons.music_note),
                  title: Text(t('sound')),
                  subtitle: Text(defaultSound),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => selectSound(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleIcon(Icons.alarm),
                  title: Text(t('permissions')),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => native.invokeMethod('requestPermissions'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              t('dayBefore'),
              style: const TextStyle(color: muted),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            t('about').toUpperCase(),
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          Glass(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('creator').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: green,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t('designed'),
                    style: const TextStyle(color: muted),
                  ),
                  const Text(
                    'Shaif Ali Khan',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t('privacy'),
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Calendar Alarm · v1.0',
              style: TextStyle(color: muted),
            ),
          ),
        ],
      );

  Future<void> selectSound() async {
    final chosen = await showModalBottomSheet<String>(
      context: appContext,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in ['Classic', 'Bell', 'Gentle', 'Digital'])
              ListTile(
                title: Text(s),
                trailing: IconButton(
                  icon: const Icon(Icons.play_circle_outline),
                  onPressed: () => native.invokeMethod('previewSound', s),
                ),
                onTap: () => Navigator.pop(ctx, s),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );

    await native.invokeMethod('stopPreview');

    if (chosen != null) {
      update(() => defaultSound = chosen);
    }
  }
}

class MintBackground extends StatelessWidget {
  const MintBackground({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/calendar_alarm_background_4k.png',
          fit: BoxFit.cover,
        ),
        Container(
          color: Colors.white.withAlpha(35),
        ),
        child,
      ],
    );
  }
}

class Glass extends StatelessWidget {
  const Glass({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(216),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F609D87),
              blurRadius: 28,
              offset: Offset(0, 11),
            ),
          ],
        ),
        child: Material(type: MaterialType.transparency, child: child),
      );
}

class GreenButton extends StatelessWidget {
  const GreenButton({
    required this.label,
    required this.onTap,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 58,
        child: FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          icon: Icon(icon ?? Icons.check),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
}

class CircleIcon extends StatelessWidget {
  const CircleIcon(
    this.icon, {
    super.key,
    this.color = green,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      );
}

IconData categoryIcon(String s) => switch (s) {
      'Recharge' => Icons.sim_card_outlined,
      'Health' => Icons.medical_services_outlined,
      'Insurance' => Icons.verified_user_outlined,
      'Bill' => Icons.receipt_long_outlined,
      _ => Icons.event_outlined,
    };

Color categoryColor(String s) => switch (s) {
      'Health' => const Color(0xFFEA6B66),
      'Insurance' => green,
      'Bill' => const Color(0xFFDAA542),
      _ => green,
    };

class PageHeading extends StatelessWidget {
  const PageHeading({
    required this.title,
    super.key,
  });

  final String title;

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(
          color: ink,
          fontSize: 31,
          fontWeight: FontWeight.bold,
        ),
      );
}

class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.t,
    required this.onTap,
    required this.eveningHour,
    required this.eveningMinute,
    this.featured = false,
    super.key,
  });

  final Event event;
  final String Function(String) t;
  final VoidCallback onTap;
  final int eveningHour, eveningMinute;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final tomorrow = DateUtils.isSameDay(
      event.due,
      DateTime.now().add(const Duration(days: 1)),
    );

    return Glass(
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  CircleIcon(
                    categoryIcon(event.category),
                    color: categoryColor(event.category),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          style: const TextStyle(
                            fontSize: 19,
                            color: ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (tomorrow && !event.completed)
                          Text(
                            t('tomorrow'),
                            style: const TextStyle(
                              color: green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        const SizedBox(height: 7),
                        Text(
                          '${dateLabel(event.due)} · ${clock(event.due)}',
                          style: const TextStyle(color: muted),
                        ),
                        if (event.duration > 0)
                          Text(
                            '${event.duration}-${event.unit.substring(0, event.unit.length - 1)} validity',
                            style: const TextStyle(color: muted),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: muted),
                ],
              ),
              if (featured) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5FAF8),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const CircleIcon(
                        Icons.notifications_off_outlined,
                        color: Color(0xFF786DB4),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('notice'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: ink,
                              ),
                            ),
                            Text(
                              '${clock(DateTime(2026, 1, 1, eveningHour, eveningMinute))} · silent',
                              style: const TextStyle(color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class Welcome extends StatelessWidget {
  const Welcome({
    required this.t,
    required this.onStart,
    super.key,
  });

  final String Function(String) t;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => MintBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Image.asset(
                    'assets/images/ca_logo.png',
                    width: 180,
                    height: 180,
                  ),
                  const SizedBox(height: 34),
                  Text(
                    t('welcome'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    t('subtitle'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 17,
                    ),
                  ),
                  const Spacer(),
                  GreenButton(
                    label: t('start'),
                    icon: Icons.arrow_forward,
                    onTap: onStart,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      );
}

class AllPage extends StatelessWidget {
  const AllPage({
    required this.events,
    required this.t,
    required this.onTap,
    super.key,
  });

  final List<Event> events;
  final String Function(String) t;
  final ValueChanged<Event> onTap;

  @override
  Widget build(BuildContext context) => MintBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text(t('all')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              for (final e in events) ...[
                EventCard(
                  event: e,
                  t: t,
                  onTap: () => onTap(e),
                  eveningHour: 18,
                  eveningMinute: 0,
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      );
}

class DetailPage extends StatelessWidget {
  const DetailPage({
    required this.event,
    required this.t,
    required this.onEdit,
    required this.onDone,
    required this.onDelete,
    required this.onRenew,
    super.key,
  });

  final Event event;
  final String Function(String) t;
  final VoidCallback onEdit, onDone, onDelete, onRenew;

  @override
  Widget build(BuildContext context) => MintBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            actions: [
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              CircleIcon(categoryIcon(event.category)),
              const SizedBox(height: 18),
              PageHeading(title: event.title),
              const SizedBox(height: 24),
              Glass(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${t('date')}: ${dateLabel(event.due)}'),
                      const SizedBox(height: 12),
                      Text('${t('time')}: ${clock(event.due)}'),
                      const SizedBox(height: 12),
                      Text('${t('sound')}: ${event.sound}'),
                      if (event.duration > 0) ...[
                        const SizedBox(height: 12),
                        Text(
                          '${t('validity')}: ${event.duration} ${event.unit}',
                        ),
                      ],
                      if (event.note.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(event.note),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        t('dayBefore'),
                        style: const TextStyle(color: muted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              GreenButton(
                label: t(event.completed ? 'renew' : 'done'),
                icon: event.completed ? Icons.refresh : Icons.check,
                onTap: event.completed ? onRenew : onDone,
              ),
            ],
          ),
        ),
      );
}

class AlarmPage extends StatelessWidget {
  const AlarmPage({
    required this.event,
    required this.hideEventDetails,
    required this.onDone,
    required this.onSnooze,
    required this.t,
    super.key,
  });

  final Event event;
  final bool hideEventDetails;
  final Future<void> Function(Event) onDone, onSnooze;
  final String Function(String) t;

  @override
  Widget build(BuildContext context) => MintBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  const Spacer(),
                  Image.asset(
                    'assets/images/ca_logo.png',
                    height: 95,
                  ),
                  const SizedBox(height: 42),
                  Icon(
                    hideEventDetails
                        ? Icons.alarm_outlined
                        : categoryIcon(event.category),
                    size: 76,
                    color: green,
                  ),
                  const SizedBox(height: 25),
                  Text(
                    t('alarm').toUpperCase(),
                    style: const TextStyle(
                      letterSpacing: 3,
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hideEventDetails ? t('genericAlarmTitle') : event.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hideEventDetails
                        ? t('genericAlarmBody')
                        : '${dateLabel(event.due)} · ${clock(event.due)}',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 17,
                    ),
                  ),
                  const Spacer(),
                  GreenButton(
                    label: t('done'),
                    onTap: () => onDone(event),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: () => onSnooze(event),
                    child: Text(t('snooze')),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      );
}
