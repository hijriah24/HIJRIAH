import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class InformationScreen extends StatelessWidget {
  const InformationScreen({required this.isAbout, super.key});

  final bool isAbout;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 36),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: AppTheme.ink,
              borderRadius: BorderRadius.circular(22),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://images.unsplash.com/photo-1617038220319-276d3cfab638?auto=format&fit=crop&w=1200&q=85',
                ),
                fit: BoxFit.cover,
                opacity: .48,
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.diamond_outlined,
                    color: Color(0xFFE7C784),
                    size: 34,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'HIJRIAH GOLD HOUSE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            isAbout ? 'Tentang kami' : 'Hubungi kami',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          Text(
            isAbout
                ? 'Menghadirkan keindahan dalam setiap detail sejak 2012.'
                : 'Tim kami siap membantu Anda menemukan perhiasan yang tepat.',
            style: const TextStyle(color: AppTheme.muted, height: 1.55),
          ),
          const SizedBox(height: 23),
          if (isAbout) ...[
            const _InfoBlock(
              icon: Icons.history_rounded,
              title: 'Cerita kami',
              description: 'Berawal dari sebuah toko keluarga, Hijriah Gold House tumbuh dengan komitmen menghadirkan perhiasan emas berkualitas dan pelayanan yang hangat.',
            ),
            const SizedBox(height: 14),
            const _InfoBlock(
              icon: Icons.visibility_outlined,
              title: 'Visi',
              description: 'Menjadi rumah perhiasan terpercaya yang menemani setiap momen berharga dengan keindahan dan ketulusan.',
            ),
            const SizedBox(height: 14),
            const _InfoBlock(
              icon: Icons.favorite_border,
              title: 'Misi',
              description: 'Menghadirkan desain pilihan, keaslian yang terjamin, harga yang transparan, dan pengalaman berbelanja yang istimewa.',
            ),
          ] else ...[
            const _InfoBlock(
              icon: Icons.location_on_outlined,
              title: 'Kunjungi toko',
              description: 'Jl. Malioboro No. 24, Yogyakarta\nSenin–Sabtu, 09.00–20.00 WIB',
            ),
            const SizedBox(height: 14),
            const _InfoBlock(
              icon: Icons.phone_outlined,
              title: 'WhatsApp',
              description: '+62 812-3456-7890',
            ),
            const SizedBox(height: 14),
            const _InfoBlock(
              icon: Icons.email_outlined,
              title: 'Email',
              description: 'halo@hijriahgoldhouse.id',
            ),
            const SizedBox(height: 14),
            const _InfoBlock(
              icon: Icons.camera_alt_outlined,
              title: 'Media sosial',
              description: '@hijriahgoldhouse  ·  Instagram',
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Chat dengan kami'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.ink,
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF4EFE4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: AppTheme.deepGold),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
