---
name: video
description: Prepara y procesa vídeo para redes sociales. Recorta a 9:16, quita silencios, transcribe en local, genera subtítulos con buenos tiempos, comprime por plataforma y edita por script. Usa FFmpeg, whisper.cpp, auto-editor, Remotion y Postiz.
---

# Vídeo

## Cuándo usarla

- Hay que adaptar un vídeo a 9:16, con subtítulos o comprimido para una plataforma.
- Hay que quitar silencios, transcribir o generar subtítulos.
- Hay que crear vídeo con datos o editar por script.
- Hay que grabar pantalla o programar publicaciones.

Ejemplo: "Convierte este vídeo horizontal en un clip 9:16 con subtítulos en español y comprímelo para Reels."

## Reglas

- No uses `kkroening/ffmpeg-python`: está sin mantenimiento desde 2024. Usa FFmpeg directo o Remotion.
- Usa `whisper.cpp` para transcripción local si el contenido es sensible; no lo subas a la nube.
- Conserva el archivo original. Trabaja siempre sobre copias.
- Verifica el resultado: duración, resolución, pista de audio y sincronía de subtítulos.

## Pasos

1. **Analiza la entrada.** Pide `ffprobe` del archivo: duración, resolución, fps, códecs de vídeo y audio, pistas. Pregunta plataforma, formato y si hay subtítulos o música.
2. **Recorte y silencios.** Usa `WyattBlue/auto-editor` para quitar silencios y `mifi/lossless-cut` o FFmpeg con `-c copy` para cortes sin recodificar.
3. **Transcripción y subtítulos.**
   - Transcribe con `ggml-org/whisper.cpp` (local).
   - Ajusta tiempos con `jianfch/stable-ts`.
   - Exporta SRT o VTT y revisa manualmente nombres propios y cifras.
4. **Formato por plataforma.**
   - 9:16: escala y rellena o recorta con FFmpeg (`scale` + `pad` o `crop` según el encuadre).
   - Comprime por plataforma (bitrate y códecs adecuados a vertical y móvil). Quema subtítulos solo si la plataforma lo pide.
5. **Edición por script.** `Zulko/moviepy` para edición en Python; `remotion-dev/remotion` para vídeo con datos o generación en lote.
6. **Grabación.** `obsproject/obs-studio` para captura y grabación de pantalla.
7. **Publicación.** `gitroomhq/postiz-app` para programar sin SaaS.
8. **Entrega.** Comandos usados, archivo final, versión con y sin subtítulos, y nota de verificación.

## Herramientas de referencia

| Repo | Para qué |
|---|---|
| FFmpeg/FFmpeg | 9:16, subtítulos, compresión por plataforma |
| WyattBlue/auto-editor | Quitar silencios automáticamente |
| ggml-org/whisper.cpp | Transcripción local, sin nube |
| jianfch/stable-ts | Timings de subtítulo correctos |
| remotion-dev/remotion | Vídeo con datos, generación en lote |
| Zulko/moviepy | Edición por script en Python |
| mifi/lossless-cut | Cortes sin recodificar |
| obsproject/obs-studio | Captura y grabación de pantalla |
| gitroomhq/postiz-app | Programar publicaciones sin SaaS |

## Salida

Comandos de FFmpeg listos para ejecutar, archivos generados y lista de comprobación del resultado.
