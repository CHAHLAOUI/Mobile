import 'dart:async';
import 'package:djaj/view_models/signup_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:djaj/generated/l10n.dart'; // Add this for S class

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SignupViewModel()..setContext(context),
      child: const SignupScreenBody(),
    );
  }
}

class SignupScreenBody extends StatelessWidget {
  const SignupScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<SignupViewModel>(context);
    final s = S.of(context); // Get localization instance

    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(s.quitAppTitle),
            content: Text(s.quitAppContent),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(s.no),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(s.yes),
              ),
            ],
          ),
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black, size: 26),
                      onPressed: () async {
                        final shouldPop = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(s.quitAppTitle),
                            content: Text(s.quitAppContent),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: Text(s.no),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(true),
                                child: Text(s.yes),
                              ),
                            ],
                          ),
                        );
                        if (shouldPop == true) Navigator.of(context).pop();
                      },
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          s.welcome,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, letterSpacing: 1.2),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.waving_hand, color: Color(0xFFB32F2F), size: 22),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      width: 35,
                      height: 35,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 25,
                        height: 25,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Typewriter effect text
                AnimatedJoinText(),

                const SizedBox(height: 24),

                Center(
                  child: Image.asset(
                    'assets/images/chicken.png',
                    height: 180,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 40),

                Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          s.enterPhone,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.phone_android, color: Color(0xFFB32F2F), size: 20),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          s.smsInfo,
                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.sms, color: Colors.grey[600], size: 16),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CountryCodePicker(
                        onChanged: (country) {
                          viewModel.updateCountryCode(country.dialCode!);
                        },
                        initialSelection: 'MA',
                        favorite: const ['+212', 'MA'],
                        showCountryOnly: false,
                        showOnlyCountryWhenClosed: false,
                        alignLeft: false,
                      ),
                      const Text('|', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: viewModel.phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: '06******94',
                            isDense: true,
                          ),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: viewModel.goToOtpScreen,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB32F2F),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 6,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(s.continueText, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 10),
                        const Icon(Icons.arrow_forward, color: Colors.white, size: 22),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(fontSize: 13, color: Colors.grey[800]),
                          children: [
                            const TextSpan(text: "بإنشائك لحساب، فإنك توافق على "),
                            TextSpan(
                              text: s.terms,
                              style: const TextStyle(color: Colors.blue),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  launchUrl(Uri.parse('https://yourdomain.com/terms'));
                                },
                            ),
                            const TextSpan(text: " و "),
                            TextSpan(
                              text: s.privacy,
                              style: const TextStyle(color: Colors.blue),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  launchUrl(Uri.parse('https://yourdomain.com/privacy'));
                                },
                            ),
                            const TextSpan(text: " الخاصة بنا."),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}







class AnimatedJoinText extends StatefulWidget {
  const AnimatedJoinText({super.key});

  @override
  State<AnimatedJoinText> createState() => _AnimatedJoinTextState();
}

class _AnimatedJoinTextState extends State<AnimatedJoinText> {
  String _currentText = "";
  int _index = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startTyping();
  }

  void _startTyping() {
    _timer?.cancel(); // cancel previous timer if any
    _currentText = "";
    _index = 0;

    final fullText = S.of(context).joinNow;

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_index < fullText.length) {
        setState(() {
          _currentText += fullText[_index];
          _index++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
        // mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(

          child: Text(
            _currentText,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
        // const SizedBox(width: 8),
        // const Icon(Icons.star, color: Colors.amber, size: 20),
      ],
    );
  }
}



