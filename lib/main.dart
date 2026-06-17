import 'package:esercizio_tour/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

/* ---------------- DATA MODEL ---------------- */

class TourInfo {
  final int id;
  final String title;
  final String subtitle;
  final String imagePath;

  const TourInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });
}

const List<TourInfo> demoTours = [
  TourInfo(
    id: 1,
    title: 'Tour 1',
    subtitle: 'Classic London walking experience',
    imagePath: 'lib/assets/foto1.jpg',
  ),
  TourInfo(
    id: 2,
    title: 'Tour 2',
    subtitle: 'Historic landmarks and city stories',
    imagePath: 'lib/assets/foto2.jpg',
  ),
  TourInfo(
    id: 3,
    title: 'Tour 3',
    subtitle: 'Hidden corners and local discoveries',
    imagePath: 'lib/assets/foto3.jpg',
  ),
  TourInfo(
    id: 4,
    title: 'Tour 4',
    subtitle: 'Culture, food and urban exploration',
    imagePath: 'lib/assets/foto4.jpg',
  ),
  TourInfo(
    id: 5,
    title: 'Tour 5',
    subtitle: 'A premium guided route across London',
    imagePath: 'lib/assets/foto5.jpg',
  ),
];

TourInfo getTourById(int id) {
  return demoTours.firstWhere(
    (tour) => tour.id == id,
    orElse: () => demoTours.first,
  );
}

/* ---------------- APP CORE ---------------- */

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tour Explorer',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const MyHomePage(title: 'Tour Explorer'),
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/tourDetail': (context) => TourDetailPage(),
        '/selectedTours': (context) => SelectedToursPage(),
        '/stepDetail': (context) => StepDetailPage(),
      },
    );
  }
}

/* ---------------- HOME ---------------- */

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String searchQuery = '';

  List<TourInfo> get filteredTours {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return demoTours;
    }

    return demoTours.where((tour) {
      return tour.title.toLowerCase().contains(query) ||
          tour.subtitle.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              if (user != null)
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Logout',
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                  },
                )
              else ...[
                IconButton(
                  icon: const Icon(Icons.login),
                  tooltip: 'Login',
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                ),
                IconButton(
                  icon: const Icon(Icons.person_add),
                  tooltip: 'Register',
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                ),
              ],
            ],
          ),
          body: ListView(
            children: [
              _HeroSection(),
              _UserStatusCard(user: user),
              _SearchBox(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
              if (user != null)
                _LastActivityCard(uid: user.uid)
              else
                _LoggedOutActivityCard(),
              _SectionTitle(title: 'Featured Tours'),
              _TourList(
                tours: filteredTours,
                user: user,
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

/* ---------------- HERO ---------------- */

class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('lib/assets/london_skyline2.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        alignment: Alignment.bottomLeft,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withOpacity(0.65),
              Colors.transparent,
            ],
          ),
        ),
        child: const Text(
          'London Experience\nInteractive Walking Tours',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/* ---------------- USER STATUS ---------------- */

class _UserStatusCard extends StatelessWidget {
  final User? user;

  const _UserStatusCard({required this.user});

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Card(
          child: ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Guest mode'),
            subtitle: const Text('Login to save activity and favorite tours'),
            trailing: TextButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              child: const Text('Login'),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Card(
        child: ListTile(
          leading: const Icon(Icons.verified_user),
          title: const Text('Logged in'),
          subtitle: Text(user!.email ?? ''),
          trailing: TextButton(
            onPressed: () => Navigator.pushNamed(context, '/selectedTours'),
            child: const Text('Activity'),
          ),
        ),
      ),
    );
  }
}

/* ---------------- SEARCH ---------------- */

class _SearchBox extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const _SearchBox({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Search tours',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

/* ---------------- LAST ACTIVITY ---------------- */

class _LoggedOutActivityCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Card(
        child: ListTile(
          leading: const Icon(Icons.history),
          title: const Text('Last Activity'),
          subtitle: const Text('Login to track your progress'),
          trailing: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            child: const Text('Login'),
          ),
        ),
      ),
    );
  }
}

class _LastActivityCard extends StatelessWidget {
  final String uid;

  const _LastActivityCard({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance.collection('utenti').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Card(
              child: ListTile(
                leading: CircularProgressIndicator(),
                title: Text('Loading activity...'),
              ),
            ),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>?;

        if (data == null || data['label'] == null) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Last Activity'),
                subtitle: const Text('Choose a tour step to start tracking'),
                trailing: TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/selectedTours'),
                  child: const Text('Open'),
                ),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: Text(data['label']),
              subtitle: Text(data['email'] ?? ''),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Navigator.pushNamed(context, '/selectedTours'),
            ),
          ),
        );
      },
    );
  }
}

/* ---------------- SECTION TITLE ---------------- */

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/* ---------------- TOUR LIST ---------------- */

class _TourList extends StatelessWidget {
  final List<TourInfo> tours;
  final User? user;

  const _TourList({
    required this.tours,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    if (tours.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: Text('No tours found'),
        ),
      );
    }

    return Column(
      children: tours.map((tour) {
        return _TourCard(
          tour: tour,
          user: user,
        );
      }).toList(),
    );
  }
}

class _TourCard extends StatelessWidget {
  final TourInfo tour;
  final User? user;

  const _TourCard({
    required this.tour,
    required this.user,
  });

  Future<void> _toggleFavorite({
    required BuildContext context,
    required bool isFavorite,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login required to save favorites')),
      );
      return;
    }

    final userDoc =
        FirebaseFirestore.instance.collection('utenti').doc(currentUser.uid);

    if (isFavorite) {
      await userDoc.set({
        'email': currentUser.email,
        'favoriteTours': FieldValue.arrayRemove([tour.id]),
      }, SetOptions(merge: true));
    } else {
      await userDoc.set({
        'email': currentUser.email,
        'favoriteTours': FieldValue.arrayUnion([tour.id]),
      }, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget favoriteButton({required bool isFavorite}) {
      return IconButton(
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.red : null,
        ),
        onPressed: () => _toggleFavorite(
          context: context,
          isFavorite: isFavorite,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.pushNamed(
            context,
            '/tourDetail',
            arguments: tour.id,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 160,
                child: Image.asset(
                  tour.imagePath,
                  fit: BoxFit.cover,
                ),
              ),
              ListTile(
                title: Text(
                  tour.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(tour.subtitle),
                trailing: user == null
                    ? favoriteButton(isFavorite: false)
                    : StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('utenti')
                            .doc(user!.uid)
                            .snapshots(),
                        builder: (context, snapshot) {
                          final data =
                              snapshot.data?.data() as Map<String, dynamic>?;

                          final favorites =
                              List<int>.from(data?['favoriteTours'] ?? []);

                          final isFavorite = favorites.contains(tour.id);

                          return favoriteButton(isFavorite: isFavorite);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ---------------- TOUR DETAIL ---------------- */

class TourDetailPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final int tourId = ModalRoute.of(context)!.settings.arguments as int;
    final tourInfo = getTourById(tourId);

    return Scaffold(
      appBar: AppBar(title: Text(tourInfo.title)),
      body: Column(
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(tourInfo.imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            tourInfo.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              tourInfo.subtitle,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: 3,
              itemBuilder: (context, index) {
                final step = index + 1;

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.place),
                    title: Text('Tappa $step'),
                    subtitle: Text('Explore ${tourInfo.title}, step $step'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () async {
                      final user = FirebaseAuth.instance.currentUser;

                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Login required to save activity'),
                          ),
                        );

                        Navigator.pushNamed(context, '/login');
                        return;
                      }

                      final label = '${tourInfo.title} - Tappa $step';

                      await FirebaseFirestore.instance
                          .collection('utenti')
                          .doc(user.uid)
                          .set({
                        'email': user.email,
                        'tourId': tourId,
                        'stepId': step,
                        'label': label,
                        'updatedAt': FieldValue.serverTimestamp(),
                        'history': FieldValue.arrayUnion([
                          {
                            'tourId': tourId,
                            'stepId': step,
                            'label': label,
                            'createdAt': DateTime.now().toIso8601String(),
                          }
                        ]),
                      }, SetOptions(merge: true));

                      Navigator.pushNamed(
                        context,
                        '/stepDetail',
                        arguments: {
                          'tour': tourId,
                          'step': step,
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------------- STEP DETAIL ---------------- */

class StepDetailPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final int tour = args['tour'];
    final int step = args['step'];

    return Scaffold(
      appBar: AppBar(
        title: Text('Tour $tour • Step $step'),
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 280,
            child: Image.asset(
              'lib/assets/foto$tour-$step.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Tour $tour - Tappa $step',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Immersive experience content. This section can describe the location, historical context, practical tips and what the user should discover during this step.',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/* ---------------- ACTIVITY PAGE ---------------- */

class SelectedToursPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Last activity')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Login required'),
                subtitle:
                    const Text('Login to see your activity and favorites'),
                trailing: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: const Text('Login'),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Last activity')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('utenti')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>?;

          if (data == null) {
            return const Center(
              child: Text('No activity yet'),
            );
          }

          final label = data['label'] ?? 'No activity yet';
          final email = data['email'] ?? '';
          final favorites = List<int>.from(data['favoriteTours'] ?? []);
          final history = List<Map<String, dynamic>>.from(
            (data['history'] ?? []).map((item) {
              return Map<String, dynamic>.from(item);
            }),
          );

          final recentHistory = history.reversed.take(5).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(label),
                  subtitle: Text(email),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Favorite Tours',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (favorites.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.favorite_border),
                    title: Text('No favorites yet'),
                    subtitle: Text('Tap the heart icon on a tour to save it'),
                  ),
                )
              else
                ...favorites.map((tourId) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.favorite, color: Colors.red),
                      title: Text('Tour $tourId'),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/tourDetail',
                          arguments: tourId,
                        );
                      },
                    ),
                  );
                }),
              const SizedBox(height: 16),
              Text(
                'Recent Activity',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (recentHistory.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.timeline),
                    title: Text('No visited steps yet'),
                  ),
                )
              else
                ...recentHistory.map((item) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.place),
                      title: Text(item['label'] ?? ''),
                      subtitle: Text(item['createdAt'] ?? ''),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

/* ---------------- AUTH ---------------- */

class LoginPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: LoginForm(),
    );
  }
}

class RegisterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: RegisterForm(),
    );
  }
}

class LoginForm extends StatefulWidget {
  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  String email = '';
  String password = '';

  Future<void> _login(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
            ),
            onChanged: (v) => email = v,
          ),
          const SizedBox(height: 12),
          TextField(
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock),
            ),
            onChanged: (v) => password = v,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _login(context),
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }
}

class RegisterForm extends StatefulWidget {
  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  String email = '';
  String password = '';

  Future<void> _register(BuildContext context) async {
    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user;

      if (user != null) {
        await FirebaseFirestore.instance
            .collection('utenti')
            .doc(user.uid)
            .set({
          'email': user.email,
          'favoriteTours': [],
          'history': [],
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Register error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
            ),
            onChanged: (v) => email = v,
          ),
          const SizedBox(height: 12),
          TextField(
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock),
            ),
            onChanged: (v) => password = v,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _register(context),
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }
}
