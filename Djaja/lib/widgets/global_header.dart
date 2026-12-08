// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../models/farm_statistics.dart';

// class GlobalHeader extends StatelessWidget {
//   final FarmStatistics statistics;

//   const GlobalHeader({
//     super.key,
//     required this.statistics,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isSmallScreen = screenWidth < 600;

//     return Container(
//       padding: EdgeInsets.symmetric(
//         vertical: isSmallScreen ? 12 : 16,
//         horizontal: isSmallScreen ? 12 : 20,
//       ),
//       decoration: const BoxDecoration(
//         color: Color.fromARGB(255, 180, 239, 243),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(16),
//           bottomRight: Radius.circular(16),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header icon + title + date
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       'لوحة تحكم المزارع',
//                       style: TextStyle(
//                         fontSize: isSmallScreen ? 18 : 22,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Text(
//                       'إحصائيات محسوبة من السجلات اليومية - ${DateFormat.yMMMM().format(DateTime.now())}',
//                       style: TextStyle(
//                         fontSize: isSmallScreen ? 12 : 14,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Container(
//                 padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.9),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(
//                   Icons.dashboard,
//                   color: Colors.green.shade700,
//                   size: isSmallScreen ? 20 : 28,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),

//           // Statistics row
//           Row(
//             children: [
//               _buildStatCell(
//                 'العلف',
//                 '${NumberFormat('#,###').format(statistics.totalFeed.round())} كغ',
//                 Icons.restaurant,
//                 Colors.orange,
//                 isSmallScreen,
//               ),
//               _buildStatCell(
//                 'الدجاج الحي',
//                 NumberFormat('#,###').format(statistics.liveChickens),
//                 Icons.pets,
//                 Colors.green,
//                 isSmallScreen,
//               ),
//               _buildStatCell(
//                 'الدجاج الميت',
//                 NumberFormat('#,###').format(statistics.totalDeadChickens),
//                 Icons.warning,
//                 Colors.red,
//                 isSmallScreen,
//               ),
//               _buildStatCell(
//                 'إجمالي الدجاج',
//                 NumberFormat('#,###').format(statistics.totalChickens),
//                 Icons.group,
//                 Colors.blue,
//                 isSmallScreen,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatCell(
//     String label,
//     String value,
//     IconData icon,
//     Color color,
//     bool isSmallScreen,
//   ) {
//     return Expanded(
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(icon, size: isSmallScreen ? 14 : 16, color: color),
//               const SizedBox(width: 4),
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: isSmallScreen ? 10 : 12,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: isSmallScreen ? 12 : 14,
//               // fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
