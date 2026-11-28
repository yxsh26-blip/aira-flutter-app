
import 'package:flutter/material.dart';

void main() => runApp(const AiraApp());

const teal = Color(0xFF087F72);
const bg = Color(0xFFF5F7F6);

class AiraApp extends StatelessWidget {
  const AiraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aira Travel',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
      ),
      home: const MainScreen(),
    );
  }
}

final List<Map<String, dynamic>> places = [
  {
    'name': 'Manali',
    'location': 'Himachal Pradesh',
    'price': '₹4,500',
    'emoji': '🏔️',
    'rating': '4.9',
    'description': 'Snowy mountains, cafes, adventure and beautiful valleys.',
  },
  {
    'name': 'Kasol',
    'location': 'Parvati Valley',
    'price': '₹2,800',
    'emoji': '🌲',
    'rating': '4.8',
    'description': 'Riverside cafes, forest trails and peaceful mountain vibes.',
  },
  {
    'name': 'Shimla',
    'location': 'Himachal Pradesh',
    'price': '₹3,200',
    'emoji': '🌄',
    'rating': '4.7',
    'description': 'Colonial streets, mountain views and scenic walks.',
  },
  {
    'name': 'Spiti Valley',
    'location': 'Himachal Pradesh',
    'price': '₹6,000',
    'emoji': '🏕️',
    'rating': '5.0',
    'description': 'High-altitude desert, monasteries and landscapes.',
  },
  {
    'name': 'Dharamshala',
    'location': 'Himachal Pradesh',
    'price': '₹3,500',
    'emoji': '☁️',
    'rating': '4.8',
    'description': 'Mountain culture, monasteries and Himalayan views.',
  },
  {
    'name': 'Jaipur',
    'location': 'Rajasthan',
    'price': '₹3,000',
    'emoji': '🏰',
    'rating': '4.6',
    'description': 'Royal palaces, forts, markets and colorful streets.',
  },
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  final Set<String> saved = {};
  final TextEditingController search = TextEditingController();

  void openDestination(Map<String, dynamic> place) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationScreen(
          place: place,
          isSaved: saved.contains(place['name']),
          onSave: () {
            setState(() {
              if (saved.contains(place['name'])) {
                saved.remove(place['name']);
              } else {
                saved.add(place['name']);
              }
            });
          },
        ),
      ),
    );
  }

  void startPlanner([String? initialDestination]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlannerScreen(initialDestination: initialDestination),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [homePage(), explorePage(), savedPage(), profilePage()];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        header(),
        const SizedBox(height: 25),
        const Text(
          'Explore the world. 🌍',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const Text(
          'Your next adventure starts here.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
        searchBox(),
        plannerBanner(),
        sectionTitle('Popular destinations', () {
          setState(() => tab = 1);
        }),
        SizedBox(
          height: 220,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: places.take(4).map((p) => destinationCard(p)).toList(),
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Travel smarter with Aira',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        feature(Icons.auto_awesome, 'AI itinerary',
            'Create personalized travel plans.'),
        feature(Icons.hotel_outlined, 'Find your stay',
            'Discover places for your budget.'),
        feature(Icons.map_outlined, 'Explore nearby',
            'Discover places worth visiting.'),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget explorePage() {
    final query = search.text.toLowerCase();

    final filtered = places.where((p) {
      return p['name'].toString().toLowerCase().contains(query) ||
          p['location'].toString().toLowerCase().contains(query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        header(),
        const SizedBox(height: 20),
        const Text(
          'Explore destinations',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        const Text('Find your next favourite place.'),
        const SizedBox(height: 18),
        searchBox(),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: Text('No destinations found.')),
          ),
        ...filtered.map((p) => destinationListTile(p)),
      ],
    );
  }

  Widget savedPage() {
    final savedPlaces = places.where((p) => saved.contains(p['name'])).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        header(),
        const SizedBox(height: 25),
        const Text(
          'Saved trips ❤️',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        const Text('Your favourite destinations in one place.'),
        const SizedBox(height: 20),
        if (savedPlaces.isEmpty)
          Container(
            padding: const EdgeInsets.all(30),
            decoration: whiteBox(),
            child: const Column(
              children: [
                Icon(Icons.favorite_border, size: 55, color: teal),
                SizedBox(height: 15),
                Text(
                  'No saved destinations yet',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  'Explore destinations and tap the heart to save them.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ...savedPlaces.map((p) => destinationListTile(p)),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () => setState(() => tab = 1),
          icon: const Icon(Icons.explore),
          label: const Text('Explore destinations'),
        ),
      ],
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        header(),
        const SizedBox(height: 30),
        const Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFFDDF3EF),
            child: Icon(Icons.person, size: 50, color: teal),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Travel Explorer',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
        ),
        const Center(
          child: Text('Welcome to Aira', style: TextStyle(color: Colors.grey)),
        ),
        const SizedBox(height: 25),
        feature(Icons.favorite, 'Saved destinations',
            '${saved.length} destinations saved'),
        feature(Icons.travel_explore, 'My travel planner',
            'Create your personalized itinerary'),
        feature(Icons.info_outline, 'About Aira',
            'Your AI-powered travel companion'),
        const SizedBox(height: 20),
        const Text(
          'Aira Travel v1.0',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AIRA',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: teal,
                letterSpacing: 3,
              ),
            ),
            Text('Your AI travel companion',
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        CircleAvatar(
          backgroundColor: const Color(0xFFDDF3EF),
          child: IconButton(
            icon: const Icon(Icons.person_outline, color: teal),
            onPressed: () => setState(() => tab = 3),
          ),
        ),
      ],
    );
  }

  Widget searchBox() {
    return TextField(
      controller: search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Where do you want to go?',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            search.clear();
            setState(() {});
          },
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget plannerBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 18),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(colors: [teal, Color(0xFF36B8A3)]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('✦ AI TRIP PLANNER',
              style: TextStyle(color: Colors.white70, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          const Text(
            'Your trip. Your vibe.\nPlanned your way.',
            style: TextStyle(
                fontSize: 25, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: () => startPlanner(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: teal,
            ),
            child: const Text('Plan my trip →'),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(top: 15, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          TextButton(onPressed: onTap, child: const Text('View all')),
        ],
      ),
    );
  }

  Widget destinationCard(Map<String, dynamic> p) {
    return GestureDetector(
      onTap: () => openDestination(p),
      child: Container(
        width: 170,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: whiteBox(radius: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 95,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE5F3EF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(p['emoji'], style: const TextStyle(fontSize: 44)),
              ),
            ),
            const SizedBox(height: 10),
            Text(p['name'],
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text(p['location'],
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(p['price'],
                    style: const TextStyle(
                        color: teal, fontWeight: FontWeight.bold)),
                Text('⭐ ${p['rating']}', style: const TextStyle(fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget destinationListTile(Map<String, dynamic> p) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: const Color(0xFFE5F3EF),
          child: Text(p['emoji'], style: const TextStyle(fontSize: 27)),
        ),
        title: Text(p['name'],
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${p['location']} • ${p['price']}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => openDestination(p),
      ),
    );
  }

  Widget feature(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: whiteBox(radius: 18),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE5F3EF),
            child: Icon(icon, color: teal),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration whiteBox({double radius = 18}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.grey.shade200),
    );
  }
}

// DESTINATION DETAILS
class DestinationScreen extends StatefulWidget {
  final Map<String, dynamic> place;
  final bool isSaved;
  final VoidCallback onSave;

  const DestinationScreen({
    super.key,
    required this.place,
    required this.isSaved,
    required this.onSave,
  });

  @override
  State<DestinationScreen> createState() => _DestinationScreenState();
}

class _DestinationScreenState extends State<DestinationScreen> {
  late bool saved;

  @override
  void initState() {
    super.initState();
    saved = widget.isSaved;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.place;

    return Scaffold(
      appBar: AppBar(
        title: Text(p['name']),
        actions: [
          IconButton(
            icon: Icon(saved ? Icons.favorite : Icons.favorite_border,
                color: saved ? Colors.red : null),
            onPressed: () {
              widget.onSave();
              setState(() => saved = !saved);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 230,
            decoration: BoxDecoration(
              color: const Color(0xFFDDF3EF),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(p['emoji'], style: const TextStyle(fontSize: 100)),
            ),
          ),
          const SizedBox(height: 20),
          Text(p['name'],
              style: const TextStyle(fontSize: 29, fontWeight: FontWeight.bold)),
          Text(p['location'], style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange),
              Text(' ${p['rating']}  •  Estimated budget ${p['price']}'),
            ],
          ),
          const SizedBox(height: 20),
          const Text('About this destination',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(p['description'], style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 25),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PlannerScreen(initialDestination: p['name']),
                ),
              );
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Plan a trip here'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              widget.onSave();
              setState(() => saved = !saved);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(saved ? 'Removed from saved' : 'Saved!')),
              );
            },
            icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
            label: Text(saved ? 'Remove from saved' : 'Save destination'),
          ),
        ],
      ),
    );
  }
}

// TRIP PLANNER WITH MANALI ITINERARY

class PlannerScreen extends StatefulWidget {
  final String? initialDestination;

  const PlannerScreen({super.key, this.initialDestination});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  late TextEditingController destination;
  final budget = TextEditingController();
  final days = TextEditingController(text: '3');

  String? generatedPlace;
  String? generatedBudget;
  int? generatedDays;

  @override
  void initState() {
    super.initState();
    destination = TextEditingController(
      text: widget.initialDestination ?? '',
    );
  }

  @override
  void dispose() {
    destination.dispose();
    budget.dispose();
    days.dispose();
    super.dispose();
  }

  List<String> getItinerary(String place, int count) {
    final manaliPlan = [
      'Arrival in Manali, hotel check-in, explore Mall Road and Van Vihar.',
      'Visit Hadimba Temple, Manu Temple and Old Manali cafes.',
      'Explore Solang Valley, enjoy mountain views and adventure activities.',
      'Visit Atal Tunnel and Sissu in the beautiful Lahaul Valley.',
      'Explore Naggar Castle and Jana Waterfall.',
      'Enjoy local Himachali food, shopping and mountain cafes.',
      'Breakfast, hotel checkout and departure from Manali.',
    ];

    final isManali = place.toLowerCase().contains('manali');

    if (isManali) {
      return manaliPlan.take(count).toList();
    }

    return List.generate(count, (i) {
      if (i == 0) {
        return 'Arrive in $place, check into your hotel and explore nearby attractions.';
      }

      if (i == count - 1) {
        return 'Enjoy breakfast, shopping and departure from $place.';
      }

      return 'Explore popular attractions in $place, enjoy local food and discover scenic places.';
    });
  }

  void generatePlan() {
    final place = destination.text.trim();
    final count = int.tryParse(days.text) ?? 3;

    if (place.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a destination.'),
        ),
      );
      return;
    }

    if (count < 1 || count > 7) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter between 1 and 7 days.'),
        ),
      );
      return;
    }

    setState(() {
      generatedPlace = place;
      generatedBudget = budget.text.trim().isEmpty
          ? 'Not specified'
          : budget.text.trim();
      generatedDays = count;
    });
  }

  @override
  Widget build(BuildContext context) {
    final itinerary = generatedPlace == null
        ? <String>[]
        : getItinerary(generatedPlace!, generatedDays!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Trip Planner'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [teal, Color(0xFF36B8A3)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Text(
              '✦ Design your next adventure\nTell us what you have in mind.',
              style: TextStyle(
                fontSize: 22,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 22),

          const Text('Destination'),
          const SizedBox(height: 8),

          TextField(
            controller: destination,
            decoration: const InputDecoration(
              hintText: 'e.g. Manali, Goa, Kashmir',
              prefixIcon: Icon(Icons.location_on_outlined),
              filled: true,
              fillColor: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          const Text('Total budget (₹)'),
          const SizedBox(height: 8),

          TextField(
            controller: budget,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'e.g. 10000',
              prefixIcon: Icon(Icons.currency_rupee),
              filled: true,
              fillColor: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          const Text('Trip duration (days)'),
          const SizedBox(height: 8),

          TextField(
            controller: days,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: '3',
              prefixIcon: Icon(Icons.calendar_month),
              filled: true,
              fillColor: Colors.white,
            ),
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: generatePlan,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate my itinerary'),
            ),
          ),

          if (generatedPlace != null) ...[
            const SizedBox(height: 25),

            Text(
              '$generatedPlace trip outline',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📍 $generatedPlace',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text('💰 Budget: ₹$generatedBudget'),
                    Text('📅 Duration: $generatedDays days'),

                    const Divider(height: 25),

                    const Text(
                      'Your daily itinerary',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 15),

                    ...itinerary.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xFFE5F3EF),
                              child: Text(
                                '${entry.key + 1}',
                                style: const TextStyle(color: teal),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Text(
                                'Day ${entry.key + 1}\n${entry.value}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const Text(
                      'This is a sample itinerary, not a live AI-generated plan.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

      
