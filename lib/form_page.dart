part of 'main.dart';

class FormPage extends StatefulWidget {
  const FormPage({required this.t, required this.rtl, required this.sound, this.event, super.key});
  final Event? event;
  final String sound;
  final bool rtl;
  final String Function(String) t;
  @override State<FormPage> createState() => _FormPageState();
}
class _FormPageState extends State<FormPage> {
  late TextEditingController title, note, duration;
  late DateTime due, start;
  late String category, sound, unit;
  late bool byDuration;
  @override void initState() { super.initState(); final e = widget.event; start = DateTime.now(); due = e?.due ?? DateTime.now().add(const Duration(days: 1)); category = e?.category ?? 'Other'; sound = e?.sound ?? widget.sound; unit = e?.unit ?? 'days'; byDuration = (e?.duration ?? 0) > 0; title = TextEditingController(text: e?.title ?? ''); note = TextEditingController(text: e?.note ?? ''); duration = TextEditingController(text: e == null ? '28' : '${e.duration}'); duration.addListener(() { if (mounted) setState(() {}); }); }
  @override void dispose() { title.dispose(); note.dispose(); duration.dispose(); super.dispose(); }
  Future<void> selectDate() async { final value = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 1)), lastDate: DateTime(2100), initialDate: due.isBefore(DateTime.now()) ? DateTime.now() : due); if (value != null) setState(() => due = DateTime(value.year, value.month, value.day, due.hour, due.minute)); }
  Future<void> selectTime() async { final value = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(due)); if (value != null) setState(() => due = DateTime(due.year, due.month, due.day, value.hour, value.minute)); }
  void submit() {
    if (title.text.trim().isEmpty) { error(widget.t('required')); return; }
    final count = int.tryParse(duration.text.trim()) ?? 0;
    if (byDuration && (count < 1 || count > 36500)) { error('Enter a validity between 1 and 36500.'); return; }
    final unchangedDuration = widget.event != null && byDuration && count == widget.event!.duration && unit == widget.event!.unit && due.hour == widget.event!.due.hour && due.minute == widget.event!.due.minute;
    final actual = unchangedDuration ? widget.event!.due : byDuration ? addDuration(DateTime(start.year, start.month, start.day, due.hour, due.minute), count, unit) : due;
    if (!actual.isAfter(DateTime.now())) { error(widget.t('future')); return; }
    final e = Event(id: widget.event?.id ?? DateTime.now().microsecondsSinceEpoch.toString(), title: title.text.trim(), due: actual, category: category, sound: sound, duration: byDuration ? count : 0, unit: unit, note: note.text.trim());
    Navigator.pop(context, e);
  }
  void error(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  @override Widget build(BuildContext context) => MintBackground(child: Scaffold(backgroundColor: Colors.transparent, appBar: AppBar(backgroundColor: Colors.transparent, title: Text(widget.t(widget.event == null ? 'add' : 'edit'))), body: SafeArea(child: Column(children: [Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(24, 12, 24, 24), children: [
    PageHeading(title: widget.t(widget.event == null ? 'add' : 'edit')), const SizedBox(height: 20), Glass(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: widget.t('title'), prefixIcon: const Icon(Icons.edit_outlined))), const SizedBox(height: 16),
      Text(widget.t('category'), style: const TextStyle(fontWeight: FontWeight.bold, color: ink)), const SizedBox(height: 10), Wrap(spacing: 8, runSpacing: 5, children: [for (final value in ['Recharge','Health','Insurance','Bill','Other']) ChoiceChip(label: Text(value), selected: category == value, onSelected: (_) => setState(() => category = value))]),
    ]))), const SizedBox(height: 18), Glass(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.t('date'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ink)), const SizedBox(height: 10), SegmentedButton<bool>(segments: [ButtonSegment(value: true, label: Text(widget.t('duration'))), ButtonSegment(value: false, label: Text(widget.t('customDate')))], selected: {byDuration}, onSelectionChanged: (v) => setState(() => byDuration = v.first)), const SizedBox(height: 18),
      if (byDuration) ...[Row(children: [Expanded(child: TextField(controller: duration, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: widget.t('validity'), border: const OutlineInputBorder()))), const SizedBox(width: 12), DropdownButton<String>(value: unit, items: ['days','weeks','months','years'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(), onChanged: (v) => setState(() => unit = v!))]), const SizedBox(height: 10), Text('Starts today · ${dateLabel(start)}', style: const TextStyle(color: muted))]
      else ListTile(contentPadding: EdgeInsets.zero, leading: const CircleIcon(Icons.calendar_month_outlined), title: Text(widget.t('date')), subtitle: Text(dateLabel(due)), trailing: const Icon(Icons.chevron_right), onTap: selectDate),
      ListTile(contentPadding: EdgeInsets.zero, leading: const CircleIcon(Icons.access_time), title: Text(widget.t('time')), subtitle: Text(clock(due)), trailing: const Icon(Icons.chevron_right), onTap: selectTime),
      if (byDuration) Text('Due ${dateLabel(addDuration(start, int.tryParse(duration.text) ?? 28, unit))} at ${clock(due)}', style: const TextStyle(color: green)),
    ]))), const SizedBox(height: 18), Glass(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.t('sound'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ink)), const SizedBox(height: 8), Row(children: [Expanded(child: DropdownButton<String>(isExpanded: true, value: sound, items: ['Classic','Bell','Gentle','Digital'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => sound = v!))), IconButton(onPressed: () => native.invokeMethod('previewSound', sound), icon: const Icon(Icons.play_circle_outline, color: green))]),
      TextField(controller: note, maxLines: 2, decoration: InputDecoration(labelText: widget.t('note'), prefixIcon: const Icon(Icons.notes_outlined))),
    ]))), const SizedBox(height: 16), Glass(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [const CircleIcon(Icons.notifications_off_outlined), const SizedBox(width: 12), Expanded(child: Text(widget.t('dayBefore'), style: const TextStyle(color: ink)))]))),
  ])), Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 16), child: GreenButton(label: widget.t('save'), onTap: submit))]))));
}
