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
% Create the sequence structs
%%
flag_isASequence=1;
jsonSequenceMetaData = ...
  getJsonSequenceMetaDataStruct610A(expConfig.muscle.temperatureC);

%%
% Set up the folders
%%
sequenceIdStr ='';

assert(~isempty(sequenceId),'Error: sequenceId cannot be empty');

sequenceIdStr = num2str(sequenceId);
if(length(sequenceIdStr)<2)
  sequenceIdStr = ['0',sequenceIdStr];
end

ruptureFolderName         = [sequenceIdStr,'_',sequenceName];
expFoldersUpd=createExperimentFolders610A(ruptureFolderName,expFolders);

%%
% Start the sequence
%%
flag_printMetaDataToFile = 1;
sequenceTrialCount = 0;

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

