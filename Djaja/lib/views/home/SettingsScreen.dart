import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:djaj/generated/l10n.dart';
import 'package:djaj/view_models/user_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailNotifications = false;
  bool _pushNotifications = true;
  bool _darkMode = false;
  String _selectedLanguage = 'العربية';
  
  final List<String> _languages = ['العربية', 'English', 'Français'];

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    final l10n = S.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(l10n.settings),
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
            // Account Settings
            _buildSectionCard(
              title: "إعدادات الحساب",
              icon: Icons.account_circle_outlined,
              children: [
                _buildListTile(
                  icon: Icons.person_outline,
                  title: "معلومات الحساب",
                  subtitle: "تعديل البيانات الشخصية",
                  onTap: () => _navigateToAccountInfo(context),
                ),
                _buildListTile(
                  icon: Icons.security_outlined,
                  title: "الأمان والخصوصية",
                  subtitle: "كلمة المرور والحماية",
                  onTap: () => _navigateToSecurity(context),
                ),
                _buildSwitchTile(
                  icon: Icons.swap_horizontal_circle_outlined,
                  title: "نوع الحساب",
                  subtitle: userViewModel.currentUser?.isFarmer == true 
                      ? "مزارع" : "موزع",
                  value: userViewModel.currentUser?.isFarmer == true,
                  onChanged: (value) => _changeAccountType(context, value),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Notifications Settings
            _buildSectionCard(
              title: "الإشعارات",
              icon: Icons.notifications_outlined,
              children: [
                _buildSwitchTile(
                  icon: Icons.notifications_active_outlined,
                  title: "تفعيل الإشعارات",
                  subtitle: "تلقي جميع الإشعارات",
                  value: _notificationsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _notificationsEnabled = value;
                      if (!value) {
                        _emailNotifications = false;
                        _pushNotifications = false;
                      }
                    });
                  },
                ),
                if (_notificationsEnabled) ...[
                  _buildSwitchTile(
                    icon: Icons.email_outlined,
                    title: "إشعارات البريد الإلكتروني",
                    subtitle: "تلقي الإشعارات عبر البريد",
                    value: _emailNotifications,
                    onChanged: (value) {
                      setState(() {
                        _emailNotifications = value;
                      });
                    },
                  ),
                  _buildSwitchTile(
                    icon: Icons.smartphone_outlined,
                    title: "الإشعارات الفورية",
                    subtitle: "إشعارات الهاتف",
                    value: _pushNotifications,
                    onChanged: (value) {
                      setState(() {
                        _pushNotifications = value;
                      });
                    },
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),

            // App Preferences
            _buildSectionCard(
              title: "تفضيلات التطبيق",
              icon: Icons.tune_outlined,
              children: [
                _buildSwitchTile(
                  icon: Icons.dark_mode_outlined,
                  title: "الوضع المظلم",
                  subtitle: "تبديل بين الوضع الفاتح والمظلم",
                  value: _darkMode,
                  onChanged: (value) {
                    setState(() {
                      _darkMode = value;
                    });
                    _changeTheme(value);
                  },
                ),
                _buildDropdownTile(
                  icon: Icons.language_outlined,
                  title: "اللغة",
                  subtitle: _selectedLanguage,
                  value: _selectedLanguage,
                  items: _languages,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedLanguage = newValue;
                      });
                      _changeLanguage(newValue);
                    }
                  },
                ),
                _buildListTile(
                  icon: Icons.storage_outlined,
                  title: "إدارة البيانات",
                  subtitle: "مسح الكاش والبيانات المؤقتة",
                  onTap: () => _manageData(context),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // About & Legal
            _buildSectionCard(
              title: "حول التطبيق والقانون",
              icon: Icons.info_outline,
              children: [
                _buildListTile(
                  icon: Icons.description_outlined,
                  title: "الشروط والأحكام",
                  subtitle: "قراءة شروط الاستخدام",
                  onTap: () => _showTermsOfService(context),
                ),
                _buildListTile(
                  icon: Icons.privacy_tip_outlined,
                  title: "سياسة الخصوصية",
                  subtitle: "كيف نستخدم بياناتك",
                  onTap: () => _showPrivacyPolicy(context),
                ),
                _buildListTile(
                  icon: Icons.info_outlined,
                  title: "حول التطبيق",
                  subtitle: "الإصدار 1.0.0",
                  onTap: () => _showAboutApp(context),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Danger Zone
            _buildSectionCard(
              title: "منطقة الخطر",
              icon: Icons.warning_outlined,
              color: Colors.red[50],
              children: [
                _buildListTile(
                  icon: Icons.delete_forever_outlined,
                  title: "حذف الحساب",
                  subtitle: "حذف الحساب نهائياً",
                  titleColor: Colors.red[700],
                  onTap: () => _deleteAccount(context),
                ),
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
    Color? color,
  }) {
    return Card(
      elevation: 2,
      color: color ?? Colors.white,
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

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: titleColor ?? Colors.grey[700]),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: titleColor,
        ),
      ),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[600],
      ),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildDropdownTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
      trailing: DropdownButton<String>(
        value: value,
        underline: Container(),
        items: items.map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
        onChanged: onChanged,
      ),
      contentPadding: EdgeInsets.zero,
    );
  }

  void _navigateToAccountInfo(BuildContext context) {
    // Navigate to account info screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("سيتم فتح صفحة معلومات الحساب")),
    );
  }

  void _navigateToSecurity(BuildContext context) {
    // Navigate to security settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("سيتم فتح إعدادات الأمان")),
    );
  }

  void _changeAccountType(BuildContext context, bool isFarmer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("تغيير نوع الحساب"),
        content: Text(
          "هل تريد تغيير نوع الحساب إلى ${isFarmer ? 'مزارع' : 'موزع'}؟",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Update user type in view model
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("تم تغيير نوع الحساب بنجاح")),
              );
            },
            child: const Text("تأكيد"),
          ),
        ],
      ),
    );
  }

  void _changeTheme(bool isDark) {
    // Implement theme change
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isDark ? "تم تفعيل الوضع المظلم" : "تم تفعيل الوضع الفاتح"),
      ),
    );
  }

  void _changeLanguage(String language) {
    // Implement language change
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("تم تغيير اللغة إلى $language")),
    );
  }

  void _manageData(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("إدارة البيانات"),
        content: const Text("هل تريد مسح البيانات المؤقتة والكاش؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("تم مسح البيانات المؤقتة")),
              );
            },
            child: const Text("مسح"),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    // Show terms of service
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("سيتم عرض الشروط والأحكام")),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    // Show privacy policy
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("سيتم عرض سياسة الخصوصية")),
    );
  }

  void _showAboutApp(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: "دجاج",
      applicationVersion: "1.0.0",
      applicationIcon: const Icon(Icons.eco, size: 48),
      children: [
        const Text("تطبيق دجاج لربط المزارعين والموزعين"),
        const SizedBox(height: 16),
        const Text("© 2025 جميع الحقوق محفوظة"),
      ],
    );
  }

  void _deleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "حذف الحساب",
          style: TextStyle(color: Colors.red),
        ),
        content: const Text(
          "تحذير: هذا الإجراء لا يمكن التراجع عنه. سيتم حذف جميع بياناتك نهائياً.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmDeleteAccount(context);
            },
            child: const Text(
              "متابعة",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: const TextField(
          decoration: InputDecoration(
            hintText: "اكتب 'حذف' للتأكيد",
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
              // Implement account deletion
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("تم حذف الحساب")),
              );
            },
            child: const Text(
              "حذف",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}