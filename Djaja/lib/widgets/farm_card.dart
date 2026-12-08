import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/farm_model.dart';

class FarmCard extends StatelessWidget {
  final Farm farm;
  final String supervisorNames;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const FarmCard({
    super.key,
    required this.farm,
    required this.supervisorNames,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          // Navigate to farm details
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Header row
              Row(
                children: [
                  _buildPopupMenu(),
                  const SizedBox(width: 4),
                  _buildStatusBadge(farm.farmStatus),
                  const Spacer(),
                  Expanded(
                    child: Text(
                      farm.farmName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.agriculture,
                      color: Colors.green,
                      size: 24,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Location
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    farm.ville,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.location_on, color: Colors.grey[600], size: 18),
                ],
              ),

              const SizedBox(height: 8),

              // Chicken count
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${NumberFormat('#,###').format(farm.nombrePoulet)} دجاجة',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.pets, color: Colors.grey[600], size: 18),
                ],
              ),

              // Supervisors
              if (farm.supervisorIds.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        supervisorNames,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blueGrey[700],
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.supervised_user_circle,
                        color: Colors.blueGrey, size: 18),
                  ],
                ),
              ],

              const SizedBox(height: 16),

              // Created date
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'تم الإنشاء: ${DateFormat('dd/MM/yyyy').format(farm.createdAt)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopupMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.grey),
      onSelected: (value) {
        if (value == 'edit') {
          onEdit();
        } else if (value == 'delete') {
          onDelete();
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'edit',
          child: ListTile(
            leading: Icon(Icons.edit, color: Colors.blue),
            title: Text('تعديل'),
          ),
        ),
        const PopupMenuItem<String>(
          value: 'delete',
          child: ListTile(
            leading: Icon(Icons.delete, color: Colors.red),
            title: Text('حذف'),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(FarmStatus status) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case FarmStatus.active:
        color = Colors.green;
        text = 'نشط';
        icon = Icons.check_circle;
        break;
      case FarmStatus.inactive:
        color = Colors.orange;
        text = 'غير نشط';
        icon = Icons.pause_circle;
        break;
      case FarmStatus.closed:
        color = Colors.red;
        text = 'مغلق';
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        text = 'غير معروف';
        icon = Icons.help_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          Icon(icon, color: color, size: 14),
        ],
      ),
    );
  }
}
