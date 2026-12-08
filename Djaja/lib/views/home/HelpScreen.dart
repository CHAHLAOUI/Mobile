import 'package:flutter/material.dart';
import 'package:djaj/generated/l10n.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(l10n.help),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FAQ Section
            _buildSectionCard(
              title: "الأسئلة الشائعة",
              icon: Icons.quiz_outlined,
              children: [
                _buildFAQItem(
                  question: "كيف يمكنني إنشاء حساب جديد؟",
                  answer: "يمكنك إنشاء حساب جديد عبر إدخال رقم هاتفك، وسيصلك رمز تحقق (OTP) في رسالة قصيرة لتأكيد حسابك.",
                ),
                _buildFAQItem(
                  question: "هل أحتاج إلى بريد إلكتروني للتسجيل؟",
                  answer: "لا، التسجيل يتم فقط باستخدام رقم الهاتف ولا تحتاج إلى بريد إلكتروني.",
                ),
                _buildFAQItem(
                  question: "ماذا أفعل إذا لم يصلني رمز التحقق؟",
                  answer: "تأكد أن رقم الهاتف صحيح وأن لديك تغطية شبكة جيدة، ثم أعد طلب إرسال الرمز.",
                ),
                _buildFAQItem(
                  question: "كيف يمكنني تغيير رقم هاتفي المرتبط بالحساب؟",
                  answer: "اذهب إلى الإعدادات > الحساب، ثم اختر 'تغيير رقم الهاتف' وأدخل الرقم الجديد للتحقق منه.",
                ),
              ],
            ),

            
            const SizedBox(height: 16),
            
            // Contact Support Section
            _buildSectionCard(
              title: "التواصل مع الدعم",
              icon: Icons.support_agent_outlined,
              children: [
                _buildContactItem(
                  icon: Icons.email_outlined,
                  title: "البريد الإلكتروني",
                  subtitle: "chahlaoui@djaj.com",
                  onTap: () => _launchEmail(),
                ),
                _buildContactItem(
                  icon: Icons.phone_outlined,
                  title: "رقم الهاتف",
                  subtitle: "667285394 (212+) ",
                  onTap: () => _launchPhone(),
                ),
                _buildContactItem(
                  icon: Icons.chat_outlined,
                  title: "الدردشة المباشرة",
                  subtitle: "متاح من 9 صباحاً إلى 6 مساءً",
                  onTap: () => _startLiveChat(context),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Quick Actions Section
            _buildSectionCard(
              title: "إجراءات سريعة",
              icon: Icons.flash_on_outlined,
              children: [
                _buildActionItem(
                  icon: Icons.bug_report_outlined,
                  title: "الإبلاغ عن مشكلة",
                  subtitle: "أخبرنا عن أي مشكلة تواجهها",
                  onTap: () => _reportBug(context),
                ),
                _buildActionItem(
                  icon: Icons.feedback_outlined,
                  title: "إرسال اقتراح",
                  subtitle: "شاركنا أفكارك لتحسين التطبيق",
                  onTap: () => _sendFeedback(context),
                ),
                _buildActionItem(
                  icon: Icons.star_outline,
                  title: "تقييم التطبيق",
                  subtitle: "قيم تجربتك معنا",
                  onTap: () => _rateApp(),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // App Information
            _buildSectionCard(
              title: "معلومات التطبيق",
              icon: Icons.info_outline,
              children: [
                _buildInfoItem("إصدار التطبيق", "1.0.0"),
                _buildInfoItem("آخر تحديث", "يناير 2025"),
                _buildInfoItem("نظام التشغيل المطلوب", "Android 5.0+"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem({required String question, required String answer}) {
    return Theme(
      data: ThemeData(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        children: [
          Text(
            answer,
            style: TextStyle(
              color: Colors.grey[700],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blue[50],
        child: Icon(icon, color: Colors.blue[600]),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange[600]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700])),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _launchEmail() {
    // Launch email client
    // You can use url_launcher package for this
  }

  void _launchPhone() {
    // Launch phone dialer
    // You can use url_launcher package for this
  }

  void _startLiveChat(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("سيتم تفعيل الدردشة المباشرة قريباً")),
    );
  }

  void _reportBug(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("الإبلاغ عن مشكلة"),
        content: const TextField(
          maxLines: 4,
          decoration: InputDecoration(
            hintText: "اكتب وصف المشكلة هنا...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("تم إرسال التقرير بنجاح")),
              );
            },
            child: const Text("إرسال"),
          ),
        ],
      ),
    );
  }

  void _sendFeedback(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("إرسال اقتراح"),
        content: const TextField(
          maxLines: 4,
          decoration: InputDecoration(
            hintText: "اكتب اقتراحك هنا...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("تم إرسال الاقتراح بنجاح")),
              );
            },
            child: const Text("إرسال"),
          ),
        ],
      ),
    );
  }

  void _rateApp() {
    // Open app store for rating
    // You can use url_launcher package for this
  }
}