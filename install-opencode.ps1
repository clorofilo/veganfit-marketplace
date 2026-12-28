# Instala el MCP de VeganFit y el skill veganfit-nutri en opencode (Windows).
#   irm https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.ps1 | iex
# Sin "exit": con iex cerraría la ventana de PowerShell.
& {
    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $base = if ($env:VEGANFIT_RAW_BASE) { $env:VEGANFIT_RAW_BASE } else { 'https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main' }
    $url = 'https://veganfit.es/mcp/'
    $root = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $HOME '.config' }
    $dir = Join-Path $root 'opencode'
    $utf8 = New-Object Text.UTF8Encoding($false)

    $token = $env:VEGANFIT_TOKEN
    if (-not $token) {
        # Read-Host no deja lo escrito en el historial
        $secure = Read-Host 'Pega tu token de VeganFit (no se verá) y pulsa Intro' -AsSecureString
        $token = (New-Object Net.NetworkCredential('', $secure)).Password
    }
    $token = $token -replace '\s', ''
    if ($token -cnotmatch '^vfmcp_[A-Za-z0-9_-]{43}$') { throw 'Eso no parece un token de VeganFit (empieza por vfmcp_).' }

    $skillDir = Join-Path $dir 'skills/veganfit-nutri'
    New-Item -ItemType Directory -Force -Path $skillDir | Out-Null
    [IO.File]::WriteAllText((Join-Path $dir 'veganfit-token'), $token, $utf8)
    # -OutFile guarda los bytes tal cual: los acentos no se estropean
    Invoke-WebRequest -UseBasicParsing -Uri "$base/plugins/veganfit-nutri/skills/veganfit-nutri/SKILL.md" -OutFile (Join-Path $skillDir 'SKILL.md')
    Write-Host "Skill instalado en $skillDir"

    $file = Join-Path $dir 'opencode.json'
    $entry = [pscustomobject]@{ type = 'remote'; url = $url; oauth = $false; headers = [pscustomobject]@{ Authorization = 'Bearer {file:./veganfit-token}' } }
    $text = if (Test-Path $file) { [IO.File]::ReadAllText($file) } else { '' }
    if ($text.Trim()) {
        try { $config = $text | ConvertFrom-Json } catch {
            throw "No puedo leer $file (¿tiene comentarios?). Añade a mano la conexión: https://github.com/clorofilo/veganfit-marketplace#opencode"
        }
        Copy-Item $file "$file.bak" -Force
    } else {
        $config = [pscustomobject]@{ '$schema' = 'https://opencode.ai/config.json' }
    }
    if (-not $config.PSObject.Properties['mcp']) { $config | Add-Member -NotePropertyName mcp -NotePropertyValue ([pscustomobject]@{}) }
    $target = if ($config.mcp.PSObject.Properties['servers']) { $config.mcp.servers } else { $config.mcp }
    $target | Add-Member -NotePropertyName veganfit -NotePropertyValue $entry -Force
    [IO.File]::WriteAllText($file, ($config | ConvertTo-Json -Depth 32), $utf8)
    Write-Host "Conexión añadida a $file"

    $check = if ($env:VEGANFIT_CHECK_URL) { $env:VEGANFIT_CHECK_URL } else { $url }
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $check -Method Post -ContentType 'application/json' -TimeoutSec 20 `
            -Headers @{ Authorization = "Bearer $token"; Accept = 'application/json, text/event-stream' } `
            -Body '{"jsonrpc":"2.0","id":1,"method":"ping"}' | Out-Null
        Write-Host 'Token comprobado. Abre opencode y escribe: lista mis clientes'
    } catch {
        $status = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
        if ($status -eq 401) { Write-Warning 'Instalado, pero VeganFit rechaza el token (caducado, revocado o mal copiado). Pide otro y repite.' }
        else { Write-Warning "Instalado, pero no he podido comprobar el token ($status). Prueba en opencode: lista mis clientes" }
    }
}
