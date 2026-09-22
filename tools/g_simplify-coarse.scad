// The "after": 1984 triangles down to 848, holes intact.
simplify(0.25) difference() {
    sphere(d=20, $fn=48);
    cylinder(h=30, d=8, center=true, $fn=32);
}
