// import 'package:flutter/material.dart';
// import '../models/client_data.dart';

// class AddClientDialog extends StatefulWidget {
//   final ClientData client;

//   const AddClientDialog({Key? key, required this.client}) : super(key: key);

//   @override
//   _AddClientDialogState createState() => _AddClientDialogState();
// }

// class _AddClientDialogState extends State<AddClientDialog> {
//   final _formKey = GlobalKey<FormState>();
//   late TextEditingController _nameController;
//   late TextEditingController _phoneController;
//   late TextEditingController _cityController;
  
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();

//     // تهيئة القيم من العميل الممرر
//     _nameController = TextEditingController(text: widget.client.name);
//     _phoneController = TextEditingController(text: widget.client.phone);
//     _cityController = TextEditingController(text: widget.client.city);
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _phoneController.dispose();
//     _cityController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.person_add, color: Colors.green),
//             const SizedBox(width: 8),
//             const Text('إضافة عميل جديد'),
//           ],
//         ),
//         content: SizedBox(
//           width: MediaQuery.of(context).size.width * 0.9,
//           child: Form(
//             key: _formKey,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextFormField(
//                   controller: _nameController,
//                   textAlign: TextAlign.right,
//                   decoration: InputDecoration(
//                     labelText: 'اسم العميل *',
//                     prefixIcon: const Icon(Icons.person),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     filled: true,
//                     fillColor: Colors.grey[50],
//                   ),
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return 'يرجى إدخال اسم العميل';
//                     }
//                     if (value.trim().length < 2) {
//                       return 'يجب أن يكون الاسم أكثر من حرفين';
//                     }
//                     return null;
//                   },
//                 ),
                
//                 const SizedBox(height: 16),
                
//                 TextFormField(
//                   controller: _phoneController,
//                   textAlign: TextAlign.right,
//                   keyboardType: TextInputType.phone,
//                   decoration: InputDecoration(
//                     labelText: 'رقم الهاتف *',
//                     prefixIcon: const Icon(Icons.phone),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     filled: true,
//                     fillColor: Colors.grey[50],
//                     hintText: '+212600000000',
//                   ),
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return 'يرجى إدخال رقم الهاتف';
//                     }
//                     if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value.replaceAll(' ', ''))) {
//                       return 'يرجى إدخال رقم هاتف صحيح';
//                     }
//                     return null;
//                   },
//                 ),
                
//                 const SizedBox(height: 16),
                
//                 TextFormField(
//                   controller: _cityController,
//                   textAlign: TextAlign.right,
//                   decoration: InputDecoration(
//                     labelText: 'المدينة *',
//                     prefixIcon: const Icon(Icons.location_city),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     filled: true,
//                     fillColor: Colors.grey[50],
//                   ),
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return 'يرجى إدخال المدينة';
//                     }
//                     return null;
//                   },
//                 ),
                
//                 const SizedBox(height: 20),
                
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.blue.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.blue.shade200),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(Icons.info, color: Colors.blue.shade600, size: 20),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           'جميع الحقول مطلوبة',
//                           style: TextStyle(
//                             color: Colors.blue.shade600,
//                             fontSize: 12,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
//             child: const Text('إلغاء'),
//           ),
//           ElevatedButton(
//             onPressed: _isLoading ? null : _saveClient,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green,
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//             ),
//             child: _isLoading
//                 ? const SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                 : const Text('حفظ'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _saveClient() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       String newId = widget.client.id.isNotEmpty
//           ? widget.client.id
//           : DateTime.now().millisecondsSinceEpoch.toString();
      
//       ClientData newClient = ClientData(
//         id: newId,
//         name: _nameController.text.trim(),
//         phone: _phoneController.text.trim(),
//         city: _cityController.text.trim(),
//         lastVisit: widget.client.lastVisit ?? DateTime.now(),
//         totalOrders: widget.client.totalOrders ?? 0,
//       );

//       Navigator.of(context).pop(newClient);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('خطأ في إنشاء العميل: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
// }
