function expFoldersUpd = ...
  constructRuptureExperiment610A(...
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
% Move to the starting position
%%

lengthChange = expConfig.rupture.length(1);
seriesName = sequenceIdStr;
typeName = 'startingPosition';


trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit, dateId,'');

rampVelocity = expConfig.rupture.velocity(1);

duration =  lengthChange./rampVelocity;
duration  = round(duration*auroraConfig.default.analogToDigitalSampleRateHz)...
                /auroraConfig.default.analogToDigitalSampleRateHz;

expConfigRampTrial = [];
expConfigRampTrial.tetanus = expConfig.tetanus;
expConfigRampTrial.timing  = expConfig.timing;
expConfigRampTrial.positioning = expConfig.positioning;
expConfigRampTrial.muscle      = expConfig.muscle;

expConfigRampTrial.ramp.length   = expConfig.rupture.length(1);
expConfigRampTrial.ramp.duration = duration;
expConfigRampTrial.ramp.isActive = 0;
expConfigRampTrial.ramp.holdDuration = 0;

startLength = 0;

[sequenceTrialCount,jsonSequenceMetaData] ...
   = createOneWayRampTrial610A(...    
                startLength,...
                expConfig.rupture.length(1),...
                trialFileNameNoExt,...                     
                sequenceTrialCount,...                
                auroraConfig.default,...
                expConfigRampTrial,...
                expFoldersUpd,...
                flag_isASequence,...
                jsonSequenceMetaData);

%%
% Rupture
%%

lengthChange = expConfig.rupture.length(2)-expConfig.rupture.length(1);
seriesName = sequenceIdStr;
typeName = 'rupture';


trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit, dateId,'');

rampVelocity = expConfig.rupture.velocity(2);

duration =  lengthChange./rampVelocity;
duration  = round(duration*auroraConfig.default.analogToDigitalSampleRateHz)...
                /auroraConfig.default.analogToDigitalSampleRateHz;

expConfigRampTrial = [];
expConfigRampTrial.tetanus = expConfig.tetanus;
expConfigRampTrial.timing  = expConfig.timing;
expConfigRampTrial.positioning = expConfig.positioning;
expConfigRampTrial.muscle      = expConfig.muscle;

expConfigRampTrial.ramp.length   = expConfig.rupture.length(2);
expConfigRampTrial.ramp.duration = duration;
expConfigRampTrial.ramp.isActive = 1;
expConfigRampTrial.ramp.holdDuration = 10;


[sequenceTrialCount,jsonSequenceMetaData] ...
   = createOneWayRampTrial610A(...    
                expConfig.rupture.length(1),...
                expConfig.rupture.length(2),...
                trialFileNameNoExt,...                     
                sequenceTrialCount,...                
                auroraConfig.default,...
                expConfigRampTrial,...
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

