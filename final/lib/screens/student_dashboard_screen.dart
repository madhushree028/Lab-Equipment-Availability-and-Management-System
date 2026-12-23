import 'package:flutter/material.dart';
import '../models/equipment.dart';
import '../widgets/app_scope.dart';
import '../widgets/delete_request_dialog.dart';
import '../widgets/status_chip.dart';
import 'login_page.dart';

class StudentDashboardScreen extends StatefulWidget {
  final String username;

  const StudentDashboardScreen({
    super.key,
    required this.username,
  });

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showRequestDialog(BuildContext context, Equipment item) {
    final qtyController = TextEditingController(text: '1');
    final purposeController = TextEditingController(text: 'Chemistry Lab Practical');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.science, color: Color(0xFF0288D1)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Request ${item.name}',
                style: const TextStyle(fontSize: 16, color: Color(0xFF0288D1), fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7FA),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Stock:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('${item.quantity} units'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Available:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                      Text('${item.availableQuantity} units', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Damaged:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                      Text('${item.damagedQuantity} units', style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Requested Quantity',
                prefixIcon: Icon(Icons.numbers, color: Color(0xFF0288D1)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: purposeController,
              decoration: const InputDecoration(
                labelText: 'Experiment Purpose / Lab Class',
                prefixIcon: Icon(Icons.assignment, color: Color(0xFF0288D1)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final qty = int.tryParse(qtyController.text.trim()) ?? 0;
              if (qty > 0) {
                final labData = LabScope.of(context);
                final err = await labData.issueEquipment(
                  studentName: widget.username,
                  studentId: 'STU-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                  item: item,
                  quantity: qty,
                  date: DateTime.now(),
                  purpose: purposeController.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  if (err != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(err), backgroundColor: Colors.red[700]),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Request submitted for $qty unit(s) of ${item.name}'),
                        backgroundColor: Colors.green[700],
                      ),
                    );
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0288D1),
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labData = LabScope.of(context);
    final myIssues = labData.issues.where((i) => i.studentName.toLowerCase() == widget.username.toLowerCase()).toList();

    final filteredEquipment = labData.equipment.where((item) {
      return item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.id.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0288D1),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.school, size: 26),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Student Lab Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text('Welcome, ${widget.username}', style: TextStyle(fontSize: 12, color: Colors.blue[100])),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.lightBlue,
          tabs: const [
            Tab(icon: Icon(Icons.science), text: 'Browse Catalog'),
            Tab(icon: Icon(Icons.assignment_turned_in), text: 'My Issued Items'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ---------------- TAB 1: STUDENT BROWSE & REQUEST CATALOG ----------------
          Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search 18+ Chemistry equipment (Beaker, Flask, Burner, pH meter)...',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF0288D1)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                  ),
                ),
              ),

              // Equipment List (2 Cards per Row Grid)
              Expanded(
                child: filteredEquipment.isEmpty
                    ? const Center(child: Text('No equipment found.'))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        itemCount: filteredEquipment.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final item = filteredEquipment[idx];
                          return Card(
                            color: Colors.white,
                            surfaceTintColor: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: Color(0xFFE0E0E0)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                children: [
                                  // Thumbnail
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 76,
                                      height: 76,
                                      color: const Color(0xFFE3F2FD),
                                      child: item.imageUrl != null
                                          ? Image.network(
                                              item.imageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(
                                                Icons.science,
                                                size: 38,
                                                color: Color(0xFF0288D1),
                                              ),
                                            )
                                          : const Icon(
                                              Icons.science,
                                              size: 38,
                                              color: Color(0xFF0288D1),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Equipment Info with CLEAR Available & Damaged Counts
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'ID: ${item.id}  •  ${item.category}  •  Location: ${item.location}',
                                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 12,
                                          runSpacing: 4,
                                          children: [
                                            Text(
                                              'Available: ${item.availableQuantity} / ${item.quantity}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: item.availableQuantity > 0 ? Colors.green[800] : Colors.red[700],
                                              ),
                                            ),
                                            if (item.damagedQuantity > 0)
                                              Text(
                                                'Damaged: ${item.damagedQuantity}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.red,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Status & Request Button
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      StatusChip(status: item.status),
                                      const SizedBox(height: 8),
                                      ElevatedButton.icon(
                                        onPressed: item.availableQuantity > 0
                                            ? () => _showRequestDialog(context, item)
                                            : null,
                                        icon: const Icon(Icons.add_shopping_cart, size: 14),
                                        label: const Text('Request', style: TextStyle(fontSize: 12)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF0288D1),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          minimumSize: Size.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          // ---------------- TAB 2: MY ISSUED ITEMS & REQUEST HISTORY ----------------
          myIssues.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text(
                        'You have no active issued equipment.',
                        style: TextStyle(fontSize: 16, color: Colors.grey[700], fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _tabController.animateTo(0),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0288D1),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Browse & Request Equipment'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: myIssues.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final rec = myIssues[idx];
                    return Card(
                      color: Colors.white,
                      surfaceTintColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFE0E0E0)),
                      ),
                      child: ListTile(
                        leading: Icon(
                          rec.isReturned ? Icons.check_circle : Icons.pending_actions,
                          color: rec.isReturned ? Colors.green[700] : Colors.orange[800],
                          size: 34,
                        ),
                        title: Text(
                          '${rec.equipmentName} (x${rec.quantity})',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        subtitle: Text(
                          'Issued Date: ${rec.issueDate.toString().split(' ')[0]}\nPurpose: ${rec.purpose}',
                          style: TextStyle(color: Colors.grey[800]),
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!rec.isReturned)
                              OutlinedButton(
                                onPressed: () async {
                                  await labData.returnEquipment(rec);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Returned ${rec.equipmentName}')),
                                    );
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF0288D1),
                                  side: const BorderSide(color: Color(0xFF0288D1)),
                                ),
                                child: const Text('Return Item'),
                              )
                            else
                              const Chip(
                                label: Text('Returned', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                backgroundColor: Color(0xFFE8F5E9),
                              ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              tooltip: rec.isReturned ? 'Delete Record' : 'Delete Request',
                              onPressed: () => showDeleteIssueRecordDialog(context, labData, rec),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}