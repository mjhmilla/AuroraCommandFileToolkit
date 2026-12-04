function expFoldersUpd = ...
  constructScreeningExperiment610A(...
                        dateId,...
                        sequenceId,...
                        sequenceName,...                    
                        auroraConfig,...
                        expConfig,...
                        expFolders,...
                        projectFolders)


%%
% Create the sequence
%%
jsonSequenceMetaData = struct('sequence',[],'experiment',[]);
jsonSequenceSeriesMetaData = struct('sequence_file',[],...
  'meta_data',[],'protocols',[],'data',[]);

sequenceMetaDataFiles = struct('folder',[],'files',[]);
sequenceProtocolFiles = struct('folder',[],'files',[]);
sequenceDataFiles = struct('folder',[],'files',[],'sha256',[]);

flag_isASequence=1;
%%
% Set up the folders
%%
sequenceIdStr ='';

assert(~isempty(sequenceId),'Error: sequenceId cannot be empty');

sequenceIdStr = num2str(sequenceId);
if(length(sequenceIdStr)<2)
  sequenceIdStr = ['0',sequenceIdStr];
end

prePostFolderName         = [sequenceIdStr,'_',sequenceName];

expFoldersUpd = expFolders;

assert(contains(expFoldersUpd.sequenceMetaData,'/')==0);
assert(contains(expFoldersUpd.sequenceMetaData,'\')==0);
assert(contains(expFoldersUpd.protocolFolderName,'/')==0);
assert(contains(expFoldersUpd.protocolFolderName,'\')==0);
assert(contains(expFoldersUpd.dataFolderName,'/')==0);
assert(contains(expFoldersUpd.dataFolderName,'\')==0);
assert(contains(expFoldersUpd.timeSeriesDataFolderName,'/')==0);
assert(contains(expFoldersUpd.timeSeriesDataFolderName,'\')==0);
assert(contains(expFoldersUpd.timeSeriesImagesFolderName,'/')==0);
assert(contains(expFoldersUpd.timeSeriesImagesFolderName,'\')==0);

sequenceMetaDataFiles.folder  = ...
  [{expFoldersUpd.sequenceMetaData},{prePostFolderName}];
sequenceProtocolFiles.folder  = ...
  [{expFoldersUpd.protocolFolderName},{prePostFolderName}];
sequenceDataFiles.folder      = ...
  [{expFoldersUpd.dataFolderName},{prePostFolderName}];

prePostDataDir         = fullfile(expFoldersUpd.dataFolderName,prePostFolderName); 
prePostProtocolDir     = fullfile(expFoldersUpd.protocolFolderName,prePostFolderName); 
prePostLabelDir        = fullfile(expFoldersUpd.blockLabelsFolderName,prePostFolderName); 
prePostMetaDataDir     = fullfile(expFoldersUpd.sequenceMetaData,prePostFolderName); 
prePostTimeSeriesDataDir= fullfile(expFoldersUpd.timeSeriesDataFolderName,prePostFolderName);
prePostTimeSeriesImagesDir= fullfile(expFoldersUpd.timeSeriesImagesFolderName,prePostFolderName);

expFoldersUpd.dataFolderName         = prePostDataDir;
expFoldersUpd.protocolFolderName     = prePostProtocolDir;
expFoldersUpd.blockLabelsFolderName  = prePostLabelDir;
expFoldersUpd.sequenceMetaData       = prePostMetaDataDir;

expFoldersUpd.timeSeriesDataFolderName   = prePostTimeSeriesDataDir;
expFoldersUpd.timeSeriesImagesFolderName = prePostTimeSeriesImagesDir;


if(~exist(fullfile(expFoldersUpd.rootFolderPath,prePostDataDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,prePostDataDir));
end  
if(~exist(fullfile(expFoldersUpd.rootFolderPath,prePostProtocolDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,prePostProtocolDir));
end  
if(~exist(fullfile(expFoldersUpd.rootFolderPath,prePostLabelDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,prePostLabelDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,prePostMetaDataDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,prePostMetaDataDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,prePostTimeSeriesDataDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,prePostTimeSeriesDataDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,prePostTimeSeriesImagesDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,prePostTimeSeriesImagesDir));
end


%%
% Create the files
%%



flag_printMetaDataToFile = 1;
sequenceTrialCount = 0;

startEndLength=0;


%%
% Set up the sequency meta data structs
%%

jsonSequenceSeriesMetaData.sequence_file = [];

jsonSequenceSeriesMetaData.meta_data.files  = [];
jsonSequenceSeriesMetaData.meta_data.sha256 = [];

jsonSequenceSeriesMetaData.protocols.files  = [];
jsonSequenceSeriesMetaData.protocols.sha256 = [];

jsonSequenceSeriesMetaData.data.files       = [];
jsonSequenceSeriesMetaData.data.sha256      = [];

jsonSequenceMetaData.experiment.comment = "";
jsonSequenceMetaData.experiment.manually_measured_temperature_C  = nan;
jsonSequenceMetaData.experiment.expected_temperature_C ...
  = expConfig.muscle.temperatureC;
jsonSequenceMetaData.sequence = jsonSequenceSeriesMetaData;

%%
% Ramp Recovery sine wave
%%


flag_isASequence=1;

for idxS = 1:1:length(expConfig.recovery.amplitudeScaling)


  %
  % Ramp Recovery sine wave
  %

  %Configuration
  expConfigRecoveryTrial=[];
  expConfigRecoveryTrial                    = expConfig.recovery;
  expConfigRecoveryTrial.sineWave.amplitude = ...
                        expConfigRecoveryTrial.sineWave.amplitude ...
                        *expConfig.recovery.amplitudeScaling(idxS);
  expConfigRecoveryTrial.muscle             = expConfig.muscle;
  expConfigRecoveryTrial.positioning        = expConfig.positioning;
  expConfigRecoveryTrial.timing             = expConfig.timing;
  
  %File name
  seriesName = sequenceIdStr;
  typeName = 'rampRecovery';
  
  lengthChange =  0; %This is hard-coded into the recovery trial
    
  amplitudeStr = ...
    sprintf('%i_mm_',round(expConfigRecoveryTrial.sineWave.amplitude*100));

  trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
               auroraConfig.default.defaultLengthUnit, [amplitudeStr,dateId],'');  

  
  [sequenceTrialCount,jsonSequenceMetaData] ...
    = createRecoveryTrial610A_02(...
                startEndLength,...
                trialFileNameNoExt,...     
                sequenceTrialCount,...                                
                auroraConfig.recovery,...
                expConfigRecoveryTrial,...
                expFoldersUpd,...
                flag_isASequence,...
                jsonSequenceMetaData);  

end

%%
% Plateau
%%

seriesName = sequenceIdStr;
typeName = 'plateauSearch';

lengthChange = max(expConfig.plateau.ramp.lengths);

trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
               auroraConfig.twitch.defaultLengthUnit, dateId,''); 

expConfigPlateau.muscle       = expConfig.muscle;
expConfigPlateau.timing       = expConfig.timing;
expConfigPlateau.twitch       = expConfig.twitch;
expConfigPlateau.tetanus      = expConfig.tetanus;
expConfigPlateau.relax        = expConfig.relax;
expConfigPlateau.ramp         = expConfig.plateau.ramp;
expConfigPlateau.positioning  = expConfig.positioning;

flag_isASequence = 1;

[sequenceTrialCount,jsonSequenceMetaData] ...
      = createPlateauSearchTrial610A_02(...
            startEndLength,...
            trialFileNameNoExt,...
            sequenceTrialCount,...
            auroraConfig,...
            expConfigPlateau,...
            expFoldersUpd,...
            projectFolders,...
            flag_isASequence,...
            jsonSequenceMetaData);  

%%
% Ramp Recovery
%%


expConfigRecoveryTrial=[];
expConfigRecoveryTrial                    = expConfig.recovery;
expConfigRecoveryTrial.sineWave.amplitude = ...
                 expConfigRecoveryTrial.sineWave.amplitude*1;
expConfigRecoveryTrial.muscle             = expConfig.muscle;
expConfigRecoveryTrial.positioning        = expConfig.positioning;
expConfigRecoveryTrial.timing             = expConfig.timing;

seriesName = sequenceIdStr;
typeName = 'rampRecovery';
lengthChange =  0;
amplitudeStr = ...
  sprintf('%i_mm_',round(expConfigRecoveryTrial.sineWave.amplitude*100));
trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit,[amplitudeStr,dateId],'');  

[sequenceTrialCount,jsonSequenceMetaData] = ...
    createRecoveryTrial610A_02(...
        startEndLength,...
        trialFileNameNoExt,...    
        sequenceTrialCount,...
        auroraConfig.recovery,...
        expConfigRecoveryTrial,...
        expFoldersUpd,...
        flag_isASequence,...
        jsonSequenceMetaData);  

%%
% Isometric trial
%%

seriesName = sequenceIdStr;
typeName = 'activeIsometric';

lengthChange = expConfig.isometric.lengths(1);

assert(abs(lengthChange) < 1e-6,...
  'Error: the isometric measurement should be at 0mm');

trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit, dateId,'');


expConfigIsoTrial = [];
expConfigIsoTrial.timing      = expConfig.timing;
expConfigIsoTrial.tetanus     = expConfig.tetanus;  
expConfigIsoTrial.positioning = expConfig.positioning;
expConfigIsoTrial.muscle      = expConfig.muscle;

expConfigIsoTrial.ramp.length   = expConfig.isometric.lengths(1);
expConfigIsoTrial.ramp.duration = duration;
expConfigIsoTrial.ramp.isActive = 1;
expConfigIsoTrial.ramp.holdDuration = 0;


[sequenceTrialCount,jsonSequenceMetaData] = ...
      createActiveIsometricTrial610A_02(...
                    startEndLength,...                    
                    trialFileNameNoExt,...
                    sequenceTrialCount,...
                    auroraConfig.default,...
                    expConfigIsoTrial,...
                    expFoldersUpd,...
                    flag_isASequence,...
                    jsonSequenceMetaData);

%%
% Ramp Recovery
%%


expConfigRecoveryTrial=[];
expConfigRecoveryTrial                    = expConfig.recovery;
expConfigRecoveryTrial.sineWave.amplitude = ...
                 expConfigRecoveryTrial.sineWave.amplitude*1;
expConfigRecoveryTrial.muscle             = expConfig.muscle;
expConfigRecoveryTrial.positioning        = expConfig.positioning;
expConfigRecoveryTrial.timing             = expConfig.timing;

seriesName = sequenceIdStr;
typeName = 'rampRecovery';
lengthChange =  0;
amplitudeStr = ...
  sprintf('%i_mm_',round(expConfigRecoveryTrial.sineWave.amplitude*100));
trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit,[amplitudeStr,dateId],'');  

[sequenceTrialCount,jsonSequenceMetaData] = ...
    createRecoveryTrial610A_02(...
        startEndLength,...
        trialFileNameNoExt,...    
        sequenceTrialCount,...
        auroraConfig.recovery,...
        expConfigRecoveryTrial,...
        expFoldersUpd,...
        flag_isASequence,...
        jsonSequenceMetaData);  


%%
% Write meta data
%%


trialFileNameNoExt  = getTrialName(sequenceIdStr,[],sequenceName,[],...
                                    '', dateId,'');

fidSeqJson = fopen(fullfile(expFoldersUpd.rootFolderPath,...
                         [trialFileNameNoExt,'.seq.json']),'w');

jsonMetaDataEncoded = jsonencode(jsonSequenceMetaData);
fprintf(fidSeqJson,jsonMetaDataEncoded);
fclose(fidSeqJson);

