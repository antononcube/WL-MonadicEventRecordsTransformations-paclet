(* Wolfram Language counterpart of
   ERTMon-R/tests/testthat/test_normalization_for_negative_values_data.R. *)

Needs["MUnit`"];
Needs["AntonAntonov`MonadicEventRecordsTransformations`"];

ClearAll[negativeValueEventRecords, negativeValueSpecification, negativeValuePipeline];

negativeValueEventRecords[data_Association] :=
  Module[{columns, rows},
    columns = {"EntityID", "LocationID", "ObservationTime", "Variable", "Value"};
    rows = Join[#, <|"Value" -> -10 #["Value"]|>] & /@ Normal[data["EventRecords"]];
    Tabular[Lookup[rows, columns], columns]
  ];

negativeValueSpecification[data_Association] :=
  Module[{columns, rows},
    columns = {"Variable", "Explanation", "MaxHistoryLength", "AggregationIntervalLength",
      "AggregationFunction", "NormalizationScope", "NormalizationFunction"};
    rows = Select[Normal[data["ComputationSpecification"]], #["AggregationFunction"] =!= "Range" &];
    rows = Join[#, <|
        "MaxHistoryLength" -> 5*3*900,
        "AggregationIntervalLength" -> 3*900,
        "NormalizationScope" -> "Variable",
        "NormalizationFunction" -> "MaxAbs"|>] & /@ rows;
    Tabular[Lookup[rows, columns], columns]
  ];

negativeValuePipeline[] :=
  BlockRandom[
    Module[{data, pipeline},
      SeedRandom[78834];
      data = ERTMonSimpleTestData[<|
        "NumberOfEntities" -> 10,
        "NumberOfVariables" -> 5,
        "TimeInterval" -> 900,
        "NumberOfTimeCells" -> 40,
        "RandomStartTimes" -> True,
        "VariableFunction" -> "Random"|>];
      pipeline = Fold[
        ERTMonBind,
        ERTMonUnit[],
        {
          ERTMonSetEventRecords[negativeValueEventRecords[data]],
          ERTMonSetEntityAttributes[data["EntityAttributes"]],
          ERTMonSetComputationSpecification[negativeValueSpecification[data]],
          ERTMonGroupEntityVariableRecords,
          ERTMonEntityVariableGroupsToTimeSeries["MinTime"],
          ERTMonAggregateTimeSeries,
          ERTMonNormalize
        }
      ];
      <|"EventRecords" -> negativeValueEventRecords[data],
       "ComputationSpecification" -> negativeValueSpecification[data],
       "TimeSeries" -> ERTMonBind[pipeline, ERTMonTakeTimeSeries]|>
    ]
  ];

VerificationTest[
  Module[{pipeline, aggregationFunctions, values},
    pipeline = negativeValuePipeline[];
    aggregationFunctions = Lookup[Normal[pipeline["ComputationSpecification"]], "AggregationFunction"];
    values = Lookup[Normal[pipeline["EventRecords"]], "Value"];
    AllTrue[aggregationFunctions, MemberQ[{"Max", "Mean", "Min"}, #] &] &&
      AllTrue[values, # <= 0 &]
  ],
  True,
  TestID -> "Negative-value fixture has supported aggregation rows and nonpositive observations"
];

VerificationTest[
  Module[{timeSeries, values},
    timeSeries = negativeValuePipeline[]["TimeSeries"];
    values = Flatten[#["Values"] & /@ Values[timeSeries]];
    AllTrue[values, -1 <= # <= 0 &] && AllTrue[Abs[values], # <= 1 &]
  ],
  True,
  TestID -> "MaxAbs normalization bounds negative aggregated values by one"
]
