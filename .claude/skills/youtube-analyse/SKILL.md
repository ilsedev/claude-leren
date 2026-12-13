---
name: youtube-analyse
description: Analyseer een YouTube-video, inclusief beelden. Gebruik wanneer de gebruiker vraagt een YouTube-filmpje te bekijken, samen te vatten of te analyseren, of een YouTube-link geeft met zo'n vraag.
---

# YouTube-video analyseren

Claude kan video niet rechtstreeks bekijken. Deze skill haalt het transcript op en, als de beelden ertoe doen, frames bij scènewisselingen. Die lees je daarna als tekst en afbeeldingen.

## Stappen

1. Bepaal wat nodig is:
   - Gaat de vraag over wat er **gezegd** wordt → alleen transcript (snel en goedkoop).
   - Doen de **beelden** ertoe (demo's, slides, code in beeld) → ook frames.
2. Voer het script uit vanuit deze map:
   - `./analyseer.sh "<url>"` — alleen transcript
   - `./analyseer.sh "<url>" frames` — transcript + frames
3. Lees het `.txt`-transcript uit de uitvoermap die het script noemt.
4. Bij frames: lees ze selectief met de Read-tool (elk frame kost veel tokens). Bij meer dan ~20 frames: lees eerst elk derde frame en kijk gerichter waar nodig.
5. Beantwoord de vraag van de gebruiker; verwijs bij beeldbeschrijvingen naar het framenummer en, via het transcript, naar het moment in de video.

## Vereisten

- `yt-dlp` en `ffmpeg` geïnstalleerd (het script meldt het als ze ontbreken).
- Netwerktoegang tot `www.youtube.com` en `*.googlevideo.com`. In een cloudsessie moeten die hosts in de omgeving zijn toegestaan; alleen-transcript werkt al met `www.youtube.com`.

## Beperkingen

- Geen ondertitels beschikbaar → stel voor om lokaal met Whisper te transcriberen.
- Downloaden van YouTube is formeel tegen de voorwaarden van YouTube; gebruik dit voor eigen analyse.
