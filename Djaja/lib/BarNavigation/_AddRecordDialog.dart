import 'package:djaj/BarNavigation/firebase_serv.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/day_record.dart';
import '../generated/l10n.dart';

class AddRecordDialog extends StatefulWidget {
  final String farmId;
  final DayRecord? recordToEdit;
  final VoidCallback onSaved;

  const AddRecordDialog({
    required this.farmId,
    this.recordToEdit,
    required this.onSaved,
    Key? key,
  }) : super(key: key);

  @override
  _AddRecordDialogState createState() => _AddRecordDialogState();
}

class _AddRecordDialogState extends State<AddRecordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _foodController = TextEditingController();
  final _deadController = TextEditingController();
  final _medicineController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.recordToEdit != null) {
      final record = widget.recordToEdit!;
      _selectedDate = record.date;
      _ageController.text = record.age.toString();
      _foodController.text = record.foodKg.toString();
      _deadController.text = record.dead.toString();
      _medicineController.text = record.medicine;
      _notesController.text = record.notes;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(widget.recordToEdit != null ? s.editRecord : s.addNewRecord),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('${s.date}: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) setState(() => _selectedDate = date);
                },
              ),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: s.ageDays),
                validator: (value) {
                  if (value == null || value.isEmpty) return s.pleaseEnterAge;
                  if (int.tryParse(value) == null) return s.pleaseEnterValidNumber;
                  return null;
                },
              ),
              TextFormField(
                controller: _foodController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: s.feedAmount),
                validator: (value) {
                  if (value == null || value.isEmpty) return s.pleaseEnterFeedAmount;
                  if (double.tryParse(value) == null) return s.pleaseEnterValidNumber;
                  return null;
                },
              ),
              TextFormField(
                controller: _deadController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: s.deadCount),
                validator: (value) {
                  if (value == null || value.isEmpty) return s.pleaseEnterDeadCount;
                  if (int.tryParse(value) == null) return s.pleaseEnterValidNumber;
                  return null;
                },
              ),
              TextFormField(
                controller: _medicineController,
                decoration: InputDecoration(labelText: s.medicine),
              ),
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(labelText: s.remarks),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveRecord,
          child: _isLoading
              ? const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(color: Colors.green, strokeWidth: 2),
                )
              : Text(widget.recordToEdit != null ? s.edit : s.save),
        ),
      ],
    );
  }

  Future<void> _saveRecord() async {
    final s = S.of(context);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      DateTime today = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);

      if (widget.recordToEdit == null) {
        bool dateExists = await FirebaseService.checkDayRecordExists(widget.farmId, today);
        if (dateExists) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.recordExistsForDate), backgroundColor: Colors.red),
          );
          setState(() => _isLoading = false);
          return;
        }
      }

      final docRef = widget.recordToEdit == null
          ? FirebaseFirestore.instance.collection('farms').doc(widget.farmId).collection('dayRecords').doc()
          : FirebaseFirestore.instance.collection('farms').doc(widget.farmId).collection('dayRecords').doc(widget.recordToEdit!.id);

      final newRecord = DayRecord(
        id: docRef.id,
        farmId: widget.farmId,
        date: today,
        age: int.parse(_ageController.text),
        foodKg: double.parse(_foodController.text),
        dead: int.parse(_deadController.text),
        medicine: _medicineController.text,
        notes: _notesController.text,
        createdAt: widget.recordToEdit?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await docRef.set(newRecord.toMap());

      widget.onSaved();
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${s.saveRecordError}: ${e.toString()}'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
