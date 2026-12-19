$script:base='https://app.sirpremium.com.co'
$script:dir=$PSScriptRoot
$script:jar=Join-Path $script:dir 'ck2.txt'
$script:pfl=Join-Path $script:dir 'run_payload.json'
$script:res=Join-Path $script:dir 'run_resp.txt'
$script:ua='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
function Login(){
  if(Test-Path $script:jar){Remove-Item $script:jar -Force}
  $h=(curl.exe -s -A $script:ua -c $script:jar "$($script:base)/login") -join "`n"
  $t=[regex]::Match($h,'name="_token" value="([^"]+)"').Groups[1].Value
  if($t -eq ''){return $false}
  $a=@('-s','-A',$script:ua,'-o','nul','-w','%{http_code}|%{redirect_url}')
  $a+=@('-c',$script:jar,'-b',$script:jar,'-X','POST',"$($script:base)/login")
  $a+=@('--data-urlencode',"email=$($script:mail)")
  $a+=@('--data-urlencode',"password=$($script:pass)")
  $a+=@('--data-urlencode',"_token=$t")
  $r=curl.exe @a
  $p=$r -split '\|'
  if($p[0] -ne '302'){return $false}
  if($p[1] -match '/login'){return $false}
  return $true
}
function Pagina(){
  $h=(curl.exe -s -A $script:ua -b $script:jar -c $script:jar "$($script:base)/usuarios") -join "`n"
  if($h -notmatch 'show-usuarios'){return $null}
  $script:tok=[regex]::Match($h,'name="csrf-token" content="([^"]+)"').Groups[1].Value
  $mm=[regex]::Matches($h,'wire:initial-data="([^"]+)"')|?{$_.Groups[1].Value -match 'show-usuarios'}|Select -First 1
  if($null -eq $mm){return $null}
  return [System.Net.WebUtility]::HtmlDecode($mm.Groups[1].Value)|ConvertFrom-Json
}
function Envia($snap,$upd){
  $o=[ordered]@{fingerprint=$snap.fingerprint;serverMemo=$snap.serverMemo;updates=$upd}
  $j=$o|ConvertTo-Json -Depth 20 -Compress
  [IO.File]::WriteAllText($script:pfl,$j,(New-Object Text.UTF8Encoding($false)))
  $a=@('-s','-A',$script:ua,'-o',$script:res,'-w','%{http_code}')
  $a+=@('-b',$script:jar,'-c',$script:jar,'-X','POST')
  $a+=@('-H','Content-Type: application/json','-H','X-Livewire: true')
  $a+=@('-H',"X-CSRF-TOKEN: $($script:tok)",'--data-binary',"@$($script:pfl)")
  $r=curl.exe @a "$($script:base)/livewire/message/show-usuarios"
  $script:code=$r
  if($r -ne '200'){return $null}
  return [IO.File]::ReadAllText($script:res)|ConvertFrom-Json
}
function Abre($snap){
  $u=@(@{type='callMethod';payload=@{id=$snap.fingerprint.id;method='editar';params=@([int]$script:uid)}})
  $r=Envia $snap $u
  if($null -eq $r){return $null}
  $script:datos=$r.serverMemo.data
  return $snap
}