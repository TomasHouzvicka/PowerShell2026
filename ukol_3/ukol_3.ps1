& {
    $ErrorActionPreference = 'Stop'

    Set-Alias -Name np -Value notepad.exe -Scope Global
    Set-Alias -Name ct -Value control.exe -Scope Global

    # Záloha obou aliasů do JSON a XML
    $aliasy = Get-Alias -Name np, ct -Scope Global | Select-Object Name, Definition
    $aliasy | ConvertTo-Json | Set-Content -LiteralPath .\aliasy.json -Encoding UTF8
    $aliasy | Export-Clixml -LiteralPath .\aliasy.xml -Encoding UTF8

    # První průchod obnoví aliasy z JSON, druhý z XML
    foreach ($format in 'JSON', 'XML') {
        Remove-Item -LiteralPath 'Alias:np', 'Alias:ct'

        if ($format -eq 'JSON') {
            $zaznamy = Get-Content -LiteralPath .\aliasy.json -Raw -Encoding UTF8 | ConvertFrom-Json
        } else {
            $zaznamy = Import-Clixml -LiteralPath .\aliasy.xml
        }

        foreach ($zaznam in $zaznamy) {
            Set-Alias -Name $zaznam.Name -Value $zaznam.Definition -Scope Global
        }

        Write-Host "Po obnovení z $format"
        Get-Alias -Name np, ct -Scope Global | Format-Table Name, Definition | Out-Host
    }
}