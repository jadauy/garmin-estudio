# Estudio (app Connect IQ para Fenix 6X)

Muestra en el reloj el contenido de `estudio.txt` de este repositorio. Claude escribe sus respuestas en ese archivo y el reloj lo descarga.

## Montaje (una sola vez)

1. En GitHub, en la cuenta `jadauy`, crea un repositorio **publico** llamado `garmin-estudio` con la rama `main`. Sube a la raiz todo el contenido de este zip, incluido `estudio.txt`.
   - Si prefieres que sea privado, crea un token fine-grained con permiso Contents: Read-only solo para ese repo y pegalo en `source/Config.mc` (`TOKEN`).
   - Si usas otro nombre o cuenta, cambia `URL` en `source/Config.mc`.
2. En el computador, instala VS Code, la extension **Monkey C** y el **Connect IQ SDK Manager** (developer.garmin.com/connect-iq/sdk). Desde el SDK Manager descarga el SDK y el dispositivo **fenix 6X Pro / Sapphire**.
3. En VS Code, ejecuta `Monkey C: Generate a Developer Key` (solo la primera vez) y abre esta carpeta.
4. Ejecuta `Monkey C: Build for Device`, elige `fenix6xpro` y guarda el `.prg`.
5. Conecta el reloj al computador por USB y copia el `.prg` en `GARMIN/APPS/`. Desconectalo y la app **Estudio** aparecera en la lista de actividades/apps.

## Uso

- El Pixel debe estar cerca, con Bluetooth activado y Garmin Connect abierto en segundo plano. No hace falta tocarlo.
- Al abrir la app se carga el texto. Con START se recarga.
- DOWN y UP avanzan y retroceden una pantalla. Mantener UP cambia el tamano de letra. BACK sale de la app.

## Formato de `estudio.txt`

- `# Titulo`: se muestra en amarillo.
- Una linea vacia separa parrafos.
- Usa solo texto plano. No uses tablas, LaTeX ni markdown.
