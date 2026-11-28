#ifndef TIME_FEATURES_HPP
#define TIME_FEATURES_HPP

#include <cstddef>

struct TimeFeatures {
    double rms;
    double peak;
    double crest_factor;
    double mean;
};

TimeFeatures calculate_time_features(
    const double* samples,
    std::size_t size
);

#endif