// One line per shaping case the section claims: plain Latin, Arabic (joined
// and right-to-left), Devanagari (conjunct + matras). Fonts are the macOS
// ones present on the machine these are rendered from; substitute locally
// available faces if you regenerate elsewhere.
text("BelfrySCAD", size=12, font="Helvetica",
     halign="center", valign="center");
translate([0,-19])
    text("مرحبا", size=15, font="Geeza Pro", halign="center", valign="center",
         direction="rtl", script="arabic", language="ar");
translate([0,-39])
    text("नमस्ते", size=15, font="Devanagari MT", halign="center", valign="center",
         script="devanagari", language="hi");
