<#
.SYNOPSIS
 Device Health Analyzer (DHA)

.DESCRIPTION
    Main entry point for Device Health Analyzer.

.VERSION
    1.0.0

.AUTHOR
    Richard Rex J

.NOTES
    GitHub:
#>

#Requires -Version 5.1

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

#region Global Variables

$Script:DHARoot = Split-Path -Parent $MyInvocation.MyCommand.Path

$Script:ModuleRoot = Join-Path $DHARoot "Modules"

$Script:ConfigRoot = Join-Path $DHARoot "Config"

$Script:LogRoot = Join-Path $DHARoot "Logs"

$Script:ReportRoot = Join-Path $DHARoot "Reports"

#endregion

#region Banner

function Show-DHABanner {

    Clear-Host

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "      Enterprise Device Health Analyzer (DHA)" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Version : 1.0.0"
    Write-Host "Author  : Richard Rex J"
    Write-Host "Started : $(Get-Date)"
    Write-Host ""

}

#endregion

#region Module Loader

function Import-DHAModules {

    $Modules = @(
        "Core\DHA.Models.psm1",
        "Core\DHA.Logging.psm1",
        "Core\DHA.Console.psm1",
        "Core\DHA.Utilities.psm1",
        "Core\DHA.Score.psm1",

        "Windows\DHA.Windows.psm1",
        "SCCM\DHA.SCCM.psm1",
        "Intune\DHA.Intune.psm1",
        "WorkspaceOne\DHA.WorkspaceOne.psm1",

        "Reporting\DHA.Reporting.psm1",
        "Remediation\DHA.Remediation.psm1"
    )

    foreach ($Module in $Modules) {

        $Path = Join-Path $ModuleRoot $Module

        if (Test-Path $Path) {

            Import-Module $Path -Force

        }
        else {

            Write-Warning "$Module not found."

        }

    }

}

#endregion

#region Framework

function Initialize-DHA {

    New-Item -ItemType Directory -Force -Path $LogRoot | Out-Null
    New-Item -ItemType Directory -Force -Path $ReportRoot | Out-Null

    $Global:DHA = [ordered]@{

        Version = "1.0.0"

        StartTime = Get-Date

        Results = New-Object System.Collections.ArrayList

        Errors = New-Object System.Collections.ArrayList

        Warnings = New-Object System.Collections.ArrayList

        Device = $env:COMPUTERNAME

    }

}

#endregion

#region Main

try {

    Show-DHABanner

    Initialize-DHA

    Import-DHAModules

    Write-Host ""
    Write-Host "Loading configuration..." -ForegroundColor Green

    Initialize-Logging

    Write-DHALog "Framework initialized." "INFO"

    Write-Host ""
    Write-Host "Starting Device Analysis..." -ForegroundColor Cyan
    Write-Host ""

    Invoke-WindowsHealth

    Invoke-SCCMHealth

    Invoke-IntuneHealth

    Invoke-WorkspaceOneHealth

    Calculate-HealthScore

    Export-HTMLReport

    Export-JSONReport

    Export-CSVReport

    Stop-Logging

    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Green
    Write-Host "Analysis Complete" -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Green
    Write-Host ""

}
catch {

    Write-Host ""
    Write-Host "Fatal Error" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red

}

#endregion
