# Load in an interactive Windows PowerShell session. No actions on import.
function Get-PTWindow {
    param([Parameter(Mandatory)][int]$ProcessId)
    if (-not ('PtLabNative' -as [type])) {
        Add-Type -AssemblyName System.Drawing
        Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class PtLabNative {
    [StructLayout(LayoutKind.Sequential)] public struct Rect { public int L,T,R,B; }
    [StructLayout(LayoutKind.Sequential)] public struct Point { public int X,Y; }
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h,StringBuilder t,int n);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h,out Rect r);
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h,ref Point p);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
    [DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(Point p);
    [DllImport("user32.dll")] public static extern IntPtr GetAncestor(IntPtr h,uint flags);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr extra);
}
'@
    }
    $proc = Get-Process -Id $ProcessId -ErrorAction Stop
    if ($proc.ProcessName -notmatch '^PacketTracer(?:[0-9.]+)?$') { throw 'Check Packet Tracer process name' }
    $h = [PtLabNative]::GetForegroundWindow()
    [uint32]$ownerId = 0
    [void][PtLabNative]::GetWindowThreadProcessId($h,[ref]$ownerId)
    if ($ownerId -ne $ProcessId) { throw 'Lost PacketTracer focus' }
    $r = New-Object 'PtLabNative+Rect'
    $pt = New-Object 'PtLabNative+Point'
    $caption = New-Object System.Text.StringBuilder 2048
    if (-not [PtLabNative]::GetClientRect($h,[ref]$r) -or -not [PtLabNative]::ClientToScreen($h,[ref]$pt)) { throw 'Cannot measure client area' }
    if ([PtLabNative]::GetWindowText($h,$caption,2048) -lt 1 -or $r.R -lt 1 -or $r.B -lt 1) { throw 'Unidentified window' }
    [pscustomobject]@{ProcessId=$ProcessId;Handle=$h;Title=$caption.ToString();Left=$pt.X;Top=$pt.Y;Width=$r.R;Height=$r.B}
}

function Assert-PTWindow {
    param([Parameter(Mandatory)]$Window)
    $now = Get-PTWindow -ProcessId $Window.ProcessId
    foreach ($key in 'Handle','Title','Left','Top','Width','Height') {
        if ($now.$key -cne $Window.$key) { throw "Window changed: $key" }
    }
}

function Save-PTView {
    param([Parameter(Mandatory)]$Window,[Parameter(Mandatory)][string]$Path)
    Assert-PTWindow $Window
    if ([IO.Path]::GetExtension($Path) -ine '.png') { throw 'Use a new PNG path' }
    $image = [Drawing.Bitmap]::new($Window.Width,$Window.Height)
    try {
        $graphics = [Drawing.Graphics]::FromImage($image)
        try { $graphics.CopyFromScreen($Window.Left,$Window.Top,0,0,$image.Size) } finally { $graphics.Dispose() }
        Assert-PTWindow $Window
        $stream = [IO.File]::Open($Path,[IO.FileMode]::CreateNew)
        try { $image.Save($stream,[Drawing.Imaging.ImageFormat]::Png) } finally { $stream.Dispose() }
    } finally { $image.Dispose() }
}

function Invoke-PTClick {
    param([Parameter(Mandatory)]$Window,[Parameter(Mandatory)][int]$X,[Parameter(Mandatory)][int]$Y)
    Assert-PTWindow $Window
    if ($X -lt 0 -or $Y -lt 0 -or $X -ge $Window.Width -or $Y -ge $Window.Height) { throw 'Outside client area' }
    $pt = New-Object 'PtLabNative+Point'
    $pt.X = $Window.Left + $X
    $pt.Y = $Window.Top + $Y
    if (-not [PtLabNative]::SetCursorPos($pt.X,$pt.Y)) { throw 'Pointer unavailable' }
    Assert-PTWindow $Window
    if ([PtLabNative]::GetAncestor([PtLabNative]::WindowFromPoint($pt),2) -ne $Window.Handle) { throw 'Target obscured' }
    try { [PtLabNative]::mouse_event(2,0,0,0,[UIntPtr]::Zero) } finally { [PtLabNative]::mouse_event(4,0,0,0,[UIntPtr]::Zero) }
}
