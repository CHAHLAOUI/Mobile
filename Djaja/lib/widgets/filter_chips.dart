// import 'package:djaj/view_models/farm_list_viewmodel.dart';
// import 'package:flutter/material.dart';


// class FilterChips extends StatelessWidget {
//   final FarmFilter selectedFilter;
//   final Function(FarmFilter) onFilterChanged;

//   const FilterChips({
//     super.key,
//     required this.selectedFilter,
//     required this.onFilterChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         children: [
//           _buildFilterChip('الكل', FarmFilter.all, Colors.blue),
//           const SizedBox(width: 8),
//           _buildFilterChip('نشط', FarmFilter.active, Colors.green),
//           const SizedBox(width: 8),
//           _buildFilterChip('غير نشط', FarmFilter.inactive, Colors.orange),
//           const SizedBox(width: 8),
//           _buildFilterChip('مغلق', FarmFilter.closed, Colors.red),
//         ],
//       ),
//     );
//   }

//   Widget _buildFilterChip(String label, FarmFilter filter, Color color) {
//     final isSelected = selectedFilter == filter;
    
//     return FilterChip(
//       label: Text(
//         label,
//         style: TextStyle(
//           color: isSelected ? Colors.white : color,
//           fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//         ),
//       ),
//       selected: isSelected,
//       onSelected: (_) => onFilterChanged(filter),
//       backgroundColor: Colors.white,
//       selectedColor: color,
//       checkmarkColor: Colors.white,
//       side: BorderSide(color: color),
//     );
//   }
// }
