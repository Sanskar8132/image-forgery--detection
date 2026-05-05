# Activate venv and set TCL/TK library paths for tkinter
.\.venv\Scripts\Activate.ps1
$env:TCL_LIBRARY = "C:\Users\Sanskar\AppData\Local\Programs\Python\Python313\tcl\tcl8.6"
$env:TK_LIBRARY = "C:\Users\Sanskar\AppData\Local\Programs\Python\Python313\tcl\tk8.6"

# Run GUI.py
python GUI.py
