import 'package:flutter/material.dart';
import '../models/client_data.dart';

class AddClientDialog extends StatefulWidget {
  final ClientData? client;

  const AddClientDialog({Key? key, this.client}) : super(key: key);

  @override
  _AddClientDialogState createState() => _AddClientDialogState();
}

class _AddClientDialogState extends State<AddClientDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _cityController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.client?.name ?? '');
    _phoneController = TextEditingController(text: widget.client?.phone ?? '');
    _cityController = TextEditingController(text: widget.client?.city ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(widget.client == null ? 'إضافة عميل جديد' : 'تعديل العميل'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'اسم العميل'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'الرجاء إدخال اسم العميل';
                    } else if (!RegExp(r"^[\u0600-\u06FFa-zA-Z\s]+$").hasMatch(value)) {
                      return 'اسم غير صالح (يجب أن يحتوي فقط على حروف)';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'الرجاء إدخال رقم الهاتف';
                    } else if (!RegExp(r'^\d+$').hasMatch(value)) {
                      return 'رقم الهاتف يجب أن يحتوي على أرقام فقط';
                    } else if (value.length < 10) {
                      return 'رقم الهاتف قصير جداً';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(labelText: 'المدينة'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'الرجاء إدخال المدينة';
                    } else if (!RegExp(r"^[\u0600-\u06FFa-zA-Z\s]+$").hasMatch(value)) {
                      return 'اسم المدينة غير صالح';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final newClient = ClientData(
                  id: widget.client?.id ?? '',
                  name: _nameController.text.trim(),
                  phone: _phoneController.text.trim(),
                  city: _cityController.text.trim(),
                  createdAt: widget.client?.createdAt ?? DateTime.now(),
                  updatedAt: DateTime.now(),
                  totalOrders: widget.client?.totalOrders ?? 0,
                  lastVisit: widget.client?.lastVisit ?? DateTime.now(),
                );
                Navigator.pop(context, newClient);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text(widget.client == null ? 'إضافة' : 'حفظ'),
          ),
        ],
      ),
    );
  }
}

