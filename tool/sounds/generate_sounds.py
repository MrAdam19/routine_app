#!/usr/bin/env python3
"""Génère les deux petits sons de l'app (assets/sounds/*.wav).

Aucun fichier audio tiers : ce sont des notes synthétisées ici même
(sinus + deux harmoniques, enveloppe à décroissance exponentielle, comme
une lame de carillon), donc libres de droits et reproductibles.

Lancer depuis la racine du dépôt :  python3 tool/sounds/generate_sounds.py
"""
import math
import struct
import wave

RATE = 44100


def bell(freq, duration, volume=0.5):
    """Une note de carillon : attaque douce (8 ms), longue extinction."""
    samples = []
    for i in range(int(RATE * duration)):
        t = i / RATE
        attack = min(1.0, t / 0.008)
        decay = math.exp(-4.2 * t / duration)
        tone = (
            math.sin(2 * math.pi * freq * t)
            + 0.28 * math.sin(2 * math.pi * 2 * freq * t) * math.exp(-3 * t)
            + 0.10 * math.sin(2 * math.pi * 3 * freq * t) * math.exp(-6 * t)
        )
        samples.append(volume * attack * decay * tone)
    return samples


def mix(notes, total):
    """notes : liste de (instant de départ en s, échantillons)."""
    out = [0.0] * int(RATE * total)
    for start, samples in notes:
        offset = int(RATE * start)
        for i, value in enumerate(samples):
            if offset + i < len(out):
                out[offset + i] += value
    # Fondu final de 30 ms : pas de clic à la coupure.
    fade = int(RATE * 0.03)
    for i in range(fade):
        out[-1 - i] *= i / fade
    peak = max(abs(v) for v in out) or 1.0
    scale = min(1.0, 0.7 / peak)
    return [v * scale for v in out]


def write(path, samples):
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(v * 32767)) for v in samples))
    print(f"Écrit {path} ({len(samples) / RATE:.2f} s)")


# Fin d'un minuteur : deux notes descendantes, calmes (quinte juste).
write(
    "assets/sounds/timer_end.wav",
    mix([(0.0, bell(783.99, 1.1)), (0.32, bell(523.25, 1.3))], 1.7),
)

# Fin d'une routine : trois notes montantes (accord majeur), un peu plus
# lumineuses, toujours brèves.
write(
    "assets/sounds/routine_done.wav",
    mix(
        [
            (0.0, bell(523.25, 0.9, 0.45)),
            (0.16, bell(659.25, 0.9, 0.45)),
            (0.32, bell(783.99, 1.3, 0.5)),
        ],
        1.7,
    ),
)
