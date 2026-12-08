import 'package:djaj/models/user_model.dart';
import 'package:djaj/view_models/UserSearchViewModel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:djaj/generated/l10n.dart'; // Add this for S class

class UserSearchScreen extends StatefulWidget {
  const UserSearchScreen({super.key});

  @override
  _UserSearchScreenState createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedRole = '';
  final String defaultProfile = 'assets/images/default_profile.png';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return ChangeNotifierProvider(
      create: (context) => UserSearchViewModel(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F3F3),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            s.userSearch,
            style: const TextStyle(color: Colors.black),
            textAlign: TextAlign.right,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            Consumer<UserSearchViewModel>(
              builder: (context, viewModel, child) {
                return IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.black),
                  onPressed: () => viewModel.loadUsers(),
                );
              },
            ),
          ],
        ),
        body: Consumer<UserSearchViewModel>(
          builder: (context, viewModel, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16.0),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) => viewModel.setSearchQuery(value),
                        textAlign: TextAlign.right,
                        decoration: InputDecoration(
                          hintText: s.searchByNameOrPhone,
                          prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                          filled: true,
                          fillColor: const Color(0xFFF3F3F3),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.green, width: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  _buildRoleChip(viewModel, '', s.all),
                                  _buildRoleChip(viewModel, 'farmer', s.farmers),
                                  _buildRoleChip(viewModel, 'buyer', s.distributors),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                Expanded(
                  child: viewModel.isLoading
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(color: Colors.green),
                              const SizedBox(height: 16),
                              Text(s.searching),
                            ],
                          ),
                        )
                      : viewModel.users.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.person_search, size: 64, color: Colors.grey),
                                  const SizedBox(height: 16),
                                  Text(
                                    s.noUsersFound,
                                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                                  ),
                                  Text(
                                    s.tryModifyingSearchCriteria,
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: viewModel.users.length,
                              padding: const EdgeInsets.all(16),
                              itemBuilder: (context, index) {
                                final user = viewModel.users[index];
                                return _buildUserCard(context, user);
                              },
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRoleChip(UserSearchViewModel viewModel, String role, String label) {
    final isSelected = viewModel.selectedRole == role;

    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: FilterChip(
        selected: isSelected,
        label: Text(label),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        backgroundColor: Colors.grey.shade200,
        selectedColor: Colors.green,
        checkmarkColor: Colors.white,
        onSelected: (selected) {
          viewModel.setRoleFilter(selected ? role : '');
          setState(() {
            _selectedRole = selected ? role : '';
          });
        },
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, UserModel user) {
    final s = S.of(context);
    Color roleColor;
    IconData roleIcon;
    String roleLabel;

    switch (user.role) {
      case UserRole.farmer:
        roleColor = Colors.green;
        roleIcon = Icons.agriculture;
        roleLabel = s.farmer;
        break;
      case UserRole.buyer:
        roleColor = Colors.blue;
        roleIcon = Icons.shopping_cart;
        roleLabel = s.distributor;
        break;
      default:
        roleColor = Colors.grey;
        roleIcon = Icons.person_outline;
        roleLabel = s.user;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          _showUserProfileDialog(context, user, roleColor, roleIcon, roleLabel);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: Image.network(
                              user.profileImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(defaultProfile, width: 30, height: 30);
                              },
                            ),
                          )
                        : Image.asset(defaultProfile, width: 30, height: 30),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: roleColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(
                        roleIcon,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          user.phoneNumber,
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: roleColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: roleColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(roleIcon, size: 12, color: roleColor),
                          const SizedBox(width: 4),
                          Text(
                            roleLabel,
                            style: TextStyle(
                              color: roleColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.phone, color: Colors.blue),
                    onPressed: () => _callUser(user.phoneNumber),
                  ),
                  IconButton(
                    icon: const Icon(Icons.message, color: Colors.green),
                    onPressed: () => _messageUser(user),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUserProfileDialog(BuildContext context, UserModel user, Color roleColor, IconData roleIcon, String roleLabel) {
    final s = S.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: Image.network(
                            user.profileImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(defaultProfile, width: 25, height: 25);
                            },
                          ),
                        )
                      : Image.asset(defaultProfile, width: 25, height: 25),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: roleColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(
                      roleIcon,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName, style: const TextStyle(fontSize: 18)),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: roleColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: roleColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(roleIcon, size: 12, color: roleColor),
                            const SizedBox(width: 4),
                            Text(
                              roleLabel,
                              style: TextStyle(
                                color: roleColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.close),
          ),
        ],
      ),
    );
  }

  void _callUser(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _messageUser(UserModel user) {
    // Implementation for messaging functionality
  }
}




// import 'package:djaj/models/user_model.dart';
// import 'package:djaj/view_models/UserSearchViewModel.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:djaj/generated/l10n.dart'; // Add this for S class

// class UserSearchScreen extends StatefulWidget {
//   const UserSearchScreen({super.key});

//   @override
//   _UserSearchScreenState createState() => _UserSearchScreenState();
// }

// class _UserSearchScreenState extends State<UserSearchScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   String _selectedRole = '';

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final s = S.of(context);

//     return ChangeNotifierProvider(
//       create: (context) => UserSearchViewModel(),
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF3F3F3),
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 0,
//           title: Text(
//             s.userSearch,
//             style: const TextStyle(color: Colors.black),
//             textAlign: TextAlign.right,
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back, color: Colors.black),
//             onPressed: () => Navigator.pop(context),
//           ),
//           actions: [
//             Consumer<UserSearchViewModel>(
//               builder: (context, viewModel, child) {
//                 return IconButton(
//                   icon: const Icon(Icons.refresh, color: Colors.black),
//                   onPressed: () => viewModel.loadUsers(),
//                 );
//               },
//             ),
//           ],
//         ),
//         body: Consumer<UserSearchViewModel>(
//           builder: (context, viewModel, child) {
//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(16.0),
//                   color: Colors.white,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       TextField(
//                         controller: _searchController,
//                         onChanged: (value) => viewModel.setSearchQuery(value),
//                         textAlign: TextAlign.right,
//                         decoration: InputDecoration(
//                           hintText: s.searchByNameOrPhone,
//                           prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
//                           filled: true,
//                           fillColor: const Color(0xFFF3F3F3),
//                           contentPadding: const EdgeInsets.symmetric(vertical: 12),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide.none,
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide(color: Colors.grey.shade200),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: const BorderSide(color: Colors.green, width: 2),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           Expanded(
//                             child: SizedBox(
//                               height: 40,
//                               child: ListView(
//                                 scrollDirection: Axis.horizontal,
//                                 children: [
//                                   _buildRoleChip(viewModel, '', s.all),
//                                   _buildRoleChip(viewModel, 'farmer', s.farmers),
//                                   _buildRoleChip(viewModel, 'buyer', s.distributors),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child: viewModel.isLoading
//                       ? Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               const CircularProgressIndicator(color: Colors.green),
//                               const SizedBox(height: 16),
//                               Text(s.searching),
//                             ],
//                           ),
//                         )
//                       : viewModel.users.isEmpty
//                           ? Center(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   const Icon(Icons.person_search, size: 64, color: Colors.grey),
//                                   const SizedBox(height: 16),
//                                   Text(
//                                     s.noUsersFound,
//                                     style: const TextStyle(fontSize: 18, color: Colors.grey),
//                                   ),
//                                   Text(
//                                     s.tryModifyingSearchCriteria,
//                                     style: const TextStyle(color: Colors.grey),
//                                   ),
//                                 ],
//                               ),
//                             )
//                           : ListView.builder(
//                               itemCount: viewModel.users.length,
//                               padding: const EdgeInsets.all(16),
//                               itemBuilder: (context, index) {
//                                 final user = viewModel.users[index];
//                                 return _buildUserCard(context, user);
//                               },
//                             ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildRoleChip(UserSearchViewModel viewModel, String role, String label) {
//     final isSelected = viewModel.selectedRole == role;

//     return Padding(
//       padding: const EdgeInsets.only(left: 8.0),
//       child: FilterChip(
//         selected: isSelected,
//         label: Text(label),
//         labelStyle: TextStyle(
//           color: isSelected ? Colors.white : Colors.black,
//           fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//         ),
//         backgroundColor: Colors.grey.shade200,
//         selectedColor: Colors.green,
//         checkmarkColor: Colors.white,
//         onSelected: (selected) {
//           viewModel.setRoleFilter(selected ? role : '');
//           setState(() {
//             _selectedRole = selected ? role : '';
//           });
//         },
//       ),
//     );
//   }

//   Widget _buildUserCard(BuildContext context, UserModel user) {
//     final s = S.of(context);
//     Color roleColor;
//     IconData roleIcon;
//     String roleLabel;

//     switch (user.role) {
//       case UserRole.farmer:
//         roleColor = Colors.green;
//         roleIcon = Icons.agriculture;
//         roleLabel = s.farmer;
//         break;
//       case UserRole.buyer:
//         roleColor = Colors.blue;
//         roleIcon = Icons.shopping_cart;
//         roleLabel = s.distributor;
//         break;
//       default:
//         roleColor = Colors.grey;
//         roleIcon = Icons.person_outline;
//         roleLabel = s.user;
//     }

//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: () {
//           _showUserProfileDialog(context, user, roleColor, roleIcon, roleLabel);
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             children: [
//               Stack(
//                 children: [
//                   Container(
//                     width: 60,
//                     height: 60,
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade200,
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                     child: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
//                         ? ClipRRect(
//                             borderRadius: BorderRadius.circular(30),
//                             child: Image.network(
//                               user.profileImageUrl!,
//                               fit: BoxFit.cover,
//                               errorBuilder: (context, error, stackTrace) {
//                                 return const Icon(Icons.person, size: 30, color: Colors.grey);
//                               },
//                             ),
//                           )
//                         : const Icon(Icons.person, size: 30, color: Colors.grey),
//                   ),
//                   Positioned(
//                     bottom: 0,
//                     left: 0,
//                     child: Container(
//                       padding: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: roleColor,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: Colors.white, width: 2),
//                       ),
//                       child: Icon(
//                         roleIcon,
//                         size: 14,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       user.fullName,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Row(
//                       children: [
//                         Icon(Icons.phone, size: 14, color: Colors.grey[600]),
//                         const SizedBox(width: 4),
//                         Text(
//                           user.phoneNumber,
//                           style: TextStyle(color: Colors.grey[600], fontSize: 14),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: roleColor.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: roleColor.withOpacity(0.3)),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(roleIcon, size: 12, color: roleColor),
//                           const SizedBox(width: 4),
//                           Text(
//                             roleLabel,
//                             style: TextStyle(
//                               color: roleColor,
//                               fontSize: 12,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Column(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.phone, color: Colors.blue),
//                     onPressed: () => _callUser(user.phoneNumber),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.message, color: Colors.green),
//                     onPressed: () => _messageUser(user),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showUserProfileDialog(BuildContext context, UserModel user, Color roleColor, IconData roleIcon, String roleLabel) {
//     final s = S.of(context);

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Row(
//           children: [
//             Stack(
//               children: [
//                 Container(
//                   width: 50,
//                   height: 50,
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade200,
//                     borderRadius: BorderRadius.circular(25),
//                   ),
//                   child: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
//                       ? ClipRRect(
//                           borderRadius: BorderRadius.circular(25),
//                           child: Image.network(
//                             user.profileImageUrl!,
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) {
//                               return const Icon(Icons.person, size: 25, color: Colors.grey);
//                             },
//                           ),
//                         )
//                       : const Icon(Icons.person, size: 25, color: Colors.grey),
//                 ),
//                 Positioned(
//                   bottom: 0,
//                   left: 0,
//                   child: Container(
//                     padding: const EdgeInsets.all(4),
//                     decoration: BoxDecoration(
//                       color: roleColor,
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(color: Colors.white, width: 2),
//                     ),
//                     child: Icon(
//                       roleIcon,
//                       size: 12,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(user.fullName, style: const TextStyle(fontSize: 18)),
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                         decoration: BoxDecoration(
//                           color: roleColor.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(color: roleColor.withOpacity(0.3)),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(roleIcon, size: 12, color: roleColor),
//                             const SizedBox(width: 4),
//                             Text(
//                               roleLabel,
//                               style: TextStyle(
//                                 color: roleColor,
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         content: const Column(
//           mainAxisSize: MainAxisSize.min,
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: Text(s.close),
//           ),
//         ],
//       ),
//     );
//   }

//   void _callUser(String phoneNumber) async {
//     final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
//     if (await canLaunchUrl(launchUri)) {
//       await launchUrl(launchUri);
//     }
//   }

//   void _messageUser(UserModel user) {
//     // Implementation for messaging functionality
//   }
// }


























// import 'package:djaj/models/user_model.dart';
// import 'package:djaj/view_models/UserSearchViewModel.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart';

// class UserSearchScreen extends StatefulWidget {
//   const UserSearchScreen({super.key});

//   @override
//   _UserSearchScreenState createState() => _UserSearchScreenState();
// }

// class _UserSearchScreenState extends State<UserSearchScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   String _selectedRole = '';

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (context) => UserSearchViewModel(),
//       child: Directionality(
//         textDirection: TextDirection.rtl,  // <-- هنا يتم ضبط اتجاه النص من اليمين لليسار
//         child: Scaffold(
//           backgroundColor: const Color(0xFFF3F3F3),
//           appBar: AppBar(
//             backgroundColor: Colors.white,
//             elevation: 0,
//             title: const Text(
//               'بحث المستخدمين', // يمكنك تعديل النص حسب اللغة المطلوبة
//               style: TextStyle(color: Colors.black),
//               textAlign: TextAlign.right, // لضبط محاذاة النص لليمين
//             ),
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.black),
//               onPressed: () => Navigator.pop(context),
//             ),
//             actions: [
//               Consumer<UserSearchViewModel>(
//                 builder: (context, viewModel, child) {
//                   return IconButton(
//                     icon: const Icon(Icons.refresh, color: Colors.black),
//                     onPressed: () => viewModel.loadUsers(),
//                   );
//                 },
//               ),
//             ],
//           ),
//           body: Consumer<UserSearchViewModel>(
//             builder: (context, viewModel, child) {
//               return Column(
//                 crossAxisAlignment: CrossAxisAlignment.start, // مع RTL يعني البداية على اليمين
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(16.0),
//                     color: Colors.white,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         TextField(
//                           controller: _searchController,
//                           onChanged: (value) => viewModel.setSearchQuery(value),
//                           textAlign: TextAlign.right, // محاذاة النص داخل الحقل إلى اليمين
//                           decoration: InputDecoration(
//                             hintText: "ابحث بالاسم أو رقم الهاتف...",
//                             prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
//                             filled: true,
//                             fillColor: const Color(0xFFF3F3F3),
//                             contentPadding: const EdgeInsets.symmetric(vertical: 12),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide.none,
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide(color: Colors.grey.shade200),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: const BorderSide(color: Colors.green, width: 2),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 12),

//                         // أزرار تصفية الأدوار
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.end,
//                           children: [
//                             Expanded(
//                               child: SizedBox(
//                                 height: 40,
//                                 child: ListView(
//                                   scrollDirection: Axis.horizontal,
//                                   // reverse: true, // عكس اتجاه التمرير لأزرار الدور لتتناسب مع RTL
//                                 children: [
//                                   _buildRoleChip(viewModel, '', 'الكل'),
//                                   _buildRoleChip(viewModel, 'farmer', 'المربين'),
//                                   _buildRoleChip(viewModel, 'buyer', 'الموزعين'),
//                                 ],

//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),

//                         const SizedBox(height: 8),
//                         // _buildRoleStatistics(viewModel),
//                       ],
//                     ),
//                   ),

//                   Expanded(
//                     child: viewModel.isLoading
//                         ? const Center(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 CircularProgressIndicator(color: Colors.green),
//                                 SizedBox(height: 16),
//                                 Text('جارٍ البحث...'),
//                               ],
//                             ),
//                           )
//                         : viewModel.users.isEmpty
//                             ? const Center(
//                                 child: Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(Icons.person_search, size: 64, color: Colors.grey),
//                                     SizedBox(height: 16),
//                                     Text(
//                                       'لم يتم العثور على مستخدمين',
//                                       style: TextStyle(fontSize: 18, color: Colors.grey),
//                                     ),
//                                     Text(
//                                       'حاول تعديل معايير البحث',
//                                       style: TextStyle(color: Colors.grey),
//                                     ),
//                                   ],
//                                 ),
//                               )
//                             : ListView.builder(
//                                 itemCount: viewModel.users.length,
//                                 padding: const EdgeInsets.all(16),
//                                 itemBuilder: (context, index) {
//                                   final user = viewModel.users[index];
//                                   return _buildUserCard(context, user);
//                                 },
//                               ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildRoleChip(UserSearchViewModel viewModel, String role, String label) {
//     final isSelected = viewModel.selectedRole == role;

//     return Padding(
//       padding: const EdgeInsets.only(left: 8.0), // بدل right إلى left لأن الاتجاه RTL
//       child: FilterChip(
//         selected: isSelected,
//         label: Text(label),
//         labelStyle: TextStyle(
//           color: isSelected ? Colors.white : Colors.black,
//           fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//         ),
//         backgroundColor: Colors.grey.shade200,
//         selectedColor: Colors.green,
//         checkmarkColor: Colors.white,
//         onSelected: (selected) {
//           viewModel.setRoleFilter(selected ? role : '');
//           setState(() {
//             _selectedRole = selected ? role : '';
//           });
//         },
//       ),
//     );
//   }

//   Widget _buildRoleStatistics(UserSearchViewModel viewModel) {
//     final counts = viewModel.getUserCountByRole();

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade50,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceAround,
//         children: [
//           _buildStatItem(Icons.agriculture, 'المزارعون', counts['farmer'] ?? 0, Colors.green),
//           Container(width: 1, height: 30, color: Colors.grey.shade300),
//           _buildStatItem(Icons.shopping_cart, 'المشترون', counts['buyer'] ?? 0, Colors.blue),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatItem(IconData icon, String label, int count, Color color) {
//     return Row(
//       children: [
//         Icon(icon, size: 16, color: color),
//         const SizedBox(width: 4),
//         Text(
//           '$count $label',
//           style: TextStyle(
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//             color: color,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildUserCard(BuildContext context, UserModel user) {
//     Color roleColor;
//     IconData roleIcon;
//     String roleLabel;

//     switch (user.role) {
//       case UserRole.farmer:
//         roleColor = Colors.green;
//         roleIcon = Icons.agriculture;
//         roleLabel = 'مربي';
//         break;
//       case UserRole.buyer:
//         roleColor = Colors.blue;
//         roleIcon = Icons.shopping_cart;
//         roleLabel = 'موزع';
//         break;
//       default:
//         roleColor = Colors.grey;
//         roleIcon = Icons.person_outline;
//         roleLabel = 'مستخدم';
//     }


//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: () {
//           _showUserProfileDialog(context, user, roleColor, roleIcon, roleLabel);
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             textDirection: TextDirection.rtl, // لتعديل اتجاه صف المستخدم
//             children: [
//               Stack(
//                 children: [
//                   Container(
//                     width: 60,
//                     height: 60,
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade200,
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                     child: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
//                         ? ClipRRect(
//                             borderRadius: BorderRadius.circular(30),
//                             child: Image.network(
//                               user.profileImageUrl!,
//                               fit: BoxFit.cover,
//                               errorBuilder: (context, error, stackTrace) {
//                                 return const Icon(Icons.person, size: 30, color: Colors.grey);
//                               },
//                             ),
//                           )
//                         : const Icon(Icons.person, size: 30, color: Colors.grey),
//                   ),
//                   Positioned(
//                     bottom: 0,
//                     left: 0,  // عوض right بـ left بسبب RTL
//                     child: Container(
//                       padding: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: roleColor,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: Colors.white, width: 2),
//                       ),
//                       child: Icon(
//                         roleIcon,
//                         size: 14,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(width: 16),

//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       user.fullName,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                       ),
//                       textAlign: TextAlign.right, // محاذاة الاسم إلى اليمين
//                     ),
//                     const SizedBox(height: 4),
//                     Row(
//                       children: [
//                         Icon(Icons.phone, size: 14, color: Colors.grey[600]),
//                         const SizedBox(width: 4),
//                         Text(
//                           user.phoneNumber,
//                           style: TextStyle(color: Colors.grey[600], fontSize: 14),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: roleColor.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: roleColor.withOpacity(0.3)),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(roleIcon, size: 12, color: roleColor),
//                           const SizedBox(width: 4),
//                           Text(
//                             roleLabel,
//                             style: TextStyle(
//                               color: roleColor,
//                               fontSize: 12,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               Column(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.phone, color: Colors.blue),
//                     onPressed: () => _callUser(user.phoneNumber),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.message, color: Colors.green),
//                     onPressed: () => _messageUser(user),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showUserProfileDialog(BuildContext context, UserModel user, Color roleColor, IconData roleIcon, String roleLabel) {
//     showDialog(
//       context: context,
//       builder: (context) => Directionality(
//         textDirection: TextDirection.rtl,
//         child: AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           title: Row(
//             children: [
//               Stack(
//                 children: [
//                   Container(
//                     width: 50,
//                     height: 50,
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade200,
//                       borderRadius: BorderRadius.circular(25),
//                     ),
//                     child: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
//                         ? ClipRRect(
//                             borderRadius: BorderRadius.circular(25),
//                             child: Image.network(
//                               user.profileImageUrl!,
//                               fit: BoxFit.cover,
//                               errorBuilder: (context, error, stackTrace) {
//                                 return const Icon(Icons.person, size: 25, color: Colors.grey);
//                               },
//                             ),
//                           )
//                         : const Icon(Icons.person, size: 25, color: Colors.grey),
//                   ),
//                   Positioned(
//                     bottom: 0,
//                     left: 0,
//                     child: Container(
//                       padding: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: roleColor,
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: Colors.white, width: 2),
//                       ),
//                       child: Icon(
//                         roleIcon,
//                         size: 12,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(user.fullName, style: const TextStyle(fontSize: 18), textAlign: TextAlign.right),
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                           decoration: BoxDecoration(
//                             color: roleColor.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(color: roleColor.withOpacity(0.3)),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(roleIcon, size: 12, color: roleColor),
//                               const SizedBox(width: 4),
//                               Text(
//                                 roleLabel,
//                                 style: TextStyle(
//                                   color: roleColor,
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           content: const Column(
//             mainAxisSize: MainAxisSize.min,

//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('إغلاق'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _callUser(String phoneNumber) async {
//     final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
//     if (await canLaunchUrl(launchUri)) {
//       await launchUrl(launchUri);
//     }
//   }

//   void _messageUser(UserModel user) {
//     // تنفيذ إرسال رسالة أو فتح تطبيق المراسلة
//   }
// }
