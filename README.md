# Rascunho
Desenvolver um nó sensor IoT capaz de adquirir sinais de vibração e executar processamento digital de sinais (DSP) localmente na borda (edge computing), extraindo métricas no domínio do tempo e da frequência antes de transmitir os dados por uma rede sem fio.
edge-vibration-node/
├── README.md                  # Visão geral, arquitetura, como compilar e rodar
├── CMakeLists.txt             # Build do núcleo C++ e dos testes no PC
├── .gitignore                 # Ignora pastas build/, __pycache__, .venv, etc.
│
├── docs/
│   ├── proposta.md            # Ideia, motivação, escopo e métricas (base pro TCC)
│   └── architecture.md        # Diagrama de blocos e decisões de projeto
│
├── core/                      # C++ puro, independente de placa (roda no PC e no MCU)
│   ├── include/dsp/
│   │   ├── time_features.hpp  # Remoção de DC, RMS, pico, fator de crista
│   │   ├── windowing.hpp      # Janelas (Hann, Hamming)
│   │   └── spectral.hpp       # FFT e extração de bandas de frequência
│   └── src/
│       └── time_features.cpp
│
├── tests/                     # Testes unitários em C++ rodando no PC
│   └── test_time_features.cpp
│
├── firmware/                  # Código específico do MCU (preencher após definir hardware)
│   ├── README.md              # Notas de pinagem, sensor e protocolo escolhidos
│   ├── hal/                   # Interfaces para acelerômetro (SPI/I2C) e rádio
│   └── app/                   # Loop principal / tarefas RTOS usando a pasta core/
│
└── tools/                     # Ferramentas em Python (validação, telemetria, gráficos)
    ├── requirements.txt       # numpy, scipy, matplotlib, pyserial
    ├── generate_signal.py     # Gera sinais sintéticos de vibração + gabarito (CSV/JSON)
    ├── validate_dsp.py        # Compara saída do C++ com o cálculo de referência em Python
    └── plot_results.py        # Gera gráficos de tempo, FFT e comparativo de tráfego
