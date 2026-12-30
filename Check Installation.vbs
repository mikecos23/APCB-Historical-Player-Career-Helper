Option Explicit
Dim fs, shell, root, checker, cmd, result, env
Set fs = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")
root = fs.GetParentFolderName(WScript.ScriptFullName)
checker = fs.BuildPath(root, "Check Installation.cmd")
If Not fs.FileExists(checker) Then
    MsgBox "Check Installation.cmd is missing. Extract the complete ZIP into a new folder.", vbExclamation, "APCB 2.10.12.6"
    WScript.Quit 1
End If
Set env = shell.Environment("PROCESS")
env("APCB_CHECK_PATH") = checker
shell.CurrentDirectory = shell.ExpandEnvironmentStrings("%SystemRoot%")
cmd = fs.BuildPath(shell.CurrentDirectory, "System32\cmd.exe")
On Error Resume Next
result = shell.Run(Chr(34) & cmd & Chr(34) & " /d /v:off /s /c " & Chr(34) & Chr(34) & "%APCB_CHECK_PATH%" & Chr(34) & Chr(34), 1, True)
If Err.Number <> 0 Then
    MsgBox "Could not start the checker. Run Check Installation.cmd directly.", vbExclamation, "APCB 2.10.12.6"
    WScript.Quit 1
End If
WScript.Quit result
