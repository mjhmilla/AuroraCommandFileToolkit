function indexEnd = ...
  createImpedanceForceLengthExperiments600A_LarbSine(...
                      indexStart,...
                      seriesName,...
                      settingsImpedance,...
                      stochasticWaveSet,...
                      calibrationStochasticWave,...
                      sinSeries,...
                      sinProbeSeries,...
                      sinCalibrationSeries,...
                      writeProtocolHeader,...
                      appendToFolderName,...
                      projectFolders,...
                      auroraConfigWaveSet,...
                      auroraConfigLowRes,...
                      settingsExperiment)



%%
% Basic input checking
%%

assert(strcmp(auroraConfigWaveSet.defaultTimeUnit,'ms'),...
       'Error: printed time values configured for ms only.');
assert(strcmp(auroraConfigWaveSet.defaultLengthUnit,'Lo'),...
       'Error: printed length values configured for Lo only.');
assert(strcmp(auroraConfigWaveSet.defaultFrequencyUnit,'Hz'),...
       'Error: printed frequency values configured for Hz only.');


assert(strcmp(auroraConfigWaveSet.defaultTimeUnit,...
              auroraConfigLowRes.defaultTimeUnit),...
  'Error: both auroraConfig structs need the same time units');
assert(strcmp(auroraConfigWaveSet.defaultLengthUnit,...
               auroraConfigLowRes.defaultLengthUnit),...
  'Error: both auroraConfig structs need the same length units');
assert(strcmp(auroraConfigWaveSet.defaultFrequencyUnit,...
               auroraConfigLowRes.defaultFrequencyUnit),...
  'Error: both auroraConfig structs need the same frequency units');



%%
% Setup files
%%

timeFieldName = ['time_',auroraConfigWaveSet.defaultTimeUnit];

bandwidthFieldName = ...
    ['bandwidth_',auroraConfigWaveSet.defaultFrequencyUnit];
amplitudeFieldName = ...
    ['amplitude_',auroraConfigWaveSet.defaultLengthUnit];        


assert(~isempty(seriesName),...
    'Error: series name must have a meaningful keyword in it');

nameMod='';
nameAppend = ['_',seriesName,'_impedance_stochastic_sine',appendToFolderName];

[codeDir, codeProtocolDir, codeWavesDir, codeLabelDir,dateId] = ...
    getTrialDirectories600A(projectFolders,nameAppend,settingsExperiment);

waveDir = fullfile(codeDir,'wave');


trialFileFolderSettings.codeDir        = codeDir;
trialFileFolderSettings.codeWavesDir   = codeWavesDir;
trialFileFolderSettings.codeProtocolDir= codeProtocolDir;
trialFileFolderSettings.codeLabelDir   = codeLabelDir;
trialFileFolderSettings.dateId         = dateId;

fidProtocol = [];

if(writeProtocolHeader==1)
    fidProtocol = fopen(fullfile(codeProtocolDir,...
                          ['protocol_',dateId,'.csv']),'w');
    
    fprintf(fidProtocol,'%s,%s,%s,%s,%s,%s,%s\n',...
        'Number','Type','Starting_Length_Lo',...
        'Take_Photo','Block','FileName','Comment');
else
    fidProtocol = fopen(fullfile(codeProtocolDir,...
                          ['protocol_',dateId,'.csv']),'a');
end

assert(length(stochasticWaveSet)==1,...
    'Error: stochasticWaveSet should only have one element');


%%
% Isometric trials
%%


jsonFileNameArray = [];
fileCount=indexStart;

nScreeningTrials=1;

for idxIso=1:1:nScreeningTrials
  blockName='screen';
  startingLength = 1.0;
  startingBathId = auroraConfigLowRes.bath.passive;

  jsonFileNames=createActivePassiveScreeningTrial600A(...    
                  fileCount,...                    
                  seriesName,...
                  blockName,...
                  startingLength,...
                  startingBathId,...
                  fidProtocol,...
                  auroraConfigLowRes,...
                  trialFileFolderSettings,...
                  settingsExperiment);
  jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
  fileCount=fileCount+1;
end

%%
% Impedance trials
%%
zTrialSettingsDefault.useMinimalData    = 1;

zTrialSettingsDefault.moveToStartingLength=1;
zTrialSettingsDefault.moveToTargetLength  =1;
zTrialSettingsDefault.applyStepChanges    =1;
zTrialSettingsDefault.applyLengthArb      =1;
zTrialSettingsDefault.applySinSeries      =1;


zTrialSettingsDefault.start.bathNumber  = nan;
zTrialSettingsDefault.start.length      = nan;
zTrialSettingsDefault.target.bathNumber = nan;
zTrialSettingsDefault.target.length     = nan;
zTrialSettingsDefault.length.isRelative = 0;
zTrialSettingsDefault.length.ratePerSecond = 0.1;
zTrialSettingsDefault.passiveRelaxationTime = 5*60*auroraConfigWaveSet.oneSecond; %5 min.

zTrialSettingsDefault.sineSeries.amplitude = 0.0015;
zTrialSettingsDefault.Larb.amplitude       = 0.0015;
zTrialSettingsDefault.sineProbe.amplitude  = 0.0015;


fieldBW =auroraConfigWaveSet.labels.bandwidth;
flag_mergedStochasticSet=0;

if(length(stochasticWaveSet(1).metadata.(fieldBW))==1)
  
  bwStr = ['',num2str(round(stochasticWaveSet(1).metadata.bandwidth_Hz)),'Hz'];
  ampStr= sprintf('%1.3f%s',zTrialSettingsDefault.Larb.amplitude,...
                            auroraConfigWaveSet.defaultLengthUnit);
  id=strfind(ampStr,'.');
  ampStr(id)='p';
  
  zTrialSettingsDefault.Larb.fileName = ['larb_',dateId,'_',bwStr,'_',ampStr];
  flag_mergedStochasticSet=0;
else
  zTrialSettingsDefault.Larb.fileName = '';
  flag_mergedStochasticSet=1;
end

zTrialSettingsDefault.Larb.scaleAmplitude = 1;
if(flag_mergedStochasticSet==1)
  zTrialSettingsDefault.Larb.scaleAmplitude=0;
end


zTrialSettingsDefault.Larb.id = nan;
zTrialSettingsDefault.Larb.writeFile=0;

stepSeries.steps  = [-0.0012,0.0012,0.0012,-0.0012];
stepSeries.isRelative=1;


for idxZ = 1:1:length(settingsImpedance.isometricNormLengths)



  for idxT=1:1:2
    zTrialSettings=zTrialSettingsDefault;

    isAtOptimalLength=0;
    if(abs(settingsImpedance.isometricNormLengths(idxZ)-1)<1e-6)
      zTrialSettings.applyStepChanges=1;
    else
      zTrialSettings.applyStepChanges=0;
    end

    switch idxT
      case 1

        zTrialSettings.start.bathNumber  = auroraConfigWaveSet.bath.passive;
        zTrialSettings.target.bathNumber = auroraConfigWaveSet.bath.passive;
        zTrialSettings.start.length = 1.0;
        zTrialSettings.target.length= settingsImpedance.isometricNormLengths(idxZ);

        zTrialSettings.Larb.id=1;
        zTrialSettings.Larb.writeFile = 1;
        zTrialSettings.Larb.fileName = '';
        zTrialSettings.Larb.useProtocolFileName=1;

        %zTrialSettings.sineSeries.amplitude = 0.01;
        %zTrialSettings.Larb.amplitude       = 0.01;
        %zTrialSettings.sineProbe.amplitude  = 0.01;        
        blockName='zPassive';
  
      case 2
        zTrialSettings.start.bathNumber  = auroraConfigWaveSet.bath.passive;
        zTrialSettings.target.bathNumber = auroraConfigWaveSet.bath.active;
        zTrialSettings.start.length = 1.0;
        zTrialSettings.target.length= settingsImpedance.isometricNormLengths(idxZ);

  
        zTrialSettings.Larb.id=1;
        zTrialSettings.Larb.writeFile = 1;
        zTrialSettings.Larb.fileName = '';
        zTrialSettings.Larb.useProtocolFileName=1;
        blockName='zActive';
   
    end

    if(flag_mergedStochasticSet==1)
      zTrialSettings.Larb.useProtocolFileName=1;
      zTrialSettings.Larb.id=1;
      zTrialSettings.Larb.writeFile = 1;
      zTrialSettings.Larb.fileName = '';      
      
    end
  
    jsonFileNames = createImpedanceTrial600A_LarbSine(...    
                                  fileCount,...                    
                                  seriesName,...
                                  blockName,...
                                  stochasticWaveSet,...
                                  sinSeries,...
                                  stepSeries,...
                                  zTrialSettings,...
                                  fidProtocol,... 
                                  auroraConfigWaveSet,...
                                  trialFileFolderSettings,...
                                  settingsExperiment);

    jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
    fileCount=fileCount+1; 
  


    if(strcmp(blockName,'zActive')==1 && idxT==2)
      blockName = 'isometricProbe';
      startingLength = 1.0;
      startingBathId = auroraConfigWaveSet.bath.passive;
      trialKeywords = {'Impedance-Isometric-Probe-Trial'};
      jsonFileNameArray = createImpedanceProbeTrial600A(...    
                          fileCount,...                    
                          seriesName,...
                          blockName,...
                          startingLength,...
                          startingBathId,...
                          zTrialSettingsDefault.sineSeries.amplitude,...
                          sinProbeSeries,...                        
                          fidProtocol,...
                          auroraConfigLowRes,...
                          trialFileFolderSettings,...
                          settingsExperiment,...
                          trialKeywords);
     
      jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
      fileCount=fileCount+1; 
    end

  end
end

%%
%Screening trials again, so we can quantify the degradation.
%%

for idxIso=1:1:nScreeningTrials
  blockName='screen';
  startingLength = 1.0;
  startingBathId = auroraConfigLowRes.bath.passive;

  jsonFileNames=createActivePassiveScreeningTrial600A(...    
                  fileCount,...                    
                  seriesName,...
                  blockName,...
                  startingLength,...
                  startingBathId,...
                  fidProtocol,...
                  auroraConfigLowRes,...
                  trialFileFolderSettings,...
                  settingsExperiment);
  jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
  fileCount=fileCount+1;
end

%%
%The last two trials: rigor and fixation
%%

zTrialSettingsDefault.moveToStartingLength=0;
zTrialSettingsDefault.moveToTargetLength  =0;
zTrialSettingsDefault.applyStepChanges    =0;
zTrialSettingsDefault.applyLengthArb      =1;
zTrialSettingsDefault.applySinSeries      =1;




for idxC = 1:1:2
  zTrialSettings=zTrialSettingsDefault;

  sinSeriesTrial = [];

  switch idxC
    case 1
      zTrialSettings.start.bathNumber  = auroraConfigWaveSet.bath.rigor;
      zTrialSettings.target.bathNumber = auroraConfigWaveSet.bath.rigor;
      zTrialSettings.start.length = 1.0;
      zTrialSettings.target.length= 1.0;
      zTrialSettings.activationScaling =1;     

      zTrialSettings.Larb.id=1;
      zTrialSettings.Larb.writeFile = 1;
      zTrialSettings.Larb.fileName = '';
      zTrialSettings.Larb.useProtocolFileName=1;      

      sinSeriesTrial=sinSeries;

      blockName='zRigor';

    case 2
      zTrialSettings.start.bathNumber  = auroraConfigWaveSet.bath.Karnovsky;
      zTrialSettings.target.bathNumber = auroraConfigWaveSet.bath.Karnovsky;
      zTrialSettings.start.length = 1.0;
      zTrialSettings.target.length= 1.0;
      zTrialSettings.activationScaling =1;     

      zTrialSettings.Larb.id=1;
      zTrialSettings.Larb.writeFile = 1;
      zTrialSettings.Larb.fileName = '';
      zTrialSettings.Larb.useProtocolFileName=1;      

      zTrialSettings.sineSeries.amplitude = 0.001;
      zTrialSettings.Larb.amplitude       = 0.001;
      zTrialSettings.sineProbe.amplitude  = 0.001;  

      sinSeriesTrial=sinCalibrationSeries;
      
      blockName='zKarnovsky';
    otherwise 
        assert(0,'Error: exceeded the number of impedance cases');
  end

  if(flag_mergedStochasticSet==1)
    zTrialSettings.Larb.useProtocolFileName=1;
    zTrialSettings.Larb.id=1;
    zTrialSettings.Larb.writeFile = 1;
    zTrialSettings.Larb.fileName = '';      
  end

  jsonFileNames = createImpedanceTrial600A_LarbSine(...    
                                fileCount,...                    
                                seriesName,...
                                blockName,...
                                calibrationStochasticWave,...
                                sinSeriesTrial,...
                                stepSeries,...
                                zTrialSettings,...
                                fidProtocol,... 
                                auroraConfigWaveSet,...
                                trialFileFolderSettings,...
                                settingsExperiment);

  jsonFileNameArray = [jsonFileNameArray,jsonFileNames];
  fileCount=fileCount+1;   
 
end

%%
% Write the experiment-level meta data files
%%
fclose(fidProtocol);


protocolMetaData.trials = jsonFileNameArray;

protocolMetaData.experiment.date = 'YYYY/MM/DD';
protocolMetaData.experiment.location = 'University of Stuttgart';
protocolMetaData.experiment.experimenter='Sven Weidner';
protocolMetaData.experiment.apparatus = 'Aurora 1400A';
protocolMetaData.experiment.specimen = 'animal-muscle-name';
protocolMetaData.experiment.temperature_C = nan;
protocolMetaData.experiment.temperature_control = nan;
protocolMetaData.experiment.length_mm = nan;
protocolMetaData.experiment.width_mm = nan;
protocolMetaData.experiment.height_mm = nan;
protocolMetaData.experiment.rho_kg_m3 = nan;
protocolMetaData.experiment.material = '';
protocolMetaData.experiment.maximum_isometric_stress_kPa = nan;
protocolMetaData.experiment.comment = nan;

protocolMetaData.funding.agency = 'Deutsche Forschungsgemeinschaft';
protocolMetaData.funding.number = {'540349998','405834662'};
protocolMetaData.funding.authors = 'Matthew Millard, André Tomalka';
protocolMetaData.funding.institution = 'Institute of Sport and Movement Science, University of Stuttgart, Stuttgart, Germany';

protocolMetaData.ethics.board = 'Regierungspräsidium Stuttgart, Referat 35';
protocolMetaData.ethics.number = 'RPS35-9185-99/411';
protocolMetaData.ethics.dates = 'January 1, 2024 to December 31, 2028';

jsonProtocolMetaData = jsonencode(protocolMetaData);

if(~isempty(settingsExperiment))
    fnameJsonProtocol = fullfile(codeDir,[settingsExperiment.folderName,'.json']);
else
    fnameJsonProtocol = fullfile(codeDir,...
        [dateId,'_',seriesName,'_impedance','_600A.json']);
end
fidJsonProtocol = fopen(fnameJsonProtocol,'w');
fprintf(fidJsonProtocol,jsonProtocolMetaData);
fclose(fidJsonProtocol);

indexEnd=indexStart+fileCount;



