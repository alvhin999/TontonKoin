import 'package:flutter/material.dart';

// ====== PENGATURAN (ubah sesuai pendapatan iklan aslimu) ======
const coinsPerAd = 100; // koin per iklan berhadiah
const coinsPerRupiah = 10; // 100 koin = Rp10
const maxAdsPerDay = 50; // batas harian
const minWithdrawRp = 1000; // minimal penarikan

const ink = Color(0xFF14122B);
const amber = Color(0xFFFFB400);
const mint = Color(0xFF3DDC97);

void main() => runApp(const TontonKoinApp());

// Saldo hanya di memori (SIMULASI). Versi asli: simpan di server.
class Wallet extends ChangeNotifier {
  int coins = 0;
  int adsToday = 0;
  int get rupiah => coins ~/ coinsPerRupiah;

  bool addAdReward() {
    if (adsToday >= maxAdsPerDay) return false;
    adsToday++;
    coins += coinsPerAd;
    notifyListeners();
    return true;
  }

  String? withdraw(String ewallet, String phone, int rp) {
    if (!RegExp(r'^08\d{8,11}$').hasMatch(phone)) {
      return 'Nomor HP harus diawali 08 dan 10-13 digit.';
    }
    if (rp < minWithdrawRp) return 'Minimal penarikan Rp$minWithdrawRp.';
    if (rp > rupiah) return 'Saldo tidak cukup.';
    coins -= rp * coinsPerRupiah;
    notifyListeners();
    return null; // sukses (simulasi, belum kirim uang sungguhan)
  }
}

final wallet = Wallet();

class TontonKoinApp extends StatelessWidget {
  const TontonKoinApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'TontonKoin',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: amber, brightness: Brightness.dark),
          scaffoldBackgroundColor: ink,
          useMaterial3: true,
        ),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: tab == 0 ? const Feed() : const Rewards(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.play_circle_outline), label: 'Tonton'),
            NavigationDestination(icon: Icon(Icons.card_giftcard), label: 'Hadiah'),
          ],
        ),
      );
}

// ---------- Feed vertikal (video masih placeholder) ----------
class Feed extends StatelessWidget {
  const Feed({super.key});
  @override
  Widget build(BuildContext context) => PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: 20,
        itemBuilder: (_, i) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [HSVColor.fromAHSV(1, (i * 47) % 360.0, .55, .45).toColor(), ink],
            ),
          ),
          child: SafeArea(
            child: Stack(children: [
              const Center(child: Icon(Icons.play_arrow_rounded, size: 96, color: Colors.white54)),
              Positioned(
                left: 20, bottom: 28, right: 20,
                child: Text('Video ${i + 1}\nGanti dengan videomu (video_player)',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ),
              Positioned(top: 12, right: 16, child: ListenableBuilder(
                listenable: wallet,
                builder: (_, __) => Chip(
                  avatar: const Icon(Icons.monetization_on, color: amber, size: 18),
                  label: Text('${wallet.coins}'),
                ),
              )),
            ]),
          ),
        ),
      );
}

// ---------- Halaman Hadiah ----------
class Rewards extends StatelessWidget {
  const Rewards({super.key});

  Future<void> watchAd(BuildContext context) async {
    final ok = await showDialog<bool>(
        context: context, barrierDismissible: false, builder: (_) => const AdDialog());
    if (ok == true && context.mounted) {
      final added = wallet.addAdReward();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(added ? '+$coinsPerAd koin' : 'Batas iklan hari ini tercapai.')));
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListenableBuilder(
          listenable: wallet,
          builder: (_, __) => ListView(padding: const EdgeInsets.all(20), children: [
            const Text('Saldo kamu', style: TextStyle(fontSize: 16, color: Colors.white70)),
            Text('Rp ${wallet.rupiah}',
                style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: mint)),
            Text('${wallet.coins} koin ($coinsPerRupiah koin = Rp1)',
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                title: const Text('Tonton iklan'),
                subtitle: Text('+$coinsPerAd koin · ${wallet.adsToday}/$maxAdsPerDay hari ini'),
                trailing: FilledButton(
                    onPressed: wallet.adsToday >= maxAdsPerDay ? null : () => watchAd(context),
                    child: const Text('Tonton')),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Tarik saldo'),
                subtitle: const Text('DANA atau OVO · minimal Rp$minWithdrawRp'),
                trailing: FilledButton.tonal(
                    onPressed: () => showModalBottomSheet(
                        context: context, isScrollControlled: true,
                        builder: (_) => const WithdrawSheet()),
                    child: const Text('Tarik')),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Ini prototipe: penarikan belum mengirim uang sungguhan.',
                style: TextStyle(color: Colors.white54)),
          ]),
        ),
      );
}

class AdDialog extends StatefulWidget {
  const AdDialog({super.key});
  @override
  State<AdDialog> createState() => _AdDialogState();
}

class _AdDialogState extends State<AdDialog> {
  @override
  void initState() {
    super.initState();
    // Simulasi iklan 3 detik. Versi asli: pasang SDK iklan rewarded (AdMob dsb.).
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.pop(context, true);
    });
  }

  @override
  Widget build(BuildContext context) => const AlertDialog(
        title: Text('Iklan (simulasi)'),
        content: Row(children: [
          CircularProgressIndicator(),
          SizedBox(width: 16),
          Expanded(child: Text('Tunggu 3 detik...')),
        ]),
      );
}

class WithdrawSheet extends StatefulWidget {
  const WithdrawSheet({super.key});
  @override
  State<WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends State<WithdrawSheet> {
  String type = 'DANA';
  final phone = TextEditingController();
  final amount = TextEditingController();
  String? error;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'DANA', label: Text('DANA')),
              ButtonSegment(value: 'OVO', label: Text('OVO')),
            ],
            selected: {type},
            onSelectionChanged: (s) => setState(() => type = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor HP e-wallet (08...)')),
          TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah (Rp)')),
          if (error != null)
            Padding(padding: const EdgeInsets.only(top: 8),
                child: Text(error!, style: const TextStyle(color: Colors.redAccent))),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final e = wallet.withdraw(type, phone.text.trim(), int.tryParse(amount.text) ?? 0);
              if (e != null) return setState(() => error = e);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Permintaan tarik dibuat (simulasi).')));
            },
            child: const Text('Tarik saldo'),
          ),
        ]),
      );
}
