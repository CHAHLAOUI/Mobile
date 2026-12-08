import 'package:flutter/material.dart';
import 'package:djaj/views/Home/AccountPage.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SelectRoleScreen extends StatefulWidget {
  final String phoneNumber;

  const SelectRoleScreen({Key? key, required this.phoneNumber}) : super(key: key);

  @override
  State<SelectRoleScreen> createState() => _SelectRoleScreenState();
}

class _SelectRoleScreenState extends State<SelectRoleScreen> {
  String? selectedRole;
  bool _isLoading = false;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUserAuthentication();
    });
  }

  Future<void> _checkUserAuthentication() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      print("✅ Utilisateur authentifié dans SelectRole: ${currentUser.uid}");
    } else {
      print("⚠️ Aucun utilisateur authentifié dans SelectRole");
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !_isNavigating,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              
              // Back and Title
              const Padding(
                padding: EdgeInsets.only(left: 16.0, top: 10),
                child: Row(
                  children: [
                    Icon(Icons.arrow_back),
                    SizedBox(width: 10),
                    Text(
                      'مرحباً بك',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Chicken image
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.asset(
                    'assets/images/chicken.png',
                    height: 180,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'اختر دورك',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),

              const SizedBox(height: 60),

              // Role options
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedRole = "farmer";
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: selectedRole == "farmer"
                                      ? Colors.red
                                      : Colors.transparent,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  'assets/images/kori.png',
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text('مربي الدجاج'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedRole = "buyer";
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: selectedRole == "buyer"
                                      ? Colors.red
                                      : Colors.transparent,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  'assets/images/chicken.png',
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text('المشتري'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Continue button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: ElevatedButton(
                  onPressed: selectedRole == null || _isLoading || _isNavigating
                      ? null
                      : () async {
                          setState(() {
                            _isLoading = true;
                          });

                          try {
                            final currentUser = FirebaseAuth.instance.currentUser;
                            if (currentUser == null) {
                              print("⚠️ المستخدم غير مصادق عند المتابعة");
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("حدث خطأ في المصادقة، يرجى المحاولة مجددًا")),
                              );
                              setState(() {
                                _isLoading = false;
                              });
                              return;
                            }

                            setState(() {
                              _isNavigating = true;
                            });

                            print("✅ الانتقال إلى إنشاء الحساب بدور: $selectedRole");

                            Future.delayed(Duration.zero, () {
                              if (!mounted) return;
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CreateAccountPage(
                                    phoneNumber: widget.phoneNumber,
                                    role: selectedRole!,
                                  ),
                                ),
                              );
                            });
                          } catch (e) {
                            print("❌ خطأ أثناء المتابعة: $e");
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("حدث خطأ: $e")),
                            );

                            if (mounted) {
                              setState(() {
                                _isLoading = false;
                                _isNavigating = false;
                              });
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B1F1F),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                      color: Colors.green,
                      strokeWidth: 2, 
                    )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("استمرار", style: TextStyle(color: Colors.white)),
                            SizedBox(width: 10),
                            Icon(Icons.arrow_forward, color: Colors.white),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}































// import 'package:flutter/material.dart';
// import 'package:djaj/views/Home/AccountPage.dart';
// import 'package:provider/provider.dart';
// import 'package:djaj/view_models/user_view_model.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class SelectRoleScreen extends StatefulWidget {
//   final String phoneNumber;

//   const SelectRoleScreen({Key? key, required this.phoneNumber}) : super(key: key);

//   @override
//   State<SelectRoleScreen> createState() => _SelectRoleScreenState();
// }

// class _SelectRoleScreenState extends State<SelectRoleScreen> {
//   String? selectedRole;
//   bool _isLoading = false;
//   bool _isNavigating = false;

//   @override
//   void initState() {
//     super.initState();
//     // Utiliser addPostFrameCallback pour éviter les problèmes pendant l'initialisation
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _checkUserAuthentication();
//     });
//   }

//   Future<void> _checkUserAuthentication() async {
//     final currentUser = FirebaseAuth.instance.currentUser;
//     if (currentUser != null) {
//       print("✅ Utilisateur authentifié dans SelectRole: ${currentUser.uid}");
//     } else {
//       print("⚠️ Aucun utilisateur authentifié dans SelectRole");
//       // Optionnel: rediriger vers l'écran de connexion si nécessaire
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       // Empêcher le retour arrière pendant la navigation
//       onWillPop: () async => !_isNavigating,
//       child: Scaffold(
//         backgroundColor: Colors.grey.shade100,
//         body: SafeArea(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               const SizedBox(height: 40),
//               // Back Arrow and Title
//               const Padding(
//                 padding: EdgeInsets.only(left: 16.0, top: 10),
//                 child: Row(
//                   children: [
//                     Icon(Icons.arrow_back),
//                     SizedBox(width: 10),
//                     Text(
//                       'WELCOME',
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),
  
//               // Chicken Image


//               Center(
//                 child: Padding(
//                   padding: const EdgeInsets.all(4),
//                   child: Image.asset(
//                     'assets/images/chicken.png',
//                     height: 180,
//                   ),
//                 ),
//               ),
  
//               const SizedBox(height: 20),
  
//               const Text(
//                 'LET\'S SELECT\nYOUR ROLE',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 24,
//                 ),
//               ),
  
//               const SizedBox(height: 60),
  
//               // Role options

//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 30),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             selectedRole = "farmer";
//                           });
//                         },
//                         child: Container(
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                               color: selectedRole == "farmer"
//                                   ? Colors.red
//                                   : Colors.transparent,
//                               width: 2,
//                             ),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(12),
//                             child: Image.asset(
//                               'assets/images/kori.png',
//                               height: 100,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 20),
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             selectedRole = "buyer";
//                           });
//                         },
//                         child: Container(
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                               color: selectedRole == "buyer"
//                                   ? Colors.red
//                                   : Colors.transparent,
//                               width: 2,
//                             ),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(12),
//                             child: Image.asset(
//                               'assets/images/chicken.png',
//                               height: 100,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
  
//               const Spacer(),
  
//               // Continue Button
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
//                 child: ElevatedButton(
//                   onPressed: selectedRole == null || _isLoading || _isNavigating
//                       ? null
//                       : () async {
//                           setState(() {
//                             _isLoading = true;
//                           });
                          
//                           try {
//                             // Vérifier si l'utilisateur est toujours authentifié
//                             final currentUser = FirebaseAuth.instance.currentUser;
//                             if (currentUser == null) {
//                               print("⚠️ Utilisateur non authentifié lors de la navigation");
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(content: Text("Erreur d'authentification, veuillez réessayer")),
//                               );
//                               setState(() {
//                                 _isLoading = false;
//                               });
//                               return;
//                             }
                            
//                             // Marquer que nous sommes en train de naviguer
//                             setState(() {
//                               _isNavigating = true;
//                             });
                            
//                             print("✅ Navigation vers la création de compte avec rôle: $selectedRole");
                            
//                             // Utiliser Future.delayed pour éviter les problèmes de navigation pendant le build
//                             Future.delayed(Duration.zero, () {
//                               if (!mounted) return;
//                               Navigator.pushReplacement(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => CreateAccountPage(
//                                     phoneNumber: widget.phoneNumber,
//                                     role: selectedRole!,
//                                   ),
//                                 ),
//                               );
//                             });
//                           } catch (e) {
//                             print("❌ Erreur lors de la navigation: $e");
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(content: Text("Erreur: $e")),
//                             );
                            
//                             if (mounted) {
//                               setState(() {
//                                 _isLoading = false;
//                                 _isNavigating = false;
//                               });
//                             }
//                           }
//                         },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF8B1F1F),
//                     minimumSize: const Size(double.infinity, 50),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   child: _isLoading
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       : const Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text("Continue"),
//                             SizedBox(width: 10),
//                             Icon(Icons.arrow_forward),
//                           ],
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
