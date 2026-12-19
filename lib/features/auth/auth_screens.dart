import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/validators.dart';
import '../../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController(), _email = TextEditingController();
  final _pw = TextEditingController(), _pw2 = TextEditingController();
  bool _register = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _pw, _pw2]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = _register
        ? await auth.register(_name.text, _email.text, _pw.text)
        : await auth.login(_email.text, _pw.text);
    if (!ok && mounted && auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _key,
              child: Column(children: [
                Icon(Icons.school, size: 72, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 8),
                Text('EduTrack', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 24),
                if (_register) ...[
                  TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) => Validators.required(v, 'Name')),
                  const SizedBox(height: 12),
                ],
                TextFormField(controller: _email, keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'), validator: Validators.email),
                const SizedBox(height: 12),
                TextFormField(controller: _pw, obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'), validator: Validators.password),
                if (_register) ...[
                  const SizedBox(height: 12),
                  TextFormField(controller: _pw2, obscureText: true,
                      decoration: const InputDecoration(labelText: 'Confirm password'),
                      validator: (v) => Validators.confirmPassword(v, _pw.text)),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: auth.busy ? null : _submit,
                    child: auth.busy
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(_register ? 'Create account' : 'Log in'),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _register = !_register),
                  child: Text(_register ? 'Have an account? Log in' : 'New here? Register'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
