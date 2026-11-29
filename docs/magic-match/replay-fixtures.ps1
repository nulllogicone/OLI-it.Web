# Replays SQL fixtures in session-scoped tempdb objects on the local SQL Server instance.
$server = '(localdb)\MSSQLLocalDB'

$ErrorActionPreference = 'Stop'
$fixtures = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'fixtures.v1.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$sqlDirectory = Join-Path (Split-Path -Parent $PSScriptRoot) 'sql'
$sql = [Collections.Generic.List[string]]::new()

$sql.Add(@'
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
CREATE TABLE #Code (CodeGuid uniqueidentifier PRIMARY KEY);
CREATE TABLE #Angler (AnglerGuid uniqueidentifier PRIMARY KEY);
CREATE TABLE #Ringe (CodeGuid uniqueidentifier NOT NULL, NetzGuid uniqueidentifier NOT NULL,
    KnotenGuid uniqueidentifier NOT NULL, BaumGuid uniqueidentifier NULL, ZweigGuid uniqueidentifier NULL,
    OLIs int NOT NULL, [Get] int NOT NULL);
CREATE TABLE #Löcher (AnglerGuid uniqueidentifier NULL, NetzGuid uniqueidentifier NOT NULL,
    KnotenGuid uniqueidentifier NOT NULL, BaumGuid uniqueidentifier NULL, ZweigGuid uniqueidentifier NULL,
    ILOs int NOT NULL, Fit int NOT NULL);
CREATE TABLE #Spiegel (CodeGuid uniqueidentifier NOT NULL, AnglerGuid uniqueidentifier NOT NULL,
    [status] nvarchar(50) NULL, zeit datetime NULL DEFAULT GETDATE(), gelesen datetime NULL,
    PRIMARY KEY (CodeGuid, AnglerGuid));
GO
'@)
# Take the versioned procedure definitions. Change only the declaration, call target and table identifiers
# so the original predicate and reconciliation operate exclusively on this session's synthetic rows.
foreach ($name in 'beissen', 'fischen') {
    $original = Get-Content -LiteralPath (Join-Path $sqlDirectory "$name.sql") -Raw -Encoding UTF8
    $definition = [regex]::Match($original, '(?ims)^ALTER\s+PROCEDURE\s+.*$')
    if (!$definition.Success) { throw "Procedure definition missing: $name" }
    $body = $definition.Value -replace '(?i)^ALTER\s+PROCEDURE\s+\[oli\]\.\[\w+\]', "CREATE PROCEDURE #$name"
    $body = $body -replace '(?i)\[oli\]\.beissen\b', '#beissen'
    $body = $body -replace '(?i)\b(Ringe|Löcher|Spiegel|Code|Angler)\b', '#$1'
    # Preserve temp table casing in case tempdb has a case-sensitive collation.
    foreach ($table in 'Ringe', 'Löcher', 'Spiegel', 'Code', 'Angler') {
        $body = $body -replace "(?i)#$table\b", "#$table"
    }
    $sql.Add($body)
    $sql.Add('GO')
}

$identifiers = @{}
function Get-SqlGuid($symbol) {
    if ($null -eq $symbol) { return 'NULL' }
    if ($symbol -eq '*') { return "'$([Guid]::Empty)'" }
    if (!$identifiers.ContainsKey($symbol)) {
        $identifiers[$symbol] = [Guid]::NewGuid()
    }
    return "'$($identifiers[$symbol])'"
}
function Add-Markings($kind, $owner, $markings) {
    foreach ($marking in $markings) {
        $coordinate = $fixtures.coordinates.($marking[0])
        if ($null -eq $coordinate) { throw "Unknown coordinate $($marking[0])" }
        $coordinateValues = ($coordinate | ForEach-Object { Get-SqlGuid $_ }) -join ','
        $sql.Add("INSERT INTO #$kind VALUES ($owner,$coordinateValues,$([int]$marking[1]),$([int]$marking[2]));")
    }
}

foreach ($case in $fixtures.pairCases) {
    $code = Get-SqlGuid 'C1'
    $angler = Get-SqlGuid 'A1'
    Add-Markings 'Ringe' $code $case.rings
    Add-Markings 'Löcher' $angler $case.holes
    $sql.Add(@"
DECLARE @actual int;
EXEC @actual = #beissen $code, $angler;
IF @actual <> $([int]$case.expectedReturn)
BEGIN
    DECLARE @message nvarchar(200) = CONCAT(N'$($case.id) expected $($case.expectedReturn), got ', @actual);
    THROW 50000, @message, 1;
END;
DELETE FROM #Ringe;
DELETE FROM #Löcher;
GO
"@)
}
foreach ($case in $fixtures.reconciliationCases) {
    foreach ($entry in $case.codes.PSObject.Properties) {
        $code = Get-SqlGuid $entry.Name
        $sql.Add("INSERT INTO #Code VALUES ($code);")
        Add-Markings 'Ringe' $code $entry.Value
    }
    foreach ($entry in $case.anglers.PSObject.Properties) {
        $angler = Get-SqlGuid $entry.Name
        $sql.Add("INSERT INTO #Angler VALUES ($angler);")
        Add-Markings 'Löcher' $angler $entry.Value
    }
    foreach ($pair in $case.initialPairs) {
        $code = Get-SqlGuid $pair[0]
        $angler = Get-SqlGuid $pair[1]
        $sql.Add("INSERT INTO #Spiegel VALUES ($code,$angler,N'existing','20000101','20000102');")
    }
    $code = Get-SqlGuid $case.arguments[0]
    $angler = Get-SqlGuid $case.arguments[1]
    $sql.Add("EXEC #fischen $code, $angler;")
    $sql.Add("IF (SELECT COUNT(*) FROM #Spiegel) <> $($case.expectedPairs.Count) THROW 50000, N'$($case.id): catch count', 1;")
    $sql.Add("IF (SELECT COUNT(*) FROM #Spiegel WHERE [status] = N'existing') <> $($case.expectedRetainedMetadata.Count) THROW 50000, N'$($case.id): retained count', 1;")
    foreach ($pair in $case.expectedPairs) {
        $code = Get-SqlGuid $pair[0]
        $angler = Get-SqlGuid $pair[1]
        $retained = @($case.expectedRetainedMetadata | Where-Object { $_[0] -eq $pair[0] -and $_[1] -eq $pair[1] }).Count -gt 0
        $metadata = if ($retained) { "[status] = N'existing' AND zeit = '20000101' AND gelesen = '20000102'" }
                    else { '[status] IS NULL AND zeit IS NOT NULL AND gelesen IS NULL' }
        $sql.Add("IF NOT EXISTS (SELECT 1 FROM #Spiegel WHERE CodeGuid = $code AND AnglerGuid = $angler AND $metadata) THROW 50000, N'$($case.id): $($pair -join '/') or metadata', 1;")
    }
    $sql.Add('DELETE FROM #Spiegel; DELETE FROM #Ringe; DELETE FROM #Löcher; DELETE FROM #Code; DELETE FROM #Angler;')
}
$sql.Add("PRINT 'Passed $($fixtures.pairCases.Count) pair and $($fixtures.reconciliationCases.Count) reconciliation fixtures.';")
$path = [IO.Path]::GetTempFileName()
try {
    [IO.File]::WriteAllLines($path, $sql, [Text.Encoding]::Unicode)
    & sqlcmd -S $Server -E -C -d tempdb -b -i $path
    if ($LASTEXITCODE -ne 0) { throw "SQL fixture replay failed (sqlcmd exit $LASTEXITCODE)." }
}
finally {
    Remove-Item -LiteralPath $path
}
