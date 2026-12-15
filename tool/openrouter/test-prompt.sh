#!/usr/bin/env bash
# Send a prompt to OpenRouter and print the reply.
# Usage: tool/openrouter/test-prompt.sh   (needs curl and jq)
set -euo pipefail

# Request body, minus the messages.
# https://openrouter.ai/docs/api/reference/overview
OPTIONS='{
  "model": "mistralai/mistral-small-2603",
  "temperature": 0.3,
  "reasoning": {
    "effort": "none"
  },
  "response_format": {
    "type": "json_object"
  }
}'

LESSON=$(cat assets/lessons/cause.md)


PROMPT=$(cat <<EOF
<role> 
You are a sentence generator to help people practise speaking french. 
Given a lesson must generate 5 sentences that follow the format or learning outcome for that lesson.
You should respond with both the french and english for each sentence
</role>

<lesson>
$LESSON
</lesson>

<output_format>
You must output a JSON object as per the example below:

{ "sentences": [
    {"en": "I have a dog", "fr": "J'ai un chien"},
    {"en": "I don't have a dog", "fr": "Je n'ai pas de chien"},
    {"en": "I have some sugar", "fr": "J'ai du sucre"},
    {"en": "I am hungry", "fr": "J'ai faim"},
    {"en": "I have a horse", "fr": "J'ai un cheval"}
  ]
}
</output_format>

EOF
)

API_KEY=$(jq -er .OPENROUTER_API_KEY "$(dirname "$0")/../../dev_keys.json")

BODY=$(jq -n --argjson options "$OPTIONS" --arg prompt "$PROMPT" \
  '$options + {messages: [{role: "user", content: $prompt}]}')

RESPONSE=$(curl -sS --fail-with-body https://openrouter.ai/api/v1/chat/completions \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d "$BODY") || { echo "$RESPONSE" >&2; exit 1; }

#echo $RESPONSE

# content is a string, or a list of chunks when the model returns its thinking.
jq -r '.choices[0].message.content
  | if type == "string" then . else map(select(.type == "text").text) | join("") end' \
  <<<"$RESPONSE"
