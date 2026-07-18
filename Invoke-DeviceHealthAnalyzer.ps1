<#
.SYNOPSIS
 Device Health Analyzer (DHA)

.DESCRIPTION
    Main entry point for Device Health Analyzer.

.VERSION
    1.0.0

.AUTHOR
    Richard Rex

.NOTES
    GitHub:
#>

#Requires -Version 5.1

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

#region Global Variables

$Script:EDHARoot = Split-Path -Parent $MyInvocation.MyCommand.Path

$Script:ModuleRoot = Join-Path $EDHARoot "Modules"

$Script:ConfigRoot = Join-Path $EDHARoot "Config"

$Script:LogRoot = Join-Path $EDHARoot "Logs"

$Script:ReportRoot = Join-Path $EDHARoot "Reports"

#endregion

#region Banner

function Show-EDHABanner {

    Clear-Host

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "      Enterprise Device Health Analyzer (EDHA)" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Version : 1.0.0"
    Write-Host "Author  : Richard Rex"
    Write-Host "Started : $(Get-Date)"
    Write-Host ""

}

#endregion

#region Module Loader

function Import-EDHAModules {

    $Modules = @(
        "Core\EDHA.Models.psm1",
        "Core\EDHA.Logging.psm1",
        "Core\EDHA.Console.psm1",
        "Core\EDHA.Utilities.psm1",
        "Core\EDHA.Score.psm1",

        "Windows\EDHA.Windows.psm1",
        "SCCM\EDHA.SCCM.psm1",
        "Intune\EDHA.Intune.psm1",
        "WorkspaceOne\EDHA.WorkspaceOne.psm1",

        "Reporting\EDHA.Reporting.psm1",
        "Remediation\EDHA.Remediation.psm1"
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

function Initialize-EDHA {

    New-Item -ItemType Directory -Force -Path $LogRoot | Out-Null
    New-Item -ItemType Directory -Force -Path $ReportRoot | Out-Null

    $Global:EDHA = [ordered]@{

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

    Show-EDHABanner

    Initialize-EDHA

    Import-EDHAModules

    Write-Host ""
    Write-Host "Loading configuration..." -ForegroundColor Green

    Initialize-Logging

    Write-EDHALog "Framework initialized." "INFO"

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
