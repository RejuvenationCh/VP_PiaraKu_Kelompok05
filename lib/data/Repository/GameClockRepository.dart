import 'package:flutter/foundation.dart';

abstract class GameClockRepository implements Listenable {
  int get hour;

  int advance();
}
