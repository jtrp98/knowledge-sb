# ปพ.7 (BP7)

<!-- migrated from old map 2026-12-16; add `commit:` after verifying against code -->

- `grade/BP7Print.aspx` is the main Thai ปพ.7 page. Inline JS `applyGradeLabelAlign` / `alignGradeToMonth` place the ผลการเรียน / ความประพฤติ labels and values. They use visible rows only. The left content option aligns the labels with `#line2` (ID / passport number).
- `grade/BP7Print2.aspx`, `grade/BP7Print3.aspx`: static grid layout with no JS position math. `grade/BP7PrintEN.aspx`: the grade/behavior block is commented out (shows a GPA line). `grade/BP7/Print1.aspx`: no behavior section.
