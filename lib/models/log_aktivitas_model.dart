import 'user_model.dart';

class LogAktivitasModel {
  final int id;
  final UserModel user;
  final String aktivitas;
  final DateTime waktu;

  LogAktivitasModel({
    required this.id,
    required this.user,
    required this.aktivitas,
    required this.waktu,
  });
}
