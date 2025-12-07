import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Luxury Car Rental',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Roboto',
      ),
      home: const CarsPage(),
    );
  }
}

// ---------- Models ----------
class Car {
  final String name;
  final String image;
  final String pricePerDay;
  final double rating;
  final String engine;
  final String fuel;

  const Car({
    required this.name,
    required this.image,
    required this.pricePerDay,
    required this.rating,
    required this.engine,
    required this.fuel,
  });
}

class CartItem {
  final Car car;
  int quantity;

  CartItem({required this.car, this.quantity = 1});
}

// Global cart shared across pages
List<CartItem> cartItems = [];

// Helper to parse "65,000 DA / day" -> 65000 (int)
int parsePrice(String priceText) {
  final digitsOnly = priceText.replaceAll(RegExp(r'[^0-9]'), '');
  if (digitsOnly.isEmpty) return 0;
  return int.tryParse(digitsOnly) ?? 0;
}

// ---------- Cars Page (with search) ----------
class CarsPage extends StatefulWidget {
  const CarsPage({super.key});

  @override
  State<CarsPage> createState() => _CarsPageState();
}

class _CarsPageState extends State<CarsPage> {
  final List<Car> cars = const [
    Car(
      name: 'Mercedes G63 AMG 2025',
      image: 'assets/images/g63.jpg',
      pricePerDay: '65,000 DA / day',
      rating: 4.9,
      engine: 'V8 Bi-Turbo 3.5L',
      fuel: 'Essence',
    ),
    Car(
      name: 'BMW M5 Competition 2019',
      image: 'assets/images/m5.jpg',
      pricePerDay: '55,000 DA / day',
      rating: 4.8,
      engine: 'V8 Twin Turbo 4.0L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Range Rover Sport 2018',
      image: 'assets/images/range.jpg',
      pricePerDay: '50,000 DA / day',
      rating: 4.7,
      engine: 'V6 Turbo 3.5L',
      fuel: 'Diesel',
    ),
    Car(
      name: 'Audi RS7 2020',
      image: 'assets/images/rs7.jpg',
      pricePerDay: '60,000 DA / day',
      rating: 4.8,
      engine: 'V8 Twin Turbo 4.0L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Porsche Cayenne Turbo 2023',
      image: 'assets/images/cayenne.jpg',
      pricePerDay: '70,000 DA / day',
      rating: 4.9,
      engine: 'V8 twin Turbo 4.0L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Toyota Land Cruiser 2022',
      image: 'assets/images/lc.jpg',
      pricePerDay: '45,000 DA / day',
      rating: 4.6,
      engine: 'V6 5.0L',
      fuel: 'Diesel',
    ),
    Car(
      name: 'Bentley Continental 2023',
      image: 'assets/images/bentley.jpg',
      pricePerDay: '110,000 DA / day',
      rating: 5.0,
      engine: 'W12 4.5L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Lamborghini Urus 2023',
      image: 'assets/images/urus.jpg',
      pricePerDay: '120,000 DA / day',
      rating: 5.0,
      engine: 'V8 twin Turbo 4.2l',
      fuel: 'Essence',
    ),
    Car(
      name: 'Ferrari Portofino 2019',
      image: 'assets/images/portofino.jpg',
      pricePerDay: '160,000 DA / day',
      rating: 5.0,
      engine: 'V8 Twin Turbo 4.0L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Chevrolet Camaro SS 2022',
      image: 'assets/images/camaro.jpg',
      pricePerDay: '55,000 DA / day',
      rating: 4.7,
      engine: 'V8 3.5L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Dodge Charger Hellcat 2023',
      image: 'assets/images/hellcat.jpg',
      pricePerDay: '70,000 DA / day',
      rating: 4.8,
      engine: 'V8 Supercharged 4.0l',
      fuel: 'Essence',
    ),
    Car(
      name: 'Jeep Grand Cherokee SRT 2022',
      image: 'assets/images/grand.jpg',
      pricePerDay: '45,000 DA / day',
      rating: 4.5,
      engine: 'V8 HEMI 3.7L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Mercedes S-Class 2023',
      image: 'assets/images/sclass.jpg',
      pricePerDay: '80,000 DA / day',
      rating: 4.9,
      engine: 'V8 3.0L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Rolls Royce Ghost 2021',
      image: 'assets/images/ghost.jpg',
      pricePerDay: '200,000 DA / day',
      rating: 5.0,
      engine: 'V12 4.0L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Tesla Model X 2024',
      image: 'assets/images/modelx.jpg',
      pricePerDay: '60,000 DA / day',
      rating: 4.6,
      engine: 'Dual Motor Electric',
      fuel: 'Electric',
    ),
    Car(
      name: 'GMC Denali 2022',
      image: 'assets/images/denali.jpg',
      pricePerDay: '50,000 DA / day',
      rating: 4.5,
      engine: 'V8 trubo 4.0L',
      fuel: 'Essence',
    ),
    Car(
      name: 'Cadillac Escalade 2023',
      image: 'assets/images/escalade.jpg',
      pricePerDay: '75,000 DA / day',
      rating: 4.8,
      engine: 'V8 4.0L',
      fuel: 'Essence',
    ),
  ];

  List<Car> filtered = [];
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    filtered = cars;
  }

  void addToCart(Car car) {
    final existing = cartItems.indexWhere((c) => c.car.name == car.name);
    setState(() {
      if (existing >= 0) {
        cartItems[existing].quantity += 1;
      } else {
        cartItems.add(CartItem(car: car, quantity: 1));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ajouté au panier : ${car.name}')),
    );
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MyBookingsPage()),
    ).then((_) {
      // rebuild after returning from cart to refresh any UI if needed
      setState(() {});
    });
  }

  void _showCarDialog(BuildContext context, Car car) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(aspectRatio: 16 / 9, child: Image.asset(car.image, fit: BoxFit.cover)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(car.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text('Engine: ${car.engine}'),
                  const SizedBox(height: 6),
                  Text('Fuel: ${car.fuel}'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(car.pricePerDay, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ElevatedButton.icon(
                        onPressed: () {
                          addToCart(car);
                          Navigator.of(ctx).pop();
                        },
                        icon: const Icon(Icons.car_rental),
                        label: const Text('Rent Now'),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onSearch(String q) {
    setState(() {
      searchQuery = q;
      filtered = cars.where((c) => c.name.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Luxury Car Rental'),
        centerTitle: true,
        elevation: 2,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB8860B), Color(0xFFD4AF37)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          // Cart button
          IconButton(
            icon: const Icon(Icons.car_rental),
            tooltip: 'My Bookings',
            onPressed: openCart,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Search bar
            TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search cars...',
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            // Grid
            Expanded(
              child: GridView.builder(
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.95,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final car = filtered[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 6,
                    clipBehavior: Clip.hardEdge,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Ink.image(
                                  image: AssetImage(car.image),
                                  fit: BoxFit.cover,
                                  child: InkWell(
                                    onTap: () => _showCarDialog(context, car),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 8,
                                top: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.star, size: 14, color: Colors.amber),
                                      const SizedBox(width: 6),
                                      Text(
                                        car.rating.toString(),
                                        style: const TextStyle(color: Colors.white, fontSize: 9),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white70,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    car.pricePerDay,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 8,
                                bottom: 8,
                                child: FloatingActionButton.small(
                                  heroTag: 'rent_$index',
                                  backgroundColor: Colors.indigo,
                                  onPressed: () => addToCart(car),
                                  child: const Icon(Icons.directions_car_filled_outlined, size: 20),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(car.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Text('${car.engine} • ${car.fuel}', style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                const Spacer(),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Added to favorites: ${car.name}')),
                                          );
                                        },
                                        icon: const Icon(Icons.favorite_border),
                                        label: const Text('Favorite'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(
                                      onPressed: () => addToCart(car),
                                      icon: const Icon(Icons.car_rental),
                                      label: const Text('Rent'),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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

// ---------- Cart / My Bookings Page ----------
class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  int get totalPrice {
    int total = 0;
    for (var item in cartItems) {
      total += parsePrice(item.car.pricePerDay) * item.quantity;
    }
    return total;
  }

  void increaseQty(int index) {
    setState(() {
      cartItems[index].quantity += 1;
    });
  }

  void decreaseQty(int index) {
    setState(() {
      if (cartItems[index].quantity > 1) {
        cartItems[index].quantity -= 1;
      } else {
        // remove if quantity becomes 0
        cartItems.removeAt(index);
      }
    });
  }

  void removeItem(int index) {
    setState(() {
      cartItems.removeAt(index);
    });
  }

  void confirmBooking() {
    if (cartItems.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking Confirmed Successfully!')),
    );
    setState(() {
      cartItems.clear();
    });
    // optionally pop back to main page:
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Bookings"),
        centerTitle: true,
      ),
      body: cartItems.isEmpty
          ? const Center(
        child: Text(
          "No bookings yet",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                        child: Image.asset(item.car.image, width: 110, height: 90, fit: BoxFit.cover),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.car.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text(item.car.pricePerDay, style: const TextStyle(color: Colors.black54)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  // Minus
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () => decreaseQty(index),
                                  ),
                                  Text(item.quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                                  // Plus
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () => increaseQty(index),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => removeItem(index),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total Price:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    Text("$totalPrice DA", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: confirmBooking,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text("Confirm Booking"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
