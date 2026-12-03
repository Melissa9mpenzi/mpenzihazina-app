import 'package:flutter/material.dart';
import '../core/api.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.api});
  final Api api;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final name = TextEditingController();
  String email = '';
  bool loading = true, saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final result = (await widget.api.dio.get('/me')).data as Map;
      if (!mounted) return;
      setState(() {
        email = result['email'] as String;
        name.text = (result['display_name'] as String?) ?? '';
        loading = false;
        error = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          error = errorText(e);
          loading = false;
        });
      }
    }
  }

  Future<void> save() async {
    setState(() => saving = true);
    try {
      await widget.api.dio.patch('/me', data: {
        'display_name': name.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Your profile has been saved.')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorText(e))));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Your profile')),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(error!),
                    TextButton(
                        onPressed: () {
                          setState(() => loading = true);
                          load();
                        },
                        child: const Text('Try again'))
                  ]))
                : Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: ListView(
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
                            children: [
                              const Text('A little about you',
                                  style: TextStyle(
                                      fontFamily: 'serif',
                                      fontSize: 30,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2)),
                              const SizedBox(height: 8),
                              const Text(
                                  'Add a name to personalize your account.'),
                              const SizedBox(height: 28),
                              TextField(
                                  controller: name,
                                  maxLength: 80,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                      labelText: 'Display name',
                                      prefixIcon: Icon(Icons.person_outline))),
                              const SizedBox(height: 8),
                              InputDecorator(
                                  decoration: const InputDecoration(
                                      labelText: 'Email address',
                                      prefixIcon: Icon(Icons.mail_outline)),
                                  child: Text(email)),
                              const SizedBox(height: 24),
                              FilledButton(
                                  onPressed: saving ? null : save,
                                  child: Text(
                                      saving ? 'Saving...' : 'Save profile')),
                            ]))),
      );
}
