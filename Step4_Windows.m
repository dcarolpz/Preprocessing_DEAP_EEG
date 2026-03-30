% EEG Emotion Recognition DL model validation.
% Step 4: Windows of data
% by: Diego Caro López.
% last edited: .
%__________________________________________________________________________
%
% This MATLAB script will take the selected data from 'Step3_Selection.m'
% and create 5 second windows (DEAP dataset), to merge them with the data
% from the SEED VII dataset and re-train a Neural Network. 

clear
clc
close all
savedata = 'Yes';

%% Step 1: Load data
loc = 'D:\valid\deap\eeg\EEG_selection';
files = dir([loc '\*.mat']);
fs = 250;
window_size = 5*fs;

% Create cell structures
surprise = cell(size(files,1)*24,1);
relief = cell(size(files,1)*24,1);
fear = cell(size(files,1)*24,1);
disgust = cell(size(files,1)*24,1);

% Cell counters
n_surprise = 1;
n_relief = 1;
n_fear = 1;
n_disgust = 1;

for i = 1:size(files,1)
    fprintf('\n===== Step 1: Loading data =====\n\n');
    load(fullfile(loc,files(i).name))
    fprintf('\n Done...\n\n');

    %% Step 2: Create windows
    fprintf('\n===== Step 2: Create windows =====\n\n');
    
    % Select data for surprise
    for j = 1:2*floor(size(SData.surprise{1},2)/(window_size))
        if j < 13
            trial = 1;
            data_start = (j-1)*window_size + 1;
            data_end = data_start + window_size - 1;
        else
            trial = 2;
            data_start = (j-13)*window_size + 1;
            data_end = data_start + window_size - 1;
        end
        try surprise{n_surprise} = SData.surprise{trial}(:,data_start:data_end);
        catch; continue; 
        end
        n_surprise = n_surprise + 1;
    end

    % Select data for relief
    for j = 1:2*floor(size(SData.relief{1},2)/(window_size))
        if j < 13
            trial = 1;
            data_start = (j-1)*window_size + 1;
            data_end = data_start + window_size - 1;
        else
            trial = 2;
            data_start = (j-13)*window_size + 1;
            data_end = data_start + window_size - 1;
        end
        try relief{n_relief} = SData.relief{trial}(:,data_start:data_end);
        catch; continue;
        end
        n_relief = n_relief + 1;
    end

    % Select data for fear
    for j = 1:2*floor(size(SData.fear{1},2)/(window_size))
        if j < 13
            trial = 1;
            data_start = (j-1)*window_size + 1;
            data_end = data_start + window_size - 1;
        else
            trial = 2;
            data_start = (j-13)*window_size + 1;
            data_end = data_start + window_size - 1;
        end
        try fear{n_fear} = SData.fear{trial}(:,data_start:data_end);
        catch; continue;
        end
        n_fear = n_fear + 1;
    end

    % Select data for fear
    for j = 1:2*floor(size(SData.disgust{1},2)/(window_size))
        if j < 13
            trial = 1;
            data_start = (j-1)*window_size + 1;
            data_end = data_start + window_size - 1;
        else
            trial = 2;
            data_start = (j-13)*window_size + 1;
            data_end = data_start + window_size - 1;
        end
        try disgust{n_disgust} = SData.disgust{trial}(:,data_start:data_end);
        catch; continue;
        end
        n_disgust = n_disgust + 1;
    end

    fprintf('\n Done...\n\n');
end

%% Step 4: Save data
if strcmpi(savedata,'Yes')
    fprintf('\n===== Step 4: Save Data =====\n\n');

    surprise(cellfun(@isempty, surprise)) = [];
    relief(cellfun(@isempty, relief)) = [];
    fear(cellfun(@isempty, fear)) = [];
    disgust(cellfun(@isempty, disgust)) = [];

    savedir = 'D:\valid\deap\eeg\EEG_windows';
    save([savedir '\surprise.mat'], 'surprise')
    save([savedir '\relief.mat'], 'relief')
    save([savedir '\fear.mat'], 'fear')
    save([savedir '\disgust.mat'], 'disgust')

    fprintf('\n Done...\n\n');
end
