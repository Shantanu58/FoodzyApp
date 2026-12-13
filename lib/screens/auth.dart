import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/logic.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'account.dart';
import 'shell.dart';

void goHome(BuildContext c) => Navigator.of(c).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const MainShell()), (r) => false);
void goLogin(BuildContext c) => Navigator.of(c).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final _page = PageController();
  int i = 0;
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  static const slides = [
    ['Discover great food', 'From local favourites to hidden gems, find something delicious near you.', 0.1, -0.3],
    ['Fast doorstep delivery', 'Hot, fresh meals delivered to your door with live order tracking.', -0.6, 0.4],
    ['Easy & secure payment', 'Pay your way with UPI, cards, wallets or cash on delivery.', 0.6, -0.2],
  ];
  @override
  void dispose() {
    _page.dispose();
    _float.dispose();
    super.dispose();
  }

  void _next() {
    if (i < 2) {
      _page.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    } else {
      push(context, const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Expanded(
            flex: 6,
            child: Stack(children: [
              PageView.builder(
                controller: _page,
                onPageChanged: (v) => setState(() => i = v),
                itemCount: 3,
                itemBuilder: (_, k) => AnimatedBuilder(
                  animation: _float,
                  builder: (_, __) => Transform.translate(offset: Offset(0, -10 * _float.value), child: Padding(padding: const EdgeInsets.fromLTRB(28, 70, 28, 10), child: FoodImage(pos: Alignment(slides[k][2] as double, slides[k][3] as double), radius: 140))),
                ),
              ),
              Positioned(top: 48, right: 20, child: TextButton(onPressed: () => push(context, const LoginScreen()), child: const Text('Skip', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w700)))),
            ]),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 10, 26, 30),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('FOODZY EXPERIENCE', style: TextStyle(color: C.greenDark, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
                const SizedBox(height: 8),
                Text(slides[i][0] as String, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600, letterSpacing: -1)),
                const SizedBox(height: 8),
                Text(slides[i][1] as String, style: TextStyle(color: context.muted, height: 1.5, fontSize: 14)),
                const Spacer(),
                Row(children: [for (var k = 0; k < 3; k++) AnimatedContainer(duration: const Duration(milliseconds: 300), margin: const EdgeInsets.only(right: 6), width: k == i ? 24 : 7, height: 7, decoration: BoxDecoration(color: k == i ? C.green : C.tint2, borderRadius: BorderRadius.circular(5)))]),
                const SizedBox(height: 16),
                GreenButton(i < 2 ? 'Next' : 'Get started', onTap: _next, icon: Icons.arrow_forward_rounded),
              ]),
            ),
          ),
        ]),
      );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final _phone = TextEditingController(text: fmtPhone(read(context).user.phone));
  String? err;
  void _submit() {
    final d = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (d.length != 10 || !RegExp(r'^[6-9]').hasMatch(d)) {
      setState(() => err = 'Enter a valid 10-digit mobile number');
      return;
    }
    final s = read(context);
    s.updateUser(s.user.name, s.user.email, d);
    toast('OTP sent to +91 ${fmtPhone(d)}');
    push(context, const OtpScreen());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [
            HeroHeader(
              leading: Row(children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('f', style: TextStyle(color: C.greenDark, fontSize: 26, fontWeight: FontWeight.w800)))),
                const SizedBox(width: 10),
                const Text('foodzy', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              ]),
              eyebrow: 'WELCOME TO FOODZY',
              title: "India's best food,\nat your fingertips.",
              subtitle: 'Enter your mobile number to continue.',
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 22, 16, 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: context.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: context.line), boxShadow: [BoxShadow(color: const Color(0xFF0A3C23).withOpacity(.08), blurRadius: 28, offset: const Offset(0, 10))]),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  height: 56,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: err != null ? C.red : context.line, width: 1.4)),
                  child: Row(children: [
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: Text('+91', style: TextStyle(fontWeight: FontWeight.w800))),
                    Container(width: 1, height: 26, color: context.line),
                    Expanded(
                      child: TextField(
                        controller: _phone,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                        onChanged: (v) {
                          setState(() => err = null);
                          final f = fmtPhone(v);
                          if (f != v) _phone.value = TextEditingValue(text: f, selection: TextSelection.collapsed(offset: f.length));
                        },
                        onSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(border: InputBorder.none, hintText: '10-digit mobile number', contentPadding: EdgeInsets.symmetric(horizontal: 14)),
                      ),
                    ),
                  ]),
                ),
                ErrText(err),
                const SizedBox(height: 14),
                GreenButton('Continue', onTap: _submit),
                const SizedBox(height: 18),
                Row(children: [Expanded(child: Divider(color: context.line)), Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('or continue with', style: TextStyle(color: context.muted, fontSize: 12))), Expanded(child: Divider(color: context.line))]),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: GreenButton('Google', secondary: true, onTap: () {
                    toast('Signed in with Google');
                    push(context, const LocationScreen());
                  })),
                  const SizedBox(width: 10),
                  Expanded(child: GreenButton('Email', secondary: true, onTap: () {
                    toast('Verification code sent to your email');
                    push(context, const OtpScreen());
                  })),
                ]),
                const SizedBox(height: 16),
                Center(child: Text('By continuing, you agree to our Terms of Service & Privacy Policy.', textAlign: TextAlign.center, style: TextStyle(color: context.muted, fontSize: 11))),
              ]),
            ),
          ]),
        ),
      );
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _ctrls = List.generate(6, (_) => TextEditingController());
  final _nodes = List.generate(6, (_) => FocusNode());
  int secs = 30;
  String? err;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && secs > 0) setState(() => secs--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _ctrls) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get code => _ctrls.map((c) => c.text).join();
  void _verify() {
    if (code.length < 6) {
      setState(() => err = 'Enter the 6-digit code');
      return;
    }
    toast('Number verified');
    push(context, const LocationScreen());
  }

  @override
  Widget build(BuildContext context) {
    final s = watch(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          HeroHeader(leading: RoundIcon(Icons.arrow_back_ios_new_rounded, onTap: () => pop(context)), eyebrow: 'VERIFY YOUR NUMBER', title: 'Enter the OTP', subtitle: "We've sent a 6-digit code to +91 ${fmtPhone(s.user.phone)}"),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 22, 16, 24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: context.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: context.line), boxShadow: [BoxShadow(color: const Color(0xFF0A3C23).withOpacity(.08), blurRadius: 28, offset: const Offset(0, 10))]),
            child: Column(children: [
              Row(children: [
                for (var i = 0; i < 6; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 5 ? 8 : 0),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 350 + i * 70),
                        curve: Curves.easeOutBack,
                        builder: (_, v, w) => Transform.scale(scale: v.clamp(0.0, 1.0).toDouble(), child: w),
                        child: TextField(
                          controller: _ctrls[i],
                          focusNode: _nodes[i],
                          autofocus: i == 0,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.greenMid),
                          decoration: InputDecoration(counterText: '', filled: true, fillColor: context.tintBg, contentPadding: const EdgeInsets.symmetric(vertical: 16), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF9FDCB9), width: 1.4)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.green, width: 2))),
                          onChanged: (v) {
                            setState(() => err = null);
                            if (v.isNotEmpty && i < 5) _nodes[i + 1].requestFocus();
                            if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
                          },
                        ),
                      ),
                    ),
                  ),
              ]),
              ErrText(err),
              TextButton(onPressed: () {
                const demo = '482196';
                for (var i = 0; i < 6; i++) {
                  _ctrls[i].text = demo[i];
                }
                setState(() => err = null);
              }, child: const Text('Use demo code 482196', style: TextStyle(color: C.greenDark, fontWeight: FontWeight.w700))),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: secs > 0 ? Text('Resend code in 00:${secs.toString().padLeft(2, '0')}', style: TextStyle(color: context.muted, fontSize: 13)) : TextButton(onPressed: () { setState(() => secs = 30); toast('A new code has been sent'); }, child: const Text('Resend OTP')),
              ),
              const SizedBox(height: 8),
              GreenButton('Verify & continue', onTap: _verify),
            ]),
          ),
        ]),
      ),
    );
  }
}

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              color: C.tint,
              child: CustomPaint(
                painter: _GridPainter(),
                child: Center(child: TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 1600), curve: Curves.easeOut, builder: (_, v, w) => Container(width: 90 + v * 40, height: 90 + v * 40, decoration: BoxDecoration(shape: BoxShape.circle, color: C.green.withOpacity(.18 * (1 - v) + .08)), child: w), child: Center(child: Container(width: 72, height: 72, decoration: const BoxDecoration(color: C.green, shape: BoxShape.circle), child: const Icon(Icons.location_on, color: Colors.white, size: 36))))),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 30),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('DELIVERY LOCATION', style: TextStyle(color: C.greenDark, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
                const SizedBox(height: 8),
                const Text('Where should we\ndeliver your food?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, height: 1.1, letterSpacing: -1)),
                const SizedBox(height: 10),
                Text('Allow location access to discover restaurants and offers near you.', style: TextStyle(color: context.muted, height: 1.5)),
                const Spacer(),
                GreenButton('Use current location', icon: Icons.my_location, onTap: () {
                  toast('Location set to Indiranagar, Bengaluru');
                  goHome(context);
                }),
                const SizedBox(height: 10),
                GreenButton('Enter address manually', secondary: true, onTap: () => push(context, const AddAddressScreen(afterSave: goHome))),
              ]),
            ),
          ),
        ]),
      );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = C.tint2..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 36) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (double y = 0; y < s.height; y += 36) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
    final r = Paint()..color = Colors.white..strokeWidth = 12;
    c.drawLine(Offset(0, s.height * .6), Offset(s.width, s.height * .35), r);
    c.drawLine(Offset(s.width * .3, 0), Offset(s.width * .5, s.height), r);
  }

  @override
  bool shouldRepaint(_) => false;
}
