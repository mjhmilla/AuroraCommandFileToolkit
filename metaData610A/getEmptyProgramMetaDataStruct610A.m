function programMetaData = getEmptyProgramMetaDataStruct610A(fullFilePathSegmentDataFile)


programMetaData.controlFunction.startTime   = nan;
programMetaData.controlFunction.endTime     = nan;
programMetaData.controlFunction.duration    = nan;

programMetaData.startTime                   = nan;
programMetaData.nextStartTime               = nan;
programMetaData.smallestNextWaitTime        = nan;
programMetaData.lineCount                   = nan;

programMetaData.timeOfStimulusStart = nan;
programMetaData.timeOfStimulusEnd   = nan;

programMetaData.labelFileHandle = fopen(fullFilePathSegmentDataFile,'w');

programMetaData.dataColumns ={'time_ms','length_mm','stimulation_trigger'};
programMetaData.data = [];

