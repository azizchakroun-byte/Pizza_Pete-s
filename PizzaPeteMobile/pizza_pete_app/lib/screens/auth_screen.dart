import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../pizza_pete_theme.dart';
import '../services/pizza_api_service.dart';
import '../utils/app_locale.dart';
import 'package:video_player/video_player.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback onAuthenticated;
  const AuthScreen({super.key, required this.onAuthenticated});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = PizzaApiService();
  late final VideoPlayerController _videoController;
  bool _videoReady = false;
  bool _isLogin = true, _isLoading = false;
  String? _errorMessage;
  final _fullNameCtrl = TextEditingController(), _emailCtrl = TextEditingController(), _passwordCtrl = TextEditingController(), _phoneCtrl = TextEditingController(), _addressCtrl = TextEditingController();
  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset('assets/videos/fire-background.mp4');
    _startBackgroundVideo();
  }

  Future<void> _startBackgroundVideo() async {
    try {
      await _videoController.initialize();
      await _videoController.setLooping(true);
      await _videoController.setVolume(0);
      if (mounted) setState(() => _videoReady = true);
      await _videoController.play();
    } catch (_) {
      // Keep the static poster visible if the network video cannot load.
    }
  }

  @override
  void dispose() { _videoController.dispose(); _fullNameCtrl.dispose(); _emailCtrl.dispose(); _passwordCtrl.dispose(); _phoneCtrl.dispose(); _addressCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      if (_isLogin) { await _api.login(_emailCtrl.text, _passwordCtrl.text); }
      else { await _api.signup(fullName: _fullNameCtrl.text, email: _emailCtrl.text, password: _passwordCtrl.text, phone: _phoneCtrl.text.isEmpty ? null : _phoneCtrl.text, address: _addressCtrl.text.isEmpty ? null : _addressCtrl.text); }
      if (mounted) widget.onAuthenticated();
    } on DioException catch (e) {
      final data = e.response?.data;
      setState(() => _errorMessage = data is Map ? (data['message'] ?? data['error'] ?? 'Could not connect to Pizza Pete’s.').toString() : 'Connection failed. Check that the Pizza Pete server is running.');
    } catch (_) { setState(() => _errorMessage = 'Something went wrong. Please try again.'); }
    finally { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(textDirection: PizzaPeteLocale.current == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: Scaffold(
      backgroundColor: PizzaPeteTheme.cream,
      body: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(top: 8, left: 8, child: SafeArea(child: IconButton(tooltip: PizzaPeteTheme.isDark ? 'Switch to light theme' : 'Switch to dark theme', onPressed: PizzaPeteTheme.toggle, icon: Icon(PizzaPeteTheme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, color: PizzaPeteTheme.ink)))),
          Positioned(top: 8, right: 8, child: SafeArea(child: PopupMenuButton<String>(tooltip: 'Language', icon: Icon(Icons.language, color: PizzaPeteTheme.ink), onSelected: (value) { PizzaPeteLocale.setLanguage(value); setState(() {}); }, itemBuilder: (_) => const [PopupMenuItem(value: 'en', child: Text('English')), PopupMenuItem(value: 'fr', child: Text('Français')), PopupMenuItem(value: 'ar', child: Text('العربية'))]))),
          Positioned.fill(
            child: _videoReady
                ? ClipRect(child: FittedBox(
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: _videoController.value.size.width,
                      height: _videoController.value.size.height,
                      child: VideoPlayer(_videoController),
                    ),
                  ))
                : Image.asset(
                    'assets/images/pizza_hero_poster.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        ColoredBox(color: PizzaPeteTheme.cream),
                  ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: PizzaPeteTheme.isDark
                      ? const [Color(0xD917110E), Color(0xB917110E)]
                      : const [Color(0xD9FFF8ED), Color(0xBFFFF8ED)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth > 850;
                final form = ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Card(
                    color: PizzaPeteTheme.isDark ? const Color(0xED211812) : const Color(0xF5FFFDF8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: Colors.white.withValues(alpha: .16)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Pizza Pete's", textAlign: TextAlign.center,
                                style: TextStyle(color: PizzaPeteTheme.tomato, fontFamily: 'Georgia', fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.2)),
                            const SizedBox(height: 25),
                            Text(PizzaPeteLocale.text(_isLogin ? 'Welcome back' : 'Join the family'),
                                style: TextStyle(color: PizzaPeteTheme.ink, fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'Georgia')),
                            const SizedBox(height: 6),
                            Text(PizzaPeteLocale.text(_isLogin ? 'Sign in for a taste of Italy.' : 'Create your account and order your favourites.'),
                                style: TextStyle(color: PizzaPeteTheme.muted)),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 16),
                              Text(_errorMessage!, style: TextStyle(color: PizzaPeteTheme.tomato)),
                            ],
                            const SizedBox(height: 20),
                            if (!_isLogin) ...[
                              _field(_fullNameCtrl, 'Full name', Icons.person_outline,
                                  validator: (v) => v == null || v.trim().isEmpty ? 'Enter your name' : null),
                              const SizedBox(height: 12),
                            ],
                            _field(_emailCtrl, 'Email address', Icons.email_outlined,
                                keyboard: TextInputType.emailAddress,
                                validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null),
                            const SizedBox(height: 12),
                            _field(_passwordCtrl, 'Password', Icons.lock_outline,
                                obscure: true,
                                validator: (v) => v == null || v.length < 4 ? 'Password is too short' : null),
                            if (!_isLogin) ...[
                              const SizedBox(height: 12),
                              _field(_phoneCtrl, 'Phone (optional)', Icons.phone_outlined, keyboard: TextInputType.phone),
                              const SizedBox(height: 12),
                              _field(_addressCtrl, 'Delivery address (optional)', Icons.location_on_outlined),
                            ],
                            const SizedBox(height: 22),
                            SizedBox(
                              height: 52,
                              child: FilledButton(
                                onPressed: _isLoading ? null : _submit,
                                child: _isLoading
                                    ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                    : Text(_isLogin ? PizzaPeteLocale.text('Sign in').toUpperCase() : PizzaPeteLocale.text('Create account').toUpperCase()),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _isLoading ? null : () => setState(() { _isLogin = !_isLogin; _errorMessage = null; }),
                              child: Text(_isLogin ? 'New here? Create an account' : 'Already a member? Sign in',
                                  style: TextStyle(color: PizzaPeteTheme.tomato)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
                final intro = Column(
                  crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_isLogin ? 'GOOD FOOD.\nGREAT MOMENTS.' : 'MADE WITH PASSION.\nSERVED WITH LOVE.',
                        textAlign: wide ? TextAlign.left : TextAlign.center,
                        style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold, color: PizzaPeteTheme.isDark ? Colors.white : PizzaPeteTheme.ink, height: 1.05, fontSize: wide ? 52 : 30)),
                    const SizedBox(height: 16),
                    Text('Every great moment starts with a delicious pizza.',
                        style: TextStyle(color: PizzaPeteTheme.isDark ? const Color(0xFFEADCCD) : PizzaPeteTheme.muted, fontSize: 15)),
                  ],
                );
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => Navigator.maybePop(context),
                              icon: Icon(Icons.arrow_back, color: PizzaPeteTheme.ink),
                              label: Text(PizzaPeteLocale.text('Menu'), style: TextStyle(color: PizzaPeteTheme.ink)),
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (wide)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Padding(padding: const EdgeInsets.only(right: 48), child: intro)),
                                form,
                              ],
                            )
                          else
                            Column(children: [intro, const SizedBox(height: 25), form]),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ));
  }

  Widget _field(TextEditingController controller, String label, IconData icon, {TextInputType? keyboard, bool obscure = false, String? Function(String?)? validator}) => TextFormField(controller: controller, keyboardType: keyboard, obscureText: obscure, validator: validator, style: TextStyle(color: PizzaPeteTheme.ink), decoration: InputDecoration(labelText: PizzaPeteLocale.text(label), labelStyle: TextStyle(color: PizzaPeteTheme.muted), prefixIcon: Icon(icon, color: PizzaPeteTheme.tomato), filled: true, fillColor: PizzaPeteTheme.isDark ? Colors.white.withValues(alpha: .07) : Colors.white.withValues(alpha: .85), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: PizzaPeteTheme.border)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: PizzaPeteTheme.tomato, width: 1.5)), errorStyle: TextStyle(color: PizzaPeteTheme.tomato)));
}
