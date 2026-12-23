(* Wolfram Language counterpart of
   ERTMon-R/tests/testthat/test_pipeline_over_linear_test_data.R. *)

Needs["MUnit`"];
Needs["AntonAntonov`MonadicEventRecordsTransformations`"];
Needs["AntonAntonov`SSparseMatrix`"];

ClearAll[linearCountSpecification, linearCountPipeline];

linearCountSpecification[data_Association] :=
  Module[{columns, rows},
    columns = {"Variable", "Explanation", "MaxHistoryLength", "AggregationIntervalLength",
      "AggregationFunction", "NormalizationScope", "NormalizationFunction"};
    rows = Select[Normal[data["ComputationSpecification"]], #["AggregationFunction"] === "Max" &];
    rows = Join[#, <|"AggregationFunction" -> "Count", "AggregationIntervalLength" -> 3*900|>] & /@ rows;
    Tabular[Lookup[rows, columns], columns]
  ];

linearCountPipeline[] :=
  BlockRandom[
    Module[{data, pipeline},
      data = ERTMonSimpleTestData[<|
        "NumberOfEntities" -> 10,
        "NumberOfVariables" -> 3,
        "TimeInterval" -> 900,
        "NumberOfTimeCells" -> 42,
        "RandomStartTimes" -> True,
        "VariableFunction" -> "Linear"|>];
      pipeline = Fold[
        ERTMonBind,
        ERTMonUnit[],
        {
          ERTMonSetEventRecords[data["EventRecords"]],
          ERTMonSetEntityAttributes[data["EntityAttributes"]],
          ERTMonSetComputationSpecification[linearCountSpecification[data]],
          ERTMonGroupEntityVariableRecords,
          ERTMonEntityVariableGroupsToTimeSeries["MinTime"],
          ERTMonAggregateTimeSeries,
          ERTMonMakeContingencyMatrix
        }
      ];
      <|"TimeSeries" -> ERTMonBind[pipeline, ERTMonTakeTimeSeries],
       "Matrix" -> ERTMonBind[pipeline, ERTMonTakeValue]|>
    ],
    RandomSeeding -> 78834
  ];

(* 1 *)
VerificationTest[
  Module[{timeSeries, starts, ends},
    timeSeries = linearCountPipeline[]["TimeSeries"];
    starts = #["FirstTime"] & /@ Values[timeSeries];
    ends = #["LastTime"] & /@ Values[timeSeries];
    AllTrue[starts, # >= 0 &] && AllTrue[ends, # >= 0 &] &&
      And @@ MapThread[#1 > #2 &, {ends, starts}]
  ],
  True,
  TestID -> "MinTime pipeline alignment has positive aggregate time cells"
];

(* 2 *)
VerificationTest[
  Module[{timeSeries, values},
    timeSeries = linearCountPipeline[]["TimeSeries"];
    values = Flatten[#["Values"] & /@ Values[timeSeries]];
    AllTrue[values, # === 3 &]
  ],
  True,
  TestID -> "Three observations occur in every Count aggregation cell"
];

(* 3 *)
VerificationTest[
  Module[{matrix, columnNames, namesForVariable, suffixes},
    matrix = linearCountPipeline[]["Matrix"];
    columnNames = ColumnNames[matrix];
    namesForVariable[variable_] := Select[columnNames, StringStartsQ[#, variable <> ".Count."] &];
    suffixes[variable_] := ToExpression[Last[StringSplit[#, "."]]] & /@ namesForVariable[variable];
    AllTrue[SparseArray[matrix]["NonzeroValues"], # == 3 &] &&
      And @@ (Length[namesForVariable[#]] == 14 && OrderedQ[suffixes[#]] & /@ {"Var.1", "Var.2", "Var.3"})
  ],
  True,
  TestID -> "Count feature-matrix columns are ordered within each variable"
]
