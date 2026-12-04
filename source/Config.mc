// Donde vive el texto que muestra el reloj.
// Se usa la API de GitHub (no raw.githubusercontent) porque no tiene cache de 5 minutos.
module Config {
    const URL = "https://api.github.com/repos/jadauy/garmin-estudio/contents/estudio.txt";

    // Solo si el repo es privado: token fine-grained con permiso "Contents: Read-only"
    // limitado a este repo. Si el repo es publico, dejarlo vacio.
    const TOKEN = "";
}
