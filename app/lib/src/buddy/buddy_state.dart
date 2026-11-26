import 'package:flutter/foundation.dart';

enum BuddyEmotion {
  happyIdle,
  sniffingSearching,
  sweepingCleaning,
  sleepingWaiting,
  alertReview,
  celebratingDone,
}

class BuddyState extends ChangeNotifier {
  BuddyEmotion _emotion = BuddyEmotion.happyIdle;
  String _message = "¡Hola! Estoy listo para revisar tu dispositivo.";
  double _reclaimableMB = 0.0;
  int _candidateCount = 0;
  bool _isBusy = false;

  BuddyEmotion get emotion => _emotion;
  String get message => _message;
  double get reclaimableMB => _reclaimableMB;
  int get candidateCount => _candidateCount;
  bool get isBusy => _isBusy;

  void setEmotion(BuddyEmotion newEmotion, [String? newMessage]) {
    _emotion = newEmotion;
    if (newMessage != null) {
      _message = newMessage;
    }
    notifyListeners();
  }

  void startScan() {
    _isBusy = true;
    _emotion = BuddyEmotion.sniffingSearching;
    _message = "Olfateando cachés viejas y archivos temporales...";
    notifyListeners();
  }

  void finishScan(double totalMB, int count) {
    _isBusy = false;
    _reclaimableMB = totalMB;
    _candidateCount = count;

    if (totalMB > 100) {
      _emotion = BuddyEmotion.alertReview;
      _message = "¡Encontré ${totalMB.toStringAsFixed(1)} MB de basura digital listos para barrer!";
    } else if (totalMB > 0) {
      _emotion = BuddyEmotion.happyIdle;
      _message = "Tienes poco espacio ocupado (${totalMB.toStringAsFixed(1)} MB). ¡Tu sistema está en buena forma!";
    } else {
      _emotion = BuddyEmotion.happyIdle;
      _message = "¡Tu dispositivo está impecable! No encontré archivos innecesarios.";
    }
    notifyListeners();
  }

  void startCleaning({bool isDryRun = false}) {
    _isBusy = true;
    _emotion = BuddyEmotion.sweepingCleaning;
    _message = isDryRun
        ? "Simulando limpieza de seguridad..."
        : "¡Barriendo y limpiando basura con cuidado!";
    notifyListeners();
  }

  void finishCleaning(double freedMB) {
    _isBusy = false;
    _reclaimableMB = 0.0;
    _candidateCount = 0;
    _emotion = BuddyEmotion.celebratingDone;
    _message = "¡Hurra! Liberamos ${freedMB.toStringAsFixed(1)} MB con éxito.";
    notifyListeners();
  }
}
