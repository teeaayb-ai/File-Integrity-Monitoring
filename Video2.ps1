# File Integrity Monitoring Project
# This script monitors files and checks whether they have been changed or deleted.
# It uses file hashes to identify changes and compares them with saved baseline values.

function Add-FileToBaseline {
# This function adds a file to the baseline by calculating and saving its hash.

    Param(
        [Parameter(Mandatory)]$baselineFilePath,
        [Parameter(Mandatory)]$targetFilePath
    )

    try {
        if ((Test-Path -Path $baselineFilePath) -eq $false) {
            Write-Error -Message "$baselineFilePath does not exist" -ErrorAction Stop
        }

        if ((Test-Path -Path $targetFilePath) -eq $false) {
            Write-Error -Message "$targetFilePath does not exist" -ErrorAction Stop
        }

            $hash = Get-FileHash -Path $targetFilePath

        "$($targetFilePath),$($hash.Hash)" | Add-Content -Path $baselineFilePath -Encoding UTF8

        Write-Output "Entry Successfully Added to Baseline File"
    }
    catch {
        return $_.Exception.Message
    }
}

$baselineFilePath = Join-Path $PSScriptRoot "baselines.csv"
# Set the location where the baseline CSV file will be stored.

# Add-FileToBaseline -baselineFilePath $baselineFilePath -targetFilePath (Join-Path $PSScriptRoot "Files\test1.txt")

# Add-FileToBaseline -baselineFilePath $baselineFilePath -targetFilePath (Join-Path $PSScriptRoot "Files\test.txt")

##Monitor the files
# Check each file against its saved baseline hash.
# Report whether the file has changed, stayed the same, or is missing.

$baselineFiles = Import-Csv -Path $baselineFilePath

foreach ($file in $baselineFiles) {
    if (Test-Path -Path $file.Path) {
        $currentHash = (Get-FileHash -Path $file.Path).Hash

        if ($currentHash -ne $file.Hash) {
            Write-Output "$($file.Path) has changed!"
        }
        else {
            Write-Output "$($file.Path) has not changed."
        }
    }
    else {
        Write-Output "$($file.Path) is not found!"
    }
}