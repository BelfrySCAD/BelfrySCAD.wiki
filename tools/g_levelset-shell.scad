// A bounded isovalue range is a shell: everything between two levels.
// The top is cut off so the ring cross-section faces the camera and the
// hollow reads as hollow.
difference() {
    levelset(function (x,y,z) sqrt(x*x + y*y + z*z),
             bounds = [[-22,-22,-22],[22,22,22]], isovalue = [13, 18], edge = 0.4);
    translate([-30, -30, 0]) cube([60, 60, 30]);
}
