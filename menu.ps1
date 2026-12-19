param([string]$Mail='',[string]$Pass='')
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'lw.ps1')
$ids=@(1,2,3,4,5,11,12)
$lbl=@('administrador','mayorista','distribuidor','cliente','super','Roger','editor')
if($Mail -ne ''){
  $script:mail=$Mail
  $script:pass=$Pass
}else{
  $script:mail=Read-Host 'Correo'
  $sec=Read-Host 'Clave' -AsSecureString
  $script:pass=[Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
}
if($script:mail -eq '' -or $script:pass -eq ''){Write-Host 'Credenciales incompletas';exit 1}
if(-not (Login)){Write-Host 'Login rechazado';exit 1}
Write-Host 'Sesion iniciada'
$d=Pagina
if($null -eq $d){Write-Host 'No se pudo abrir el listado';exit 1}
while($true){
  Write-Host ''
  $uid=Read-Host 'Id del usuario'
  if($uid -notmatch '^\d+$'){Write-Host 'Id invalido';continue}
  $script:uid=[int]$uid
  $j=Abre $d
  if($null -eq $j){Write-Host ("No se pudo abrir el usuario (codigo $script:code)");continue}
  $antes=[string]$script:datos.rol_edit
  $ia=[array]::IndexOf($ids,[int]$antes)
  $nn=$(if($ia -ge 0){$lbl[$ia]}else{"($antes)"})
  Write-Host ''
  Write-Host ("Nombre  : " + $script:datos.nombre_edit)
  Write-Host ("Correo  : " + $script:datos.email_edit)
  Write-Host ("Celular : " + $script:datos.celular_edit)
  Write-Host ("Rol     : " + $nn)
  Write-Host ''
  for($i=0;$i -lt $ids.Count;$i++){Write-Host ("{0,2}  {1}" -f $ids[$i],$lbl[$i])}
  Write-Host ' 0  salir'
  $nr=Read-Host 'Opcion'
  if($nr -eq '0'){break}
  if($nr -notmatch '^\d+$'){Write-Host 'Rol invalido';continue}
  $ix=[array]::IndexOf($ids,[int]$nr)
  if($ix -lt 0){Write-Host 'Rol invalido';continue}
  if($antes -eq "$nr"){Write-Host 'Ya tiene ese rol';continue}
  $ok=Read-Host ("Aplicar " + $nn + " -> " + $lbl[$ix] + " (s/n)")
  if($ok -notmatch '^[sS]'){Write-Host 'Cancelado';continue}
  $id=$j.fingerprint.id
  $u=@()
  foreach($f in @('id_edit','nombre_edit','email_edit','celular_edit','usuario_wa_edit')){
    $u+=@{type='syncInput';payload=@{id=$id;name=$f;value=[string]$script:datos.$f}}
  }
  $u+=@{type='syncInput';payload=@{id=$id;name='rol_edit';value="$nr"}}
  $u+=@{type='callMethod';payload=@{id=$id;method='actualizar';params=@()}}
  $r=Envia $j $u
  if($null -eq $r){Write-Host ("El guardado fallo (codigo $script:code)");continue}
  Start-Sleep -Milliseconds 500
  $z=Abre (Pagina)
  if($null -eq $z){Write-Host 'No se pudo verificar';continue}
  $fin=[string]$script:datos.rol_edit
  $if2=[array]::IndexOf($ids,[int]$fin)
  Write-Host ""
  Write-Host ("Rol ahora : " + $(if($if2 -ge 0){$lbl[$if2]}else{"($fin)"}))
  if($fin -eq "$nr"){Write-Host 'Cambio confirmado'}else{Write-Host 'No cambio'}
  $otro=Read-Host 'Otro usuario (s/n)'
  if($otro -notmatch '^[sS]'){break}
}
