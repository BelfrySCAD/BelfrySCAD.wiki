import os, sys
os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
from PySide6.QtWidgets import QApplication
from PySide6.QtCore import QTimer
sys.path.insert(0, "src")
from belfryscad.window.library_manager import LibraryManagerWindow, UseLibraryDialog

app = QApplication(sys.argv)

mgr = LibraryManagerWindow()
mgr.resize(1150, 560)
mgr.show()
for i in range(mgr._list_widget.count()):
    if "BOSL2" in mgr._list_widget.item(i).text():
        mgr._list_widget.setCurrentRow(i); break

use = UseLibraryDialog(lambda *a, **k: None)
use.resize(900, 520)
use.show()
# Pick a non-entry file: it shows the description AND the include line
# changing, which is what the surrounding prose describes.
for i in range(use._files.count()):
    if use._files.item(i).text().strip().startswith("gears.scad"):
        use._files.setCurrentRow(i); break

def shoot():
    mgr.grab().save("/tmp/libmgr.png")
    use.grab().save("/tmp/uselib.png")
    print("saved both")
    app.quit()

QTimer.singleShot(9000, shoot)
app.exec()
