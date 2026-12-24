import 'package:flutter/material.dart';
import '../../app/config/categories.dart';
import '../../app/config/constants.dart';
import '../../app/data/islamabad_areas.dart';
import '../../services/auth_service.dart';
import '../../shared/models/provider_model.dart';
import '../../shared/models/user_model.dart';
import '../../shared/widgets/ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _business = TextEditingController();

  bool _register = false;
  bool _obscure = true;
  bool _loading = false;
  UserRole _role = UserRole.customer;
  String _area = islamabadAreas.first.name;
  final Set<String> _cats = {};
  bool _open24 = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _business]) {
      c.dispose();
    }
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_register && _role == UserRole.provider && _cats.isEmpty) {
      _toast('Select at least one service you offer.');
      return;
    }
    setState(() => _loading = true);
    try {
      if (_register) {
        final area = islamabadAreas.firstWhere((a) => a.name == _area);
        await _auth.register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          phone: _phone.text,
          role: _role,
          buildProfile: (uid) => ProviderModel(
            userId: uid,
            businessName: _business.text.trim(),
            categories: _cats.toList(),
            latitude: area.lat,
            longitude: area.lng,
            address: '${area.name}, Islamabad',
            area: area.name,
            phone: _phone.text.trim(),
            openFrom: _open24 ? 0 : 9,
            openTo: _open24 ? 24 : 21,
            isVerified: false, // an admin approves providers
          ),
        );
      } else {
        await _auth.signIn(_email.text, _password.text);
      }
      // AuthGate reacts to the auth state change - nothing to navigate here.
    } catch (e) {
      if (mounted) _toast(AuthService.friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _toast('Enter your email above first, then tap "Forgot password".');
      return;
    }
    try {
      await _auth.resetPassword(email);
      _toast('Password reset link sent to $email');
    } catch (e) {
      _toast(AuthService.friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // red aurora glow
          Positioned(
            top: -140,
            left: -80,
            right: -80,
            child: Container(
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.red.withValues(alpha: 0.55), Colors.transparent],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeSlideIn(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: AppColors.gradient,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(Icons.car_repair_rounded, color: Colors.white, size: 28),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                AppConfig.appName,
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 36),
                        FadeSlideIn(
                          delayMs: 80,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Column(
                              key: ValueKey(_register),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _register ? 'Create your\naccount' : 'Welcome\nback',
                                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1.1),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _register
                                      ? 'Book trusted workshops and get help on the road, anywhere in Islamabad.'
                                      : 'Sign in to book services and get roadside help fast.',
                                  style: const TextStyle(color: AppColors.textDim, height: 1.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_register) ...[
                                _roleSelector(),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _name,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    hintText: 'Full name',
                                    prefixIcon: Icon(Icons.person_outline_rounded),
                                  ),
                                  validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your name' : null,
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _phone,
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(
                                    hintText: 'Mobile number (03xx xxxxxxx)',
                                    prefixIcon: Icon(Icons.phone_outlined),
                                  ),
                                  validator: (v) =>
                                      (v == null || v.replaceAll(RegExp(r'\D'), '').length < 10) ? 'Enter a valid number' : null,
                                ),
                                const SizedBox(height: 14),
                              ],
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                decoration: const InputDecoration(
                                  hintText: 'Email address',
                                  prefixIcon: Icon(Icons.mail_outline_rounded),
                                ),
                                validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
                                    ? null
                                    : 'Enter a valid email',
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _password,
                                obscureText: _obscure,
                                autofillHints: const [AutofillHints.password],
                                decoration: InputDecoration(
                                  hintText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                    onPressed: () => setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: (v) => (v == null || v.length < 6) ? 'At least 6 characters' : null,
                              ),
                              if (_register && _role == UserRole.provider) ..._providerFields(),
                            ],
                          ),
                        ),
                        if (!_register)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _forgot,
                              child: const Text('Forgot password?', style: TextStyle(color: AppColors.redLight)),
                            ),
                          )
                        else
                          const SizedBox(height: 12),
                        const SizedBox(height: 6),
                        GradientButton(
                          label: _register ? 'Create account' : 'Sign in',
                          loading: _loading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: TextButton(
                            onPressed: () => setState(() => _register = !_register),
                            child: Text.rich(
                              TextSpan(
                                text: _register ? 'Already have an account?  ' : 'New to PitStop PK?  ',
                                style: const TextStyle(color: AppColors.textDim),
                                children: [
                                  TextSpan(
                                    text: _register ? 'Sign in' : 'Create account',
                                    style: const TextStyle(color: AppColors.redLight, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleSelector() {
    Widget tab(String label, IconData icon, UserRole r) {
      final sel = _role == r;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _role = r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              gradient: sel ? AppColors.gradient : null,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: sel ? Colors.white : AppColors.textDim),
                const SizedBox(width: 8),
                Text(label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: sel ? Colors.white : AppColors.textDim,
                    )),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        tab('Car owner', Icons.directions_car_rounded, UserRole.customer),
        tab('Workshop', Icons.build_rounded, UserRole.provider),
      ]),
    );
  }

  List<Widget> _providerFields() => [
        const SizedBox(height: 14),
        TextFormField(
          controller: _business,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Workshop / business name',
            prefixIcon: Icon(Icons.storefront_outlined),
          ),
          validator: (v) => (_role == UserRole.provider && (v == null || v.trim().length < 3)) ? 'Enter business name' : null,
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: _area,
          isExpanded: true,
          dropdownColor: AppColors.cardHi,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.location_on_outlined)),
          items: islamabadAreas.map((a) => DropdownMenuItem(value: a.name, child: Text(a.name))).toList(),
          onChanged: (v) => setState(() => _area = v ?? _area),
        ),
        const SizedBox(height: 14),
        const Text('Services you offer', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: serviceCategories.map((c) {
            final sel = _cats.contains(c.id);
            return FilterChip(
              label: Text(c.name),
              selected: sel,
              showCheckmark: false,
              selectedColor: AppColors.red,
              backgroundColor: AppColors.card,
              labelStyle: TextStyle(color: sel ? Colors.white : AppColors.textDim, fontSize: 12),
              side: BorderSide(color: sel ? AppColors.red : AppColors.border),
              onSelected: (v) => setState(() => v ? _cats.add(c.id) : _cats.remove(c.id)),
            );
          }).toList(),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _open24,
          activeThumbColor: AppColors.red,
          title: const Text('Open 24/7 (emergency capable)', style: TextStyle(fontSize: 14)),
          onChanged: (v) => setState(() => _open24 = v),
        ),
        const Text(
          'New workshops are reviewed and verified by PitStop PK before appearing to customers.',
          style: TextStyle(color: AppColors.textDim, fontSize: 12, height: 1.4),
        ),
      ];
}
