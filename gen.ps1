param([string]$Cantidad='')
Add-Type -AssemblyName System.Drawing
$dir=Split-Path -Parent $MyInvocation.MyCommand.Path
$src=Join-Path $dir 'base3.png'
if(-not (Test-Path $src)){Write-Host 'Falta base3.png' -ForegroundColor Red; Read-Host; exit}
if($Cantidad -eq ''){ $Cantidad=Read-Host 'Valor a enviar' }
$n=[double]($Cantidad -replace '[^0-9]','')
$Monto='$ '+$n.ToString('N2',[Globalization.CultureInfo]::new('es-CO'))
$meses=@('enero','febrero','marzo','abril','mayo','junio','julio','agosto','septiembre','octubre','noviembre','diciembre')
$now=Get-Date
if($now.Hour -lt 12){$hh=$now.ToString('hh:mm')+' a. m.'}else{$hh=$now.AddHours(-12).ToString('hh:mm')+' p. m.'}
$Fecha='{0} de {1} de {2} a las {3}' -f $now.Day,$meses[$now.Month-1],$now.Year,$hh
$Ref='M'+(Get-Random -Min 10000000 -Max 99999999)
$bmp=[System.Drawing.Bitmap]::FromFile($src)
$esc=$bmp.Width/785.0
$g=[System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode=[System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint=[System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$X0=[int](66*$esc); $S=[float](18*$esc); $H=[int](40*$esc)
$F=@(@{Y=980;W=560;T=$Fecha},@{Y=1063;W=340;T=$Monto},@{Y=1148;W=340;T=$Ref},@{Y=1233;W=340;T='314 781 5957'})
foreach($f in $F){ $font=New-Object System.Drawing.Font('Arial',$S,[System.Drawing.FontStyle]::Regular); $tb=[System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255,26,26,26)); $sf=New-Object System.Drawing.StringFormat; $sf.Alignment=[System.Drawing.StringAlignment]::Near; $sf.LineAlignment=[System.Drawing.StringAlignment]::Near; $sf.FormatFlags=[System.Drawing.StringFormatFlags]::NoClip; $rect=New-Object System.Drawing.RectangleF($X0,([int]($f.Y*$esc)),([int]($f.W*$esc)),$H); $g.DrawString($f.T,$font,$tb,$rect,$sf); $tb.Dispose();$font.Dispose();$sf.Dispose() }
$g.Dispose()
$out=Join-Path $dir 'comprobante.png'
if(Test-Path $out){Remove-Item $out -Force}
$bmp.Save($out,[System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
Write-Host ('comprobante: '+$Monto+'  ref '+$Ref)
Start-Process $out
$em=Join-Path $dir 'salida.eml'
if(Test-Path $em){Remove-Item $em -Force}
& powershell -ExecutionPolicy Bypass -File (Join-Path $dir 'genmail.ps1') -Nombre 'Luis Fernando Olave Hinojosa' -Monto $n
$ok=$false
for($k=1;$k -le 20;$k++){ if(Test-Path $em){ $ok=$true; break }; Start-Sleep -Milliseconds 500 }
if(-not $ok){Write-Host 'No se genero el correo' -ForegroundColor Red; Read-Host; exit}
& powershell -ExecutionPolicy Bypass -File (Join-Path $dir 'send.ps1')