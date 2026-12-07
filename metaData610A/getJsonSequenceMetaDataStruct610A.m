function jsonSequenceMetaData = getJsonSequenceMetaDataStruct610A(...
                                  expectedTemperature)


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
  = expectedTemperature;
jsonSequenceMetaData.sequence = jsonSequenceSeriesMetaData;