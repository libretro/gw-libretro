local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_chain.data = system.loadbin( 'Chain.pcm' )
unit1.pfs_chance.data = system.loadbin( 'Chance.pcm' )
unit1.pfs_enemy_1.data = system.loadbin( 'Enemy_1.pcm' )
unit1.pfs_enemy_2.data = system.loadbin( 'Enemy_2.pcm' )
unit1.pfs_gameover.data = system.loadbin( 'Gameover.pcm' )
unit1.pfs_jump.data = system.loadbin( 'Jump.pcm' )
unit1.pfs_key.data = system.loadbin( 'Key.pcm' )
unit1.pfs_miss.data = system.loadbin( 'Miss.pcm' )
unit1.pfs_safe.data = system.loadbin( 'Safe.pcm' )
unit1.pfs_step.data = system.loadbin( 'Step.pcm' )

unit1.form1.oncreate()

unit1.form1.im_background_closed.picture = nil

unit1.bsound = true
unit1.imode = 2
unit1.form1.gam_set_mode()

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
  background = unit1.form1.im_background_open,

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
      label  = 'Up',
      keys   = { up = true },
      xkeys  = { forms.vk_up }
    },
    {
      button = cross_down,
      label  = 'Down',
      keys   = { down = true },
      xkeys  = { forms.vk_down }
    },
    {
      button = cross_left,
      label  = 'Left',
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = cross_right,
      label  = 'Right',
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    },
    {
      button = unit1.form1.btn_jump_down,
      label  = 'Jump',
      keys   = { b = true },
      xkeys  = { forms.vk_control }
    }
  },

  timers = {
    unit1.form1.timer_bonus_chance,
    unit1.form1.timer_bonus_complete,
    unit1.form1.timer_bonus_lock,
    unit1.form1.timer_clock,
    unit1.form1.timer_game,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game_start,
    unit1.form1.timer_junior_jump,
    unit1.form1.timer_junior_move,
    unit1.form1.timer_key_blink,
    unit1.form1.timer_key_move,
    unit1.form1.timer_miss,
    unit1.form1.timer_score_blink,
    unit1.form1.timer_spark_blink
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
