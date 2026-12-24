# The screen, pointer and keyboard of a hosted Windows machine, in the screenshot's pixels:
# screen.ps1 front <process id> | shot <file.png> | click <x> <y> | key <virtual key code, such as 0x1B for Escape>
# `front` puts a program's window at the screen's corner, since Windows opens each at another place.
param([Parameter(Mandatory)][ValidateSet('front', 'shot', 'click', 'key')]$Action, $First, $Second)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace Native -Name User -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
[DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint x, uint y, uint data, UIntPtr extra);
[DllImport("user32.dll")] public static extern void keybd_event(byte key, byte scan, uint flags, UIntPtr extra);
[DllImport("user32.dll")] public static extern uint MapVirtualKey(uint key, uint kind);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr window);
[DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr window, IntPtr after, int x, int y, int width, int height, uint flags);
'@
[Native.User]::SetProcessDPIAware() | Out-Null
switch ($Action) {
    'front' {
        $window = (Get-Process -Id $First).MainWindowHandle
        if ($window -eq 0) { throw "process $First shows no window" }
        [Native.User]::SetWindowPos($window, [IntPtr]::Zero, 0, 0, 0, 0, 1) | Out-Null # its size kept
        [Native.User]::SetForegroundWindow($window) | Out-Null
        Start-Sleep -Milliseconds 300
    }
    'shot' {
        $area = [Windows.Forms.Screen]::PrimaryScreen.Bounds
        $image = New-Object Drawing.Bitmap $area.Width, $area.Height
        [Drawing.Graphics]::FromImage($image).CopyFromScreen($area.Location, [Drawing.Point]::Empty, $area.Size)
        $image.Save([IO.Path]::GetFullPath([IO.Path]::Combine($PWD.Path, $First)), [Drawing.Imaging.ImageFormat]::Png)
    }
    'click' {
        [Native.User]::SetCursorPos($First, $Second) | Out-Null
        Start-Sleep -Milliseconds 300
        [Native.User]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 50
        [Native.User]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
    }
    'key' {
        $scan = [Native.User]::MapVirtualKey([byte]$First, 0)
        foreach ($flags in 0, 2) {
            [Native.User]::keybd_event([byte]$First, $scan, $flags, [UIntPtr]::Zero)
            Start-Sleep -Milliseconds 50
        }
    }
}
