// The "after": step 4 spans the one boundary loop with a triangle fan, which
// the wireframe shows radiating from a single corner of the top face.
pts = [[-10,-10,-10],[10,-10,-10],[10,10,-10],[-10,10,-10],
       [-10,-10, 10],[10,-10, 10],[10,10, 10],[-10,10, 10]];
fs = [[0,1,2,3], [4,5,1,0], [5,6,2,1], [6,7,3,2], [7,4,0,3]];
mesh_repair() polyhedron(points=pts, faces=fs, convexity=4);
