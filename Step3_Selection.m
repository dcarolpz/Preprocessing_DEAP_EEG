% EEG Emotion Recognition DL model validation.
% Step 3: Selecting data.
% by: Diego Caro López.
% last edited: .
%__________________________________________________________________________
%
% This MATLAB script will open the clean EEG files saved from: 
% 'Step2_ReviewICA.m' and select the adecuate channels and portions of
% data. Windows will be later created.

clear
clc 
close all
savedata = 'Yes';

%% Step 1: Load EEG data
loc = 'D:\valid\deap\eeg\EEG_clean';
files = dir([loc '\*.mat']);
savedir = 'D:\valid\deap\eeg\EEG_selection';

for i = 1:size(files,1)
    fprintf('\n===== Step 1: Loading data =====\n\n');

    sid = files(i).name(2:3);
    id = str2double(sid);
    if id > 22; geneva = 1;
    else; geneva = 0; end
    load(fullfile(loc,files(i).name))
    
    % Selecting only Aura channels
    channels = {'Fp2','F7','F8','T7','T8','P7','P3','P8'};
    chan_ids = find(ismember({EEG.chanlocs.labels},channels));
    EEG = pop_select(EEG,'channel',chan_ids, ...
        'time',[0 EEG.event(end).latency/EEG.srate]);
    
    % Reorder channels
    [~,order] = ismember(channels,{EEG.chanlocs.labels});
    EEG.chanlocs = EEG.chanlocs(order);
    EEG.data = EEG.data(order,:);
    fprintf('\n Done...\n\n');

    %% Step 2: Extract events
    fprintf('\n===== Step 2: Extract events =====\n\n');

    if geneva 
        EEG.event(cellfun(@(x) strcmp(x,'65280'),{EEG.event.type})) = [];
        [EEG.event(:).edftype] = deal(0);
        
        types = str2double({EEG.event.type});
        [EEG.event(types == 65283).edftype] = deal(3);
        [EEG.event(types == 65284).edftype] = deal(4);
        [EEG.event(types == 65285).edftype] = deal(5);
    end
    surprise.experiment_id = [2 32];
    fear.experiment_id = [31 34];
    disgust.experiment_id = [37 38];

    rates = readmatrix('participant_ratings.csv');
    id_start = 40*(id-1) + 1;
    id_end = id_start + 39;
    rates = rates(id_start:id_end,1:3);

    [surprise.trials,~] = find(rates(:,3)==surprise.experiment_id);
    [fear.trials,~] = find(rates(:,3)==fear.experiment_id);
    [disgust.trials,~] = find(rates(:,3)==disgust.experiment_id);
    trial_starts = find([EEG.event.edftype]==4);
    trial_ends = find([EEG.event.edftype]==5);
    if geneva; trial_ends(1:2) = []; end
    fprintf('\n Done...\n\n');

    %% Step 3: Select data
    fprintf('\n===== Step 3: Select data =====\n\n');
    % Select data for surprise
    surprise.start = sort([EEG.event(trial_starts(surprise.trials)).latency])/EEG.srate;
    surprise.end = sort([EEG.event(trial_ends(surprise.trials)).latency])/EEG.srate;
    surprise.data1 = pop_select(EEG,'time',[surprise.start(1) surprise.end(1)]).data;
    surprise.data2 = pop_select(EEG,'time',[surprise.start(2) surprise.end(2)]).data;

    % Select data for relief
    if ~geneva 
        relief.start = [EEG.event(2).latency EEG.event(2).latency + 60*EEG.srate]/EEG.srate;
        relief.end = [EEG.event(2).latency + 60*EEG.srate EEG.event(2).latency + 120*EEG.srate]/EEG.srate;
    else
        relief.start = [EEG.event(9).latency EEG.event(9).latency + 60*EEG.srate]/EEG.srate;
        relief.end = [EEG.event(9).latency + 60*EEG.srate EEG.event(9).latency + 120*EEG.srate]/EEG.srate;
    end
    relief.data1 = pop_select(EEG,'time',[relief.start(1) relief.end(1)]).data;
    relief.data2 = pop_select(EEG,'time',[relief.start(2) relief.end(2)]).data;

    % Select data for fear
    fear.start = sort([EEG.event(trial_starts(fear.trials)).latency])/EEG.srate;
    fear.end = sort([EEG.event(trial_ends(fear.trials)).latency])/EEG.srate;
    fear.data1 = pop_select(EEG,'time',[fear.start(1) fear.end(1)]).data;
    fear.data2 = pop_select(EEG,'time',[fear.start(2) fear.end(2)]).data;

    % Select data for disgust
    disgust.start = sort([EEG.event(trial_starts(disgust.trials)).latency])/EEG.srate;
    disgust.end = sort([EEG.event(trial_ends(disgust.trials)).latency])/EEG.srate;
    disgust.data1 = pop_select(EEG,'time',[disgust.start(1) disgust.end(1)]).data;
    disgust.data2 = pop_select(EEG,'time',[disgust.start(2) disgust.end(2)]).data;
    
    fprintf('\n Done...\n\n');

    %% Step 4: Save data
    SData.filename = id;
    SData.surprise{1,1} = surprise.data1; 
    SData.surprise{2,1} = surprise.data2;
    SData.relief{1,1} = relief.data1; 
    SData.relief{2,1} = relief.data2;
    SData.fear{1,1} = fear.data1; 
    SData.fear{2,1} = fear.data2;
    SData.disgust{1,1} = disgust.data1; 
    SData.disgust{2,1} = disgust.data2;

    if strncmpi(savedata,'Yes',1)
        fprintf('\n===== Step 4: Save Data =====\n\n');
        savename = ['\S' sid '_selection.mat'];
        save([savedir savename],'SData')
        fprintf('\n Done...\n\n');
    end
end