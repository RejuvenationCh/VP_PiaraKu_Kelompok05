/// Hasil sebuah aksi pemain. Penolakan dikirim sebagai pesan (untuk
/// SnackBar), bukan exception (NFR-ARS-09).
class ActionResult {
  const ActionResult.ok([this.message]) : success = true;
  const ActionResult.rejected(String this.message) : success = false;

  final bool success;
  final String? message;
}