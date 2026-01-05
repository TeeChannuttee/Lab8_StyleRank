import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/fashion_item.dart';
import '../widgets/category_chips.dart';
import '../widgets/fashion_tile.dart';
import '../widgets/add_item_dialog.dart';
import '../widgets/edit_item_dialog.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  final categories = const [
    Category(id: 'sneakers', name: 'Sneakers', icon: Icons.directions_run),
    Category(id: 'formal', name: 'Formal Shoes', icon: Icons.work),
    Category(id: 'boots', name: 'Boots', icon: Icons.hiking),
    Category(id: 'sandals', name: 'Sandals', icon: Icons.beach_access),
  ];

  String selectedCategory = 'sneakers';

  final List<FashionItem> items = [];

  @override
  Widget build(BuildContext context) {
    final filtered = items
        .where((i) => i.categoryId == selectedCategory)
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.black, Colors.grey],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '👟',
                style: TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'StyleRank',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'จัดอันดับไอเทมโปรด',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        backgroundColor: Colors.black,
        elevation: 8,
        icon: const Icon(Icons.add, color: Colors.white, size: 28),
        label: const Text(
          'เพิ่มไอเทม',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: CategoryChips(
              categories: categories,
              selectedId: selectedCategory,
              onSelected: (id) => setState(() => selectedCategory = id),
            ),
          ),
          
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black, Colors.grey.shade800],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.inventory_2,
                      label: 'ทั้งหมด',
                      value: '${items.length}',
                    ),
                  ),
                  Container(
                    width: 1,
                    color: Colors.white24,
                  ),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.category,
                      label: 'หมวดหมู่',
                      value: '${categories.length}',
                    ),
                  ),
                  Container(
                    width: 1,
                    color: Colors.white24,
                  ),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.emoji_events,
                      label: 'อันดับ 1',
                      value: filtered.isNotEmpty ? filtered.first.name : '-',
                      isSmall: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: filtered.isEmpty
                ? _buildEmptyState()
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: filtered.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = filtered.removeAt(oldIndex);
                        final globalOldIndex = items.indexOf(item);
                        items.removeAt(globalOldIndex);
                        
                        int globalNewIndex;
                        if (newIndex == 0) {
                          globalNewIndex = items.indexOf(filtered.first);
                        } else if (newIndex >= filtered.length) {
                          globalNewIndex = items.indexOf(filtered.last) + 1;
                        } else {
                          globalNewIndex = items.indexOf(filtered[newIndex]);
                        }
                        
                        items.insert(globalNewIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) async {
                          return await _showDeleteConfirmation(context, item);
                        },
                        onDismissed: (_) {
                          _deleteItem(item);
                        },
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.delete,
                                color: Colors.white,
                                size: 28,
                              ),
                              SizedBox(height: 4),
                              Text(
                                'ลบ',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        child: FashionTile(
                          key: ValueKey(item.id),
                          item: item,
                          rank: index + 1,
                          onEdit: () => _editItem(item),
                          onDelete: () => _showDeleteConfirmationDialog(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation(BuildContext context, FashionItem item) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 12),
            Text('ยืนยันการลบ'),
          ],
        ),
        content: Text('คุณต้องการลบ "${item.name}" ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(FashionItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 12),
            Text('ยืนยันการลบ'),
          ],
        ),
        content: Text('คุณต้องการลบ "${item.name}" ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteItem(item);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
  }

  void _deleteItem(FashionItem item) {
    final itemIndex = items.indexOf(item);
    setState(() => items.remove(item));
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบ ${item.name} แล้ว'),
        action: SnackBarAction(
          label: 'เลิกทำ',
          onPressed: () {
            setState(() {
              items.insert(itemIndex, item);
            });
          },
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _editItem(FashionItem item) {
    showDialog(
      context: context,
      builder: (context) => EditItemDialog(
        item: item,
        categories: categories,
        onSave: (name, brand, categoryId, imagePath) {
          setState(() {
            final index = items.indexOf(item);
            items[index] = FashionItem(
              id: item.id,
              name: name,
              brand: brand,
              imagePath: imagePath ?? item.imagePath,
              categoryId: categoryId,
            );
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('แก้ไขเรียบร้อยแล้ว'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    bool isSmall = false,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: isSmall ? 12 : 18,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'ยังไม่มีไอเทมในหมวดนี้',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'กดปุ่มสีดำมุมล่างขวาเพื่อเพิ่มไอเทม',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                margin: const EdgeInsets.only(right: 80),
                child: Column(
                  children: [
                    Icon(
                      Icons.arrow_downward,
                      color: Colors.grey.shade400,
                      size: 32,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'กดที่นี่',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addItem() {
    showDialog(
      context: context,
      builder: (context) => AddItemDialog(
        categories: categories,
        onSave: (name, brand, categoryId, imagePath) {
          setState(() {
            items.add(
              FashionItem(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                brand: brand,
                imagePath: imagePath ?? 'assets/shoes/converse.png',
                categoryId: categoryId,
              ),
            );
          });
          
          if (categoryId != selectedCategory) {
            Future.delayed(const Duration(milliseconds: 300), () {
              setState(() {
                selectedCategory = categoryId;
              });
            });
          }
        },
      ),
    );
  }
}