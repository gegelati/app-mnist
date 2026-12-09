#ifndef MNIST_H
#define MNIST_H

#include <gegelati.h>

/**
 * \brief Build the MNIST classification problem: 28x28 images (double) labelled by their digit (size_t in [0, 9]).
 *
 * The training set is used for the training, the test set for the validation.
 *
 * \param[in] seed seed of the problem.
 * \param[in] nbTrainingSamples number of training images used, the first ones, 0 for all of them.
 * \param[in] nbTestSamples number of test images used, the first ones, 0 for all of them.
 */
std::shared_ptr<Evaluation::PredictionProblem> buildMnistProblem(uint64_t seed = 0, size_t nbTrainingSamples = 0, size_t nbTestSamples = 0);

#endif // MNIST_H
