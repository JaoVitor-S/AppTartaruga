import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapaPage extends StatefulWidget {
  const MapaPage({super.key});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  final enderecoController = TextEditingController();
  GoogleMapController? mapController;

  LatLng? minhaPosicao;
  LatLng destino = const LatLng(-9.745411162105748, -36.631326404465156);
  String nomeDestino = 'IFAL - Arapiraca';
  double distanciaKm = 0;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregarLocalizacao();
  }

  @override
  void dispose() {
    enderecoController.dispose();
    super.dispose();
  }

  // Verifica o serviço e as permissões antes de pegar a posição
  Future<Position> determinarPosicao() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw 'Ative a localização (GPS) do aparelho.';
    }
    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }
    if (permissao == LocationPermission.denied) {
      throw 'Permissão de localização negada.';
    }
    if (permissao == LocationPermission.deniedForever) {
      throw 'Permissão negada permanentemente. Libere nas configurações do app.';
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  Future<void> carregarLocalizacao() async {
    setState(() => erro = null);
    try {
      final posicao = await determinarPosicao();
      if (!mounted) return;
      setState(() {
        minhaPosicao = LatLng(posicao.latitude, posicao.longitude);
        calcularDistancia();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        erro = e is String ? e : 'Não foi possível obter a localização.';
      });
    }
  }

  void calcularDistancia() {
    final metros = Geolocator.distanceBetween(
      minhaPosicao!.latitude,
      minhaPosicao!.longitude,
      destino.latitude,
      destino.longitude,
    );
    distanciaKm = metros / 1000;
  }

  // Converte o endereço digitado em coordenadas (geocoding)
  Future<void> buscarEndereco() async {
    final texto = enderecoController.text.trim();
    if (texto.isEmpty || minhaPosicao == null) return;
    FocusScope.of(context).unfocus();
    try {
      final locais = await locationFromAddress(texto);
      if (!mounted) return;
      if (locais.isEmpty) throw 'Endereço não encontrado';
      setState(() {
        destino = LatLng(locais.first.latitude, locais.first.longitude);
        nomeDestino = texto;
        calcularDistancia();
      });
      await mostrarDoisPontos();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Endereço não encontrado.')),
      );
    }
  }

  // Enquadra os dois marcadores e abre o balão do destino
  Future<void> mostrarDoisPontos() async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted || mapController == null) return;
    final a = minhaPosicao!;
    final b = destino;
    final limites = LatLngBounds(
      southwest: LatLng(
        a.latitude < b.latitude ? a.latitude : b.latitude,
        a.longitude < b.longitude ? a.longitude : b.longitude,
      ),
      northeast: LatLng(
        a.latitude > b.latitude ? a.latitude : b.latitude,
        a.longitude > b.longitude ? a.longitude : b.longitude,
      ),
    );
    await mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(limites, 80),
    );
    if (!mounted) return;
    await mapController!.showMarkerInfoWindow(const MarkerId('destino'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa')),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (erro != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(erro!, textAlign: TextAlign.center),
            ElevatedButton(
              onPressed: carregarLocalizacao,
              child: const Text('Tentar novamente'),
            ),
            const TextButton(
              onPressed: Geolocator.openAppSettings,
              child: Text('Abrir configurações'),
            ),
          ],
        ),
      );
    }
    if (minhaPosicao == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final distancia = 'Distância: ${distanciaKm.toStringAsFixed(2)} km';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            controller: enderecoController,
            onSubmitted: (_) => buscarEndereco(),
            decoration: InputDecoration(
              labelText: 'Endereço de destino',
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: buscarEndereco,
              ),
            ),
          ),
        ),
        Text('$distancia (em linha reta)'),
        const SizedBox(height: 8),
        Expanded(
          child: GoogleMap(
            initialCameraPosition: CameraPosition(target: destino, zoom: 12),
            onMapCreated: (controller) {
              mapController = controller;
              mostrarDoisPontos();
            },
            markers: {
              Marker(
                markerId: const MarkerId('usuario'),
                position: minhaPosicao!,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueAzure,
                ),
                infoWindow: InfoWindow(
                  title: 'Você está aqui',
                  snippet: distancia,
                ),
              ),
              Marker(
                markerId: const MarkerId('destino'),
                position: destino,
                infoWindow: InfoWindow(title: nomeDestino, snippet: distancia),
              ),
            },
          ),
        ),
      ],
    );
  }
}