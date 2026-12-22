(* ::Package:: *)

(* ::Section:: *)
(*Package Header*)


BeginPackage["AntonAntonov`MonadicEventRecordsTransformations`DataRetrieval`"];

Begin["`Private`"];

Needs["AntonAntonov`MonadicEventRecordsTransformations`"];

(**************************************************************)
(* WeatherEventRecords.                                       *)
(**************************************************************)

Clear[WeatherEventRecords];

WeatherEventRecords[
  citiesSpec: {{_String, _String}..},
  dateRange:{{_Integer, _Integer, _Integer}, {_Integer, _Integer, _Integer}},
  wProps:{_String..} : {"Temperature"},
  nStations_Integer : 1 ] :=

    Block[{wStations, aWStations, tsData, XXX, eventRecords, entityAttributes, aKnownStations},

      aWStations =
        If[nStations>0,
          wStations = WeatherData[{#, nStations}] & /@ citiesSpec;
          wStations = Map[#[[2]] &, wStations, {2}];
          Join @@ MapThread[AssociationThread[#1, XXX] /. XXX -> #2 &, {wStations, citiesSpec}],
          (*ELSE*)
          AssociationThread[citiesSpec, citiesSpec]
        ];

      tsData = Association @ Flatten@Outer[{#1, #2} -> WeatherData[#1, #2, {dateRange[[1]], dateRange[[2]], "Day"}] &, Keys[aWStations], wProps, 1];

      tsData = DeleteCases[tsData, _Missing];

      If[ !AssociationQ[tsData], Return[$Failed]];

      If[nStations<1,
        tsData = KeyMap[{StringRiffle[#[[1]],"_"], #[[2]]}&, tsData];
        aWStations = KeyMap[StringRiffle[#,"_"]&, aWStations];
      ];

      tsData = Select[tsData, MatchQ[#, _TemporalData | _TimeSeries] &];

      If[ Length[tsData] == 0, Return[$Failed]];

      eventRecords =
          Dataset[ Flatten[#, 1] &@ KeyValueMap[Thread[List[Sequence @@ #1, #2["Times"], QuantityMagnitude @ Normal @ #2["Values"]]] &, tsData] ];

      eventRecords =
          eventRecords[All, AssociationThread[{"EntityID", "Variable", "ObservationTime", "Value"} -> #] &];

      eventRecords =
          eventRecords[All, Join[#, <|"LocationID" -> aWStations[#EntityID][[1]]|>] &];

      eventRecords =
          eventRecords[All, {"EntityID", "LocationID", "ObservationTime", "Variable", "Value"}];

      eventRecords = DeleteMissing[eventRecords, 1, 2];
      eventRecords = eventRecords[Select[NumberQ[#Value] &]];

      entityAttributes =
          Dataset[KeyValueMap[Flatten[{#1, #2[[1]], #2[[-1]]}] &, aWStations]][All, AssociationThread[{"Station", "City", "Country"} -> #] &];

      aKnownStations = Dispatch[Append[Thread[Union@Keys[tsData][[All, 1]] -> True], _String -> False]];

      entityAttributes = entityAttributes[Select[#Station /. aKnownStations &]];

      entityAttributes = PivotFromColumns[Tabular[entityAttributes], {"City", "Country"} -> {"Attribute", "Value"}];
      entityAttributes = RenameColumns[entityAttributes, "Station" -> "EntityID"];

      <| "eventRecords" -> Tabular @ eventRecords, "entityAttributes" -> entityAttributes |>
    ];

End[]; (* `Private` *)

EndPackage[]