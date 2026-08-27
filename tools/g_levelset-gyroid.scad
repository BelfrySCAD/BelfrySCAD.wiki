// A gyroid: a surface defined only by an equation. Trig is in DEGREES, so
// 360/P turns a period of P mm into a full cycle.
P = 22;
levelset(
    function (x,y,z) sin(360*x/P)*cos(360*y/P) + sin(360*y/P)*cos(360*z/P) + sin(360*z/P)*cos(360*x/P),
    bounds   = [[-16,-16,-16],[16,16,16]],
    isovalue = [-0.35, 0.35],     // a band, so the sheet has thickness
    edge     = 0.55);
