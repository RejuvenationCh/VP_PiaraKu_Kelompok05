import 'package:flutter/foundation.dart';

/// KONTRAK MILIK MODUL A. Modul B hanya butuh jam saat ini.
/// Anggota A boleh menambah method (misalnya advance) dan membuat Impl-nya.
abstract class GameClockRepository implements Listenable {
  int get currentHour;
}
