#!/usr/bin/env bash
# Haal transcript en (optioneel) frames op van een YouTube-video, voor analyse door Claude.
# Gebruik: ./analyseer.sh <youtube-url> [transcript|frames]
set -euo pipefail

URL="${1:?Gebruik: ./analyseer.sh <youtube-url> [transcript|frames]}"
MODUS="${2:-transcript}"

for cmd in yt-dlp ffmpeg; do
  if ! command -v "$cmd" >/dev/null; then
    echo "FOUT: $cmd ontbreekt. Installeer met: pip install yt-dlp  /  apt-get install ffmpeg (of brew install)" >&2
    exit 1
  fi
done

VIDEO_ID=$(yt-dlp --get-id "$URL")
UITVOER=$(mktemp -d -t yt-analyse-"$VIDEO_ID"-XXXX)
echo "Uitvoermap: $UITVOER"

# Altijd: ondertitels (handmatig of automatisch), Nederlands of Engels
yt-dlp --skip-download \
  --write-subs --write-auto-subs \
  --sub-langs "nl.*,en.*" --convert-subs srt \
  -o "$UITVOER/transcript" "$URL" || true

if compgen -G "$UITVOER/transcript*.srt" >/dev/null; then
  # srt -> platte tekst zonder tijdcodes en dubbele regels
  for srt in "$UITVOER"/transcript*.srt; do
    grep -vE '^[0-9]+$|^[0-9]{2}:[0-9]{2}' "$srt" | awk 'NF && $0!=vorige {print; vorige=$0}' \
      > "${srt%.srt}.txt"
  done
  echo "Transcript klaar: $(ls "$UITVOER"/transcript*.txt)"
else
  echo "Geen ondertitels gevonden. Tip: transcribeer lokaal met Whisper (pip install openai-whisper)."
fi

if [ "$MODUS" = "frames" ]; then
  yt-dlp -f "bv*[height<=720]+ba/b[height<=720]" -o "$UITVOER/video.%(ext)s" "$URL"
  VIDEO=$(ls "$UITVOER"/video.*)
  mkdir -p "$UITVOER/frames"
  # Frames bij scènewisselingen; valt de video stil, dan minimaal 1 frame per 30 s
  ffmpeg -loglevel error -i "$VIDEO" \
    -vf "select='gt(scene,0.3)+isnan(prev_selected_t)+gte(t-prev_selected_t,30)',scale=1024:-2" \
    -vsync vfr -q:v 3 "$UITVOER/frames/frame_%03d.jpg"
  AANTAL=$(ls "$UITVOER/frames" | wc -l)
  echo "$AANTAL frames opgeslagen in $UITVOER/frames"
  if [ "$AANTAL" -gt 40 ]; then
    echo "LET OP: meer dan 40 frames; laat Claude een selectie lezen, niet allemaal (tokens!)."
  fi
fi

echo "Klaar. Geef Claude de bestanden in: $UITVOER"
