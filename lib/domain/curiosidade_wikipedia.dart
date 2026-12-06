//molde de como vai ser o objeto. Sempre que tiver que
//representar uma curiosidade da wikipedia, ele vai usar essa
//classe como molde

class CuriosidadeWikipedia {
  late String titulo;
  late String texto;


  CuriosidadeWikipedia({
    required this.titulo,
    required this.texto,

  });


  CuriosidadeWikipedia.fromJson(Map<String, dynamic> json) {
    titulo = json['title'];
    texto = json['extract'];

  }
}