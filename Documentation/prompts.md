
## Refactoring to use `Tabular` instead of `Dataset`

Using the OpenAI's Codex agent with the skill ["wl-tabular-interation"](https://github.com/antononcube/WL-Agent-Skills/tree/main/skills/wl-tabular-migration).

### Refactoring study

```text
I want to refactor the Wolfram Language (WL) code of "./Kernel/MonadicEventRecordsTransformations.wl" to use `Tabular` instead of `Dataset` . The processing of the computation specification should work with both `Dataset` and `Tabular` -- i.e. have `ProcessComputationSpecification[tbl_Tabular] :=...` definition. But in general the computations should be `Tabular`-centric. Tell me your plan first -- do not implement / refactor anything.
```

#### **Answer** 

No changes made. My plan would be:

1. Establish `Tabular` as the canonical table representation in monad context:
   - `"computationSpecification"`, `"eventRecords"`, and `"entityAttributes"` become `Tabular`.
   - Matrix/CSV ingestion constructs named `Tabular` values directly.
   - `WeatherEventRecords` returns `Tabular` values.

2. Add compatibility boundaries:
   - Implement `ProcessComputationSpecification[tbl_Tabular] := …`.
   - Retain `ProcessComputationSpecification[ds_Dataset] := …`, converting the dataset to `Tabular` and delegating to the Tabular definition.
   - Likewise, make `ERTMonSetEventRecords` and `ERTMonSetEntityAttributes` accept both types, normalize them to `Tabular`, and store only `Tabular`.
   - Update `ERTMonProcessComputationSpecification` to accept both and regard a `Tabular` result as success.

3. Redesign the processed specification’s identity:
   - The current processed `Dataset` is keyed by derived IDs such as `Humidity.Mean`, and later code relies on keyed lookup (`compSpec[id, "NormalizationScope"]`).
   - A `Tabular` should instead carry an explicit `"SpecificationID"` column (derived from `"Variable"` and `"AggregationFunction"`), ideally declared as its key column.
   - Introduce small internal access helpers for: column values, row selection, specification lookup by ID, and conversion of a row to an association. This avoids scattering representation-specific access throughout the package.

4. Replace Dataset-query idioms with public Tabular operations:
   - Replace `ds[All, col]`, `Keys[ds[1]]`, `Query[...]`, and association-row transformations with `ColumnKeys`, column/row extraction, and Tabular-compatible row/column operations.
   - Keep the existing downstream association structures for grouped records, time series, normalization cache, and sparse matrices—they are not tabular data and do not need a forced conversion.
   - In particular refactor remapping, grouping, normalization attribute filtering, aggregation-spec iteration, summary boxes, and weather-data preparation.

5. Preserve behavioral contracts:
   - Keep current validation messages, canonical column order, CSV semantics, and failure behavior.
   - Ensure a Dataset input is accepted but produces the new canonical Tabular-based result.
   - Update usage strings, README, and reference notebooks from “dataset” language/examples to “Tabular”; show Dataset input as compatibility support.

6. Add verification cases before and after conversion:
   - `ProcessComputationSpecification` with matrix, CSV, `Dataset`, and `Tabular`.
   - Both setter functions with Dataset and Tabular inputs.
   - An end-to-end weather/event-record flow through grouping, aggregation, normalization, and contingency matrix generation.
   - Equality checks on the resulting time-series keys, normalization values, and contingency matrix values between legacy Dataset inputs and equivalent Tabular inputs.

One implementation decision to settle first: the package’s minimum supported Wolfram version. `Tabular` and related APIs such as `ColumnKeys` are documented as experimental/newer functionality, so the paclet should explicitly require a version that provides them. `Tabular` supports named columns and direct keyed extraction, which fits these tables well. [Wolfram’s Tabular documentation](https://reference.wolfram.com/language/ref/Tabular.html) and [ColumnKeys documentation](https://reference.wolfram.com/language/ref/ColumnKeys.html) are the API baseline I would target.

----

## Testing

```text
I want to make a dozen of different test files for the Wolfram Language (WL) software monad "MonadicEventRecordsTransformations" -- aka ERTMon -- based R test files. 
Study the R file "https://raw.githubusercontent.com/antononcube/ERTMon-R/refs/heads/master/R/SimpleTestDataCreation.R" and make the corresponding WL file "./Kernel/SimpleTestDataCreation.wl".
```

```text
Examine the R test file [https://raw.githubusercontent.com/antononcube/ERTMon-R/refs/heads/master/tests/testthat/test_alignment_specifications.R](https://raw.githubusercontent.com/antononcube/ERTMon-R/refs/heads/master/tests/testthat/test_alignment_specifications.R) and create the corresponding test file in "./Tests".
```