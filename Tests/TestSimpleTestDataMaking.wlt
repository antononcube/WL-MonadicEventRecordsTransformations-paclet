(* Wolfram Language counterpart of
   ERTMon-R/tests/testthat/test_simple_test_data_making.R. *)

Needs["MUnit`"];
Needs["AntonAntonov`MonadicEventRecordsTransformations`"];

ClearAll[simpleTestData, simpleTestDataRows];

simpleTestData[spec_Association] :=
  BlockRandom[
    ERTMonSimpleTestData[spec],
    RandomSeeding -> 78834
  ];

simpleTestDataRows[data_Association, key_String] := Normal[data[key]];

(* 1 *)
VerificationTest[
  Module[{constantData, linearData, randomData, functionData, expectedKeys},
    constantData = simpleTestData[<|
      "NumberOfEntities" -> 3, "NumberOfVariables" -> 1,
      "TimeInterval" -> 900, "NumberOfTimeCells" -> 36,
      "RandomStartTimes" -> False, "VariableFunction" -> "Constant"|>];
    linearData = simpleTestData[<|
      "NumberOfEntities" -> 10, "NumberOfVariables" -> 3,
      "TimeInterval" -> 900, "NumberOfTimeCells" -> 36,
      "RandomStartTimes" -> True, "VariableFunction" -> "Linear"|>];
    randomData = simpleTestData[<|
      "NumberOfEntities" -> 1000, "NumberOfVariables" -> 3,
      "TimeInterval" -> 900, "NumberOfTimeCells" -> 4,
      "RandomStartTimes" -> True, "VariableFunction" -> "Random"|>];
    functionData = simpleTestData[<|
      "NumberOfEntities" -> 100, "NumberOfVariables" -> 3,
      "TimeInterval" -> 900, "NumberOfTimeCells" -> 4,
      "RandomStartTimes" -> False, "VariableFunction" -> Function[x, x^2 + 1]|>];
    expectedKeys = {"ComputationSpecification", "EntityAttributes", "EventRecords"};
    And @@ (Sort[Keys[#]] === expectedKeys & /@ {constantData, linearData, randomData, functionData})
  ],
  True,
  TestID -> "Simple test data has the expected association keys"
];

(* 2 *)
VerificationTest[
  Module[{dataSets, expectedDimensions},
    dataSets = {
      simpleTestData[<|"NumberOfEntities" -> 3, "NumberOfVariables" -> 1, "NumberOfTimeCells" -> 36, "VariableFunction" -> "Constant"|>],
      simpleTestData[<|"NumberOfEntities" -> 10, "NumberOfVariables" -> 3, "NumberOfTimeCells" -> 36, "RandomStartTimes" -> True|>],
      simpleTestData[<|"NumberOfEntities" -> 1000, "NumberOfVariables" -> 3, "NumberOfTimeCells" -> 4, "RandomStartTimes" -> True, "VariableFunction" -> "Random"|>],
      simpleTestData[<|"NumberOfEntities" -> 100, "NumberOfVariables" -> 3, "NumberOfTimeCells" -> 4, "VariableFunction" -> Function[x, x^2 + 1]|>]
    };
    expectedDimensions = {{6, 108, 3}, {20, 1080, 9}, {2000, 12000, 9}, {200, 1200, 9}};
    MapThread[
      Function[{data, dimensions},
        MatchQ[data["EntityAttributes"], _Tabular] &&
          MatchQ[data["EventRecords"], _Tabular] &&
          MatchQ[data["ComputationSpecification"], _Tabular] &&
          Length /@ (simpleTestDataRows[data, #] & /@ {"EntityAttributes", "EventRecords", "ComputationSpecification"}) === dimensions
      ],
      {dataSets, expectedDimensions}
    ] === ConstantArray[True, Length[dataSets]]
  ],
  True,
  TestID -> "Simple test data has expected Tabular containers and dimensions"
];

(* 3 *)
VerificationTest[
  Module[{data, minimumTimes},
    data = simpleTestData[<|
      "NumberOfEntities" -> 3, "NumberOfVariables" -> 1,
      "TimeInterval" -> 900, "NumberOfTimeCells" -> 36,
      "RandomStartTimes" -> False, "VariableFunction" -> "Constant"|>];
    minimumTimes = Min /@ Values[GroupBy[data["EventRecords"], #EntityID &, Normal@#[All, "ObservationTime"] &]];
    Length[Union[minimumTimes]] == 1 && Max[data["EventRecords"][All, "Value"]] == 1
  ],
  True,
  TestID -> "Constant data has a shared start time and constant values"
];

(* 4 *)
VerificationTest[
  Module[{data, rows, minimumTimes, differences},
    data = simpleTestData[<|
      "NumberOfEntities" -> 10, "NumberOfVariables" -> 3,
      "TimeInterval" -> 900, "NumberOfTimeCells" -> 36,
      "RandomStartTimes" -> True, "VariableFunction" -> "Linear"|>];
    rows = simpleTestDataRows[data, "EventRecords"];
    minimumTimes = Min /@ Values@GroupBy[rows, #["EntityID"] &, #["ObservationTime"] &];
    differences = Flatten[
      (Prepend[Differences[Lookup[#, "Value"]], 1] &) /@ Values@GroupBy[rows, #["EntityID"] &]
    ];
    Length[Union[minimumTimes]] == 10 && Count[differences, 1]/Length[differences] > .97
  ],
  True,
  TestID -> "Linear data has distinct random starts and unit increments"
]
