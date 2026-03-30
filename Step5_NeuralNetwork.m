% EEG Emotion Recognition DL model validation.
% Step 5: Neural Network.
% by: Diego Caro López.
% last edited: .
%__________________________________________________________________________
%
% This MATLAB script will train a Neural Network using data from the DEAP
% and SEED VII EEG datasets to label eeg windows with 1 of 4 emotions:
% surprise, relief, fear & disgust. 

tic
clear 
clc
close all
folds = 10;

%% Step 1: Load data
fprintf('\n===== Step 1: Loading data =====\n\n');

deap_loc = 'D:\valid\deap\eeg\EEG_windows';
seed_loc = 'D:\valid\seed_vii\EEG_windows';

files_deap = dir([deap_loc '\*.mat']);
files_seed = dir([seed_loc '\*.mat']);

for i = 1:size(files_deap,1); load(fullfile(deap_loc,files_deap(i).name)); end
relief = relief(1:size(surprise,1));
fear = fear(1:size(surprise,1));
disgust = disgust(1:size(surprise,1));
data1 = [surprise relief fear disgust];

for i = 1:size(files_seed,1); load(fullfile(seed_loc,files_seed(i).name)); end
surprise = surprise(1:size(neutral,1));
fear = fear(1:size(neutral,1));
disgust = disgust(1:size(neutral),1);
data2 = [surprise neutral fear disgust];
data = [data1;data2];

clearvars -except data folds
fprintf('\n Done...\n\n');

%% Step 2: Prepare data for training
fprintf('\n===== Step 2: Preparing data for training =====\n\n');

n = size(data,1);
data = data(:);
labels = [ones(n,1);
          ones(n,1)*2;
          ones(n,1)*3;
          ones(n,1)*4];
labels = categorical(labels);

n = numel(data);
models = cell(1,10);
stats = cell(1,10);

fprintf('\n Done...\n\n');

%% Step 3: Define NN Architecture
fprintf('\n===== Step 3: Define NN Architecture =====\n\n');

numChannels = size(data{1},1);
numHiddenUnits = 16;
numClasses = 4;
layers = [
    sequenceInputLayer(numChannels,"MinLength",1250,'Normalization','zscore')
    convolution1dLayer(8,64,'Padding','causal')
    reluLayer
    layerNormalizationLayer
    transposedConv1dLayer(8,64,'NumChannels',64)
    reluLayer
    layerNormalizationLayer
    convolution1dLayer(8,128,'Padding','causal')
    globalAveragePooling1dLayer
    bilstmLayer(numHiddenUnits,OutputMode='last')
    dropoutLayer(0.25)
    fullyConnectedLayer(numClasses)
    softmaxLayer
    classificationLayer];

analyzeNetwork(layers)
fprintf('\n Done...\n\n');

%% Step 4: Train LSTM Neural Network
fprintf('\n===== Step 4: Train LSTM with 10-fold cross validation =====\n\n');

for i = 1:folds
    [idxTrain,idxTest,idxValid] = trainingPartitions(n,[0.8 0.1 0.1]);
    XTrain = data(idxTrain);
    TTrain = labels(idxTrain);

    XTest = data(idxTest);
    TTest = labels(idxTest);

    XValid = data(idxValid);
    TValid = labels(idxValid);

    options = trainingOptions('adam', ...
        MaxEpochs = 100, ...
        InitialLearnRate = 0.001, ...
        GradientThreshold = 1, ...
        Shuffle = 'every-epoch', ...
        Plots = 'training-progress', ...
        ValidationData = {XValid,TValid}, ...
        Verbose = false);

    [dcaro_net,info] = trainNetwork(XTrain,TTrain,layers,options);

    YTest = classify(dcaro_net,XTest);
    acc = mean(YTest==TTest);

    figure
    h = confusionchart(TTest,YTest);
    name = ['Models\ConfussionMat\Model' num2str(i) '.png'];
    saveas(h,name)

    info.TestingAccuracy = acc;
    models{i} = dcaro_net;
    stats{i} = info;
end

Data = load('handel.mat');
fprintf('\n===== Training finished =====\n\n');
sound(Data.y, Data.Fs)
fprintf('\n Done...\n\n');

%% Step 5: Save data
fprintf('\n===== Step 5: Save data =====\n\n');

savename1 = 'Models\Models';
savename2 = 'Models\Stats';
save(savename1,'models');
save(savename2,'stats');

fprintf('\n Done...\n\n');
toc
