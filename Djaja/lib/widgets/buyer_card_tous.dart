// widgets/buyer_widgets.dart
import 'package:djaj/models/buyer_farmer_model.dart';
// import 'package:djaj/models/purchase.dart';
import 'package:flutter/material.dart';

class BuyerCard extends StatelessWidget {
  final Buyer buyer;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const BuyerCard({
    Key? key,
    required this.buyer,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar with gradient
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[300]!, Colors.blue[600]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),

                // Buyer Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        buyer.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (buyer.phone.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                buyer.phone,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Weight badge
                          _buildInfoBadge(
                            '${buyer.totalWeight.toStringAsFixed(1)} kg',
                            Icons.scale,
                            Colors.green,
                          ),
                          const SizedBox(width: 8),
                          // Chicken count badge
                          _buildInfoBadge(
                            '${buyer.totalChickens}',
                            null,
                            Colors.orange,
                            emoji: '🐔',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Actions
                Column(
                  children: [
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red[600], size: 20),
                      onPressed: onDelete,
                      tooltip: 'حذف المشتري',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.grey[600],
                      size: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBadge(String text, IconData? icon, MaterialColor color, {String? emoji}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: 14, color: color[700])
          else if (emoji != null)
            Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color[700],
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class BuyerStatsHeader extends StatelessWidget {
  final Map<String, dynamic> stats;

  const BuyerStatsHeader({Key? key, required this.stats}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final totalWeight = (stats['totalWeight'] ?? 0.0) as double;
    final totalChickens = (stats['totalChickens'] ?? 0) as int;
    final totalBuyers = (stats['totalBuyers'] ?? 0) as int;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[400]!, Colors.blue[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.blue[600]!,
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              const Text(
                'إحصائيات عامة 📊',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                '${totalWeight.toStringAsFixed(1)} kg',
                'إجمالي الوزن',
                Icons.scale,
              ),
              _buildStatItem(
                '$totalChickens',
                'إجمالي الدجاج',
                null,
                emoji: '🐔',
              ),
              _buildStatItem(
                '$totalBuyers',
                'عدد المشترين',
                Icons.people,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData? icon, {String? emoji}) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, color: Colors.white, size: 18)
            else if (emoji != null)
              Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const SearchBarWidget({
    Key? key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'بحث عن مشتري...',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: onClear,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

class AddBuyerDialog extends StatefulWidget {
  final Future<bool> Function(String name, String phone) onBuyerAdded;

  const AddBuyerDialog({Key? key, required this.onBuyerAdded}) : super(key: key);

  @override
  _AddBuyerDialogState createState() => _AddBuyerDialogState();
}

class _AddBuyerDialogState extends State<AddBuyerDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'إضافة مشتري جديد 👤',
        style: TextStyle(color: Colors.blue[800]),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'اسم المشتري',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'اسم المشتري مطلوب';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('إضافة'),
        ),
      ],
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final success = await widget.onBuyerAdded(
        _nameController.text.trim(),
        _phoneController.text.trim(),
      );

      if (success && mounted) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}

class AddPurchaseDialog extends StatefulWidget {
  final Purchase? purchase; // For editing existing purchase
  final Future<bool> Function(double weight, int chickenCount) onPurchaseAdded;

  const AddPurchaseDialog({
    Key? key,
    this.purchase,
    required this.onPurchaseAdded,
  }) : super(key: key);

  @override
  _AddPurchaseDialogState createState() => _AddPurchaseDialogState();
}

class _AddPurchaseDialogState extends State<AddPurchaseDialog> {
  final _weightController = TextEditingController();
  final _chickenController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.purchase != null) {
      _weightController.text = widget.purchase!.weight.toString();
      _chickenController.text = widget.purchase!.chickenCount.toString();
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _chickenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.purchase != null;
    
    return AlertDialog(
      title: Text(
        isEditing ? 'تعديل المشترى 🔄' : 'إضافة مشترى جديد 🛒',
        style: TextStyle(color: Colors.blue[800]),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _weightController,
              decoration: const InputDecoration(
                labelText: 'الوزن (كيلو)',
                prefixIcon: Icon(Icons.scale, color: Colors.green),
                suffixText: 'kg',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الوزن مطلوب';
                }
                final weight = double.tryParse(value);
                if (weight == null || weight <= 0) {
                  return 'يجب أن يكون الوزن أكبر من صفر';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _chickenController,
              decoration: const InputDecoration(
                labelText: 'عدد الدجاج',
                prefixIcon: Text('🐔', style: TextStyle(fontSize: 20)),
                prefixIconConstraints: BoxConstraints(minWidth: 48),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'عدد الدجاج مطلوب';
                }
                final count = int.tryParse(value);
                if (count == null || count <= 0) {
                  return 'يجب أن يكون العدد أكبر من صفر';
                }
                return null;
              },
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: isEditing ? Colors.blue[600] : Colors.green[600],
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(isEditing ? 'تحديث' : 'إضافة'),
        ),
      ],
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final weight = double.parse(_weightController.text);
      final chickenCount = int.parse(_chickenController.text);

      final success = await widget.onPurchaseAdded(weight, chickenCount);

      if (success && mounted) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}

class BuyerInfoHeader extends StatelessWidget {
  final Buyer buyer;

  const BuyerInfoHeader({Key? key, required this.buyer}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[400]!, Colors.blue[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person,
              size: 35,
              color: Colors.blue[600],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  buyer.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (buyer.phone.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    buyer.phone,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryItem(
                      '${buyer.totalWeight.toInt()} kg',
                      'إجمالي الوزن',
                      Icons.scale,
                    ),
                    const SizedBox(width: 20),
                    _buildSummaryItem(
                      '${buyer.totalChickens}',
                      'إجمالي الدجاج',
                      null,
                      emoji: '🐔',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String value, String label, IconData? icon, {String? emoji}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null)
              Icon(icon, color: Colors.white, size: 16)
            else if (emoji != null)
              Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class PurchasesDataTable extends StatelessWidget {
  final List<Purchase> purchases;
  final Function(String) onDeletePurchase;
  final Function(Purchase) onEditPurchase;

  const PurchasesDataTable({
    Key? key,
    required this.purchases,
    required this.onDeletePurchase,
    required this.onEditPurchase,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DataTable(
      headingRowColor: MaterialStateProperty.all(Colors.blue[50]),
      headingTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.blue,
        fontSize: 15,
      ),
      dataTextStyle: TextStyle(
        fontSize: 13,
        color: Colors.grey[700],
      ),
      columnSpacing: 32,
      horizontalMargin: 12,
      columns: const [
        DataColumn(label: Text('رقم')),
        DataColumn(label: Text('الوزن')),
        DataColumn(label: Text('العدد🐔')),
        DataColumn(label: Text('إجراءات')),
      ],
      rows: purchases.asMap().entries.map((entry) {
        final index = entry.key;
        final purchase = entry.value;

        return DataRow(
          cells: [
            DataCell(Text('${index + 1}')),
            DataCell(Text('${purchase.weight.toInt()}')),
            DataCell(Text('${purchase.chickenCount}')),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _actionIcon(
                    icon: Icons.edit,
                    color: Colors.blue,
                    tooltip: 'تعديل',
                    onPressed: () => onEditPurchase(purchase),
                  ),
                  const SizedBox(width: 8),
                  _actionIcon(
                    icon: Icons.delete,
                    color: Colors.red,
                    tooltip: 'حذف',
                    onPressed: () => onDeletePurchase(purchase.id),
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _actionIcon({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Ink(
      // decoration: ShapeDecoration(
      //   color: color.withOpacity(0.1),
      //   shape: const CircleBorder(),
      // ),
      child: IconButton(
        icon: Icon(icon, color: color, size: 18),
        tooltip: tooltip,
        padding: const EdgeInsets.all(4),
        constraints: const BoxConstraints(),
        onPressed: onPressed,
      ),
    );
  }
}
