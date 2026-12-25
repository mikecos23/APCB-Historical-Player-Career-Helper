Option Explicit
Dim fs, shell, folder, exe, bootstrap, result, problem, logDir, logPath, stream
Set fs = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")
folder = fs.GetParentFolderName(WScript.ScriptFullName)
exe = shell.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\WindowsPowerShell\v1.0\powershell.exe"
bootstrap = fs.BuildPath(folder, "WindowOnly.ps1")
logDir = fs.BuildPath(shell.ExpandEnvironmentStrings("%LOCALAPPDATA%"), "APC Career Card")
logPath = fs.BuildPath(logDir, "startup.log")
problem = ""
On Error Resume Next
If Not fs.FileExists(bootstrap) Then
    problem = "WindowOnly.ps1 is missing from " & folder
Else
    result = shell.Run(Quote(exe) & " -NoLogo -NoProfile -NonInteractive -STA -ExecutionPolicy Bypass -File " & Quote(bootstrap), 0, True)
    If Err.Number <> 0 Then
        problem = "Windows could not start PowerShell. " & Err.Description
    ElseIf result <> 0 Then
        problem = "PowerShell exited with code " & result & "."
    End If
End If
If problem <> "" Then
    Err.Clear
    If Not fs.FolderExists(logDir) Then fs.CreateFolder logDir
    Err.Clear
    Set stream = fs.OpenTextFile(logPath, 8, True, -1)
    If Err.Number = 0 Then
        stream.WriteLine Now & "  " & problem & "  Folder: " & folder
        stream.Close
    End If
    If Err.Number = 0 Then
        problem = problem & vbCrLf & vbCrLf & "Startup log: " & logPath
    Else
        problem = problem & vbCrLf & "Could not write the startup log: " & Err.Description
    End If
    problem = problem & vbCrLf & "Run Check Installation.cmd and see Read Me.txt for help."
    MsgBox problem, vbExclamation, "APC Career Card"
    WScript.Quit 1
End If
Function Quote(value)
    Quote = Chr(34) & value & Chr(34)
End Function
