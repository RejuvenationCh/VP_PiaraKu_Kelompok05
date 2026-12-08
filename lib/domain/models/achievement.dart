enum Achievement {
  sahabatPertama('Sahabat Pertama', 10),
  dokterHewan('Dokter Hewan', 15),
  penjelajah('Penjelajah', 30),
  keluargaBesar('Keluarga Besar', 50),
  tumbuhDewasa('Tumbuh Dewasa', 40),
  juragan('Juragan', 20);

  const Achievement(this.title, this.rewardCoins);

  final String title;
  final int rewardCoins;
}
