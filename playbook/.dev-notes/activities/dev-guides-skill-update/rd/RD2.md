# RD2: Nearest guide lookup

Find the nearest applicable readable guide across parent and module homes up to the filesystem root, without Git checks. Default to `.` when no paths are given. Silently handle permission issues and other recoverable errors, report outcomes concisely, and return zero for handled outcomes. Print each guide's location relative to its guide home and full content once with all requested paths it covers; `-v` also includes its absolute location. Work on macOS and Linux. Revised by RU1.1–RU1.3.

DD: DD1, DD2
TC: TC1 (M1), TC2 (M1), TC3 (M1), TC5 (M2), TC6 (M3)
