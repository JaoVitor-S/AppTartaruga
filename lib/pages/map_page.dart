import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => MapSampleState();
}

class MapSampleState extends State<MapPage> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();

  late Future<Set<Marker>> futureMarkers;

  // Localizacoes
  late LatLng myLocation;
  LatLng ifalLocation = LatLng(-9.745411162105748, -36.631326404465156);

  @override
  void initState() {
    super.initState();
    futureMarkers = carregarMarcadores();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[900],
        title: Text('Local de estudo'),
        centerTitle: true,
        titleTextStyle: TextStyle(fontSize: 24),
      ),
      body: FutureBuilder(
        future: futureMarkers,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return GoogleMap(
              markers: snapshot.requireData,
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(target: myLocation, zoom: 14),
              onMapCreated: (GoogleMapController controller) {
                _controller.complete(controller);
              },
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          return Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToIfal,
        label: const Text('Ir para o IFAL'),
        icon: const Icon(Icons.school),
      ),
    );
  }

  Future<Set<Marker>> carregarMarcadores() async {
    // Obter localizacao atual do usuario
    Position myLocationPosition = await getCurrentPosition();

    myLocation = LatLng(myLocationPosition.latitude, myLocationPosition.longitude);

    // Calcular a distancia entre dois pontos
    double distance = Geolocator.distanceBetween(
      myLocation.latitude,
      myLocation.longitude,
      ifalLocation.latitude,
      ifalLocation.longitude,
    );

    // Converter p/ km
    double distanceInKm = distance / 1000;

    Set<Marker> markes = {
      Marker(
        markerId: MarkerId('1'),
        position: myLocation,
        infoWindow: InfoWindow(title: 'Você está aqui!'),
      ),
      Marker(
        markerId: MarkerId('2'),
        position: ifalLocation,
        infoWindow: InfoWindow(
          title: 'IFAL - campus Arapiraca',
          snippet: 'Distancia de ${distanceInKm.toStringAsFixed(2)} km',
        ),
      ),
    };

    return markes;
  }

  Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Verificar se o GPS está ativo
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    // Verficar se permissao de acessar os dados de Localizacao
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Solicitar a permissao de acesso aos dados de Localizacao
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    // Retornar a posicao atual do usuario
    return await Geolocator.getCurrentPosition();
  }

  Future<void> _goToIfal() async {
    final GoogleMapController controller = await _controller.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: ifalLocation, zoom: 16)),
    );
  }
}