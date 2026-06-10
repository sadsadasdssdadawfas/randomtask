function Get-TaskData {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    if (-not (Test-Path -Path $Path)) {
        Throw "Viga: Andmefaili ei leitud asukohast: $Path"
    }

    try {
        $JsonContent = Get-Content -Raw -Path $Path -Encoding UTF8
        $Data = $JsonContent | ConvertFrom-Json
        return $Data
    }
    catch {
        Throw "Viga JSON faili lugemisel või parsimisel: $_"
    }
}