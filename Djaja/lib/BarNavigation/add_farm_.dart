import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:djaj/BarNavigation/SelectSupervisorScreen.dart';
import 'package:djaj/BarNavigation/firebase_serv.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/farm_model.dart';

class AddFarmScreen extends StatefulWidget {
  final Farm? farmToEdit; // Paramètre optionnel pour édition

  const AddFarmScreen({super.key, this.farmToEdit});

  @override
  _AddFarmScreenState createState() => _AddFarmScreenState();
}

class _AddFarmScreenState extends State<AddFarmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _villeController = TextEditingController();
  final _pouletController = TextEditingController();
  FarmStatus _selectedStatus = FarmStatus.active;
  bool _isLoading = false;
  List<String> selectedSupervisorIds = [];

  @override
  void initState() {
    super.initState();
    if (widget.farmToEdit != null) {
      _nameController.text = widget.farmToEdit!.farmName;
      _villeController.text = widget.farmToEdit!.ville;
      _pouletController.text = widget.farmToEdit!.nombrePoulet.toString();
      _selectedStatus = widget.farmToEdit!.farmStatus;
      selectedSupervisorIds = List.from(widget.farmToEdit!.supervisorIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.farmToEdit == null ? 'إضافة مزرعة جديدة' : 'تعديل المزرعة'),
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
        ),
        backgroundColor: const Color(0xFFF5F5F5),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle('معلومات المزرعة'),
              const SizedBox(height: 12),
              _buildTextField(_nameController, 'اسم المزرعة'),
              const SizedBox(height: 12),
              _buildTextField(_villeController, 'المدينة'),
              const SizedBox(height: 12),
              _buildTextField(_pouletController, 'عدد الدجاج', isNumber: true),
              const SizedBox(height: 12),
              _buildDropdownStatus(),
              const SizedBox(height: 20),
              _buildSectionTitle('المشرفون'),
              const SizedBox(height: 10),
              _buildSupervisorSelector(),
              const SizedBox(height: 32),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'الرجاء إدخال $label';
        if (isNumber && int.tryParse(value) == null) return 'الرجاء إدخال رقم صحيح';
        return null;
      },
    );
  }

  Widget _buildDropdownStatus() {
    return DropdownButtonFormField<FarmStatus>(
      value: _selectedStatus,
      decoration: InputDecoration(
        labelText: 'حالة المزرعة',
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: FarmStatus.values.map((status) {
        return DropdownMenuItem(
          value: status,
          child: Text(_getStatusText(status)),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) setState(() => _selectedStatus = value);
      },
    );
  }

  Widget _buildSupervisorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: _openSupervisorSelector,
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(
            selectedSupervisorIds.isEmpty
                ? 'اختيار مشرفين'
                : 'تم اختيار ${selectedSupervisorIds.length} مشرف',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 10),
        ...selectedSupervisorIds.map((id) => FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(id).get(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.data() == null) {
                  return const SizedBox.shrink();
                }
                final data = snapshot.data!.data()! as Map<String, dynamic>;
                final name = '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim();

                return Card(
                  elevation: 1,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: data['profileImageUrl'] != null && data['profileImageUrl'].toString().isNotEmpty
                          ? NetworkImage(data['profileImageUrl'])
                          : null,
                      child: data['profileImageUrl'] == null || data['profileImageUrl'].toString().isEmpty
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(name.isNotEmpty ? name : 'بدون اسم'),
                  ),
                );
              },
            )),
      ],
    );
  }

  Future<void> _openSupervisorSelector() async {
    final result = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
        builder: (_) => SelectSupervisorScreen(initiallySelected: selectedSupervisorIds),
      ),
    );

    if (result != null) {
      setState(() {
        selectedSupervisorIds = result;
      });
    }
  }

  String _getStatusText(FarmStatus status) {
    switch (status) {
      case FarmStatus.active:
        return 'نشط';
      case FarmStatus.inactive:
        return 'غير نشط';
      case FarmStatus.closed:
        return 'مغلق';
    }
  }

  Future<void> _saveFarm() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedSupervisorIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار مشرف واحد على الأقل')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) throw Exception('المستخدم غير مسجل الدخول');

      final farm = Farm(
        id: widget.farmToEdit?.id ?? '', // garder id si édition
        farmName: _nameController.text.trim(),
        ville: _villeController.text.trim(),
        nombrePoulet: int.parse(_pouletController.text),
        farmStatus: _selectedStatus,
        supervisorIds: selectedSupervisorIds,
        workerNames: widget.farmToEdit?.workerNames ?? [],
        createdAt: widget.farmToEdit?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        ownerId: currentUser.uid,
      );

      if (widget.farmToEdit == null) {
        await FirebaseService.createFarm(farm);
      } else {
        await FirebaseService.updateFarm(farm);
      }

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في حفظ المزرعة: ${e.toString()}'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveFarm,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white))
            : Text(widget.farmToEdit == null ? 'حفظ المزرعة' : 'تحديث المزرعة', style: const TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _villeController.dispose();
    _pouletController.dispose();
    super.dispose();
  }
}
