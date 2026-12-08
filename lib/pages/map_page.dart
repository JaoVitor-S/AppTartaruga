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
  //controle remoto do mapa, e o completer guarda esse controle pra quando carregar o mapa

  late Future<Set<Marker>> futureMarkers;

  // localizacao

  late LatLng myLocation;
  //a posicao do usuario

  LatLng ifalLocation = LatLng(-9.745411162105748, -36.631326404465156);
  //posicao fixa do ifal com latitude e longitude


  @override
  void initState() {
    super.initState();
    futureMarkers = carregarMarcadores();
    //roda uma vez quando a tela abre e ja busca a localização e os marcadores
    //marcadores --> tanto a localização fixa quanto a do usuario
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

      //parte que foi mudada

      body: FutureBuilder(
        future: futureMarkers,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return GoogleMap(
              markers: snapshot.requireData,
              mapType: MapType.normal,
              //escolhe o visual padrao do mapa (com ruas)

              initialCameraPosition: CameraPosition(target: myLocation, zoom: 14),
              //inicia com a localizaçao do usuario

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

    Position myLocationPosition = await getCurrentPosition();
    // conseguir a localizacao do usuario
    myLocation = LatLng(myLocationPosition.latitude, myLocationPosition.longitude);


    double distance = Geolocator.distanceBetween(

      myLocation.latitude,
      myLocation.longitude,
      ifalLocation.latitude,
      ifalLocation.longitude,

    );
    // calculo da distancia

    double distanceInKm = distance / 1000;
    // conversão pra quilometro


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


    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }
    //verifica se o gps do celular está ligado


    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }
    //caso o gps nao esteja ativo, aqui ele pede a permissao para ativar


    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }
    //aqui ele da erro caso o usuario nao ativar


    return await Geolocator.getCurrentPosition();
    //se estiver tudo certo, vai pegar a latitude e a longitude atual do usuario
  }

  Future<void> _goToIfal() async {
    final GoogleMapController controller = await _controller.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: ifalLocation, zoom: 16)),
    );
    //quando clicar, ele move levemente a camera até o ifal e distancia ela
  }
}