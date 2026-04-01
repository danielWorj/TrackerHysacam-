class Ville {
  final int? id ;
  final String? nom;

  const Ville({
    this.id,
    this.nom
  });

  factory Ville.fromJson(Map<String,dynamic> json){
    return Ville(
      id : json['id'],
      nom : json['nom']
    );
  }

  Map<String,dynamic> toJson(){
    return {
      if(id !=null) 'id':id,
      if(nom != null) 'nom': nom,
    };
  }
}