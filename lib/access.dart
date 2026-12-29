import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'planner.dart';

class Access extends StatefulWidget {
  const Access({super.key});
  @override
  State<Access> createState() => _AccessState();
}

class _AccessState extends State<Access> {
  final name = TextEditingController(),
      password = TextEditingController(),
      email = TextEditingController();
  bool register = false,
      busy = false,
      local = true,
      hidden = true,
      editing = false;
  String message = '', account = '';
  List<String>? profile;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted &&
          name.text.isEmpty &&
          !p.getKeys().any((key) => key.startsWith('login:')))
        setState(() => register = true);
    });
  }

  @override
  void dispose() {
    name.dispose();
    password.dispose();
    email.dispose();
    super.dispose();
  }

  Future<String> derive(String secret, String salt) async {
    final key =
        await Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 120000, bits: 256)
            .deriveKeyFromPassword(password: secret, nonce: base64Decode(salt));
    return base64Encode(await key.extractBytes());
  }

  Future<void> submit() async {
    if (busy) return;
    final id = name.text.trim().toLowerCase(), pw = password.text;
    setState(() {
      busy = true;
      message = '';
    });
    try {
      if (!RegExp(r'^[a-z0-9_]{3,24}$').hasMatch(id))
        throw 'Use 3–24 letters, digits or underscores.';
      if (pw.length < 8 || pw.length > 128)
        throw 'Password must have 8–128 characters.';
      final prefs = await SharedPreferences.getInstance();
      String uid = 'device:$id';
      if (local) {
        final stored = prefs.getString('login:$id');
        if (register) {
          if (stored != null) throw 'Username taken. Sign in instead.';
          final random = Random.secure();
          final salt =
              base64Encode(List.generate(16, (_) => random.nextInt(256)));
          final digest = await derive(pw, salt);
          if (!await prefs.setString('login:$id', '$salt:$digest'))
            throw 'Registration failed.';
        } else {
          if (stored == null) throw 'Incorrect username or password.';
          final parts = stored.split(':');
          if (Mac(base64Decode(parts.last)) !=
              Mac(base64Decode(await derive(pw, parts.first))))
            throw 'Incorrect username or password.';
        }
      } else {
        final auth = Supabase.instance.client.auth;
        final address = email.text.trim().toLowerCase();
        if (register) {
          if (!address.contains('@'))
            throw 'Enter your email for verification.';
          await auth.signUp(
              email: address,
              password: pw,
              data: {'full_name': id}).timeout(const Duration(seconds: 12));
          await prefs.setString('alias:$id', address);
          if (auth.currentSession != null)
            await auth.signOut(scope: SignOutScope.local);
        } else {
          final login = prefs.getString('alias:$id') ?? address;
          if (!login.contains('@'))
            throw 'On a new device enter the email used to register.';
          final response = await auth
              .signInWithPassword(email: login, password: pw)
              .timeout(const Duration(seconds: 12));
          if (response.user?.userMetadata?['full_name']
                  ?.toString()
                  .toLowerCase() !=
              id) {
            await auth.signOut(scope: SignOutScope.local);
            throw 'Username does not match this account.';
          }
          uid = 'cloud:${response.user!.id}';
          await prefs.setString('alias:$id', login);
        }
      }
      if (!mounted) return;
      password.clear();
      if (register) {
        register = false;
        message = local
            ? 'Registered. Sign in now.'
            : 'Check your email for confirmation, then sign in.';
      } else {
        final raw = prefs.getString('plan:$uid');
        profile = raw == null ? null : List<String>.from(jsonDecode(raw));
        account = uid;
      }
    } catch (e) {
      message = e is String
          ? e
          : e is AuthException
              ? e.message
              : 'Service unavailable. Check the connection or try device mode.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void logout() async {
    if (!local)
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
    if (mounted)
      setState(() {
        profile = null;
        account = '';
        name.clear();
        email.clear();
        message = '';
        editing = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    if (account.isNotEmpty) {
      if (profile == null || editing)
        return PopScope(
            canPop: false,
            onPopInvokedWithResult: (popped, _) {
              if (!popped) {
                if (profile == null) {
                  logout();
                } else {
                  setState(() => editing = false);
                }
              }
            },
            child: Assessment((v) async {
              final prefs = await SharedPreferences.getInstance();
              final uid = account;
              if (uid.isEmpty ||
                  !await prefs.setString('plan:$uid', jsonEncode(v)))
                throw 'Save failed';
              if (mounted && account == uid)
                setState(() {
                  profile = v;
                  editing = false;
                });
            }, initial: profile));
      return PlanView(
          profile!, () => setState(() => editing = true), logout, !local);
    }
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 450),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Icon(Icons.trending_up_rounded,
                                  size: 54, color: Colors.teal),
                              const Text('Capital Guide',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 29,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 20),
                              Text(register ? 'Create account' : 'Welcome back',
                                  style: const TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 12),
                              if (const bool.fromEnvironment('ENABLE_CLOUD'))
                                SegmentedButton<bool>(
                                    segments: const [
                                      ButtonSegment(
                                          value: false, label: Text('Cloud')),
                                      ButtonSegment(
                                          value: true,
                                          label: Text('This device'))
                                    ],
                                    selected: {
                                      local
                                    },
                                    onSelectionChanged: busy
                                        ? null
                                        : (v) => setState(() {
                                              local = v.first;
                                              password.clear();
                                              message = '';
                                            })),
                              const SizedBox(height: 10),
                              Text(local
                                  ? 'Local demo • Data stays on this device.'
                                  : 'Supabase account • Financial profile saved on this device.'),
                              const SizedBox(height: 14),
                              TextField(
                                  controller: name,
                                  enabled: !busy,
                                  decoration: const InputDecoration(
                                      labelText: 'Username',
                                      border: OutlineInputBorder())),
                              if (!local &&
                                  (register ||
                                      message.startsWith('On a new device')))
                                Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: TextField(
                                        controller: email,
                                        enabled: !busy,
                                        decoration: const InputDecoration(
                                            labelText: 'Email',
                                            border: OutlineInputBorder()))),
                              const SizedBox(height: 14),
                              TextField(
                                  controller: password,
                                  enabled: !busy,
                                  obscureText: hidden,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  decoration: InputDecoration(
                                      labelText: 'Password',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                          icon: Icon(hidden
                                              ? Icons.visibility
                                              : Icons.visibility_off),
                                          onPressed: () => setState(
                                              () => hidden = !hidden)))),
                              if (message.isNotEmpty)
                                Text(message,
                                    style: TextStyle(
                                        color: message.startsWith('Registered')
                                            ? Colors.teal
                                            : Colors.deepOrange)),
                              const SizedBox(height: 14),
                              FilledButton(
                                  onPressed: busy ? null : submit,
                                  child: Text(busy
                                      ? 'Please wait…'
                                      : register
                                          ? 'Register'
                                          : 'Sign in')),
                              TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => setState(() {
                                            register = !register;
                                            password.clear();
                                            message = '';
                                          }),
                                  child: Text(register
                                      ? 'Already registered? Sign in'
                                      : 'First time? Register')),
                            ]))))));
  }
}
