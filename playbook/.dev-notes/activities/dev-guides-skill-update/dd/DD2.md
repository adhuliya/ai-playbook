# DD2: Portable skill-owned lookup

Place a Bash script in the dev-guides skill so user-asset sync carries it. Search to filesystem root without Git checks, tolerate unreadable parents, group identical guides, and emit guide contents and covered input paths. Default to `.`; present relative guide locations and add absolute locations with `-v`. Handle recoverable failures quietly with concise outcome messages and zero status. Use `--trace` for lookup attempts and access issues, and `--help` for options. See DC01 and DC02 (RU1.1–RU1.3).
