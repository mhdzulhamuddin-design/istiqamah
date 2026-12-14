import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/theme.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';
import 'data/wilayah_lokasi.dart';

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  final _searchController = TextEditingController();
  late final WilayahLokasi _wilayah;
  List<PilihanLokasi> _semuaLokasi = [];
  List<PilihanLokasi> _filteredLokasi = [];
  bool _loading = true;
  String _currentLocation = '';

  // Daftar kota/kabupaten di Indonesia (koordinat pusat kota/kabupaten, perkiraan)
  final List<Map<String, dynamic>> _cities = [
    // DKI Jakarta
    {'name': 'Jakarta', 'lat': -6.2088, 'lng': 106.8456},
    {'name': 'Kep. Seribu', 'lat': -5.6000, 'lng': 106.5500},
    // Jawa Barat
    {'name': 'Bandung', 'lat': -6.9175, 'lng': 107.6191},
    {'name': 'Bogor', 'lat': -6.5971, 'lng': 106.8060},
    {'name': 'Bekasi', 'lat': -6.2383, 'lng': 106.9756},
    {'name': 'Depok', 'lat': -6.4025, 'lng': 106.7942},
    {'name': 'Cimahi', 'lat': -6.8721, 'lng': 107.5425},
    {'name': 'Sukabumi', 'lat': -6.9215, 'lng': 106.9290},
    {'name': 'Cianjur', 'lat': -6.8173, 'lng': 107.1426},
    {'name': 'Garut', 'lat': -7.2175, 'lng': 107.9087},
    {'name': 'Tasikmalaya', 'lat': -7.3506, 'lng': 108.2172},
    {'name': 'Ciamis', 'lat': -7.3375, 'lng': 108.3528},
    {'name': 'Cirebon', 'lat': -6.7320, 'lng': 108.5523},
    {'name': 'Kab. Bogor', 'lat': -6.5950, 'lng': 106.7900},
    {'name': 'Kab. Sukabumi', 'lat': -7.0000, 'lng': 106.9000},
    {'name': 'Kab. Cianjur', 'lat': -6.8173, 'lng': 107.1426},
    {'name': 'Kab. Bandung', 'lat': -7.0000, 'lng': 107.6000},
    {'name': 'Kab. Bandung Barat', 'lat': -6.8400, 'lng': 107.5000},
    {'name': 'Kab. Garut', 'lat': -7.2175, 'lng': 107.9087},
    {'name': 'Kab. Tasikmalaya', 'lat': -7.3506, 'lng': 108.2172},
    {'name': 'Kab. Ciamis', 'lat': -7.3375, 'lng': 108.3528},
    {'name': 'Kab. Kuningan', 'lat': -6.9833, 'lng': 108.4833},
    {'name': 'Kab. Cirebon', 'lat': -6.7320, 'lng': 108.5523},
    {'name': 'Kab. Majalengka', 'lat': -6.8369, 'lng': 108.2277},
    {'name': 'Kab. Sumedang', 'lat': -6.8527, 'lng': 107.9247},
    {'name': 'Kab. Indramayu', 'lat': -6.3353, 'lng': 108.3253},
    {'name': 'Kab. Subang', 'lat': -6.5695, 'lng': 107.7636},
    {'name': 'Kab. Purwakarta', 'lat': -6.5569, 'lng': 107.4431},
    {'name': 'Kab. Karawang', 'lat': -6.3000, 'lng': 107.3100},
    {'name': 'Kab. Bekasi', 'lat': -6.3600, 'lng': 107.1700},
    {'name': 'Kab. Pangandaran', 'lat': -7.6833, 'lng': 108.6500},
    // Banten
    {'name': 'Serang', 'lat': -6.1200, 'lng': 106.1503},
    {'name': 'Cilegon', 'lat': -6.0174, 'lng': 106.0542},
    {'name': 'Tangerang', 'lat': -6.1783, 'lng': 106.6319},
    {'name': 'Tangerang Selatan', 'lat': -6.2841, 'lng': 106.7113},
    {'name': 'Kab. Pandeglang', 'lat': -6.3100, 'lng': 105.9800},
    {'name': 'Kab. Lebak', 'lat': -6.3500, 'lng': 106.2500},
    {'name': 'Kab. Tangerang', 'lat': -6.2700, 'lng': 106.4700},
    {'name': 'Kab. Serang', 'lat': -6.1100, 'lng': 106.2400},
    // Jawa Tengah
    {'name': 'Semarang', 'lat': -6.9667, 'lng': 110.4167},
    {'name': 'Solo', 'lat': -7.5755, 'lng': 110.8243},
    {'name': 'Pekalongan', 'lat': -6.8886, 'lng': 109.6753},
    {'name': 'Tegal', 'lat': -6.8797, 'lng': 109.1426},
    {'name': 'Salatiga', 'lat': -7.3313, 'lng': 110.4976},
    {'name': 'Magelang', 'lat': -7.4705, 'lng': 110.2177},
    {'name': 'Kab. Cilacap', 'lat': -7.7200, 'lng': 109.0200},
    {'name': 'Kab. Banyumas', 'lat': -7.4200, 'lng': 109.2300},
    {'name': 'Kab. Purbalingga', 'lat': -7.3900, 'lng': 109.3600},
    {'name': 'Kab. Banjarnegara', 'lat': -7.3900, 'lng': 109.6900},
    {'name': 'Kab. Kebumen', 'lat': -7.6700, 'lng': 109.6600},
    {'name': 'Kab. Purworejo', 'lat': -7.7100, 'lng': 110.0100},
    {'name': 'Kab. Wonosobo', 'lat': -7.3600, 'lng': 109.9000},
    {'name': 'Kab. Magelang', 'lat': -7.4700, 'lng': 110.2200},
    {'name': 'Kab. Boyolali', 'lat': -7.5300, 'lng': 110.5900},
    {'name': 'Kab. Klaten', 'lat': -7.7000, 'lng': 110.6000},
    {'name': 'Kab. Sukoharjo', 'lat': -7.6800, 'lng': 110.8300},
    {'name': 'Kab. Wonogiri', 'lat': -7.8100, 'lng': 110.9300},
    {'name': 'Kab. Karanganyar', 'lat': -7.6000, 'lng': 111.0300},
    {'name': 'Kab. Sragen', 'lat': -7.4300, 'lng': 111.0200},
    {'name': 'Kab. Grobogan', 'lat': -7.0900, 'lng': 110.9200},
    {'name': 'Kab. Blora', 'lat': -7.1100, 'lng': 111.4200},
    {'name': 'Kab. Rembang', 'lat': -6.7100, 'lng': 111.3500},
    {'name': 'Kab. Pati', 'lat': -6.7500, 'lng': 111.0400},
    {'name': 'Kab. Kudus', 'lat': -6.8100, 'lng': 110.8400},
    {'name': 'Kab. Jepara', 'lat': -6.5900, 'lng': 110.6700},
    {'name': 'Kab. Demak', 'lat': -6.8900, 'lng': 110.4400},
    {'name': 'Kab. Semarang', 'lat': -7.1400, 'lng': 110.4100},
    {'name': 'Kab. Temanggung', 'lat': -7.3100, 'lng': 110.1700},
    {'name': 'Kab. Kendal', 'lat': -6.9200, 'lng': 110.2000},
    {'name': 'Kab. Batang', 'lat': -6.9100, 'lng': 109.7300},
    {'name': 'Kab. Pekalongan', 'lat': -7.0300, 'lng': 109.5800},
    {'name': 'Kab. Pemalang', 'lat': -6.8900, 'lng': 109.3800},
    {'name': 'Kab. Tegal', 'lat': -6.9800, 'lng': 109.1400},
    {'name': 'Kab. Brebes', 'lat': -6.8700, 'lng': 109.0400},
    // DI Yogyakarta
    {'name': 'Yogyakarta', 'lat': -7.7956, 'lng': 110.3695},
    {'name': 'Kab. Sleman', 'lat': -7.6800, 'lng': 110.3500},
    {'name': 'Kab. Bantul', 'lat': -7.8800, 'lng': 110.3300},
    {'name': 'Kab. Kulon Progo', 'lat': -7.8600, 'lng': 110.1600},
    {'name': 'Kab. Gunungkidul', 'lat': -7.9800, 'lng': 110.6000},
    // Jawa Timur
    {'name': 'Surabaya', 'lat': -7.2575, 'lng': 112.7521},
    {'name': 'Malang', 'lat': -7.9666, 'lng': 112.6326},
    {'name': 'Kediri', 'lat': -7.8230, 'lng': 112.0110},
    {'name': 'Mojokerto', 'lat': -7.4704, 'lng': 112.4338},
    {'name': 'Madiun', 'lat': -7.6298, 'lng': 111.5239},
    {'name': 'Blitar', 'lat': -8.0955, 'lng': 112.1600},
    {'name': 'Pasuruan', 'lat': -7.6453, 'lng': 112.9075},
    {'name': 'Probolinggo', 'lat': -7.7543, 'lng': 113.2159},
    {'name': 'Batu', 'lat': -7.8721, 'lng': 112.5239},
    {'name': 'Kab. Pacitan', 'lat': -8.2100, 'lng': 111.1000},
    {'name': 'Kab. Ponorogo', 'lat': -7.8700, 'lng': 111.4700},
    {'name': 'Kab. Trenggalek', 'lat': -8.0500, 'lng': 111.7100},
    {'name': 'Kab. Tulungagung', 'lat': -8.0700, 'lng': 111.9000},
    {'name': 'Kab. Blitar', 'lat': -8.0900, 'lng': 112.1600},
    {'name': 'Kab. Kediri', 'lat': -7.8200, 'lng': 112.0100},
    {'name': 'Kab. Malang', 'lat': -8.1300, 'lng': 112.5700},
    {'name': 'Kab. Lumajang', 'lat': -8.1300, 'lng': 113.2200},
    {'name': 'Kab. Jember', 'lat': -8.1700, 'lng': 113.7000},
    {'name': 'Kab. Banyuwangi', 'lat': -8.2200, 'lng': 114.3700},
    {'name': 'Kab. Bondowoso', 'lat': -7.9100, 'lng': 113.8200},
    {'name': 'Kab. Situbondo', 'lat': -7.7100, 'lng': 114.0100},
    {'name': 'Kab. Probolinggo', 'lat': -7.7600, 'lng': 113.4200},
    {'name': 'Kab. Pasuruan', 'lat': -7.6000, 'lng': 112.7900},
    {'name': 'Kab. Sidoarjo', 'lat': -7.4500, 'lng': 112.7200},
    {'name': 'Kab. Mojokerto', 'lat': -7.4700, 'lng': 112.4300},
    {'name': 'Kab. Jombang', 'lat': -7.5500, 'lng': 112.2300},
    {'name': 'Kab. Nganjuk', 'lat': -7.6000, 'lng': 111.9000},
    {'name': 'Kab. Madiun', 'lat': -7.5400, 'lng': 111.6500},
    {'name': 'Kab. Magetan', 'lat': -7.6600, 'lng': 111.3300},
    {'name': 'Kab. Ngawi', 'lat': -7.4000, 'lng': 111.4400},
    {'name': 'Kab. Bojonegoro', 'lat': -7.1500, 'lng': 111.8800},
    {'name': 'Kab. Tuban', 'lat': -6.9000, 'lng': 112.0600},
    {'name': 'Kab. Lamongan', 'lat': -7.1200, 'lng': 112.4100},
    {'name': 'Kab. Gresik', 'lat': -7.1600, 'lng': 112.6500},
    {'name': 'Kab. Bangkalan', 'lat': -7.0300, 'lng': 112.7400},
    {'name': 'Kab. Sampang', 'lat': -7.1900, 'lng': 113.2400},
    {'name': 'Kab. Pamekasan', 'lat': -7.1600, 'lng': 113.4800},
    {'name': 'Kab. Sumenep', 'lat': -7.0100, 'lng': 113.8600},
    // Aceh
    {'name': 'Banda Aceh', 'lat': 5.5483, 'lng': 95.3238},
    {'name': 'Lhokseumawe', 'lat': 5.1877, 'lng': 97.1503},
    {'name': 'Langsa', 'lat': 4.4689, 'lng': 97.9677},
    {'name': 'Sabang', 'lat': 5.8933, 'lng': 95.3214},
    {'name': 'Subulussalam', 'lat': 2.6450, 'lng': 98.0034},
    {'name': 'Kab. Aceh Besar', 'lat': 5.4000, 'lng': 95.4000},
    {'name': 'Kab. Aceh Utara', 'lat': 5.1000, 'lng': 97.2000},
    {'name': 'Kab. Aceh Timur', 'lat': 4.6000, 'lng': 97.7000},
    {'name': 'Kab. Aceh Barat', 'lat': 4.4500, 'lng': 96.1300},
    {'name': 'Kab. Aceh Selatan', 'lat': 3.1300, 'lng': 97.4800},
    {'name': 'Kab. Aceh Tengah', 'lat': 4.6200, 'lng': 96.8500},
    {'name': 'Kab. Pidie', 'lat': 5.3000, 'lng': 95.9500},
    {'name': 'Kab. Bireuen', 'lat': 5.2000, 'lng': 96.7000},
    // Sumatera Utara
    {'name': 'Medan', 'lat': 3.5952, 'lng': 98.6722},
    {'name': 'Pematangsiantar', 'lat': 2.9600, 'lng': 99.0600},
    {'name': 'Sibolga', 'lat': 1.7400, 'lng': 98.7800},
    {'name': 'Tanjungbalai', 'lat': 2.9700, 'lng': 99.8000},
    {'name': 'Binjai', 'lat': 3.6000, 'lng': 98.4800},
    {'name': 'Tebing Tinggi', 'lat': 3.3300, 'lng': 99.1600},
    {'name': 'Padangsidimpuan', 'lat': 1.3800, 'lng': 99.2700},
    {'name': 'Gunungsitoli', 'lat': 1.2900, 'lng': 97.6200},
    {'name': 'Kab. Deli Serdang', 'lat': 3.5500, 'lng': 98.7700},
    {'name': 'Kab. Langkat', 'lat': 3.8000, 'lng': 98.3000},
    {'name': 'Kab. Karo', 'lat': 3.1200, 'lng': 98.5000},
    {'name': 'Kab. Simalungun', 'lat': 2.9000, 'lng': 99.0000},
    {'name': 'Kab. Asahan', 'lat': 2.9900, 'lng': 99.6200},
    {'name': 'Kab. Labuhanbatu', 'lat': 2.1200, 'lng': 100.0200},
    {'name': 'Kab. Tapanuli Utara', 'lat': 2.0000, 'lng': 99.0700},
    {'name': 'Kab. Tapanuli Selatan', 'lat': 1.3500, 'lng': 99.2500},
    {'name': 'Kab. Tapanuli Tengah', 'lat': 1.7000, 'lng': 98.6000},
    {'name': 'Kab. Nias', 'lat': 1.1200, 'lng': 97.6000},
    {'name': 'Kab. Mandailing Natal', 'lat': 0.8000, 'lng': 99.4000},
    {'name': 'Kab. Padang Lawas', 'lat': 1.0600, 'lng': 99.7500},
    {'name': 'Kab. Padang Lawas Utara', 'lat': 1.4600, 'lng': 99.6200},
    {'name': 'Kab. Dairi', 'lat': 2.8700, 'lng': 98.2300},
    // Sumatera Barat
    {'name': 'Padang', 'lat': -0.9471, 'lng': 100.4172},
    {'name': 'Bukittinggi', 'lat': -0.3100, 'lng': 100.3700},
    {'name': 'Padang Panjang', 'lat': -0.4700, 'lng': 100.4000},
    {'name': 'Payakumbuh', 'lat': -0.2200, 'lng': 100.6300},
    {'name': 'Solok', 'lat': -0.8000, 'lng': 100.6600},
    {'name': 'Sawahlunto', 'lat': -0.6800, 'lng': 100.7800},
    {'name': 'Pariaman', 'lat': -0.6200, 'lng': 100.1200},
    {'name': 'Kab. Agam', 'lat': -0.2800, 'lng': 100.2000},
    {'name': 'Kab. Tanah Datar', 'lat': -0.4600, 'lng': 100.5800},
    {'name': 'Kab. Lima Puluh Kota', 'lat': -0.0900, 'lng': 100.5400},
    {'name': 'Kab. Solok', 'lat': -0.9800, 'lng': 100.6400},
    {'name': 'Kab. Pesisir Selatan', 'lat': -1.5500, 'lng': 100.7500},
    {'name': 'Kab. Padang Pariaman', 'lat': -0.6000, 'lng': 100.2500},
    {'name': 'Kab. Pasaman', 'lat': 0.1700, 'lng': 100.1400},
    // Riau
    {'name': 'Pekanbaru', 'lat': 0.5071, 'lng': 101.4478},
    {'name': 'Dumai', 'lat': 1.6800, 'lng': 101.4500},
    {'name': 'Kab. Kampar', 'lat': 0.3200, 'lng': 101.1400},
    {'name': 'Kab. Bengkalis', 'lat': 1.4800, 'lng': 102.0800},
    {'name': 'Kab. Indragiri Hilir', 'lat': -0.5400, 'lng': 102.6500},
    {'name': 'Kab. Indragiri Hulu', 'lat': -0.5500, 'lng': 102.3500},
    {'name': 'Kab. Pelalawan', 'lat': 0.4700, 'lng': 102.7700},
    {'name': 'Kab. Siak', 'lat': 1.0700, 'lng': 101.9000},
    {'name': 'Kab. Kuantan Singingi', 'lat': -0.5200, 'lng': 101.5800},
    {'name': 'Kab. Rokan Hilir', 'lat': 1.9500, 'lng': 100.9200},
    {'name': 'Kab. Rokan Hulu', 'lat': 1.0000, 'lng': 100.4800},
    // Kepulauan Riau
    {'name': 'Tanjung Pinang', 'lat': 0.9186, 'lng': 104.4467},
    {'name': 'Batam', 'lat': 1.1300, 'lng': 104.0200},
    {'name': 'Kab. Bintan', 'lat': 1.1400, 'lng': 104.5600},
    {'name': 'Kab. Karimun', 'lat': 1.0700, 'lng': 103.4400},
    {'name': 'Kab. Natuna', 'lat': 3.9900, 'lng': 108.2200},
    {'name': 'Kab. Lingga', 'lat': -0.1200, 'lng': 104.6400},
    {'name': 'Kab. Anambas', 'lat': 2.9500, 'lng': 105.7500},
    // Jambi
    {'name': 'Jambi', 'lat': -1.6101, 'lng': 103.6131},
    {'name': 'Sungai Penuh', 'lat': -2.0700, 'lng': 101.3900},
    {'name': 'Kab. Muaro Jambi', 'lat': -1.6400, 'lng': 103.7600},
    {'name': 'Kab. Batanghari', 'lat': -1.8500, 'lng': 103.3000},
    {'name': 'Kab. Bungo', 'lat': -1.4900, 'lng': 102.1200},
    {'name': 'Kab. Kerinci', 'lat': -2.0800, 'lng': 101.4800},
    {'name': 'Kab. Merangin', 'lat': -2.0800, 'lng': 102.1800},
    {'name': 'Kab. Sarolangun', 'lat': -2.3000, 'lng': 102.6500},
    {'name': 'Kab. Tanjung Jabung Barat', 'lat': -1.1000, 'lng': 103.0500},
    {'name': 'Kab. Tanjung Jabung Timur', 'lat': -1.1700, 'lng': 103.8500},
    {'name': 'Kab. Tebo', 'lat': -1.4800, 'lng': 102.4400},
    // Sumatera Selatan
    {'name': 'Palembang', 'lat': -2.9761, 'lng': 104.7754},
    {'name': 'Prabumulih', 'lat': -3.4300, 'lng': 104.2300},
    {'name': 'Pagar Alam', 'lat': -4.0200, 'lng': 103.2400},
    {'name': 'Lubuklinggau', 'lat': -3.3000, 'lng': 102.8600},
    {'name': 'Kab. Banyuasin', 'lat': -2.8800, 'lng': 104.3800},
    {'name': 'Kab. Musi Banyuasin', 'lat': -2.7700, 'lng': 103.8300},
    {'name': 'Kab. Musi Rawas', 'lat': -3.1000, 'lng': 103.2300},
    {'name': 'Kab. Ogan Ilir', 'lat': -3.4300, 'lng': 104.6300},
    {'name': 'Kab. Ogan Komering Ilir', 'lat': -3.3400, 'lng': 105.0900},
    {'name': 'Kab. Ogan Komering Ulu', 'lat': -4.1300, 'lng': 104.0000},
    {'name': 'Kab. Lahat', 'lat': -3.7900, 'lng': 103.5400},
    {'name': 'Kab. Muara Enim', 'lat': -3.6600, 'lng': 103.7800},
    // Kep. Bangka Belitung
    {'name': 'Pangkalpinang', 'lat': -2.1300, 'lng': 106.1100},
    {'name': 'Kab. Bangka', 'lat': -1.8600, 'lng': 105.9600},
    {'name': 'Kab. Belitung', 'lat': -2.8800, 'lng': 107.6500},
    {'name': 'Kab. Belitung Timur', 'lat': -2.9100, 'lng': 108.1600},
    {'name': 'Kab. Bangka Selatan', 'lat': -2.7900, 'lng': 106.4200},
    {'name': 'Kab. Bangka Tengah', 'lat': -2.3700, 'lng': 106.1800},
    {'name': 'Kab. Bangka Barat', 'lat': -1.7800, 'lng': 105.4600},
    // Bengkulu
    {'name': 'Bengkulu', 'lat': -3.8004, 'lng': 102.2655},
    {'name': 'Kab. Rejang Lebong', 'lat': -3.4500, 'lng': 102.8500},
    {'name': 'Kab. Bengkulu Utara', 'lat': -3.3400, 'lng': 101.8800},
    {'name': 'Kab. Bengkulu Selatan', 'lat': -4.3500, 'lng': 102.9000},
    {'name': 'Kab. Kepahiang', 'lat': -3.6500, 'lng': 102.5700},
    {'name': 'Kab. Lebong', 'lat': -3.2400, 'lng': 102.2000},
    {'name': 'Kab. Mukomuko', 'lat': -2.5500, 'lng': 101.1200},
    {'name': 'Kab. Seluma', 'lat': -4.1000, 'lng': 102.4800},
    {'name': 'Kab. Kaur', 'lat': -4.8100, 'lng': 103.4300},
    // Lampung
    {'name': 'Bandar Lampung', 'lat': -5.4200, 'lng': 105.2600},
    {'name': 'Metro', 'lat': -5.1100, 'lng': 105.3100},
    {'name': 'Kab. Lampung Selatan', 'lat': -5.5600, 'lng': 105.5400},
    {'name': 'Kab. Lampung Tengah', 'lat': -4.8700, 'lng': 105.2600},
    {'name': 'Kab. Lampung Utara', 'lat': -4.8100, 'lng': 104.8300},
    {'name': 'Kab. Lampung Barat', 'lat': -5.1500, 'lng': 104.1700},
    {'name': 'Kab. Tanggamus', 'lat': -5.5200, 'lng': 104.6200},
    {'name': 'Kab. Lampung Timur', 'lat': -5.0800, 'lng': 105.6700},
    {'name': 'Kab. Way Kanan', 'lat': -4.4500, 'lng': 104.5300},
    {'name': 'Kab. Tulang Bawang', 'lat': -4.3200, 'lng': 105.5600},
    {'name': 'Kab. Pesawaran', 'lat': -5.4300, 'lng': 105.1800},
    {'name': 'Kab. Pringsewu', 'lat': -5.3600, 'lng': 104.9700},
    {'name': 'Kab. Mesuji', 'lat': -4.0800, 'lng': 105.4000},
    {'name': 'Kab. Tulang Bawang Barat', 'lat': -4.5000, 'lng': 105.2100},
    {'name': 'Kab. Pesisir Barat', 'lat': -5.1900, 'lng': 103.9400},
    // Kalimantan Barat
    {'name': 'Pontianak', 'lat': -0.0263, 'lng': 109.3425},
    {'name': 'Singkawang', 'lat': 0.9000, 'lng': 108.9800},
    {'name': 'Kab. Sambas', 'lat': 1.3600, 'lng': 109.3300},
    {'name': 'Kab. Mempawah', 'lat': 0.3800, 'lng': 109.1500},
    {'name': 'Kab. Sanggau', 'lat': 0.1200, 'lng': 110.5900},
    {'name': 'Kab. Ketapang', 'lat': -1.8500, 'lng': 109.9700},
    {'name': 'Kab. Sintang', 'lat': 0.0700, 'lng': 111.5000},
    {'name': 'Kab. Kapuas Hulu', 'lat': 0.8200, 'lng': 112.9300},
    {'name': 'Kab. Bengkayang', 'lat': 1.0700, 'lng': 109.6600},
    {'name': 'Kab. Landak', 'lat': 0.4300, 'lng': 109.7600},
    {'name': 'Kab. Sekadau', 'lat': 0.0300, 'lng': 110.9500},
    {'name': 'Kab. Melawi', 'lat': -0.5900, 'lng': 111.7000},
    {'name': 'Kab. Kayong Utara', 'lat': -1.4400, 'lng': 109.9500},
    {'name': 'Kab. Kubu Raya', 'lat': -0.2500, 'lng': 109.4700},
    // Kalimantan Tengah
    {'name': 'Palangkaraya', 'lat': -2.2136, 'lng': 113.9108},
    {'name': 'Kab. Kotawaringin Barat', 'lat': -2.7000, 'lng': 111.6200},
    {'name': 'Kab. Kotawaringin Timur', 'lat': -2.5400, 'lng': 112.9500},
    {'name': 'Kab. Kapuas', 'lat': -3.0100, 'lng': 114.3800},
    {'name': 'Kab. Barito Selatan', 'lat': -1.6800, 'lng': 114.8400},
    {'name': 'Kab. Barito Utara', 'lat': -1.0500, 'lng': 115.0900},
    {'name': 'Kab. Sukamara', 'lat': -2.6800, 'lng': 111.2400},
    {'name': 'Kab. Seruyan', 'lat': -2.7000, 'lng': 112.2500},
    {'name': 'Kab. Katingan', 'lat': -1.8700, 'lng': 113.4100},
    {'name': 'Kab. Pulang Pisau', 'lat': -2.7500, 'lng': 114.2600},
    {'name': 'Kab. Gunung Mas', 'lat': -1.5600, 'lng': 113.4900},
    {'name': 'Kab. Barito Timur', 'lat': -2.1300, 'lng': 115.1000},
    {'name': 'Kab. Murung Raya', 'lat': -0.6400, 'lng': 114.5800},
    // Kalimantan Selatan
    {'name': 'Banjarmasin', 'lat': -3.3186, 'lng': 114.5944},
    {'name': 'Banjarbaru', 'lat': -3.4400, 'lng': 114.8300},
    {'name': 'Kab. Tanah Laut', 'lat': -3.8000, 'lng': 114.7800},
    {'name': 'Kab. Kotabaru', 'lat': -3.0200, 'lng': 116.2300},
    {'name': 'Kab. Banjar', 'lat': -3.4100, 'lng': 114.8500},
    {'name': 'Kab. Barito Kuala', 'lat': -3.3900, 'lng': 114.6200},
    {'name': 'Kab. Tapin', 'lat': -2.9200, 'lng': 114.9000},
    {'name': 'Kab. Hulu Sungai Selatan', 'lat': -2.7900, 'lng': 115.1200},
    {'name': 'Kab. Hulu Sungai Tengah', 'lat': -2.5800, 'lng': 115.3800},
    {'name': 'Kab. Hulu Sungai Utara', 'lat': -2.4200, 'lng': 115.1300},
    {'name': 'Kab. Tabalong', 'lat': -2.1600, 'lng': 115.3800},
    {'name': 'Kab. Tanah Bumbu', 'lat': -3.4500, 'lng': 115.7000},
    {'name': 'Kab. Balangan', 'lat': -2.1100, 'lng': 115.4700},
    // Kalimantan Timur
    {'name': 'Samarinda', 'lat': -0.4948, 'lng': 117.1436},
    {'name': 'Balikpapan', 'lat': -1.2675, 'lng': 116.8289},
    {'name': 'Bontang', 'lat': -0.1300, 'lng': 117.5000},
    {'name': 'Kab. Paser', 'lat': -1.8700, 'lng': 116.2300},
    {'name': 'Kab. Kutai Kartanegara', 'lat': -0.4500, 'lng': 117.0000},
    {'name': 'Kab. Berau', 'lat': 2.1500, 'lng': 117.5000},
    {'name': 'Kab. Kutai Barat', 'lat': -0.4000, 'lng': 115.7500},
    {'name': 'Kab. Kutai Timur', 'lat': 0.5500, 'lng': 117.5900},
    {'name': 'Kab. Penajam Paser Utara', 'lat': -1.3000, 'lng': 116.7000},
    {'name': 'Kab. Mahakam Ulu', 'lat': 0.5500, 'lng': 115.2800},
    // Kalimantan Utara
    {'name': 'Tarakan', 'lat': 3.3000, 'lng': 117.6300},
    {'name': 'Kab. Bulungan', 'lat': 3.0500, 'lng': 117.5900},
    {'name': 'Kab. Malinau', 'lat': 3.5800, 'lng': 116.6300},
    {'name': 'Kab. Nunukan', 'lat': 4.1300, 'lng': 117.6700},
    {'name': 'Kab. Tana Tidung', 'lat': 3.6200, 'lng': 117.2500},
    // Sulawesi Utara
    {'name': 'Manado', 'lat': 1.4748, 'lng': 124.8421},
    {'name': 'Bitung', 'lat': 1.4400, 'lng': 125.1800},
    {'name': 'Tomohon', 'lat': 1.3200, 'lng': 124.8300},
    {'name': 'Kotamobagu', 'lat': 0.7400, 'lng': 124.3200},
    {'name': 'Kab. Minahasa', 'lat': 1.2600, 'lng': 124.8300},
    {'name': 'Kab. Minahasa Utara', 'lat': 1.4100, 'lng': 124.9000},
    {'name': 'Kab. Minahasa Selatan', 'lat': 1.1200, 'lng': 124.5500},
    {'name': 'Kab. Minahasa Tenggara', 'lat': 1.0700, 'lng': 124.7900},
    {'name': 'Kab. Bolaang Mongondow', 'lat': 0.7500, 'lng': 124.2200},
    {'name': 'Kab. Sangihe', 'lat': 3.4500, 'lng': 125.4800},
    {'name': 'Kab. Talaud', 'lat': 4.3000, 'lng': 126.7800},
    {'name': 'Kab. Siau Tagulandang Biaro', 'lat': 2.7500, 'lng': 125.4000},
    // Gorontalo
    {'name': 'Gorontalo', 'lat': 0.5435, 'lng': 123.0568},
    {'name': 'Kab. Gorontalo', 'lat': 0.6400, 'lng': 122.8000},
    {'name': 'Kab. Bone Bolango', 'lat': 0.5500, 'lng': 123.1800},
    {'name': 'Kab. Boalemo', 'lat': 0.6100, 'lng': 122.3600},
    {'name': 'Kab. Pohuwato', 'lat': 0.5400, 'lng': 121.5900},
    {'name': 'Kab. Gorontalo Utara', 'lat': 0.8000, 'lng': 122.8800},
    // Sulawesi Tengah
    {'name': 'Palu', 'lat': -0.9000, 'lng': 119.8700},
    {'name': 'Kab. Donggala', 'lat': -0.7000, 'lng': 119.7300},
    {'name': 'Kab. Poso', 'lat': -1.3900, 'lng': 120.7500},
    {'name': 'Kab. Banggai', 'lat': -1.0900, 'lng': 122.5100},
    {'name': 'Kab. Buol', 'lat': 1.1600, 'lng': 121.4500},
    {'name': 'Kab. Toli-Toli', 'lat': 1.0400, 'lng': 120.8200},
    {'name': 'Kab. Morowali', 'lat': -2.8000, 'lng': 121.8000},
    {'name': 'Kab. Parigi Moutong', 'lat': -0.8500, 'lng': 120.1800},
    {'name': 'Kab. Tojo Una-Una', 'lat': -1.1300, 'lng': 121.5500},
    {'name': 'Kab. Sigi', 'lat': -1.1100, 'lng': 119.9700},
    {'name': 'Kab. Banggai Kepulauan', 'lat': -1.5800, 'lng': 122.8800},
    {'name': 'Kab. Banggai Laut', 'lat': -1.6200, 'lng': 123.5000},
    {'name': 'Kab. Morowali Utara', 'lat': -1.9000, 'lng': 121.3000},
    // Sulawesi Barat
    {'name': 'Mamuju', 'lat': -2.6753, 'lng': 118.8870},
    {'name': 'Kab. Majene', 'lat': -3.5400, 'lng': 118.9700},
    {'name': 'Kab. Polewali Mandar', 'lat': -3.4300, 'lng': 119.3400},
    {'name': 'Kab. Mamasa', 'lat': -2.9500, 'lng': 119.3700},
    {'name': 'Kab. Mamuju Utara', 'lat': -1.8800, 'lng': 119.3500},
    {'name': 'Kab. Mamuju Tengah', 'lat': -2.1200, 'lng': 119.3800},
    // Sulawesi Selatan
    {'name': 'Makassar', 'lat': -5.1477, 'lng': 119.4327},
    {'name': 'Parepare', 'lat': -4.0100, 'lng': 119.6200},
    {'name': 'Palopo', 'lat': -2.9900, 'lng': 120.1900},
    {'name': 'Kab. Gowa', 'lat': -5.3100, 'lng': 119.7400},
    {'name': 'Kab. Maros', 'lat': -4.9800, 'lng': 119.5800},
    {'name': 'Kab. Bone', 'lat': -4.5400, 'lng': 120.3300},
    {'name': 'Kab. Bulukumba', 'lat': -5.5500, 'lng': 120.1900},
    {'name': 'Kab. Bantaeng', 'lat': -5.5400, 'lng': 119.9400},
    {'name': 'Kab. Jeneponto', 'lat': -5.6800, 'lng': 119.7300},
    {'name': 'Kab. Takalar', 'lat': -5.4800, 'lng': 119.4300},
    {'name': 'Kab. Sinjai', 'lat': -5.1300, 'lng': 120.2600},
    {'name': 'Kab. Soppeng', 'lat': -4.3500, 'lng': 119.8800},
    {'name': 'Kab. Wajo', 'lat': -4.1300, 'lng': 120.0300},
    {'name': 'Kab. Sidenreng Rappang', 'lat': -3.9000, 'lng': 119.7900},
    {'name': 'Kab. Pinrang', 'lat': -3.7800, 'lng': 119.6500},
    {'name': 'Kab. Enrekang', 'lat': -3.5600, 'lng': 119.7600},
    {'name': 'Kab. Luwu', 'lat': -2.6100, 'lng': 120.2800},
    {'name': 'Kab. Luwu Timur', 'lat': -2.6000, 'lng': 121.1000},
    {'name': 'Kab. Luwu Utara', 'lat': -2.5000, 'lng': 120.3800},
    {'name': 'Kab. Tana Toraja', 'lat': -3.1200, 'lng': 119.8500},
    {'name': 'Kab. Toraja Utara', 'lat': -2.9300, 'lng': 119.8200},
    {'name': 'Kab. Pangkep', 'lat': -4.8400, 'lng': 119.5500},
    {'name': 'Kab. Barru', 'lat': -4.4200, 'lng': 119.6900},
    {'name': 'Kab. Selayar', 'lat': -6.1200, 'lng': 120.4600},
    // Sulawesi Tenggara
    {'name': 'Kendari', 'lat': -3.9985, 'lng': 122.5130},
    {'name': 'Bau-Bau', 'lat': -5.4700, 'lng': 122.6000},
    {'name': 'Kab. Konawe', 'lat': -3.9000, 'lng': 122.0800},
    {'name': 'Kab. Kolaka', 'lat': -3.9000, 'lng': 121.6500},
    {'name': 'Kab. Muna', 'lat': -4.8500, 'lng': 122.7300},
    {'name': 'Kab. Buton', 'lat': -5.2900, 'lng': 122.8800},
    {'name': 'Kab. Bombana', 'lat': -4.7800, 'lng': 121.9000},
    {'name': 'Kab. Wakatobi', 'lat': -5.6200, 'lng': 123.7600},
    {'name': 'Kab. Konawe Selatan', 'lat': -4.0200, 'lng': 122.2800},
    {'name': 'Kab. Konawe Utara', 'lat': -3.5000, 'lng': 122.1500},
    {'name': 'Kab. Buton Utara', 'lat': -4.7800, 'lng': 123.0700},
    {'name': 'Kab. Kolaka Utara', 'lat': -3.3400, 'lng': 121.2500},
    {'name': 'Kab. Kolaka Timur', 'lat': -4.0500, 'lng': 121.8700},
    {'name': 'Kab. Muna Barat', 'lat': -4.8400, 'lng': 122.5300},
    {'name': 'Kab. Buton Tengah', 'lat': -5.3300, 'lng': 122.4200},
    {'name': 'Kab. Buton Selatan', 'lat': -5.6500, 'lng': 122.7700},
    // Bali
    {'name': 'Denpasar', 'lat': -8.6705, 'lng': 115.2126},
    {'name': 'Kab. Badung', 'lat': -8.6100, 'lng': 115.1800},
    {'name': 'Kab. Gianyar', 'lat': -8.5400, 'lng': 115.3200},
    {'name': 'Kab. Tabanan', 'lat': -8.5400, 'lng': 115.1200},
    {'name': 'Kab. Buleleng', 'lat': -8.1100, 'lng': 115.0900},
    {'name': 'Kab. Karangasem', 'lat': -8.4500, 'lng': 115.6100},
    {'name': 'Kab. Jembrana', 'lat': -8.3600, 'lng': 114.6200},
    {'name': 'Kab. Klungkung', 'lat': -8.5400, 'lng': 115.4000},
    {'name': 'Kab. Bangli', 'lat': -8.2800, 'lng': 115.3500},
    // Nusa Tenggara Barat
    {'name': 'Mataram', 'lat': -8.5833, 'lng': 116.1167},
    {'name': 'Bima', 'lat': -8.4600, 'lng': 118.7300},
    {'name': 'Kab. Lombok Barat', 'lat': -8.7100, 'lng': 116.1100},
    {'name': 'Kab. Lombok Tengah', 'lat': -8.7100, 'lng': 116.2700},
    {'name': 'Kab. Lombok Timur', 'lat': -8.6500, 'lng': 116.5400},
    {'name': 'Kab. Lombok Utara', 'lat': -8.3500, 'lng': 116.1500},
    {'name': 'Kab. Sumbawa', 'lat': -8.4900, 'lng': 117.4200},
    {'name': 'Kab. Sumbawa Barat', 'lat': -8.7400, 'lng': 116.8700},
    {'name': 'Kab. Dompu', 'lat': -8.5400, 'lng': 118.4700},
    {'name': 'Kab. Bima', 'lat': -8.6000, 'lng': 118.6500},
    // Nusa Tenggara Timur
    {'name': 'Kupang', 'lat': -10.1772, 'lng': 123.6070},
    {'name': 'Kab. Timor Tengah Selatan', 'lat': -9.8600, 'lng': 124.2700},
    {'name': 'Kab. Timor Tengah Utara', 'lat': -9.4500, 'lng': 124.4800},
    {'name': 'Kab. Belu', 'lat': -9.1100, 'lng': 124.8900},
    {'name': 'Kab. Alor', 'lat': -8.2200, 'lng': 124.5200},
    {'name': 'Kab. Flores Timur', 'lat': -8.3400, 'lng': 122.9800},
    {'name': 'Kab. Sikka', 'lat': -8.6200, 'lng': 122.2100},
    {'name': 'Kab. Ende', 'lat': -8.8400, 'lng': 121.6500},
    {'name': 'Kab. Ngada', 'lat': -8.7900, 'lng': 120.9600},
    {'name': 'Kab. Manggarai', 'lat': -8.6100, 'lng': 120.4600},
    {'name': 'Kab. Manggarai Barat', 'lat': -8.5000, 'lng': 119.8800},
    {'name': 'Kab. Sumba Timur', 'lat': -9.6600, 'lng': 120.2600},
    {'name': 'Kab. Sumba Barat', 'lat': -9.6300, 'lng': 119.4200},
    {'name': 'Kab. Lembata', 'lat': -8.3800, 'lng': 123.4200},
    {'name': 'Kab. Rote Ndao', 'lat': -10.4800, 'lng': 123.0600},
    {'name': 'Kab. Kupang', 'lat': -10.0800, 'lng': 123.7100},
    // Maluku
    {'name': 'Ambon', 'lat': -3.6554, 'lng': 128.1903},
    {'name': 'Tual', 'lat': -5.6400, 'lng': 132.7500},
    {'name': 'Kab. Maluku Tengah', 'lat': -3.4000, 'lng': 129.3000},
    {'name': 'Kab. Maluku Tenggara', 'lat': -5.6600, 'lng': 132.7300},
    {'name': 'Kab. Buru', 'lat': -3.4000, 'lng': 126.8000},
    {'name': 'Kab. Seram Bagian Timur', 'lat': -3.6000, 'lng': 130.4000},
    {'name': 'Kab. Seram Bagian Barat', 'lat': -3.0700, 'lng': 128.8700},
    {'name': 'Kab. Kepulauan Aru', 'lat': -6.2000, 'lng': 134.5000},
    {'name': 'Kab. Maluku Barat Daya', 'lat': -7.8000, 'lng': 129.5000},
    {'name': 'Kab. Kepulauan Tanimbar', 'lat': -7.9000, 'lng': 131.3000},
    {'name': 'Kab. Buru Selatan', 'lat': -3.8200, 'lng': 126.6000},
    // Maluku Utara
    {'name': 'Ternate', 'lat': 0.7833, 'lng': 127.3667},
    {'name': 'Tidore', 'lat': 0.6900, 'lng': 127.4000},
    {'name': 'Kab. Halmahera Barat', 'lat': 1.4200, 'lng': 127.5500},
    {'name': 'Kab. Halmahera Tengah', 'lat': 0.4800, 'lng': 128.2500},
    {'name': 'Kab. Halmahera Utara', 'lat': 1.7200, 'lng': 128.0100},
    {'name': 'Kab. Halmahera Selatan', 'lat': -0.5500, 'lng': 127.9000},
    {'name': 'Kab. Halmahera Timur', 'lat': 1.1000, 'lng': 128.3500},
    {'name': 'Kab. Kepulauan Sula', 'lat': -1.8500, 'lng': 125.3200},
    {'name': 'Kab. Pulau Morotai', 'lat': 2.3500, 'lng': 128.4800},
    {'name': 'Kab. Pulau Taliabu', 'lat': -1.8000, 'lng': 124.7500},
    // Papua
    {'name': 'Jayapura', 'lat': -2.5333, 'lng': 140.7167},
    {'name': 'Kab. Jayapura', 'lat': -2.5700, 'lng': 140.5400},
    {'name': 'Kab. Biak Numfor', 'lat': -1.1800, 'lng': 136.0800},
    {'name': 'Kab. Kepulauan Yapen', 'lat': -1.8800, 'lng': 136.3700},
    {'name': 'Kab. Sarmi', 'lat': -1.8700, 'lng': 138.7500},
    {'name': 'Kab. Keerom', 'lat': -2.8500, 'lng': 140.9200},
    {'name': 'Kab. Jayawijaya', 'lat': -4.0900, 'lng': 138.9500},
    {'name': 'Kab. Mimika', 'lat': -4.5500, 'lng': 136.8500},
    {'name': 'Kab. Merauke', 'lat': -8.4700, 'lng': 140.4000},
    {'name': 'Kab. Boven Digoel', 'lat': -6.1000, 'lng': 140.4800},
    {'name': 'Kab. Mappi', 'lat': -6.5000, 'lng': 139.3500},
    {'name': 'Kab. Nabire', 'lat': -3.3600, 'lng': 135.5000},
    {'name': 'Kab. Paniai', 'lat': -3.9000, 'lng': 136.3500},
    // Papua Barat
    {'name': 'Manokwari', 'lat': -0.8600, 'lng': 134.0800},
    {'name': 'Sorong', 'lat': -0.8800, 'lng': 131.2600},
    {'name': 'Kab. Fakfak', 'lat': -2.9200, 'lng': 132.3000},
    {'name': 'Kab. Kaimana', 'lat': -3.6600, 'lng': 133.7600},
    {'name': 'Kab. Teluk Wondama', 'lat': -2.7000, 'lng': 134.5000},
    {'name': 'Kab. Teluk Bintuni', 'lat': -1.8800, 'lng': 133.3300},
    {'name': 'Kab. Raja Ampat', 'lat': -0.2300, 'lng': 130.5200},
    {'name': 'Kab. Sorong', 'lat': -0.8800, 'lng': 131.4500},
    {'name': 'Kab. Sorong Selatan', 'lat': -1.4600, 'lng': 131.9000},
    {'name': 'Kab. Maybrat', 'lat': -1.4100, 'lng': 132.3800},
    {'name': 'Kab. Tambrauw', 'lat': -0.9700, 'lng': 132.4900},
  ];

  @override
  void initState() {
    super.initState();
    _wilayah = WilayahLokasi(_cities);
    Future.microtask(_siapkanWilayah);
    _loadCurrentLocation();
  }

  /// Bangun daftar seluruh kabupaten/kota dan kecamatan sekali saat halaman
  /// dibuka. Data wilayahnya offline, jadi tidak ada permintaan jaringan.
  void _siapkanWilayah() {
    final daftar = _wilayah.semua();
    if (!mounted) return;
    setState(() {
      _semuaLokasi = daftar;
      _filteredLokasi = daftar;
      _loading = false;
    });
  }

  Future<void> _loadCurrentLocation() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _currentLocation = prefs.getString('prayer_location') ?? '';
    });
  }

  void _filterCities(String query) {
    final q = query.toLowerCase().trim();
    setState(() {
      _filteredLokasi = q.isEmpty
          ? _semuaLokasi
          : _semuaLokasi
              .where((lokasi) =>
                  lokasi.nama.toLowerCase().contains(q) ||
                  lokasi.detail.toLowerCase().contains(q))
              .toList();
    });
  }

  Future<void> _selectLocation(PilihanLokasi lokasi) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prayer_location', lokasi.tersimpan);
    await prefs.setDouble('prayer_lat', lokasi.lat);
    await prefs.setDouble('prayer_lng', lokasi.lng);
    if (mounted) {
      Navigator.pop(context, {
        'name': lokasi.tersimpan,
        'lat': lokasi.lat,
        'lng': lokasi.lng,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.location_on_rounded,
            title: strings(context).pilihLokasi,
            subtitle: Text(strings(context).lokasiSub),
          ),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari kabupaten/kota atau kecamatan...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.55),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.55),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        borderSide: BorderSide(
                          color: accentColorOnSurface(context),
                          width: 1.4,
                        ),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _filterCities('');
                              },
                              icon: const Icon(Icons.clear_rounded),
                            )
                          : null,
                    ),
                    onChanged: _filterCities,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.place_rounded,
                        size: 13,
                        color: mutedTextColor(context),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          _currentLocation.isEmpty
                              ? '${_filteredLokasi.length} lokasi tersedia'
                              : 'Saat ini: $_currentLocation',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: mutedTextColor(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _filteredLokasi.isEmpty
                          ? _buildEmpty(context)
                          : ListView.builder(
                              padding: EdgeInsets.fromLTRB(
                                16,
                                2,
                                16,
                                AppSpacing.bottomContentWithSafeArea(context),
                              ),
                              itemCount: _filteredLokasi.length,
                              itemBuilder: (context, index) {
                                final city = _filteredLokasi[index];
                                return _buildCityTile(context, city);
                              },
                            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCityTile(BuildContext context, PilihanLokasi lokasi) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final selected = lokasi.tersimpan == _currentLocation;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.06)
            : scheme.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _selectLocation(lokasi),
          child: Container(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? AppColors.primary.withValues(alpha: isDark ? 0.40 : 0.25)
                    : scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary
                        .withValues(alpha: isDark ? 0.20 : 0.09),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.location_city_rounded,
                    color: accentColorOnSurface(context),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        lokasi.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lokasi.detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: mutedTextColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.chevron_right_rounded,
                  size: selected ? 20 : 22,
                  color: selected
                      ? accentColorOnSurface(context)
                      : mutedTextColor(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ModernCard(
            radius: 20,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.09),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.search_off_rounded,
                    size: 27,
                    color: accentColorOnSurface(context),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Lokasi tidak ditemukan',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(
                  'Coba kata kunci lain, misalnya nama kabupaten atau kota.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: mutedTextColor(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
