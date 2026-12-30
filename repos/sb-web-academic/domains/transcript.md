# Primary transcript

<!-- migrated from old map 2026-12-16; add `commit:` after verifying against code -->

- `Transcript/TranscriptPrint.aspx` and `Transcript/TranscriptPrintFormat2.aspx` use `TranscriptService.LoadTranscriptData` for Thai primary reports.
- `Transcript/TranscriptPrintEng.aspx` prints the English primary report. Its summary uses the same transfer-weight and average rules in `TranscriptService`.
- `Transcript/TranscriptMain.aspx` (ปพ.1 main page): `InitialControl()` builds the level range rows (Range1/2/3 by name or `MasterLevelNames.GetRange(MasterCode)`); `SubLevel` can be empty, so use null-safe `StartsWith` for prefix checks.
