import 'package:flutter/material.dart';
import 'package:sopstudie/data/services/cours_service.dart';
import 'package:sopstudie/data/services/devoir_service.dart';
import 'package:sopstudie/domain/models/cours.dart';
import 'package:sopstudie/domain/models/devoir.dart';

class DataProvider with ChangeNotifier {
  final _coursService = CoursService();
  final _devoirService = DevoirService();

  List<Cours> _cours = [];
  List<Devoir> _devoirs = [];

  List<Cours> get cours => _cours;
  List<Devoir> get devoirs => _devoirs;

  // Cette fonction recharge TOUT et prévient les pages
  Future<void> refreshAll() async {
    _cours = await _coursService.tout();
    _devoirs = await _devoirService.tout();
    notifyListeners(); // C'est ici que la magie opère !
  }

  // Exemple pour la suppression
  Future<void> supprimerCours(int id) async {
    await _coursService.supprimer(id);
    await refreshAll(); // On recharge et on prévient tout le monde
  }
}