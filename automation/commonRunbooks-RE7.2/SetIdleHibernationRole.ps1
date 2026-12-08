<#
.version 1.1.0
.AUTHOR Chris Langford
.SYNOPSIS
    Assigns the "VM Idle Self Hibernate" custom role to a virtual machine's own
    system-assigned managed identity, scoped to that one machine.

.DESCRIPTION
    An Azure Automation runbook. It is started by an Event Grid subscription on the
    Azure Resource Notifications system topic, so it runs within a minute or two of a
    machine being created, and it can also be started by hand for a machine that was
    built before this automation existed.

    It only acts on a machine that carries the tag IdleHibernate = Enabled and has a
    system-assigned identity. Anything else is logged and skipped.

    It is safe to run repeatedly. Microsoft.ResourceNotifications.Resources.CreatedOrUpdated
    fires on every update to a machine, not only on creation, so most runs find the role
    already assigned and do nothing.

    Runtime: PowerShell 5.1. Not 7.x - a PowerShell 7 runbook started from a webhook
    mangles the webhook input into invalid JSON, which is exactly how Event Grid starts
    this one. See automation/README.md.

    Identity: the Automation account's own system-assigned identity, which must hold
    Role Based Access Control Administrator at the scope where machines are built.

.PARAMETER WebhookData
    Supplied by Automation when the runbook is started from a webhook. Its RequestBody is
    the Event Grid array. Leave empty when running by hand.

.PARAMETER VmResourceId
    One machine's full resource ID, for running by hand. Ignored when WebhookData is given.

.PARAMETER RoleDefinitionGuid
    The GUID of the custom role to assign. Defaults to "VM Idle Self Hibernate".

.PARAMETER TagName
.PARAMETER TagValue
    The tag that opts a machine in. Defaults to IdleHibernate = Enabled.

.PARAMETER SubscriptionVariableName
    The name of an Automation account variable holding the subscription ID to sign in
    against. Defaults to SubscriptionId. The tenant has more than one subscription, so
    without this Connect-AzAccount -Identity picks the first one it is handed and warns
    about it. Set the variable to '' or pass '' here to accept whatever it picks.

.NOTES
    The machine never assigns itself this role. That would need the machine's own identity
    to hold Microsoft.Authorization/roleAssignments/write, which is a worse privilege
    escalation than giving it to coaches. This runbook is the actor and holds the write;
    the machine is the recipient.
#>

param(
    [Parameter(Mandatory = $false)]
    [object] $WebhookData,

    [Parameter(Mandatory = $false)]
    [string] $VmResourceId,

    [Parameter(Mandatory = $false)]
    [string] $RoleDefinitionGuid = 'a23c0eed-355e-417d-9759-144c48a84c68',

    [Parameter(Mandatory = $false)]
    [string] $TagName = 'IdleHibernate',

    [Parameter(Mandatory = $false)]
    [string] $TagValue = 'Enabled',

    [Parameter(Mandatory = $false)]
    [string] $SubscriptionVariableName = 'SubscriptionId'
)

$ErrorActionPreference = 'Stop'
$VerbosePreference     = 'Continue'

$vmIdPattern = '^/subscriptions/(?<sub>[^/]+)/resourceGroups/(?<rg>[^/]+)/providers/Microsoft\.Compute/virtualMachines/(?<vm>[^/]+)$'

# ---------------------------------------------------------------------------
# 1. Work out which machines this run is about.
# ---------------------------------------------------------------------------

$resourceIds = New-Object 'System.Collections.Generic.List[string]'

if ($WebhookData) {

    # Automation hands the webhook over as an object with a RequestBody, but a runbook
    # started by other means can arrive with the whole thing as a string. Take both.
    $requestBody = $null
    if ($WebhookData -is [string]) {
        try   { $requestBody = ($WebhookData | ConvertFrom-Json).RequestBody }
        catch { $requestBody = $WebhookData }
    }
    else {
        $requestBody = $WebhookData.RequestBody
    }

    if (-not $requestBody) {
        throw 'The runbook was started from a webhook but the request body was empty.'
    }

    try   { $events = @($requestBody | ConvertFrom-Json) }
    catch { throw "The webhook request body is not JSON: $($_.Exception.Message)" }

    foreach ($evt in $events) {

        # eventType in the Event Grid schema, type in the CloudEvents schema.
        $eventType = $evt.eventType
        if (-not $eventType) { $eventType = $evt.type }

        if ($eventType -eq 'Microsoft.EventGrid.SubscriptionValidationEvent') {
            Write-Output 'Subscription validation event. Automation answers the handshake itself; nothing to do.'
            continue
        }

        if ($eventType -ne 'Microsoft.ResourceNotifications.Resources.CreatedOrUpdated') {
            Write-Output "Ignoring event of type '$eventType'."
            continue
        }

        $id = $evt.data.resourceInfo.id
        if (-not $id) { $id = $evt.subject }
        if (-not $id) {
            Write-Warning 'A CreatedOrUpdated event carried no resource ID. Ignored.'
            continue
        }

        # Some notifications give the ID without its leading slash.
        if ($id -notlike '/*') { $id = '/' + $id }

        $resourceIds.Add($id)
    }
}
elseif ($VmResourceId) {
    $resourceIds.Add($VmResourceId)
}
else {
    throw 'Supply either WebhookData (when started by Event Grid) or VmResourceId (when run by hand).'
}

if ($resourceIds.Count -eq 0) {
    Write-Output 'Nothing to act on.'
    return
}

# ---------------------------------------------------------------------------
# 2. Sign in as the Automation account's own identity.
# ---------------------------------------------------------------------------

# The subscription comes from an Automation account variable rather than from whichever
# one Connect-AzAccount happens to choose. The tenant holds several, and the identity can
# be granted on more than one, so the default choice is "the first one" and it says so in
# a warning. Each machine's own subscription is still set from its resource ID in step 3;
# this only fixes the context the run starts in.
$subscriptionFromVariable = $null

if ($SubscriptionVariableName) {
    if (Get-Command -Name Get-AutomationVariable -ErrorAction SilentlyContinue) {
        try {
            $subscriptionFromVariable = Get-AutomationVariable -Name $SubscriptionVariableName
        }
        catch {
            Write-Warning "Could not read the Automation variable '$SubscriptionVariableName': $($_.Exception.Message)"
        }
    }
    else {
        # Running outside the Automation sandbox, where that cmdlet does not exist.
        Write-Output 'Get-AutomationVariable is unavailable, so no subscription variable was read.'
    }

    if ($subscriptionFromVariable) {
        $subscriptionFromVariable = $subscriptionFromVariable.ToString().Trim()
    }

    if (-not $subscriptionFromVariable) {
        Write-Warning "The Automation variable '$SubscriptionVariableName' is missing or empty. Signing in without naming a subscription; Connect-AzAccount will pick one and warn about it."
    }
    elseif ($subscriptionFromVariable -notmatch '^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$') {
        throw "The Automation variable '$SubscriptionVariableName' is '$subscriptionFromVariable', which is not a subscription GUID."
    }
}

Write-Output 'Signing in with the Automation account system-assigned identity.'
$null = Disable-AzContextAutosave -Scope Process

if ($subscriptionFromVariable) {
    Write-Output "Subscription $subscriptionFromVariable, from the Automation variable '$SubscriptionVariableName'."
    $null = Connect-AzAccount -Identity -Subscription $subscriptionFromVariable
}
else {
    $null = Connect-AzAccount -Identity
}

# ---------------------------------------------------------------------------
# 3. One machine at a time.
# ---------------------------------------------------------------------------

$failures = New-Object 'System.Collections.Generic.List[string]'

foreach ($id in $resourceIds) {

    if ($id -notmatch $vmIdPattern) {
        # Catches extensions, disks, NICs and anything else nested under a machine.
        Write-Output "Not a virtual machine resource ID, skipped: $id"
        continue
    }

    $subscriptionId = $Matches['sub']
    $rgName         = $Matches['rg']
    $vmName         = $Matches['vm']

    Write-Output "----- $vmName ($rgName) -----"

    try {
        $null = Set-AzContext -Subscription $subscriptionId

        $vm = Get-AzVM -ResourceGroupName $rgName -Name $vmName -ErrorAction SilentlyContinue
        if (-not $vm) {
            Write-Output 'The machine no longer exists. Skipped.'
            continue
        }

        # --- the tag ---------------------------------------------------------
        # Compared case-insensitively on both key and value, which is how Azure
        # treats tag keys anyway.
        $foundTagValue = $null
        if ($vm.Tags) {
            foreach ($key in $vm.Tags.Keys) {
                if ($key -eq $TagName) { $foundTagValue = $vm.Tags[$key] }
            }
        }

        if ($foundTagValue -ne $TagValue) {
            Write-Output "Tag $TagName is '$foundTagValue', not '$TagValue'. Skipped."
            continue
        }

        # --- the identity ----------------------------------------------------
        $principalId = $null
        if ($vm.Identity) { $principalId = $vm.Identity.PrincipalId }

        if (-not $principalId -or ($vm.Identity.Type -notmatch 'SystemAssigned')) {
            Write-Output 'No system-assigned identity on the machine. Skipped.'
            continue
        }

        # --- already assigned? -----------------------------------------------
        # Get-AzRoleAssignment at a resource scope also returns assignments
        # inherited from the resource group, subscription and management group, so
        # the scope has to be compared as well as the role and the principal.
        $existing = @(Get-AzRoleAssignment -Scope $id -ErrorAction Stop |
            Where-Object {
                $_.Scope -eq $id -and
                $_.ObjectId -eq $principalId -and
                $_.RoleDefinitionId -like "*$RoleDefinitionGuid"
            })

        if ($existing.Count -gt 0) {
            Write-Output 'The role is already assigned to this machine. Nothing to do.'
            continue
        }

        # --- assign -----------------------------------------------------------
        # A brand new machine identity can take a little while to replicate through
        # Microsoft Entra, so a PrincipalNotFound is retried rather than failed.
        $assigned = $false
        for ($attempt = 1; $attempt -le 5; $attempt++) {

            try {
                $null = New-AzRoleAssignment `
                    -ObjectId         $principalId `
                    -ObjectType       'ServicePrincipal' `
                    -RoleDefinitionId $RoleDefinitionGuid `
                    -Scope            $id `
                    -ErrorAction      Stop

                Write-Output "Assigned the role to $vmName (attempt $attempt)."
                $assigned = $true
                break
            }
            catch {
                $message = $_.Exception.Message

                if ($message -match 'RoleAssignmentExists') {
                    # Another run got there first. That is a success, not a clash.
                    Write-Output 'The role was assigned by a concurrent run. Nothing to do.'
                    $assigned = $true
                    break
                }

                $replicating = ($message -match 'PrincipalNotFound') -or
                               ($message -match 'does not exist in the directory')

                if ($replicating -and $attempt -lt 5) {
                    Write-Output "The identity is not in the directory yet. Waiting 20s (attempt $attempt of 5)."
                    Start-Sleep -Seconds 20
                    continue
                }

                throw
            }
        }

        if (-not $assigned) {
            throw "Could not assign the role to $vmName after 5 attempts."
        }
    }
    catch {
        # One machine failing must not stop the others in the same batch.
        $detail = "$vmName : $($_.Exception.Message)"
        Write-Error -Message $detail -ErrorAction Continue
        $failures.Add($detail)
    }
}

# ---------------------------------------------------------------------------
# 4. Fail the job if any machine failed, so it is visible in the job list.
# ---------------------------------------------------------------------------

if ($failures.Count -gt 0) {
    throw ("Failed for {0} machine(s):`n{1}" -f $failures.Count, ($failures -join "`n"))
}

Write-Output 'Done.'
