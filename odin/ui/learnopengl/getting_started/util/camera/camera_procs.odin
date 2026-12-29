package camera

import la "core:math/linalg"
import math "core:math"
Vec3 :: la.Vector3f32
Mat4 :: la.Matrix4f32

Camera_Movement :: enum {
  FORWARD, BACKWARD, LEFT, RIGHT
}

Camera :: struct {
  position, front, up, right, world_up: Vec3,
  yaw, pitch, movement_speed, mouse_sensitivity, zoom: f32

}

YAW : f32 : -90.0
PITCH : f32 : 0.0
SPEED : f32 : 2.5
SENSITIVITY : f32 : 0.1
ZOOM : f32 : 45.0




init :: proc {
  init_vec,
  init_val
}

init_vec :: proc(position: Vec3 = Vec3{0.0, 0.0, 0.0},
                  up := Vec3{0.0, 1.0, 0.0},
                  yaw := YAW,
                  pitch := PITCH) -> Camera {
  c: Camera = Camera{
      position = position,
      front = Vec3{0.0, 0.0, -1.0}, 
      world_up = up,
      yaw = yaw,
      pitch = pitch,
      movement_speed = SPEED, 
      mouse_sensitivity = SENSITIVITY, 
    zoom = ZOOM}
   update_camera_vectors(&c)
   return c;
}

init_val :: proc(posx, posy, posz, upx, upy, upz, yaw, pitch: f32) -> Camera {
  c: Camera = Camera{
    position = Vec3{posx, posy, posz},
    front = Vec3{0.0, 0.0, -1.0},
    world_up = Vec3{upx, upy, upz},
    yaw = yaw,
    pitch = pitch,
    movement_speed = SPEED,
    mouse_sensitivity = SENSITIVITY,
    zoom = ZOOM
  }
  update_camera_vectors(&c)
  return c;
}

get_view_mat :: proc(c: ^Camera) -> Mat4 {
  return la.matrix4_look_at_f32(c.position, c.position + c.front, c.up)
}

process_keyboard :: proc(c: ^Camera, direction: Camera_Movement, delta_time: f32) {
  velocity := c.movement_speed * delta_time
  switch(direction) {
  case .FORWARD:
    c.position += c.front * velocity
  case .BACKWARD:
    c.position -= c.front * velocity
  case .LEFT:
    c.position -= c.right * velocity
  case .RIGHT:
    c.position += c.right * velocity
  }
}

process_mouse_movement :: proc(c: ^Camera, _xoffset, _yoffset: f32, constrain_pitch := true) {
  xoffset := _xoffset * c.mouse_sensitivity
  yoffset := _yoffset * c.mouse_sensitivity

  c.yaw += xoffset
  c.pitch += yoffset

  if constrain_pitch {
    if c.pitch > 89.0 {
      c.pitch = 89.0
    }
    if c.pitch < -89.0 {
      c.pitch = -89.0
    }
  }
  update_camera_vectors(c)
}

process_mouse_scroll :: proc(c: ^Camera, yoffset: f32) {
  c.zoom -= yoffset
  if c.zoom < 1.0 {
    c.zoom = 1.0
  }
  if c.zoom > 45.0 {
    c.zoom = 45.0
  }

}

@(private)
update_camera_vectors :: proc(c: ^Camera) {
  front: Vec3
  front.x = math.cos(la.to_radians(c.yaw)) * math.cos(la.to_radians(c.pitch))
  front.y = math.sin(la.to_radians(c.pitch))
  front.z = math.sin(la.to_radians(c.yaw)) * math.cos(la.to_radians(c.pitch))
  c.front = la.normalize(front)
  c.right = la.normalize(la.cross(c.front, c.world_up))
  c.up = la.normalize(la.cross(c.right, c.front))
}

