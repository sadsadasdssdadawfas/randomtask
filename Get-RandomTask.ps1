<#
.SYNOPSIS
    Tagastab JSON failist juhuslikke programmeerimise ülesandeid.
.PARAMETER Topic
    Filtreeri teema järgi (loops, functions, strings, files, OOP, arrays, objects).
.PARAMETER MinDifficulty
    Minimaalne raskusaste (1-5).
.PARAMETER MaxDifficulty
    Maksimaalne raskusaste (1-5).
.PARAMETER Count
    Mitu ülesannet tagastatakse.
.PARAMETER AsText
    Väljastab ülesande ilusa konsoolitekstina.
.PARAMETER IncludeHint
    Kuvab koos -AsText lülitiga ka vihje.
#>
function Get-RandomTask {
    [CmdletBinding()]
    param (
        [ValidateSet('loops', 'functions', 'strings', 'files', 'OOP', 'arrays', 'objects')]
        [string]$Topic,

        [ValidateRange(1, 5)]
        [int]$MinDifficulty = 1,

        [ValidateRange(1, 5)]
        [int]$MaxDifficulty = 5,

        [ValidateRange(1, 100)]
        [int]$Count = 1,

        [switch]$AsText,
        [switch]$IncludeHint,

        [string]$Path
    )

    if (-not $Path) {
        $Path = Join-Path $PSScriptRoot "..\Data\tasks.json"
    }

    $AllTasks = Get-TaskData -Path $Path
    if (-not $AllTasks) { return }

    # Filtreerimine
    $FilteredTasks = $AllTasks | Where-Object {
        $Match = $true
        if ($Topic) {
            $Match = $Match -and ($_.Topic -eq $Topic)
        }
        $Match = $Match -and ($_.Difficulty -ge $MinDifficulty) -and ($_.Difficulty -le $MaxDifficulty)
        $Match
    }

    if ($FilteredTasks.Count -eq 0 -or $null -eq $FilteredTasks) {
        Write-Warning "Ühtegi ülesannet antud filtritega ei leitud."
        return
    }

    # Juhuslik valik
    $SelectedTasks = $FilteredTasks | Get-Random -Count $Count

    # Väljund
    foreach ($RawTask in $SelectedTasks) {
        $Normalized = Normalize-Task -InputObject $RawTask

        if ($AsText) {
            $TextOutput = @"
==================================================
ÜLESANNE: $($Normalized.Title) [Teema: $($Normalized.Topic)]
Raskusaste: $($Normalized.Difficulty)/5 | Aeg: $($Normalized.EstimatedTimeMin) min
--------------------------------------------------
$($Normalized.Task)

"@
            if ($Normalized.OutputExample) {
                $TextOutput += "Oodatav väljund:`n$($Normalized.OutputExample)`n"
            }
            if ($IncludeHint -and $Normalized.Hint) {
                $TextOutput += "`nVihje: $($Normalized.Hint)`n"
            }
            $TextOutput += "--------------------------------------------------`nAutor: $($Normalized.Author)`n"
            
            Write-Output $TextOutput
        }
        else {
            Write-Output $Normalized
        }
    }
}