' Double-click this file to open the Honda Accord Shop Manual in your browser.
' It silently starts a local file server (if not already running) and opens the manual page.

Set objShell = CreateObject("WScript.Shell")
Set objHttp  = CreateObject("MSXML2.XMLHTTP")

strDir  = "C:\Users\saske\Dropbox\Accord_ESM"
strUrl  = "http://localhost:8743/esm7gen/HONDAESM.HTML"
strPing = "http://localhost:8743/esm7gen/HONDAESM.HTML"

' Check whether the server is already running
serverRunning = False
On Error Resume Next
objHttp.Open "GET", strPing, False
objHttp.Send
If Err.Number = 0 And objHttp.Status = 200 Then
    serverRunning = True
End If
On Error Goto 0

If Not serverRunning Then
    ' Start the local server in the background (hidden window, keeps running)
    objShell.Run "powershell -NoProfile -ExecutionPolicy Bypass -File """ & strDir & "\serve.ps1""", 0, False

    ' Wait for the server to come up (poll for a few seconds)
    Dim i
    For i = 1 To 20
        WScript.Sleep 500
        On Error Resume Next
        Err.Clear
        objHttp.Open "GET", strPing, False
        objHttp.Send
        If Err.Number = 0 And objHttp.Status = 200 Then
            Exit For
        End If
        On Error Goto 0
    Next
End If

' Open the manual in the default browser
objShell.Run strUrl
