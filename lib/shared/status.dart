// LAYER: Shared.
// Fungsi file: menandai tahap pemuatan data. Polanya mengikuti contoh dosen
// (ApiResponse dan Status), tetapi dipakai untuk database lokal.

/// Empat tahap pemuatan data. View memakainya untuk memilih tampilan:
/// notStarted dan loading menampilkan indikator putar, completed menampilkan data,
/// dan error menampilkan pesan kesalahan.
enum Status { notStarted, loading, completed, error }
