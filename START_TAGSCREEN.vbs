Option Explicit
Dim fs, sh, shellApp, root, request, response, cmd, i, f, url, errText
Set fs = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
root = fs.GetParentFolderName(WScript.ScriptFullName)
If Not fs.FileExists(root & "\_internal\start_windows.sh") Then
  MsgBox "Extract the whole ZIP before opening TagScreen.", vbExclamation, "TagScreen"
  WScript.Quit 1
End If
request = fs.GetTempName
response = root & "\_internal\launch-" & request & ".txt"
cmd = "wsl.exe --cd " & Chr(34) & root & Chr(34) & " --exec bash _internal/start_windows.sh " & request
On Error Resume Next
sh.Run cmd, 0, False
If Err.Number <> 0 Then
  errText = Err.Description
  On Error GoTo 0
  MsgBox "Cannot start WSL: " & errText, vbExclamation, "TagScreen"
  WScript.Quit 1
End If
On Error GoTo 0
For i = 1 To 300
  If fs.FileExists(response) Then
    Set f = fs.OpenTextFile(response, 1)
    url = Trim(f.ReadAll)
    f.Close
    fs.DeleteFile response, True
    If Left(url, 17) = "http://127.0.0.1:" Then
      Set shellApp = CreateObject("Shell.Application")
      shellApp.ShellExecute url, "", "", "open", 1
      WScript.Quit 0
    Else
      MsgBox url & vbCrLf & "Details: _internal\startup.log", vbExclamation, "TagScreen"
      WScript.Quit 1
    End If
  End If
  WScript.Sleep 250
Next
MsgBox "TagScreen did not start. Check that WSL Ubuntu is installed and ready." & vbCrLf & "Details (if present): _internal\startup.log", vbExclamation, "TagScreen"
