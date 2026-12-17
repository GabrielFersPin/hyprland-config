#!/usr/bin/env bash
STATE_FILE="/tmp/handy_recording_state"

if [ -f "$STATE_FILE" ]; then
    rm -f "$STATE_FILE"
    paplay /usr/lib/Handy/resources/pop_stop.wav &
    notify-send -t 1500 -a "Handy" -i audio-input-microphone "Handy" "⏳ Transcribing..."
    handy --toggle-transcription
else
    touch "$STATE_FILE"
    paplay /usr/lib/Handy/resources/pop_start.wav &
    notify-send -t 2000 -a "Handy" -i audio-input-microphone "Handy" "🎙️ Recording... Speak now"
    handy --toggle-transcription
fi
