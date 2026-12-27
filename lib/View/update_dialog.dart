import 'package:azkar/Controller/update_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// يخبر المستخدم بوجود إصدار جديد ويفتح رابط تحميله إذا وافق.
Future<void> showUpdateDialog(BuildContext context, AppUpdate update) async {
  final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
  final bool? accepted = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => UpdateDialog(update: update),
  );
  if (accepted != true) {
    await UpdateService.instance.snooze();
    return;
  }
  if (await UpdateService.instance.open(update)) return;
  await Clipboard.setData(ClipboardData(text: update.url));
  messenger?.showSnackBar(
    const SnackBar(
      content: Text('تعذّر فتح المتصفح. نُسخ رابط التحميل، فألصقه فيه.'),
    ),
  );
}

class UpdateDialog extends StatelessWidget {
  const UpdateDialog({super.key, required this.update});

  final AppUpdate update;

  @override
  Widget build(BuildContext context) {
    final Color muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return AlertDialog(
      scrollable: true,
      title: Text('صدر الإصدار ${update.version}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (update.notes.isNotEmpty) ...<Widget>[
            Text(update.notes, style: const TextStyle(height: 1.8)),
            const SizedBox(height: 16),
          ],
          Text(
            'سيُنزَّل الملف من المتصفح. افتحه بعد اكتمال التحميل ثم اختر '
            '«تحديث»، وتبقى مفضلتك وتذكيراتك كما هي.',
            style: TextStyle(fontSize: 14, height: 1.7, color: muted),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('لاحقًا'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('تحميل التحديث'),
        ),
      ],
    );
  }
}

/// رقم الإصدار وزر التحقق من التحديثات، في نافذة الإعدادات.
class UpdateTile extends StatefulWidget {
  const UpdateTile({super.key});

  @override
  State<UpdateTile> createState() => _UpdateTileState();
}

class _UpdateTileState extends State<UpdateTile> {
  bool _checking = false;
  String? _message;

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _message = null;
    });
    AppUpdate? update;
    String? message;
    try {
      update = await UpdateService.instance.check();
      if (update == null) message = 'لديك آخر إصدار.';
    } catch (_) {
      message = 'تعذّر التحقق. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.';
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _message = message;
    });
    if (update != null) await showUpdateDialog(context, update);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OutlinedButton(
          onPressed: _checking ? null : _check,
          child: Text(
            _checking ? 'جارٍ التحقق…' : 'التحقق من وجود تحديث',
            textAlign: TextAlign.center,
          ),
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_message!, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}
