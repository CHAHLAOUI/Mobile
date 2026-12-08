import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SelectSupervisorScreen extends StatefulWidget {
  final List<String> initiallySelected;

  const SelectSupervisorScreen({
    Key? key,
    this.initiallySelected = const [],
  }) : super(key: key);

  @override
  State<SelectSupervisorScreen> createState() => _SelectSupervisorScreenState();
}

class _SelectSupervisorScreenState extends State<SelectSupervisorScreen> {
  List<Map<String, dynamic>> allSupervisors = [];
  List<Map<String, dynamic>> filteredSupervisors = [];
  List<String> selectedSupervisorIds = [];
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedSupervisorIds = List.from(widget.initiallySelected);
    _fetchSupervisors();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchSupervisors() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'farmer')
        .get();

    allSupervisors = snapshot.docs.map((doc) {
      final data = doc.data();
      final fullName = '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim();
      final image = data['profileImageUrl'] ?? '';

      return {
        'id': doc.id,
        'name': fullName.isNotEmpty ? fullName : 'بدون اسم',
        'image': image,
      };
    }).toList();

    setState(() {
      filteredSupervisors = allSupervisors;
      isLoading = false;
    });
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredSupervisors = allSupervisors.where((s) {
        return s['name'].toLowerCase().contains(query);
      }).toList();
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (selectedSupervisorIds.contains(id)) {
        selectedSupervisorIds.remove(id);
      } else {
        selectedSupervisorIds.add(id);
      }
    });
  }

  void _confirmSelection() {
    Navigator.pop(context, selectedSupervisorIds);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F6F6),
        appBar: AppBar(
          title: const Text('اختيار المشرفين'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          actions: [
            TextButton(
              onPressed: _confirmSelection,
              child: const Text(
                'حفظ',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(
                      color: Colors.green,
                      strokeWidth: 2, 
                    ))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'ابحث عن مشرف...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: filteredSupervisors.isEmpty
                        ? const Center(child: Text('لا يوجد مشرفون'))
                        : ListView.builder(
                            itemCount: filteredSupervisors.length,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemBuilder: (context, index) {
                              final supervisor = filteredSupervisors[index];
                              final isSelected = selectedSupervisorIds.contains(supervisor['id']);

return Card(
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  elevation: 3,
  margin: const EdgeInsets.symmetric(vertical: 8),
  child: InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => _toggleSelection(supervisor['id']),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: supervisor['image'].isNotEmpty
                ? NetworkImage(supervisor['image'])
                : null,
            backgroundColor: Colors.grey.shade300,
            child: supervisor['image'].isEmpty
                ? const Icon(Icons.person, color: Colors.black54, size: 30)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  supervisor['name'],
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'مشرف', // يمكنك تغييره لاحقًا حسب البيانات
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selectedSupervisorIds.contains(supervisor['id'])
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked,
            color: selectedSupervisorIds.contains(supervisor['id']) ? Colors.green : Colors.grey,
            size: 28,
          ),
        ],
      ),
    ),
  ),
);

                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
