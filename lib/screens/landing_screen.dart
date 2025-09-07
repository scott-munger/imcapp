import 'package:flutter/material.dart';
import '../ui/animated_widgets.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Row(
                  children: const [
                    Expanded(
                      child: AnimatedCardIn(
                        child: Text(
                          'Bienvenue 👋',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const AnimatedCardIn(
                  child: Text(
                    'Suivez votre IMC, l’historique et recevez des conseils santé.',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 160,
                  child: PageView(
                    controller: PageController(viewportFraction: 0.88),
                    children: const [
                      _HeroCard(
                        image: 'assets/images/imc_gauge.png',
                        title: 'Calculez votre IMC',
                        subtitle: 'Instantané et précis',
                      ),
                      _HeroCard(
                        image: 'assets/images/healthy_food.png',
                        title: 'Adoptez de bons réflexes',
                        subtitle: 'Conseils utiles',
                      ),
                      _HeroCard(
                        image: 'assets/images/sports.png',
                        title: 'Bougez au quotidien',
                        subtitle: 'Restez actif',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: ListView(
                    children: [
                      AnimatedCardIn(
                        child: _LandingTile(
                          imagePath: 'assets/images/imc_gauge.png',
                          fallbackIcon: Icons.calculate_outlined,
                          title: 'Calculer mon IMC',
                          subtitle: 'Entrez poids, taille, âge',
                          onTap: () => Navigator.pushNamed(context, '/home'),
                        ),
                      ),
                      AnimatedCardIn(
                        child: _LandingTile(
                          imagePath: 'assets/images/healthy_food.png',
                          fallbackIcon: Icons.history,
                          title: 'Historique',
                          subtitle: 'Consultez vos enregistrements',
                          onTap: () => Navigator.pushNamed(context, '/history'),
                        ),
                      ),
                      AnimatedCardIn(
                        child: _LandingTile(
                          imagePath: 'assets/images/sports.png',
                          fallbackIcon: Icons.person_outline,
                          title: 'Profil',
                          subtitle: 'Stats et conseils',
                          onTap: () => Navigator.pushNamed(context, '/profile'),
                        ),
                      ),
                    ],
                  ),
                ),
                BounceButton(
                  child: const Text('Commencer'),
                  onPressed: () => Navigator.pushNamed(context, '/home'),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  const _HeroCard({
    required this.image,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCardIn(
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 18,
              offset: Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(subtitle, style: TextStyle(color: Colors.grey[700])),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                height: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LandingTile extends StatelessWidget {
  final String? imagePath;
  final IconData fallbackIcon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LandingTile({
    this.imagePath,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x3344C8F4),
                blurRadius: 14,
                offset: Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: imagePath != null
              ? Image.asset(
                  imagePath!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Icon(fallbackIcon, color: Colors.black87),
                )
              : Icon(fallbackIcon, color: Colors.black87),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
