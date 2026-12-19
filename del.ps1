param([string]$Texto='')
$ErrorActionPreference='Stop'
$srv='imap.gmail.com'; $usr='anleoquinbank@gmail.com'; $pwd='zedz iqex oaqs bdgj'
$t=New-Object Net.Sockets.TcpClient; $t.ReceiveTimeout=60000; $t.SendTimeout=60000
$t.Connect($srv,993)
$ssl=New-Object Net.Security.SslStream($t.GetStream()); $ssl.AuthenticateAsClient($srv)
$r=New-Object IO.StreamReader($ssl); $w=New-Object IO.StreamWriter($ssl)
$w.NewLine="`r`n"; $w.AutoFlush=$true
$null=$r.ReadLine()
function Cmd($c,$tag){ $w.WriteLine($c); $o=@(); do{ $l=$r.ReadLine(); if($null -ne $l){$o+=$l} }while($l -notmatch "^$tag "); return $o }
Cmd "a1 LOGIN `"$usr`" `"$pwd`"" 'a1' | Out-Null
Cmd 'a2 SELECT INBOX' 'a2' | Out-Null
if($Texto -ne ''){ $ids=Cmd "a3 UID SEARCH TEXT `"$Texto`"" 'a3' } else { $ids=Cmd 'a3 UID SEARCH ALL' 'a3' }
$uids=@()
foreach($line in $ids){ if($line -match '^\* SEARCH (.+)$'){ $uids=($matches[1] -split ' ') | Where-Object {$_ -ne ''} } }
if($uids.Count -eq 0){ Write-Host 'Sin coincidencias'; exit }
if($uids.Count -gt 15){ $uids=$uids[($uids.Count-15)..($uids.Count-1)] }
$i=0
foreach($u in $uids){
  $i++
  $hd=Cmd "a4 UID FETCH $u (BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])" 'a4'
  $z=(($hd -join ' ') -replace '\s+',' ')
  Write-Host ("{0}. uid {1} :: {2}" -f $i,$u,$z.Substring(0,[Math]::Min(320,$z.Length)))
}
$n=Read-Host 'Numero a eliminar (0 = salir)'
if($n -eq '0'){ Cmd 'a9 LOGOUT' 'a9' | Out-Null; $ssl.Close(); $t.Close(); exit }
$tu=$uids[[int]$n-1]
Cmd "a5 UID STORE $tu +FLAGS (\Deleted)" 'a5' | Out-Null
Cmd 'a6 EXPUNGE' 'a6' | Out-Null
Write-Host ("eliminado uid $tu") -ForegroundColor Green
$chk=Cmd "a7 UID SEARCH UID $tu" 'a7'
Write-Host ("verificacion: " + (($chk -join ' ') -replace '\* SEARCH','').Trim())
Cmd 'a8 LOGOUT' 'a8' | Out-Null
$ssl.Close(); $t.Close()
