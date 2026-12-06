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
    coins -= rp * coinsPerRup
