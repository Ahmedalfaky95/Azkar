import 'package:azkar/Controller/reminder_controller.dart';
import 'package:azkar/View/Details.dart';
import 'package:azkar/model/models.dart';
import 'package:azkar/model/reminder.dart';
import 'package:flutter/material.dart';

/// وقت التذكير بصيغة عربية، مثل: ٦:٠٠ ص
String arabicTime(int hour, int minute) {
  final int h = hour % 12 == 0 ? 12 : hour % 12;
  final String m = minute < 10
      ? '${arabicNumber(0)}${arabicNumber(minute)}'
      : arabicNumber(minute);
  return '${arabicNumber(h)}:$m ${hour < 12 ? 'ص' : 'م'}';
}

/// شاشة التذكيرات: تفعيل كل تذكير واختيار وقته.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  static ReminderController get _controller => ReminderController.instance;

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  static const String _denied =
      'تعذّر تفعيل التذكير. اسمح بالإشعارات للتطبيق من إعدادات الجهاز.';

  Future<void> _toggle(BuildContext context, Reminder r, bool value) async {
    final bool ok = await _controller.setEnabled(r.id, value);
    if (!context.mounted) return;
    if (!ok) {
      _message(context, _denied);
    } else if (value) {
      _message(
        context,
        'سنذكّرك ${r.weekday == null ? 'يوميًا' : 'كل جمعة'} '
        'قرابة ${arabicTime(r.hour, r.minute)}',
      );
    }
  }

  Future<void> _pickTime(BuildContext context, Reminder r) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: r.hour, minute: r.minute),
      helpText: 'وقت التذكير: ${r.title}',
      cancelText: 'إلغاء',
      confirmText: 'حفظ',
    );
    if (time == null) return;
    final bool ok = await _controller.setTime(r.id, time.hour, time.minute);
    if (!ok && context.mounted) _message(context, 'تعذّر حفظ الوقت.');
  }

  Future<void> _test(BuildContext context, Reminder r) async {
    final bool ok = await _controller.sendTest(r);
    if (!ok && context.mounted) {
      _message(
        context,
        'لم يُرسل الإشعار. اسمح بالإشعارات للتطبيق من إعدادات الجهاز.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double side = contentPadding(context, maxWidth: 640);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('التذكيرات')),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (BuildContext context, Widget? _) {
          final bool supported = _controller.isSupported;
          return ListView(
            padding: EdgeInsets.fromLTRB(side, 4, side, 32),
            children: <Widget>[
              Text(
                'اختر الأذكار التي تريد أن نذكّرك بها ووقت كل تذكير. '
                'تصل التذكيرات دون إنترنت.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.7,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (!supported)
                const _Notice(
                  icon: Icons.phone_android_rounded,
                  text: 'التذكيرات تعمل في تطبيق الهاتف، '
                      'ولا تتوفر في نسخة المتصفح أو سطح المكتب.',
                )
              else if (_controller.isBlocked)
                const _Notice(
                  icon: Icons.notifications_off_rounded,
                  text: 'إشعارات التطبيق موقوفة، فلن تصلك التذكيرات. '
                      'اسمح بها من إعدادات الجهاز ثم عد إلى التطبيق.',
                ),
              for (final Reminder r in _controller.reminders)
                _ReminderTile(
                  reminder: r,
                  onToggle: supported
                      ? (bool value) => _toggle(context, r, value)
                      : null,
                  onPickTime: supported ? () => _pickTime(context, r) : null,
                  onTest: supported ? () => _test(context, r) : null,
                ),
              const SizedBox(height: 8),
              if (supported) ...<Widget>[
                Text(
                  'اضغط مكبّر الصوت لتجربة الإشعار وسماع صوته.\n'
                  'قد يتأخر التذكير دقائق قليلة لأن النظام يوفّر البطارية. '
                  'إذا لم يصلك، فاستثنِ التطبيق من توفير البطارية في إعدادات '
                  'الجهاز.',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.7,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final Reminder reminder;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onPickTime;
  final VoidCallback? onTest;

  const _ReminderTile({
    required this.reminder,
    required this.onToggle,
    required this.onPickTime,
    required this.onTest,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool on = reminder.enabled;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: on ? scheme.primary : scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    reminder.title,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      TextButton.icon(
                        key: ValueKey<String>('time_${reminder.id}'),
                        onPressed: onPickTime,
                        icon: const Icon(Icons.schedule_rounded, size: 18),
                        label: Text(
                          '${reminder.weekday == null ? 'يوميًا' : 'الجمعة'} '
                          '${arabicTime(reminder.hour, reminder.minute)}',
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          textStyle: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 15,
                          ),
                        ),
                      ),
                      IconButton(
                        key: ValueKey<String>('test_${reminder.id}'),
                        onPressed: onTest,
                        tooltip: 'تجربة الإشعار وصوته',
                        icon: const Icon(Icons.volume_up_rounded, size: 21),
                        color: scheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              label: reminder.title,
              child: Switch(
                key: ValueKey<String>('switch_${reminder.id}'),
                value: on,
                onChanged: onToggle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Notice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.6,
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
