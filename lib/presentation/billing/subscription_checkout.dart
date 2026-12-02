import 'billing_providers.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../data/subscription_repository.dart';
import '../press_feedback.dart';

import 'billing_widgets.dart';

class SubscriptionCheckout extends ConsumerStatefulWidget {
  const SubscriptionCheckout({
    super.key,
    required this.data,
    required this.plan,
  });
  final SubscriptionOverview data;
  final BillingRow plan;
  @override
  ConsumerState<SubscriptionCheckout> createState() =>
      _SubscriptionCheckoutState();
}

class _SubscriptionCheckoutState extends ConsumerState<SubscriptionCheckout> {
  final _form = GlobalKey<FormState>();
  final _reference = TextEditingController();
  final _id = const Uuid().v4();
  late BillingRow _method = widget.data.methods.first;
  Uint8List? _bytes;
  String? _path, _failure;
  DateTime _paidAt = DateTime.now();
  bool _busy = false, _attempted = false;
  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2000,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      slipExtension(bytes);
      if (mounted) {
        setState(() {
          _bytes = bytes;
          _failure = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _failure = billingError(e));
    }
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    if (_bytes == null) {
      setState(() => _failure = 'ငွေလွှဲပြေစာ ထည့်ပါ။');
      return;
    }
    setState(() {
      _busy = true;
      _attempted = true;
      _failure = null;
    });
    try {
      final repo = ref.read(subscriptionRepositoryProvider);
      _path ??= await repo.upload(_id, _bytes!);
      await repo.submit(
        id: _id,
        shopId: widget.data.shopId,
        plan: widget.plan,
        method: _method,
        reference: _reference.text,
        paidAt: _paidAt,
        path: _path!,
      );
      ref.invalidate(subscriptionOverviewProvider);
      if (mounted) {
        billingNotice(
          context,
          'ပြေစာ ပို့ပြီးပါပြီ။ စစ်ဆေးအတည်ပြုမှုကို စောင့်ပါ။',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _failure =
              '${billingError(e)} ထပ်မံငွေမလွှဲပါနှင့်။ မူလပြေစာဖြင့် ပြန်ပို့နိုင်ပါသည်။',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('ငွေပေးချေမည်')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            billingPanel(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1  အစီအစဉ်',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.plan['name'] as String,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${widget.plan['duration_days']} ရက် · ${billingMoney(widget.plan['price'])}',
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'အလိုအလျောက် ငွေဖြတ်ခြင်းမရှိပါ။ အတည်ပြုပြီးမှ သက်တမ်းစတင်ပါမည်။',
                  ),
                ],
              ),
            ),
            billingPanel(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2  ငွေလွှဲရန် အကောင့်',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _method['id'] as String,
                    isExpanded: true,
                    items: widget.data.methods
                        .map(
                          (m) => DropdownMenuItem(
                            value: m['id'] as String,
                            child: Text(m['name'] as String),
                          ),
                        )
                        .toList(),
                    onChanged: _attempted
                        ? null
                        : withSelectionImpact(
                            (String? id) => setState(
                              () => _method = widget.data.methods.firstWhere(
                                (m) => m['id'] == id,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _method['account_name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          _method['account_number'] as String,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy account number',
                        onPressed: withLightImpact(() {
                          Clipboard.setData(
                            ClipboardData(
                              text: _method['account_number'] as String,
                            ),
                          );
                          billingNotice(context, 'ကူးယူပြီးပါပြီ');
                        }),
                        icon: const Icon(Icons.copy),
                      ),
                    ],
                  ),
                  Text(_method['instructions'] as String),
                  const SizedBox(height: 8),
                  Text('ငွေလွှဲပမာဏ · ${billingMoney(widget.plan['price'])}'),
                ],
              ),
            ),
            billingPanel(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '3  ငွေလွှဲပြေစာ ပို့မည်',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _reference,
                    enabled: !_attempted,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Transaction ID / ငွေလွှဲနံပါတ်',
                    ),
                    validator: (v) => (v?.trim().length ?? 0) < 4
                        ? 'ငွေလွှဲနံပါတ် အနည်းဆုံး 4 လုံး ထည့်ပါ'
                        : null,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_month),
                    title: const Text('ငွေလွှဲသည့်ရက်'),
                    subtitle: Text(DateFormat('dd MMM yyyy').format(_paidAt)),
                    onTap: _attempted
                        ? null
                        : withLightImpact(() async {
                            final now = DateTime.now();
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _paidAt,
                              firstDate: now.subtract(const Duration(days: 89)),
                              lastDate: now,
                            );
                            if (date != null && mounted) {
                              setState(() => _paidAt = date);
                            }
                          }),
                  ),
                  if (_bytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(
                        _bytes!,
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) =>
                            const Text('ပုံကို ဖွင့်မရပါ။ အခြားပုံ ရွေးပါ။'),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _attempted
                            ? null
                            : withLightImpact(() => _pick(ImageSource.gallery)),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Gallery'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _attempted
                            ? null
                            : withLightImpact(() => _pick(ImageSource.camera)),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Camera'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'JPG / PNG · 5 MB အထိ။ ပမာဏ၊ ရက်စွဲနှင့် ငွေလွှဲနံပါတ် ထင်ရှားသော ပြေစာတင်ပါ။',
                  ),
                ],
              ),
            ),
            if (_failure != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _failure!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FilledButton.icon(
              onPressed: _busy ? null : withLightImpact(_submit),
              icon: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(
                _busy
                    ? 'ပို့နေပါသည်…'
                    : _attempted
                    ? 'မူလပြေစာ ပြန်ပို့မည်'
                    : 'စစ်ဆေးရန် ပို့မည်',
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
  );
}
