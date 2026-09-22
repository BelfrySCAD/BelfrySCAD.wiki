// The section's own example, with the four bars ghosted by % so the picture
// shows what was intersected as well as the result. The % pass is for the
// illustration only -- it is not part of intersection_for().
for (a = [0:45:135])
    %rotate([0, 0, a]) cube([100, 20, 20], center=true);
intersection_for (a = [0:45:135])
    rotate([0, 0, a]) cube([100, 20, 20], center=true);
