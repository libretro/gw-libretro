/*
Minimal headless libretro frontend for the touch regression test.

usage: harness core.so game.mgw script

Script lines:
  R frames joypad_mask pointer_x pointer_y pointer_pressed
  M text

R runs the core for the given number of frames with that input held,
M writes "MARK text" to stderr. The core's log goes to stderr as well, so
markers and log lines come out in order.
*/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <dlfcn.h>

#include "libretro.h"

static unsigned joypad;
static int ptr_x, ptr_y, ptr_pressed;

static void core_log( enum retro_log_level level, const char* fmt, ... )
{
  va_list args;
  (void)level;
  va_start( args, fmt );
  vfprintf( stderr, fmt, args );
  va_end( args );
}

static bool environment( unsigned cmd, void* data )
{
  switch ( cmd )
  {
  case RETRO_ENVIRONMENT_GET_LOG_INTERFACE:
    ( (struct retro_log_callback*)data )->log = core_log;
    return true;

  case RETRO_ENVIRONMENT_SET_PIXEL_FORMAT:
  case RETRO_ENVIRONMENT_GET_INPUT_BITMASKS:
  case RETRO_ENVIRONMENT_SET_GEOMETRY:
  case RETRO_ENVIRONMENT_SET_SYSTEM_AV_INFO:
    return true;
  }

  return false;
}

static void video_refresh( const void* data, unsigned width, unsigned height, size_t pitch )
{
  (void)data; (void)width; (void)height; (void)pitch;
}

static size_t audio_batch( const int16_t* data, size_t frames )
{
  (void)data;
  return frames;
}

static void audio_sample( int16_t left, int16_t right )
{
  (void)left; (void)right;
}

static void input_poll( void )
{
}

static int16_t input_state( unsigned port, unsigned device, unsigned index, unsigned id )
{
  (void)index;

  if ( device == RETRO_DEVICE_JOYPAD && port == 0 )
  {
    if ( id == RETRO_DEVICE_ID_JOYPAD_MASK )
      return (int16_t)joypad;

    return ( joypad >> id ) & 1;
  }

  if ( device == RETRO_DEVICE_POINTER )
  {
    switch ( id )
    {
    case RETRO_DEVICE_ID_POINTER_X: return ptr_x;
    case RETRO_DEVICE_ID_POINTER_Y: return ptr_y;
    case RETRO_DEVICE_ID_POINTER_PRESSED: return ptr_pressed;
    }
  }

  return 0;
}

#define SYM( name ) do { *(void**)&name = dlsym( core, #name ); if ( !name ) { fprintf( stderr, "missing %s\n", #name ); return 1; } } while ( 0 )

int main( int argc, char** argv )
{
  void ( *retro_set_environment )( retro_environment_t );
  void ( *retro_set_video_refresh )( retro_video_refresh_t );
  void ( *retro_set_audio_sample )( retro_audio_sample_t );
  void ( *retro_set_audio_sample_batch )( retro_audio_sample_batch_t );
  void ( *retro_set_input_poll )( retro_input_poll_t );
  void ( *retro_set_input_state )( retro_input_state_t );
  void ( *retro_init )( void );
  void ( *retro_deinit )( void );
  void ( *retro_run )( void );
  bool ( *retro_load_game )( const struct retro_game_info* );
  void ( *retro_unload_game )( void );

  struct retro_game_info info;
  void* core;
  FILE* file;
  long size;
  void* data;
  char line[ 512 ];

  if ( argc != 4 )
  {
    fprintf( stderr, "usage: %s core game script\n", argv[ 0 ] );
    return 1;
  }

  core = dlopen( argv[ 1 ], RTLD_NOW | RTLD_LOCAL );

  if ( !core )
  {
    fprintf( stderr, "%s\n", dlerror() );
    return 1;
  }

  SYM( retro_set_environment );
  SYM( retro_set_video_refresh );
  SYM( retro_set_audio_sample );
  SYM( retro_set_audio_sample_batch );
  SYM( retro_set_input_poll );
  SYM( retro_set_input_state );
  SYM( retro_init );
  SYM( retro_deinit );
  SYM( retro_run );
  SYM( retro_load_game );
  SYM( retro_unload_game );

  retro_set_environment( environment );
  retro_set_video_refresh( video_refresh );
  retro_set_audio_sample( audio_sample );
  retro_set_audio_sample_batch( audio_batch );
  retro_set_input_poll( input_poll );
  retro_set_input_state( input_state );
  retro_init();

  file = fopen( argv[ 2 ], "rb" );

  if ( !file )
  {
    perror( argv[ 2 ] );
    return 1;
  }

  fseek( file, 0, SEEK_END );
  size = ftell( file );
  fseek( file, 0, SEEK_SET );
  data = malloc( size );

  if ( !data || fread( data, 1, size, file ) != (size_t)size )
  {
    fprintf( stderr, "error reading %s\n", argv[ 2 ] );
    return 1;
  }

  fclose( file );

  memset( &info, 0, sizeof( info ) );
  info.path = argv[ 2 ];
  info.data = data;
  info.size = size;

  if ( !retro_load_game( &info ) )
  {
    fprintf( stderr, "MARK loadfail\n" );
    return 1;
  }

  file = fopen( argv[ 3 ], "r" );

  if ( !file )
  {
    perror( argv[ 3 ] );
    return 1;
  }

  while ( fgets( line, sizeof( line ), file ) )
  {
    unsigned frames, mask;
    int x, y, pressed;

    if ( line[ 0 ] == 'M' )
    {
      fprintf( stderr, "MARK %s", line + 2 );
    }
    else if ( sscanf( line, "R %u %x %d %d %d", &frames, &mask, &x, &y, &pressed ) == 5 )
    {
      joypad = mask;
      ptr_x = x;
      ptr_y = y;
      ptr_pressed = pressed;

      while ( frames-- != 0 )
      {
        retro_run();
      }
    }
  }

  fclose( file );
  retro_unload_game();
  retro_deinit();
  free( data );
  return 0;
}
