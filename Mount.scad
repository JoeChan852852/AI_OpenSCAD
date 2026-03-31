/*
    OpenSCAD Model: Skeletonized Plate (DXF Export Ready)
    Description: 80x80mm square plate with rounded corners, 
                 dual-ring bolt patterns, and skeletonized center.
*/

// --- Parameters ---

// Toggle this to TRUE for DXF export, FALSE for 3D printing/viewing
mode_2d           = true; 

// Plate Dimensions
plate_side        = 80.0;
plate_thickness   = 3.0;
corner_radius     = 5.0;

// Bolt Pattern 1 (Outer)
pcd_1_dia         = 63.6396103; 
hole_1_dia        = 3.0;
hole_1_count      = 8;

// Bolt Pattern 2 (Inner)
pcd_2_dia         = 43.1335137; 
hole_2_dia        = 3.0;
hole_2_count      = 8;

// Skeleton Settings
center_cutout_dia = 32.0;       
skeleton_slots    = true;       

// Rendering Quality
$fn = 100;                      
epsilon = 0.01;                 

// --- Modules ---

module rounded_plate(side, thick, radius) {
    inset = radius;
    limit = side / 2 - inset;
    
    hull() {
        translate([-limit, -limit, 0]) circle(r = radius);
        translate([ limit, -limit, 0]) circle(r = radius);
        translate([ limit,  limit, 0]) circle(r = radius);
        translate([-limit,  limit, 0]) circle(r = radius);
    }
}

module bolt_circle(pcd, hole_d, count) {
    angle_step = 360 / count;
    for (i = [0 : count - 1]) {
        rotate([0, 0, i * angle_step + 45]) 
        translate([pcd / 2, 0, 0])
        circle(d = hole_d);
    }
}

module plate_geometry_2d() {
    difference() {
        // 1. Base Shape
        rounded_plate(plate_side, plate_thickness, corner_radius);
        
        // 2. Bolt Circles
        bolt_circle(pcd_1_dia, hole_1_dia, hole_1_count);
        bolt_circle(pcd_2_dia, hole_2_dia, hole_2_count);
        
        // 3. Center Hole
        circle(d = center_cutout_dia);
        
        // 4. Weight Relief Slots
        if (skeleton_slots) {
            for (r = [22.5, 22.5*3 , 22.5*5, 22.5*7,22.5*9,22.5*11,22.5*13,22.5*15]) {
                rotate([0, 0, r])
                translate([plate_side/3.5, 0, 0])
                hull() {
                    circle(d = 8);
                    translate([12, 0, 0]) circle(d = 4);
                }
            }
        }
    }
}

// --- Logic Switch ---

if (mode_2d) {
    // Output 2D for DXF Export
    plate_geometry_2d();
} else {
    // Output 3D for Visualization/STL
    linear_extrude(height = plate_thickness, center = true) {
        plate_geometry_2d();
    }
}