' Byakuru skin watchdog - starts hidden at boot, keeps the skin injecting
' after every WorkBuddy launch. To disable: delete this file from Startup.
' Paths are auto-detected so WorkBuddy updates (new bundled node version)
' or project folder renames do not break boot. Never show an error dialog.
Option Explicit

Dim sh, fso, node, script, v, sub1, found
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

' --- inject.mjs: locate the project by probing known roots ---
script = ""
Dim roots, r, cand
roots = Array( _
  "D:\Code\WorkBuddy\UI_yunlan\workbuddy-theme", _
  "D:\Code\WorkBuddy\2026-11-19-16-34-56\workbuddy-theme" _
)
For Each r In roots
  cand = r & "\inject.mjs"
  If fso.FileExists(cand) Then
    script = cand
    Exit For
  End If
Next

' --- node: newest bundled version, else PATH ---
node = "node"
v = sh.ExpandEnvironmentStrings("%USERPROFILE%") & "\.workbuddy\binaries\node\versions"
If fso.FolderExists(v) Then
  For Each sub1 In fso.GetFolder(v).SubFolders
    If fso.FileExists(sub1.Path & "\node.exe") Then node = sub1.Path & "\node.exe"
  Next
End If

' --- start silently; if anything is missing, just exit without dialogs ---
If script = "" Then WScript.Quit 0

On Error Resume Next
sh.Run """" & node & """ """ & script & """ --ttl 0", 0, False
On Error GoTo 0
