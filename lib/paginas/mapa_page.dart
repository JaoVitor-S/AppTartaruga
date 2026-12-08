import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:assistentemovel/providers/destino_provider.dart';

class MapaPage extends StatefulWidget {
  const MapaPage({super.key});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  static const Color azul = Color(0xFF1E3050);

  final TextEditingController enderecoController =
  TextEditingController(text: 'Instituto Federal de Alagoas, Arapiraca');

  GoogleMapController? mapController;
  Position? posicao;
  LatLng? destino;
  String nomeDestino = '';
  double? distanciaKm;
  String? erro;
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    iniciar();
  }

  @override
  void dispose() {
    enderecoController.dispose();
    super.dispose();
  }

  Future<void> iniciar() async {
    try {
      posicao = await obterPosicao();
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
    }
    if (!mounted) return;
    setState(() => carregando = false);
    if (posicao != null) calcular();
  }

  // verifica GPS, pede permissão e pega a localização atual
  Future<Position> obterPosicao() async {
    bool servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      throw Exception('Ative a localização (GPS) do aparelho.');
    }

    LocationPermission permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }
    if (permissao == LocationPermission.denied) {
      throw Exception('Permissão de localização negada.');
    }
    if (permissao == LocationPermission.deniedForever) {
      throw Exception(
          'Permissão negada permanentemente. Libere nas configurações do aparelho.');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  // converte o endereço em coordenadas, calcula a distância e registra no Provider
  Future<void> calcular() async {
    final endereco = enderecoController.text.trim();
    if (endereco.isEmpty || posicao == null) return;

    try {
      final resultados = await locationFromAddress(endereco);
      if (resultados.isEmpty) throw Exception('Endereço não encontrado.');

      final ponto = LatLng(resultados.first.latitude, resultados.first.longitude);
      final km = Geolocator.distanceBetween(
        posicao!.latitude,
        posicao!.longitude,
        ponto.latitude,
        ponto.longitude,
      ) /
          1000;

      if (!mounted) return;
      setState(() {
        destino = ponto;
        nomeDestino = endereco;
        distanciaKm = km;
      });

      // REGISTRA no Provider (a tela de Configurações vai LER)
      context.read<DestinoProvider>().registrar(endereco, km);

      await mostrarOsDoisPontos(ponto);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível encontrar esse endereço.')),
      );
    }
  }

  Future<void> mostrarOsDoisPontos(LatLng ponto) async {
    final lat = posicao!.latitude;
    final lng = posicao!.longitude;

    final sudoeste = LatLng(
      lat < ponto.latitude ? lat : ponto.latitude,
      lng < ponto.longitude ? lng : ponto.longitude,
    );
    final nordeste = LatLng(
      lat > ponto.latitude ? lat : ponto.latitude,
      lng > ponto.longitude ? lng : ponto.longitude,
    );

    await mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(southwest: sudoeste, northeast: nordeste),
        80,
      ),
    );
    mapController?.showMarkerInfoWindow(const MarkerId('destino'));
  }

  Set<Marker> get marcadores {
    final texto = distanciaKm == null
        ? null
        : 'Distância: ${distanciaKm!.toStringAsFixed(1)} km';

    return {
      Marker(
        markerId: const MarkerId('usuario'),
        position: LatLng(posicao!.latitude, posicao!.longitude),
        infoWindow: InfoWindow(title: 'Você está aqui', snippet: texto),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
      if (destino != null)
        Marker(
          markerId: const MarkerId('destino'),
          position: destino!,
          infoWindow: InfoWindow(title: nomeDestino, snippet: texto),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: azul,
        centerTitle: true,
        title: const Text('Mapa e distância', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator(color: azul))
          : erro != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            erro!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red.shade700),
          ),
        ),
      )
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: enderecoController,
                    decoration: const InputDecoration(
                      hintText: 'Digite o endereço de destino',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => calcular(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: azul),
                  onPressed: calcular,
                  icon: const Icon(Icons.search, color: Colors.white),
                ),
              ],
            ),
          ),
          if (distanciaKm != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Distância até o destino: ${distanciaKm!.toStringAsFixed(1)} km',
                style: const TextStyle(fontWeight: FontWeight.bold, color: azul),
              ),
            ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(posicao!.latitude, posicao!.longitude),
                zoom: 13,
              ),
              markers: marcadores,
              onMapCreated: (c) => mapController = c,
            ),
          ),
        ],
      ),
    );
  }
}