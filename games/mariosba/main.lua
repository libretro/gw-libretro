local unit1 = system.loadunit 'unit1'
local forms = system.loadunit 'forms'
local controls = system.loadunit 'controls'

unit1.pfs_bombfall.data = system.loadbin( 'Bombfall.pcm' )
unit1.pfs_bonus0.data = system.loadbin( 'Bonus0.pcm' )
unit1.pfs_bonus1.data = system.loadbin( 'Bonus1.pcm' )
unit1.pfs_bonus2.data = system.loadbin( 'Bonus2.pcm' )
unit1.pfs_bonus3.data = system.loadbin( 'Bonus3.pcm' )
unit1.pfs_bonus4.data = system.loadbin( 'Bonus4.pcm' )
unit1.pfs_bonus5.data = system.loadbin( 'Bonus5.pcm' )
unit1.pfs_bonus6.data = system.loadbin( 'Bonus6.pcm' )
unit1.pfs_bonus7.data = system.loadbin( 'Bonus7.pcm' )
unit1.pfs_chance.data = system.loadbin( 'Chance.pcm' )
unit1.pfs_enemy.data = system.loadbin( 'Enemy.pcm' )
unit1.pfs_gameover.data = system.loadbin( 'Gameover.pcm' )
unit1.pfs_miss1.data = system.loadbin( 'Miss1.pcm' )
unit1.pfs_miss2.data = system.loadbin( 'Miss2.pcm' )
unit1.pfs_miss3.data = system.loadbin( 'Miss3.pcm' )
unit1.pfs_move.data = system.loadbin( 'Move.pcm' )
unit1.pfs_movebomb.data = system.loadbin( 'Movebomb.pcm' )
unit1.pfs_start.data = system.loadbin( 'Start.pcm' )

for i = 1, 5 do
  unit1.aim_enemy[ i ].flame = {}
end

unit1.form1.oncreate()
unit1.form1.im_background_closed.visible = false
unit1.form1.im_background_closed = nil
unit1.form1.im_background_screen.layer = 0

unit1.bsound = true
unit1.imode = 2
unit1.form1.gam_set_mode()

local zoom = { left = 75, top = 107, width = 346, height = 186 }
local bomb, bottom = system.splitv( zoom )
local left, right = system.splith( bottom )

-- The move rocker is one image, its left half moves left and its right half right
local move_left, move_right = system.splith( unit1.form1.btn_move_down )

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
      button = move_left,
      zone   = left,
      label  = 'Left',
      keys   = { left = true },
      xkeys  = { forms.vk_left }
    },
    {
      button = move_right,
      zone   = right,
      label  = 'Right',
      keys   = { right = true, a = true },
      xkeys  = { forms.vk_right }
    },
    {
      button = unit1.form1.btn_bomb_down,
      zone   = bomb,
      label  = 'Bomb Up/Down',
      keys   = { b = true },
      xkeys  = { forms.vk_control }
    }
  },

  timers = {
    unit1.form1.timer_bonus_phase_1,
    unit1.form1.timer_bonus_phase_2,
    unit1.form1.timer_bonus_phase_3,
    unit1.form1.timer_bonus_phase_4,
    unit1.form1.timer_chance,
    unit1.form1.timer_clock,
    unit1.form1.timer_game,
    unit1.form1.timer_game_over,
    unit1.form1.timer_game_start,
    unit1.form1.timer_game_start_enemy,
    unit1.form1.timer_mario_move,
    unit1.form1.timer_miss_phase_1,
    unit1.form1.timer_miss_phase_2,
    unit1.form1.timer_miss_phase_3,
    unit1.form1.timer_score_blink,
    unit1.form1.timer_stage_init,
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
