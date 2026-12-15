#!/usr/bin/env bash
# Checks whether a voice can be used for text-to-speech through OpenRouter,
# e.g. an ElevenLabs Voice Library id or one of OpenRouter's preset names.
#
# Usage: tool/openrouter/test_voice.sh <voice_id> [text]   (needs curl and jq)
# Reads OPENROUTER_API_KEY from dev_keys.json at the repo root.
#
# 200 + a playable test_voice.mp3 -> the voice works; add it to the speech
#   model's voices in lib/constants/ai_models.dart.
# 4xx/5xx -> the error body is printed.
set -euo pipefail

voice_id="${1:?usage: $0 <voice_id> [text]}"
text="${2:-Bonjour, comment ça va ?}"
API_KEY=$(jq -er .OPENROUTER_API_KEY "$(dirname "$0")/../../dev_keys.json")
out="test_voice.mp3"

status=$(curl -sS -X POST https://openrouter.ai/api/v1/audio/speech \
  -H "Authorization: Bearer ${API_KEY}" \
  -H "Content-Type: application/json" \
  -d "$(jq -n --arg voice "$voice_id" --arg input "$text" '{
        model: "elevenlabs/eleven-multilingual-v2",
        input: $input,
        voice: $voice,
        response_format: "mp3"
      }')" \
  -o "$out" -w "%{http_code}")

echo "HTTP $status"
if [ "$status" = "200" ]; then
  echo "OK: voice $voice_id works. Audio saved to $out"
else
  cat "$out"; echo
  rm -f "$out"
  exit 1
fi
