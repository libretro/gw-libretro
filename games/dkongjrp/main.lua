local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.form1.oncreate()

unit1.pfs_bonus1.data = system.loadbin( 'Bonus1.pcm' )
unit1.pfs_bonus2.data = system.loadbin( 'Bonus2.pcm' )
unit1.pfs_bonus3.data = system.loadbin( 'Bonus3.pcm' )
unit1.pfs_chance.data = system.loadbin( 'Chance.pcm' )
unit1.pfs_coconut.data = system.loadbin( 'Coconut.pcm' )
unit1.pfs_crow.data = system.loadbin( 'Crow.pcm' )
unit1.pfs_falling.data = system.loadbin( 'Falling.pcm' )
unit1.pfs_flying.data = system.loadbin( 'Flying.pcm' )
unit1.pfs_hand1.data = system.loadbin( 'Hand1.pcm' )
unit1.pfs_hand2.data = system.loadbin( 'Hand2.pcm' )
unit1.pfs_jump.data = system.loadbin( 'Jump.pcm' )
unit1.pfs_key1.data = system.loadbin( 'Key1.pcm' )
unit1.pfs_key2.data = system.loadbin( 'Key2.pcm' )
unit1.pfs_miss.data = system.loadbin( 'Miss.pcm' )
unit1.pfs_point.data = system.loadbin( 'Point.pcm' )
unit1.pfs_start1.data = system.loadbin( 'Start1.pcm' )
unit1.pfs_start2.data = system.loadbin( 'Start2.pcm' )
unit1.pfs_step.data = system.loadbin( 'Step.pcm' )

unit1.form1.im_background_screen.layer = 0
unit1.form1.im_background_closed.visible = false

unit1.bsound = true
unit1.imode = 2
unit1.form1.gam_set_mode()

local zoom = { left = 70, top = 103, width = 354, height = 188 }
local top, bottom = system.splitv( zoom )
local up, upper = system.splitv( top )
local lower, base = system.splitv( bottom )
local middle = { left = zoom.left, top = upper.top, width = zoom.width, height = upper.height + lower.height }
local left, right = system.splith( middle )
local down, jump = system.splith( base )

-- The cross pad is one image, so each direction gets its own arm
local cross_v, cross_h = unit1.form1.btn_cross_v, unit1.form1.btn_cross_h
local cross_up = {
  left = cross_v.left, top = cross_v.top,
  width = cross_v.width, height = cross_h.top - cross_v.top
}
local cross_down = {
  left = cross_v.left, top = cross_h.top + cross_h.height,
  width = cross_v.width, height = cross_v.top + cross_v.height - cross_h.top - cross_h.height
}
local cross_left = {
  left = cross_h.left, top = cross_h.top,
  width = cross_v.left - cross_h.left, height = cross_h.height
}
local cross_right = {
  left = cross_v.left + cross_v.width, top = cross_h.top,
  width = cross_h.left + cross_h.width - cross_v.left - cross_v.width, height = cross_h.height
}

return system.init{
  background = unit1.form1.im_background,
  zoom = zoom,

  controls = {
    {
      button = unit1.form1.btn_game_a_top,
      label  = 'Game A'
    },
    {
      button = unit1.form1.btn_game_b_top,
      label  = 'Game B'
    },
    {
      button = unit1.form1.btn_time_top,
      label  = 'Time'
    },
    {
      button = unit1.form1.btn_acl_top,
      label  = 'ACL'
    },
    {
      button = cross_up,
      zone   = up,
      label  = 'Up',
      keys   = { up = true },
      xkeys  = { forms.vk_up }
    },
    {
      button = cross_down,
      zone   = down,
      label  = 'Down',
      keys   = { down = true },
      xkeys  = { forms.vk_down }
    },
    {
      button = cross_left,
      zone   = left,
      label  = 'Left',
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = cross_right,
      zone   = right,
      label  = 'Right',
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    },
    {
      button = unit1.form1.btn_jump_down,
      zone   = jump,
      label  = 'Jump',
      keys   = { b = true },
      xkeys  = { forms.vk_control }
    }
  },

  timers = {
    unit1.form1.timer_bonus_phase_1,
    unit1.form1.timer_bonus_phase_2,
    unit1.form1.timer_chance,
    unit1.form1.timer_clock,
    unit1.form1.timer_coconut,
    unit1.form1.timer_coconut_bonus,
    unit1.form1.timer_coconut_music,
    unit1.form1.timer_flying_music,
    unit1.form1.timer_game,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game_start,
    unit1.form1.timer_junior_1_1_hand,
    unit1.form1.timer_junior_6_hand,
    unit1.form1.timer_junior_jump,
    unit1.form1.timer_junior_step,
    unit1.form1.timer_key_blink,
    unit1.form1.timer_key_fall,
    unit1.form1.timer_kong_arm,
    unit1.form1.timer_miss_crow,
    unit1.form1.timer_miss_fall,
    unit1.form1.timer_score_blink,
    unit1.form1.timer_umbrella_balloon
  },

  onkey = function( key, pressed )
    local handler = pressed and unit1.form1.onkeydown or unit1.form1.onkeyup
    handler( nil, key, 0 )
  end,

  onbutton = function( button, pressed )
    local handler = pressed and button.onmousedown or button.onmouseup
    handler( nil, controls.mbleft, false, 0, 0 )
  end
}
