$listenPort = 5000
$targetMac = "00:E0:27:0E:83:62"  # xeon server interface 1
$targetMac2 = "00:E0:27:0E:83:63"  # xeon server interface 2
$broadcastIP = "255.255.255.255"
$wolPort = 9

# To send 'wol' from another powershell
# "wol" | % { $c=New-Object Net.Sockets.TcpClient("192.168.1.10",5000);$s=$c.GetStream();$w=New-Object IO.StreamWriter($s);$w.AutoFlush=$true;$w.WriteLine($_);$w.Close();$c.Close() }
# On linux
# echo -n "wol" | nc 192.168.1.10 5000
# or
# echo -n "wol" | nc -t 192.168.1.10 5000

function Send-WOL {
    param (
        [string]$mac,
        [string]$broadcast,
        [int]$port
    )

    $macBytes = $mac -split "[:-]" | ForEach-Object { [byte]("0x$_") }

    # Create magic packet (6 x FF + 16 x MAC)
    $packet = [byte[]](,0xFF * 6 + ($macBytes * 16))

    $udpClient = New-Object System.Net.Sockets.UdpClient
    $udpClient.EnableBroadcast = $true
    $udpClient.Connect($broadcast, $port)
    $udpClient.Send($packet, $packet.Length) | Out-Null
    $udpClient.Close()

    Write-Host "Wake-on-LAN packet sent to $mac"
}

$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, $listenPort)
$listener.Start()

Write-Host "Listening on port $listenPort..."

while ($true) {
    $client = $listener.AcceptTcpClient()
    $stream = $client.GetStream()
    $reader = New-Object System.IO.StreamReader($stream)

    $message = $reader.ReadLine()

    if ($message -eq "wol") {
        Write-Host "Received 'wol' command"
        Send-WOL -mac $targetMac -broadcast $broadcastIP -port $wolPort
        Send-WOL -mac $targetMac2 -broadcast $broadcastIP -port $wolPort
    } else {
        Write-Host "Received unknown command: $message"
    }

    $reader.Close()
    $client.Close()
}
