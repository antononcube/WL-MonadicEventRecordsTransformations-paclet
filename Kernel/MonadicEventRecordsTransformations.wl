(* ::Package:: *)

(* ::Section:: *)
(*Package Header*)


BeginPackage["AntonAntonov`MonadicEventRecordsTransformations`"];


$ERTMonFailure::usage = "Failure symbol for the monad ERTMon.";

ERTMonSetComputationSpecification::usage = "Assigns the argument to the key \"compSpec\" in the monad context. \
(The rest of the monad context is unchanged.)";

ERTMonSetEventRecords::usage = "Assigns the argument to the key \"eventRecords\" in the monad context. \
(The rest of the monad context is unchanged.)";

ERTMonSetEntityAttributes::usage = "Assigns the argument to the key \"entityData\" in the monad context. \
(The rest of the monad context is unchanged.)";

ERTMonSetVariableOutlierBoundaries::usage = "Assigns the argument to the key \"variableOutlierBoundaries\" in the monad context. \
(The rest of the monad context is unchanged.)";

ERTMonSetNormalizationValues::usage = "Assigns the argument to the key \"normalizationValues\" in the monad context. \
(The rest of the monad context is unchanged.)";

ERTMonTakeComputationSpecification::usage = "Gives the value of the key \"compSpec\" from the monad context.";

ERTMonTakeEventRecords::usage = "Gives the value of the key \"eventRecords\" from the monad context.";

ERTMonTakeEntityAttributes::usage = "Gives the value of the key \"entityData\" from the monad context.";

ERTMonTakeEntityVariableRecordGroups::usage = "Gives the value of the key \"entityVariableRecordGroups\" from the monad context.";

ERTMonTakeTimeSeries::usage = "Gives the value of the key \"timeSeries\" from the monad context.";

ERTMonTakeVariableOutlierBoundaries::usage = "Gives the value of the key \"variableOutlierBoundaries\" from the monad context.";

ERTMonTakeNormalizationValues::usage = "Gives the value of the key \"normalizationValues\" from the monad context.";

ERTMonTakeContingencyMatrices::usage = "Gives the value of the key \"contingencyMatrices\" from the monad context.";

ERTMonTakeContingencyMatrix::usage = "Gives the contingency matrix corresponding to transformed event records.";

ERTMonReadData::usage = "Reads data from specified files or directory.";

ERTMonEchoDataSummary::usage = "Echoes a summary of the data.";

ERTMonRemapEntitiesByGroups::usage = "Remaps entity ID's to group ID's.";

ERTMonGroupEntityVariableRecords::usage = "Groups entity-variable records. \
Only the variables in the specification are used.";

ERTMonEntityVariableGroupsToTimeSeries::usage = "Converts the groups of entity-variable records into time series \
and aligns them according to the argument (a time point.) \
The derived time series are stored in the context under the key \"timeSeries\".";

ERTMonToTimeSeries::usage = "Same as ERTMonEntityVariableGroupsToTimeSeries.";

ERTMonAggregateTimeSeries::usage = "Aggregates the event records time series according to the specification.";

ERTMonNormalize::usage = "Normalizes the time series according to the computation specification.";

ERTMonApplyTimeSeriesFunction::usage = "Applies a specified function to the time series in the context. \
(The result is given as a pipeline values, the value of \"timeSeries\" is not changed.)";

ERTMonComputeVariableStatistic::usage = "Computes a statistics for each variable in the entity-variable record groups.";

ERTMonFindVariableOutlierBoundaries::usage = "Finds outlier boundaries for each variable in the entity-variable record groups.";

ERTMonFindNormalizationValue::usage = "Finds the normalization value for specified entity ID, variable, scope, normalization function. \
If the option \"Reuse\" is given True the normalization value is taken from the context, key \"normalizationValues\".";

ERTMonMakeContingencyMatrices::usage = "Make contingency matrices for the time series.";

ERTMonMakeContingencyMatrix::usage = "Column bind the contingency matrices created with ERTMonMakeContingencyMatrices.";

ERTMonProcessComputationSpecification::usage = "Process computations specifications. \
The argument can be a file name string, a matrix, a tabular object, or a dataset.";

ProcessComputationSpecification::usage = "Process computations specifications. \
The argument can be a file name string, a matrix, a tabular object, or a dataset.";

EmptyComputationSpecificationRow::usage = "Gives empty computation specification row.";

ERTMonSimpleTestData::usage =
  "ERTMonSimpleTestData[] generates simple entity attributes, event records, and \
computation-specification data for ERTMon. ERTMonSimpleTestData[nEntities, \
nVariables, timeInterval, nTimeCells, randomStartTimesQ, variableFunction, \
exportDirectory] returns an association with keys \"EntityAttributes\", \
\"EventRecords\", and \"ComputationSpecification\". variableFunction can be \
\"Constant\", \"Linear\", \"Random\", or a unary function. If exportDirectory \
is a directory, three CSV files are written there.";

WeatherEventRecords::usage = "\
WeatherEventRecords[ \
  citiesSpec_: {{_String, _String}..}, \
  dateRange:{{_Integer, _Integer, _Integer}, {_Integer, _Integer, _Integer}}, \
  wProps:{_String..} : {\"Temperature\"}, \
  nStations_Integer : 1 ] \
gives an association with event records data."

(* Paclets load *)

PacletInstall["AntonAntonov/DataReshapers", AllowVersionUpdate -> False];
PacletInstall["AntonAntonov/MonadicLatentSemanticAnalysis", AllowVersionUpdate -> False];
PacletInstall["AntonAntonov/MonadMakers", AllowVersionUpdate -> False];
PacletInstall["AntonAntonov/OutlierIdentifiers", AllowVersionUpdate -> False];
PacletInstall["AntonAntonov/SSparseMatrix", AllowVersionUpdate -> False];

Begin["`Private`"];

Needs["AntonAntonov`MonadicEventRecordsTransformations`ERTMon`"];
Needs["AntonAntonov`MonadicEventRecordsTransformations`DataRetrieval`"];
Needs["AntonAntonov`MonadicEventRecordsTransformations`TestDataCreation`"];

End[]; (* `Private` *)

EndPackage[]