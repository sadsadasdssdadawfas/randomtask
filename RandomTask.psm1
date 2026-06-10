$ModuleRoot = $PSScriptRoot

foreach ($Script in (Get-ChildItem -Path (Join-Path $ModuleRoot "Private") -Filter *.ps1)) {
    . $Script.FullName
}

foreach ($Script in (Get-ChildItem -Path (Join-Path $ModuleRoot "Public") -Filter *.ps1)) {
    . $Script.FullName
}