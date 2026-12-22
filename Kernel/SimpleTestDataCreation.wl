(* ::Package:: *)

(*
   Simple test data for ERTMon.

   This is the Wolfram Language counterpart of
       https://github.com/antononcube/ERTMon-R/blob/master/R/SimpleTestDataCreation.R .
   The output deliberately uses the canonical column names required by the
   current Tabular-based ERTMon implementation.
*)

BeginPackage["AntonAntonov`MonadicEventRecordsTransformations`"];

ERTMonSimpleTestData::usage =
  "ERTMonSimpleTestData[] generates simple entity attributes, event records, and \
computation-specification data for ERTMon. ERTMonSimpleTestData[nEntities, \
nVariables, timeInterval, nTimeCells, randomStartTimesQ, variableFunction, \
exportDirectory] returns an association with keys \"EntityAttributes\", \
\"EventRecords\", and \"ComputationSpecification\". variableFunction can be \
\"Constant\", \"Linear\", \"Random\", or a unary function. If exportDirectory \
is a directory, three CSV files are written there.";

ERTMonSimpleTestData::nentities = "The number of entities (`1`) must be a positive number.";
ERTMonSimpleTestData::nvariables = "The number of variables (`1`) must be a positive number.";
ERTMonSimpleTestData::ncells = "The number of time cells (`1`) must be a positive number.";
ERTMonSimpleTestData::interval = "The time interval (`1`) must be positive.";
ERTMonSimpleTestData::function = "variableFunction must be a unary function or one of \"Constant\", \"Linear\", or \"Random\"; received `1`.";
ERTMonSimpleTestData::directory = "The export directory `1` does not exist; no CSV files were written.";

Begin["`Private`"];

ERTMonSimpleTestData[
  numberOfEntities_: 10,
  numberOfVariables_: 3,
  timeInterval_: 900,
  numberOfTimeCells_: 36,
  randomStartTimesQ_: False,
  variableFunction_: "Linear",
  exportDirectory_: None
  ] :=
 Module[
  {nEntities, nVariables, nCells, entityIDs, groupIDs, locations,
   entityRows, eventRows, compSpecRows, variables, starts, varFunc,
   now, timeGrid, values, entityColumns, eventColumns, compSpecColumns,
   entityAttributes, eventRecords, computationSpecification, exportCSV},

  If[!NumberQ[numberOfEntities] || numberOfEntities <= 0,
   Message[ERTMonSimpleTestData::nentities, numberOfEntities]; Return[$Failed]];
  If[!NumberQ[numberOfVariables] || numberOfVariables <= 0,
   Message[ERTMonSimpleTestData::nvariables, numberOfVariables]; Return[$Failed]];
  If[!NumberQ[numberOfTimeCells] || numberOfTimeCells <= 0,
   Message[ERTMonSimpleTestData::ncells, numberOfTimeCells]; Return[$Failed]];
  If[!NumberQ[timeInterval] || timeInterval <= 0,
   Message[ERTMonSimpleTestData::interval, timeInterval]; Return[$Failed]];

  nEntities = Round[numberOfEntities];
  nVariables = Round[numberOfVariables];
  nCells = Round[numberOfTimeCells];

  varFunc = Which[
    MatchQ[variableFunction, _Function], variableFunction,
    StringQ[variableFunction] && ToLowerCase[variableFunction] === "constant", Function[x, 1],
    StringQ[variableFunction] && ToLowerCase[variableFunction] === "linear", Function[x, x/timeInterval],
    StringQ[variableFunction] && ToLowerCase[variableFunction] === "random", Function[x, RandomVariate[NormalDistribution[100, 10]]],
    True, Message[ERTMonSimpleTestData::function, variableFunction]; Return[$Failed]
    ];

  entityIDs = "Entity" <> ToString[#] & /@ Range[nEntities];
  groupIDs = RandomInteger[{0, 10}, nEntities];
  locations = If[# > 1/2, "far", "near"] & /@ RandomReal[{0, 1}, nEntities];

  entityColumns = {"EntityID", "Attribute", "Value"};
  entityRows = Flatten[
    MapThread[
     {{#1, "GroupID", #2}, {#1, "LocationID", #3}} &,
     {entityIDs, groupIDs, locations}
     ],
    1];
  entityAttributes = Tabular[entityRows, entityColumns];

  variables = "Var." <> ToString[#] & /@ Range[nVariables];
  starts = If[TrueQ[randomStartTimesQ], RandomReal[{0, 100 timeInterval}, nEntities], ConstantArray[0, nEntities]];
  now = AbsoluteTime[];
  eventColumns = {"EntityID", "LocationID", "ObservationTime", "Variable", "Value"};
  eventRows = Flatten[
    Table[
     timeGrid = timeInterval Range[0, nCells - 1] + starts[[entityIndex]];
     values = varFunc /@ Floor[timeGrid];
     Transpose[{ConstantArray[entityIDs[[entityIndex]], nCells], ConstantArray["UKNWN", nCells],
       now + timeGrid, ConstantArray[variable, nCells], values}],
     {variable, variables}, {entityIndex, nEntities}
     ],
    2];
  eventRecords = Tabular[eventRows, eventColumns];

  compSpecColumns = {"Variable", "Explanation", "MaxHistoryLength", "AggregationIntervalLength",
    "AggregationFunction", "NormalizationScope", "NormalizationFunction"};
  compSpecRows = Flatten[
    Table[
     {{variable, "", nCells timeInterval, timeInterval, "Mean", "Entity", "Mean"},
      {variable, "", nCells timeInterval, 3 timeInterval, "Range", "Variable", "Max"},
      {variable, "", nCells timeInterval, 3 timeInterval, "Max", "None", "None"}},
     {variable, variables}
     ],
    1];
  computationSpecification = Tabular[compSpecRows, compSpecColumns];

  exportCSV[path_, rows_, columns_] := Export[FileNameJoin[{path, #}], Prepend[rows, columns], "CSV"] &;
  If[exportDirectory =!= None,
   If[StringQ[exportDirectory] && DirectoryQ[exportDirectory],
    exportCSV[exportDirectory, entityRows, entityColumns]["entityAttributes.csv"];
    exportCSV[exportDirectory, eventRows, eventColumns]["eventRecords.csv"];
    exportCSV[exportDirectory, compSpecRows, compSpecColumns]["computationSpecification.csv"],
    Message[ERTMonSimpleTestData::directory, exportDirectory]
    ]];

  <|"EntityAttributes" -> entityAttributes,
   "EventRecords" -> eventRecords,
   "ComputationSpecification" -> computationSpecification|>
  ];

End[];

EndPackage[];
