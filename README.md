# Edge Vibration Node

Nó sensor IoT com processamento digital de sinais (DSP) na borda (*edge computing*) para monitoramento de vibrações.

Projeto desenvolvido como Trabalho de Conclusão de Curso (TCC) em Engenharia Elétrica (UFCG), com foco em eletrônica, sistemas embarcados, automação e processamento de sinais.

## Motivação

Transmitir continuamente sinais brutos de vibração em redes IoT consome banda excessiva e reduz a autonomia energética do nó sensor. Executar o processamento localmente no microcontrolador permite extrair indicadores relevantes no domínio do tempo e da frequência antes da transmissão, reduzindo drasticamente o volume de dados trafegados.

## Objetivos e Escopo

- **Núcleo de DSP embarcado (C++):** pipeline determinístico, sem alocação dinâmica de memória, para remoção de nível DC, janelamento, cálculo de RMS, valor de pico, fator de crista e espectro (FFT).
- **Firmware do nó IoT:** aquisição de dados via acelerômetro MEMS (SPI/I2C) e transmissão sem fio das métricas processadas.
- **Validação e análise (Python):** geração de sinais sintéticos, validação numérica do núcleo C++ contra referência matemática (*golden reference*) e geração de gráficos.
- **Avaliação experimental:** comparação quantitativa entre transmissão de dados brutos e processamento na borda (volume de bytes transmitidos, tempo de execução e uso de memória).

## Estrutura do Repositório

```text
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
├── firmware/                  # Código específico do MCU (definir após escolha do hardware)
│   ├── README.md              # Notas de pinagem, sensor e protocolo escolhidos
│   ├── hal/                   # Interfaces para acelerômetro (SPI/I2C) e rádio
│   └── app/                   # Loop principal / tarefas RTOS usando a pasta core/
│
└── tools/                     # Ferramentas em Python (validação, telemetria, gráficos)
    ├── requirements.txt       # numpy, scipy, matplotlib, pyserial
    ├── generate_signal.py     # Gera sinais sintéticos de vibração + gabarito (CSV/JSON)
    ├── validate_dsp.py        # Compara saída do C++ com o cálculo de referência em Python
    └── plot_results.py        # Gera gráficos de tempo, FFT e comparativo de tráfego
```

## Tecnologias Previstas

- **Firmware e DSP:** C++17 (Embedded C++), CMake
- **Simulação e Testes:** Python (NumPy, SciPy, Matplotlib)
- **Versionamento:** Git / GitHub

## Status do Projeto

- [x] Estrutura inicial do repositório e documentação base
- [ ] Geração de sinais sintéticos e gabarito matemático em Python
- [ ] Implementação do módulo de métricas temporais em C++ (`core/`)
- [ ] Testes unitários e validação cruzada C++ vs. Python
- [ ] Implementação de janelamento e FFT embarcada
- [ ] Definição do hardware (MCU, acelerômetro MEMS e protocolo sem fio) e integração do `firmware/`
- [ ] Coleta experimental e análise comparativa de desempenho

## Autor

**Lucas Martins Bezerra**  
Graduação em Engenharia Elétrica — Universidade Federal de Campina Grande (UFCG)
