# harness-verify.ps1 - Harness template integrity verification (Windows PowerShell)
# Usage: .\harness-verify.ps1

$ErrorActionPreference = "Continue"
$ERRORS = 0
$CHECKS = 0

function Write-ColorOutput($ForegroundColor) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    if ($args) {
        Write-Output $args
    }
    $host.UI.RawUI.ForegroundColor = $fc
}

function Check-File {
    param([string]$Path)
    $script:CHECKS++
    if (Test-Path $Path) {
        Write-ColorOutput Green "OK: $Path"
    } else {
        Write-ColorOutput Red "MISSING: $Path"
        $script:ERRORS++
    }
}

function Check-Dir {
    param([string]$Path)
    $script:CHECKS++
    if (Test-Path $Path) {
        Write-ColorOutput Green "OK: $Path\"
    } else {
        Write-ColorOutput Red "MISSING: $Path"
        $script:ERRORS++
    }
}

Write-Output ""
Write-Output "=================================================="
Write-Output "  Harness Template Integrity Verification"
Write-Output "=================================================="
Write-Output ""

Write-ColorOutput Yellow "[1/7] Steering Files"
Check-File ".antigravity\steering\java-engineering-standards.md"
Check-File ".antigravity\steering\testing-quality-standards.md"
Check-File ".antigravity\steering\api-doc-sync-protocol.md"
Check-File ".antigravity\steering\ai-collaboration-protocol.md"
Check-File ".antigravity\steering\project-lifecycle.md"
Write-Output ""

Write-ColorOutput Yellow "[2/7] Hook Configurations"
Check-File ".antigravity\hooks\api-doc-sync-check.json"
Check-File ".antigravity\hooks\layer-constraint-check.json"
Check-File ".antigravity\hooks\test-coverage-reminder.json"
Check-File ".antigravity\hooks\maven-profile-check.json"
Write-Output ""

Write-ColorOutput Yellow "[3/7] Maven Build Configuration"
Check-File "pom.xml"
Check-File "config\checkstyle\checkstyle.xml"
Check-File "config\checkstyle\checkstyle-strict.xml"
Check-File "config\spotbugs\exclude.xml"
Write-Output ""

Write-ColorOutput Yellow "[4/7] CI/CD Configuration"
Check-File ".github\workflows\ci-verify.yml"
Write-Output ""

Write-ColorOutput Yellow "[5/7] harness-collab Document System"
Check-File "harness-collab\README.md"
Check-File "harness-collab\AGENTS.md"
Check-File "harness-collab\func.md"
Check-Dir  "harness-collab\01-product-specs\templates"
Check-File "harness-collab\01-product-specs\templates\product-spec-template.md"
Check-Dir  "harness-collab\02-design-docs\templates"
Check-File "harness-collab\02-design-docs\templates\design-doc-template.md"
Check-Dir  "harness-collab\03-exec-plans\templates"
Check-File "harness-collab\03-exec-plans\templates\exec-plan-template.md"
Check-Dir  "harness-collab\04-api-docs\templates"
Check-File "harness-collab\04-api-docs\templates\api-doc-template.md"
Check-File "harness-collab\05-methodology\architecture-constraints.md"
Check-File "harness-collab\05-methodology\dev-workflow.md"
Check-File "harness-collab\05-methodology\ai-delivery-playbook.md"
Check-File "harness-collab\06-adapters\bootstrap-guide.md"
Check-File "harness-collab\06-adapters\retrofit-guide.md"
Write-Output ""

Write-ColorOutput Yellow "[6/7] Root Documents"
Check-File "README.md"
Check-File "AGENTS.md"
Write-Output ""

Write-ColorOutput Yellow "[7/7] Steering Metadata Verification (inclusion: auto)"
$STEERING_COUNT = 0
Get-ChildItem ".antigravity\steering\*.md" | ForEach-Object {
    $script:CHECKS++
    if (Select-String -Path $_.FullName -Pattern "inclusion: auto" -Quiet) {
        Write-ColorOutput Green "OK: $($_.FullName) contains inclusion: auto"
        $script:STEERING_COUNT++
    } else {
        Write-ColorOutput Red "FAIL: $($_.FullName) missing inclusion: auto"
        $script:ERRORS++
    }
}
Write-Output ""

Write-Output "=================================================="
if ($ERRORS -eq 0) {
    Write-ColorOutput Green "VERIFICATION PASSED! $CHECKS checks completed, all passed."
    Write-ColorOutput Green "   Steering files: $STEERING_COUNT (all contain inclusion: auto)"
    Write-Output ""
    Write-Output "Harness template is ready for use."
    Write-Output "Open the workspace root in your AI assistant to begin regulated development."
} else {
    Write-ColorOutput Red "VERIFICATION FAILED! $CHECKS checks completed, $ERRORS issues found."
    Write-Output ""
    Write-Output "Please fix the missing files and re-run verification."
    exit 1
}
Write-Output "=================================================="
Write-Output ""
