import 'package:flutter/material.dart';
import '../models/equipment.dart';
import '../widgets/app_scope.dart';
import '../widgets/delete_request_dialog.dart';
import '../widgets/status_chip.dart';
import 'login_page.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String username;

  const AdminDashboardScreen({
    super.key,
    required this.username,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

enum StatFilter { all, available, activeLoans, damaged }

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  StatFilter _activeFilter = StatFilter.all;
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

  void _showAddEquipmentDialog(BuildContext context) {
    final nameController = TextEditingController();
    final categoryController = TextEditingController(text: 'Glassware');
    final locationController = TextEditingController(text: 'Shelf A-1');
    final quantityController = TextEditingController();
    final imageUrlController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Add New Equipment (Admin)',
            style: TextStyle(color: Color(0xFF0288D1))),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Equipment Name (e.g. Digital Titration Burette)',
                  prefixIcon: Icon(Icons.science, color: Color(0xFF0288D1)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category, color: Color(0xFF0288D1)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Storage Location',
                  prefixIcon: Icon(Icons.place, color: Color(0xFF0288D1)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total Quantity',
                  prefixIcon: Icon(Icons.numbers, color: Color(0xFF0288D1)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'Image URL (Optional)',
                  prefixIcon: Icon(Icons.image, color: Color(0xFF0288D1)),
                  hintText: 'https://...',
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final category = categoryController.text.trim();
              final location = locationController.text.trim();
              final qty = int.tryParse(quantityController.text.trim()) ?? 0;
              final img = imageUrlController.text.trim();

              if (name.isNotEmpty && qty > 0) {
                final labData = LabScope.of(context);
                final newId = 'CHEM-0${labData.equipment.length + 1}';
                labData.addEquipment(
                  Equipment(
                    id: newId,
                    name: name,
                    quantity: qty,
                    availableQuantity: qty,
                    category: category.isEmpty ? 'Glassware' : category,
                    location: location.isEmpty ? 'Main Cabinet' : location,
                    imageUrl: img.isNotEmpty ? img : null,
                  ),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Added $name to Lab Inventory')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0288D1),
              foregroundColor: Colors.white,
            ),
            child: const Text('Save Equipment'),
          ),
        ],
      ),
    );
  }

  void _showEditStockDialog(BuildContext context, Equipment item) {
    final qtyController = TextEditingController(text: item.quantity.toString());
    final availController =
        TextEditingController(text: item.availableQuantity.toString());
    final damagedController =
        TextEditingController(text: item.damagedQuantity.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Edit Stock: ${item.name}',
            style: const TextStyle(color: Color(0xFF0288D1))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Total Quantity'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: availController,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Available Quantity'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: damagedController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Damaged Quantity'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newQty = int.tryParse(qtyController.text) ?? item.quantity;
              final newAvail =
                  int.tryParse(availController.text) ?? item.availableQuantity;
              final newDamaged =
                  int.tryParse(damagedController.text) ?? item.damagedQuantity;

              item.quantity = newQty;
              item.availableQuantity = newAvail.clamp(0, newQty);
              item.damagedQuantity = newDamaged.clamp(0, newQty);

              LabScope.of(context).updateEquipment(item);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Updated stock for ${item.name}')),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0288D1),
                foregroundColor: Colors.white),
            child: const Text('Update Stock'),
          ),
        ],
      ),
    );
  }

  void _showIssueToStudentDialog(BuildContext context, Equipment item) {
    final studentNameController = TextEditingController();
    final studentIdController = TextEditingController(text: 'STU-1001');
    final qtyController = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text('Issue ${item.name} to Student',
            style: const TextStyle(color: Color(0xFF0288D1))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: studentNameController,
              decoration:
                  const InputDecoration(labelText: 'Student Full Name / Email'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: studentIdController,
              decoration: const InputDecoration(labelText: 'Student ID'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: 'Quantity (Available: ${item.availableQuantity})'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final sName = studentNameController.text.trim();
              final sId = studentIdController.text.trim();
              final qty = int.tryParse(qtyController.text) ?? 1;

              if (sName.isNotEmpty && sId.isNotEmpty && qty > 0) {
                final err = await LabScope.of(context).issueEquipment(
                  studentName: sName,
                  studentId: sId,
                  item: item,
                  quantity: qty,
                  date: DateTime.now(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  if (err != null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(err), backgroundColor: Colors.red));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Issued $qty x ${item.name} to $sName')),
                    );
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0288D1),
                foregroundColor: Colors.white),
            child: const Text('Issue Now'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labData = LabScope.of(context);

    // Filter Equipment based on clicked Stat Card
    final filteredEquipment = labData.equipment.where((item) {
      final matchesSearch =
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              item.id.toLowerCase().contains(_searchQuery.toLowerCase());

      final issuedQty =
          item.quantity - item.availableQuantity - item.damagedQuantity;

      bool matchesFilter = true;
      if (_activeFilter == StatFilter.available) {
        matchesFilter = item.availableQuantity > 0;
      } else if (_activeFilter == StatFilter.activeLoans) {
        matchesFilter = issuedQty > 0;
      } else if (_activeFilter == StatFilter.damaged) {
        matchesFilter = item.damagedQuantity > 0;
      }

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0288D1),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.admin_panel_settings, size: 26),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Admin Control Center',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text('Logged in: ${widget.username} (Admin)',
                    style:
                        TextStyle(fontSize: 12, color: Colors.lightBlue[100])),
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
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.inventory), text: 'Master Inventory Control'),
            Tab(
                icon: Icon(Icons.history_edu),
                text: 'Student Loans & Requests'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Interactive Clickable Admin Overview Header Cards
          Container(
            color: const Color(0xFFF4F7FA),
            padding:
                const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildClickableAdminStat(
                  filter: StatFilter.all,
                  label: 'Total Stock',
                  value: '${labData.totalEquipment}',
                  color: Colors.blue[800]!,
                ),
                _buildClickableAdminStat(
                  filter: StatFilter.available,
                  label: 'Available',
                  value: '${labData.availableEquipment}',
                  color: Colors.green[700]!,
                ),
                _buildClickableAdminStat(
                  filter: StatFilter.activeLoans,
                  label: 'Active Loans',
                  value: '${labData.issuedEquipment}',
                  color: Colors.orange[800]!,
                ),
                _buildClickableAdminStat(
                  filter: StatFilter.damaged,
                  label: 'Damaged',
                  value: '${labData.damagedEquipment}',
                  color: Colors.red[700]!,
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: MASTER INVENTORY CONTROL (CARDS VIEW ONLY - 1 CARD PER LINE)
                Column(
                  children: [
                    // Search & Active Filter Header Banner
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              onChanged: (val) =>
                                  setState(() => _searchQuery = val),
                              decoration: InputDecoration(
                                hintText: 'Search inventory...',
                                prefixIcon: const Icon(Icons.search,
                                    color: Color(0xFF0288D1)),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFE0E0E0)),
                                ),
                              ),
                            ),
                          ),
                          if (_activeFilter != StatFilter.all) ...[
                            const SizedBox(width: 8),
                            ActionChip(
                              label: Text(
                                'Clear Filter (${filteredEquipment.length})',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: const Color(0xFF0288D1),
                              onPressed: () => setState(
                                  () => _activeFilter = StatFilter.all),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Inventory Items List (1 Card Per Row full width)
                    Expanded(
                      child: filteredEquipment.isEmpty
                          ? Center(
                              child: Text(
                                _activeFilter == StatFilter.all
                                    ? 'No equipment found in inventory.'
                                    : 'No equipment matches the selected filter.',
                                style: TextStyle(
                                    color: Colors.grey[700], fontSize: 15),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              itemCount: filteredEquipment.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, idx) {
                                final item = filteredEquipment[idx];
                                final issuedQty = item.quantity -
                                    item.availableQuantity -
                                    item.damagedQuantity;

                                // Exactly 1 Card Per Row (Full Width)
                                return Card(
                                  color: Colors.white,
                                  surfaceTintColor: Colors.white,
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(
                                        color: Color(0xFFE0E0E0)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        // Equipment Thumbnail
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Container(
                                            width: 76,
                                            height: 76,
                                            color: const Color(0xFFE1F5FE),
                                            child: item.imageUrl != null
                                                ? Image.network(
                                                    item.imageUrl!,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, __,
                                                            ___) =>
                                                        const Icon(
                                                            Icons.science,
                                                            size: 36,
                                                            color: Color(
                                                                0xFF0288D1)),
                                                  )
                                                : const Icon(Icons.science,
                                                    size: 36,
                                                    color: Color(0xFF0288D1)),
                                          ),
                                        ),
                                        const SizedBox(width: 14),

                                        // Equipment Info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                'ID: ${item.id}  •  ${item.category}  •  ${item.location}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey[700]),
                                              ),
                                              const SizedBox(height: 4),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 2,
                                                children: [
                                                  Text(
                                                      'Total: ${item.quantity}',
                                                      style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.blue)),
                                                  Text(
                                                      'Avail: ${item.availableQuantity}',
                                                      style: TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors
                                                              .green[800])),
                                                  if (issuedQty > 0)
                                                    Text('Issued: $issuedQty',
                                                        style: TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors
                                                                .orange[800])),
                                                  if (item.damagedQuantity > 0)
                                                    Text(
                                                        'Damaged: ${item.damagedQuantity}',
                                                        style: const TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: Colors.red)),
                                                ],
                                              ),
                                              if (issuedQty > 0) ...[
                                                const SizedBox(height: 4),
                                                Builder(builder: (_) {
                                                  final activeLoans = labData
                                                      .issues
                                                      .where((i) =>
                                                          i.equipmentId ==
                                                              item.id &&
                                                          !i.isReturned)
                                                      .toList();
                                                  if (activeLoans.isEmpty) {
                                                    return const SizedBox
                                                        .shrink();
                                                  }
                                                  return Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 6,
                                                        vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFFFFF3E0),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                          color: const Color(
                                                              0xFFFFB74D)),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const Icon(Icons.person,
                                                            size: 12,
                                                            color: Color(
                                                                0xFFE65100)),
                                                        const SizedBox(
                                                            width: 4),
                                                        Flexible(
                                                          child: Text(
                                                            'Taken by: ${activeLoans.map((l) => "${l.studentName} (${l.studentId})").join(", ")}',
                                                            style: const TextStyle(
                                                                fontSize: 10.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Color(
                                                                    0xFFE65100)),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),

                                        // Status Chip and Actions
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            StatusChip(status: item.status),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(Icons.edit,
                                                      color: Color(0xFF0288D1),
                                                      size: 18),
                                                  tooltip: 'Edit Stock',
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  onPressed: () =>
                                                      _showEditStockDialog(
                                                          context, item),
                                                ),
                                                const SizedBox(width: 6),
                                                ElevatedButton(
                                                  onPressed: item
                                                              .availableQuantity >
                                                          0
                                                      ? () =>
                                                          _showIssueToStudentDialog(
                                                              context, item)
                                                      : null,
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(0xFF0288D1),
                                                    foregroundColor:
                                                        Colors.white,
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 4),
                                                    minimumSize: Size.zero,
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                  ),
                                                  child: const Text('Issue',
                                                      style: TextStyle(
                                                          fontSize: 11)),
                                                ),
                                              ],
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

                // TAB 2: STUDENT LOANS & REQUESTS HISTORY (TABLE VIEW)
                labData.issues.isEmpty
                    ? const Center(child: Text('No student loans recorded.'))
                    : Card(
                        margin: const EdgeInsets.all(12),
                        elevation: 2,
                        color: Colors.white,
                        surfaceTintColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                        minWidth: constraints.maxWidth),
                                    child: DataTable(
                                      headingRowColor: WidgetStateProperty.all(
                                          const Color(0xFFE1F5FE)),
                                      columns: const [
                                        DataColumn(
                                            label: Text('Status',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                        DataColumn(
                                            label: Text('Equipment Name',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                        DataColumn(
                                            label: Text('Student Name / Email',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                        DataColumn(
                                            label: Text('Student ID',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                        DataColumn(
                                            label: Text('Quantity',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                        DataColumn(
                                            label: Text('Issue Date',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                        DataColumn(
                                            label: Text('Purpose',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                        DataColumn(
                                            label: Text('Action',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold))),
                                      ],
                                      rows: labData.issues.map((rec) {
                                        return DataRow(cells: [
                                          DataCell(
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3),
                                              decoration: BoxDecoration(
                                                color: rec.isReturned
                                                    ? const Color(0xFFE8F5E9)
                                                    : const Color(0xFFFFF3E0),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                    color: rec.isReturned
                                                        ? Colors.green
                                                        : Colors.orange),
                                              ),
                                              child: Text(
                                                rec.isReturned
                                                    ? 'Returned'
                                                    : 'Active Loan',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: rec.isReturned
                                                      ? Colors.green[800]
                                                      : Colors.orange[900],
                                                ),
                                              ),
                                            ),
                                          ),
                                          DataCell(Text(rec.equipmentName,
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold))),
                                          DataCell(Text(rec.studentName)),
                                          DataCell(Text(rec.studentId)),
                                          DataCell(Text('${rec.quantity}',
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold))),
                                          DataCell(Text(rec.issueDate
                                              .toString()
                                              .split(' ')[0])),
                                          DataCell(Text(rec.purpose)),
                                          DataCell(
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (!rec.isReturned)
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      labData
                                                          .returnEquipment(rec);
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        SnackBar(
                                                            content: Text(
                                                                'Marked ${rec.equipmentName} returned by ${rec.studentName}')),
                                                      );
                                                    },
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      backgroundColor:
                                                          Colors.green[700],
                                                      foregroundColor:
                                                          Colors.white,
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 10,
                                                          vertical: 4),
                                                      minimumSize: Size.zero,
                                                      tapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                    ),
                                                    child: const Text(
                                                        'Approve Return',
                                                        style: TextStyle(
                                                            fontSize: 11)),
                                                  )
                                                else
                                                  const Text('—',
                                                      style: TextStyle(
                                                          color: Colors.grey)),
                                                const SizedBox(width: 6),
                                                IconButton(
                                                  icon: const Icon(
                                                      Icons.delete_outline,
                                                      color: Colors.red,
                                                      size: 18),
                                                  tooltip: rec.isReturned
                                                      ? 'Delete Record'
                                                      : 'Delete Request',
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  onPressed: () =>
                                                      showDeleteIssueRecordDialog(
                                                    context,
                                                    labData,
                                                    rec,
                                                    showStudentName: true,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ]);
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEquipmentDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Equipment'),
        backgroundColor: const Color(0xFF0288D1),
        foregroundColor: Colors.white,
      ),
    );
  }

  // Interactive Clickable Stat Card Builder
  Widget _buildClickableAdminStat({
    required StatFilter filter,
    required String label,
    required String value,
    required Color color,
  }) {
    final isSelected = _activeFilter == filter;

    return InkWell(
      onTap: () {
        setState(() {
          _activeFilter = filter;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE0E0E0),
            width: isSelected ? 2.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: color.withValues(alpha: 0.25),
                      blurRadius: 6,
                      spreadRadius: 1)
                ]
              : [const BoxShadow(color: Colors.black12, blurRadius: 2)],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? color : Colors.black54,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
