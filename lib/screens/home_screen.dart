import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/organizer_item.dart';
import '../services/ai_service.dart';
import '../services/local_database.dart';
import '../services/notification_service.dart';
import '../services/speech_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onToggleTheme, required this.isDark});
  final VoidCallback onToggleTheme;
  final bool isDark;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  final _ai = AiService();
  final _speech = SpeechService();
  List<OrganizerItem> _items = [];
  bool _busy = false;
  bool _listening = false;
  bool _english = false;
  String _filter = 'all';
  String _voiceBaseText = '';
  String _voiceSessionText = '';
  String _voiceLastResult = '';

  bool get _isArabic => !_english;
  String tr(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _refresh();
    NotificationService.initialize();
  }

  Future<void> _refresh() async {
    final items = await LocalDatabase.instance.all();
    if (mounted) setState(() => _items = items);
  }

  Future<void> _saveThought() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final result = await _ai.organize(text);
      final item = OrganizerItem(
        id: const Uuid().v4(),
        text: result.cleanedText,
        category: result.category,
        createdAt: DateTime.now(),
      );
      // Local duplicate warning: compare normalized text before inserting.
      final normalized = text.replaceAll(RegExp(r'\s+'), '').toLowerCase();
      final duplicate = _items.any((x) =>
          x.text.replaceAll(RegExp(r'\s+'), '').toLowerCase() == normalized);
      if (duplicate && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('الفكرة دي مسجلة عندك بالفعل، هضيفها كتسجيل جديد.', 'This looks like an existing thought; saving another entry.'))),
        );
      }
      await LocalDatabase.instance.insert(item);
      _controller.clear();
      await _refresh();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('تعذر التحليل الآن. تأكد من إعداد خدمة AI أو جرّب لاحقاً.', 'AI unavailable. Check setup or try again.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _voice() async {
    if (_listening) {
      await _speech.stop((v) => setState(() => _listening = v));
      return;
    }
    _voiceBaseText = _controller.text.trim();
    _voiceSessionText = '';
    _voiceLastResult = '';
    final ok = await _speech.initialize();
    if (!ok) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('خدمة التعرف على الصوت غير متاحة على الجهاز.', 'Speech recognition is unavailable.'))));
      return;
    }
    await _speech.listen(
      localeId: _isArabic ? 'ar-EG' : 'en-US',
      onWords: (words) {
        final incoming = words.trim();
        if (incoming.isEmpty) return;

        if (incoming.startsWith(_voiceLastResult)) {
          _voiceSessionText = incoming;
        } else if (_voiceLastResult.startsWith(incoming)) {
          return;
        } else {
          final oldParts = _voiceSessionText.split(RegExp(r'\\s+'));
          final newParts = incoming.split(RegExp(r'\\s+'));
          var overlap = 0;
          final maxOverlap = oldParts.length < newParts.length ? oldParts.length : newParts.length;
          for (var count = 1; count <= maxOverlap; count++) {
            final oldTail = oldParts.skip(oldParts.length - count).join(' ').toLowerCase();
            final newHead = newParts.take(count).join(' ').toLowerCase();
            if (oldTail == newHead) overlap = count;
          }
          _voiceSessionText = [
            _voiceSessionText,
            newParts.skip(overlap).join(' '),
          ].where((part) => part.isNotEmpty).join(' ').trim();
        }
        _voiceLastResult = incoming;
        _controller.text = [
          _voiceBaseText,
          _voiceSessionText,
        ].where((part) => part.isNotEmpty).join(' ').trim();
        _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
      },
      onStatus: (v) { if (mounted) setState(() => _listening = v); },
    );
    if (mounted) setState(() => _listening = true);
  }

  String _categoryName(String category) {
    const ar = {'idea':'فكرة عامة','task':'مهمة','habit':'عادة للاكتساب','quit_habit':'عادة للتخلص منها','challenge':'تحدي'};
    const en = {'idea':'Idea','task':'Task','habit':'Build a habit','quit_habit':'Break a habit','challenge':'Challenge'};
    return (_isArabic ? ar : en)[category] ?? category;
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'task': return Icons.check_circle_outline;
      case 'habit': return Icons.repeat;
      case 'quit_habit': return Icons.block;
      case 'challenge': return Icons.emoji_events_outlined;
      default: return Icons.lightbulb_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'all' ? _items : _items.where((x) => x.category == _filter).toList();
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Life Organizer', style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            IconButton(tooltip: 'Language', onPressed: () => setState(() => _english = !_english),
              icon: const Icon(Icons.translate)),
            IconButton(tooltip: 'Theme', onPressed: widget.onToggleTheme,
              icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode)),
            IconButton(tooltip: 'Account', onPressed: () => _showAccountInfo(),
              icon: const Icon(Icons.account_circle_outlined)),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(tr('فضّي دماغك', 'Clear your mind'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(tr('اكتب أو اتكلم، وسيتم تنظيم أفكارك.', 'Write or speak. Your thoughts will be organized.'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor)),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      TextField(
                        controller: _controller,
                        minLines: 5,
                        maxLines: 8,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: tr('كل اللي في دماغك هنا... فكرة، مهمة، موعد، عادة أو هدف', 'Anything on your mind: an idea, task, event, habit or goal...'),
                          border: InputBorder.none,
                        ),
                      ),
                      const Divider(),
                      Row(children: [
                        IconButton.filledTonal(
                          onPressed: _voice,
                          icon: Icon(_listening ? Icons.stop : Icons.mic),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_listening ? tr('جاري الاستماع...', 'Listening...') : tr('تسجيل صوتي', 'Voice input'))),
                        FilledButton.icon(
                          onPressed: _busy ? null : _saveThought,
                          icon: _busy
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.auto_awesome),
                          label: Text(_busy ? tr('جاري التنظيم', 'Organizing') : tr('نظّم أفكاري', 'Organize')),
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(child: Text(tr('مساحتي', 'My space'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
                Text('${_items.length} ${tr('عنصر','items')}', style: Theme.of(context).textTheme.bodySmall),
              ]),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _chip('all', tr('الكل', 'All')),
                _chip('idea', tr('أفكار', 'Ideas')),
                _chip('task', tr('مهام', 'Tasks')),
                _chip('habit', tr('عادات', 'Habits')),
                _chip('quit_habit', tr('للتخلص منها', 'Break')),
                _chip('challenge', tr('تحديات', 'Challenges')),
              ]),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Column(children: [
                    Icon(Icons.inbox_outlined, size: 44, color: Theme.of(context).hintColor),
                    const SizedBox(height: 8),
                    Text(tr('لسه مفيش حاجة هنا. ابدأ بتفريغ دماغك!', 'Nothing here yet. Start clearing your mind!')),
                  ]),
                )
              else
                ...filtered.map((item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(child: Icon(_categoryIcon(item.category))),
                    title: Text(item.text),
                    subtitle: Text(_categoryName(item.category)),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'delete') {
                          await LocalDatabase.instance.delete(item.id);
                          await _refresh();
                        } else if (v == 'done') {
                          await LocalDatabase.instance.toggle(item);
                          await _refresh();
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'done', child: Text(tr('تبديل حالة الإنجاز','Toggle done'))),
                        PopupMenuItem(value: 'delete', child: Text(tr('حذف','Delete'))),
                      ],
                    ),
                  ),
                )),
              const SizedBox(height: 18),
              Card(child: ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(tr('المخطط اليومي', 'Daily planner')),
                subtitle: Text(tr('الخطوة التالية: استخراج المواعيد وبناء جدولك اليومي.', 'Next: extract events and build your daily schedule.')),
                trailing: const Icon(Icons.lock_clock_outlined),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String value, String label) => ChoiceChip(
    label: Text(label), selected: _filter == value,
    onSelected: (_) => setState(() => _filter = value),
  );

  void _showAccountInfo() {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(tr('الحساب والمزامنة', 'Account & sync')),
      content: Text(tr(
        'تسجيل الحساب والمزامنة السحابية يحتاج إعداد مشروع Supabase وربط مفاتيحه. بياناتك الحالية محفوظة محلياً على الجهاز.',
        'Account login and cloud sync require a Supabase project and configuration. Your current data is stored locally on this device.',
      )),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('حسناً','OK')))],
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
