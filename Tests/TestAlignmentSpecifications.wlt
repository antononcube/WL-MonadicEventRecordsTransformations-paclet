(* Wolfram Language counterpart of
   ERTMon-R/tests/testthat/test_alignment_specifications.R. *)

Needs["MUnit`"];
Needs["AntonAntonov`MonadicEventRecordsTransformations`"];

ClearAll[alignmentTestData, alignedTimeSeries];

alignmentTestData[] :=
  BlockRandom[
    ERTMonSimpleTestData[
      <|
        "NumberOfEntities" -> 10,
        "NumberOfVariables" -> 5,
        "TimeInterval" -> 900,
        "NumberOfTimeCells" -> 40,
        "RandomStartTimes" -> True,
        "VariableFunction" -> "Random"
      |>
    ],
    RandomSeeding -> 78834
  ];

alignedTimeSeries[data_Association, alignment_] :=
  ERTMonBind[
    Fold[
      ERTMonBind,
      ERTMonUnit[],
      {
        ERTMonSetEventRecords[data["EventRecords"]],
        ERTMonSetEntityAttributes[data["EntityAttributes"]],
        ERTMonSetComputationSpecification[data["ComputationSpecification"]],
        ERTMonGroupEntityVariableRecords,
        ERTMonEntityVariableGroupsToTimeSeries[alignment]
      }
    ],
    ERTMonTakeTimeSeries
  ];

VerificationTest[
  Module[{timeSeries = alignedTimeSeries[alignmentTestData[], "MinTime"], starts, ends},
    starts = #["FirstTime"] & /@ Values[timeSeries];
    ends = #["LastTime"] & /@ Values[timeSeries];
    AllTrue[starts, # >= 0 &] && AllTrue[ends, # > 0 &] &&
      And @@ MapThread[#1 > #2 &, {ends, starts}]
  ],
  True,
  TestID -> "MinTime alignment starts every entity-variable series at zero"
];

VerificationTest[
  Module[{timeSeries = alignedTimeSeries[alignmentTestData[], "MaxTime"], starts, ends},
    starts = #["FirstTime"] & /@ Values[timeSeries];
    ends = #["LastTime"] & /@ Values[timeSeries];
    AllTrue[starts, # < 0 &] && AllTrue[ends, # <= 0 &] &&
      And @@ MapThread[#1 > #2 &, {ends, starts}]
  ],
  True,
  TestID -> "MaxTime alignment ends every entity-variable series at zero"
];

VerificationTest[
  Module[{data, meanTime, timeSeries, starts, ends},
    data = alignmentTestData[];
    meanTime = Mean[Lookup[Normal[data["EventRecords"]], "ObservationTime"]];
    timeSeries = alignedTimeSeries[data, meanTime];
    starts = #["FirstTime"] & /@ Values[timeSeries];
    ends = #["LastTime"] & /@ Values[timeSeries];
    Min[starts] <= 0 <= Max[ends] && And @@ MapThread[#1 > #2 &, {ends, starts}]
  ],
  True,
  TestID -> "Numeric alignment uses the supplied observation-time reference"
]
