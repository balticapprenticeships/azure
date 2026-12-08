# Change Log
All notable changes to this project will be documented in this file.
 
The format is based on [Keep a Changelog](http://keepachangelog.com/)
and this project adheres to [Semantic Versioning](http://semver.org/).

This folder is the single-template implementation. It starts at 1.0.0.0 rather than continuing
the 4.x line of `vmdeployment`, because every file here is new even where the content is carried
over. See `DESIGN.md` for what was merged and why.

# User Interface

## [1.7.0.0] 08.12.2026
[ui]
### Change
  the Hibernate Idle Virtual Machines dropdown is hidden and defaults to Enabled. Idle
  hibernation is no longer a coach decision - every lab machine is built for it.
  the Publish RDP access for these VMs dropdown is hidden and defaults to Yes. Every lab
  machine goes through the RDP publishing automation, so none gets a public IP address.
  both outputs are wrapped in coalesce with the intended value as the fallback, the same
  way the course image outputs already were.
  Updated currentVersion to 1.7.0.0
### Note
  THE CONTROLS ARE HIDDEN, NOT DELETED. Their allowedValues, descriptions and tooltips are
  still there, so flipping visible back to true restores the choice in one word per control,
  and the coalesce fallback still honours what a coach picks when it is visible.
  a hidden dropdown returns its defaultValue, and defaultValue matches an allowedValues
  LABEL, not its value - which is why these two read Enabled and Yes rather than the values
  underneath. resourceGroupCleanup is the example to look at: its label Yes carries the value
  Enabled.
  the coalesce fallback is belt and braces. An empty value would reach main.json and fail
  against allowedValues at validation - loudly rather than silently, but still a failed
  deployment for a coach.

## [1.6.0.0] 9.11.2026
[ui]
### Change
  the Enable hibernation checkbox is now shown for Windows client courses only. Windows
  Server does not support hibernation while Hyper-V is enabled, and the server course
  images have it enabled.
  the hibernationEnabled output drops its WindowsServer branch with it, so a server course
  always sends false rather than whatever the hidden box held.
  the tooltip says it is a client only option and why.
  Updated currentVersion to 1.6.0.0
### Note
  the size condition is unchanged for clients - the box still appears only on
  Standard_D2as_v5, Standard_D4as_v5 and Standard_NV4as_v4.
  Standard_D2as_v5 and Standard_D4as_v5 are still offered as server sizes and still
  support hibernation as sizes. It is the guest OS that cannot use it, which is why this
  is gated on the platform and not on the size.

## [1.5.0.0] 6.11.2026
[ui]
### Change
  the Delivering Coach Email box now asks for the name part only, for example joe.bloggs,
  and the deliveringCoachEmail output appends @balticapprenticeships.com. The label says so, and the
  placeholder is "e.g., joe.bloggs" rather than a whole address.
  the regex changed from an email pattern to ^[a-zA-Z0-9]+([._-][a-zA-Z0-9]+)*$, which
  accepts joe.bloggs, joe-bloggs and joe.bloggs2 and refuses an @ or a domain. A coach who
  pastes their whole address gets a validation message telling them to drop the domain.
  Updated currentVersion to 1.5.0.0
### Note
  this hardcodes one domain into the UI. A coach on any other domain cannot be expressed
  through the portal at all now, where before the box took any valid address. Nothing in
  the repository suggested there is such a coach, but the box no longer allows for one.
  CreateUIDef has no variables, so the domain lives in two places: the output expression
  and the wording a coach reads. Check 17 fails if they disagree.

## [1.4.0.0] 6.11.2026
[ui]
### Change
  the idle virtual machine dropdown is now visible and configurable. It was hidden, labelled
  "Currently Not in Use" and offered Yes/No; it is now "Hibernate Idle Virtual Machines",
  offering Disabled and Enabled, defaulting to Disabled.
  renamed the control and the output from idleVm to idleHibernate.
  Updated currentVersion to 1.4.0.0
### Note
  the tooltip says the VM size has to support hibernation, because this option does not
  change hibernationEnabled and cannot make an unsupported size hibernate.

## [1.3.0.0] 6.11.2026
[ui]
### Change
  the VM name box now allows 3 to 8 characters rather than 3 to 10, with the validation
  message and tooltip saying why. The full machine name is vmName + coach initials + a 3
  character uniqueness suffix + the machine number, and Windows host names stop at 15
  characters: 8 + 2 + 3 + 2 = 15 exactly.
  the placeholder example changed from 306Client, which is 9 characters and would no longer
  validate, to 306Clnt. Pick a different example if there is a better short form.
  Updated currentVersion to 1.3.0.0
### Note
  this is the coach-facing cost of the DNS collision fix - see main 1.4.0.0. A coach who
  used the full 10 characters will have to shorten the name.

## [1.2.0.0] 6.11.2026
[ui]
### Change
  the RDP publish dropdown now says what it does to the public IP address. Yes hands the
  machines to the RDP publishing automation and builds them with no public IP of their own,
  so there is no DNS name to connect to directly; No gives each machine a public IP and a
  DNS name. The option values are unchanged - this is the label, the two option descriptions
  and the tooltip.
  Updated currentVersion to 1.2.0.0
### Note
  the dropdown is not new and neither are its values. What changed is in main.json 1.3.0.0:
  rdpPublish now decides whether the public IP is deployed at all, not just the tag value.

## [1.1.2.0] 4.11.2026
[ui]
### Fix
  the hibernationEnabled output called false(), which is not a createUiDefinition function -
  the function list has no false() or true(). The portal and the sandbox refuse to render a
  form containing an unknown function, which is why ui.json 1.1.0.0 and 1.1.1.0 would not
  preview while the two live UIs did. Replaced with the bare literal false, which is how the
  existing UIs write booleans, for example equals(..., true).
  Updated currentVersion to 1.1.2.0
### Note
  tools/Test-Templates.ps1 gained a check for this - every function used in a UI expression is
  now compared against the published createUiDefinition function list. Prose properties such as
  toolTip are skipped so that "virtual machine(s)" is not read as a call. The same check was
  added to ..\vmdeployment.

## [1.1.1.0] 4.11.2026
[ui]
### Change
  simplified the hibernation checkbox visible expression from 868 to 488 characters. It used to
  nest the platform if() inside every size comparison; it now compares each platform's own size
  element. The set of sizes it allows is unchanged and still verified against hibernationBySize.
  Updated currentVersion to 1.1.1.0
### Note
  this was tidying, not a fix. The createUiDefinition sandbox reports schema errors for this
  file, but it reports the same five errors for the two live UIs in ..\vmdeployment as well -
  the published 0.1.2-preview schema predates isWizard and Microsoft.Common.Section, and its
  sibling $refs are relative and often fail to resolve in the editor. See README.md.

## [1.1.0.0] 4.11.2026
[ui]
### Add
  new "Enable hibernation" checkbox in the Virtual Machine Configuration step, for both
  platforms. It is visible only when the selected VM size supports hibernation - Standard_D2s_v5,
  Standard_D4s_v5, Standard_D2as_v5, Standard_D4as_v5 and Standard_NV4as_v4 - so a coach cannot
  tick something Azure will refuse. The output falls back to false when the checkbox is hidden.
### Change
  the RDP publish dropdown is now visible for both platforms, not just Windows Server.
  relabelled it from "Allow RDP Access to VMs. DO NOT USE, DEV ONLY" to "Publish RDP access for
  these VMs", with option labels No and Yes rather than "For Development Use ONLY". It sets the
  RdpPublish tag that other automation reads; it has never changed the network security group,
  which allows RDP from any address by design.
  removed the platform guard from the rdpPublish output - it no longer needs to resolve to No
  for client builds.

## [1.0.0.0] 4.11.2026
[ui]
### Add
  single createUiDefinition serving both platforms, merged from uiSvrDefinition 4.2.0.0 and
  uiWcDefinition 4.6.1.0.
  new vmPlatform dropdown as the first element of the OS Details step - Windows Server or
  Windows 11 Client. Everything platform-specific keys off it.
  paired, platform-gated elements where the options differ: serverProgramme/clientProgramme,
  serverImageVersion/clientImageVersion, serverVmSize/clientVmSize and
  serverBootcampCourse/clientBootcampCourse. Each pair resolves to one output with if().
  the course dropdowns keep their own visible conditions, now gated on platform as well as
  programme, and point at the right programme element.
  rdpPublish is visible only for Windows Server.
  every course output is wrapped in coalesce(..., 'NoValue') so a hidden dropdown cannot pass
  null to a string parameter.
### Note
  carried over from both source UIs: the vmCount Slider, the corrected createdBy regex, the
  validation messages, the tooltips, the guarded existingVnet output, and one option per course
  even where several courses share an image.
  the server UI used to hide imageVersion until a programme was chosen while the client UI
  always showed it. The merged UI follows the client behaviour - visible as soon as the platform
  is chosen.

# Main Template

## [1.15.0.0] 08.12.2026
[main]
### Change
  idleHibernate defaults to Enabled rather than Disabled, and rdpPublish defaults to Yes
  rather than No. The UI no longer asks for either - see ui.json 1.7.0.0 - so these defaults
  are now the only thing that decides them.
  both parameter descriptions say so, and say that the opposite value is still accepted for
  a deployment run from the CLI.
  Updated contentVersion to 1.15.0.0
### Note
  rdpPublish: Yes MEANS NO PUBLIC IP ADDRESS. deployPublicIp is equals(rdpPublish, 'No'),
  so this default turns off the public IP, the DNS label and the virtualMachineFQDN output
  for every machine. A coach cannot connect directly any more; access comes through the RDP
  publishing automation, which reads the RdpPublish tag. Nothing about the network security
  group changes - RDP stays open to the internet for lab machines by design.
  idleHibernate: Enabled installs the idle hibernation gallery application on every machine
  and sets the IdleHibernate tag, which is what the Automation runbook in automation/ filters
  on. A machine on a size that cannot hibernate gets the tag and the application anyway and
  simply never hibernates - the size is still chosen on the Virtual Machine Configuration tab.
  checks 12 and 15 were updated with these defaults, and check 15 now also asserts that both
  UI controls are hidden and that the outputs carry the coalesce fallbacks. They were written
  to protect the coach's choice, so they failed on this change until they were inverted - the
  point of the suite working as intended.

## [automation] 08.12.2026 - subscription variable
[automation]
### Added
  automation/Set-IdleHibernateRoleAssignment.ps1 - the subscription to sign in against is read
  from the Automation account variable SubscriptionId before Connect-AzAccount, and passed to it
  as -Subscription. The first live run logged "TenantId ... contains more than one active
  subscription. First one will be selected for further use", which is a correct warning: the
  identity can be granted on more than one subscription and the choice was arbitrary.
  new parameter SubscriptionVariableName, defaulting to SubscriptionId, so the variable can be
  named differently or the lookup skipped with ''.
  the value is rejected unless it is a bare GUID. A value with braces or a /subscriptions/
  prefix now fails in the runbook with a readable message instead of inside Connect-AzAccount.
  Get-AutomationVariable is only present inside the Automation sandbox, so its absence is
  checked with Get-Command and logged rather than thrown - the runbook still runs when it is
  pasted into a local session for testing.
  automation/README.md - new step 3, the SubscriptionId variable, which renumbered the runbook,
  webhook, system topic and event subscription to steps 4 to 7. The CLI section gained
  az automation variable create, with a note that --value needs doubled quoting because the CLI
  sends it as JSON and a bare GUID is not valid JSON.
  check 23 now also requires Get-AutomationVariable and SubscriptionVariableName in the runbook,
  and SubscriptionId in automation/README.md.
### Note
  THIS ONLY SETS THE CONTEXT THE JOB STARTS IN. Each machine's own subscription is still taken
  from its resource ID and set with Set-AzContext inside the loop, so a machine built in another
  subscription is handled as it was before. The role assignment in the first live run went to
  the right machine despite the warning.
  a missing or empty variable warns and carries on with whichever subscription Azure picks. It
  is belt and braces, not a prerequisite, so an existing Automation account without the variable
  does not break when the runbook is updated.

## [automation] 08.12.2026
[automation]
### Change
  automation/README.md - the Event Grid half is now two steps rather than one. Step 5 creates
  the system topic, step 6 the event subscription, because the topic does not exist until
  someone makes it and the subscription needs the webhook URL in hand.
  registering the Microsoft.EventGrid resource provider is now a step. On a subscription that
  has never used Event Grid it is NotRegistered and the topic cannot be created.
  THE PORTAL'S LABEL FOR THE TOPIC TYPE IS "Azure Resource Management - Preview", not anything
  containing "Resource Notifications". The underlying type is
  microsoft.resourcenotifications.resources. Written down because the list is otherwise
  unsearchable for anyone going by the event type name.
  the advanced filter changed from subject StringContains /providers/Microsoft.Compute/
  virtualMachines/ to data.resourceInfo.type StringEndsWith virtualMachines, which is the
  filter Microsoft's own documentation uses for this case. It excludes extensions, disks and
  NICs under a machine.
  the CLI section gained the az eventgrid system-topic create command, with --location Global.
### Note
  subject filtering to one resource group is offered but left off by default. Coaches build
  into more than one group, and a filter that is too narrow fails silently - no event, no job,
  no role.

## [automation] 07.12.2026
[automation/Set-IdleHibernateRoleAssignment]
### Added
  automation/ - the route decided earlier today, built. An Azure Automation PowerShell runbook,
  Set-IdleHibernateRoleAssignment.ps1, started by an Event Grid subscription on the Azure
  Resource Notifications system topic, so it runs within a minute or two of a machine being
  created rather than on a schedule.
  it filters exactly as the policy did: tag IdleHibernate = Enabled and a system-assigned
  identity present. It assigns the same role, a23c0eed-355e-417d-9759-144c48a84c68, scoped to
  the one machine, to that machine's own principal.
  automation/README.md - the Automation account, the identity's role assignment, the runbook,
  the webhook, the Event Grid subscription and its advanced filter, how to check it worked, and
  how to run it by hand for the machines built on and after 02.12.2026 that have no assignment.
  check 23 in tools/Test-Templates.ps1 - the runbook must parse, must name the same role GUID
  that policy/idleHibernateRoleAssignment.params.json defaults to, must still test the tag and
  the identity, must read the existing assignments and compare their scope before assigning,
  and must still record the 5.1 runtime. The README must still name the runtime version and
  the Role Based Access Control Administrator role. The whole check is skipped if automation/
  is absent, as check 22 is for policy/.
### Note
  POWERSHELL 5.1, NOT 7.x. Microsoft's documented known issue: a PowerShell 7 runbook started
  from a webhook auto-converts the webhook input parameter to invalid JSON, and the
  recommendation that follows it is to use a webhook with a PowerShell 5 runbook. Event Grid
  starts this runbook from a webhook, so the runtime version is not a free choice and the
  script is written to 5.1 syntax.
  THE VALIDATION HANDSHAKE IS NOT AN ISSUE HERE. Azure Automation webhooks are one of the three
  endpoint types where the Azure infrastructure handles Event Grid's endpoint validation
  itself, with Logic Apps using the Event Grid connector and Functions using the Event Grid
  trigger. There is no validationUrl to fetch within ten minutes.
  the existence check compares the SCOPE as well as the role and the principal. This is the
  lesson from 02.12.2026 - Get-AzRoleAssignment at a machine also returns the assignments
  inherited from the resource group, the subscription and the management group, which is why
  the policy's own compliance detail said "out of 45".
  a PrincipalNotFound is retried five times twenty seconds apart, because a brand new machine
  identity takes a moment to replicate through Microsoft Entra.
  CreatedOrUpdated fires on every update to a machine, not only on creation, so most runs find
  the role already there and do nothing. The runbook is idempotent by design and a
  RoleAssignmentExists from a concurrent run is treated as success, not as a clash.
  one machine failing does not stop the others in the same batch; the job fails at the end with
  the list, so it is visible in the job history.
  main.json is unchanged. idleHibernateRoleDefinitionId stays empty - the template still makes
  no role assignment, because the coach cannot.

## [policy] 07.12.2026 (2)
[policy/idleHibernateRoleAssignment]
### Corrected
  THERE IS NO EXISTING IDLE-HIBERNATION AUTOMATION. Every description in this repository of
  "the automation that already reads the IdleHibernate tag" was wrong, from 25.11.2026
  onwards. Nothing reads the tag today. The hibernation capability is being built, and the
  role assignment is part of building it rather than a step something already running can
  absorb. Option 2 of the 25.11.2026 decision was presented as the cheap route on that false
  premise.
  what does exist: the custom role, the IdleHibernation gallery application, the tag, and the
  machine's system-assigned identity. What is missing is anything to put the role on that
  identity.
### Decided
  07.12.2026 - build an automation TRIGGERED ON VIRTUAL MACHINE CREATION that assigns the role
  to the new machine's identity, scoped to that machine. Not a schedule.
  THE MACHINE DOES NOT ASSIGN ITSELF THE ROLE and cannot - that would need the machine's own
  identity to hold roleAssignments/write, a worse escalation than giving it to coaches. The
  automation holds the write; the machine is the recipient. Same shape as the policy, which
  was also something external and privileged acting after the machine existed.
  it needs the same filter and the same assignment the policy used, and an identity with Role
  Based Access Control Administrator where the machines are built - which the policy
  assignment's identity already demonstrates works.
  NO COACH PERMISSION IS INVOLVED. Neither roleAssignments/write nor the roleAssignments/read
  the policy needed for its create-time existence check. That outstanding item disappears.
  main.json is unaffected: idleHibernateRoleDefinitionId stays empty. policy/ stays as the
  documented alternative and the record of why this route was chosen.

## [policy] 07.12.2026
[policy/idleHibernateRoleAssignment]
### Added
  policy/README.md: the management group scope is NOT the cause, with the quote that settles
  it - remediation covers an assignment "on a management group, subscription, resource group,
  or individual resource". Re-assigning at subscription scope would change nothing. The one
  documented caveat is about a Subscription existenceScope, and ours is the default,
  ResourceGroup.
  policy/README.md: the automation route from the 25.11.2026 decision, written up as still
  open. A second new machine got no role assignment, so this is now worth stating plainly
  rather than leaving buried in a rejected-options list.
### Note
  the automation route needs NO coach permission at all - not roleAssignments/write, and not
  the roleAssignments/read this policy wants for the create-time existence evaluation. It
  keeps the same per-machine scope. The cost is that a machine is unmanaged until the
  automation next runs.
  nothing in policy/ has to be discarded to try it, and main.json is unaffected either way
  because idleHibernateRoleDefinitionId stays empty under both routes.
  STILL NOT DONE: the remediation task, offered on 02.12 and 07.12. It is the only step that
  produces a concrete error rather than another clean configuration reading, and it tests the
  deployment template and the existence condition without depending on create-time behaviour.
  no change to the policy files.

## [policy] 02.12.2026 (6)
[policy/idleHibernateRoleAssignment]
### Added
  policy/README.md: a table of what has been RULED OUT as the cause of a machine getting no
  role assignment, with the finding for each. enforcementMode Default, identity
  SystemAssigned, notScopes empty, assignment parameters {}, definition effect the literal
  deployIfNotExists, mode Indexed, definition created 26.11 and assignment 27.11 with neither
  edited since - so both predate the 02.12 machine by days - and the remediation identity
  holding Role Based Access Control Administrator at the training management group.
### Note
  THE POLICY NEVER PRODUCED A DEPLOYMENT. The only policy deployment in the resource group on
  02.12.2026 was AzurePolicyforWindows from the Guest Configuration initiative, and the
  machine has no role assignments at all. So this is not the scope alias and not the existence
  condition - nothing got as far as being deployed.
  what the if block matching already proves: the IdleHibernate=Enabled tag and the
  system-assigned identity were both present at evaluation. Not worth re-testing.
  two candidates left. The requestor's Microsoft.Authorization/roleAssignments/read, which is
  still absent from the coach role and is used for the create-time existence evaluation. And
  the activity log, which records a create-time effect that is refused or errors WITHOUT it
  ever becoming a resource group deployment - consistent with there being no failed
  PolicyDeployment to find.
  no change to the policy files.

## [policy] 02.12.2026 (5)
[policy/idleHibernateRoleAssignment]
### Fixed
  the definition show command still used the friendly name IdleHibernate-SelfHibernateRole,
  which only exists on the CLI route. A PORTAL-CREATED DEFINITION IS GUID-NAMED LIKE THE
  ASSIGNMENT, so the command returned PolicyDefinitionNotFound - the third not-found in a row
  caused by the same thing, each one reading like a diagnosis and none of them being one.
  the README now says to take the real name from the definition field of the assignment query,
  and gives az policy definition list --management-group as the fallback.
### Note
  worked example: assignment 0b4b94d8a3965f689d1ff91e points at definition
  43f288d1b6ca54df8775c1ab, both on the training management group.
  the assignment itself checked out on 02.12.2026 - enforcementMode Default, identity
  SystemAssigned, notScopes empty. So enforcement mode and an excluded scope are both ruled
  out as the reason a new machine got no role assignment, and the remaining candidates are
  the requestor's missing roleAssignments/read at create time, and the remediation identity
  not holding its role after the definition was rebuilt - the portal grants that only when
  the assignment is created, not when roleDefinitionIds later changes.
  no change to the policy files.

## [policy] 02.12.2026 (4)
[policy/idleHibernateRoleAssignment]
### Fixed
  the diagnostic commands assumed subscription scope throughout. This assignment is on the
  TRAINING MANAGEMENT GROUP, and the commands have to be aimed there.
  listing from the subscription the machines are in returned NOTHING, with and without
  --disable-scope-strict-match, for an assignment that was on the management group all along.
  An empty list is not evidence that there is no assignment, and the README now says so.
  the policy definition show command needed --management-group. Without it the command looks
  in the current subscription and reports a definition created at a management group as
  missing - another not-found that reads like a diagnosis and is not.
  the assignment show query now also returns policyDefinitionId and notScopes, so it is
  visible whether the assignment points at the rebuilt definition or an older copy.
### Note
  worked example in the README, from the portal Assignment ID: management group training,
  assignment name 0b4b94d8a3965f689d1ff91e. The name is the last segment; the display name
  does not appear in the id at all.
  no change to the policy files.

## [policy] 02.12.2026 (3)
[policy/idleHibernateRoleAssignment]
### Fixed
  the diagnostic commands in policy/README.md asked for the assignment by the name the CLI
  route gives it. A PORTAL-CREATED ASSIGNMENT IS NAMED WITH A 32-CHARACTER GUID - what you
  type in the portal is only the display name - so the commands returned
  PolicyAssignmentNotFound, which reads like a missing assignment and is not.
  added a listing command that finds it by display name instead, using
  --disable-scope-strict-match so an assignment inherited from a management group shows up
  from the subscription the machines are in. It reports enforcementMode and identity in the
  same output, so it answers the enforcement question in one go.
  the assignment show command now uses the management group scope rather than a subscription,
  which is where this assignment actually lives.
### Note
  in the portal the real name is the last segment of Assignment ID on the edit page.
  no change to the policy files.

## [policy] 02.12.2026 (2)
[policy/idleHibernateRoleAssignment]
### Corrected
  the 02.12.2026 entry above explained a non-compliant machine with no deployment as the
  deployIfNotExists rule for PRE-EXISTING resources. That was the wrong cause here. The
  assignment was created days BEFORE the machine, so the machine was new at evaluation and the
  effect should have fired on its creation.
  THE LIKELY CAUSE IS ENFORCEMENT MODE, which is step 2 of this README's own instructions.
  Quoting the assignment structure docs: Disabled / DoNotEnforce - "The policy effect isn't
  enforced during resource creation or update." Enabled / Default - "The policy effect is
  enforced during resource creation or update." DoNotEnforce applies to every machine in
  scope, not only ones that predate the assignment, and compliance is still evaluated. So it
  looks exactly like a broken policy.
### Changed
  policy/README.md step 2 now states what enforcement off costs, not just what it still
  allows, and says step 4 is not optional.
  the "Non-compliant, and nothing was deployed" section is rewritten as three ordered causes:
  enforcement mode, the caller's missing roleAssignments/read, and a machine that predates the
  assignment. With the az command to read enforcementMode and the identity.
### Note
  cause 2 is worth keeping in mind for coaches specifically. The existence check at create
  time runs as the REQUESTOR: "the caller would need .../read permissions, and the assignment
  would need .../write permissions." Microsoft.Authorization/roleAssignments/read is still not
  in the coach role, so a coach-built machine can behave differently from an admin-built one.
  what the compliance report already proves: the machine appearing at all means the if block
  matched, so the IdleHibernate=Enabled tag and the system-assigned identity were both present
  at evaluation. Neither needs re-checking.
  no change to the policy files.

## [policy] 02.12.2026
[policy/idleHibernateRoleAssignment]
### Added
  policy/README.md: three sections covering a machine reported non-compliant with nothing
  deployed.
  NON-COMPLIANT WITH NO DEPLOYMENT IS CORRECT FOR AN EXISTING MACHINE. Quoting the effect
  docs: "During an evaluation cycle, policy definitions with a DeployIfNotExists effect that
  match resources are marked as non-compliant, but no action is taken on that resource.
  Existing non-compliant resources can be remediated with a remediation task." The effect
  fires on create or update. A machine built before the assignment needs a remediation task,
  however many cycles report it.
  the assignment is at a MANAGEMENT GROUP, not a subscription, which changes the remediation
  route: "For policies assigned on a management group, remediation tasks should be created
  using Option 1 or Option 2 after evaluation has determined resource compliance." So the
  checkbox on the assignment wizard is the wrong door at this scope - Policy > Remediation >
  Policies to remediate, or the Compliance page.
  the existence query returns INHERITED role assignments. The compliance detail showed 45
  candidates, the named one being a management group assignment, because listing role
  assignments at a resource group returns those inherited from above. The scope condition is
  therefore the only thing telling one machine's assignment from another's.
### Note
  the compliance reason names roleDefinitionId and says nothing about scope because the portal
  reports the FIRST failing condition for the last resource evaluated. It is not evidence that
  the scope alias resolves. The README now gives a three-way table for reading the result of
  the first remediation task, which is the real test.
  if the scope alias does not resolve, the machine stays non-compliant and the same assignment
  is recreated every cycle. Noisy, and compliance stays red, but nothing is over-granted.
  no change to the policy files. rules, params and portal json are untouched.

## [policy] 26.11.2026 (2)
[policy/idleHibernateRoleAssignment]
### Changed
  THE EFFECT IS NO LONGER A PARAMETER. then.effect is the literal string deployIfNotExists,
  and the effect parameter is gone from the params and portal files.
  the staged rollout now uses enforcementMode alone. Step 2 assigns with Policy enforcement
  off; step 4 ticks it. Quoting the assignment structure docs: "Remediation tasks can be
  started for deployIfNotExists policies, even when enforcementMode is set to DoNotEnforce."
  So remediation no longer waits on step 4 at all, and the README says so.
### Why
  "This policy does not support remediation tasks" survived recreating the assignment, which
  rules out the assignment and points at the definition. Remediation is gated on the effect -
  "Remediation is only supported for policies with the 'deployIfNotExists' and 'modify'
  effect" - and a parameterised effect has to be RESOLVED before the policy can be classified.
  A definition saved without its parameters block, which is what pasting rules.json instead of
  portal.json into the portal Policy rule box produces, resolves to nothing and classifies as
  not remediable. Recreating the assignment cannot fix a fault in the definition.
  a literal effect removes the whole class of failure. Nothing to resolve, nothing to
  mis-resolve, and one less thing that has to be pasted correctly.
### Added
  policy/README.md: the two az commands that give the real cause instead of the portal's one
  generic message, and a section on a task that runs but remediates nothing - by default only
  resources ALREADY recorded as non-compliant are picked up, so a backfill wants
  ReEvaluateCompliance.
  check 22 now fails if then.effect is not the literal deployIfNotExists.
### Action required
  A DEFINITION ALREADY CREATED FROM THE OLD FILES HAS TO BE RECREATED. Editing the assignment
  is not enough. Delete and recreate it, or paste the new portal.json over the Policy rule box
  of the existing definition and save.

## [policy] 26.11.2026
[policy/idleHibernateRoleAssignment]
### Fixed
  policy/README.md portal step 4 asked for the effect change and the remediation task in one
  Review + save. That cannot work. The portal refuses with "This policy does not support
  remediation tasks" because remediation is gated on the effect the assignment currently has
  SAVED, and at that point it is still AuditIfNotExists from step 2.
  split into step 4 (save DeployIfNotExists and policy enforcement, and stop) and step 5
  (create the remediation task from Policy > Remediation, or from the Compliance page).
  Renumbered the verification step to 6.
  the CLI route had the same ordering dependency undocumented - step 5 now says it has to
  follow step 4 and why.
### Note
  quoting the Start-AzPolicyRemediation reference: "Remediation is only supported for policies
  with the 'deployIfNotExists' and 'modify' effect." The portal lists only those two on
  Policies to remediate, so an audit-mode assignment is not there to be picked.
  the Create a remediation task checkbox on the Remediation tab is only offered when the
  assignment is CREATED as DeployIfNotExists, not when editing an audit-mode one. Assigning
  straight to DeployIfNotExists would allow one pass, but it throws away the audit pass, which
  is what catches a wrong scope before role assignments are written onto machines that have
  nothing to do with the labs. The two passes stay.
  no change to the policy itself. rules, params and portal json are untouched.

## [policy] 25.11.2026
[policy/idleHibernateRoleAssignment]
### Added
  policy/idleHibernateRoleAssignment.portal.json - the same policy in the shape the portal's
  Policy rule editor expects: mode, policyRule and parameters in one object, to paste whole.
  policy/README.md now has a portal walkthrough alongside the az commands, screen by screen,
  including what the compliance results should look like before the effect is switched to
  DeployIfNotExists and how to confirm the assignment landed on the machine and not the
  resource group.
  check 22 in tools/Test-Templates.ps1 - the three files in policy/ must agree, the rule must
  keep its roleDefinitionIds, and the if condition must keep testing the IdleHibernate tag and
  the system-assigned identity.
### Note
  THE PORTAL ROUTE IS THE PREFERRED ONE and the README now says so. The portal grants the
  remediation identity its role automatically when the assignment is created; the CLI does not,
  and a remediation with no permission fails. Quoting the docs: "When you use the portal, Azure
  Policy automatically grants the managed identity the listed roles once assignment starts.
  When you use an Azure software development kit (SDK), the roles must manually be granted."
  that automatic grant does NOT repeat if roleDefinitionIds is edited later, even in the
  portal. Recorded in policy/README.md.
  the portal file is generated, not hand-written. Check 22 exists because a mismatch between
  the two routes fails silently - whichever file was not updated still deploys cleanly and just
  does the wrong thing.
  mode is Indexed, not All. Indexed is what evaluates tagged resources; All would bring
  resource groups into scope.

## [policy] 25.11.2026
[policy/idleHibernateRoleAssignment]
### Added
  policy/idleHibernateRoleAssignment.rules.json and .params.json - a subscription-scope
  deployIfNotExists policy that assigns the VM Idle Self Hibernate role to each machine's own
  system-assigned identity, scoped to that one machine, after the machine is built.
  policy/README.md - why it exists, what it does, and the deployment commands.
### Note
  THESE FILES ARE NOT PART OF THE DEPLOYMENT. main.json never touches them. They are a one-off
  by an admin with Owner or User Access Administrator, at subscription scope.
  this is the answer to 1.13.0.0. The policy assignment's managed identity holds
  roleAssignments/write, so coaches never need it. The trigger is the IdleHibernate=Enabled tag
  and the scope is the single machine, so the least privilege the template had is preserved.
  roleDefinitionIds names Role Based Access Control Administrator, not User Access
  Administrator - roleAssignments/write plus */read, constrainable by role, and the */read is
  what lets the deployment read the machine's identity.principalId.
  evaluationDelay is AfterProvisioningSuccess. The identity does not exist until the VM write
  succeeds.
  idleHibernateRoleDefinitionId STAYS EMPTY in main.json and must stay empty while the policy
  is enforced. The template and the policy derive the assignment name differently, so both
  running would attempt two differently-named assignments with the same role, principal and
  scope, and the second fails with RoleAssignmentExists.
### Outstanding
  the coach role needs Microsoft.Authorization/roleAssignments/read added. Without it the
  deployment still succeeds, but the policy evaluation of the coach's own request cannot read
  the existing assignment. It is a read action only.
  the existence check reads the Microsoft.Authorization/roleAssignments/scope alias, which has
  NOT been verified against this subscription - there was no logged-in session to check it.
  policy/README.md carries the az command to confirm it and what to do if it is missing. The
  failure mode is a machine permanently reported non-compliant with the assignment re-created
  identically each cycle, not an over-grant.

## [1.14.0.0] 25.11.2026
[main]
### Change
  idleHibernateAppName defaults to IdleHibernation again. The coach role was granted
  Microsoft.Compute/galleries/applications/read and galleries/applications/versions/read
  on 25.11.2026, which was the LinkedAuthorizationFailed in 1.13.0.0.
  Updated contentVersion to 1.14.0.0
### Note
  idleHibernateRoleDefinitionId is STILL EMPTY. Those two gallery actions are read-only and
  safe to grant; Microsoft.Authorization/roleAssignments/write is not, because it would let
  a coach assign any role they can see at that scope, including to themselves. The role
  assignment therefore has to be made by something already privileged - see README.md for
  the options.
  so a machine built today gets the identity and the application but no permission to
  hibernate itself. The application will install and then fail to act. That is the current
  state and it is deliberate, not an oversight.

## [1.13.0.0] 24.11.2026
[main]
### Change
  idleHibernateRoleDefinitionId and idleHibernateAppName both default to an empty string
  again. Coaches could not deploy at all.
  Updated contentVersion to 1.13.0.0
### Note
  the coach role has no Microsoft.Authorization/roleAssignments/write - it is in neither
  actions nor notActions - so the role assignment failed PRE-FLIGHT VALIDATION with
  InvalidTemplateDeployment and nothing was created. That gate does not depend on any coach
  choice, so it broke every deployment, not just ones using idle hibernation.
  the coach role grants Microsoft.Compute/galleries/images/versions/read but has no entry
  for galleries/applications, so the VM application failed the VM write with
  LinkedAuthorizationFailed. That one only bit coaches who chose idleHibernate Enabled.
  this is a regression introduced by this folder. Both parameters were designed with an
  empty default as the fallback for exactly this case, and then given live defaults in
  1.5.0.0 and 1.7.0.0, which armed them for every coach. The feature was only ever
  exercised by a principal with Owner, which is why it passed testing.
  checks 14 and 15 warn about the empty defaults. Those warnings are now correct and
  should stay until the permissions question is settled.
  nothing else changed. The system-assigned identity stays - it needs no extra rights and
  the guest configuration assignments use it.

## [1.12.0.0] 17.11.2026
[main]
### Change
  removed the DeployShutdownSchedule deployment, and deleted modules/shutdownSchedule.json.
  The auto-shutdown schedule is created by an Azure Policy deployIfNotExists in the
  subscription instead.
  Updated contentVersion to 1.12.0.0
### Note
  a Windows 11 deployment failed on 17.11.2026 with ConcurrentUpdate. The activity log
  showed TWO writes to shutdown-computevm-HIBTSTCLXH41 0.3 seconds apart - one succeeded at
  15:49:25.356 and the other failed at 15:49:25.404. PolicyDeployment_6622003084534873692
  ran from 15:49:23.206 to 15:49:25.570 and its output resource was that same schedule, so
  the policy and this template were creating the same resource at the same moment.
  the race is per machine, so a 20 machine course had twenty chances to hit it. This was
  not a copy loop problem and serialising the loop would not have helped.
  the shutdown time now comes from the policy rather than from here. The policy parameters
  were checked on 17.11.2026 and are identical to what this module set: time 1700,
  timeZoneId GMT Standard Time, enableNotification Disabled. So nothing changes for a
  course today. What has changed is ownership - if that policy is ever reconfigured,
  every course moves with it and nothing in this repository will say so.
  the tags this module wrote - Displayname, Dept, CreatedBy, CourseDate, CourseEndDay,
  Cleanup - are gone from the schedule. They are not needed: cleanup is resource group
  level, so the schedule goes when the group goes. Note that Microsoft does NOT document
  the schedule being deleted with the VM - the deleteOption mechanism covers only OS disks,
  data disks, NICs and public IPs - so a machine deleted on its own leaves its schedule
  behind until the resource group is removed.
  check 21 fails if a Microsoft.DevTestLab/schedules resource or a link to the
  shutdownSchedule module comes back.

## [1.11.0.0] 9.11.2026
[main]
### Change
  expanded the hibernationEnabled description to say it is Windows client only, that the
  portal hides it for a server course, and that windowsVm.json forces it off regardless.
  Updated contentVersion to 1.11.0.0
  Updated contentVersion for windowsVm to 1.8.0.0
### Note
  the parameter is unchanged and still defaults to false. It is not an allowedValues
  matter - a bool cannot express "false for one platform" - so the enforcement is in
  windowsVm.json.

## [1.10.0.0] 9.11.2026
[main]
### Change
  Updated contentVersion to 1.10.0.0
  Updated contentVersion for windowsVm to 1.7.0.0
### Note
  no parameters changed. The extensions on each machine are now installed one at a time -
  see the windowsVm entry.

## [1.9.0.0] 9.11.2026
[main]
### Change
  Updated contentVersion to 1.9.0.0
  Updated contentVersion for windowsVm to 1.6.0.0
### Note
  no parameters changed. The AzurePolicyforWindows extension is gone from windowsVm.json -
  see that entry. Nothing in main.json referenced it.

## [1.8.0.0] 6.11.2026
[main]
### Change
  expanded the deliveringCoachEmail description to say that the portal sends a whole
  address composed in ui.json, and that a CLI deployment has to send the whole address
  itself - nothing in main.json appends a domain.
  Updated contentVersion to 1.8.0.0
### Note
  the parameter is unchanged. It still takes, and still has to be given, a full email
  address. A CLI deployment passing a bare joe.bloggs would produce a broken CoachEmail
  tag, and ARM cannot pattern-match a string parameter to prevent it.

## [1.7.0.0] 6.11.2026
[main]
### Change
  the VM application is no longer identified by a whole resource id. idleHibernateAppVersionId
  is replaced by idleHibernateAppName, defaulting to IdleHibernation, and
  idleHibernateAppVersion, defaulting to latest. windowsVm.json composes the package id from
  the subscription id it already reads from the routeway Key Vault.
  Updated contentVersion to 1.7.0.0
  Updated contentVersion for windowsVm to 1.5.0.0
### Note
  this removes the only hardcoded subscription GUID in the folder, added in 1.6.0.0. These
  templates are served unauthenticated from a public repository, and every other subscription
  reference comes from the Key Vault. tools/Test-Templates.ps1 check 16 now fails on any
  literal subscription id in any file.
  the cost is a constraint: the application has to live in the same gallery and resource group
  as the course images, because the package id reuses acgRG and galleryImageName. Moving it
  elsewhere means composing from its own variables.

## [1.6.0.0] 6.11.2026
[main]
### Change
  renamed the idleVM parameter to idleHibernate, with allowed values Enabled and Disabled
  in place of Yes and No, defaulting to Disabled.
  renamed the idleVm output to idleHibernate.
  new parameter idleHibernateAppVersionId, the gallery application version installed when
  idleHibernate is Enabled. Not on the UI - it is not a coach decision.
  Updated contentVersion to 1.6.0.0
  Updated contentVersion for windowsVm to 1.4.0.0
### Note
  BREAKING for anything outside this repository. The IdleShutdown tag is now IdleHibernate,
  its values are Enabled/Disabled rather than Yes/No, and the idleVm output is now
  idleHibernate. Automation that filters on the old key, the old values or the old output
  name stops matching the moment this is published. TAGS.md records who reads what.
  idleHibernateAppVersionId defaults to the IdleHibernation application in the trainingacg
  gallery, at versions/latest. Setting it to an empty string installs nothing, and check 15
  warns if the default is ever emptied.
  two things about that default are worth knowing. The Microsoft documentation for
  packageReferenceId only ever specifies {version}; "latest" is documented for gallery
  IMAGE versions, not for application versions, so it is unverified here - the first
  deployment will say. And the subscription GUID is now written into a template published
  to a public repository, where every other subscription reference in this folder is read
  from the routeway Key Vault instead.

## [1.5.0.0] 6.11.2026
[main]
### Change
  every virtual machine now gets a system-assigned managed identity, and the VM Idle Self
  Hibernate custom role is assigned to that identity on the machine itself - so a machine
  can hibernate itself when idle and can do nothing else.
  new parameter idleHibernateRoleDefinitionId, the GUID of that custom role, passed through
  to windowsVm.json. It is deliberately not on the UI: it is not a coach decision.
  new output vmPrincipalId, the array of machine identity principal ids, for automation
  that needs to find them.
  Updated contentVersion to 1.5.0.0
  Updated contentVersion for windowsVm to 1.3.0.0
### Note
  the default is the role GUID a23c0eed-355e-417d-9759-144c48a84c68, resolved through
  subscriptionResourceId. Setting the parameter to an empty string skips the assignment,
  and check 14 warns if the default is ever emptied.
  the assignment needs Microsoft.Authorization/roleAssignments/write on the resource group,
  which means Owner or User Access Administrator. A coach without it cannot deploy at all
  unless the parameter is empty - that is what the empty escape hatch is for.
  the identity is created either way. Only the role assignment is conditional.

## [1.4.0.0] 6.11.2026
[main]
### Change
  the DNS collision fix now applies to the machine name, not just the public IP DNS label.
  A VM with no public IP still gets a DNS record, created from its host name, so two courses
  with the same VM name and coach initials collided there even after the public IP label was
  fixed. Every machine name now carries a 3 character suffix from
  uniqueString(resourceGroup().id) - see the four module entries below.
  vmName gained minLength 3 and maxLength 8, and deliveringCoachInitials minLength and
  maxLength 2. The 15 character Windows host name limit is only safe if both are bounded,
  and a template deployed from the CLI does not go through the UI regex.
  Updated contentVersion to 1.4.0.0
  Updated contentVersion for windowsVm to 1.2.0.0, networkInterface to 1.2.0.0, publicIP to
  1.1.0.0 and shutdownSchedule to 1.1.0.0
### Note
  the budget is exact: vmName 8 + initials 2 + suffix 3 + machine number 2 = 15. Raising any
  of the four means lowering another. tools/Test-Templates.ps1 check 13 does that arithmetic
  from the parameters themselves and fails if it comes to more than 15, and also fails if the
  UI regex allows a longer name than the template does.
  the vmNamePrefix output still returns the bare vmName, unchanged, because other automation
  reads it. It does not reflect the suffix.
  existing machines are untouched. Redeploying an existing course with the same parameters
  will now produce differently named machines, because the name itself has changed - it is a
  new VM, not an update to the old one.

## [1.3.0.0] 6.11.2026
[main]
### Change
  rdpPublish now controls whether a public IP address is deployed. Yes means the RDP
  publishing automation reaches these machines, so they are built with no public IP of
  their own; No keeps the previous behaviour, one public IP and DNS label per machine.
  new deployPublicIp variable, equals(rdpPublish, 'No'), read in all three places that
  need it so they cannot drift apart.
  DeployPublicIPAddress is now conditional on it.
  DeployNetworkInterface is passed publicIpEnabled, so the NIC leaves the public IP off
  its ip configuration rather than pointing at one that was never created.
  the virtualMachineFQDN output is now conditional on it - there is no FQDN to return, and
  referencing the outputs of a deployment that was skipped fails the deployment.
  rdpPublish description rewritten to say what each value now does.
  Updated contentVersion to 1.3.0.0
  Updated contentVersion for networkInterface module to 1.1.0.0
### Note
  DeployNetworkInterface still dependsOn DeployPublicIPAddress. A dependency on a skipped
  conditional deployment is satisfied rather than failing, so this is left as it is.
  tools/Test-Templates.ps1 gained a check that the three halves of the gate agree - a
  conditional public IP deployment, the publicIpEnabled pass, and the FQDN output
  condition, all reading the same expression. Removing one of the three is the way this
  breaks, and two of those three only fail at deployment time.
  outbound internet is unaffected on a machine with no public IP. The vnet and subnet are
  pre-created with the resource group and the subnet's route table sends internet traffic to
  the firewall, which is an explicit outbound method - so default outbound access, and its
  retirement, never applied to these machines. What the firewall must allow is
  raw.githubusercontent.com, for the DSC archive and the NVIDIA driver script. See README.md.

## [1.2.0.0] 4.11.2026
[main]
### Fix
  _moduleRepo still read /deployment/vmdeployment/modules - inherited from serverMain when this
  folder was created, and missed because the path rewrite only covered files under modules/.
  Every module would have been fetched from the other folder and 404'd, since windowsVm.json
  and shutdownSchedule.json do not exist there. Now /deployment/vmdeployment-single/modules.
  tools/Test-Templates.ps1 gained a check for this: any _moduleRepo path must name the folder
  the templates are actually in. The templateLink version check could not catch it, because it
  finds the module by filename locally and never looks at the rest of the URL.
### Change
  the four network deployments - DeployNetworkSecurityGroup, DeployVirtualNetwork,
  DeployPublicIPAddress and DeployNetworkInterface - are now declared here directly instead of
  going through the network module. Names, conditions, dependsOn and parameter values are
  unchanged; every parameter the wrapper took was a straight pass-through of a same-named
  parameter, so the blocks moved verbatim.
  DeployVm now depends on DeployNetworkInterface rather than DeployNetwork.
  virtualMachineFQDN reads reference('DeployPublicIPAddress').outputs.FQDN.value directly,
  one hop shorter.
  Updated contentVersion to 1.2.0.0
### Note
  the wrapper existed to stop the four blocks being written twice, once in serverMain and once
  in desktopMain. With one main template there was no duplication left for it to prevent, so it
  was pure indirection. It would earn its place again if a second main template ever returns.
  a side effect worth having: check 2 only follows templateLinks from the main template, so the
  four leaf module versions were never being checked while they sat behind the wrapper. They
  are now.

## [1.1.0.0] 4.11.2026
[main]
### Add
  new hibernationEnabled parameter, type bool, default false, passed to the windowsVm module.
  Hibernation is now a per-deployment choice for both platforms rather than being hard-coded
  per platform.
  Updated contentVersion to 1.1.0.0
  Updated contentVersion for windowsVm module to 1.1.0.0
### Change
  the rdpPublish description no longer says it is server-only

## [1.0.0.0] 4.11.2026
[main]
### Add
  single main template serving both platforms, merged from serverMain 4.4.0.0 and
  desktopMain 4.5.0.0.
  new vmPlatform parameter, passed to the windowsVm module.
  one rwkeyVault map, one courseImageValue map covering all nine programmes, one set of
  outputs, one copy of the four network deployments and the shutdown schedule.
  merged allowedValues where the two templates differed: vmSize now lists all 14 sizes,
  apprenticeshipProgramme all nine programmes, bootcampCourse all three bootcamp images.
  patchMode keeps both dimensions - ImageDefault for a non-Windows osPlatform, otherwise
  Manual for server and AutomaticByOS for client.
  new vmPlatform output so the deployment's Outputs blade records which platform was built.
### Note
  three deployments: DeployNetwork, DeployVm, DeployShutdownSchedule.
  the postgresPassword Key Vault reference is now on the single VM deployment, so it is read
  for both platforms. See DESIGN.md for why that is preferred over two conditional deployments.

# Modules

## [1.8.0.0] 9.11.2026
[windowsVm]
### Change
  additionalCapabilities.hibernationEnabled now also tests vmPlatform, so hibernation is
  forced off for WindowsServer whatever is passed in. Windows Server does not support
  hibernation while Hyper-V is enabled.
  Updated contentVersion to 1.8.0.0
### Note
  the UI change in ui.json 1.6.0.0 hides the box, which covers a portal deployment. This
  covers the deployments that never see the UI. Both are needed and check 20 fails if
  either goes missing.
  the hibernationBySize lookup is still inside the true branch of the if, so an
  unsupported size is still consulted only when hibernation was actually asked for.
  the Hiberbation tag still reports the REQUESTED value, not the effective one. A server
  deployment passing hibernationEnabled true from a pipeline would be tagged True while
  the machine has hibernation off. That was already true when the size did not support it;
  it is not made worse here and the tag format is deliberately unchanged because other
  automation may read it.

## [1.7.0.0] 9.11.2026
[windowsVm]
### Change
  the four extensions are now chained so they install one at a time on each machine, in
  the order NvidiaGPUDriver, AMDGpuDriver, GuestAttestation, Microsoft.PowerShell.DSC.
  Before this they all depended only on the virtual machine, so up to three ran at once.
  Updated contentVersion to 1.7.0.0
### Note
  pre-emptive, not a fix for a seen failure. The AzurePolicyforWindows failure on 9.11.2026
  was one extension racing itself during a handler upgrade, which chaining would not have
  prevented. This reduces contention on a machine that was running three installs at once.
  EVERY extension depends on EVERY earlier extension, not just the previous one. This is
  deliberate and the naive version is broken: ARM removes a skipped conditional resource
  from the dependencies rather than passing on its own, so A -> B -> C severs when B is
  skipped and C falls back to depending on the machine alone. Three of these four are
  conditional, so a single chain would come apart in the ordinary case.
  every dependency uses its own copy loop index, so the chain is within one machine. If it
  used another loop index the machines would build one after another instead of together,
  turning a 20 machine deployment into 80 sequential installs.
  the common case is unchanged. On a server or a non GPU client with attestation off, all
  three of the DSC extension dependencies are removed and it waits only for the machine,
  exactly as before.
  the order puts the GPU drivers first because a driver install can restart the machine,
  and a restart part way through DSC is the worst of the four failure modes. The two
  drivers are mutually exclusive by VM size, so at most one of them ever runs. Note that
  the restart behaviour of install-nvidia-drivers.ps1 has not been verified - the ordering
  is the cautious choice, not a measured one.
  check 19 fails if the chain is severed, reversed, scoped to the wrong loop, or if an
  extension is added that the chain order does not mention.

## [1.6.0.0] 9.11.2026
[windowsVm]
### Change
  removed the AzurePolicyforWindows extension (Microsoft.GuestConfiguration /
  ConfigurationforWindows) and its policyLoop copy loop.
  Updated contentVersion to 1.6.0.0
### Note
  it failed a multi machine deployment on 9.11.2026 and took the whole DeployVm with it.
  The cause is in the handler, not here: the VM logs show the handler being upgraded from
  1.29.116.0 to 1.29.123.0 at the same moment the extension was being installed, so two
  enable processes unzipped GC.zip into the same directory. One deleted the binaries while
  the other was mid-unzip, and both then failed to Import-Module GCService.psm1. The
  handler takes its own lock after the unzip, not before, so nothing stopped it.
  it appeared when deploying several machines because each machine runs its own race and
  one failure fails the deployment - not because the machines interact. 1.29.116.0 looks
  to be baked into the gallery image, so every machine upgrades on first boot and every
  machine is exposed.
  the replacement is the built-in initiative "Deploy prerequisites to enable Guest
  Configuration policies on virtual machines", which is what Microsoft documents for
  deploying this at scale. It installs the extension and the system-assigned managed
  identity the extension requires, outside the coach deployment, so a flaky extension can
  no longer fail a course build. ASSIGNING THAT INITIATIVE IS A SEPARATE AZURE CHANGE AND
  IS NOT DONE BY THIS TEMPLATE.
  nothing is lost in the meantime. The extension needs guest configuration assignments to
  do anything, and it needs a managed identity, which these machines only gained in
  1.5.0.0. It has been an idle agent for as long as it has been here.
  check 18 fails if a Microsoft.GuestConfiguration extension is declared again.

## [1.5.0.0] 6.11.2026
[windowsVm]
### Change
  replaced the idleHibernateAppVersionId parameter with idleHibernateAppName and
  idleHibernateAppVersion, and added the idleHibernateAppPackageId variable, which composes
  the package id from parameters('subscriptionId'), variables('acgRG') and
  variables('galleryImageName') - the same three pieces imageReference is built from.
  the install gate now tests idleHibernateAppName rather than the old resource id.
  Updated contentVersion to 1.5.0.0
### Note
  reusing acgRG and galleryImageName is the point: the application and the images come from
  the same gallery, so they stay in step through one variable rather than two. It does mean
  the application cannot live anywhere else without new variables.

## [1.4.0.0] 6.11.2026
[windowsVm]
### Change
  the IdleShutdown tag is now IdleHibernate, and its value comes from the renamed
  idleHibernate parameter - Enabled or Disabled rather than Yes or No.
  new parameter idleHibernateAppVersionId and a new applicationProfile on the virtual
  machine, which installs that gallery application when idleHibernate is Enabled and the
  id is not empty. Built with if(...) and json('null'), the same idiom securityProfile
  and licenseType already use, so the property is absent rather than empty when off.
  Updated contentVersion to 1.4.0.0
### Note
  treatFailureAsDeploymentFailure is false, so a bad application package degrades the
  course rather than failing the whole deployment. The trade is that a failed install is
  silent - it shows on the VM extension status, not in the deployment result.
  order is 1 because there is only one application. It is set explicitly so adding a
  second one later is an addition rather than a rewrite.

## [1.3.0.0] 6.11.2026
[windowsVm]
### Change
  the virtual machine now declares identity type SystemAssigned.
  new resource, a copy-looped Microsoft.Authorization/roleAssignments scoped to each
  machine, granting the VM Idle Self Hibernate role to that machine's own identity. The
  assignment name is guid(vm resource id, role definition id), so a redeployment of the
  same machine reuses the same assignment rather than creating a second one.
  new parameter idleHibernateRoleDefinitionId. Empty skips the assignment.
  new output vmPrincipalId.
  Updated contentVersion to 1.3.0.0
### Note
  the scope is the single machine, not the resource group, so one machine's identity
  cannot hibernate another. principalType is ServicePrincipal, which is what a
  system-assigned identity is, and setting it avoids the replication delay error that
  comes of Azure not yet seeing a brand new principal.

## [1.2.0.0] 6.11.2026
[windowsVm]
### Change
  vmNamePrefix is now vmName + coach initials + a 3 character nameSuffix taken from
  uniqueString(resourceGroup().id). This changes the VM name, the OS disk name, the NIC
  it looks up, every extension name and osProfile.computerName - which is the one that
  matters, because that is the name DNS registers.
  Updated contentVersion to 1.2.0.0
### Note
  the suffix is derived from the resource group id, so every module computes the same
  value and the VM still finds its own NIC. Check 13 fails if the four modules that build
  this prefix ever disagree.

## [1.1.0.0] 4.11.2026
[windowsVm]
### Add
  new hibernationEnabled parameter, and a hibernationBySize map covering every size the template
  allows. additionalCapabilities.hibernationEnabled now reads
  if(hibernationEnabled, hibernationBySize[vmSize].supported, false()) - so hibernation is only
  ever requested on a size that supports it. A size missing from the map fails the deployment
  loudly, which is deliberate: adding a VM size means deciding its hibernation support.
  Supported per Microsoft's hibernation overview: Dsv5, Dasv5 and NVv4. Not supported: all
  B-series, all v3 sizes, NV12s_v3 and NC4as_T4_v3.
### Change
  hibernation is no longer derived from the platform, and no longer tied to the Trusted Launch
  condition. It was previously false for server and true for client, but only applied when
  securityType was TrustedLaunch - which is unreachable, so it had never taken effect on any
  machine.
  the RdpPublish and Hiberbation tags now go on both platforms. The Hiberbation tag carries the
  real value, string(hibernationEnabled), instead of the literal False.
  VM tags are a single vmTags object again - the union() and serverOnlyVmTags that existed to
  keep those two tags off client builds are gone.
  Updated contentVersion to 1.1.0.0
### Note
  the Hiberbation tag key is still misspelled. Renaming it is still the open question in
  TAGS.md, because other automation may filter on it.
  the DSC ResourceType tag is still server-only, and still uses union() for that reason.

## [1.0.0.0] 4.11.2026
[windowsVm]
### Add
  single VM module serving both platforms, merged from windowsServer 4.1.0.0 and
  windowsDesktop 4.2.0.0. The seventeen differences between them are now if() expressions on
  vmPlatform: image map, DSC archive, script and function prefix, licence type, hibernation,
  automatic updates, and the platform-specific tags.
  the two operatingSystemValues maps are merged into one. Their keys do not overlap, so the
  lookup is unambiguous - 20 course keys in all.
  VM and DSC tags are assembled with union(), so RdpPublish, Hiberbation and the DSC
  ResourceType tag appear on server builds only, exactly as before.
  the Nvidia and AMD GPU driver extensions keep a platform clause as well as their vmSize
  condition, so they still only run for client builds. Dropping the clause would close the
  server GPU gap - see DESIGN.md.
### Note
  postgresPassword is declared and unused, as in windowsDesktop. It is read by other
  automation.

## [1.1.0.0] 4.11.2026
[network]
### Remove
  deleted. Its four deployments moved into main.json - see main 1.2.0.0. The module only ever
  grouped four templateLinks; it declared no Azure resources of its own.

## [1.0.0.0] 4.11.2026
[network]
### Add
  copied unchanged from vmdeployment/modules/network.json 4.0.1.0, with the module repository
  path pointed at deployment/vmdeployment-single/modules.

## [1.2.0.0] 6.11.2026
[networkInterface]
### Change
  vmNamePrefix now carries the 3 character nameSuffix, so the NIC and the public IP it
  attaches are named in step with the VM. See main 1.4.0.0.
  Updated contentVersion to 1.2.0.0

## [1.1.0.0] 6.11.2026
[networkInterface]
### Add
  new publicIpEnabled parameter, type bool, default true. False leaves the network
  interface with a private address only, for when RDP is published through the external
  automation and no public IP is deployed. See main 1.3.0.0.
### Change
  the ip configuration is now assembled with union() - a constant ipConfigCommon half, and
  a per-machine publicIPAddress half built by a variable copy loop and included only when
  publicIpEnabled is true. This is the same union() idiom the VM module uses for its
  conditional tags, and it avoids relying on a null property being dropped.
  pipDeleteOption description notes that it is ignored when publicIpEnabled is false.
  Updated contentVersion to 1.1.0.0

## [1.0.0.0] 4.11.2026
[networkInterface]
### Add
  copied unchanged from vmdeployment/modules/networkInterface.json 4.1.0.0.

## [1.0.0.0] 4.11.2026
[networkSecurityGroup]
### Add
  copied unchanged from vmdeployment/modules/networkSecurityGroup.json 4.1.0.0.
### Note
  RDP remains open to the internet by design.

## [1.1.0.0] 6.11.2026
[publicIP]
### Change
  vmNamePrefix now carries the 3 character nameSuffix, so the public IP is named in step
  with the VM. See main 1.4.0.0.
  the separate 4 character dnsSuffix variable is gone, and domainNameLabel no longer
  appends it. The prefix now carries a suffix from the same uniqueString, so the label
  had two of them. The DNS label is still unique per resource group; the uniqueness is
  3 characters rather than 4, from one source instead of two.
  the parameter reference spelled deliveringCoachinitials, which ARM resolved anyway,
  now matches the declared name.
  Updated contentVersion to 1.1.0.0

## [1.0.0.0] 4.11.2026
[publicIP]
### Add
  copied unchanged from vmdeployment/modules/publicIP.json 4.1.0.0, including the 4 character
  uniqueString DNS suffix.

## [1.0.0.0] 4.11.2026
[virtualNetwork]
### Add
  copied unchanged from vmdeployment/modules/virtualNetwork.json 4.1.0.0.

## [REMOVED] 17.11.2026
[shutdownSchedule]
### Change
  the module is deleted. Azure Policy creates the auto-shutdown schedule. See main
  1.12.0.0 for the evidence and the consequences.
### Note
  it last shipped at 1.1.0.0. The entries below are kept as the record of what it did.

## [1.1.0.0] 6.11.2026
[shutdownSchedule]
### Change
  vmNamePrefix now carries the 3 character nameSuffix, so the schedule name and its
  targetResourceId still point at the VM. See main 1.4.0.0.
  Updated contentVersion to 1.1.0.0

## [1.0.0.0] 4.11.2026
[shutdownSchedule]
### Add
  copied unchanged from vmdeployment/modules/shutdownSchedule.json 4.0.1.0.
