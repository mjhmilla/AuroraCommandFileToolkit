function expFoldersUpd = ...
  constructPrePostInjuryExperiment610A_01(...
                        dateId,...
                        sequenceId,...
                        sequenceName,...
                        stochasticWaves,...                        
                        auroraConfig,...
                        expConfig,...
                        expFolders,...
                        projectFolders)

% auroraConfigRecovery = getDefaultAuroraConfiguration610A(...
%                         expConfig.recovery.sampleFrequency,...    
%                         expConfig.muscle.lceOptMM,...
%                         expConfig.vceMaxLPS); R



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




flag_printMetaDataToFile  = 1;
sequenceTrialCount        = 0;
startEndLength            = 0;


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
% Probe trial
%%
if(expConfig.flag_addStartingProbe==1)
  
  seriesName = sequenceIdStr;
  typeName = 'probe';
  
  expConfigProbe = [];
  expConfigProbe.muscle       = expConfig.muscle;
  expConfigProbe.positioning  = expConfig.positioning;
  expConfigProbe.probe        = expConfig.probe;
  expConfigProbe.tetanus      = expConfig.tetanus;
  expConfigProbe.timing       = expConfig.timing;
  
  
  lengthChange = expConfig.probe.passiveLength;        
  trialFileNameNoExt  = ...
    getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
                 auroraConfig.default.defaultLengthUnit, dateId,'');
  
  [sequenceTrialCount,jsonSequenceMetaData] = ...
      createActivePassiveProbeTrial610A_02(...
              startEndLength,...
              trialFileNameNoExt,...  
              sequenceTrialCount,...                                   
              auroraConfig.default,...
              expConfigProbe,...
              expFoldersUpd,...
              flag_isASequence,...
              jsonSequenceMetaData);  

end

%%
% Recovery trial
%%

seriesName = sequenceIdStr;
typeName = 'rampRecovery';

lengthChange =  0;

trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit, dateId,'');  

%%
% Ramp Recovery sine wave
%%
expConfigRecoveryTrial             = [];
expConfigRecoveryTrial             = expConfig.recovery;
expConfigRecoveryTrial.muscle      = expConfig.muscle;
expConfigRecoveryTrial.positioning = expConfig.positioning;
expConfigRecoveryTrial.timing      = expConfig.timing;

flag_isASequence=1;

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

%%
% Passive ramp trials
%%

for idxPR = 1:1:length(expConfig.passive.ramp.length)

  seriesName = sequenceIdStr;
  typeName = 'passiveRamp';
  
  lengthChange = expConfig.passive.ramp.length(idxPR);
  velocityMMPS = expConfig.passive.ramp.velocity(idxPR);

  velocityMMPSStr = sprintf('%1.1f',velocityMMPS);
  velocityMMPSStr = strrep(velocityMMPSStr,'.','p');
  velocityMMPSStr = ['_',velocityMMPSStr,'mmps'];

  typeName = [typeName,velocityMMPSStr];

  trialFileNameNoExt  = ...
    getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
                 auroraConfig.default.defaultLengthUnit, dateId,'');
  
  %
  % Generate the trial
  %
  expConfigTrial = [];
  expConfigTrial.muscle  = expConfig.muscle;
  expConfigTrial.tetanus = expConfig.tetanus;  
  expConfigTrial.timing  = expConfig.timing;
  expConfigTrial.positioning=expConfig.positioning;
  
  rampFields = fields(expConfig.passive.ramp);
  for idxField=1:1:length(rampFields)
    if(length(expConfig.passive.ramp.(rampFields{idxField}))>1)
      expConfigTrial.ramp.(rampFields{idxField}) ...
        = expConfig.passive.ramp.(rampFields{idxField})(idxPR);
    else
      expConfigTrial.ramp.(rampFields{idxField}) ...
        = expConfig.passive.ramp.(rampFields{idxField});
    end
  end
  assert(expConfigTrial.ramp.isActive==0);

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

end

%%
% Passive impedance trials 
%%
for idxPI = 1:1:length(expConfig.passive.impedance.length)

  %%
  % Ramp Recovery sine wave
  %%

  seriesName = sequenceIdStr;
  typeName = 'rampRecovery';

  lengthChange =  0;

  trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
               auroraConfig.default.defaultLengthUnit, dateId,'');  

  %%
  % Ramp Recovery sine wave
  %%
  expConfigRecoveryTrial             = [];
  expConfigRecoveryTrial             = expConfig.recovery;
  expConfigRecoveryTrial.muscle      = expConfig.muscle;
  expConfigRecoveryTrial.positioning = expConfig.positioning;
  expConfigRecoveryTrial.timing      = expConfig.timing;

  flag_isASequence=1;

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

  %%
  % Passive impedance trial
  %%

  seriesName = sequenceIdStr;
  typeName = 'passiveImpedance';
  
  lengthChange = expConfig.passive.impedance.length(idxPI);

  trialFileNameNoExt  = ...
    getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
                 auroraConfig.default.defaultLengthUnit, dateId,'');  

  flag_isASequence=1;
  expConfigTrial = [];
  expConfigTrial.impedance   = expConfig.passive.impedance;
  expConfigTrial.timing      = expConfig.timing;
  expConfigTrial.positioning = expConfig.positioning;
  expConfigTrial.muscle=expConfig.muscle;
  
  nominalLength=expConfig.passive.impedance.length(idxPI);

  [sequenceTrialCount,jsonSequenceMetaData] ...
      = createPassiveImpedanceTrial610A_02(...
                    startEndLength,...
                    nominalLength,...
                    trialFileNameNoExt,...
                    sequenceTrialCount,...
                    stochasticWaves(2),...                                        
                    auroraConfig.default,...
                    expConfigTrial,...
                    expFoldersUpd,...
                    flag_isASequence,...
                    jsonSequenceMetaData);
  
end

%%
% Recovery
%%
seriesName = sequenceIdStr;
typeName = 'rampRecovery';

lengthChange =  0;

trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit, dateId,'');  

%%
% Ramp Recovery sine wave
%%
expConfigRecoveryTrial             = [];
expConfigRecoveryTrial             = expConfig.recovery;
expConfigRecoveryTrial.muscle      = expConfig.muscle;
expConfigRecoveryTrial.positioning = expConfig.positioning;
expConfigRecoveryTrial.timing      = expConfig.timing;

flag_isASequence=1;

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

%%
% Active trials
%%

%
% Plateau
%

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
% Recovery
%%
seriesName = sequenceIdStr;
typeName = 'rampRecovery';

lengthChange =  0;

trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit, dateId,'');  

%%
% Ramp Recovery sine wave
%%
expConfigRecoveryTrial             = [];
expConfigRecoveryTrial             = expConfig.recovery;
expConfigRecoveryTrial.muscle      = expConfig.muscle;
expConfigRecoveryTrial.positioning = expConfig.positioning;
expConfigRecoveryTrial.timing      = expConfig.timing;

flag_isASequence=1;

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

%
% Isometric impedance at 0mm
%

seriesName = sequenceIdStr;
typeName = 'isometricImpedance';

nominalLength = 0;

trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,nominalLength,...
               auroraConfig.default.defaultLengthUnit, dateId,''); 

expConfigUpd.timing      = expConfig.timing;
expConfigUpd.impedance   = expConfig.active.impedance;
expConfigUpd.tetanus     = expConfig.tetanus;
expConfigUpd.positioning = expConfig.positioning;
expConfigUpd.muscle      = expConfig.muscle;

flag_isASequence=1;
[sequenceTrialCount,jsonSequenceMetaData] ...
    = createIsometricImpedanceTrial610A_02(...
                    startEndLength,...
                    nominalLength,...
                    stochasticWaves(1),...
                    trialFileNameNoExt,... 
                    sequenceTrialCount,...                   
                    auroraConfig.default,...
                    expConfigUpd,...
                    expFoldersUpd, ...
                    flag_isASequence,...
                    jsonSequenceMetaData);


%%
% Recovery trial
%%

seriesName = sequenceIdStr;
typeName = 'rampRecovery';

lengthChange =  0;

trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit, dateId,'');  

%%
% Ramp Recovery sine wave
%%
expConfigRecoveryTrial             = [];
expConfigRecoveryTrial             = expConfig.recovery;
expConfigRecoveryTrial.muscle      = expConfig.muscle;
expConfigRecoveryTrial.positioning = expConfig.positioning;
expConfigRecoveryTrial.timing      = expConfig.timing;

flag_isASequence=1;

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

%%
% Probe trial
%%
seriesName = sequenceIdStr;
typeName = 'probe';

lengthChange = expConfig.probe.passiveLength;        
trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
               auroraConfig.default.defaultLengthUnit, dateId,'');

[sequenceTrialCount,jsonSequenceMetaData] = ...
    createActivePassiveProbeTrial610A_02(...
            startEndLength,...
            trialFileNameNoExt,...  
            sequenceTrialCount,...                                   
            auroraConfig.default,...
            expConfigProbe,...
            expFoldersUpd,...
            flag_isASequence,...
            jsonSequenceMetaData);  


%%
% Ramp: active shortening and lengthening
%%
for idxRamp = 1:1:size(expConfig.activeRamp.lengths,1)

  for idxActive=1:1:2
      isActive = nan;
      switch idxActive
        case 1
          isActive=1;
        case 2
          isActive=0;
      end
      %%
      % Ramp recovery to starting length
      %%
      seriesName = sequenceIdStr;
      typeName = 'rampRecovery';

      lengthChange =  0;

      trialFileNameNoExt  = ...
      getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
                   auroraConfig.default.defaultLengthUnit, dateId,'');  

      %%
      % Ramp Recovery sine wave
      %%
      expConfigRecoveryTrial             = [];
      expConfigRecoveryTrial             = expConfig.recovery;
      expConfigRecoveryTrial.muscle      = expConfig.muscle;
      expConfigRecoveryTrial.positioning = expConfig.positioning;
      expConfigRecoveryTrial.timing      = expConfig.timing;

      flag_isASequence=1;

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
      
      
      
      %%
      % Active ramp trials
      %%
    
      seriesName = sequenceIdStr;
      if(isActive==1)
        typeName = 'activeRamp';
      else
        typeName = 'passiveRamp';
      end

      lengthChange = expConfig.activeRamp.lengths(idxRamp,2) ...
                    -expConfig.activeRamp.lengths(idxRamp,1);
      
      trialFileNameNoExt  = ...
      getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
                   auroraConfig.default.defaultLengthUnit, dateId,'');
      
      rampVelocity = expConfig.activeRamp.velocity(idxRamp);
      duration =   (expConfig.activeRamp.lengths(idxRamp,2) ...
                  -expConfig.activeRamp.lengths(idxRamp,1)) ...
                  ./rampVelocity;
      duration  = round(duration*auroraConfig.default.analogToDigitalSampleRateHz)...
                      /auroraConfig.default.analogToDigitalSampleRateHz;
      
      expConfigRampTrial = [];
      expConfigRampTrial.tetanus = expConfig.tetanus;
      expConfigRampTrial.timing  = expConfig.timing;
      expConfigRampTrial.positioning = expConfig.positioning;
      expConfigRampTrial.muscle      = expConfig.muscle;

      expConfigRampTrial.ramp.length   = expConfig.activeRamp.lengths(idxRamp,2);
      expConfigRampTrial.ramp.duration = duration;
      expConfigRampTrial.ramp.isActive = isActive;
      expConfigRampTrial.ramp.holdDuration = 0;
      

      [sequenceTrialCount,jsonSequenceMetaData] ...
         = createRampTrial610A_02(...    
                      startEndLength,...
                      expConfig.activeRamp.lengths(idxRamp,1),...
                      trialFileNameNoExt,...                     
                      sequenceTrialCount,...                
                      auroraConfig.default,...
                      expConfigRampTrial,...
                      expFoldersUpd,...
                      flag_isASequence,...
                      jsonSequenceMetaData);

  end
end

%%
% Isometric tetanus at different lengths
%%
for idxIso = 1:1:length(expConfig.isometric.lengths)
  %%
  % Ramp recovery to nominal length
  %%
  seriesName = sequenceIdStr;
  typeName = 'rampRecovery';

  lengthChange =  0;

  trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
               auroraConfig.default.defaultLengthUnit, dateId,'');  

  %%
  % Ramp Recovery sine wave
  %%
  expConfigRecoveryTrial             = [];
  expConfigRecoveryTrial             = expConfig.recovery;
  expConfigRecoveryTrial.muscle      = expConfig.muscle;
  expConfigRecoveryTrial.positioning = expConfig.positioning;
  expConfigRecoveryTrial.timing      = expConfig.timing;

  flag_isASequence=1;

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
      
  %%
  % Isometric trial
  %%
  seriesName = sequenceIdStr;
  typeName = 'activeIsometric';
  
  lengthChange = expConfig.isometric.lengths(idxIso);
  
  trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
               auroraConfig.default.defaultLengthUnit, dateId,'');
  
  
  expConfigIsoTrial = [];
  expConfigIsoTrial.timing      = expConfig.timing;
  expConfigIsoTrial.tetanus     = expConfig.tetanus;  
  expConfigIsoTrial.positioning = expConfig.positioning;
  expConfigIsoTrial.muscle      = expConfig.muscle;

  expConfigIsoTrial.ramp.length   = expConfig.isometric.lengths(idxIso);
  expConfigIsoTrial.ramp.duration = duration;
  expConfigIsoTrial.ramp.isActive = isActive;
  expConfigIsoTrial.ramp.holdDuration = 0;

  [sequenceTrialCount,jsonSequenceMetaData] ...
    = createActiveIsometricTrial610A_02(...
                      startEndLength,...
                      trialFileNameNoExt,... 
                      sequenceTrialCount,...
                      auroraConfig.default,...
                      expConfigIsoTrial,...
                      expFoldersUpd,...
                      flag_isASequence,...
                      jsonSequenceMetaData);
      
end

%%
% Recovery trial
%%
seriesName = sequenceIdStr;
typeName = 'rampRecovery';

lengthChange =  0;

trialFileNameNoExt  = ...
getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
             auroraConfig.default.defaultLengthUnit, dateId,'');  

%%
% Ramp Recovery sine wave
%%
expConfigRecoveryTrial             = [];
expConfigRecoveryTrial             = expConfig.recovery;
expConfigRecoveryTrial.muscle      = expConfig.muscle;
expConfigRecoveryTrial.positioning = expConfig.positioning;
expConfigRecoveryTrial.timing      = expConfig.timing;

flag_isASequence=1;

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

%%
% Probe trial
%%
if(expConfig.flag_addEndingProbe==1)

  seriesName = sequenceIdStr;
  typeName = 'probe';
  
  lengthChange = expConfig.probe.passiveLength;        
  trialFileNameNoExt  = ...
    getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
                 auroraConfig.default.defaultLengthUnit, dateId,'');
  
  [sequenceTrialCount,jsonSequenceMetaData] = ...
      createActivePassiveProbeTrial610A_02(...
              startEndLength,...
              trialFileNameNoExt,...  
              sequenceTrialCount,...                                   
              auroraConfig.default,...
              expConfigProbe,...
              expFoldersUpd,...
              flag_isASequence,...
              jsonSequenceMetaData);  
  
  %%
  % Recovery trial
  %%
  seriesName = sequenceIdStr;
  typeName = 'rampRecovery';
  
  lengthChange =  0;
  
  trialFileNameNoExt  = ...
  getTrialName(seriesName,sequenceTrialCount,typeName,lengthChange,...
               auroraConfig.default.defaultLengthUnit, dateId,'');  
  
  %%
  % Ramp Recovery sine wave
  %%
  expConfigRecoveryTrial             = [];
  expConfigRecoveryTrial             = expConfig.recovery;
  expConfigRecoveryTrial.muscle      = expConfig.muscle;
  expConfigRecoveryTrial.positioning = expConfig.positioning;
  expConfigRecoveryTrial.timing      = expConfig.timing;
  
  flag_isASequence=1;
  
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
% Write meta data
%%



trialFileNameNoExt  = getTrialName(sequenceIdStr,[],sequenceName,[],...
                                    '', dateId,'');

fidSeqJson = fopen(fullfile(expFoldersUpd.rootFolderPath,...
                         [trialFileNameNoExt,'.seq.json']),'w');

jsonMetaDataEncoded = jsonencode(jsonSequenceMetaData);
fprintf(fidSeqJson,jsonMetaDataEncoded);
fclose(fidSeqJson);

