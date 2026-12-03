import 'package:flutter/material.dart';

import 'core/api.dart';
import 'core/brand.dart';
import 'core/theme.dart';
import 'screens/event_detail.dart';
import 'screens/profile_page.dart';
import 'widgets/goal_progress.dart';

void main() => runApp(const MpenziHazinaApp());

class MpenziHazinaApp extends StatefulWidget {
  const MpenziHazinaApp({super.key});
  @override
  State<MpenziHazinaApp> createState() => _MpenziHazinaAppState();
}

class _MpenziHazinaAppState extends State<MpenziHazinaApp> {
  final api = Api();
  bool ready = false;
  bool loggedIn = false;
  @override
  void initState() {
    super.initState();
    api.hasToken().then((value) {
      if (mounted) {
        setState(() {
          ready = true;
          loggedIn = value;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'mpenziHazina',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: !ready
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : loggedIn
                ? EventsPage(
                    api: api, logout: () => setState(() => loggedIn = false))
                : LoginPage(
                    api: api, complete: () => setState(() => loggedIn = true)),
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({required this.api, required this.complete, super.key});
  final Api api;
  final VoidCallback complete;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final code = TextEditingController();
  bool sent = false;
  bool busy = false;
  @override
  void dispose() {
    email.dispose();
    code.dispose();
    super.dispose();
  }

  Future<void> resend() async {
    setState(() => busy = true);
    try {
      await widget.api.requestCode(email.text.trim());
      if (mounted) showMessage('A new code has been sent.');
    } catch (error) {
      if (mounted) showMessage(errorText(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit() async {
    if (!email.text.contains('@')) {
      return showMessage('Enter a valid email address.');
    }
    if (sent && !RegExp(r'^\d{6}$').hasMatch(code.text.trim())) {
      return showMessage('Enter your 6-digit code.');
    }
    setState(() => busy = true);
    try {
      if (!sent) {
        await widget.api.requestCode(email.text.trim());
        if (mounted) setState(() => sent = true);
      } else {
        await widget.api.verifyCode(
          email.text.trim(),
          code.text.trim(),
        );
        if (mounted) widget.complete();
      }
    } catch (error) {
      if (mounted) showMessage(errorText(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void showMessage(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Widget _loginContent() => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Image.asset(
                'assets/brand/logo-full-transparent.png',
                width: 220,
                height: 96,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 36),
            Text(
              sent ? 'Check your inbox' : 'Sign in or get started',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontFamily: 'serif',
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              sent
                  ? 'We sent a code to ${email.text.trim()}. It expires in 10 minutes.'
                  : 'Use your email to receive a secure code. First-time sign-in creates your account.',
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 28),
            if (!sent)
              TextField(
                key: const ValueKey('sign-in-email'),
                controller: email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              )
            else
              TextField(
                key: const ValueKey('sign-in-code'),
                controller: code,
                maxLength: 6,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  labelText: '6-digit code',
                  hintText: '000000',
                  counterText: '',
                  prefixIcon: Icon(Icons.password_outlined),
                ),
              ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: busy ? null : submit,
              child: Text(
                busy
                    ? 'Please wait...'
                    : sent
                        ? 'Verify and continue'
                        : 'Send sign-in code',
              ),
            ),
            if (sent)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: busy ? null : resend,
                    child: const Text('Resend code'),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setState(() {
                              sent = false;
                              code.clear();
                            }),
                    child: const Text('Change email'),
                  ),
                ],
              )
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 32,
              ),
              child: _loginContent(),
            ),
          ),
        ),
      );
}

class EventsPage extends StatefulWidget {
  const EventsPage({required this.api, required this.logout, super.key});
  final Api api;
  final VoidCallback logout;
  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  late Future<List<Map<String, dynamic>>> future;
  @override
  void initState() {
    super.initState();
    future = widget.api.events();
  }

  void reload() {
    setState(() {
      future = widget.api.events();
    });
  }

  Widget _welcomeCard({required bool compact}) {
    final artwork = Container(
      width: compact ? 76 : 124,
      height: compact ? 76 : 124,
      padding: EdgeInsets.all(compact ? 11 : 18),
      decoration: const BoxDecoration(
        color: Brand.cream,
        shape: BoxShape.circle,
      ),
      child: Image.asset('assets/brand/icon-transparent-768.png'),
    );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR COMMUNITY, TOGETHER',
          style: TextStyle(
            color: Brand.olive,
            letterSpacing: 1.2,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Every gift has a place.',
          style: TextStyle(
            color: Brand.olive,
            fontFamily: 'serif',
            fontSize: compact ? 25 : 31,
            height: 1.12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Keep pledges and contributions in view, with care.',
          style: TextStyle(color: Brand.olive, height: 1.4),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(compact ? 20 : 28),
      decoration: BoxDecoration(
        color: Brand.linen,
        borderRadius: BorderRadius.circular(24),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(alignment: Alignment.centerRight, child: artwork),
                const SizedBox(height: 12),
                copy,
              ],
            )
          : Row(
              children: [
                Expanded(child: copy),
                const SizedBox(width: 24),
                artwork,
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Image.asset('assets/brand/logo-full-transparent.png',
              height: 54, fit: BoxFit.contain, semanticLabel: 'mpenziHazina'),
          actions: [
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => SettingsPage(
                          api: widget.api, logout: widget.logout))),
            ),
            IconButton(
              tooltip: 'Log out',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                String? logoutError;
                try {
                  await widget.api.logout();
                } catch (error) {
                  logoutError = errorText(error);
                }
                if (!mounted || !messenger.mounted) return;
                widget.logout();
                if (logoutError != null) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        'Signed out on this device. The server session may still be active: $logoutError',
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text(errorText(snapshot.error!)));
            }
            final items = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                LayoutBuilder(
                  builder: (context, constraints) =>
                      _welcomeCard(compact: constraints.maxWidth < 520),
                ),
                const SizedBox(height: 28),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Your events',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w700)),
                      Text(
                          '${items.length} ${items.length == 1 ? 'event' : 'events'}',
                          style: const TextStyle(fontSize: 13))
                    ]),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        Container(
                          width: 108,
                          height: 108,
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Brand.linen,
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                              'assets/brand/icon-transparent-768.png'),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'No events yet',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                            'Create your first event to start keeping track.',
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                for (final event in items)
                  InkWell(
                    onTap: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => EventDetail(
                                  api: widget.api, id: event['id'] as int)));
                      if (mounted) reload();
                    },
                    child: EventCard(event: event),
                  ),
                FilledButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NewEventPage(api: widget.api),
                      ),
                    );
                    reload();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('New event'),
                ),
              ],
            );
          },
        ),
      );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.api, required this.logout});
  final Api api;
  final VoidCallback logout;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Future<dynamic> profile;
  @override
  void initState() {
    super.initState();
    profile = widget.api.dio.get('/me');
  }

  Future<void> deleteAccount() async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Delete account?'),
                content: const Text(
                    'This permanently removes your events and contribution records.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Continue'))
                ]));
    if (confirm != true || !mounted) return;
    final finalConfirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Confirm deletion'),
                content:
                    const Text('This cannot be undone. Delete your account?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete account'))
                ]));
    if (finalConfirm != true) return;
    try {
      await widget.api.deleteAccount();
      await widget.api.clearToken();
      if (mounted) {
        Navigator.pop(context);
        widget.logout();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorText(error))));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
            child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: const CircleAvatar(
                    backgroundColor: Brand.eucalyptus,
                    child: Icon(Icons.person_outline, color: Brand.olive)),
                title: const Text('Your profile',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Add your name'),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () async {
                  final changed = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ProfilePage(api: widget.api)));
                  if (changed == true && mounted) {
                    setState(() {
                      profile = widget.api.dio.get('/me');
                    });
                  }
                })),
        FutureBuilder<dynamic>(
            future: profile,
            builder: (context, snapshot) => ListTile(
                title: const Text('Account'),
                subtitle: Text(snapshot.hasData
                    ? '${snapshot.data.data['email']}'
                    : snapshot.hasError
                        ? errorText(snapshot.error!)
                        : 'Loading...'))),
        const Card(
            child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                    'mpenziHazina records contributions. It does not hold or process money.'))),
        const SizedBox(height: 16),
        TextButton(
            onPressed: deleteAccount, child: const Text('Delete account'))
      ]));
}

class EventCard extends StatelessWidget {
  const EventCard({required this.event, super.key});
  final Map<String, dynamic> event;
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event['title'] as String,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text((event['type'] as String).toUpperCase(),
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2)),
            const SizedBox(height: 12),
            GoalProgress(
              collected: event['collected'] as num,
              target: event['target_amount'] as num,
              percent: (event['goal_percent'] as num).round(),
            ),
            const SizedBox(height: 8),
            Text(
              '${ugx(event['pledged'] as num)} pledged • ${event['contributors']} contributors',
            ),
          ],
        ),
      ),
    );
  }
}

class NewEventPage extends StatefulWidget {
  const NewEventPage({required this.api, super.key});
  final Api api;
  @override
  State<NewEventPage> createState() => _NewEventPageState();
}

class _NewEventPageState extends State<NewEventPage> {
  final title = TextEditingController();
  final target = TextEditingController();
  String type = 'fundraiser';
  bool busy = false;
  Future<void> save() async {
    if (title.text.trim().length < 2) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter an event name.')));
      return;
    }
    setState(() => busy = true);
    try {
      await widget.api.createEvent({
        'title': title.text.trim(),
        'type': type,
        'target_amount': parseAmount(target.text),
      });
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorText(error))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('New event')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: title,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Event name'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Event type'),
              items: const [
                DropdownMenuItem(value: 'wedding', child: Text('Wedding')),
                DropdownMenuItem(value: 'funeral', child: Text('Funeral')),
                DropdownMenuItem(
                    value: 'fundraiser', child: Text('Fundraiser')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (value) => setState(() => type = value!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: target,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Target amount (UGX)'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: busy ? null : save,
              child: Text(busy ? 'Creating...' : 'Create event'),
            ),
          ],
        ),
      );
}
