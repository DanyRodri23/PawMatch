// Veterinarias de Costa Rica.
// Solo guardamos nombre, zona y placeId (para abrir Google Maps).
// "h24" indica que Google la mostraba abierta 24 horas; puede cambiar,
// por eso la app avisa que se confirme antes de ir.

const List<String> vetProvinces = [
  "San José",
  "Alajuela",
  "Cartago",
  "Heredia",
  "Guanacaste",
  "Puntarenas",
  "Limón",
];

Map<String, dynamic> _v(String id, String name, String area, String placeId,
        {bool h24 = false}) =>
    {
      "id": "vet-$id",
      "name": name,
      "location": area,
      "placeId": placeId,
      "h24": h24,
    };

final Map<String, Map<String, List<Map<String, dynamic>>>> vetsData = {
  "hospitales": {
    "San José": [
      _v("intensivet", "Hospital Veterinario INTENSIVET", "Sabana Sur, San José", "ChIJ22NIhaH8oI8RomuRIQ77Cjw", h24: true),
      _v("medical-pets-sj", "Hospital Veterinario Medical Pets San José", "Curridabat, San José", "ChIJHzdGIKrmoI8RjrWqC6WdMuA", h24: true),
      _v("chacon", "Hospital Veterinario Drs. Chacón 24 Horas", "Guadalupe, Goicoechea", "ChIJcXO_yX3koI8Riga-JX08uNQ", h24: true),
      _v("hipermascotas", "Hospital Veterinario Hipermascotas", "Guadalupe, Goicoechea", "ChIJD2IKUuTloI8R6mO8QcQVD1c", h24: true),
      _v("agromedica", "Hospital Veterinario Agromédica", "Escazú, San José", "ChIJTUHCEIz8oI8Rg-VvsyNHc5U", h24: true),
    ],
    "Alajuela": [
      _v("santamaria", "Hospital Veterinario Santamaría", "Alajuela centro", "ChIJAVVDiHz5oI8RJ4N36hD8c_Q", h24: true),
      _v("kabala", "Hospital Veterinario Kabala", "Alajuela centro", "ChIJLSV2hGT5oI8RmaApCiwNxbE", h24: true),
      _v("occidente", "Hospital Veterinario de Occidente", "Atenas, Alajuela", "ChIJR5ZoeRpRoI8RivRa1dyUG1Y", h24: true),
    ],
    "Cartago": [
      _v("la-granjita", "Hospital Veterinario La Granjita", "El Carmen, Cartago", "ChIJzxoRH8PfoI8R4bYTvIfW8Xg", h24: true),
      _v("medical-pets-cartago", "Hospital Veterinario Medical Pets Cartago", "Cartago centro", "ChIJ9W4mNuXfoI8RxE7jWR0zfQE", h24: true),
      _v("vitalvet", "VitalVet Hospital Veterinario", "Cartago", "ChIJG-icV-LfoI8RTJrnm9MdFdU", h24: true),
      _v("metropoli", "Hospital Metrópoli Especialidades Veterinarias", "El Molino, Cartago", "ChIJl00MnX7hoI8R1VlbvXbgIzc"),
    ],
    "Heredia": [
      _v("medical-care", "Hospital Veterinario Medical Care", "Heredia centro", "ChIJF4-tPIT7oI8RE5CrOls2YyI", h24: true),
      _v("san-rafael", "Hospital Veterinario San Rafael", "San Rafael de Heredia", "ChIJVUZiPfjloI8R3g-XcPbZYto"),
      _v("una", "Hospital de Especies Menores y Silvestres (UNA)", "Barreal, Heredia", "ChIJK53PXxn7oI8RpxZmoXx2UEY"),
    ],
    "Guanacaste": [],
    "Puntarenas": [],
    "Limón": [],
  },
  "clinicas": {
    "San José": [
      _v("vicovet", "Veterinary Clinic Vicovet", "Sabanilla, Montes de Oca", "ChIJ9xYJqwzkoI8RLHhZq3PNhIs", h24: true),
      _v("vet24-escazu", "Veterinary 24 hours", "Escazú, San José", "ChIJmaHgsGH8oI8RpgfFVEWwkXQ", h24: true),
    ],
    "Alajuela": [
      _v("vb", "Centro Veterinario VB", "El Llano, Alajuela", "ChIJIedwczH5oI8RV41eOJC_S2M", h24: true),
      _v("el-exito", "Veterinaria El Éxito", "Monserrat, Alajuela", "ChIJPSp8u933oI8Rok4lR8pbr-E", h24: true),
      _v("la-vete", "La Vete Alajuela", "Acequia Grande, Alajuela", "ChIJD7-aVMb5oI8RLwy2bYtEumA"),
      _v("el-establo", "Veterinaria El Establo", "El Carmen, Alajuela", "ChIJjS9EdcX5oI8Rp6wwFNBnWKw"),
    ],
    "Cartago": [
      _v("ucivet", "UCIVet Centro de Emergencias 24 horas", "Cartago centro", "ChIJt7OxfcHfoI8RvbNG1MoL0Oo", h24: true),
      _v("pablo-gonzalez", "Consultorio Veterinario Dr. Pablo González", "El Molino, Cartago", "ChIJWYDCgSTfoI8R3wqAg9PWpZs", h24: true),
    ],
    "Heredia": [
      _v("vet-market", "Vet & Market CR", "Mercedes Norte, Heredia", "ChIJWYxBSvT7oI8RGDgt8PgNKgw", h24: true),
      _v("el-corral", "Clínica Veterinaria El Corral", "Heredia centro", "ChIJNzjQ_sL6oI8RKeCPqxoO74M"),
      _v("innovavet", "Veterinaria Innovavet", "Los Ángeles, Heredia", "ChIJ9WEHz9z6oI8RGIKe9_pwgqQ"),
      _v("animal-care", "Animal Care", "Los Ángeles, Heredia", "ChIJKyaW09z6oI8R27Zy69l5TfY"),
      _v("jimmy-cordero", "Veterinaria Dr. Jimmy Cordero", "Fátima, Heredia", "ChIJFT4TDcT6oI8RrO6XEcP1hos"),
    ],
    "Guanacaste": [
      _v("guanavet", "Guanavet Veterinary Clinic", "Liberia", "ChIJo-so3yl9dY8RgC1lj3BgYfg", h24: true),
      _v("delgado", "Clínica Veterinaria Dr. Delgado", "Nicoya", "ChIJpXavWUy3n48R2EHZVSOBDSk"),
      _v("centro-mascotas", "Centro de Mascotas", "Nicoya", "ChIJ1VcKaUy3n48RIZ9AVUMLzKM"),
    ],
    "Puntarenas": [
      _v("carvher", "Clínica Veterinaria CarvHer Vet", "Puntarenas centro", "ChIJzxhGmpovoI8RrIIF2d506QU", h24: true),
      _v("nuske", "Nuskë Vet Center", "Esparza", "ChIJc2HPPh43oI8RWgXEUGco0lE"),
      _v("rudin-salazar", "Clínica y Farmacia Veterinaria Rudin y Salazar", "Puntarenas centro", "ChIJbT-Lt-suoI8RsjoOXeS12yk"),
    ],
    "Limón": [
      _v("alvarado", "Veterinaria Alvarado", "Limón centro", "ChIJx6WB5HIFp48Rhj3UgHyfTXQ"),
      _v("terravets", "Veterinaria Terravets", "Limón centro", "ChIJdwlC1ksFp48RXrmKtS-xGCQ"),
      _v("dogtown", "DogTown Pet", "Limón centro", "ChIJO0jmbAAFp48RMO7EeHyb3RU"),
      _v("medipets-limon", "Medipets Limón", "Limón centro", "ChIJdbcwUIMFp48Rq7u-1yjIxQo"),
    ],
  },
};

/// Fotos de veterinarias que dieron permiso.
/// Pasos: guarda la foto en assets/vets/ y agrega una línea aquí.
/// Ejemplo:  "vet-chacon": "assets/vets/chacon.jpg",
const Map<String, String> vetPhotos = {
  // "vet-chacon": "assets/vets/chacon.jpg",
};
