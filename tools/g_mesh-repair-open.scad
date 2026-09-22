// The "before" of the mesh_repair() pair: a box missing its top face, so the
// inside of the far walls is what you see through the opening. Same camera as
// g_mesh-repair-closed.scad, and drawn WITH edges so the filled fan is
// legible in the other image.
pts = [[-10,-10,-10],[10,-10,-10],[10,10,-10],[-10,10,-10],
       [-10,-10, 10],[10,-10, 10],[10,10, 10],[-10,10, 10]];
fs = [[0,1,2,3], [4,5,1,0], [5,6,2,1], [6,7,3,2], [7,4,0,3]];
polyhedron(points=pts, faces=fs, convexity=4);
