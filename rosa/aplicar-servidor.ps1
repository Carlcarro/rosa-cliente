# Pone el servidor y la clave de ROSA en libs/hbb_common/src/config.rs (lo ejecuta GitHub Actions)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot
$srv  = Get-Content (Join-Path $PSScriptRoot 'servidor.json') -Raw | ConvertFrom-Json
$cfg  = Join-Path $raiz 'libs/hbb_common/src/config.rs'
$t = [IO.File]::ReadAllText($cfg)
$cambios = @(
    @('(?m)^pub const RENDEZVOUS_SERVERS: &\[&str\] = &\[.*\];', "pub const RENDEZVOUS_SERVERS: &[&str] = &[`"$($srv.host)`"];"),
    @('(?m)^pub const RS_PUB_KEY: &str = ".*";',                 "pub const RS_PUB_KEY: &str = `"$($srv.key)`";")
)
foreach ($c in $cambios) {
    if ([regex]::Matches($t, $c[0]).Count -ne 1) { throw "config.rs ha cambiado, no encuentro: $($c[0])" }
    $t = [regex]::Replace($t, $c[0], $c[1])
}
[IO.File]::WriteAllText($cfg, $t)
Write-Host "Servidor incluido: $($srv.host)"