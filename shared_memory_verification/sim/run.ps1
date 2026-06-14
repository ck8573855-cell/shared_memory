param(
    [ValidateSet("sanity_fac","wifi_split","bt_split","interface_switch","simultaneous_rw","reset_during_write","fifo_stress_cdc","regression")]
    [string]$Test = "sanity_fac"
)

$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

$Vlog = Get-Command vlog -ErrorAction SilentlyContinue
$Vsim = Get-Command vsim -ErrorAction SilentlyContinue

if (-not $Vlog -or -not $Vsim) {
    Write-Host "ModelSim/Questa not found in PATH."
    Write-Host ""
    Write-Host "Manual steps:"
    Write-Host "  vlib work"
    Write-Host "  vlog -sv +incdir+rtl -f sim/filelist.f"
    Write-Host "  vsim -c shared_memory_tb +TEST=$Test -do `"run -all; quit -f`""
    exit 1
}

if (-not (Test-Path work)) { vlib work }

vlog -sv +incdir+rtl -f sim/filelist.f
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

vsim -c shared_memory_tb "+TEST=$Test" -do "run -all; quit -f"
exit $LASTEXITCODE
