function trialId = constructForceFrequencyExperiment610A(...
                      startEndLength,...
                      dateId,...
                      trialId,...
                      sequenceId,...
                      auroraConfig,...
                      expConfig,...   
                      expFolders,...
                      projectFolders,...
                      flag_isASequence)

success = 0;
fprintf('\ncreateForceFrequencyTrials610A');

%%
% Create the sequence
%%
jsonSequenceMetaData = getJsonSequenceMetaDataStruct610A(...
                          expConfig.muscle.temperatureC);

%%
% Set up the folders
%%
sequenceIdStr ='';

assert(~isempty(sequenceId),'Error: sequenceId cannot be empty');

sequenceIdStr = num2str(sequenceId);
if(length(sequenceIdStr)<2)
  sequenceIdStr = ['0',sequenceIdStr];
end

ffrFolderName         = [sequenceIdStr,'_ffr'];

assert(contains(expFolders.sequenceMetaData,'/')==0);
assert(contains(expFolders.sequenceMetaData,'\')==0);
assert(contains(expFolders.protocolFolderName,'/')==0);
assert(contains(expFolders.protocolFolderName,'\')==0);
assert(contains(expFolders.dataFolderName,'/')==0);
assert(contains(expFolders.dataFolderName,'\')==0);

sequenceMetaDataFiles.folder  = ...
  [{expFolders.sequenceMetaData},{ffrFolderName}];
sequenceProtocolFiles.folder  = ...
  [{expFolders.protocolFolderName},{ffrFolderName}];
sequenceDataFiles.folder      = ...
  [{expFolders.dataFolderName},{ffrFolderName}];

ffrDataDir         = fullfile(expFolders.dataFolderName,ffrFolderName); 
ffrProtocolDir     = fullfile(expFolders.protocolFolderName,ffrFolderName); 
ffrLabelDir        = fullfile(expFolders.blockLabelsFolderName,ffrFolderName); 
ffrMetaDataDir     = fullfile(expFolders.sequenceMetaData,ffrFolderName); 

expFolders.dataFolderName         = ffrDataDir;
expFolders.protocolFolderName     = ffrProtocolDir;
expFolders.blockLabelsFolderName  = ffrLabelDir;
expFolders.sequenceMetaData       = ffrMetaDataDir;

if(~exist(fullfile(expFolders.rootFolderPath,ffrDataDir),'dir'))
  mkdir(fullfile(expFolders.rootFolderPath,ffrDataDir));
end  
if(~exist(fullfile(expFolders.rootFolderPath,ffrProtocolDir),'dir'))
  mkdir(fullfile(expFolders.rootFolderPath,ffrProtocolDir));
end  
if(~exist(fullfile(expFolders.rootFolderPath,ffrLabelDir),'dir'))
  mkdir(fullfile(expFolders.rootFolderPath,ffrLabelDir));
end
if(~exist(fullfile(expFolders.rootFolderPath,ffrMetaDataDir),'dir'))
  mkdir(fullfile(expFolders.rootFolderPath,ffrMetaDataDir));
end




mdFieldNames = getMetaDataFieldNames610A(auroraConfig.default);

timeFieldName      = mdFieldNames.time;
cyclesFieldName    = mdFieldNames.cycles;
frequencyFieldName = mdFieldNames.frequency;
amplitudeFieldName = mdFieldNames.amplitude; 
lengthFieldName    = mdFieldNames.length;

initialDelayFieldName   = mdFieldNames.initialDelay;
pulseWidthFieldName     = mdFieldNames.pulseWidth;
pulseFrequencyFieldName = mdFieldNames.pulseFrequency;
durationFieldName       = mdFieldNames.duration;


 






%idxSeg = 0;
%idxP=0;
idxSequenceFile = 0;

flag_printMetaDataToFile = 1;
for idxS = 1:1:length(expConfig.tetanus.pulseFrequency)




  for idxTrialType = 1:1:2

    idxSequenceFile=idxSequenceFile + 1; 
    trialId=trialId+1;
    %%
    % Create the file name
    %%
    typeStr = '';
    switch idxTrialType
      case 1 
        pulseFreqStr = sprintf('%1.0fHz',expConfig.tetanus.pulseFrequency(idxS));
        pulseWidthStr = sprintf('%1.0ms',expConfig.tetanus.pulseWidth);
        typeStr = ['ffr_',pulseFreqStr,'_',pulseWidthStr];
        auroraConfigLocal = auroraConfig.default;
 

      case 2
        typeStr = 'sineWave';  
        auroraConfigLocal = auroraConfig.recovery;   

      otherwise
        assert(0,'Error: Unrecognized trial type');
    end


    seriesName = sequenceIdStr;

    operatingLength = 0;

    trialFileNameNoExt  = ...
      getTrialName(seriesName,idxSequenceFile,typeStr,operatingLength,...
                    auroraConfigLocal.defaultLengthUnit, dateId,'');

    %%
    % Set up the files and metadata structures
    %%
    if(flag_isASequence==1)
      jsonSequenceMetaData = appendFilesToSequenceMetaData610A(...
                                trialFileNameNoExt,jsonSequenceMetaData);
    end

    fid = fopen(fullfile(expFolders.rootFolderPath,...
                         expFolders.protocolFolderName,...
                         [trialFileNameNoExt,'.dpf']),'w');

    trialBlockLabelFilePath = fullfile(expFolders.rootFolderPath,...
                                      expFolders.blockLabelsFolderName,...
                                      [trialFileNameNoExt,'.csv']);

    programMetaData = ...
      getEmptyProgramMetaDataStruct610A_01(startEndLength,...
                                  trialBlockLabelFilePath);
    programMetaData = ...
      writePreamble610A(fid,auroraConfigLocal,programMetaData);

    jsonMetaData = struct('segments',[],'experiment',[]);
% 
%     jsonMetaData.data.file = {expFolders.dataFolderName, ...
%                               [trialFileNameNoExt,'.ddf']};
%     jsonMetaData.data.sha256 = "";
% 
%     jsonMetaData.protocol.file = {expFolders.protocolFolderName, ...
%                                   [trialFileNameNoExt,'.dpf']};
%     jsonMetaData.protocol.sha256 = "";




    segmentMetaDataArray = [];

    

    switch idxTrialType

      %
      % Tetanus
      %
      case 1
        stimulusTetanusOptions = ...
          getCommandFunctionOptions610A('Stimulus-Tetanus','Stimulator',auroraConfigLocal);
        stimulusTetanusOptions(1).value=expConfig.tetanus.initialDelay;
        stimulusTetanusOptions(2).value=expConfig.tetanus.pulseFrequency(idxS);
        stimulusTetanusOptions(3).value=expConfig.tetanus.pulseWidth;
        stimulusTetanusOptions(4).value=expConfig.tetanus.duration;

        startTime = programMetaData.nextStartTime ...
                      + stimulusTetanusOptions(1).value ...
                      + expConfig.waitTime;
        
        endTime = startTime ...
                  + stimulusTetanusOptions(4).value;


        %Tetanus structure

        %Write the tetanus
        isActive=1;
        [programMetaData, fcnMetaDataUpd] ...
          = writeControlFunction610A_01(...
                            fid,...
                            expConfig.waitTime,...
                            'Stimulus-Tetanus',...
                            stimulusTetanusOptions,...
                            auroraConfigLocal,...                
                            programMetaData,...
                            flag_printMetaDataToFile); 
        segmentMetaDataArray=[segmentMetaDataArray,fcnMetaDataUpd];

%         programMetaData = writeControlFunction610A(...
%                             fid,...
%                             0,...
%                             'Stimulus-Tetanus',...
%                             stimulusTetanusOptions,...
%                             auroraConfigLocal,...                
%                             programMetaData,...
%                             flag_printMetaDataToFile); 

        endTimeError = endTime - programMetaData.controlFunction.endTime;
        assert(abs(endTimeError)<1e-3,...
            'Error: end time differs from the meta data');        

        disableOptions = ...
          getCommandFunctionOptions610A('Stop','',auroraConfig.default);
        
        stopWaitTime=expConfig.timing.stopWaitTime;
        stopWaitTime = max(stopWaitTime,expConfig.positioning.recoveryWaitTime);
        
        [programMetaData, fcnMetaData] ...
            = writeControlFunction610A_01(...
                    fid,...
                    stopWaitTime,...
                    'Stop',...
                    disableOptions,...              
                    auroraConfig.default,...
                    programMetaData,...
                    flag_printMetaDataToFile);
        
        segmentMetaDataArray=[segmentMetaDataArray,fcnMetaData];        
%         programMetaData = ...
%           writeClosingBlock610A(...
%               fid,...
%               expConfig.timing.stopWaitTime,...
%               auroraConfigLocal,...
%               programMetaData,...
%               flag_printMetaDataToFile);        
      %
      % Sine wave
      %
      case 2 

        lengthSineOptions = getCommandFunctionOptions610A(...
                              'Sine Wave','Length Out',auroraConfigLocal);
        lengthSineOptions(1).value = expConfig.recovery.sineWave.frequency;
        lengthSineOptions(2).value = expConfig.recovery.sineWave.amplitude;
        lengthSineOptions(3).value = expConfig.recovery.sineWave.cycles;

        sineTime = (expConfig.recovery.sineWave.cycles ...
                   /expConfig.recovery.sineWave.frequency);

        startTime = programMetaData.nextStartTime ...
                    +expConfig.timing.waitTime;
        
        endTime = startTime + sineTime;

        %Write the wave
        [programMetaData, fcnMetaData ]= writeControlFunction610A_01(...
                            fid,...
                            expConfig.timing.waitTime,...
                            'Sine Wave',...
                            lengthSineOptions,...
                            auroraConfigLocal,...                
                            programMetaData,...
                            flag_printMetaDataToFile); 
        segmentMetaDataArray=[segmentMetaDataArray,fcnMetaData];  

        endTimeError = endTime - programMetaData.controlFunction.endTime;
        assert(abs(endTimeError)<1e-3,...
            'Error: end time differs from the meta data');
        

        programMetaData = ...
          writeClosingBlock610A(...
              fid,...
              expConfig.recovery.sineWave.waitTime,...
              auroraConfigLocal,...
              programMetaData,...
              flag_printMetaDataToFile);        
      otherwise assert(0,'Error: Unrecognized trial type');
    end



    success = 1;
    assert(programMetaData.lineCount ...
            < auroraConfig.default.maximumNumberOfCommands,...
        'Error: maximumNumberOfCommandsExceeded');

    trialTitleStr = '';
    tags = {''};
    switch idxTrialType
      case 1 
        trialTitleStr = ...
          sprintf('Force-frequency-relationship %1.1fHz', ...
                  expConfig.tetanus.pulseFrequency(idxS));
          tags = {'force-frequency-relationship'};
      case 2
        trialTitleStr = ...
          sprintf("Passive Sine Wave: %1.1fHz %1.1fmm %1.1f cycles",...
                           expConfig.recovery.sineWave.frequency,...
                           expConfig.recovery.sineWave.amplitude,...
                           expConfig.recovery.sineWave.cycles);
        tags = {'recovery'};          
      otherwise
        assert(0,'Error: Unrecognized trial type');
    end

    success = writeMetaDataStructure610A(...
                              segmentMetaDataArray,...
                              expConfig,...
                              trialTitleStr,...
                              tags,...
                              trialFileNameNoExt,...
                              expFolders,...                          
                              flag_isASequence);
    
    success = writeTimeSeriesDataAndImages610A(...
                programMetaData,...
                auroraConfigLocal,...
                trialFileNameNoExt,...
                expFolders);

    clear('segmentMetaDataArray');

  end

end


jsonSequenceMetaData.experiment.comment = "";
jsonSequenceMetaData.experiment.manually_measured_temperature_C ...
  = nan;
jsonSequenceMetaData.experiment.expected_temperature_C ...
  = expConfig.muscle.temperatureC;

trialFileNameNoExt  = getTrialName(sequenceIdStr,[],'ffr',[],...
                                    '', dateId,'');

fidSeqJson = fopen(fullfile(expFolders.rootFolderPath,...
                         [trialFileNameNoExt,'.seq.json']),'w');

jsonMetaDataEncoded = jsonencode(jsonSequenceMetaData);
fprintf(fidSeqJson,jsonMetaDataEncoded);
fclose(fidSeqJson);









