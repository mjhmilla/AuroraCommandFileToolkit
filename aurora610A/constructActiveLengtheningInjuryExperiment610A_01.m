function expFoldersUpd = ...
  constructActiveLengtheningInjuryExperiment610A_01(...
                        dateId,...
                        sequenceId,...
                        sequenceName,...
                        auroraConfig,...
                        expConfig,...
                        expFolders,...
                        projectFolders)

startEndLength=0;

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

rampFolderName         = [sequenceIdStr,'_',sequenceName];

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
  [{expFoldersUpd.sequenceMetaData},{rampFolderName}];
sequenceProtocolFiles.folder  = ...
  [{expFoldersUpd.protocolFolderName},{rampFolderName}];
sequenceDataFiles.folder      = ...
  [{expFoldersUpd.dataFolderName},{rampFolderName}];

rampDataDir         = fullfile(expFoldersUpd.dataFolderName,rampFolderName); 
rampProtocolDir     = fullfile(expFoldersUpd.protocolFolderName,rampFolderName); 
rampLabelDir        = fullfile(expFoldersUpd.blockLabelsFolderName,rampFolderName); 
rampMetaDataDir     = fullfile(expFoldersUpd.sequenceMetaData,rampFolderName); 
prePostTimeSeriesDataDir= fullfile(expFoldersUpd.timeSeriesDataFolderName,rampFolderName);
prePostTimeSeriesImagesDir= fullfile(expFoldersUpd.timeSeriesImagesFolderName,rampFolderName);


expFoldersUpd.dataFolderName         = rampDataDir;
expFoldersUpd.protocolFolderName     = rampProtocolDir;
expFoldersUpd.blockLabelsFolderName  = rampLabelDir;
expFoldersUpd.sequenceMetaData       = rampMetaDataDir;
expFoldersUpd.timeSeriesDataFolderName   = prePostTimeSeriesDataDir;
expFoldersUpd.timeSeriesImagesFolderName = prePostTimeSeriesImagesDir;

if(~exist(fullfile(expFoldersUpd.rootFolderPath,rampDataDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,rampDataDir));
end  
if(~exist(fullfile(expFoldersUpd.rootFolderPath,rampProtocolDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,rampProtocolDir));
end  
if(~exist(fullfile(expFoldersUpd.rootFolderPath,rampLabelDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,rampLabelDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,rampMetaDataDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,rampMetaDataDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,prePostTimeSeriesDataDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,prePostTimeSeriesDataDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,prePostTimeSeriesImagesDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,prePostTimeSeriesImagesDir));
end


expConfigRecoveryTrial=[];
expConfigRecoveryTrial=expConfig.recovery;
expConfigRecoveryTrial.muscle=expConfig.muscle;
expConfigRecoveryTrial.positioning=expConfig.positioning;
expConfigRecoveryTrial.timing=expConfig.timing;


%%
% Set up the sequenc meta data structs
%%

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
% Create the files
%%
sequenceTrialCount = 0;

for idxTrial = 1:1:length(expConfig.ramp.length)

  for idxTrialType=1:1:4
  
    
    
    switch idxTrialType
      case 1
        seriesName = sequenceIdStr;
        typeName = 'probe';
        
        lengthChange = expConfig.probe.passiveLength;        
        trialFileNameNoExt  = ...
          getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
                       auroraConfig.default.defaultLengthUnit, dateId,'');
      case 2
        seriesName = sequenceIdStr;
        typeName = 'sineWave';
        
        trialFileNameNoExt  = ...
          getTrialName(seriesName,sequenceTrialCount,typeName,0,...
                       auroraConfig.recovery.defaultLengthUnit, dateId,'');         
      case 3
  
        seriesName = sequenceIdStr;
        if(expConfig.ramp.isActive(idxTrial)==1)
          typeName = 'activeRamp';
        else
          typeName = 'passiveRamp';          
        end
        
        lengthChange = expConfig.ramp.length(idxTrial);        
        trialFileNameNoExt  = ...
          getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
                       auroraConfig.default.defaultLengthUnit, dateId,'');
      case 4
      
        seriesName = sequenceIdStr;
        typeName = 'sineWave';
        
        trialFileNameNoExt  = ...
          getTrialName(seriesName,sequenceTrialCount,typeName,0,...
                       auroraConfig.recovery.defaultLengthUnit, dateId,'');      
      otherwise
        assert(0,'Error: this loop is only configured for 2 files')
    end
  
    
    %
    % Meta data 
    %
    
    
    switch idxTrialType
      case 1
        %
        % Probe trial
        %
        [sequenceTrialCount,jsonSequenceMetaData] ...
          = createActivePassiveProbeTrial610A_02(...
                                  startEndLength,...
                                  trialFileNameNoExt,...   
                                  sequenceTrialCount,...
                                  auroraConfig.default,...
                                  expConfig,...
                                  expFoldersUpd,...
                                  flag_isASequence,...
                                  jsonSequenceMetaData);     
      case 2
  
        %
        % Recovery sine wave
        %
 
        [sequenceTrialCount,...
         jsonSequenceMetaData] ...
          = createRecoveryTrial610A_02(...
                            startEndLength,...
                            trialFileNameNoExt,...
                            sequenceTrialCount,...
                            auroraConfig.recovery,...
                            expConfigRecoveryTrial,...
                            expFoldersUpd,...
                            flag_isASequence,...
                            jsonSequenceMetaData);  

      case 3

        expConfigTrial = expConfig;
        expConfigTrial.ramp.length   = expConfig.ramp.length(idxTrial);
        expConfigTrial.ramp.duration = expConfig.ramp.duration(idxTrial);
        expConfigTrial.ramp.isActive = expConfig.ramp.isActive(idxTrial);
        expConfigTrial.ramp.holdDuration = 0;

        [sequenceTrialCount,...
         jsonSequenceMetaData] ...
          = createStretchShortenTrial610A_02(... 
                            startEndLength,...
                            trialFileNameNoExt,...  
                            sequenceTrialCount,...   
                            auroraConfig.default,...
                            expConfigTrial,...
                            expFoldersUpd,...
                            flag_isASequence,...
                            jsonSequenceMetaData);    
      case 4
  
        %
        % Recovery sine wave
        %
 
        [sequenceTrialCount,...
         jsonSequenceMetaData] ...
          = createRecoveryTrial610A_02(...
                            startEndLength,...
                            trialFileNameNoExt,...
                            sequenceTrialCount,...
                            auroraConfig.recovery,...
                            expConfigRecoveryTrial,...
                            expFoldersUpd,...
                            flag_isASequence,...
                            jsonSequenceMetaData);  
 

      otherwise
        assert(0,'Error: this file is only configured for 2 files');
    end  

  end
end

%
% One final probe trial
%

seriesName = sequenceIdStr;
typeName = 'probe';

lengthChange = expConfig.probe.passiveLength;        
trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
               auroraConfig.default.defaultLengthUnit, dateId,'');

[sequenceTrialCount,jsonSequenceMetaData] ...
  = createActivePassiveProbeTrial610A_02(...
                          startEndLength,...
                          trialFileNameNoExt,...   
                          sequenceTrialCount,...
                          auroraConfig.default,...
                          expConfig,...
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

