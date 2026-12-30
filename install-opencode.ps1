# Instala el MCP de VeganFit y los skills veganfit-nutri, veganfit-rutinas y veganfit-cliente en opencode (Windows).
#   irm https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.ps1 | iex
# Por defecto se entra con la cuenta de VeganFit (OAuth). Con $env:VEGANFIT_MODE='token' usa un token personal.
# Sin "exit": con iex cerraría la ventana de PowerShell.
& {
    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $base = if ($env:VEGANFIT_RAW_BASE) { $env:VEGANFIT_RAW_BASE } else { 'https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main' }
    $url = 'https://veganfit.es/mcp'
    $root = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $HOME '.config' }
    $dir = Join-Path $root 'opencode'
    $utf8 = New-Object Text.UTF8Encoding($false)

    $mode = if ($env:VEGANFIT_MODE) { $env:VEGANFIT_MODE } else { 'oauth' }
    if ($mode -cnotin 'oauth', 'token') { throw 'VEGANFIT_MODE solo puede ser oauth o token.' }
    if ($mode -ceq 'token') {
        $token = $env:VEGANFIT_TOKEN
        if (-not $token) {
            # Read-Host no deja lo escrito en el historial
            $secure = Read-Host 'Pega tu token de VeganFit (no se verá) y pulsa Intro' -AsSecureString
            $token = (New-Object Net.NetworkCredential('', $secure)).Password
        }
        $token = $token -replace '\s', ''
        if ($token -cnotmatch '^vfmcp_[A-Za-z0-9_-]{43}$') { throw 'Eso no parece un token de VeganFit (empieza por vfmcp_).' }
    }

    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $tokenFile = Join-Path $dir 'veganfit-token'
    if ($mode -ceq 'token') { [IO.File]::WriteAllText($tokenFile, $token, $utf8) }
    foreach ($skill in 'veganfit-nutri', 'veganfit-rutinas', 'veganfit-cliente') {
        $skillDir = Join-Path $dir "skills/$skill"
        New-Item -ItemType Directory -Force -Path $skillDir | Out-Null
        # -OutFile guarda los bytes tal cual: los acentos no se estropean
        Invoke-WebRequest -UseBasicParsing -Uri "$base/plugins/veganfit-nutri/skills/$skill/SKILL.md" -OutFile (Join-Path $skillDir 'SKILL.md')
        Write-Host "Skill instalado en $skillDir"
    }

    $file = Join-Path $dir 'opencode.json'
    $entry = [pscustomobject]@{ type = 'remote'; url = $url }
    if ($mode -ceq 'token') {
        $entry | Add-Member -NotePropertyName oauth -NotePropertyValue $false
        $entry | Add-Member -NotePropertyName headers -NotePropertyValue ([pscustomobject]@{ Authorization = 'Bearer {file:./veganfit-token}' })
    }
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

    if ($mode -ceq 'oauth') {
        if (Test-Path $tokenFile) { Write-Host "Ya no se usa el token guardado en ${tokenFile}: puedes borrarlo." }
        Write-Host 'Falta un paso. Entra con tu cuenta de VeganFit ejecutando:  opencode mcp auth veganfit'
        return
    }

    $check = if ($env:VEGANFIT_CHECK_URL) { $env:VEGANFIT_CHECK_URL } else { $url }
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $check -Method Post -ContentType 'application/json' -TimeoutSec 20 `
            -Headers @{ Authorization = "Bearer $token"; Accept = 'application/json, text/event-stream' } `
            -Body '{"jsonrpc":"2.0","id":1,"method":"ping"}' | Out-Null
        Write-Host 'Token comprobado. Abre opencode y pregunta: ¿qué puedo hacer en VeganFit?'
    } catch {
        $status = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
        if ($status -eq 401) { Write-Warning 'Instalado, pero VeganFit rechaza el token (caducado, revocado o mal copiado). Pide otro y repite.' }
        else { Write-Warning "Instalado, pero no he podido comprobar el token ($status). Prueba en opencode: ¿qué puedo hacer en VeganFit?" }
    }
}
