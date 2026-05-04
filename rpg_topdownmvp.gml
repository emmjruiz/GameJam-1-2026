/// obj_controller — Create Event
/// Inicializa el juego completo

// Constantes globales
global.player_speed  = 3;
global.step_size     = 32;   // 1 paso = 32 px
global.max_distance  = 320;  // 10 pasos máximo

// --- Paredes perimetrales ---
with (instance_create_layer(0, 0, "Instances", obj_wall)) {
    wall_w = room_width; wall_h = 32;
}
with (instance_create_layer(0, room_height - 32, "Instances", obj_wall)) {
    wall_w = room_width; wall_h = 32;
}
with (instance_create_layer(0, 32, "Instances", obj_wall)) {
    wall_w = 32; wall_h = room_height - 64;
}
with (instance_create_layer(room_width - 32, 32, "Instances", obj_wall)) {
    wall_w = 32; wall_h = room_height - 64;
}

// --- Crear cuadrícula de pupitres ---
var cols = 5, rows = 3, sx = 150, sy = 150, sp = 100;
global.desk_list = ds_list_create();

for (var r = 0; r < rows; r++) {
    for (var c = 0; c < cols; c++) {
        var d = instance_create_layer(sx + c*sp, sy + r*sp,
                                       "Instances", obj_desk);
        ds_list_add(global.desk_list, d);
    }
}

// --- Asignar pupitre aleatorio ---
var idx = irandom(ds_list_size(global.desk_list) - 1);
global.mi_pupitre = global.desk_list[| idx];
global.mi_pupitre.is_assigned = true;

// --- Crear NPCs ---
repeat (6) {
    instance_create_layer(
        random_range(64, room_width  - 64),
        random_range(64, room_height - 64),
        "Instances", obj_npc
    );
}

// --- Crear jugador junto a su pupitre ---
instance_create_layer(global.mi_pupitre.x + 50,
                      global.mi_pupitre.y,
                      "Instances", obj_player);

/// obj_controller — Draw GUI Event
/// Renderiza el HUD sobre la pantalla

if (!instance_exists(obj_player)) exit;

var p     = obj_player;
var dist  = point_distance(p.x, p.y,
              global.mi_pupitre.x, global.mi_pupitre.y);
var steps = floor(dist / global.step_size);
var left  = max(0, 10 - steps);

// Fondo HUD
draw_set_alpha(0.75);
draw_set_color(c_black);
draw_rectangle(10, 10, 270, 95, false);
draw_set_alpha(1);

// Texto
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_text(20, 18, "Pasos del pupitre: " + string(steps));
draw_text(20, 42, "Pasos restantes:   " + string(left));

// Barra de proximidad
var pct = clamp(steps / 10, 0, 1);
draw_set_color(c_dkgray);
draw_rectangle(20, 68, 260, 83, false);
draw_set_color(merge_color(c_lime, c_red, pct));
draw_rectangle(20, 68, 20 + 240 * pct, 83, false);

// Advertencia
if (steps >= 8) {
    draw_set_color(c_red);
    draw_set_halign(fa_center);
    draw_text(display_get_width() / 2, 15,
              "¡REGRESA A TU PUPITRE!");
}

/// obj_player — Create Event

radius   = 14;
move_spd = global.player_speed;
vx       = 0;
vy       = 0;
col      = make_color_rgb(70, 130, 200);
cam      = camera_get_active();

/// obj_player — Step Event
/// Movimiento, colisión y sistema de pasos/cámara

// 1. Capturar input
var ix = (keyboard_check(vk_right) || keyboard_check(ord("D")))
        - (keyboard_check(vk_left)  || keyboard_check(ord("A")));
var iy = (keyboard_check(vk_down)  || keyboard_check(ord("S")))
        - (keyboard_check(vk_up)    || keyboard_check(ord("W")));

// 2. Normalizar diagonal
if (ix != 0 && iy != 0) {
    vx = ix * move_spd * 0.7071;
    vy = iy * move_spd * 0.7071;
} else {
    vx = ix * move_spd;
    vy = iy * move_spd;
}

// 3. Mover con colisión precisa (eje por eje)
scr_move_collide(id, vx, vy, radius);

// 4. Calcular distancia y pasos
var dist  = point_distance(x, y,
              global.mi_pupitre.x, global.mi_pupitre.y);
var steps = floor(dist / global.step_size);

// 5. Teleportar si supera 10 pasos
if (steps > 10) {
    x = global.mi_pupitre.x + 50;
    y = global.mi_pupitre.y;
    dist = 0;
}

// 6. Efecto de "escenario infinito" — zoom progresivo
var base_w = 640, base_h = 480;
var zoom   = 1 + (dist / global.max_distance) * 1.5;
var new_w  = base_w * zoom;
var new_h  = base_h * zoom;

camera_set_view_size(cam, new_w, new_h);
camera_set_view_pos(cam, x - new_w/2, y - new_h/2);

/// obj_player — Draw Event
/// Dibuja círculo con sombra y detalle

// Sombra
draw_set_color(c_black);
draw_set_alpha(0.3);
draw_circle(x + 3, y + 4, radius, false);
draw_set_alpha(1);

// Cuerpo
draw_set_color(col);
draw_circle(x, y, radius, false);

// Borde
draw_set_color(make_color_rgb(30, 70, 140));
draw_circle(x, y, radius, true);

// "Ojo"
draw_set_color(c_white);
draw_circle(x - 3, y - 3, 4, false);
draw_set_color(c_black);
draw_circle(x - 3, y - 3, 2, false);

/// obj_desk — Create Event

desk_size   = 36;
is_assigned = false;
col_normal  = make_color_rgb(180, 140, 90);
col_gold    = make_color_rgb(255, 215, 0);

/// obj_desk — Draw Event
/// Cuadrado con sombra y marca si está asignado

var h = desk_size / 2;
var c = is_assigned ? col_gold : col_normal;

// Sombra
draw_set_color(c_black);
draw_set_alpha(0.25);
draw_rectangle(x-h+4, y-h+4, x+h+4, y+h+4, false);
draw_set_alpha(1);

// Cuerpo
draw_set_color(c);
draw_rectangle(x-h, y-h, x+h, y+h, false);

// Borde
draw_set_color(make_color_rgb(100, 70, 30));
draw_rectangle(x-h, y-h, x+h, y+h, true);

// Símbolo del pupitre asignado
if (is_assigned) {
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(x, y, "★");
}

/// obj_wall — Create Event
/// wall_w y wall_h son asignados desde obj_controller

wall_w = 32;
wall_h = 32;
col    = make_color_rgb(60, 60, 70);

/// obj_wall — Draw Event
/// Rectángulo sólido con textura de cuadrícula

// Cuerpo
draw_set_color(col);
draw_rectangle(x, y, x + wall_w, y + wall_h, false);

// Patrón de líneas (textura ladrillo)
draw_set_color(make_color_rgb(40, 40, 50));
var sp = 16;
for (var lx = x; lx < x + wall_w; lx += sp)
    draw_line(lx, y, lx, y + wall_h);
for (var ly = y; ly < y + wall_h; ly += sp)
    draw_line(x, ly, x + wall_w, ly);

// Borde exterior
draw_set_color(make_color_rgb(20, 20, 30));
draw_rectangle(x, y, x + wall_w, y + wall_h, true);

/// obj_npc — Create Event

radius          = 14;
spd             = 1.5;
dir_move        = random(360);
change_timer    = 0;
change_interval = irandom_range(60, 180);
col             = make_color_rgb(200, 80, 80);

/// obj_npc — Step Event
/// Movimiento errático con detección de colisión básica

// Cambiar dirección aleatoriamente
change_timer++;
if (change_timer >= change_interval) {
    dir_move        = random(360);
    change_interval = irandom_range(60, 180);
    change_timer    = 0;
}

var nx = x + lengthdir_x(spd, dir_move);
var ny = y + lengthdir_y(spd, dir_move);
var hit = false;

// Límites del room
if (nx < 50 || nx > room_width-50
 || ny < 50 || ny > room_height-50) hit = true;

// Colisión con pupitres
with (obj_desk) {
    var h = desk_size / 2;
    if (rectangle_in_circle(x-h, y-h, x+h, y+h,
                            other.nx, other.ny, other.radius))
        other.hit = true;
}

if (hit) {
    dir_move = (dir_move + irandom_range(90, 270)) mod 360;
} else {
    x = nx; y = ny;
}

/// obj_npc — Draw Event
/// Triángulo orientado en la dirección de movimiento

var r = radius;
var ax = x + lengthdir_x(r, dir_move);
var ay = y + lengthdir_y(r, dir_move);
var bx = x + lengthdir_x(r, dir_move + 135);
var by = y + lengthdir_y(r, dir_move + 135);
var cx = x + lengthdir_x(r, dir_move - 135);
var cy = y + lengthdir_y(r, dir_move - 135);

// Sombra
draw_set_color(c_black);
draw_set_alpha(0.25);
draw_triangle(ax+3, ay+4, bx+3, by+4, cx+3, cy+4, false);
draw_set_alpha(1);

// Cuerpo
draw_set_color(col);
draw_triangle(ax, ay, bx, by, cx, cy, false);

// Borde
draw_set_color(make_color_rgb(140, 40, 40));
draw_triangle(ax, ay, bx, by, cx, cy, true);

/// @func  scr_move_collide(inst, vx, vy, radius)
/// @desc  Mueve inst resolviendo colisiones eje por eje
///        contra obj_wall y obj_desk

function scr_move_collide(inst, vx, vy, radius) {

    // --- Eje X ---
    inst.x += vx;

    with (obj_wall) {
        if (scr_circle_rect(inst.x, inst.y, radius,
                             x, y, x+wall_w, y+wall_h)) {
            if (vx > 0) inst.x = x - radius;
            if (vx < 0) inst.x = x + wall_w + radius;
        }
    }
    with (obj_desk) {
        var h = desk_size / 2;
        if (scr_circle_rect(inst.x, inst.y, radius,
                             x-h, y-h, x+h, y+h)) {
            if (vx > 0) inst.x = x - h - radius;
            if (vx < 0) inst.x = x + h + radius;
        }
    }

    // --- Eje Y ---
    inst.y += vy;

    with (obj_wall) {
        if (scr_circle_rect(inst.x, inst.y, radius,
                             x, y, x+wall_w, y+wall_h)) {
            if (vy > 0) inst.y = y - radius;
            if (vy < 0) inst.y = y + wall_h + radius;
        }
    }
    with (obj_desk) {
        var h = desk_size / 2;
        if (scr_circle_rect(inst.x, inst.y, radius,
                             x-h, y-h, x+h, y+h)) {
            if (vy > 0) inst.y = y - h - radius;
            if (vy < 0) inst.y = y + h + radius;
        }
    }
}

/// @func  scr_circle_rect(cx, cy, cr, rx1, ry1, rx2, ry2)
/// @desc  Devuelve true si el círculo solapa el rectángulo
///        Usa distancia al punto más cercano (clamp)

function scr_circle_rect(cx, cy, cr, rx1, ry1, rx2, ry2) {
    var close_x = clamp(cx, rx1, rx2);
    var close_y = clamp(cy, ry1, ry2);
    var dist_sq = (cx - close_x) * (cx - close_x)
                + (cy - close_y) * (cy - close_y);
    return (dist_sq < cr * cr);
}
