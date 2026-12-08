import 'package:djaj/generated/l10n.dart';
import 'package:djaj/views/home/HelpScreen.dart';
import 'package:djaj/views/home/SettingsScreen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:djaj/view_models/user_view_model.dart';
import 'package:djaj/views/Home/ProfileScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:djaj/views/Auth/SignupScreen.dart';
// import 'package:djaj/l10n/app_localizations.dart';

class ProfileMenuDialog extends StatefulWidget {
  const ProfileMenuDialog({Key? key}) : super(key: key);

  @override
  State<ProfileMenuDialog> createState() => _ProfileMenuDialogState();
}

class _ProfileMenuDialogState extends State<ProfileMenuDialog> {
  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    final user = userViewModel.currentUser;
    final l10n = S.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: user?.profileImageUrl != null
                        ? NetworkImage(user!.profileImageUrl!)
                        : null,
                    child: user?.profileImageUrl == null
                        ? const Icon(Icons.person, size: 30, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user != null
                              ? "${user.firstName} ${user.lastName}"
                              : l10n.user,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.isFarmer == true
                              ? l10n.farmer
                              : l10n.distributor,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _buildMenuItem(
                icon: Icons.person_outline,
                title: l10n.editProfile,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
              ),
              _buildMenuItem(
                icon: Icons.settings_outlined,
                title: l10n.settings,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
              _buildMenuItem(
                icon: Icons.help_outline,
                title: l10n.help,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HelpScreen()),
                  );
                },
              ),

              _buildMenuItem(
                icon: Icons.logout_outlined,
                title: l10n.logout,
                onTap: () {
                  Navigator.pop(context);
                  _showLogoutConfirmation(context, l10n);
                },
                isLast: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

Widget _buildMenuItem({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  bool isLast = false,
}) {
  return Column(
    children: [
      ListTile(
        leading: Icon(icon, color: Colors.grey[700]),
        title: Text(title),
        trailing: Icon( 
          Icons.arrow_forward_ios,
          color: Colors.grey[400],
          size: 16,
        ),
        onTap: onTap,
      ),
      if (!isLast) Divider(height: 1, color: Colors.grey[200]),
    ],
  );
}


void _showLogoutConfirmation(BuildContext context, S l10n) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.logout),
      content: Text(l10n.logoutConfirm),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () async {
            Navigator.of(context).pop(); // يسد الـ dialog
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SignupScreen()),
                (route) => false,
              );
            }
          },
          child: Text(
            l10n.logout,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );
}

}
















// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:djaj/view_models/user_view_model.dart';
// import 'package:djaj/views/Home/ProfileScreen.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:djaj/views/Auth/SignupScreen.dart';

// class ProfileMenuDialog extends StatefulWidget {
//   const ProfileMenuDialog({Key? key}) : super(key: key);

//   @override
//   State<ProfileMenuDialog> createState() => _ProfileMenuDialogState();
// }

// class _ProfileMenuDialogState extends State<ProfileMenuDialog> {
//   @override
//   Widget build(BuildContext context) {
//     final userViewModel = Provider.of<UserViewModel>(context);
//     final user = userViewModel.currentUser;

//     return Directionality(
//       textDirection: TextDirection.rtl, // جعل الاتجاه من اليمين لليسار
//       child: Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.all(20),
//         child: Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 10,
//                 offset: const Offset(0, 5),
//               ),
//             ],
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // معلومات المستخدم
//                 Row(
//                   children: [
//                     // صورة الملف الشخصي
//                     Container(
//                       width: 60,
//                       height: 60,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.grey[300],
//                         border: Border.all(
//                           color: const Color.fromARGB(255, 69, 189, 33),
//                           width: 2,
//                         ),
//                       ),
//                       child: user?.profileImageUrl != null
//                           ? ClipOval(
//                               child: Image.network(
//                                 user!.profileImageUrl!,
//                                 width: 60,
//                                 height: 60,
//                                 fit: BoxFit.cover,
//                                 errorBuilder: (context, error, stackTrace) {
//                                   return const Icon(
//                                     Icons.person,
//                                     size: 30,
//                                     color: Colors.grey,
//                                   );
//                                 },
//                               ),
//                             )
//                           : const Icon(
//                               Icons.person,
//                               size: 30,
//                               color: Colors.grey,
//                             ),
//                     ),
//                     const SizedBox(width: 16),
//                     // الاسم والدور
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             user != null
//                                 ? "${user.firstName} ${user.lastName}"
//                                 : "مستخدم",
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             user?.isFarmer == true ? "مربي" : "موزع",
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.grey[600],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),

//                 // عناصر القائمة
//                 _buildMenuItem(
//                   icon: Icons.person_outline,
//                   title: "تعديل الملف الشخصي",
//                   onTap: () {
//                     Navigator.pop(context);
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => const ProfileScreen(),
//                       ),
//                     ).then((_) {
//                       Provider.of<UserViewModel>(context, listen: false)
//                           .fetchCurrentUser();
//                       setState(() {});
//                     });
//                   },
//                 ),
//                 _buildMenuItem(
//                   icon: Icons.settings_outlined,
//                   title: "الإعدادات والخصوصية",
//                   onTap: () {
//                     Navigator.pop(context);
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text("الإعدادات - قيد التطوير")),
//                     );
//                   },
//                 ),
//                 _buildMenuItem(
//                   icon: Icons.help_outline,
//                   title: "المساعدة والدعم",
//                   onTap: () {
//                     Navigator.pop(context);
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text("المساعدة - قيد التطوير")),
//                     );
//                   },
//                 ),
//                 _buildMenuItem(
//                   icon: Icons.logout_outlined,
//                   title: "تسجيل الخروج",
//                   onTap: () {
//                     Navigator.pop(context);
//                     _showLogoutConfirmation(context);
//                   },
//                   isLast: true,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

  // Widget _buildMenuItem({
  //   required IconData icon,
  //   required String title,
  //   required VoidCallback onTap,
  //   bool isLast = false,
  // }) {
  //   return Column(
  //     children: [
  //       InkWell(
  //         onTap: onTap,
  //         borderRadius: BorderRadius.circular(8),
  //         child: Padding(
  //           padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
  //           child: Row(
  //             children: [
  //               Container(
  //                 width: 40,
  //                 height: 40,
  //                 decoration: BoxDecoration(
  //                   color: Colors.grey[100],
  //                   shape: BoxShape.circle,
  //                 ),
  //                 child: Icon(
  //                   icon,
  //                   color: Colors.grey[700],
  //                   size: 20,
  //                 ),
  //               ),
  //               const SizedBox(width: 16),
  //               Expanded(
  //                 child: Text(
  //                   title,
  //                   style: const TextStyle(
  //                     fontSize: 16,
  //                     color: Colors.black87,
  //                   ),
  //                 ),
  //               ),
  //               Icon(
  //                 Icons.arrow_back_ios, // انعكاس السهم للـ RTL
  //                 color: Colors.grey[400],
  //                 size: 16,
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //       if (!isLast)
  //         Divider(
  //           color: Colors.grey[200],
  //           height: 1,
  //           indent: 56,
  //         ),
  //     ],
  //   );
  // }

//   void _showLogoutConfirmation(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => Directionality(
//         textDirection: TextDirection.rtl,
//         child: AlertDialog(
//           title: const Text('تسجيل الخروج'),
//           content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('إلغاء'),
//             ),
//             TextButton(
//               onPressed: () async {
//                 Navigator.pop(context);
//                 try {
//                   await FirebaseAuth.instance.signOut();
//                   Navigator.pushAndRemoveUntil(
//                     context,
//                     MaterialPageRoute(builder: (context) => const SignupScreen()),
//                     (route) => false,
//                   );
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text("حدث خطأ أثناء تسجيل الخروج: $e")),
//                   );
//                 }
//               },
//               child: const Text(
//                 'تسجيل الخروج',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

