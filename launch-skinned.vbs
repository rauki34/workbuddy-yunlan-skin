' WorkBuddy launcher with auto skin injection.
' Starts the skin watcher (hidden, detached), then WorkBuddy.
' All paths are auto-detected: renaming the project folder, upgrading
' WorkBuddy (new bundled node) or having several node versions installed
' will not break the shortcut. Watcher failure never blocks the launch.
Option Explicit

Dim sh, fso, here, node, skin, wb, v, sub1, best
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

' --- inject.mjs lives next to this launcher ---
here = fso.GetParentFolderName(WScript.ScriptFullName)
skin = here & "\inject.mjs"

' --- node: newest bundled version, fall back to PATH ---
node = ""
best = ""
v = sh.ExpandEnvironmentStrings("%USERPROFILE%") & "\.workbuddy\binaries\node\versions"
If fso.FolderExists(v) Then
  For Each sub1 In fso.GetFolder(v).SubFolders
    If fso.FileExists(sub1.Path & "\node.exe") Then
      If best = "" Or sub1.Name > best Then
        best = sub1.Name
        node = sub1.Path & "\node.exe"
      End If
    End If
  Next
End If
If node = "" Then node = "node"

' --- WorkBuddy install ---
wb = "D:\WorkBuddy\WorkBuddy.exe"
If Not fso.FileExists(wb) Then
  wb = sh.ExpandEnvironmentStrings("%LOCALAPPDATA%") & "\Programs\WorkBuddy\WorkBuddy.exe"
End If

' 1) watcher: hidden + detached; any failure is ignored on purpose
If fso.FileExists(skin) Then
  On Error Resume Next
  sh.Run """" & node & """ """ & skin & """ --ttl 0", 0, False
  On Error GoTo 0
End If

' 2) start WorkBuddy regardless of what happened above
If fso.FileExists(wb) Then
  sh.Run """" & wb & """", 1, False
Else
  MsgBox "WorkBuddy.exe not found:" & vbCrLf & wb, 48, "WorkBuddy"
End If
