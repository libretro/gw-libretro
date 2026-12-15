local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_chance.data = system.loadbin( 'Chance.pcm' )
unit1.pfs_gameover.data = system.loadbin( 'Gameover.pcm' )
unit1.pfs_hammer1.data = system.loadbin( 'Hammer1.pcm' )
unit1.pfs_hammer2.data = system.loadbin( 'Hammer2.pcm' )
unit1.pfs_interm1.data = system.loadbin( 'Interm1.pcm' )
unit1.pfs_interm2.data = system.loadbin( 'Interm2.pcm' )
unit1.pfs_jump.data = system.loadbin( 'Jump.pcm' )
unit1.pfs_miss1.data = system.loadbin( 'Miss1.pcm' )
unit1.pfs_miss2.data = system.loadbin( 'Miss2.pcm' )
unit1.pfs_start.data = system.loadbin( 'Start.pcm' )

for i = 1, 28 do
  unit1.apfnote[ i ].data = system.loadbin( string.format( 'Note%d.pcm', i ) )
end

for i = 1, 4 do
  unit1.aim_woodstock[ i ].snore = {}
end

unit1.form1.oncreate()

unit1.form1.im_background_screen.layer = 0;

unit1.bsound = true
unit1.imode = 1
unit1.form1.gam_set_mode()

local zoom = { left = 80, top = 108, width = 320, height = 172 }
local half, hit = system.splith( zoom )
local left, right = system.splith( half )

-- The directional control is one image, so each direction gets its own part of it
local stick = unit1.form1.btn_joystick_top
local stick_left = {
  left = stick.left, top = stick.top,
  width = stick.width // 3, height = stick.height
}
local stick_right = {
  left = stick.left + stick.width - stick.width // 3, top = stick.top,
  width = stick.width // 3, height = stick.height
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
      button = stick_left,
      zone   = left,
      label  = 'Left',
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = stick_right,
      zone   = right,
      label  = 'Right',
      lbl_dy = -40,
      keys   = { right = true },
      xkeys  = { forms.vk_right }
    },
    {
      button = unit1.form1.btn_hit_down,
      zone   = hit,
      label  = 'Hit',
      keys   = { b = true },
      xkeys  = { forms.vk_control }
    }
  },

  timers = {
    unit1.form1.timer_clock,
    unit1.form1.timer_game,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game_start,
    unit1.form1.timer_intermission,
    unit1.form1.timer_intermission_no_chance,
    unit1.form1.timer_miss_fall,
    unit1.form1.timer_miss_note_snoopy,
    unit1.form1.timer_miss_note_woodstock,
    unit1.form1.timer_score_blink,
    unit1.form1.timer_snoopy_hammer,
    unit1.form1.timer_snoopy_hit_note,
    unit1.form1.timer_snoopy_jump,
    unit1.form1.timer_woodstock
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
