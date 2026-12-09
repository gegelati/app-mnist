#include "mnist.h"
#include "mnist_reader/mnist_reader.hpp"

namespace {

    std::shared_ptr<Evaluation::DataSet> makeDataSet(const std::vector<std::vector<double>>& images, const std::vector<uint8_t>& labels)
    {
        const std::vector<Dimensions::Requirement> inputReq = {Dimensions::Requirement(Data::DataType::type<double>({28, 28}))};
        const Dimensions::Requirement outputReq(Data::DataType::type<size_t>(), Constraints::NumericRange<size_t>::between(0, 9));
        auto dataSet = std::make_shared<Evaluation::DataSet>(inputReq, outputReq);
        for (size_t idx = 0; idx < images.size(); idx++) {
            std::vector<Data::DataValue> inputs;
            inputs.push_back(Data::DataValue::array2d<std::vector<double>>(images.at(idx), 28, 28));
            dataSet->addData(std::move(inputs), Data::DataValue::scalar<size_t>(labels.at(idx)));
        }
        return dataSet;
    }

    std::shared_ptr<Evaluation::DataSet> loadTrainingSet(size_t nbSamples)
    {
        auto images = mnist::read_training_images<std::vector, std::vector<double>>(
            MNIST_DATA_LOCATION, nbSamples, [] { return std::vector<double>(28 * 28); });
        auto labels = mnist::read_training_labels<std::vector, uint8_t>(MNIST_DATA_LOCATION, nbSamples);
        if (images.empty()) {
            throw std::runtime_error("No MNIST image found in " MNIST_DATA_LOCATION ".");
        }
        return makeDataSet(images, labels);
    }

    std::shared_ptr<Evaluation::DataSet> loadTestSet(size_t nbSamples)
    {
        auto images = mnist::read_test_images<std::vector, std::vector<double>>(
            MNIST_DATA_LOCATION, nbSamples, [] { return std::vector<double>(28 * 28); });
        auto labels = mnist::read_test_labels<std::vector, uint8_t>(MNIST_DATA_LOCATION, nbSamples);
        return makeDataSet(images, labels);
    }

} // namespace

std::shared_ptr<Evaluation::PredictionProblem> buildMnistProblem(uint64_t seed, size_t nbTrainingSamples, size_t nbTestSamples)
{
    return std::make_shared<Evaluation::PredictionProblem>(
        loadTrainingSet(nbTrainingSamples), loadTestSet(nbTestSamples), nullptr, seed, "MNIST");
}
