function expFoldersUpd = createExperimentFolders610A(folderName,expFolders)

expFoldersUpd=expFolders;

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

dataDir         = fullfile(expFoldersUpd.dataFolderName,folderName); 
protocolDir     = fullfile(expFoldersUpd.protocolFolderName,folderName); 
labelDir        = fullfile(expFoldersUpd.blockLabelsFolderName,folderName); 
metaDataDir     = fullfile(expFoldersUpd.sequenceMetaData,folderName); 
timeSeriesDir= fullfile(expFoldersUpd.timeSeriesDataFolderName,folderName);
imagesDir= fullfile(expFoldersUpd.timeSeriesImagesFolderName,folderName);

expFoldersUpd.dataFolderName         = dataDir;
expFoldersUpd.protocolFolderName     = protocolDir;
expFoldersUpd.blockLabelsFolderName  = labelDir;
expFoldersUpd.sequenceMetaData       = metaDataDir;

expFoldersUpd.timeSeriesDataFolderName   = timeSeriesDir;
expFoldersUpd.timeSeriesImagesFolderName = imagesDir;


if(~exist(fullfile(expFoldersUpd.rootFolderPath,dataDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,dataDir));
end  
if(~exist(fullfile(expFoldersUpd.rootFolderPath,protocolDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,protocolDir));
end  
if(~exist(fullfile(expFoldersUpd.rootFolderPath,labelDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,labelDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,metaDataDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,metaDataDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,timeSeriesDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,timeSeriesDir));
end
if(~exist(fullfile(expFoldersUpd.rootFolderPath,imagesDir),'dir'))
  mkdir(fullfile(expFoldersUpd.rootFolderPath,imagesDir));
end


