import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../core/api.dart';
import '../core/brand.dart';
import '../widgets/goal_progress.dart';

void showError(BuildContext context, Object error) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(errorText(error))));

class EventDetail extends StatefulWidget {
  const EventDetail({super.key, required this.api, required this.id});
  final Api api;
  final int id;
  @override
  State<EventDetail> createState() => _EventDetailState();
}

class _EventDetailState extends State<EventDetail> {
  late Future<Map<String, dynamic>> data;
  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    setState(() {
      data = widget.api.event(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
        future: data,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Scaffold(
                appBar: AppBar(),
                body: Center(
                    child: snapshot.hasError
                        ? Text(errorText(snapshot.error!))
                        : const CircularProgressIndicator()));
          }
          final event = snapshot.data!;
          final contributors =
              List<Map<String, dynamic>>.from(event['contributors'] as List);
          return Scaffold(
            appBar: AppBar(title: Text(event['title'] as String), actions: [
              IconButton(
                  tooltip: 'Share',
                  icon: const Icon(Icons.ios_share),
                  onPressed: () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                SharePage(api: widget.api, event: event)));
                    if (mounted) reload();
                  })
            ]),
            body: RefreshIndicator(
                onRefresh: () async => reload(),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Card(
                      child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('FUNDRAISING GOAL'),
                                const SizedBox(height: 12),
                                GoalProgress(
                                  collected: event['collected'] as num,
                                  target: event['target_amount'] as num,
                                  percent:
                                      (event['goal_percent'] as num).round(),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                    'Pledged: ${ugx(event['pledged'] as num)}'),
                                Text(
                                    'Still to collect: ${ugx(event['outstanding'] as num)}'),
                              ]))),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                      onPressed: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ContributorForm(
                                    api: widget.api, eventId: widget.id)));
                        if (mounted) reload();
                      },
                      icon: const Icon(Icons.person_add_alt),
                      label: const Text('Add contributor')),
                  const SizedBox(height: 24),
                  const Text('Contributors',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  if (contributors.isEmpty)
                    const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text('No contributors yet.')),
                  for (final c in contributors)
                    Card(
                        child: ListTile(
                            title: Text(c['name'] as String),
                            subtitle: Text(
                                'Pledged ${ugx(c['pledged_amount'] as num)}\nPaid ${ugx(c['paid'] as num)} • Balance ${ugx(c['balance'] as num)}'),
                            isThreeLine: true,
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => PaymentForm(
                                          api: widget.api, contributor: c)));
                              if (mounted) reload();
                            })),
                ])),
          );
        },
      );
}

class ContributorForm extends StatefulWidget {
  const ContributorForm({super.key, required this.api, required this.eventId});
  final Api api;
  final int eventId;
  @override
  State<ContributorForm> createState() => _ContributorFormState();
}

class _ContributorFormState extends State<ContributorForm> {
  final name = TextEditingController(),
      phone = TextEditingController(),
      email = TextEditingController(),
      pledge = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    pledge.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a name.')));
      return;
    }
    setState(() => busy = true);
    try {
      await widget.api.addContributor(widget.eventId, {
        'name': name.text.trim(),
        'phone': phone.text.trim().isEmpty ? null : phone.text.trim(),
        'email': email.text.trim().isEmpty ? null : email.text.trim(),
        'pledged_amount': parseAmount(pledge.text)
      });
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Add contributor')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
            controller: name,
            maxLength: 120,
            decoration: const InputDecoration(labelText: 'Name')),
        const SizedBox(height: 16),
        TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone (optional)')),
        const SizedBox(height: 16),
        TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email (optional)')),
        const SizedBox(height: 16),
        TextField(
            controller: pledge,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Pledge (UGX)')),
        const SizedBox(height: 24),
        FilledButton(
            onPressed: busy ? null : save,
            child: Text(busy ? 'Saving...' : 'Add contributor')),
      ]));
}

class PaymentForm extends StatefulWidget {
  const PaymentForm({super.key, required this.api, required this.contributor});
  final Api api;
  final Map<String, dynamic> contributor;
  @override
  State<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<PaymentForm> {
  final amount = TextEditingController();
  String method = 'cash';
  DateTime date = DateTime.now();
  bool busy = false;
  late Future<List<Map<String, dynamic>>> payments;
  late int paid;
  late int balance;

  @override
  void initState() {
    super.initState();
    payments = widget.api.payments(widget.contributor['id'] as int);
    paid = (widget.contributor['paid'] as num).toInt();
    balance = (widget.contributor['balance'] as num).toInt();
  }

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final value = parseAmount(amount.text);
    if (value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter an amount greater than zero.')));
      return;
    }
    setState(() => busy = true);
    try {
      await widget.api.addPayment(widget.contributor['id'] as int, {
        'amount': value,
        'method': method,
        'paid_on': date.toIso8601String().substring(0, 10)
      });
      if (mounted) {
        setState(() {
          paid += value;
          final pledged = (widget.contributor['pledged_amount'] as num).toInt();
          balance = paid >= pledged ? 0 : pledged - paid;
          payments = widget.api.payments(widget.contributor['id'] as int);
          amount.clear();
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Payment recorded.')));
      }
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(widget.contributor['name'] as String)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
            child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                    'Pledged ${ugx(widget.contributor['pledged_amount'] as num)}\nPaid ${ugx(paid)}\nBalance ${ugx(balance)}'))),
        const SizedBox(height: 16),
        const Text('Payment history',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        FutureBuilder<List<Map<String, dynamic>>>(
            future: payments,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()));
              }
              if (snapshot.hasError) {
                return Text(errorText(snapshot.error!));
              }
              final records = snapshot.data!;
              if (records.isEmpty) {
                return const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text('No payments recorded yet.'));
              }
              return Column(
                children: [
                  for (final record in records)
                    Card(
                      child: ListTile(
                        title: Text(ugx(record['amount'] as num)),
                        subtitle: Text(
                          '${record['paid_on']} · ${(record['method'] as String).replaceAll('_', ' ')}',
                        ),
                      ),
                    ),
                ],
              );
            }),
        const SizedBox(height: 16),
        const Text('Record a payment',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            decoration:
                const InputDecoration(labelText: 'Payment amount (UGX)')),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
            initialValue: method,
            decoration: const InputDecoration(labelText: 'Method'),
            items: const [
              DropdownMenuItem(value: 'cash', child: Text('Cash')),
              DropdownMenuItem(
                  value: 'mobile_money', child: Text('Mobile money')),
              DropdownMenuItem(value: 'bank', child: Text('Bank')),
              DropdownMenuItem(value: 'other', child: Text('Other'))
            ],
            onChanged: (value) => setState(() => method = value!)),
        ListTile(
            title: const Text('Payment date'),
            subtitle: Text(date.toIso8601String().substring(0, 10)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final picked = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100));
              if (picked != null) setState(() => date = picked);
            }),
        const SizedBox(height: 16),
        FilledButton(
            onPressed: busy ? null : save,
            child: Text(busy ? 'Saving...' : 'Record payment')),
      ]));
}

class SharePage extends StatefulWidget {
  const SharePage({super.key, required this.api, required this.event});
  final Api api;
  final Map<String, dynamic> event;
  @override
  State<SharePage> createState() => _SharePageState();
}

class _SharePageState extends State<SharePage> {
  late String mode;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    mode = widget.event['share_mode'] as String;
  }

  Future<void> update({bool reset = false}) async {
    setState(() => busy = true);
    try {
      final result =
          await widget.api.share(widget.event['id'] as int, mode, reset: reset);
      final url = result['url'] as String;
      if (reset) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('The previous link is no longer active.')));
        }
      } else {
        await Clipboard.setData(ClipboardData(text: url));
        await Share.share(
            '${widget.event['title']}\n\nSee how the contributions are going:\n$url');
      }
    } catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Share progress')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Choose what people can see on the shared link.'),
        for (final item in const [
          ('totals', 'Totals only'),
          ('names', 'Names'),
          ('amounts', 'Names and amounts')
        ])
          RadioListTile<String>(
              value: item.$1,
              groupValue: mode,
              title: Text(item.$2),
              onChanged:
                  busy ? null : (value) => setState(() => mode = value!)),
        const SizedBox(height: 16),
        FilledButton(
            onPressed: busy ? null : () => update(),
            child: const Text('Share link')),
        TextButton(
            onPressed: busy ? null : () => update(reset: true),
            child: const Text('Reset link'))
      ]));
}
