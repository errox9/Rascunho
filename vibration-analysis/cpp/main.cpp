#include "time_features.hpp"

#include <fstream>
#include <iostream>
#include <vector>
#include <iomanip>
#include <stdexcept>

int main() {

    const std::string filename = "data/vibration_signal.csv";

    std::ifstream file(filename);

    if (!file.is_open()) {
        std::cerr << "Erro ao abrir arquivo: "
                  << filename << std::endl;
        return 1;
    }

    std::vector<double> samples;
    double value;

    // Leitura das amostras
    while (file >> value) {
        samples.push_back(value);

        if (file.peek() == ',') {
            file.ignore();
        }
    }

    file.close();

    if (samples.empty()) {
        std::cerr << "Nenhuma amostra encontrada." << std::endl;
        return 1;
    }

    try {

        const TimeFeatures features =
            calculate_time_features(
                samples.data(),
                samples.size()
            );

        std::cout << std::fixed << std::setprecision(10);

        std::cout << "=== RESULTADOS C++ ===\n";

        std::cout << "Amostras: "
                  << samples.size() << '\n';

        std::cout << "Media (DC): "
                  << features.mean << '\n';

        std::cout << "RMS: "
                  << features.rms << '\n';

        std::cout << "Pico: "
                  << features.peak << '\n';

        std::cout << "Fator de crista: "
                  << features.crest_factor << '\n';

    }
    catch (const std::exception& e) {
        std::cerr << "Erro: " << e.what() << '\n';
        return 1;
    }

    return 0;
}