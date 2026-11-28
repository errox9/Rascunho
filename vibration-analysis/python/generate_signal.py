import numpy as np
from pathlib import Path

# Configurações do sinal
FS = 5000
DURATION = 1.0

FUNDAMENTAL = 60
HARMONIC = 180

AMPLITUDE_1 = 1.0
AMPLITUDE_3 = 0.2

DC_OFFSET = 0.15
NOISE_STD = 0.05

# Reprodutibilidade
np.random.seed(42)

# Vetor de tempo
N = int(FS * DURATION)
t = np.arange(N) / FS

# Geração do sinal
signal = (
    AMPLITUDE_1 * np.sin(2 * np.pi * FUNDAMENTAL * t)
    + AMPLITUDE_3 * np.sin(2 * np.pi * HARMONIC * t)
    + DC_OFFSET
    + np.random.normal(0, NOISE_STD, N)
)

# Características de referência
signal_mean = np.mean(signal)

# RMS calculado após remoção do DC
signal_rms = np.sqrt(np.mean((signal - signal_mean) ** 2))

# Pico absoluto após remoção do DC
signal_peak = np.max(np.abs(signal - signal_mean))

# Fator de crista
crest_factor = signal_peak / signal_rms

# Salvar CSV
output_path = Path(__file__).resolve().parent.parent / "data"
output_path.mkdir(parents=True, exist_ok=True)

csv_path = output_path / "vibration_signal.csv"

np.savetxt(
    csv_path,
    signal,
    delimiter=",",
    fmt="%.17g"
)

# Resultados
print("=== REFERÊNCIA PYTHON ===")
print(f"Quantidade de amostras: {N}")
print(f"Frequência de amostragem: {FS} Hz")
print(f"Média (DC): {signal_mean:.10f}")
print(f"RMS: {signal_rms:.10f}")
print(f"Pico: {signal_peak:.10f}")
print(f"Fator de crista: {crest_factor:.10f}")

print(f"\nArquivo salvo em: {csv_path}")
