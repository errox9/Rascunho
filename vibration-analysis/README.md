# Vibration Analysis — Núcleo de DSP na Borda

Protótipo de processamento digital de sinais (DSP) em **C++17** com validação numérica em **Python** para monitoramento de vibrações em sistemas embarcados e IoT (*edge computing*).

Projeto desenvolvido como base inicial do Trabalho de Conclusão de Curso (TCC) em Engenharia Elétrica (UFCG), com foco em eletrônica, sistemas embarcados, automação e processamento de sinais.

## Escopo Realizado

Nesta primeira etapa, foi estruturado e validado o pipeline completo de extração de métricas no domínio do tempo (geração de sinal de referência em Python → processamento em C++ → validação numérica cruzada):

- **Gerador de sinal sintético (`python/generate_signal.py`):** sintetiza um sinal de vibração determinístico (`seed = 42`) com taxa de amostragem de `5000 Hz` durante `1,0 s` (`5000` amostras), composto por:
  - Fundamental em `60 Hz` (amplitude `1,0`)
  - 3º harmônico em `180 Hz` (amplitude `0,2`)
  - Nível DC (`offset`) de `0,15`
  - Ruído gaussiano com desvio-padrão `0,05`
  - Exportação em alta precisão (`%.17g`) para `data/vibration_signal.csv` e impressão do gabarito matemático.
- **Núcleo de DSP em C++17 (`cpp/include/time_features.hpp` e `cpp/src/time_features.cpp`):** implementa a `struct TimeFeatures` e a função `calculate_time_features()` sem alocação dinâmica de memória no algoritmo, executando:
  1. Cálculo da média (componente DC).
  2. Remoção do nível DC de cada amostra.
  3. Cálculo do valor **RMS** e do **pico absoluto** sobre o sinal centralizado.
  4. Cálculo do **fator de crista** (`pico / RMS`), com proteção contra divisão por zero.
- **Aplicação CLI e Build (`cpp/main.cpp` e `CMakeLists.txt`):** lê o CSV gerado em `data/vibration_signal.csv`, invoca o núcleo DSP e exibe os resultados formatados com 10 casas decimais, utilizando CMake (versão mínima `3.16`) e padrão `C++17`.
- **Automação de execução e ambiente (`run.bat`):** script para Windows que verifica e instala automaticamente dependências ausentes (`Python`, `CMake` e `MinGW` via `winget`, além de `NumPy` via `pip`), mapeia temporariamente o diretório do projeto para uma unidade virtual (evitando falhas do `mingw32-make` com caminhos contendo acentos ou espaços), executa o gerador em Python, compila o projeto com CMake e roda o binário C++.
- **Script de limpeza de ambiente de testes (`desinstalar.bat`):** utilitário opcional para reverter instalações realizadas em máquinas limpas durante testes de reprodutibilidade.

## Estrutura do Repositório

```text
vibration-analysis/
├── CMakeLists.txt               # Configuração de build CMake (C++17)
├── README.md                    # Documentação do projeto
├── .gitignore                   # Ignora build/, CSVs gerados, binários e caches
├── run.bat                      # Execução automatizada no Windows (ambiente + Python + Build + C++)
├── desinstalar.bat              # Limpeza completa do ambiente de teste (usar com cautela)
├── cpp/
│   ├── main.cpp                 # Leitura do CSV e exibição das métricas calculadas
│   ├── include/
│   │   └── time_features.hpp    # Interface do módulo de métricas temporais
│   └── src/
│       └── time_features.cpp    # Implementação do cálculo de DC, RMS, pico e fator de crista
├── python/
│   └── generate_signal.py       # Geração do sinal sintético e cálculo de referência (NumPy)
└── data/                        # Criada em tempo de execução para armazenar o CSV
```

## Validação Numérica (Python vs. C++)

Ambiente validado no Windows com **GCC 16.2.0 (MinGW / WinLibs)**, **CMake** e **Python (NumPy)**. Os resultados do núcleo C++ coincidiram com a referência em Python em todas as 10 casas decimais exibidas:

| Métrica | Referência Python | Resultado C++ | Erro Absoluto |
|---|---|---|---|
| **Amostras** | `5000` | `5000` | `0` |
| **Média (DC)** | `0.1502800965` | `0.1502800965` | `0.0000000000` |
| **RMS** | `0.7218347641` | `0.7218347641` | `0.0000000000` |
| **Pico** | `1.0182291661` | `1.0182291661` | `0.0000000000` |
| **Fator de crista** | `1.4106125346` | `1.4106125346` | `0.0000000000` |

## Pré-requisitos

- **Python 3** com `numpy`
- **CMake** (>= 3.16)
- **Compilador C++17** (ex.: MinGW / GCC via WinLibs no Windows, GCC ou Clang no Linux)

*(No Windows, o `run.bat` instala essas dependências automaticamente via `winget` e `pip` caso ainda não estejam presentes no sistema.)*

## Como Executar

### Opção 1 — Automática no Windows

Dê um duplo clique no arquivo `run.bat` dentro da pasta `vibration-analysis` (ou execute `.\run.bat` no terminal). Ele verifica se `Python`, `CMake`, `MinGW` e `NumPy` estão disponíveis — instalando o que estiver faltando —, compila o núcleo em C++ e exibe os resultados. Caso alguma ferramenta de sistema seja instalada pela primeira vez, basta fechar o terminal e executar o `run.bat` novamente para que o Windows atualize a variável `PATH`.

> [!WARNING]
> **Atenção ao arquivo `desinstalar.bat`:** Este script foi criado exclusivamente para limpar computadores usados em testes pontuais (máquinas virtuais ou PCs sem ambiente de desenvolvimento prévio). Ao executá-lo, ele **desinstala globalmente** do Windows o `NumPy`, o compilador `MinGW`, o `CMake` e o `Python 3.13` via `winget`, além de apagar as pastas `build/` e `data/`. **Não execute o `desinstalar.bat` em um computador pessoal ou de trabalho** onde você já utilize Python, CMake ou MinGW em outros projetos.

### Opção 2 — Manual via Terminal (PowerShell)

A partir da raiz da pasta `vibration-analysis`:

```powershell
# 1. Gerar o sinal sintético e exibir a referência em Python
python python\generate_signal.py

# 2. Configurar e compilar o núcleo C++ (MinGW)
cmake -S . -B build -G "MinGW Makefiles"
cmake --build build

# 3. Executar a análise em C++ (sempre a partir da raiz de vibration-analysis)
.\build\vibration_analysis.exe
```

*(No Linux/macOS, remova `-G "MinGW Makefiles"` e execute `./build/vibration_analysis`.)*

## Roadmap

- [x] Estruturação do repositório e build com CMake (C++17)
- [x] Geração de sinal sintético reproduzível e gabarito em Python
- [x] Implementação do núcleo de métricas no domínio do tempo em C++ (DC, RMS, pico e fator de crista)
- [x] Validação numérica cruzada (precisão de 10 casas decimais entre Python e C++)
- [ ] Adaptação do núcleo C++ para microcontrolador (remoção de exceções e suporte a `float` 32 bits)
- [ ] Análise no domínio da frequência (janelamento de Hann e FFT embarcada)
- [ ] Testes unitários automatizados com múltiplos cenários de sinal
- [ ] Integração com hardware (MCU, acelerômetro MEMS via SPI/I2C e comunicação sem fio)

## Autor

**Lucas Martins Bezerra**  
Graduação em Engenharia Elétrica — Universidade Federal de Campina Grande (UFCG)
