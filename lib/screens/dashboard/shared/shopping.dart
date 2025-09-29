import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SharedShoppingListWidget extends StatefulWidget {
  final String babyId;
  const SharedShoppingListWidget({super.key, required this.babyId});

  @override
  State<SharedShoppingListWidget> createState() =>
      _SharedShoppingListWidgetState();
}

class _SharedShoppingListWidgetState extends State<SharedShoppingListWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();

  String _selectedCategory = 'Baby Products';
  String _assignedTo = 'both';
  bool _priority = false;

  // Cart functionality
  List<Map<String, dynamic>> _cartItems = [];

  final List<String> _categories = [
    'Baby Products',
    'Mother Products',
    'Father Products',
    'Others',
  ];

  final Map<String, List<Map<String, String>>> _suggestedProducts = {
    'Baby Products': [
      {
        'name': 'Baby Clothes',
        'link':
            'https://www.flipkart.com/baby-kids-essentials/clothing-accessories/baby-clothing/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.age_group%255B%255D%3D0%2B-%2B6%2BMonths&p%5B%5D=facets.age_group%255B%255D%3D6%2B-%2B12%2BMonths&p%5B%5D=facets.age_group%255B%255D%3D12%2B-%2B18%2BMonths&p%5B%5D=facets.age_group%255B%255D%3D18%2B-%2B24%2BMonths&otracker=categorytree',
      },
      {
        'name': 'Baby Bath Products',
        'link':
            'https://www.flipkart.com/baby-kids-essentials/baby-care/baby-bath-skin-care/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
      {
        'name': 'Baby Diapers & Caring Kit',
        'link':
            'https://www.flipkart.com/baby-kids-essentials/baby-care/diapers-wipes/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
      {
        'name': 'Baby Feeding Bottles & Utensils',
        'link':
            'https://www.flipkart.com/baby-kids-essentials/baby-care/feeding-nursing/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
      {
        'name': 'Baby Toys (Rattles, Teething Toys)',
        'link':
            'https://www.flipkart.com/toys/learning-educational-toys/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.age_group%255B%255D%3D0%2B-%2B2%2BYears&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
      {
        'name': 'Baby Skincare Products (Lotion, Powder, Oil)',
        'link':
            'https://www.flipkart.com/baby-kids-essentials/baby-care/baby-bath-skin-care/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.product_type%255B%255D%3DBaby%2BLotion&p%5B%5D=facets.product_type%255B%255D%3DBaby%2BPowder&p%5B%5D=facets.product_type%255B%255D%3DBaby%2BOil&otracker=categorytree',
      },
      {
        'name': 'Baby Thermometer & First Aid Kit',
        'link':
            'https://www.flipkart.com/search?q=baby+thermometer+first+aid+kit&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
      {
        'name': 'Baby Carriers & Slings',
        'link':
            'https://www.flipkart.com/baby-kids-essentials/strollers-car-seats/baby-carriers/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
      {
        'name': 'Baby Bedding (Blankets, Crib Sets)',
        'link':
            'https://www.flipkart.com/baby-kids-essentials/baby-gear/baby-bedding/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
    ],
    'Mother Products': [
      {
        'name': 'Maternity Wear',
        'link':
            'https://www.flipkart.com/clothing-and-accessories/women-clothing/maternity-wear/pr?sid=clo%2Cash%2Cxud&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
      {
        'name': 'Nursing Bras & Breast Pads',
        'link':
            'https://www.flipkart.com/search?q=nursing+bras+breast+pads&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
      {
        'name': 'Breast Pumps & Accessories',
        'link':
            'https://www.flipkart.com/search?q=breast+pump+accessories&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
      {
        'name': 'Postpartum Recovery Belts & Support',
        'link':
            'https://www.flipkart.com/search?q=postpartum+recovery+belt+support&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
      {
        'name': 'Stretch Mark Creams',
        'link':
            'https://www.flipkart.com/search?q=stretch+mark+cream&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
      {
        'name': 'Prenatal & Postnatal Vitamins',
        'link':
            'https://www.flipkart.com/search?q=prenatal+postnatal+vitamins&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
      {
        'name': 'Skincare for Moms',
        'link':
            'https://www.flipkart.com/search?q=maternity+skincare+products&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
    ],
    'Father Products': [
      {
        'name': 'Diaper Bags for Outings',
        'link':
            'https://www.flipkart.com/baby-kids-essentials/baby-gear/diaper-bags/pr?sid=abc%2Cxud%2Cxud&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
      {
        'name': 'Baby Monitors (for night watch)',
        'link':
            'https://www.flipkart.com/search?q=baby+monitor&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
      {
        'name': 'Parenting Books for Dads',
        'link':
            'https://www.flipkart.com/search?q=parenting+books+for+fathers&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
      {
        'name': 'Smartwatches (to track baby routines/reminders)',
        'link':
            'https://www.flipkart.com/wearable-smart-devices/smart-watches/pr?sid=ajy%2Cbuh&p%5B%5D=facets.serviceability%255B%255D%3Dtrue&otracker=categorytree',
      },
      {
        'name': 'Men\'s Skincare (Sleep-deprived dads)',
        'link':
            'https://www.flipkart.com/search?q=men+skincare+products&otracker=search&otracker1=search&marketplace=FLIPKART&as-show=on&as=off',
      },
    ],
  };

  // Get current user id and simple username/email prefix
  String get _userId => _auth.currentUser?.uid ?? 'unknown';
  String get _userName =>
      _auth.currentUser?.displayName ??
      _auth.currentUser?.email?.split('@')[0] ??
      'Parent';

  @override
  void initState() {
    super.initState();
    _loadCartItems();
  }

  void _resetForm() {
    _nameController.clear();
    _quantityController.text = '1';
    _notesController.clear();
    _linkController.clear();
    _selectedCategory = 'Baby Products';
    _assignedTo = 'both';
    _priority = false;
  }

  Future<void> _addItem() async {
    if (_nameController.text.trim().isEmpty) return;

    try {
      // Try Firebase first, fallback to SharedPreferences
      try {
        await _firestore
            .collection('families')
            .doc(widget.babyId)
            .collection('shopping_items')
            .add({
              'name': _nameController.text.trim(),
              'quantity': int.tryParse(_quantityController.text) ?? 1,
              'category': _selectedCategory,
              'notes': _notesController.text.trim(),
              'assignedTo': _assignedTo,
              'priority': _priority,
              'linkUrl': _linkController.text.trim(),
              'purchased': false,
              'createdBy': _userName,
              'createdByUid': _userId,
              'createdAt': DateTime.now().millisecondsSinceEpoch,
              'updatedAt': DateTime.now().millisecondsSinceEpoch,
            });
      } catch (e) {
        // Fallback to SharedPreferences
        // Removed all SharedPreferences fallback helpers for Firebase-only logic
        // The following methods are now obsolete and will be removed:
        // _addItemToSharedPrefs, _togglePurchasedInSharedPrefs, _deleteItemFromSharedPrefs
      }

      _resetForm();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item added to shopping list!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Removed all SharedPreferences fallback helpers for Firebase-only logic

  Future<List<Map<String, dynamic>>> _getShoppingItems() async {
    try {
      final snapshot = await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('shopping_items')
          .orderBy('priority', descending: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading shopping items: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return [];
    }
  }

  Future<void> _togglePurchased(String itemId, bool purchased) async {
    try {
      // Try Firebase first
      try {
        await _firestore
            .collection('families')
            .doc(widget.babyId)
            .collection('shopping_items')
            .doc(itemId)
            .update({
              'purchased': !purchased,
              'purchasedAt': !purchased
                  ? DateTime.now().millisecondsSinceEpoch
                  : null,
              'purchasedBy': !purchased ? _userName : null,
              'updatedAt': DateTime.now().millisecondsSinceEpoch,
            });
      } catch (e) {
        // Fallback to SharedPreferences
        // Removed all SharedPreferences fallback helpers for Firebase-only logic
        // The following methods are now obsolete and will be removed:
        // _togglePurchasedInSharedPrefs
      }
      setState(() {}); // Refresh the UI
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Removed all SharedPreferences fallback helpers for Firebase-only logic

  Future<void> _deleteItem(String itemId) async {
    try {
      // Try Firebase first
      try {
        await _firestore
            .collection('families')
            .doc(widget.babyId)
            .collection('shopping_items')
            .doc(itemId)
            .delete();
      } catch (e) {
        // Fallback to SharedPreferences
        // Removed all SharedPreferences fallback helpers for Firebase-only logic
        // The following method is now obsolete and will be removed:
        // _deleteItemFromSharedPrefs
      }

      setState(() {}); // Refresh the UI

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item deleted!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting item: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Cart functionality methods
  Future<void> _loadCartItems() async {
    try {
      final snapshot = await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('cart_items')
          .orderBy('addedAt', descending: true)
          .get();

      setState(() {
        _cartItems = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading cart: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addToCart(
    String productName,
    String productLink,
    String category,
  ) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('cart_items')
          .add({
            'name': productName,
            'link': productLink,
            'category': category,
            'quantity': 1,
            'addedBy': _userName,
            'addedByUid': _userId,
            'addedAt': DateTime.now().millisecondsSinceEpoch,
          });

      await _loadCartItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$productName added to cart!'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'View Cart',
              onPressed: _showCartDialog,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding to cart: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _removeFromCart(String cartItemId) async {
    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('cart_items')
          .doc(cartItemId)
          .delete();

      await _loadCartItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item removed from cart!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error removing from cart: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _updateCartQuantity(String cartItemId, int newQuantity) async {
    if (newQuantity <= 0) {
      await _removeFromCart(cartItemId);
      return;
    }

    try {
      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('cart_items')
          .doc(cartItemId)
          .update({'quantity': newQuantity});

      await _loadCartItems();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating quantity: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showCartDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.shopping_cart, color: Colors.pinkAccent),
            const SizedBox(width: 8),
            const Text('Shopping Cart'),
            const Spacer(),
            Text(
              '(${_cartItems.length})',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: _cartItems.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Your cart is empty',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Add items from suggested products',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _cartItems.length,
                  itemBuilder: (context, index) {
                    final item = _cartItems[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(item['name'] ?? ''),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Category: ${item['category'] ?? ''}'),
                            Text('Added by: ${item['addedBy'] ?? ''}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                final currentQty = item['quantity'] ?? 1;
                                _updateCartQuantity(item['id'], currentQty - 1);
                              },
                            ),
                            Text('${item['quantity'] ?? 1}'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                final currentQty = item['quantity'] ?? 1;
                                _updateCartQuantity(item['id'], currentQty + 1);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.link, color: Colors.blue),
                              onPressed: () async {
                                final uri = Uri.tryParse(item['link'] ?? '');
                                if (uri != null && await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                } else {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Cannot open link'),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeFromCart(item['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (_cartItems.isNotEmpty)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showBulkShoppingDialog();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
              ),
              child: const Text('Shop All'),
            ),
        ],
      ),
    );
  }

  void _showBulkShoppingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Shop All Items'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose where to shop for all your cart items:'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                final uri = Uri.parse('https://www.flipkart.com/');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                }
              },
              icon: const Icon(Icons.shopping_bag),
              label: const Text('Shop on Flipkart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size(double.infinity, 45),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // Removed all SharedPreferences fallback helpers for Firebase-only logic

  void _showAddItemDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Shopping Item'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Item Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Quantity',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                          ),
                          items: _categories.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setDialogState(() {
                              _selectedCategory = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Suggested products section
                  if (_suggestedProducts.containsKey(_selectedCategory)) ...[
                    Text(
                      'Suggested $_selectedCategory Items:',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            _suggestedProducts[_selectedCategory]!.length,
                        itemBuilder: (context, index) {
                          final product =
                              _suggestedProducts[_selectedCategory]![index];
                          return Container(
                            width: 140,
                            margin: const EdgeInsets.only(right: 8),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        _nameController.text = product['name']!;
                                        _linkController.text = product['link']!;
                                      },
                                      child: Column(
                                        children: [
                                          const Icon(
                                            Icons.shopping_cart,
                                            size: 20,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            product['name']!,
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              _addToCart(
                                                product['name']!,
                                                product['link']!,
                                                _selectedCategory,
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              minimumSize: const Size(0, 28),
                                            ),
                                            child: const Text(
                                              'Add to Cart',
                                              style: TextStyle(fontSize: 8),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () async {
                                              final uri = Uri.tryParse(
                                                product['link']!,
                                              );
                                              if (uri != null &&
                                                  await canLaunchUrl(uri)) {
                                                await launchUrl(uri);
                                              } else {
                                                if (mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Cannot open link',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blue,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              minimumSize: const Size(0, 28),
                                            ),
                                            child: const Text(
                                              'Shop Now',
                                              style: TextStyle(fontSize: 8),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  DropdownButtonFormField<String>(
                    value: _assignedTo,
                    decoration: const InputDecoration(
                      labelText: 'Assigned To',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'mom', child: Text('Mom')),
                      DropdownMenuItem(value: 'dad', child: Text('Dad')),
                      DropdownMenuItem(value: 'both', child: Text('Both')),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        _assignedTo = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _linkController,
                    decoration: const InputDecoration(
                      labelText: 'Product Link (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    title: const Text('Priority Item'),
                    value: _priority,
                    onChanged: (value) {
                      setDialogState(() {
                        _priority = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _resetForm();
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _addItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
              ),
              child: const Text('Add Item'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(String itemId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteItem(itemId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with stats
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.pink.shade300, Colors.pink.shade500],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _getShoppingItems(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox(height: 60);
                  }

                  final items = snapshot.data!;
                  final totalItems = items.length;
                  final purchasedItems = items.where((item) {
                    return item['purchased'] ?? false;
                  }).length;

                  return Column(
                    children: [
                      // Shopping List Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatCard(
                            'Total Items',
                            totalItems.toString(),
                            Icons.list,
                          ),
                          _buildStatCard(
                            'Purchased',
                            purchasedItems.toString(),
                            Icons.check_circle,
                          ),
                          _buildStatCard(
                            'Remaining',
                            (totalItems - purchasedItems).toString(),
                            Icons.shopping_cart,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Cart Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.shopping_cart,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Cart: ${_cartItems.length} items',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: _showCartDialog,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'View',
                                      style: TextStyle(
                                        color: Colors.pinkAccent,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),

            // Shopping List
            SizedBox(
              height: 400, // Fixed height instead of Expanded
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _getShoppingItems(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final items = snapshot.data!;

                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No items in shopping list',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add your first item using the + button',
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    );
                  }

                  // Group items by category
                  final Map<String, List<Map<String, dynamic>>> groupedItems =
                      {};
                  for (final item in items) {
                    final category = item['category'] ?? 'Others';
                    if (!groupedItems.containsKey(category)) {
                      groupedItems[category] = [];
                    }
                    groupedItems[category]!.add(item);
                  }

                  return ListView.builder(
                    itemCount: groupedItems.keys.length,
                    itemBuilder: (context, index) {
                      final category = groupedItems.keys.elementAt(index);
                      final categoryItems = groupedItems[category]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              category,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.pinkAccent,
                              ),
                            ),
                          ),
                          ...categoryItems.map(
                            (item) => _buildShoppingItem(item),
                          ),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // Suggested Products Section
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Browse Products by Category',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.pinkAccent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...[
                    'Baby Products',
                    'Mother Products',
                    'Father Products',
                  ].map((category) => _buildCategorySection(category)),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _showCartDialog,
            backgroundColor: Colors.orange,
            heroTag: "cart",
            child: Stack(
              children: [
                const Icon(Icons.shopping_cart),
                if (_cartItems.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${_cartItems.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            onPressed: _showAddItemDialog,
            backgroundColor: Colors.pinkAccent,
            heroTag: "add",
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  Widget _buildShoppingItem(Map<String, dynamic> item) {
    final name = item['name'] ?? '';
    final quantity = item['quantity'] ?? 1;
    final notes = item['notes'] ?? '';
    final assignedTo = item['assignedTo'] ?? '';
    final priority = item['priority'] ?? false;
    final linkUrl = item['linkUrl'] ?? '';
    final purchased = item['purchased'] ?? false;
    final createdBy = item['createdBy'] ?? '';
    final itemId = item['id'] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Checkbox(
          value: purchased,
          onChanged: (value) {
            _togglePurchased(itemId, purchased);
          },
          activeColor: Colors.pinkAccent,
        ),
        title: Row(
          children: [
            if (priority)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'PRIORITY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                  ),
                ),
              ),
            Expanded(
              child: Text(
                '$name (x$quantity)',
                style: TextStyle(
                  decoration: purchased ? TextDecoration.lineThrough : null,
                  color: purchased ? Colors.grey : null,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (notes.isNotEmpty) Text('Notes: $notes'),
            if (assignedTo.isNotEmpty)
              Text('Assigned to: ${assignedTo.toUpperCase()}'),
            if (createdBy.isNotEmpty) Text('Added by: $createdBy'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (linkUrl.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.link, color: Colors.blue),
                onPressed: () async {
                  final uri = Uri.tryParse(linkUrl);
                  if (uri != null && await canLaunchUrl(uri)) {
                    await launchUrl(uri);
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Cannot open link')),
                      );
                    }
                  }
                },
              ),
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'delete') {
                  _showDeleteConfirmation(itemId);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(String category) {
    final products = _suggestedProducts[category] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                category == 'Baby Products'
                    ? Icons.child_care
                    : category == 'Mother Products'
                    ? Icons.pregnant_woman
                    : Icons.man,
                color: Colors.pinkAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                category,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.pinkAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12),
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            product['name']!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    _addToCart(
                                      product['name']!,
                                      product['link']!,
                                      category,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    minimumSize: const Size(0, 32),
                                  ),
                                  child: const Text(
                                    'Add to Cart',
                                    style: TextStyle(fontSize: 9),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final uri = Uri.tryParse(product['link']!);
                                    if (uri != null &&
                                        await canLaunchUrl(uri)) {
                                      await launchUrl(uri);
                                    } else {
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Cannot open link'),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    minimumSize: const Size(0, 32),
                                  ),
                                  child: const Text(
                                    'Shop Now',
                                    style: TextStyle(fontSize: 9),
                                  ),
                                ),
                              ),
                            ],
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
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    _linkController.dispose();
    super.dispose();
  }
}
