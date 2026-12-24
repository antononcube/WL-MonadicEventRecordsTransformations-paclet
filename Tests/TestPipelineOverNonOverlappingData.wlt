(* Wolfram Language counterpart of
   ERTMon-R/tests/testthat/test_pipeline_over_non_overlapping_data.R. *)

(* This test does not pass -- has to be finished. *)

Needs["MUnit`"];
Needs["AntonAntonov`MonadicEventRecordsTransformations`"];
Needs["AntonAntonov`SSparseMatrix`"];

ClearAll[nonOverlappingPipeline];

nonOverlappingPipeline[] :=
  BlockRandom[
    Module[{data1, data2, numberOfTimeCells1, timeInterval1, testData, alignmentTime, pipeline},

        numberOfTimeCells1 = 5;
        timeInterval1 = 900;

        data1 = ERTMonSimpleTestData[<|"NumberOfEntities" -> 4,
            "NumberOfVariables" -> 3, "TimeInterval" -> timeInterval1,
            "NumberOfTimeCells" -> numberOfTimeCells1,
            "RandomStartTimes" -> False, "VariableFunction" -> "Linear"|>];

        data2 = ERTMonSimpleTestData[<|"NumberOfEntities" -> 3,
            "NumberOfVariables" -> 2, "TimeInterval" -> 300,
            "NumberOfTimeCells" -> 7, "RandomStartTimes" -> False,
            "VariableFunction" -> "Random"|>];

        data2["ComputationSpecification"] = TransformColumns[data2["ComputationSpecification"], "Variable" -> Function["Offset" <> #Variable]];

        data2["EntityAttributes"] =
          TransformColumns[data2["EntityAttributes"],
           "EntityID" -> Function[StringReplace[#EntityID, x : (DigitCharacter ..) :> ToString[ToExpression[x] + 100]]]];

        tbl = TransformColumns[data2["EventRecords"],
           "EntityID" -> Function[StringReplace[#EntityID, x : (DigitCharacter ..) :> ToString[ToExpression[x] + 100]]]];

        tbl = TransformColumns[tbl, "Variable" -> Function["Offset" <> #Variable]];

        tbl = TransformColumns[tbl,
           "ObservationTime" -> Function[#ObservationTime + numberOfTimeCells1 + (numberOfTimeCells1 + 3)*timeInterval1]];

        data2["EventRecords"] = tbl;
        testData = <|
           "EventRecords" -> Join[data1["EventRecords"], data2["EventRecords"]],
           "EntityAttributes" -> Join[data1["EntityAttributes"], data2["EntityAttributes"]],
           "ComputationSpecification" -> Join[data1["ComputationSpecification"], data2["ComputationSpecification"]]
           |>;

        testData["ComputationSpecification"] =
          TransformColumns[testData["ComputationSpecification"],
           {"AggregationFunction" -> Function["Mean"],
            "AggregationIntervalLength" -> Function[2*900]}
          ];

        testData["ComputationSpecification"] = DeleteDuplicates[testData["ComputationSpecification"]];

        alignmentTime = Min[Normal[data2["EventRecords"][All,"ObservationTime"]] - timeInterval1/2];

        pipeline = Fold[
            ERTMonBind,
            ERTMonUnit[],
            {
              ERTMonSetEventRecords[testData["EventRecords"]],
              ERTMonSetEntityAttributes[testData["EntityAttributes"]],
              ERTMonSetComputationSpecification[testData["ComputationSpecification"]],
              ERTMonGroupEntityVariableRecords,
              ERTMonEntityVariableGroupsToTimeSeries[alignmentTime],
              ERTMonAggregateTimeSeries,
              ERTMonMakeContingencyMatrix
            }
          ];
          ERTMonBind[pipeline, ERTMonTakeValue]
    ],
    RandomSeeding -> 78834
  ];

(* 1 *)
VerificationTest[
  Module[{matrix = nonOverlappingPipeline[]},
    Length[ColumnNames[matrix]] > 0 &&
      AllTrue[ColumnNames[matrix], StringStartsQ[#, "Offset"] &] &&
      AllTrue[RowNames[matrix], StringStartsQ[#, "OffsetEntity"] &] &&
      Length[RowNames[matrix]] == 3
  ],
  True,
  TestID -> "Only Offset variables and later-dataset entities survive the aligned pipeline"
]
