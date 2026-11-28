#include "time_features.hpp"

#include <cmath>
#include <stdexcept>

TimeFeatures calculate_time_features(
    const double* samples,
    std::size_t size
) {
    if (samples == nullptr || size == 0) {
        throw std::invalid_argument("Buffer invalido.");
    }

    double mean = 0.0;

    // 1. Calcular média
    for (std::size_t i = 0; i < size; ++i) {
        mean += samples[i];
    }

    mean /= static_cast<double>(size);

    // 2. Remover DC e calcular RMS e pico
    double sum_squares = 0.0;
    double peak = 0.0;

    for (std::size_t i = 0; i < size; ++i) {
        const double centered = samples[i] - mean;

        sum_squares += centered * centered;

        const double absolute_value = std::abs(centered);

        if (absolute_value > peak) {
            peak = absolute_value;
        }
    }

    // 3. RMS
    const double rms = std::sqrt(
        sum_squares / static_cast<double>(size)
    );

    // 4. Fator de crista
    const double crest_factor =
        (rms > 0.0) ? peak / rms : 0.0;

    return {
        rms,
        peak,
        crest_factor,
        mean
    };
}