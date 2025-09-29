import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BabyNamesWidget extends StatefulWidget {
  final String babyId;

  const BabyNamesWidget({super.key, required this.babyId});

  @override
  State<BabyNamesWidget> createState() => _BabyNamesWidgetState();
}

class _BabyNamesWidgetState extends State<BabyNamesWidget>
    with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late TabController _tabController;
  String _selectedCategory = 'Popular';
  String _selectedGender = 'All';
  String _searchQuery = '';
  List<String> _favoriteNames = [];

  final TextEditingController _searchController = TextEditingController();

  // Baby names data organized by categories
  final Map<String, Map<String, List<String>>> _babyNamesData = {
    'Popular': {
      'Boys': [
        'Liam',
        'Noah',
        'Oliver',
        'Elijah',
        'William',
        'James',
        'Benjamin',
        'Lucas',
        'Henry',
        'Alexander',
        'Mason',
        'Michael',
        'Ethan',
        'Daniel',
        'Jacob',
        'Logan',
        'Jackson',
        'Levi',
        'Sebastian',
        'Mateo',
      ],
      'Girls': [
        'Olivia',
        'Emma',
        'Ava',
        'Charlotte',
        'Sophia',
        'Amelia',
        'Isabella',
        'Mia',
        'Evelyn',
        'Harper',
        'Camila',
        'Gianna',
        'Abigail',
        'Luna',
        'Ella',
        'Elizabeth',
        'Sofia',
        'Emily',
        'Avery',
        'Mila',
      ],
    },
    'Traditional': {
      'Boys': [
        'John',
        'David',
        'Robert',
        'Michael',
        'William',
        'Richard',
        'Joseph',
        'Thomas',
        'Christopher',
        'Charles',
        'Daniel',
        'Matthew',
        'Anthony',
        'Mark',
        'Donald',
        'Steven',
        'Paul',
        'Andrew',
        'Joshua',
        'Kenneth',
      ],
      'Girls': [
        'Mary',
        'Patricia',
        'Jennifer',
        'Linda',
        'Elizabeth',
        'Barbara',
        'Susan',
        'Jessica',
        'Sarah',
        'Karen',
        'Nancy',
        'Lisa',
        'Betty',
        'Helen',
        'Sandra',
        'Donna',
        'Carol',
        'Ruth',
        'Sharon',
        'Michelle',
      ],
    },
    'Modern': {
      'Boys': [
        'Aiden',
        'Jayden',
        'Brayden',
        'Kayden',
        'Zayden',
        'Ryder',
        'Jaxon',
        'Braxton',
        'Jaxton',
        'Paxton',
        'Axel',
        'Phoenix',
        'Maverick',
        'Knox',
        'Zion',
        'Kai',
        'Orion',
        'Atlas',
        'Ezra',
        'Asher',
      ],
      'Girls': [
        'Aria',
        'Zoe',
        'Chloe',
        'Layla',
        'Riley',
        'Zoey',
        'Nora',
        'Lily',
        'Eleanor',
        'Hannah',
        'Lillian',
        'Addison',
        'Aubrey',
        'Ellie',
        'Stella',
        'Natalie',
        'Zara',
        'Leah',
        'Hazel',
        'Violet',
      ],
    },
    'Unique': {
      'Boys': [
        'Arlo',
        'Sage',
        'River',
        'Ocean',
        'Forest',
        'Atlas',
        'Phoenix',
        'Orion',
        'Zephyr',
        'Caspian',
        'Indigo',
        'Jasper',
        'Felix',
        'Milo',
        'Theo',
        'Leo',
        'Kai',
        'Ezra',
        'Asher',
        'Rowan',
      ],
      'Girls': [
        'Luna',
        'Nova',
        'Aria',
        'Sage',
        'Willow',
        'Aurora',
        'Iris',
        'Ivy',
        'Rose',
        'Violet',
        'Hazel',
        'Olive',
        'Sage',
        'River',
        'Sky',
        'Ocean',
        'Star',
        'Dawn',
        'Hope',
        'Grace',
      ],
    },
    'International': {
      'Boys': [
        'Mateo',
        'Santiago',
        'Diego',
        'Rafael',
        'Gabriel',
        'Adrian',
        'Carlos',
        'Antonio',
        'Luis',
        'Miguel',
        'Kai',
        'Hiroshi',
        'Akira',
        'Ravi',
        'Arjun',
        'Dev',
        'Aarav',
        'Vihaan',
        'Aditya',
        'Ishaan',
      ],
      'Girls': [
        'Sofia',
        'Isabella',
        'Camila',
        'Valentina',
        'Lucia',
        'Elena',
        'Gabriela',
        'Victoria',
        'Daniela',
        'Maria',
        'Sakura',
        'Yuki',
        'Aisha',
        'Priya',
        'Anaya',
        'Diya',
        'Kavya',
        'Aadhya',
        'Saanvi',
        'Arya',
      ],
    },
  };

  // Name meanings data
  final Map<String, String> _nameMeanings = {
    // Popular Boys
    'Liam': 'Strong-willed warrior',
    'Noah': 'Rest, comfort',
    'Oliver': 'Olive tree',
    'Elijah': 'My God is Yahweh',
    'William': 'Resolute protector',
    'James': 'Supplanter',
    'Benjamin': 'Son of the right hand',
    'Lucas': 'Light-giving',
    'Henry': 'Estate ruler',
    'Alexander': 'Defender of men',

    // Popular Girls
    'Olivia': 'Olive tree',
    'Emma': 'Universal',
    'Ava': 'Life',
    'Charlotte': 'Free man',
    'Sophia': 'Wisdom',
    'Amelia': 'Work',
    'Isabella': 'Pledged to God',
    'Mia': 'Mine',
    'Evelyn': 'Wished for child',
    'Harper': 'Harp player',

    // Add more meanings as needed
    'Luna': 'Moon',
    'Nova': 'New star',
    'Aria': 'Air, melody',
    'Phoenix': 'Rising bird',
    'Atlas': 'Bearer of the heavens',
    'River': 'Flowing water',
    'Sage': 'Wise one',
    'Grace': 'Divine favor',
    'Hope': 'Expectation, belief',
    'Faith': 'Trust, belief',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadFavoriteNames();
  }

  Future<void> _loadFavoriteNames() async {
    try {
      final doc = await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('baby_names')
          .doc('favorites')
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          _favoriteNames = List<String>.from(data['names'] ?? []);
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _toggleFavorite(String name) async {
    try {
      setState(() {
        if (_favoriteNames.contains(name)) {
          _favoriteNames.remove(name);
        } else {
          _favoriteNames.add(name);
        }
      });

      await _firestore
          .collection('families')
          .doc(widget.babyId)
          .collection('baby_names')
          .doc('favorites')
          .set({
            'names': _favoriteNames,
            'updatedAt': FieldValue.serverTimestamp(),
            'updatedBy': _auth.currentUser?.displayName ?? 'Parent',
          });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating favorites: $e')));
      }
    }
  }

  List<String> _getFilteredNames() {
    List<String> names = [];

    if (_selectedGender == 'All') {
      names.addAll(_babyNamesData[_selectedCategory]?['Boys'] ?? []);
      names.addAll(_babyNamesData[_selectedCategory]?['Girls'] ?? []);
    } else {
      names = _babyNamesData[_selectedCategory]?[_selectedGender] ?? [];
    }

    if (_searchQuery.isNotEmpty) {
      names = names
          .where(
            (name) => name.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    return names;
  }

  Widget _buildNameCard(String name) {
    final isFavorite = _favoriteNames.contains(name);
    final meaning = _nameMeanings[name] ?? 'Beautiful name';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Text(
          name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          meaning,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        trailing: IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : Colors.grey,
          ),
          onPressed: () => _toggleFavorite(name),
        ),
        onTap: () => _showNameDetails(name, meaning),
      ),
    );
  }

  void _showNameDetails(String name, String meaning) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Meaning:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(meaning),
            const SizedBox(height: 16),
            Text(
              'Category:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(_selectedCategory),
            const SizedBox(height: 16),
            Text(
              'Gender:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(_getNameGender(name)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              _toggleFavorite(name);
              Navigator.of(context).pop();
            },
            icon: Icon(
              _favoriteNames.contains(name)
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
            label: Text(
              _favoriteNames.contains(name)
                  ? 'Remove from Favorites'
                  : 'Add to Favorites',
            ),
          ),
        ],
      ),
    );
  }

  String _getNameGender(String name) {
    for (final category in _babyNamesData.values) {
      if (category['Boys']?.contains(name) == true) return 'Boy';
      if (category['Girls']?.contains(name) == true) return 'Girl';
    }
    return 'Unisex';
  }

  Widget _buildNamesExplorer() {
    final filteredNames = _getFilteredNames();

    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search names...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
        ),

        // Category Filter
        Container(
          height: 50,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: _babyNamesData.keys.map((category) {
              final isSelected = _selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  backgroundColor: Colors.grey[200],
                  selectedColor: Colors.pink[100],
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 8),

        // Gender Filter
        Container(
          height: 50,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: ['All', 'Boys', 'Girls'].map((gender) {
              final isSelected = _selectedGender == gender;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(gender),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedGender = gender;
                    });
                  },
                  backgroundColor: Colors.grey[200],
                  selectedColor: Colors.blue[100],
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // Names List
        Expanded(
          child: filteredNames.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No names found',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try adjusting your search or filters',
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: filteredNames.length,
                  itemBuilder: (context, index) {
                    return _buildNameCard(filteredNames[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFavorites() {
    return _favoriteNames.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No favorite names yet',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start exploring names and add your favorites!',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    _tabController.animateTo(0);
                  },
                  child: const Text('Explore Names'),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _favoriteNames.length,
            itemBuilder: (context, index) {
              return _buildNameCard(_favoriteNames[index]);
            },
          );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab bar header
        Container(
          color: Colors.pink[100],
          child: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.explore), text: 'Explore'),
              Tab(icon: Icon(Icons.favorite), text: 'Favorites'),
            ],
          ),
        ),
        // Tab content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [_buildNamesExplorer(), _buildFavorites()],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
