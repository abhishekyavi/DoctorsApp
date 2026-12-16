import 'package:material_ui/material_ui.dart';

import '../data/demo_data.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/avatars.dart';
import '../widgets/fade_slide_route.dart';
import 'home_shell.dart';
import 'splash_screen.dart';

/// PIN sign-in. Any 4 digits work: this is a demo.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  static const _length = 4;
  String _pin = '';
  bool _loading = false;

  void _press(String digit) {
    if (_loading || _pin.length >= _length) return;
    setState(() => _pin += digit);
    if (_pin.length == _length) {
      _signIn();
    }
  }

  void _backspace() {
    if (_loading || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  void _useDemoPin() {
    if (_loading) return;
    setState(() => _pin = demoPin);
    _signIn();
  }

  Future<void> _signIn() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeSlideRoute(const HomeShell()));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: GradientHeader(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Row(
                          children: [
                            AppLogo(size: 40),
                            SizedBox(width: 12),
                            Text(
                              appName,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        InitialsAvatar(
                          initials: dentist.initials,
                          color: AppColors.primary,
                          size: 76,
                          ring: true,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Welcome back,',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        Text(
                          dentist.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dentist.credentials,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 12),
                child: Column(
                  children: [
                    Text(
                      _loading ? 'Signing you in…' : 'Enter your 4-digit PIN',
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      label: '${_pin.length} of $_length digits entered',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: i < _pin.length
                                    ? AppColors.brandGradient
                                    : null,
                                border: i < _pin.length
                                    ? null
                                    : Border.all(
                                        color: palette.border, width: 2),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _loading
                          ? const Center(
                              child: SizedBox.square(
                                dimension: 36,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                ),
                              ),
                            )
                          : _Keypad(onDigit: _press, onBackspace: _backspace),
                    ),
                    TextButton.icon(
                      onPressed: _loading ? null : _useDemoPin,
                      icon: const Icon(Icons.bolt_rounded, size: 18),
                      label: const Text('Use demo PIN'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '<'];
    return LayoutBuilder(
      builder: (context, box) {
        final keyHeight = ((box.maxHeight - 3 * 8) / 4).clamp(36.0, 60.0);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var row = 0; row < 4; row++)
              Padding(
                padding: EdgeInsets.only(top: row == 0 ? 0 : 8),
                child: Row(
                  children: [
                    for (var col = 0; col < 3; col++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: _Key(
                            label: keys[row * 3 + col],
                            height: keyHeight,
                            onTap: switch (keys[row * 3 + col]) {
                              '' => null,
                              '<' => onBackspace,
                              final digit => () => onDigit(digit),
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.height, this.onTap});

  final String label;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return SizedBox(height: height);
    final palette = context.palette;
    return Material(
      color: label == '<' ? Colors.transparent : palette.muted,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Center(
            child: label == '<'
                ? Icon(
                    Icons.backspace_outlined,
                    color: palette.textSecondary,
                    semanticLabel: 'Delete',
                  )
                : Text(
                    label,
                    style: context.text.titleLarge?.copyWith(fontSize: 22),
                  ),
          ),
        ),
      ),
    );
  }
}
