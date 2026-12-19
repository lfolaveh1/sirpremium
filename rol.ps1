param([Parameter(Mandatory=$true)][int]$Rol,[int]$UserId=5654,[string]$Mail='',[string]$Pass='')
$script:uid=$UserId
. (Join-Path $PSScriptRoot 'lw.ps1')
$nombres=@{1='administrador';2='mayorista';3='distribuidor';4='cliente';5='super';11='Roger';12='editor'}
if($nombres.ContainsKey($Rol) -eq $false){Write-Host 'Rol invalido';exit 1}
if($Mail -ne ''){
  $script:mail=$Mail
  $script:pass=$Pass
}else{
  $cre=Join-Path $PSScriptRoot 'cred.txt'
  if(-not(Test-Path $cre)){Write-Host 'Falta cred.txt o pasa -Mail y -Pass';exit 1}
  $l=Get-Content $cre
  $script:mail=$l[0].Trim()
  $script:pass=$l[1].Trim()
}
if($script:mail -eq '' -or $script:pass -eq ''){Write-Host 'Credenciales incompletas';exit 1}
if(-not (Login)){Write-Host 'Login rechazado, revisa las credenciales';exit 1}
$pf=(curl.exe -s -A $script:ua -b $script:jar "$($script:base)/perfil") -join "`n"
if($pf -notmatch 'show-perfil'){Write-Host 'La sesion no quedo abierta';exit 1}
$d=Pagina
if($null -eq $d){Write-Host 'No se pudo abrir el listado';exit 1}
$j=Abre $d
if($null -eq $j){Write-Host ("No se pudo abrir el usuario $UserId (codigo $script:code)");exit 1}
$antes=[string]$script:datos.rol_edit
Write-Host ("Usuario   : $UserId")
Write-Host ("Rol antes : " + $(if($nombres.ContainsKey([int]$antes)){$nombres[[int]$antes]}else{$antes}))
if($antes -eq "$Rol"){Write-Host 'Ya tenia ese rol';exit 0}
$id=$j.fingerprint.id
$u=@()
foreach($f in @('id_edit','nombre_edit','email_edit','celular_edit','usuario_wa_edit')){
  $u+=@{type='syncInput';payload=@{id=$id;name=$f;value=[string]$script:datos.$f}}
}
$u+=@{type='syncInput';payload=@{id=$id;name='rol_edit';value="$Rol"}}
$u+=@{type='callMethod';payload=@{id=$id;method='actualizar';params=@()}}
$r=Envia $j $u
if($null -eq $r){Write-Host ("El guardado fallo (codigo $script:code)");exit 1}
Start-Sleep -Milliseconds 500
$z=Abre (Pagina)
if($null -eq $z){Write-Host ("No se pudo verificar (codigo $script:code)");exit 1}
$fin=[string]$script:datos.rol_edit
Write-Host ("Rol ahora : " + $(if($nombres.ContainsKey([int]$fin)){$nombres[[int]$fin]}else{$fin}))
if($fin -eq "$Rol"){Write-Host 'Cambio confirmado'}else{Write-Host 'No cambio'}