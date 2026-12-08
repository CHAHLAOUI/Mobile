import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:djaj/views/auth/SignupScreen.dart';
import 'package:djaj/views/home/HomePageBuyer.dart';
import 'package:djaj/views/home/HomeScreenFarmer.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:djaj/views/Auth/SelectRole.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  const OtpVerificationScreen({required this.phoneNumber, Key? key}) : super(key: key);

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  
  // State variables
  bool _codeSent = false;
  bool _isLoading = false;
  String? _error;
  String? _verificationId;
  bool _isNavigating = false;
  int _resendAttempts = 0;
  final int _maxResendAttempts = 3;
  int _countdownSeconds = 60;
  bool _canResend = false;
  int? _resendToken;

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.setLanguageCode('ar');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeScreen();
    });
  }

  /// تسجيل الأخطاء للمطورين مع إخفائها عن المستخدم
  void _logError(String context, dynamic error, [StackTrace? stackTrace]) {
    // في الإنتاج، يمكن إرسال هذه المعلومات لخدمة مثل Crashlytics
    debugPrint('=== خطأ في $context ===');
    debugPrint('الخطأ: $error');
    if (stackTrace != null) {
      debugPrint('Stack trace: $stackTrace');
    }
    debugPrint('الوقت: ${DateTime.now()}');
    debugPrint('رقم الهاتف: ${widget.phoneNumber}');
    debugPrint('========================');
    
    // في المستقبل يمكن إضافة:
    // FirebaseCrashlytics.instance.recordError(error, stackTrace, context: context);
  }

  /// تهيئة الشاشة والتحقق من حالة المستخدم
  Future<void> _initializeScreen() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    
    // إذا كان المستخدم مسجلاً بالفعل، انتقل مباشرة
    if (currentUser != null) {
      _showSuccessMessage("مرحباً بعودتك، جاري التوجيه...");
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted && !_isNavigating) {
        await _navigateToSelectRole();
      }
      return;
    }
    
    // إرسال الكود للمستخدم الجديد
    _sendCode();
  }

  /// معالجة رسائل الخطأ بشكل أفضل - إخفاء الأخطاء التقنية
  String _getErrorMessage(dynamic error) {
    // تسجيل الخطأ الفعلي للمطورين فقط
    _logError('معالجة الخطأ', error);
    
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-phone-number':
          return 'رقم الهاتف غير صحيح';
        case 'invalid-verification-code':
          return 'رمز التحقق غير صحيح';
        case 'too-many-requests':
          return 'تم تجاوز عدد المحاولات المسموح، حاول بعد قليل';
        case 'session-expired':
        case 'code-expired':
          return 'انتهت صلاحية الرمز، اطلب رمزاً جديداً';
        case 'quota-exceeded':
          return 'عذراً، لقد تم الوصول للحد اليومي، حاول غداً';
        case 'network-request-failed':
          return 'تحقق من اتصال الإنترنت';
        case 'invalid-verification-id':
          return 'حدثت مشكلة في التحقق، اطلب رمزاً جديداً';
        case 'missing-verification-code':
          return 'يرجى إدخال رمز التحقق';
        case 'credential-already-in-use':
          return 'هذا الرقم مستخدم بالفعل';
        case 'user-disabled':
          return 'تم تعطيل هذا الحساب، تواصل مع الدعم';
        case 'operation-not-allowed':
          return 'عذراً، هذه العملية غير متاحة حالياً';
        default:
          // عدم إظهار رسائل الخطأ التقنية للمستخدم
          return 'حدثت مشكلة مؤقتة، يرجى المحاولةvvvv مرة أخرى';
      }
    }
    
    // للأخطاء غير المعروفة، إظهار رسالة عامة فقط
    return 'حدثت مشكلة مؤقتة، يرجى المحاولة مرة أخرى';
  }

  /// بدء العد التنازلي لإعادة الإرسال
  Future<void> _startCountdown() async {
    if (!mounted) return;
    
    setState(() {
      _canResend = false;
      _countdownSeconds = 60;
    });
    
    for (int i = 60; i > 0; i--) {
      if (!mounted) return;
      
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) {
        setState(() {
          _countdownSeconds = i - 1;
        });
      }
    }
    
    if (mounted) {
      setState(() {
        _canResend = true;
      });
    }
  }

  /// إرسال رمز التحقق - نسخة محسّنة
  Future<void> _sendCode() async {
    if (!mounted || _isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: widget.phoneNumber,
        timeout: const Duration(seconds: 60),
        forceResendingToken: _resendToken,
        
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('تم التحقق التلقائي');
          await _signInWithCredential(credential);
        },
        
        verificationFailed: (FirebaseAuthException e) {
          // تسجيل مفصل للمطورين
          _logError('فشل التحقق', e);
          
          if (!mounted) return;
          
          final errorMsg = _getErrorMessage(e);
          setState(() {
            _isLoading = false;
            _error = errorMsg;
          });
          _showErrorMessage(errorMsg);
        },
        
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('تم إرسال الكود بنجاح');
          if (!mounted) return;
          
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _codeSent = true;
            _isLoading = false;
            _resendAttempts++;
            _error = null;
          });
          
          _showSuccessMessage("تم إرسال رمز التحقق بنجاح");
          _startCountdown();
        },
        
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('انتهت مهلة الاستلام التلقائي');
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
          });
        },
      );
    } catch (e, stackTrace) {
      // تسجيل مفصل للأخطاء غير المتوقعة
      _logError('إرسال الكود', e, stackTrace);
      
      if (!mounted) return;
      
      // رسالة مفهومة للمستخدم
      const errorMsg = 'حدثت مشكلة في إرسال الرمز، يرجى المحاولة مرة أخرى';
      setState(() {
        _isLoading = false;
        _error = errorMsg;
      });
      _showErrorMessage(errorMsg);
    }
  }

  /// التحقق من الرمز المُدخل - نسخة محسّنة
  Future<void> _verifyCode() async {
    final code = _otpController.text.trim();
    
    // التحقق من صحة الإدخال
    if (!_validateOtpInput(code)) return;
    
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );
      
      await _signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException في التحقق: ${e.code} - ${e.message}');
      
      if (!mounted) return;
      
      // معالجة خاصة للأخطاء المعروفة
      String errorMsg;
      switch (e.code) {
        case 'invalid-verification-code':
          errorMsg = 'رمز التحقق غير صحيح، تأكد من الرقم';
          break;
        case 'session-expired':
        case 'code-expired':
          errorMsg = 'انتهت صلاحية الرمز، اطلب رمزاً جديداً';
          break;
        case 'too-many-requests':
          errorMsg = 'تم تجاوز عدد المحاولات، حاول بعد قليل';
          break;
        case 'network-request-failed':
          errorMsg = 'تحقق من اتصال الإنترنت وحاول مرة أخرى';
          break;
        default:
          errorMsg = 'تعذر التحقق من الرمز، تأكد من صحته';
      }
      
      setState(() {
        _isLoading = false;
        _error = errorMsg;
      });
      _showErrorMessage(errorMsg);
      
    } catch (e) {
      debugPrint('خطأ غير متوقع في التحقق من الرمز: $e');
      
      if (!mounted) return;
      
      // للأخطاء غير المتوقعة، لا نعرض رسالة خطأ إلا إذا كانت ضرورية
      setState(() {
        _isLoading = false;
      });
      
      // تحقق من حالة المستخدم - ربما نجح التحقق بالرغم من الخطأ
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        debugPrint('المستخدم موجود بالرغم من الخطأ، سننتقل للشاشة التالية');
        _showSuccessMessage("تم التحقق بنجاح!");
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          await _navigateToSelectRole();
        }
      } else {
        // إذا فشل التحقق فعلاً، اعرض رسالة مناسبة
        const errorMsg = 'تعذر التحقق من الرمز، يرجى المحاولة مرة أخرى';
        setState(() {
          _error = errorMsg;
        });
        _showErrorMessage(errorMsg);
      }
    }
  }

  /// التحقق من صحة إدخال OTP
  bool _validateOtpInput(String code) {
    if (code.isEmpty) {
      _showErrorMessage("يرجى إدخال رمز التحقق");
      return false;
    }
    
    if (code.length != 6) {
      _showErrorMessage("رمز التحقق يجب أن يكون مكوناً من 6 أرقام");
      return false;
    }
    
    if (_verificationId == null) {
      _showErrorMessage("خطأ في التحقق، اطلب رمزاً جديداً");
      return false;
    }
    
    return true;
  }

  /// تسجيل الدخول باستخدام بيانات الاعتماد - نسخة محسّنة
  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      
      if (userCredential.user != null && mounted && !_isNavigating) {
        _showSuccessMessage("تم التحقق بنجاح!");
        
        // تأخير بسيط قبل التنقل
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (mounted) {
          setState(() => _isLoading = false);
          await _navigateToSelectRole();
        }
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException في تسجيل الدخول: ${e.code} - ${e.message}');
      
      // معالجة الأخطاء المعروفة
      if (e.message?.contains('PigeonUserDetails') == true) {
        // خطأ معروف في Flutter - تحقق من حالة المستخدم
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null && mounted && !_isNavigating) {
          debugPrint('المستخدم مسجل بالرغم من خطأ PigeonUserDetails');
          _showSuccessMessage("تم التحقق بنجاح!");
          await Future.delayed(const Duration(milliseconds: 500));
          
          if (mounted) {
            setState(() => _isLoading = false);
            await _navigateToSelectRole();
          }
          return;
        }
      }
      
      // إعادة رمي الخطأ للمعالجة في الدالة الخارجية
      rethrow;
      
    } catch (e) {
      debugPrint('خطأ غير متوقع في تسجيل الدخول: $e');
      
      // تحقق من حالة المستخدم قبل إظهار خطأ
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && mounted && !_isNavigating) {
        debugPrint('المستخدم مسجل بالرغم من الخطأ');
        _showSuccessMessage("تم التحقق بنجاح!");
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (mounted) {
          setState(() => _isLoading = false);
          await _navigateToSelectRole();
        }
        return;
      }
      
      // إعادة رمي الخطأ إذا لم ينجح التسجيل فعلاً
      rethrow;
    }
  }

  /// التنقل إلى الشاشة المناسبة حسب دور المستخدم
  Future<void> _navigateToSelectRole() async {
    if (_isNavigating) return;
    
    setState(() => _isNavigating = true);
    
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('المستخدم null، لا يمكن التنقل');
      setState(() => _isNavigating = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 10));
          
      if (!mounted) return;
      
      Widget nextScreen;
      
      if (doc.exists) {
        final role = doc.data()?['role'] as String?;
        nextScreen = (role == 'farmer') 
            ? const HomeScreenFarmer()
            : const HomeScreen();
      } else {
        nextScreen = SelectRoleScreen(phoneNumber: widget.phoneNumber);
      }
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
      );
      
    } catch (e) {
      // تسجيل الخطأ التقني للمطورين فقط
      debugPrint('خطأ في الحصول على بيانات المستخدم: $e');
      
      if (!mounted) return;
      
      setState(() => _isNavigating = false);
      
      // رسالة بسيطة وواضحة للمستخدم
      _showErrorMessage("تعذر الاتصال بالخادم، تحقق من الإنترنت");
    }
  }

  /// إعادة إرسال الرمز
  void _resendCode() {
    if (!mounted || _isLoading || !_canResend) return;
    
    if (_resendAttempts >= _maxResendAttempts) {
      _showErrorMessage("تم تجاوز الحد الأقصى للمحاولات");
      return;
    }
    
    _sendCode();
  }

  /// عرض رسالة خطأ مع تحسينات في التجربة
  void _showErrorMessage(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange.shade600, // لون أكثر ودية
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'فهمت',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// عرض رسالة نجاح
  void _showSuccessMessage(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// إظهار تأكيد العودة
  Future<bool> _showBackConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'تأكيد العودة',
          textAlign: TextAlign.right,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'هل تريد العودة وتغيير رقم الهاتف؟\nسيتم فقدان رمز التحقق الحالي.',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('لا'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: const Text('نعم'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// التعامل مع زر العودة
  Future<void> _handleBackButton() async {
    if (_isLoading || _isNavigating) return;
    
    final shouldGoBack = await _showBackConfirmation();
    if (shouldGoBack && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignupScreen()),
      );
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _handleBackButton();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                _buildLogo(),
                const SizedBox(height: 30),
                _buildMainContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// بناء الهيدر
  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.grey),
          onPressed: _isNavigating || _isLoading ? null : _handleBackButton,
        ),
        const Spacer(),
        const Text(
          "تحقق من رقم الهاتف",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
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
        const SizedBox(width: 13),
      ],
    );
  }

  /// بناء شعار التطبيق
  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade50,
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Image.asset('assets/images/chicken.png', height: 135),
    );
  }

  /// بناء المحتوى الرئيسي
  Widget _buildMainContent() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(),
          const SizedBox(height: 25),
          _buildStatusIndicators(),
          const SizedBox(height: 25),
          _buildOtpInput(),
          const SizedBox(height: 25),
          _buildResendSection(),
          const SizedBox(height: 25),
          _buildActionButtons(),
        ],
      ),
    );
  }

  /// بناء العنوان والوصف
  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'أدخل رمز التحقق',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 10),
        Text(
          'أدخل الرمز المكوّن من 6 أرقام المُرسل إلى\n${widget.phoneNumber}',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.right,
        ),
      ],
    );
  }

  /// بناء مؤشرات الحالة
  Widget _buildStatusIndicators() {
    return Column(
      children: [
        if (_codeSent && !_isLoading) _buildSuccessIndicator(),
        if (_error != null) _buildErrorIndicator(),
      ],
    );
  }

  /// مؤشر النجاح
  Widget _buildSuccessIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'تم إرسال الرمز بنجاح',
            style: TextStyle(
              color: Colors.green.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
        ],
      ),
    );
  }

  /// مؤشر الخطأ
  Widget _buildErrorIndicator() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(
                color: Colors.red.shade700,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.error_outline, color: Colors.red.shade600, size: 20),
        ],
      ),
    );
  }

  /// بناء قسم إعادة الإرسال
  Widget _buildResendSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (_resendAttempts > 0)
          Text(
            'المحاولات: $_resendAttempts/$_maxResendAttempts',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        GestureDetector(
          onTap: (_canResend && !_isLoading && !_isNavigating && _resendAttempts < _maxResendAttempts) 
              ? _resendCode 
              : null,
          child: Text(
            _canResend 
                ? 'إعادة إرسال الرمز؟'
                : 'إعادة الإرسال خلال: $_countdownSecondsث',
            style: TextStyle(
              color: (_canResend && _resendAttempts < _maxResendAttempts) 
                  ? Colors.blue.shade600
                  : Colors.grey.shade500,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  /// بناء أزرار العمل - نسخة محسّنة
  Widget _buildActionButtons() {
    return Column(
      children: [
        // زر التحقق الرئيسي
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading || _isNavigating 
                ? null 
                : () {
                    // إخفاء أي رسائل خطأ سابقة
                    if (_error != null) {
                      setState(() => _error = null);
                    }
                    _verifyCode();
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: (_otpController.text.length == 6 && !_isLoading)
                  ? const Color.fromARGB(255, 170, 42, 42)
                  : Colors.grey.shade400,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: _isLoading 
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'تأكيد رمز التحقق',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        
        // معلومات إضافية للمستخدم
        if (_otpController.text.length < 6 && !_isLoading)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'أدخل ${6 - _otpController.text.length} أرقام أخرى',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  /// بناء حقل إدخال OTP
  Widget _buildOtpInput() {
    final baseColor = Colors.grey.shade300;
    const activeColor = Color.fromARGB(255, 170, 42, 42);
    final errorColor = Colors.red.shade600;

    final defaultPinTheme = PinTheme(
      width: 50,
      height: 55,
      textStyle: const TextStyle(
        fontSize: 22,
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: baseColor, width: 1.5),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: Colors.white,
        border: Border.all(color: activeColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: activeColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: errorColor, width: 2),
      ),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Pinput(
        controller: _otpController,
        length: 6,
        defaultPinTheme: defaultPinTheme,
        focusedPinTheme: focusedPinTheme,
        errorPinTheme: _error != null ? errorPinTheme : null,
        onChanged: (value) {
          setState(() {
            if (_error != null) _error = null;
          });
        },
        onCompleted: (pin) {
          if (!_isLoading) {
            _verifyCode();
          }
        },
        keyboardType: TextInputType.number,
        autofocus: true,
      ),
    );
  }
}

