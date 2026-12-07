import 'package:flutter/material.dart';

/// 10 · Animated list.
///
/// `AnimatedList` keeps its own idea of how many rows it shows, so every
/// change to the data has to be reported through its state.
class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>(); // 5.
  final _items = <int>[1, 2, 3];
  int _next = 4;

  void _add() {
    _items.insert(0, _next++);
    _listKey.currentState!.insertItem(
      0,
      duration: const Duration(milliseconds: 300),
    ); // 6.
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      // 7.
      index,
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildItem(
    int item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: ListTile(
            title: Text('Item $item'),
            trailing: removing
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _remove(_items.indexOf(item)),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated list'),
        actions: [
          IconButton(
            tooltip: 'Shopping list',
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
            ),
          ),
        ],
      ),
      body: AnimatedList(
        key: _listKey,
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) =>
            _buildItem(_items[index], animation),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// One row of the shopping list (T14).
class ShoppingItem {
  const ShoppingItem(this.name, this.note);
  final String name;
  final String note;
}

/// T14 · the shopping list from the figure, built on `AnimatedList`.
class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _controller = TextEditingController();
  final _items = <ShoppingItem>[
    const ShoppingItem('Milk', '2 litres'),
    const ShoppingItem('Bread', 'whole wheat'),
    const ShoppingItem('Rice', '1 kg'),
  ];
  bool _clearing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() {
      // 6. change the data first, then tell the list about the same index.
      _items.insert(0, ShoppingItem(name, 'just added'));
      _listKey.currentState!.insertItem(
        0,
        duration: const Duration(milliseconds: 350),
      );
      _controller.clear();
    });
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      // 7. the row is gone from _items, but it still needs a widget while it
      // animates out — and it keeps its own name while it leaves.
      (context, animation) => _row(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
    setState(() {});
  }

  /// T14.3 — rows leave one by one, about 80 ms apart.
  Future<void> _clearAll() async {
    if (_clearing) return;
    setState(() => _clearing = true);
    while (_items.isNotEmpty) {
      if (!mounted) return;
      _remove(_items.length - 1);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    if (mounted) setState(() => _clearing = false);
  }

  Widget _row(
    ShoppingItem item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    final slide = Tween<Offset>(
      begin: const Offset(1, 0), // T14.1 — new rows come in from the right.
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

    // T14.2 — leaving rows fade and shrink instead of sliding.
    final leaving = SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: _tile(item, removing: true),
      ),
    );

    return removing
        ? leaving
        : SizeTransition(
            sizeFactor: animation,
            child: SlideTransition(position: slide, child: _tile(item)),
          );
  }

  Widget _tile(ShoppingItem item, {bool removing = false}) => ListTile(
    leading: const CircleAvatar(backgroundColor: Colors.transparent),
    title: Text(item.name),
    subtitle: Text(removing ? 'removing…' : item.note),
    trailing: removing
        ? null
        : IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _remove(_items.indexOf(item)),
          ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(
            onPressed: _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
          IconButton(
            tooltip: 'Grid version',
            icon: const Icon(Icons.grid_view),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShoppingGridScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            // The AnimatedList always stays in the tree, so _listKey keeps its
            // state and insertItem still works on a list that ran empty.
            child: Stack(
              children: [
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) =>
                      _row(_items[index], animation),
                ),
                // T14.4 — an empty list shows a message instead of the rows.
                if (_items.isEmpty)
                  const Center(child: Text('Nothing to buy yet.')),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton(
                onPressed: null,
                child: Text(
                  '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// T14.5 · the same screen on `AnimatedGrid`, two columns.
///
/// Only three things change: the key type, the widget, and the fact that a
/// grid tile cannot shrink its height, so the leave animation scales and
/// fades instead of using SizeTransition.
class ShoppingGridScreen extends StatefulWidget {
  const ShoppingGridScreen({super.key});

  @override
  State<ShoppingGridScreen> createState() => _ShoppingGridScreenState();
}

class _ShoppingGridScreenState extends State<ShoppingGridScreen> {
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _controller = TextEditingController();
  final _items = <ShoppingItem>[
    const ShoppingItem('Milk', '2 litres'),
    const ShoppingItem('Bread', 'whole wheat'),
    const ShoppingItem('Rice', '1 kg'),
    const ShoppingItem('Coffee', '250 g'),
  ];
  bool _clearing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _items.insert(0, ShoppingItem(name, 'just added'));
      _gridKey.currentState!.insertItem(
        0,
        duration: const Duration(milliseconds: 350),
      );
      _controller.clear();
    });
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _gridKey.currentState!.removeItem(
      index,
      (context, animation) => _cell(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
    setState(() {});
  }

  Future<void> _clearAll() async {
    if (_clearing) return;
    setState(() => _clearing = true);
    while (_items.isNotEmpty) {
      if (!mounted) return;
      _remove(_items.length - 1);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    if (mounted) setState(() => _clearing = false);
  }

  Widget _cell(
    ShoppingItem item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
    final child = Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(removing ? 'removing…' : item.note),
            if (!removing)
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _remove(_items.indexOf(item)),
              ),
          ],
        ),
      ),
    );

    if (removing) {
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: curved, child: child),
      );
    }
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(curved),
      child: FadeTransition(opacity: curved, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping grid'),
        actions: [
          TextButton(
            onPressed: _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                AnimatedGrid(
                  key: _gridKey,
                  initialItemCount: _items.length,
                  padding: const EdgeInsets.all(8),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.1,
                      ),
                  itemBuilder: (context, index, animation) =>
                      _cell(_items[index], animation),
                ),
                if (_items.isEmpty)
                  const Center(child: Text('Nothing to buy yet.')),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton(
                onPressed: null,
                child: Text(
                  '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
