local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_miss1.data = system.loadbin( 'Miss1.pcm' )
unit1.pfs_miss2.data = system.loadbin( 'Miss2.pcm' )
unit1.pfs_movebox.data = system.loadbin( 'Movebox.pcm' )
unit1.pfs_movechar.data = system.loadbin( 'Movechar.pcm' )
unit1.pfs_point.data = system.loadbin( 'Point.pcm' )

unit1.form1.oncreate()

unit1.form1.im_background_closed.picture = nil

unit1.bsound = true
unit1.imode = 2
unit1.form1.gam_set_mode()

-- Each rocker is one image, its upper half moves up and its lower half down
local luigi_up, luigi_down = system.splitv( unit1.form1.btn_left_down )
local mario_up, mario_down = system.splitv( unit1.form1.btn_right_down )

return system.init{
  background = unit1.form1.im_background_open,

  controls = {
    {
      button = unit1.form1.btn_acl_top,
      label  = 'ACL'
    },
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
      button = luigi_up,
      label  = 'Luigi Up',
      keys   = { up = true },
      xkeys  = { forms.vk_left, forms.vk_up }
    },
    {
      button = luigi_down,
      label  = 'Luigi Down',
      keys   = { down = true },
      xkeys  = { forms.vk_left, forms.vk_down }
    },
    {
      button = mario_up,
      label  = 'Mario Up',
      keys   = { x = true },
      xkeys  = { forms.vk_right, forms.vk_up }
    },
    {
      button = mario_down,
      label  = 'Mario Down',
      keys   = { b = true },
      xkeys  = { forms.vk_right, forms.vk_down }
    }
  },

  timers = {
    unit1.form1.timer_bonus,
    unit1.form1.timer_box_to_van,
    unit1.form1.timer_chance,
    unit1.form1.timer_clock,
    unit1.form1.timer_game,
    unit1.form1.timer_game_over,
    unit1.form1.timer_luigi_moved_box,
    unit1.form1.timer_luigi_moving_box,
    unit1.form1.timer_mario_moved_box,
    unit1.form1.timer_mario_moving_box,
    unit1.form1.timer_miss,
    unit1.form1.timer_move_luigi_up,
    unit1.form1.timer_move_luigi_down,
    unit1.form1.timer_move_mario_up,
    unit1.form1.timer_move_mario_down,
    unit1.form1.timer_score_blink,
    unit1.form1.timer_van_smoke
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
