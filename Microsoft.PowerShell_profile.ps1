# Path
# Set-Location C:\git

# Oh My Posh
oh-my-posh --init --shell pwsh --config ~\bsobo.omp.json | Invoke-Expression
# Import-Module Terminal-Icons
# Import-Module posh-git

# Aliases
Set-Alias k kubectl -Scope Global
Set-Alias h helm -Scope Global

# Helper functions
function global:.. { Set-Location .. }
function global:... { Set-Location ../.. }
function global:.... { Set-Location ../../.. }
function global:..... { Set-Location ../../../.. }
function global:tf { 
  if ($args[0] -eq "clean" -and $args[1] -eq "init") { Remove-Item -Recurse -Force .terraform/; terraform init }
  elseif ($args[0] -eq "init"){ tf_init($args) } 
  elseif (($args[0] -eq "test") -and ($args[1] -eq "all")){ tf_test_all($args) }
  elseif ($args[0] -eq "switch"){ tf_workspace_select($args) } 
  elseif ($args[0] -eq "import"){ tf_import($args) } 
  # elseif ($args[0] -eq "plan") { tf_plan($args) }
  elseif ($args[0] -eq "preview"){ tf_workspace_select($args) && tf_plan($args) } 
  elseif ($args[0] -eq "previewfall"){ 
    tf previewf test
    tf previewf stag
    tf previewf prod
  } 
  elseif ($args[0] -eq "apply"){ tf_workspace_select($args) && tf_apply($args) } 
  elseif ($args[0] -eq "summarize"){ 
    $filter = $args[1]
    $vars = terraform workspace list | ForEach-Object { $_.Trim('*', ' ') } | Where-Object { $_ -ne "default" -and $_ -ne "" -and ($null -eq $filter -or $_.Contains($filter)) } | Sort-Object -Descending
    ForEach ($var in $vars) { tf_summarize @("summarize", $var) }
    If ($vars.Count -eq 0) { tf_summarize @("summarize") }
  } 
  elseif ($args[0] -eq "list") {
    $filter = $args[1]
    $vars = terraform workspace list | ForEach-Object { $_.Trim('*', ' ') } | Where-Object { $_ -ne "default" -and $_ -ne "" -and ($null -eq $filter -or $_.Contains($filter)) } | Sort-Object -Descending
    ForEach ($var in $vars) { tf_list @("list", $var) }
    If ($vars.Count -eq 0) { tf_list @("list", "") }
  }
  elseif ($args[0] -eq "destroy"){ tf_workspace_select($args) && tf_destroy($args) } 
  else { terraform $args }
}

function tf_header($command, $params){ 
  "------------------------------------------"
  # "Terraform Import (env: $($params[1])))"
  "terraform $command $(tf_env $params) $(($params) | Select-Object -skip 2)"
  "------------------------------------------"
}

# function skip1($params){ return ($params.Select | Select-Object -skip 2) }
function tf_env($params){ return "-var-file=vars/$($params[1]).tfvars" }
function tf_env_exists($env){ return (Test-Path "vars/$env.tfvars") }

function tf_workspace_select($params){ 
  "------------------------------------------"
  "terraform workspace select $($params[1])"
  "------------------------------------------"
  terraform workspace select $params[1]
}

function tf_init($params){ 
  "------------------------------------------"
  "terraform init -reconfigure $(($params) | Select-Object -skip 2)"
  "------------------------------------------"
  terraform init -reconfigure $(($params) | Select-Object -skip 2)
}

function tf_test_all($params){ 
  Get-ChildItem "$PWD\modules\_testing" -Directory | ForEach-Object {
    Write-Host "Running tests in $($_.FullName)" -ForegroundColor Cyan
    # Push-Location $_.FullName; tf init; Pop-Location
    Push-Location $_.FullName; terraform test; Pop-Location
  }
}

function tf_import($params){ 
  tf_header import $params
  terraform import $(tf_env $params) $(($params) | Select-Object -skip 2)
}

function tf_plan($params){
  tf_header plan $params
  terraform plan $(tf_env $params) "-lock=false" "-refresh=false" $(($params) | Select-Object -skip 2)
}

function tf_summarize($params){
  "------------------------------------------"
  "tf-summarize $(($params.Count -gt 1) ? $params[1] : " ")"
  "------------------------------------------"
  # go install github.com/dineshba/tf-summarize@latest
  If ($params.Count -gt 1) { terraform workspace select $params[1] | Out-Null }
  If ($params.Count -gt 1) { terraform plan (tf_env $params) "-out=tfplan" "-lock=false" "-refresh=false" | Out-Null }
  Else { terraform plan "-out=tfplan" "-lock=false" "-refresh=false" | Out-Null }
  tf-summarize tfplan
  Remove-Item tfplan
}

function tf_list($params){
  "------------------------------------------"
  "tf-list $(($params.Count -gt 1) ? $params[1] : " ")"
  "------------------------------------------"
  If ($params.Count -gt 1) { terraform workspace select $params[1] | Out-Null }
  terraform state list
}

function tf_apply($params){ 
  tf_header apply $params
  terraform apply $(tf_env $params) $(($params) | Select-Object -skip 2)
}

function tf_destroy($params){ 
  tf_header destroy $params
  terraform destroy $(tf_env $params) $(($params) | Select-Object -skip 2)
}

function global:bicep {
  if ($args[0] -eq "preview"){ if (bicep_has_env($args)) { bicep_what_if_switch($args) }  } 
  elseif ($args[0] -eq "up"){ if (bicep_has_env($args)) { bicep_create($args) }  } 
}

function bicep_has_env($params){
  return ($params[1] -eq "dev") -or ($params[1] -eq "stag") -or ($params[1] -eq "prod") -or ($params[1] -eq "all")
}

function bicep_what_if_switch($params){
  if (($params[1] -eq "dev") -or ($params[1] -eq "all")) { bicep_what_if $params[2] 'Audio.Test' 'dev' }
  if (($params[1] -eq "stag") -or ($params[1] -eq "all")) { bicep_what_if $params[2] 'Audio.Staging' 'stag' }
  if (($params[1] -eq "prod") -or ($params[1] -eq "all")) { bicep_what_if $params[2] 'Audio.Production' 'prod' }
}

function bicep_what_if($name, $sub, $env){
  "------------------------------------------"
  "--- Bicep Preview (env: $env) ---"
  az deployment sub what-if -n $name -l 'North Europe' -f main.bicep --subscription $sub -p "$env.bicepparam" -x NoChange
}

function bicep_create($params){
  if ($params[1] -eq "dev") { az deployment sub create -c -n $params[2] -l 'North Europe' -f main.bicep --subscription 'Audio.Test' -p dev.bicepparam }
  elseif ($params[1] -eq "stag") { az deployment sub create -c -n $params[2] -l 'North Europe' -f main.bicep --subscription 'Audio.Staging' -p stag.bicepparam   }
  elseif ($params[1] -eq "prod") { az deployment sub create -c -n $params[2] -l 'North Europe' -f main.bicep --subscription 'Audio.Production' -p prod.bicepparam }
}
