import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../domain/personal_dhikr.dart';
import 'azkar_state.dart';

class PersonalAzkarScreen extends StatelessWidget {
  const PersonalAzkarScreen({super.key, required this.state});
  final AzkarState state;

  Future<void> _edit(BuildContext context, [PersonalDhikr? item]) =>
      showDialog<void>(
        context: context,
        builder: (_) => _DhikrForm(state: state, item: item),
      );

  Future<void> _delete(BuildContext context, PersonalDhikr item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الذكر؟'),
        content: Text(item.text, maxLines: 3, overflow: TextOverflow.ellipsis),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) state.delete(item.id);
  }

  void _open(BuildContext context, PersonalDhikr item) => context.push(
    Uri(
      path: '/adhkar/counter',
      queryParameters: {'category': 'personal', 'item': item.id},
    ).toString(),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => RiwaaPage(
      title: 'أذكاري الشخصية',
      caption: 'هذه نصوصك الخاصة، وليست جزءًا من الأذكار المنقولة عن المصادر.',
      children: [
        FilledButton.icon(
          onPressed: () => _edit(context),
          icon: const Icon(Icons.add),
          label: const Text('إضافة ذكر'),
        ),
        const SizedBox(height: 10),
        if (state.personal.isEmpty)
          const EmptyPanel(
            icon: Icons.article_outlined,
            title: 'لا توجد أذكار شخصية',
            detail: 'أضيفي ذكرك الأول وحددي عدد تكراره.',
          ),
        for (final item in state.personal)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              onTap: () => _open(context, item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    item.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Muted(
                    item.repeatCount == null
                        ? 'بلا عدد تكرار، أضيفيه بالتعديل'
                        : 'التكرار: ${arabicNumber(item.repeatCount!)}',
                  ),
                  if (item.description.isNotEmpty) Muted(item.description),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'تعديل الذكر',
                        onPressed: () => _edit(context, item),
                        icon: Icon(
                          Icons.edit_outlined,
                          color: context.brand,
                        ),
                      ),
                      IconButton(
                        tooltip: 'حذف الذكر',
                        onPressed: () => _delete(context, item),
                        icon: Icon(Icons.delete_outline, color: context.brand),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// يقبل الأرقام العربية والفارسية كما تكتبها لوحة المفاتيح.
int? parseRepeatCount(String input) => int.tryParse(
  input.trim().replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
    final code = match[0]!.codeUnitAt(0);
    return '${code - (code >= 0x06F0 ? 0x06F0 : 0x0660)}';
  }),
);

class _DhikrForm extends StatefulWidget {
  const _DhikrForm({required this.state, this.item});
  final AzkarState state;
  final PersonalDhikr? item;
  @override
  State<_DhikrForm> createState() => _DhikrFormState();
}

class _DhikrFormState extends State<_DhikrForm> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.item?.text);
  late final _count = TextEditingController(
    text: widget.item?.repeatCount?.toString(),
  );
  late final _description = TextEditingController(
    text: widget.item?.description,
  );

  @override
  void dispose() {
    _text.dispose();
    _count.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final count = parseRepeatCount(_count.text)!;
    final item = widget.item;
    if (item == null) {
      widget.state.add(
        text: _text.text,
        repeatCount: count,
        description: _description.text,
      );
    } else {
      widget.state.update(
        item.id,
        text: _text.text,
        repeatCount: count,
        description: _description.text,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.item == null ? 'إضافة ذكر' : 'تعديل الذكر'),
    scrollable: true,
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _text,
            maxLength: 400,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'نص الذكر'),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'اكتبي نص الذكر' : null,
          ),
          TextFormField(
            controller: _count,
            keyboardType: TextInputType.number,
            inputFormatters: [LengthLimitingTextInputFormatter(5)],
            decoration: const InputDecoration(labelText: 'عدد التكرار'),
            validator: (value) => (parseRepeatCount(value ?? '') ?? 0) > 0
                ? null
                : 'أدخلي عددًا صحيحًا أكبر من صفر',
          ),
          TextFormField(
            controller: _description,
            maxLength: 200,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'ملاحظة شخصية (اختياري)',
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('إلغاء'),
      ),
      TextButton(onPressed: _save, child: const Text('حفظ')),
    ],
  );
}
