param([Parameter(Mandatory=$true)][string]$Nombre,[Parameter(Mandatory=$true)][string]$Monto,[string]$Fecha='')
$dir=Split-Path -Parent $MyInvocation.MyCommand.Path
$f=Join-Path $dir 'molde.eml'
if(-not (Test-Path $f)){Write-Host 'Falta molde.eml' -ForegroundColor Red; Read-Host; exit}
$Monto=($Monto -replace '^\$','')
$m=[double]($Monto -replace '[^0-9]','')
$Monto=$m.ToString('N2',[Globalization.CultureInfo]::InvariantCulture)
$L=Get-Content $f
$i0=-1
for($i=0;$i -lt $L.Count;$i++){ if($L[$i] -eq 'Content-Transfer-Encoding: quoted-printable'){ $i0=$i } }
if($i0 -lt 0){Write-Host 'No encontre el cuerpo' -ForegroundColor Red; Read-Host; exit}
$seg=@()
for($i=$i0+1;$i -lt $L.Count;$i++){ if($L[$i] -match '^--'){ break }; $seg+=$L[$i] }
$raw=($seg -join ([string][char]13+[string][char]10)) -replace '=\r\n',''
$b=New-Object Collections.Generic.List[byte]
for($i=0;$i -lt $raw.Length;$i++){ $ch=$raw[$i]; if($ch -eq '=' -and $i+2 -lt $raw.Length -and $raw.Substring($i+1,2) -match '^[0-9A-Fa-f]{2}$'){ $b.Add([Convert]::ToByte($raw.Substring($i+1,2),16)); $i+=2 } else { foreach($x in [Text.Encoding]::UTF8.GetBytes([string]$ch)){ $b.Add($x) } } }
$html=[Text.Encoding]::UTF8.GetString($b.ToArray())
$n=0
$html=[regex]::Replace($html,'YAIRA LILIANA ESCALANTE MU.OZ',{param($m) $script:n++; $Nombre})
$html=[regex]::Replace($html,[regex]::Escape('30,000.00'),{param($m) $script:n++; $Monto})
$now=Get-Date
if($Fecha -eq ''){ $Fecha=$now.ToString('dd/MM/yy a la\s HH:mm') }
$html=[regex]::Replace($html,'15/11/26 a las 16:41',$Fecha)
$out=New-Object Text.StringBuilder
$lin=New-Object Text.StringBuilder
foreach($ch in $html.ToCharArray()){ $code=[int]$ch; if($code -eq 13 -or $code -eq 10){ continue }; if($code -eq 61){ $e='=3D' } elseif($code -eq 32){ $e=' ' } elseif($code -ge 33 -and $code -le 126){ $e=[string]$ch } else { $e=''; foreach($x in [Text.Encoding]::UTF8.GetBytes([string]$ch)){ $e+='=' + $x.ToString('X2') } }; if($lin.Length + $e.Length -gt 72){ $null=$out.AppendLine($lin.ToString()+'='); $null=$lin.Clear() }; $null=$lin.Append($e) }
$null=$out.AppendLine($lin.ToString())
$mid=[guid]::NewGuid().ToString('N')+'@ayn.notificacionesbancolombia.com'
$cab='From: alertasynotificaciones@ayn.notificacionesbancolombia.com
To: anleoquinbank@gmail.com
Subject: Alertas y Notificaciones
Date: '+$now.ToString('r')+'
Message-ID: <'+$mid+'>
MIME-Version: 1.0
Content-Type: text/html; charset=UTF-8
Content-Transfer-Encoding: quoted-printable

'
$dst=Join-Path $dir 'salida.eml'
[IO.File]::WriteAllText($dst,$cab+$out.ToString(),(New-Object Text.UTF8Encoding($false)))
Write-Host ('OK -> '+$dst+'  reemplazos: '+$script:n+'  fecha: '+$Fecha+'  monto: '+$Monto)